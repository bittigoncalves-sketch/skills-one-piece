class_name ArcoDeLittleGarden
extends ArcoDeIlha
# ============================================================================
#  LITTLE GARDEN — o duelo de cem anos (11/12/2026; docs/LITTLE_GARDEN_PLANO.md). Mangá cap. 115–129.
#
#    1. `o_banquete_pre_historico` (Vivi) — E no acampamento: a carne de dinossauro      → `banquete`
#    2. `o_duelo_de_elbaf` (Vivi)         — Dorry e Brogy no vale (dois chefes)           → `duelo_de_elbaf` (2)
#    3. `a_cera_do_mr_3` (Vivi)           — Mr. 3 no pântano, com dois agentes            → `mr_3`
#    4. `a_paz_dos_gigantes` (Vivi)       — E no acampamento: o brinde                    → `paz_dos_gigantes`
#    5. `rumo_a_drum` (Vivi)              — E na ponta do píer                            → `partida_de_little_garden`
#  O Mr. 3 usa provisoriamente o modelo do Mr. 1 (sem modelo próprio ainda; folha L3 do Codex).
# ============================================================================

const CENTRO := Vector3(7500, 0, 1200)
const CAMPO := Vector2(-10, 20)
const VALE := Vector2(0, -40)
const PANTANO := Vector2(60, -22)
const CHEGADA := 36.0
const DESISTE := 150.0
const FACCAO := "raid:baroque"
const M1 := "o_banquete_pre_historico"
const M2 := "o_duelo_de_elbaf"
const M3 := "a_cera_do_mr_3"
const M4 := "a_paz_dos_gigantes"
const M5 := "rumo_a_drum"
const VIDA_GIGANTE := 2.2
const VIDA_MR3 := 3.0
const NIVEL_DE_REFERENCIA := 23

var ponta_do_pier: Vector3


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	ponta_do_pier = CENTRO + Vector3(0, 0.7, 168)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "lgd_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			ponta_do_pier = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + maxf(t.x, t.z) * 0.5 - 1.5)
	for d: Array in [["campo", CAMPO], ["vale", VALE], ["pantano", PANTANO]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("pier", ponta_do_pier, true)


func _ready() -> void:
	name = "ArcoDeLittleGarden"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 260.0:
		return
	medir_pontos(j)
	for d: Array in [[M1, "campo"], [M4, "campo"], [M5, "pier"]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 2.6, _aceita(str(d[0])) and not cena.rodando())
	var luta := _luta_ativa()
	Marcador.marcar(_pontos[luta[1]] if luta[0] != "" else _pontos["vale"], luta[0] if luta[0] != "" else M2, 1.0, luta[0] != "" and inimigos.is_empty())
	_cuidar_dos_inimigos(j, delta)


## [missão, ponto] da luta em aberto; ["", ""] se não há.
func _luta_ativa() -> Array:
	if _aceita(M2):
		return [M2, "vale"]
	if _aceita(M3):
		return [M3, "pantano"]
	return ["", ""]


func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M1, "campo", "E — comer com os gigantes"], [M4, "campo", "E — brindar com os gigantes"], [M5, "pier", "E — zarpar para Drum"]]:
		if _aceita(str(d[0])) and _plano(j.global_position).distance_to(_plano(ponto(str(d[1])))) < ALCANCE + 1.5:
			return {"missao": str(d[0]), "dica": str(d[2])}
	return {}


func realizar(missao: String) -> bool:
	if not _aceita(missao):
		return false
	match missao:
		M1:
			progressao.contar_abate("banquete")
			tocar(_planos_banquete(ponto("campo")))
		M4:
			progressao.contar_abate("paz_dos_gigantes")
			tocar(_planos_paz(ponto("campo")))
		M5:
			progressao.contar_abate("partida_de_little_garden")
			tocar(_planos_partida(ponta_do_pier))
		_:
			return false
	return true


# ------------------------------------------------------------------ as lutas
func _cuidar_dos_inimigos(j: Node3D, delta: float) -> void:
	podar_inimigos()
	var luta := _luta_ativa()
	if luta[0] == "" or _plano(j.global_position).distance_to(_plano(ponto(luta[1]))) > DESISTE:
		sumir_inimigos()
		return
	if not inimigos.is_empty() or cena.rodando() or not medido(luta[1]):
		return
	if _plano(j.global_position).distance_to(_plano(ponto(luta[1]))) <= CHEGADA:
		chamar(luta[0])


func chamar(missao: String) -> Array[PersonagemMinePiece]:
	if missao == M2:
		var e := ponto("vale")
		nascer("mp_dorry", "Dorry", e + Vector3(-6, 0, 0), missao, FACCAO, true, VIDA_GIGANTE, PI)
		nascer("mp_brogy", "Brogy", e + Vector3(6, 0, 0), missao, FACCAO, true, VIDA_GIGANTE, PI)
		_avisar("Dorry e Brogy! Cem anos de duelo — e agora são dois contra você!")
	elif missao == M3:
		var e := ponto("pantano")
		nascer("mp_mr_1", "Mr. 3", e, missao, FACCAO, true, VIDA_MR3, 0.0, "pi_mr_3_ref")
		for k in 2:
			nascer("mp_pirate_pirate%d" % (3 + k), "Agente da Baroque", e + Vector3(-5.0 + k * 10.0, 0, 6), missao, FACCAO, false, 1.4, 0.0)
		_avisar("MR. 3! Cuidado com a cera!")
	return inimigos


func _chefe_caiu(missao: String) -> void:
	if missao == M2:
		progressao.contar_abate("duelo_de_elbaf")
	elif missao == M3:
		progressao.contar_abate("mr_3")
		_avisar("Mr. 3 caiu!")


# ------------------------------------------------------------------ roteiros
func _planos_banquete(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(-8, 4, 9), "para": p + Vector3(0, 1.6, 0), "fade_in": 0.5,
			"legenda": _legenda("Vivi", "\"Esta carne é de um bicho que sumiu há milhões de anos... e é a melhor que já comi.\"")},
		{"dur": 3.4, "de": p + Vector3(10, 14, 18), "para": p + Vector3(0, 2, -20),
			"legenda": _legenda("", "Little Garden: onde o tempo parou — e onde dois gigantes lutam há cem anos.")},
	]


func _planos_paz(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 4, 8), "para": p + Vector3(0, 2.4, 0), "fade_in": 0.5,
			"legenda": _legenda("Dorry", "\"Cem anos de duelo... e foi um bando de humanos que me deu um motivo para rir.\"")},
		{"dur": 3.4, "de": p + Vector3(-9, 6, -6), "para": p + Vector3(0, 2.4, 0),
			"legenda": _legenda("Brogy", "\"GABABABABA! Brindem conosco, pequenos!\"")},
	]


func _planos_partida(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 8), "para": p + Vector3(0, 1.5, -4), "fade_in": 0.6,
			"legenda": _legenda("Vivi", "\"A Nami está queimando de febre. Precisamos de um médico, depressa!\"")},
		{"dur": 3.6, "de": p + Vector3(-8, 6, -4), "para": p + Vector3(0, 2, 20),
			"legenda": _legenda("", "O Log Pose aponta para uma ilha de inverno eterno: Drum.")},
	]
