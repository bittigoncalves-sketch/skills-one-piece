class_name ArcoDeAmazonLily
extends ArcoDeIlha
# ============================================================================
#  AMAZON LILY — a ilha-selva (11/12/2026; docs/AMAZON_LILY_PLANO.md). 5 missões:
#    1. `a_ilha_da_selva` (E na selva)   2. `as_guardas_da_selva` (capitã + 3 guardas)
#    3. `a_vila_nas_arvores` (E)   4. `a_arena_da_ilha` (E)   5. `rumo_ao_mar_aberto` (E no cais)
#  Só ambiente e inimigos de catálogo (`mp_pirate_*`); sem modelar personagens do mangá.
# ============================================================================

const CENTRO := Vector3(14700, 0, 1200)
const VILA := Vector2(0, 40)
const VILA_ARVORES := Vector2(-85, -30)
const ARENA := Vector2(95, -50)
const CHEGADA := 40.0
const DESISTE := 160.0
const FACCAO := "raid:guardas_da_selva"
const M1 := "a_ilha_da_selva"
const M2 := "as_guardas_da_selva"
const M3 := "a_vila_nas_arvores"
const M4 := "a_arena_da_ilha"
const M5 := "rumo_ao_mar_aberto"
const VIDA_CHEFE := 3.0
const NIVEL_DE_REFERENCIA := 35

var cais_sul: Vector3


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	cais_sul = CENTRO + Vector3(0, 0.7, 168)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "am_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			cais_sul = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + maxf(t.x, t.z) * 0.5 - 1.5)
	for d: Array in [["vila", VILA], ["vila_arvores", VILA_ARVORES], ["arena", ARENA]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("cais", cais_sul, true)


func _ready() -> void:
	name = "ArcoDeAmazonLily"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(_delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 280.0:
		return
	medir_pontos(j)
	for d: Array in [[M1, "vila"], [M3, "vila_arvores"], [M4, "arena"], [M5, "cais"]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 2.6, _aceita(str(d[0])) and not cena.rodando())
	Marcador.marcar(_pontos["vila"], M2, 1.0, _aceita(M2) and inimigos.is_empty())
	_cuidar_dos_inimigos(j)


func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M1, "vila", "E — entrar na selva"], [M3, "vila_arvores", "E — subir à vila nas árvores"], [M4, "arena", "E — entrar na arena"], [M5, "cais", "E — zarpar"]]:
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
			progressao.contar_abate("vila_arvores")
			tocar(_planos_vila_arvores(ponto("vila_arvores")))
		M4:
			progressao.contar_abate("arena")
			tocar(_planos_arena(ponto("arena")))
		M5:
			progressao.contar_abate("partida_amazon")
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
	nascer("mp_pirate_pirate2", "Capitã das Guardas", e, missao, FACCAO, true, VIDA_CHEFE, 0.0)
	for k in 3:
		nascer("mp_pirate_pirate%d" % (3 + k), "Guarda", e + Vector3(-8.0 + k * 8.0, 0, 7), missao, FACCAO, false, 1.4, 0.0)
	_avisar("NINGUÉM PASSA PELA SELVA!")
	return inimigos


func _chefe_caiu(missao: String) -> void:
	if missao == M2:
		progressao.contar_abate("guardas")
		_avisar("O capitão caiu!")


# ------------------------------------------------------------------ roteiros
func _planos_chegada(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(-8, 4, 10), "para": p + Vector3(0, 2, 0), "fade_in": 0.5,
			"legenda": _legenda("Morador", "\"Folhas gigantes fecham o céu.\"")},
		{"dur": 3.4, "de": p + Vector3(10, 12, 16), "para": p + Vector3(0, 2, -20),
			"legenda": _legenda("", "Pássaros gritam ao longe.")},
	]


func _planos_vila_arvores(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.8, "de": p + Vector3(-8, 5, 10), "para": p + Vector3(0, 4, 0), "fade_in": 0.6,
			"legenda": _legenda("Morador", "\"A vila fica nas copas, ligada por pontes de corda.\"")},
		{"dur": 3.6, "de": p + Vector3(8, 4, 8), "para": p + Vector3(0, 6, 0),
			"legenda": _legenda("", "As pontes balançam com o vento.")},
	]


func _planos_arena(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 10), "para": p + Vector3(0, 3, 0), "fade_in": 0.5,
			"legenda": _legenda("Morador", "\"A arena fica no centro da ilha.\"")},
		{"dur": 3.4, "de": p + Vector3(-4, 2, 6), "para": p + Vector3(0, 8, -10),
			"legenda": _legenda("", "Estátuas de serpente guardam as bancadas.")},
	]


func _planos_partida(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 8), "para": p + Vector3(0, 1.5, -4), "fade_in": 0.6,
			"legenda": _legenda("Morador", "\"Hora de partir.\"")},
		{"dur": 3.6, "de": p + Vector3(-8, 6, -4), "para": p + Vector3(0, 12, 20),
			"legenda": _legenda("", "A maré está boa.")},
	]
