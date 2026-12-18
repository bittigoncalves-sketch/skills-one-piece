class_name ArcoDeWater7
extends ArcoDeIlha
# ============================================================================
#  WATER 7 — a cidade dos canais (11/12/2026; docs/WATER7_PLANO.md). 5 missões:
#    1. `a_cidade_dos_canais` (E na praça)   2. `a_noite_dos_bandidos` (chefe + 3 capangas)
#    3. `o_estaleiro` (E)   4. `o_trem_do_mar` (E)   5. `rumo_a_nova_aventura` (E na doca)
#  Só ambiente e inimigos de catálogo (`mp_pirate_*`); sem modelar personagens do mangá.
# ============================================================================

const CENTRO := Vector3(11500, 0, 1200)
const VILA := Vector2(0, 40)
const ESTALEIRO := Vector2(-85, -30)
const TREM := Vector2(95, -50)
const CHEGADA := 40.0
const DESISTE := 160.0
const FACCAO := "raid:bandidos"
const M1 := "a_cidade_dos_canais"
const M2 := "a_noite_dos_bandidos"
const M3 := "o_estaleiro"
const M4 := "o_trem_do_mar"
const M5 := "rumo_a_nova_aventura"
const VIDA_CHEFE := 3.0
const NIVEL_DE_REFERENCIA := 33

var doca_sul: Vector3


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	doca_sul = CENTRO + Vector3(0, 0.7, 168)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "wt_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			doca_sul = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + maxf(t.x, t.z) * 0.5 - 1.5)
	for d: Array in [["vila", VILA], ["estaleiro", ESTALEIRO], ["trem", TREM]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("doca", doca_sul, true)


func _ready() -> void:
	name = "ArcoDeWater7"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(_delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 280.0:
		return
	medir_pontos(j)
	for d: Array in [[M1, "vila"], [M3, "estaleiro"], [M4, "trem"], [M5, "doca"]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 2.6, _aceita(str(d[0])) and not cena.rodando())
	Marcador.marcar(_pontos["vila"], M2, 1.0, _aceita(M2) and inimigos.is_empty())
	_cuidar_dos_inimigos(j)


func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M1, "vila", "E — entrar na praça"], [M3, "estaleiro", "E — ver o estaleiro"], [M4, "trem", "E — embarcar no trem"], [M5, "doca", "E — zarpar"]]:
		if _aceita(str(d[0])) and _plano(j.global_position).distance_to(_plano(ponto(str(d[1])))) < ALCANCE + 1.5:
			return {"missao": str(d[0]), "dica": str(d[2])}
	return {}


func realizar(missao: String) -> bool:
	if not _aceita(missao):
		return false
	match missao:
		M1:
			progressao.contar_abate("canais")
			tocar(_planos_canais(ponto("vila")))
		M3:
			progressao.contar_abate("estaleiro")
			tocar(_planos_estaleiro(ponto("estaleiro")))
		M4:
			progressao.contar_abate("trem")
			tocar(_planos_trem(ponto("trem")))
		M5:
			progressao.contar_abate("partida_water7")
			tocar(_planos_partida(doca_sul))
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
	nascer("mp_pirate_pirate2", "Chefe do Bando", e, missao, FACCAO, true, VIDA_CHEFE, 0.0)
	for k in 3:
		nascer("mp_pirate_pirate%d" % (3 + k), "Capanga", e + Vector3(-8.0 + k * 8.0, 0, 7), missao, FACCAO, false, 1.4, 0.0)
	_avisar("BANDIDOS! A cidade é nossa!")
	return inimigos


func _chefe_caiu(missao: String) -> void:
	if missao == M2:
		progressao.contar_abate("bandidos")
		_avisar("O chefe caiu!")


# ------------------------------------------------------------------ roteiros
func _planos_canais(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(-8, 4, 10), "para": p + Vector3(0, 2, 0), "fade_in": 0.5,
			"legenda": _legenda("Morador", "\"Water 7! Aqui a água é rua, e cada ponte tem sua história.\"")},
		{"dur": 3.4, "de": p + Vector3(10, 12, 16), "para": p + Vector3(0, 2, -20),
			"legenda": _legenda("", "Gôndolas cruzam os canais sob as pontes de pedra.")},
	]


func _planos_estaleiro(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.8, "de": p + Vector3(-8, 5, 10), "para": p + Vector3(0, 4, 0), "fade_in": 0.6,
			"legenda": _legenda("Morador", "\"O estaleiro é o coração da cidade. Os melhores navios saem daqui.\"")},
		{"dur": 3.6, "de": p + Vector3(8, 4, 8), "para": p + Vector3(0, 6, 0),
			"legenda": _legenda("", "Martelos ecoam entre cascos ainda sem nome.")},
	]


func _planos_trem(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 10), "para": p + Vector3(0, 3, 0), "fade_in": 0.5,
			"legenda": _legenda("Morador", "\"O trem do mar corre sobre os trilhos, rente às ondas. Embarque!\"")},
		{"dur": 3.4, "de": p + Vector3(-4, 2, 6), "para": p + Vector3(0, 8, -10),
			"legenda": _legenda("", "Tchuu-tchuu... a água corre dos dois lados do trilho.")},
	]


func _planos_partida(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 8), "para": p + Vector3(0, 1.5, -4), "fade_in": 0.6,
			"legenda": _legenda("Morador", "\"A água está calma. Boa hora para zarpar.\"")},
		{"dur": 3.6, "de": p + Vector3(-8, 6, -4), "para": p + Vector3(0, 12, 20),
			"legenda": _legenda("", "O mar abre caminho para a próxima aventura.")},
	]
