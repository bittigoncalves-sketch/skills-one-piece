class_name ArcoDeJaya
extends ArcoDeIlha
# ============================================================================
#  JAYA — a cidade onde sonhar é motivo de riso (11/12/2026; docs/JAYA_PLANO.md). Mangá cap. 218–236, em 5 missões.
#
#    1. `a_cidade_de_mock` (Cricket)        — E em Mock Town: o bar e os piratas que zombam do sonho   → `mock_town`
#    2. `o_cacador_de_sonhos` (Cricket)     — Bellamy e seu bando                                       → `bellamy`
#    3. `a_historia_de_noland` (Cricket)    — E na ruína da cidade de ouro                             → `noland`
#    4. `o_sino_dourado` (Cricket)          — E no penhasco: tocar o sino de Noland                    → `sino`
#    5. `rumo_ao_ceu` (Cricket)             — E na ponta do píer                                       → `partida_de_jaya`
#  O Bellamy usa o modelo `mp_bellamy_grand_line`; os capangas, os piratas do catálogo.
# ============================================================================

const CENTRO := Vector3(9900, 0, 1200)
const VILA := Vector2(0, 40)
const RUINAS := Vector2(-85, -30)
const SINO := Vector2(95, -50)
const CHEGADA := 40.0
const DESISTE := 160.0
const FACCAO := "raid:bellamy"
const M1 := "a_cidade_de_mock"
const M2 := "o_cacador_de_sonhos"
const M3 := "a_historia_de_noland"
const M4 := "o_sino_dourado"
const M5 := "rumo_ao_ceu"
const VIDA_BELLAMY := 3.4
const NIVEL_DE_REFERENCIA := 29

var ponta_do_pier: Vector3


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	ponta_do_pier = CENTRO + Vector3(0, 0.7, 178)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "jy_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			ponta_do_pier = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + maxf(t.x, t.z) * 0.5 - 1.5)
	for d: Array in [["vila", VILA], ["ruinas", RUINAS], ["sino", SINO]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("pier", ponta_do_pier, true)


func _ready() -> void:
	name = "ArcoDeJaya"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(_delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 280.0:
		return
	medir_pontos(j)
	for d: Array in [[M1, "vila"], [M3, "ruinas"], [M4, "sino"], [M5, "pier"]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 2.6, _aceita(str(d[0])) and not cena.rodando())
	Marcador.marcar(_pontos["vila"], M2, 1.0, _aceita(M2) and inimigos.is_empty())
	_cuidar_dos_inimigos(j)


func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M1, "vila", "E — entrar no bar"], [M3, "ruinas", "E — olhar a ruína"], [M4, "sino", "E — tocar o sino"], [M5, "pier", "E — zarpar"]]:
		if _aceita(str(d[0])) and _plano(j.global_position).distance_to(_plano(ponto(str(d[1])))) < ALCANCE + 1.5:
			return {"missao": str(d[0]), "dica": str(d[2])}
	return {}


func realizar(missao: String) -> bool:
	if not _aceita(missao):
		return false
	match missao:
		M1:
			progressao.contar_abate("mock_town")
			tocar(_planos_bar(ponto("vila")))
		M3:
			progressao.contar_abate("noland")
			tocar(_planos_noland(ponto("ruinas")))
		M4:
			progressao.contar_abate("sino")
			tocar(_planos_sino(ponto("sino")))
		M5:
			progressao.contar_abate("partida_de_jaya")
			tocar(_planos_partida(ponta_do_pier))
		_:
			return false
	return true


# ------------------------------------------------------------------ a luta
func _cuidar_dos_inimigos(j: Node3D) -> void:
	podar_inimigos()
	if not _aceita(M2) or _plano(j.global_position).distance_to(_plano(ponto("vila"))) > DESISTE:
		sumir_inimigos()
		return
	if not inimigos.is_empty() or cena.rodando() or not medido("vila"):
		return
	if _plano(j.global_position).distance_to(_plano(ponto("vila"))) <= CHEGADA:
		chamar(M2)


func chamar(missao: String) -> Array[PersonagemMinePiece]:
	var e := ponto("vila")
	nascer("mp_bellamy_grand_line", "Bellamy, o Hiena", e, missao, FACCAO, true, VIDA_BELLAMY, 0.0)
	for k in 3:
		nascer("mp_pirate_pirate%d" % (3 + k), "Pirata de Bellamy", e + Vector3(-8.0 + k * 8.0, 0, 7), missao, FACCAO, false, 1.4, 0.0)
	_avisar("BELLAMY! Quem sonha, para ele, é piada!")
	return inimigos


func _chefe_caiu(missao: String) -> void:
	if missao == M2:
		progressao.contar_abate("bellamy")
		_avisar("Bellamy caiu!")


# ------------------------------------------------------------------ roteiros
func _planos_bar(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(-8, 4, 10), "para": p + Vector3(0, 2, 0), "fade_in": 0.5,
			"legenda": _legenda("Cricket", "\"Jaya! Cidade de piratas que riem de quem sonha. Tomem cuidado com a língua... e com a espada.\"")},
		{"dur": 3.4, "de": p + Vector3(10, 12, 16), "para": p + Vector3(0, 2, -20),
			"legenda": _legenda("", "Em Mock Town, o ouro vale mais que um sonho. Em algum lugar, há uma ilha no céu.")},
	]


func _planos_noland(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.8, "de": p + Vector3(-8, 5, 10), "para": p + Vector3(0, 2, 0), "fade_in": 0.6,
			"legenda": _legenda("Cricket", "\"Aqui ficava a cidade de ouro de Noland. O mar a engoliu — mas ele nunca mentiu.\"")},
		{"dur": 3.6, "de": p + Vector3(8, 4, 8), "para": p + Vector3(0, 3, 0),
			"legenda": _legenda("", "Quatrocentos anos depois, o sino de Noland ainda espera alguém que ouse acreditar.")},
	]


func _planos_sino(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 10), "para": p + Vector3(0, 4, 0), "fade_in": 0.5,
			"legenda": _legenda("Cricket", "\"Toquem o sino. Que o céu ouça: a ilha existe, e estamos indo!\"")},
		{"dur": 3.4, "de": p + Vector3(-4, 2, 6), "para": p + Vector3(0, 12, -10),
			"legenda": _legenda("", "DONG... DONG... O som sobe sobre as nuvens, onde alguém escuta.")},
	]


func _planos_partida(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 8), "para": p + Vector3(0, 1.5, -4), "fade_in": 0.6,
			"legenda": _legenda("Cricket", "\"Rumo ao Knock Up Stream! É sonho de ir aonde ninguém foi!\"")},
		{"dur": 3.6, "de": p + Vector3(-8, 6, -4), "para": p + Vector3(0, 12, 20),
			"legenda": _legenda("", "Uma coluna de água sobe ao céu. A próxima ilha mora entre as nuvens.")},
	]
