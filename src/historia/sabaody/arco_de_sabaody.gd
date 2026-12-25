class_name ArcoDeSabaody
extends ArcoDeIlha
# ============================================================================
#  SABAODY — o arquipélago dos mangues (11/12/2026; docs/SABAODY_PLANO.md). 5 missões:
#    1. `a_floresta_de_bolhas` (E no manguezal)   2. `os_cacadores_do_arquipelago` (capitão + 3 guardas)
#    3. `a_casa_de_leilao` (E)   4. `o_cais_dos_navios_cobertos` (E)   5. `rumo_ao_fundo_do_mar` (E no cais)
#  Só ambiente e inimigos de catálogo (`mp_pirate_*`); sem modelar personagens do mangá.
# ============================================================================

const CENTRO := Vector3(13900, 0, 1200)
const VILA := Vector2(0, 40)
const LEILAO := Vector2(-85, -30)
const CAIS_COBERTO := Vector2(95, -50)
const CHEGADA := 40.0
const DESISTE := 160.0
const FACCAO := "raid:cacadores"
const M1 := "a_floresta_de_bolhas"
const M2 := "os_cacadores_do_arquipelago"
const M3 := "a_casa_de_leilao"
const M4 := "o_cais_dos_navios_cobertos"
const M5 := "rumo_ao_fundo_do_mar"
const VIDA_CHEFE := 3.0
const NIVEL_DE_REFERENCIA := 35

var cais_sul: Vector3


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	cais_sul = CENTRO + Vector3(0, 0.7, 168)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "sb_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			cais_sul = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + maxf(t.x, t.z) * 0.5 - 1.5)
	for d: Array in [["vila", VILA], ["leilao", LEILAO], ["cais_coberto", CAIS_COBERTO]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("cais", cais_sul, true)


func _ready() -> void:
	name = "ArcoDeSabaody"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(_delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 280.0:
		return
	medir_pontos(j)
	for d: Array in [[M1, "vila"], [M3, "leilao"], [M4, "cais_coberto"], [M5, "cais"]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 2.6, _aceita(str(d[0])) and not cena.rodando())
	Marcador.marcar(_pontos["vila"], M2, 1.0, _aceita(M2) and inimigos.is_empty())
	_cuidar_dos_inimigos(j)


func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M1, "vila", "E — entrar no manguezal"], [M3, "leilao", "E — entrar na casa de leilão"], [M4, "cais_coberto", "E — ver os navios cobertos"], [M5, "cais", "E — zarpar"]]:
		if _aceita(str(d[0])) and _plano(j.global_position).distance_to(_plano(ponto(str(d[1])))) < ALCANCE + 1.5:
			return {"missao": str(d[0]), "dica": str(d[2])}
	return {}


func realizar(missao: String) -> bool:
	if not _aceita(missao):
		return false
	match missao:
		M1:
			progressao.contar_abate("chegada_ilha")
			tocar(_planos_chegada(ponto("vila")))
		M3:
			progressao.contar_abate("leilao")
			tocar(_planos_leilao(ponto("leilao")))
		M4:
			progressao.contar_abate("cais_coberto")
			tocar(_planos_cais_coberto(ponto("cais_coberto")))
		M5:
			progressao.contar_abate("partida_sabaody")
			tocar(_planos_partida(cais_sul))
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
	nascer("mp_pirate_pirate2", "Capitão dos Caçadores", e, missao, FACCAO, true, VIDA_CHEFE, 0.0)
	for k in 3:
		nascer("mp_pirate_pirate%d" % (3 + k), "Guarda", e + Vector3(-8.0 + k * 8.0, 0, 7), missao, FACCAO, false, 1.4, 0.0)
	_avisar("NINGUÉM PASSA PELO MANGUEZAL!")
	return inimigos


func _chefe_caiu(missao: String) -> void:
	if missao == M2:
		progressao.contar_abate("guardas")
		_avisar("O capitão caiu!")


# ------------------------------------------------------------------ roteiros
func _planos_chegada(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(-8, 4, 10), "para": p + Vector3(0, 2, 0), "fade_in": 0.5,
			"legenda": _legenda("Morador", "\"Árvores-torre e bolhas que sobem das raízes.\"")},
		{"dur": 3.4, "de": p + Vector3(10, 12, 16), "para": p + Vector3(0, 2, -20),
			"legenda": _legenda("", "Bolhas estouram em silêncio.")},
	]


func _planos_leilao(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.8, "de": p + Vector3(-8, 5, 10), "para": p + Vector3(0, 4, 0), "fade_in": 0.6,
			"legenda": _legenda("Morador", "\"A casa de leilão fica no bairro alto.\"")},
		{"dur": 3.6, "de": p + Vector3(8, 4, 8), "para": p + Vector3(0, 6, 0),
			"legenda": _legenda("", "Há dinheiro demais circulando aqui.")},
	]


func _planos_cais_coberto(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 10), "para": p + Vector3(0, 3, 0), "fade_in": 0.5,
			"legenda": _legenda("Morador", "\"Os navios cobertos esperam a maré.\"")},
		{"dur": 3.4, "de": p + Vector3(-4, 2, 6), "para": p + Vector3(0, 8, -10),
			"legenda": _legenda("", "As bolhas brilham ao sol.")},
	]


func _planos_partida(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 8), "para": p + Vector3(0, 1.5, -4), "fade_in": 0.6,
			"legenda": _legenda("Morador", "\"Hora de mergulhar.\"")},
		{"dur": 3.6, "de": p + Vector3(-8, 6, -4), "para": p + Vector3(0, 12, 20),
			"legenda": _legenda("", "O fundo do mar espera.")},
	]
