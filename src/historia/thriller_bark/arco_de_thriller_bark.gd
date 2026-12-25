class_name ArcoDeThrillerBark
extends ArcoDeIlha
# ============================================================================
#  THRILLER BARK — o navio-ilha nublado (11/12/2026; docs/THRILLER_BARK_PLANO.md). 5 missões:
#    1. `a_nevoa_sobre_o_mar` (E na proa)   2. `o_cemiterio_inquieto` (capitão + 3 guardas)
#    3. `a_mansao_gotica` (E)   4. `o_salao_das_sombras` (E)   5. `rumo_a_luz_do_sol` (E no cais)
#  Só ambiente e inimigos de catálogo (`mp_pirate_*`); sem modelar personagens do mangá.
# ============================================================================

const CENTRO := Vector3(13100, 0, 1200)
const VILA := Vector2(0, 40)
const MANSAO := Vector2(-85, -30)
const SALAO := Vector2(95, -50)
const CHEGADA := 40.0
const DESISTE := 160.0
const FACCAO := "raid:mortos_vivos"
const M1 := "a_nevoa_sobre_o_mar"
const M2 := "o_cemiterio_inquieto"
const M3 := "a_mansao_gotica"
const M4 := "o_salao_das_sombras"
const M5 := "rumo_a_luz_do_sol"
const VIDA_CHEFE := 3.0
const NIVEL_DE_REFERENCIA := 35

var cais_sul: Vector3


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	cais_sul = CENTRO + Vector3(0, 0.7, 168)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "tb_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			cais_sul = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + maxf(t.x, t.z) * 0.5 - 1.5)
	for d: Array in [["vila", VILA], ["mansao", MANSAO], ["salao", SALAO]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("cais", cais_sul, true)


func _ready() -> void:
	name = "ArcoDeThrillerBark"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(_delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 280.0:
		return
	medir_pontos(j)
	for d: Array in [[M1, "vila"], [M3, "mansao"], [M4, "salao"], [M5, "cais"]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 2.6, _aceita(str(d[0])) and not cena.rodando())
	Marcador.marcar(_pontos["vila"], M2, 1.0, _aceita(M2) and inimigos.is_empty())
	_cuidar_dos_inimigos(j)


func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M1, "vila", "E — chegar à proa"], [M3, "mansao", "E — entrar na mansão"], [M4, "salao", "E — entrar no salão"], [M5, "cais", "E — zarpar"]]:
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
			progressao.contar_abate("mansao")
			tocar(_planos_mansao(ponto("mansao")))
		M4:
			progressao.contar_abate("salao")
			tocar(_planos_salao(ponto("salao")))
		M5:
			progressao.contar_abate("partida_thriller")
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
	nascer("mp_pirate_pirate2", "Capitão do Cemitério", e, missao, FACCAO, true, VIDA_CHEFE, 0.0)
	for k in 3:
		nascer("mp_pirate_pirate%d" % (3 + k), "Guarda", e + Vector3(-8.0 + k * 8.0, 0, 7), missao, FACCAO, false, 1.4, 0.0)
	_avisar("NINGUÉM PASSA PELO CEMITÉRIO!")
	return inimigos


func _chefe_caiu(missao: String) -> void:
	if missao == M2:
		progressao.contar_abate("guardas")
		_avisar("O capitão caiu!")


# ------------------------------------------------------------------ roteiros
func _planos_chegada(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(-8, 4, 10), "para": p + Vector3(0, 2, 0), "fade_in": 0.5,
			"legenda": _legenda("Morador", "\"Um navio do tamanho de uma ilha, coberto de névoa.\"")},
		{"dur": 3.4, "de": p + Vector3(10, 12, 16), "para": p + Vector3(0, 2, -20),
			"legenda": _legenda("", "A névoa engole todo som.")},
	]


func _planos_mansao(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.8, "de": p + Vector3(-8, 5, 10), "para": p + Vector3(0, 4, 0), "fade_in": 0.6,
			"legenda": _legenda("Morador", "\"A mansão fica no alto, de janelas acesas.\"")},
		{"dur": 3.6, "de": p + Vector3(8, 4, 8), "para": p + Vector3(0, 6, 0),
			"legenda": _legenda("", "Os degraus rangem sob os pés.")},
	]


func _planos_salao(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 10), "para": p + Vector3(0, 3, 0), "fade_in": 0.5,
			"legenda": _legenda("Morador", "\"O salão central guarda o que a névoa esconde.\"")},
		{"dur": 3.4, "de": p + Vector3(-4, 2, 6), "para": p + Vector3(0, 8, -10),
			"legenda": _legenda("", "As sombras parecem se mexer.")},
	]


func _planos_partida(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 8), "para": p + Vector3(0, 1.5, -4), "fade_in": 0.6,
			"legenda": _legenda("Morador", "\"Acabou a escuridão. Hora de partir.\"")},
		{"dur": 3.6, "de": p + Vector3(-8, 6, -4), "para": p + Vector3(0, 12, 20),
			"legenda": _legenda("", "Sol no horizonte, enfim.")},
	]
