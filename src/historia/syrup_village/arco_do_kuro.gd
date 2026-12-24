class_name ArcoDoKuro
extends ArcoDeIlha
# ============================================================================
#  VILA SYRUP — O ARCO DO KURO (10/12/2026; docs/SYRUP_VILLAGE_PLANO.md). Mangá cap. 23–41.
#
#  Seis missões em cadeia (missoes.gd), na ilha `ilha_syrup`:
#    1. `o_mentiroso` (Usopp)        — E no portão da mansão                                   → `ouvir_a_historia`
#    2. `o_plano_do_mordomo` (Usopp) — E no alto da ladeira: Klahadore e Jango na praia         → `ouvir_o_plano`
#    3. `a_ladeira` (Usopp)          — TRÊS LEVAS sobem a ladeira; a última traz o JANGO        → `jango`
#    4. `os_gatos_de_guarda` (Merry) — Sham e Buchi, dois chefes, na estrada da mansão          → `gatos_negros` (2)
#    5. `o_capitao_kuro` (Kaya)      — KURO no jardim                                           → `kuro`
#    6. `o_going_merry` (Merry)      — E na ponta do píer: o navio                              → `partida_de_syrup`
#    Se a Kaya morrer (crise `syrup_kaya`, src/historia/consequencias/): a 5 se perde, o Merry dá `a_vinganca_de_merry` (Kuro +30 %) e a partida
#    dá só a rota; no lugar da Kaya fica um túmulo.
#  Inimigos: IA e técnicas do mod (`ArcoDeIlha.nascer`).
#  GATILHO: folhas S1–S5 do Codex → mansão, casas, Going Merry e personagens próprios (e o Usopp na tripulação, com corpo animado).
# ============================================================================

const CENTRO := Vector3(4420, 0, -1050)           # centro da placa (gerar_ilha_syrup.gd)
const PORTAO := Vector2(-78, -34)                 # o portão da mansão (a leste do jardim)
const FALESIA := Vector2(0, -112)                 # o alto da ladeira
const LADEIRA := Vector2(0, -150)                 # o meio da rampa
const PRAIA := Vector2(0, -192)
const ESTRADA := Vector2(-56, -33)
const JARDIM := Vector2(-106, -34)
const CHEGADA := 42.0
const DESISTE := 130.0
const FACCAO := "raid:gatos_negros"
const M1 := "o_mentiroso"
const M2 := "o_plano_do_mordomo"
const M3 := "a_ladeira"
const M4 := "os_gatos_de_guarda"
const M5 := "o_capitao_kuro"
const M6 := "o_going_merry"
const M_VINGANCA := "a_vinganca_de_merry"
const CRISE := "syrup_kaya"
const RAIO_DA_CENA := 180.0                      # < `DISTANCIA_DE_ABANDONO`: quem abandonou vê a cena na volta, não em alto-mar
const Consequencias := preload("res://src/historia/consequencias/regras.gd")
const Tumulo := preload("res://src/historia/consequencias/tumulo.gd")
const LUTAS := [[M3, "ladeira"], [M4, "estrada"], [M5, "jardim"], [M_VINGANCA, "jardim"]]
## Calibração inicial: o jogador chega por volta do nível 11 (31 mil de XP só em Orange Town).
const VIDA_JANGO := 3.0                           # × 120 = 360
const VIDA_GATOS := 2.5                           # × 90 e × 100
const VIDA_KURO := 3.2                            # × 180 = 576
const VIDA_KURO_VINGANCA := 4.16                  # +30 % = 749, preso ao teto de 700 dos chefes
const NIVEL_DE_REFERENCIA := 11
const LEVAS := [4, 5, 3]                          # capangas por leva; a última vem com o Jango
const PAUSA_ENTRE_LEVAS := 3.0

var ponta_do_pier: Vector3
var leva := 0                                     # quantas levas já subiram (0 = nenhuma)
var _proxima_leva := 0.0
var _criancas_postas := false
var _lugar_da_kaya := Transform3D(Basis(), CENTRO + Vector3(JARDIM.x, 3.0, JARDIM.y))      # onde fica o túmulo
var _tumulo: Node3D


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	ponta_do_pier = CENTRO + Vector3(20, 2.7, 248)
	var lugar: Variant = Tumulo.lugar(pecas, bib, "npc_kaya")
	if lugar != null:
		_lugar_da_kaya = lugar
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "sy_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			ponta_do_pier = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + t.z * 0.5 - 1.5)
	for d: Array in [["portao", PORTAO], ["falesia", FALESIA], ["ladeira", LADEIRA], ["praia", PRAIA], ["estrada", ESTRADA], ["jardim", JARDIM]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("pier", ponta_do_pier, true)


func _ready() -> void:
	name = "ArcoDoKuro"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(_delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 460.0:
		return
	_por_o_trio_do_usopp()
	medir_pontos(j)
	_cuidar_da_perda(j)
	for d: Array in [[M1, "portao", 2.6], [M2, "falesia", 2.6], [M6, "pier", 1.0]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), float(d[2]), _aceita(str(d[0])) and not cena.rodando())
	for d: Array in LUTAS:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 1.0, _aceita(str(d[0])) and inimigos.is_empty() and leva == 0)
	_cuidar_dos_inimigos(j)


## Ninjin, Piiman e Tamanegi ao lado do Usopp (o mapa gravado só tem o Usopp). Uma vez, quando ele já existe.
func _por_o_trio_do_usopp() -> void:
	if _criancas_postas:
		return
	for n in get_tree().get_nodes_in_group("npc"):
		var usopp := n as NpcDaIlha
		if usopp == null or usopp.tipo != "npc_usopp":
			continue
		_criancas_postas = true
		var i := 0
		for tipo: String in ["npc_ninjin", "npc_piiman", "npc_tamanegi"]:
			var c := NpcDaIlha.new()
			c.name = tipo
			c.tipo = tipo
			c.biblioteca = biblioteca
			c.position = usopp.position + usopp.basis * Vector3(-2.4 + 1.6 * i + (1.6 if i > 0 else 0.0), 0, -0.6)
			c.rotation.y = usopp.rotation.y
			usopp.get_parent().add_child(c)
			i += 1
		return


## A Kaya morreu: o túmulo fica onde ela estava, e a cena conta o que houve uma vez (na volta à ilha, se foi por abandono).
func _cuidar_da_perda(j: Node3D) -> void:
	if Consequencias.estado(progressao, CRISE) != Consequencias.PERDIDA:
		return
	if _tumulo == null:
		_tumulo = Tumulo.new("KAYA")
		add_child(_tumulo)
		_tumulo.global_transform = _lugar_da_kaya
	if not cena.rodando():
		_tumulo.visible = true                       # cena pulada no primeiro plano, onde ele fica escondido
	if Consequencias.falta_contar(progressao, CRISE) and medido("jardim") \
			and _plano(j.global_position).distance_to(_plano(_tumulo.global_position)) < RAIO_DA_CENA and j.get("morrendo") != true and not MorteDoJogador.na_tela(get_tree()) and not CenaCinematografica.alguma_rodando(get_tree()):
		Consequencias.marcar_contada(progressao, CRISE)
		tocar(_planos_perda(_tumulo.global_position))


# ------------------------------------------------------------------ interação
func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M1, "portao", "E — acompanhar o Usopp"], [M2, "falesia", "E — escutar da falésia"], [M6, "pier", "E — despedir-se de Syrup" if _sem_a_kaya() else "E — embarcar no Going Merry"]]:
		if _aceita(str(d[0])) and _plano(j.global_position).distance_to(_plano(ponto(str(d[1])))) < ALCANCE + 1.5:
			return {"missao": str(d[0]), "dica": str(d[2])}
	return {}


func realizar(missao: String) -> bool:
	if not _aceita(missao):
		return false
	match missao:
		M1:
			progressao.contar_abate("ouvir_a_historia")
			tocar(_planos_mansao(ponto("portao")))
		M2:
			progressao.contar_abate("ouvir_o_plano")
			tocar(_planos_plano(ponto("falesia"), ponto("praia")))
		M6:
			progressao.contar_abate("partida_de_syrup")
			tocar(_planos_partida_de_luto(ponta_do_pier) if _sem_a_kaya() else _planos_partida(ponta_do_pier))
		_:
			return false
	return true


# ------------------------------------------------------------------ as lutas
func luta_ativa() -> Array:
	for d: Array in LUTAS:
		if _aceita(str(d[0])):
			return d
	return ["", ""]


func _cuidar_dos_inimigos(j: Node3D) -> void:
	podar_inimigos()
	var luta := luta_ativa()
	if str(luta[0]) == "":
		sumir_inimigos()
		leva = 0
		return
	var longe := _plano(j.global_position).distance_to(_plano(ponto(str(luta[1]))))
	if longe > DESISTE:
		sumir_inimigos()
		leva = 0
		return
	if not inimigos.is_empty() or cena.rodando() or not medido(str(luta[1])) or longe > CHEGADA and leva == 0:
		_proxima_leva = _agora() + PAUSA_ENTRE_LEVAS
		return
	if leva > 0 and _agora() < _proxima_leva:
		return
	chamar(str(luta[0]))


func chamar(missao: String) -> Array[PersonagemMinePiece]:
	match missao:
		M3:
			_chamar_leva()
		M4:
			var e := ponto("estrada")
			nascer("mp_sham", "Sham", e + Vector3(0, 0, 4.0), missao, FACCAO, true, VIDA_GATOS)
			nascer("mp_buchi", "Buchi", e + Vector3(0, 0, -4.0), missao, FACCAO, true, VIDA_GATOS)
			_avisar("SHAM e BUCHI, os irmãos Nyaban!")
		M5:
			nascer("mp_kuro", "Kuro, o das Mil Estratégias", ponto("jardim"), missao, FACCAO, true, VIDA_KURO)
			_avisar("CAPITÃO KURO!")
		M_VINGANCA:
			nascer("mp_kuro", "Kuro, o das Mil Estratégias", ponto("jardim"), missao, FACCAO, true, VIDA_KURO_VINGANCA)
			_avisar("KURO ainda está na mansão!")
	return inimigos


## Uma leva sobe da praia para a rampa. Passou das três (o Jango já nasceu), nasce de novo só a última.
func _chamar_leva() -> void:
	var k := mini(leva, LEVAS.size() - 1)
	leva = k + 1
	var base := ponto("ladeira") + Vector3(0, 1.0, -14.0)
	var n: int = LEVAS[k]
	for i in n:
		var x := (float(i) - float(n - 1) * 0.5) * 3.2
		nascer("mp_pirate_pirate4" if i % 2 == 0 else "mp_pirate_pirate5", "Gato Negro", base + Vector3(x, 0, 0), M3, FACCAO)
	if leva == LEVAS.size():
		nascer("mp_jango", "Jango, o hipnotizador", base + Vector3(0, 0, -6.0), M3, FACCAO, true, VIDA_JANGO)
		_avisar("JANGO subiu com a última leva!")
	else:
		_avisar("Leva %d de %d subindo a ladeira!" % [leva, LEVAS.size()])


func _chefe_caiu(missao: String) -> void:
	match missao:
		M3:
			progressao.contar_abate("jango")
			_avisar("Jango caiu — a ladeira segurou!")
		M4:
			progressao.contar_abate("gatos_negros")
			_avisar("Um dos irmãos caiu!" if progressao.estado_da_missao(M4) != Missoes.PRONTA else "Os irmãos Nyaban caíram!")
		M5:
			progressao.contar_abate("kuro")
			_avisar("KURO CAIU! A Kaya e a vila estão salvas.")
		M_VINGANCA:
			progressao.contar_abate("kuro_vingado")
			_avisar("KURO CAIU. A Kaya foi vingada.")


func _agora() -> float:
	return Time.get_ticks_msec() / 1000.0


# ------------------------------------------------------------------ roteiros
func _ator(modelo: String, onde: Vector3, olhar: Vector3) -> Node3D:
	var a := _objeto(_modelo(modelo), onde)
	_encarar(a, olhar)
	return a


func _planos_mansao(p: Vector3) -> Array[Dictionary]:
	_morador("npc_usopp", p + Vector3(-3.0, 0, 1.5), p + Vector3(-8.0, 0, 0))
	_morador("npc_kaya", p + Vector3(-8.0, 0, 0), p + Vector3(-3.0, 0, 1.5))
	return [
		{"dur": 3.4, "de": p + Vector3(6, 4, 7), "para": p + Vector3(-5, 1.5, 0), "fade_in": 0.5,
			"legenda": _legenda("Usopp", "\"...e o peixe era tão grande que Liliput inteira passou o inverno comendo!\"")},
		{"dur": 3.4, "de": p + Vector3(-4, 2.2, 4), "para": p + Vector3(-8, 1.5, 0),
			"legenda": _legenda("Kaya", "\"Hahaha! E depois, Usopp? Conta mais!\"")},
		{"dur": 3.0, "de": p + Vector3(2, 3, -6), "para": p + Vector3(-6, 1.4, 0),
			"legenda": _legenda("", "Do segundo andar, um homem de óculos observa. E ajeita os óculos com a palma da mão.")},
	]


func _planos_plano(alto: Vector3, praia: Vector3) -> Array[Dictionary]:
	_ator("mp_kuro", praia + Vector3(-2.0, 0, 0), praia + Vector3(2.0, 0, 0))
	_ator("mp_jango", praia + Vector3(2.0, 0, 0), praia + Vector3(-2.0, 0, 0))
	return [
		{"dur": 3.6, "de": alto + Vector3(3, 4, 6), "para": praia + Vector3(0, 1.5, 0), "de_fim": alto + Vector3(1, 3, -6), "fade_in": 0.5,
			"legenda": _legenda("", "Na praia norte, o mordomo da mansão fala com um estranho de chapéu.")},
		{"dur": 3.8, "de": praia + Vector3(0, 2.2, 6), "para": praia + Vector3(-2, 1.7, 0),
			"legenda": _legenda("Kuro", "\"Ao amanhecer, seus homens atacam a vila. A herdeira morre no meio da confusão — depois de assinar.\"")},
		{"dur": 3.2, "de": praia + Vector3(4, 2.0, 3), "para": praia + Vector3(2, 1.7, 0),
			"legenda": _legenda("Jango", "\"Um, dois... Jango! Deixa a hipnose comigo, capitão.\"")},
	]


func _planos_partida(p: Vector3) -> Array[Dictionary]:
	_morador("npc_usopp", p + Vector3(1.4, 0, -2.0), p + Vector3(0, 0, -8.0))
	_morador("npc_kaya", p + Vector3(-1.0, 0, -8.0), p)
	_morador("npc_merry", p + Vector3(1.2, 0, -8.5), p)
	var navio := _objeto(_modelo("navio_going_merry"), Vector3(p.x - 14.0, 0.0, p.z + 4.0))
	var de_navio := (navio.global_position if navio != null else p)
	return [
		{"dur": 3.6, "de": p + Vector3(12, 6, 14), "para": de_navio + Vector3(0, 5, 0), "fade_in": 0.6,
			"legenda": _legenda("Merry", "\"Este é o Going Merry. Uma caravela pequena, mas de bom coração.\"")},
		{"dur": 3.4, "de": p + Vector3(4, 2.4, 2), "para": p + Vector3(1.4, 1.5, -2),
			"legenda": _legenda("Usopp", "\"Eu também vou me fazer ao mar. Um bravo guerreiro não fica na praia!\"")},
		{"dur": 3.8, "de": p + Vector3(0, 6, 12), "para": p + Vector3(0, 1.2, -8), "de_fim": p + Vector3(0, 10, 22),
			"legenda": _legenda("Kaya", "\"Voltem para me contar histórias. De verdade, desta vez.\"")},
	]


func _sem_a_kaya() -> bool:
	return Consequencias.npc_ausente(progressao, "npc_kaya")


func _planos_perda(p: Vector3) -> Array[Dictionary]:
	var jardim := ponto("jardim")
	var kuro := _ator("mp_kuro", jardim, jardim + Vector3(8, 0, 0))
	var merry := _morador("npc_merry", p + _lugar_da_kaya.basis * Vector3(0.9, 0, 2.6), p)
	# O túmulo fica no caminho do primeiro plano e o Kuro no do segundo: cada plano mostra só o que é dele.
	var mostrar := func(luto: bool) -> void:
		for par: Array in [[kuro, not luto], [merry, luto], [_tumulo, luto]]:
			if is_instance_valid(par[0]):
				(par[0] as Node3D).visible = par[1]
	return [
		{"dur": 3.6, "de": jardim + Vector3(7, 2.4, 4), "para": jardim + Vector3(0, 1.6, 0), "de_fim": jardim + Vector3(5, 2.0, 2.5), "fade_in": 0.8,
			"ao_entrar": mostrar.bind(false), "legenda": _legenda("Kuro", "\"Três anos de teatro. E ela assinou, sorrindo.\"")},
		{"dur": 4.2, "de": p + _lugar_da_kaya.basis * Vector3(3.5, 3.0, 6.0), "para": p + Vector3(0, 0.8, 0), "de_fim": p + _lugar_da_kaya.basis * Vector3(-1.8, 1.9, 4.6),
			"ao_entrar": mostrar.bind(true), "legenda": _legenda("Merry", "\"Ela queria ouvir mais uma história...\"")},
	]


func _planos_partida_de_luto(p: Vector3) -> Array[Dictionary]:
	_morador("npc_usopp", p + Vector3(1.4, 0, -2.0), p + Vector3(0, 0, -8.0))
	_morador("npc_merry", p + Vector3(0.0, 0, -8.0), p)
	return [
		{"dur": 3.6, "de": p + Vector3(5, 3.0, 2), "para": p + Vector3(0, 1.4, -8), "fade_in": 0.6,
			"legenda": _legenda("Merry", "\"Ela teria vindo acenar para vocês.\"")},
		{"dur": 3.8, "de": p + Vector3(4, 2.4, 2), "para": p + Vector3(1.4, 1.5, -2), "de_fim": p + Vector3(0, 8, 18),
			"legenda": _legenda("Usopp", "\"Vou contar a história dela em todos os mares. Essa, eu juro que é verdade.\"")},
	]
