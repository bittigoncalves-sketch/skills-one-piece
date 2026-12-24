class_name CasasInterativas
extends Node
# ============================================================================
#  CASAS INTERATIVAS (27/11/2026) — portas e janelas das casas voxel da vila abrem
#  quando o jogador chega perto e fecham quando ele se afasta.
#
#  O modelo (`tools/blender/casas_vila.py`) exporta, ALÉM do visual e da `Colisao`, uma peça
#  por folha: `Porta_<i>_<p|n>` e `Janela_<i>_<a|b>_<p|n>`. A origem de cada peça é a
#  dobradiça; o sufixo p/n é o sentido do giro em torno de Y que a abre (porta para dentro,
#  veneziana para fora). Aqui só se gira o nó. Cama e cadeira (`Cama_<i>`, `Cadeira_<i>`) são
#  marcadores, entregues a `AssentosDasCasas`.
#
#  Decisões (benefício / custo / risco):
#   - Folhas SEM colisão: a porta já nasce com o vão livre para andar (o interior foi medido
#     assim); abrir é só visual e jamais prende o jogador atrás de uma porta "fechada".
#   - Abertura por PROXIMIDADE com histerese (abre a ≤ ALCANCE, fecha a > SOLTA): sem ela
#     a porta tremeria na fronteira. Verificação a cada 0,12 s; só o que está animando
#     gasta quadro. Dezenas de folhas por ilha custam um laço curto.
#   - Local por cliente: cada máquina abre pelo SEU jogador (visual puro, nada a replicar).
#  03/12/2026: também liga as construções da Dawn Island (`dawn_*`, tools/blender/construcoes_dawn.py) e gira as pás
#  do moinho (nó `Helice`, origem no eixo; o eixo é o Z local). Giro só visual e local, como as folhas: não se replica.
#  Gatilho: se NPCs/inimigos precisarem abrir porta (hoje atravessam o vão livre), trocar a
#  lista de "quem abre" em `_alvos()` por um grupo.
# ============================================================================

const ALCANCE_PORTA := 3.3
const SOLTA_PORTA := 4.3
const ALCANCE_JANELA := 3.2
const SOLTA_JANELA := 4.0
const ABERTURA_PORTA := deg_to_rad(100.0)
const ABERTURA_JANELA := deg_to_rad(105.0)
const SEGUNDOS := 0.45
## Pás do moinho: radianos por segundo (uma volta a cada ~10 s, vento calmo da Foosha).
const GIRO_DA_HELICE := 0.6
## Prefixos dos modelos com peças interativas.
const PREFIXOS := ["vila_", "dawn_", "st_"]       # st_ = Shells Town (05/12/2026: o restaurante da mãe da Rika)
## Modelos com portas e janelas SEMPRE abertas (pedido do dono, 03/12/2026: o Partys Bar da Makino fica aberto); as das outras casas seguem abrindo por perto.
const SEMPRE_ABERTOS := ["dawn_partys_bar"]
const INTERVALO := 0.12
## Faixa de altura (jogador − dobradiça) em que a folha reage: janela do andar de cima não abre para quem está no térreo.
const ALTURA_PORTA := Vector2(-1.2, 2.2)
const ALTURA_JANELA := Vector2(-1.9, 1.9)

var jogador_de: Callable
var assentos: AssentosDasCasas
var objetos: ObjetosDasCasas
## Cada folha: {no, tipo, sinal, base, t, alvo, abertura, alcance, solta, faixa}.
var folhas: Array[Dictionary] = []
var helices: Array[Node3D] = []
static var fundir := true          # o medidor de desempenho desliga para comparar
var fundidas: Array[CasaFundida] = []
var _relogio := 0.0


## Liga as casas de UMA ilha recém-montada (mesmo contrato de `NpcsDaIlha.ligar_no_mapa`).
func ligar_no_mapa(raiz: Node3D, mapa: Dictionary, biblioteca: BibliotecaDeModelos) -> int:
	var n := 0
	if raiz == null or biblioteca == null:
		return n
	for p: Dictionary in mapa["pecas"]:
		var id_modelo := str(p.get("modelo", ""))
		if p.get("tipo", "") != "modelo" or not PREFIXOS.any(func(x: String) -> bool: return id_modelo.begins_with(x)):
			continue
		var corpo := raiz.get_node_or_null(NodePath(String(p["id"])))
		var modelo := corpo.get_node_or_null("Modelo") as Node3D if corpo != null else null
		if modelo != null:
			var antes := folhas.size()
			n += registrar_modelo(modelo, id_modelo in SEMPRE_ABERTOS)
			if fundir and folhas.size() > antes and not (id_modelo in SEMPRE_ABERTOS):
				var casa := CasaFundida.montar(modelo, id_modelo, folhas.slice(antes))
				if casa != null:
					casa.atualizar()
					fundidas.append(casa)
	return n


## Procura as folhas e os marcadores dentro de UMA instância de modelo. Idempotente (o nó só entra uma vez).
## Devolve quantas peças interativas o modelo tem.
## `sempre_aberto`: portas e janelas já nascem abertas e não fecham mais (o bar).
func registrar_modelo(modelo: Node3D, sempre_aberto := false) -> int:
	var achadas := 0
	for no in modelo.find_children("*", "Node3D", true, false):
		var nome := String(no.name)
		if nome.begins_with("Cama_") or nome.begins_with("Cadeira_"):
			achadas += 1
			if assentos != null:
				assentos.registrar(no as Node3D, "cama" if nome.begins_with("Cama_") else "cadeira")
			continue
		if nome == "Helice":
			achadas += 1
			if not helices.has(no):
				helices.append(no as Node3D)
			continue
		if nome.begins_with("Escada_"):
			achadas += 1
			if objetos != null:
				objetos.registrar(no as Node3D, "Escada")
			continue
		var tipo_obj := nome.get_slice("_", 0)
		if objetos != null and ObjetosDasCasas.TIPOS.has(tipo_obj) and nome.count("_") == 1:
			achadas += 1
			objetos.registrar(no as Node3D, tipo_obj)
			continue
		var tipo := "porta" if nome.begins_with("Porta_") else ("janela" if nome.begins_with("Janela_") else "")
		if tipo.is_empty():
			continue
		achadas += 1
		if _ja_registrada(no):
			continue
		var porta := tipo == "porta"
		folhas.append({
			"no": no, "tipo": tipo, "sinal": 1.0 if nome.ends_with("_p") else -1.0,
			"base": (no as Node3D).basis, "t": 0.0, "alvo": 0.0,
			"abertura": ABERTURA_PORTA if porta else ABERTURA_JANELA,
			"alcance": ALCANCE_PORTA if porta else ALCANCE_JANELA,
			"solta": SOLTA_PORTA if porta else SOLTA_JANELA,
			"faixa": ALTURA_PORTA if porta else ALTURA_JANELA, "fixa": sempre_aberto})
		if sempre_aberto:
			var f: Dictionary = folhas[-1]
			f["t"] = 1.0
			f["alvo"] = 1.0
			(no as Node3D).basis = (f["base"] as Basis) * Basis(Vector3.UP, float(f["sinal"]) * float(f["abertura"]))
	return achadas


func _ja_registrada(no: Node) -> bool:
	for f in folhas:
		if f["no"] == no:
			return true
	return false


func _process(delta: float) -> void:
	for h in helices:
		if is_instance_valid(h):
			h.rotate_object_local(Vector3.BACK, GIRO_DA_HELICE * delta)
	if folhas.is_empty():
		return
	_relogio += delta
	if _relogio >= INTERVALO:
		_relogio = 0.0
		_decidir()
	var passo := delta / SEGUNDOS
	for f in folhas:
		var no := _no_vivo(f["no"])
		if not is_instance_valid(no):
			continue
		var t: float = f["t"]
		var alvo: float = f["alvo"]
		if is_equal_approx(t, alvo):
			continue
		t = move_toward(t, alvo, passo)
		f["t"] = t
		var suave := t * t * (3.0 - 2.0 * t)
		no.basis = (f["base"] as Basis) * Basis(Vector3.UP, float(f["sinal"]) * float(f["abertura"]) * suave)
	_podar_se_preciso()


## Posições de quem abre portas: o jogador deste cliente e, desde 27/11/2026, NPCs, inimigos e pets (só visual: o vão já é livre).
func _alvos() -> Array[Vector3]:
	var lista: Array[Vector3] = []
	for g in ["npc", "enemy", "pets_historia"]:
		for n in get_tree().get_nodes_in_group(g):
			if n is Node3D and (n as Node3D).is_inside_tree():
				lista.append((n as Node3D).global_position)
	var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	if is_instance_valid(j):
		lista.append(j.global_position)
	else:
		for n in get_tree().get_nodes_in_group("player"):
			if n is Node3D:
				lista.append((n as Node3D).global_position)
	return lista


func _decidir() -> void:
	var alvos := _alvos()
	for f in folhas:
		var no := _no_vivo(f["no"])
		if not is_instance_valid(no) or not no.is_inside_tree():
			continue
		if bool(f.get("fixa", false)):
			continue
		var pivo := no.global_position
		var raio: float = f["solta"] if float(f["alvo"]) > 0.5 else f["alcance"]
		var faixa: Vector2 = f["faixa"]
		var perto := false
		for a in alvos:
			var dy := a.y - pivo.y
			if dy < faixa.x or dy > faixa.y:
				continue
			if Vector2(a.x - pivo.x, a.z - pivo.z).length() <= raio:
				perto = true
				break
		f["alvo"] = 1.0 if perto else 0.0
	for casa in fundidas:
		casa.atualizar()


var _contagem_podar := 0

## Ilha descarregada: as folhas liberadas saem da lista (a cada ~64 quadros, e só se houver algo inválido).
func _podar_se_preciso() -> void:
	_contagem_podar += 1
	if _contagem_podar < 64:
		return
	_contagem_podar = 0
	folhas.assign(folhas.filter(func(f: Dictionary) -> bool: return is_instance_valid(f["no"])))
	helices.assign(helices.filter(func(h: Node3D) -> bool: return is_instance_valid(h)))
	fundidas.assign(fundidas.filter(func(c: CasaFundida) -> bool: return is_instance_valid(c.no)))
	if assentos != null:
		assentos.podar()
	if objetos != null:
		objetos.podar()


## Quantas folhas de cada tipo estão (quase) abertas — usado pelos testes.
func abertas(tipo: String) -> int:
	var n := 0
	for f in folhas:
		if f["tipo"] == tipo and float(f["t"]) > 0.95:
			n += 1
	return n


## Teste e captura: roda a decisão e a animação inteira de uma vez, sem esperar quadros.
func assentar_agora() -> void:
	_decidir()
	for f in folhas:
		var no := _no_vivo(f["no"])
		if not is_instance_valid(no):
			continue
		f["t"] = f["alvo"]
		no.basis = (f["base"] as Basis) * Basis(Vector3.UP, float(f["sinal"]) * float(f["abertura"]) * float(f["t"]))
	for casa in fundidas:
		casa.atualizar()

## Nó guardado numa lista que pode ter sido liberado (ilha descarregada): `as Node3D` num objeto liberado dá erro e ABORTA a função
## (antes de 03/12/2026 isso travava portas/assentos/objetos depois de sair da Ilha Inicial). Confere a validade ANTES do cast.
static func _no_vivo(v: Variant) -> Node3D:
	return v as Node3D if is_instance_valid(v) else null
