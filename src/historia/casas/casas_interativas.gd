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
const INTERVALO := 0.12
## Faixa de altura (jogador − dobradiça) em que a folha reage: janela do andar de cima não abre para quem está no térreo.
const ALTURA_PORTA := Vector2(-1.2, 2.2)
const ALTURA_JANELA := Vector2(-1.9, 1.9)

var jogador_de: Callable
var assentos: AssentosDasCasas
var objetos: ObjetosDasCasas
## Cada folha: {no, tipo, sinal, base, t, alvo, abertura, alcance, solta, faixa}.
var folhas: Array[Dictionary] = []
var _relogio := 0.0


## Liga as casas de UMA ilha recém-montada (mesmo contrato de `NpcsDaIlha.ligar_no_mapa`).
func ligar_no_mapa(raiz: Node3D, mapa: Dictionary, biblioteca: BibliotecaDeModelos) -> int:
	var n := 0
	if raiz == null or biblioteca == null:
		return n
	for p: Dictionary in mapa["pecas"]:
		if p.get("tipo", "") != "modelo" or not str(p.get("modelo", "")).begins_with("vila_"):
			continue
		var corpo := raiz.get_node_or_null(NodePath(String(p["id"])))
		var modelo := corpo.get_node_or_null("Modelo") as Node3D if corpo != null else null
		if modelo != null:
			n += registrar_modelo(modelo)
	return n


## Procura as folhas e os marcadores dentro de UMA instância de modelo. Idempotente (o nó só entra uma vez).
## Devolve quantas peças interativas o modelo tem.
func registrar_modelo(modelo: Node3D) -> int:
	var achadas := 0
	for no in modelo.find_children("*", "Node3D", true, false):
		var nome := String(no.name)
		if nome.begins_with("Cama_") or nome.begins_with("Cadeira_"):
			achadas += 1
			if assentos != null:
				assentos.registrar(no as Node3D, "cama" if nome.begins_with("Cama_") else "cadeira")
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
			"faixa": ALTURA_PORTA if porta else ALTURA_JANELA})
	return achadas


func _ja_registrada(no: Node) -> bool:
	for f in folhas:
		if f["no"] == no:
			return true
	return false


func _process(delta: float) -> void:
	if folhas.is_empty():
		return
	_relogio += delta
	if _relogio >= INTERVALO:
		_relogio = 0.0
		_decidir()
	var passo := delta / SEGUNDOS
	for f in folhas:
		var no := f["no"] as Node3D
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
		var no := f["no"] as Node3D
		if not is_instance_valid(no) or not no.is_inside_tree():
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


var _contagem_podar := 0

## Ilha descarregada: as folhas liberadas saem da lista (a cada ~64 quadros, e só se houver algo inválido).
func _podar_se_preciso() -> void:
	_contagem_podar += 1
	if _contagem_podar < 64:
		return
	_contagem_podar = 0
	folhas.assign(folhas.filter(func(f: Dictionary) -> bool: return is_instance_valid(f["no"])))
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
		var no := f["no"] as Node3D
		if not is_instance_valid(no):
			continue
		f["t"] = f["alvo"]
		no.basis = (f["base"] as Basis) * Basis(Vector3.UP, float(f["sinal"]) * float(f["abertura"]) * float(f["t"]))
