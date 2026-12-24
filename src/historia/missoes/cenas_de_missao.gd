class_name CenasDeMissao
extends Node
# ============================================================================
#  CENAS DE MISSÃO (03/12/2026) — quem DISPARA a cutscene de cada missão (a `CenaDeMissao`). Lê o progresso a cada 0,5 s e reage só a transições
#  vistas AO VIVO (carregar um save no meio não toca nada):
#    → ACEITA  (missão oferecida por NPC, sem `por_evento`)  = OFERTA
#    → ENTREGUE (qualquer missão)                             = ENTREGA (com o NPC se ele estiver perto; senão SOLO)
#    chegar perto do NPC (≤ `RAIO_DA_CHEGADA`) de missão sem aceite ao vivo (`OFERTA_AO_CHEGAR`: o treino é aceito e entregue no fim da 1ª sessão)
#                                                             = OFERTA, uma vez por save (`sistemas.cenas_de_missao.ofertas_vistas`)
#  Missões com cena PRÓPRIA (o Baú: `ResgateDoBau`) ficam de fora. Espera a vez: nenhum menu aberto, nenhuma outra cutscene tocando
#  (`CenaCinematografica.alguma_rodando`: a chegada do Buggy, o barril da Alvida…) e o jogador livre (fora de duelo/cena). Pedido que espera
#  mais de `ESPERA_MAXIMA` é descartado (uma cena fora de hora confunde mais do que falta). A recompensa já foi paga pela tabela — a cena só mostra.
#  Só o jogador local vê (o progresso é dele).
# ============================================================================
const TEMPO_ENTRE_VERIFICACOES := 0.5
const ESPERA_MAXIMA := 45.0
## Respiro depois da mudança: quem causou a entrega (o treino, um duelo) termina o próprio fim — câmera, corpo, resultado — antes da cena entrar.
## (Sem ele a entrega do treino pegava a câmera no mesmo quadro em que o treino a devolvia, 03/12/2026.)
const RESPIRO := 1.2
const Missoes := preload("res://src/historia/missoes/missoes.gd")
## Missões cujo orquestrador próprio toca a cena (não repetir aqui).
const COM_CENA_PROPRIA := ["resgate_do_bau"]
## Missões sem o momento "aceita" ao vivo: a oferta toca quando o jogador chega perto do NPC (enquanto ela está disponível), uma vez por save.
const OFERTA_AO_CHEGAR := ["treino"]
const RAIO_DA_CHEGADA := 5.0
const SISTEMA := "cenas_de_missao"

var progressao: Object = null          # ProgressaoDoPersonagem (`estado_da_missao`, sinal `mudou`)
var hud: Node = null                   # HistoriaHud (`is_menu_open`, caixa de fala)
var jogador_de: Callable = Callable()
var ligadas := true
## `tocador(missao, ato) -> bool` trocável (testes gravam o pedido); padrão = a `CenaDeMissao`.
var tocador: Callable = Callable(self, "_tocar_cena")
var cena: CenaDeMissao

var _vistos := {}                      # missão → último estado lido
var _viu_a_primeira_vez := false
var _fila: Array[Dictionary] = []      # {missao, ato, desde}
var _relogio := 0.0
var _verificar_em := 0.0


const GRUPO := "cenas_de_missao"


func _ready() -> void:
	name = "CenasDeMissao"
	add_to_group(GRUPO)
	# Observa NA HORA da mudança (não só a cada 0,5 s): o pedido entra na fila antes de outro evento reagir à mesma mudança
	# (entregar o treino também chama o Buggy; a recompensa vem primeiro).
	if progressao != null and progressao.has_signal("mudou"):
		progressao.connect("mudou", observar)
	cena = CenaDeMissao.new()
	cena.hud = hud
	cena.jogador_de = jogador_de
	cena.progressao = progressao
	add_child(cena)


func _process(delta: float) -> void:
	_relogio += delta
	_verificar_em -= delta
	if _verificar_em > 0.0 or progressao == null:
		return
	_verificar_em = TEMPO_ENTRE_VERIFICACOES
	observar()
	_tentar_tocar()


## Uma leitura do progresso: grava a base na 1ª vez; depois enfileira as transições. Público para os testes.
func observar() -> void:
	for id: String in Missoes.TABELA:
		if id in COM_CENA_PROPRIA:
			continue
		var e := str(progressao.call("estado_da_missao", id))
		var antes := str(_vistos.get(id, e))
		if _viu_a_primeira_vez and ligadas and e != antes:
			var d := Missoes.dados(id)
			if e == Missoes.ACEITA and antes == Missoes.DISPONIVEL and not bool(d.get("por_evento", false)):
				_fila.append({"missao": id, "ato": CenaDeMissao.OFERTA, "desde": _relogio})
			elif e == Missoes.ENTREGUE:
				_fila = _fila.filter(func(p: Dictionary) -> bool: return p.missao != id)     # aceitou e entregou de uma vez: só a entrega
				_fila.append({"missao": id, "ato": CenaDeMissao.ENTREGA, "desde": _relogio})
		_vistos[id] = e
	_viu_a_primeira_vez = true
	if ligadas:
		_observar_chegadas()


func _observar_chegadas() -> void:
	var j: Node3D = jogador_de.call() as Node3D if jogador_de.is_valid() else null
	if j == null or not j.is_inside_tree():
		return
	var vistas: Array = (progressao.call("dados_de", SISTEMA) as Dictionary).get("ofertas_vistas", [])
	for id: String in OFERTA_AO_CHEGAR:
		if id in vistas or _fila.any(func(p: Dictionary) -> bool: return p.missao == id) \
				or str(progressao.call("estado_da_missao", id)) != Missoes.DISPONIVEL or not id in Missoes.proximas(progressao):
			continue
		var antes := str(Missoes.dados(id).get("depois_de", ""))
		if not antes.is_empty() and str(progressao.call("estado_da_missao", antes)) != Missoes.ENTREGUE:
			continue                          # a cena automática segue a ordem da história (aceitar pela janela é livre)
		var tipo := str(Missoes.dados(id).get("npc", ""))
		for n in j.get_tree().get_nodes_in_group("npc"):
			if str(n.get("tipo")) == tipo and n is Node3D and (n as Node3D).global_position.distance_to(j.global_position) <= RAIO_DA_CHEGADA:
				_fila.append({"missao": id, "ato": CenaDeMissao.OFERTA, "desde": _relogio})
				break


func pendentes() -> Array[Dictionary]:
	return _fila.duplicate()


## Há cena de missão na fila ou tocando? Outros eventos que tomam a tela (a chegada do Buggy) esperam por ela.
static func ocupado(arvore: SceneTree) -> bool:
	var n := arvore.get_first_node_in_group(GRUPO) if arvore != null else null
	return n != null and (not n.get("_fila").is_empty() or (n.get("cena") != null and n.get("cena").rodando()))


func _tentar_tocar() -> void:
	_fila = _fila.filter(func(p: Dictionary) -> bool: return _relogio - float(p.desde) <= ESPERA_MAXIMA)
	if _fila.is_empty() or _relogio - float(_fila[0].desde) < RESPIRO or not pode_tocar():
		return
	var p: Dictionary = _fila.pop_front()
	if bool(tocador.call(str(p.missao), str(p.ato))) and p.ato == CenaDeMissao.OFERTA and p.missao in OFERTA_AO_CHEGAR:
		# Vista só quando TOCOU (pedido vencido volta a valer na próxima chegada); gravada no save: não repete ao recarregar.
		var d: Dictionary = progressao.call("dados_de", SISTEMA)
		d["ofertas_vistas"] = (d.get("ofertas_vistas", []) as Array) + [p.missao]
		progressao.call("gravar_dados", SISTEMA, d)


## A vez de uma cena: nada de menu, outra cutscene ou jogador preso (duelo, cena, congelado).
func pode_tocar() -> bool:
	if (cena != null and cena.rodando()) or CenaCinematografica.alguma_rodando(get_tree()):
		return false
	if hud != null and hud.has_method("is_menu_open") and bool(hud.call("is_menu_open")):
		return false
	var j: Node = jogador_de.call() as Node if jogador_de.is_valid() else null
	if j == null:
		return false
	var treino := get_tree().get_first_node_in_group("treino_de_soco")
	if treino != null and treino.has_method("ativo") and bool(treino.call("ativo")):
		return false                                   # sessão de treino em andamento
	return not bool(j.get_meta("em_cena", false)) and not bool(j.get_meta("is_frozen", false))


func _tocar_cena(id: String, ato: String) -> bool:
	return cena != null and cena.tocar_missao(id, ato)
