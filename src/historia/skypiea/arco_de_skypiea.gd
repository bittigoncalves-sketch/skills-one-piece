class_name ArcoDeSkypiea
extends ArcoDeIlha
# ============================================================================
#  SKYPIEA — a ilha de nuvem (11/12/2026; docs/SKYPIEA_PLANO.md). Mangá cap. 237–302, em 5 missões.
#
#    1. `a_subida_pelo_vento` (moradora)  — E na praia de nuvem          → `subida`
#    2. `a_guarda_do_ceu` (moradora)      — capitão e 3 soldados         → `guarda_do_ceu`
#    3. `o_feijoeiro_gigante` (moradora)  — E ao pé do feijoeiro         → `feijoeiro`
#    4. `o_sino_de_shandora` (moradora)   — E no altar dourado           → `sino_shandora`
#    5. `rumo_ao_mar_azul` (moradora)     — E na borda sul               → `descida`
#  Só ambiente e inimigos de catálogo (`mp_pirate_*`); sem modelar personagens do mangá.
# ============================================================================

const CENTRO := Vector3(10700, 0, 1200)
const VILA := Vector2(0, 40)
const FEIJAO := Vector2(-85, -30)
const ALTAR := Vector2(95, -50)
const CHEGADA := 40.0
const DESISTE := 160.0
const FACCAO := "raid:guarda_do_ceu"
const M1 := "a_subida_pelo_vento"
const M2 := "a_guarda_do_ceu"
const M3 := "o_feijoeiro_gigante"
const M4 := "o_sino_de_shandora"
const M5 := "rumo_ao_mar_azul"
const VIDA_CAPITAO := 3.0
const NIVEL_DE_REFERENCIA := 31

var borda_sul: Vector3


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	borda_sul = CENTRO + Vector3(0, 0.7, 168)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "sk_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			borda_sul = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + maxf(t.x, t.z) * 0.5 - 1.5)
	for d: Array in [["vila", VILA], ["feijoeiro", FEIJAO], ["sino_shandora", ALTAR]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("borda", borda_sul, true)
	add_child(ColunaDAgua.criar(CENTRO + Vector3(-30, 0.2, 128)))   # coluna d'água ao lado do cais


func _ready() -> void:
	name = "ArcoDeSkypiea"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(_delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 280.0:
		return
	medir_pontos(j)
	for d: Array in [[M1, "vila"], [M3, "feijoeiro"], [M4, "sino_shandora"], [M5, "borda"]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 2.6, _aceita(str(d[0])) and not cena.rodando())
	Marcador.marcar(_pontos["vila"], M2, 1.0, _aceita(M2) and inimigos.is_empty())
	_cuidar_dos_inimigos(j)


func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M1, "vila", "E — pisar na nuvem"], [M3, "feijoeiro", "E — subir o feijoeiro"], [M4, "sino_shandora", "E — tocar o sino"], [M5, "borda", "E — descer"]]:
		if _aceita(str(d[0])) and _plano(j.global_position).distance_to(_plano(ponto(str(d[1])))) < ALCANCE + 1.5:
			return {"missao": str(d[0]), "dica": str(d[2])}
	return {}


func realizar(missao: String) -> bool:
	if not _aceita(missao):
		return false
	match missao:
		M1:
			progressao.contar_abate("subida")
			tocar(_planos_subida(ponto("vila")))
		M3:
			progressao.contar_abate("feijoeiro")
			tocar(_planos_feijoeiro(ponto("feijoeiro")))
		M4:
			progressao.contar_abate("sino_shandora")
			tocar(_planos_altar(ponto("sino_shandora")))
		M5:
			progressao.contar_abate("descida")
			tocar(_planos_descida(borda_sul))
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
	nascer("mp_pirate_pirate2", "Capitão da Guarda", e, missao, FACCAO, true, VIDA_CAPITAO, 0.0)
	for k in 3:
		nascer("mp_pirate_pirate%d" % (3 + k), "Soldado do Céu", e + Vector3(-8.0 + k * 8.0, 0, 7), missao, FACCAO, false, 1.4, 0.0)
	_avisar("GUARDA DO CÉU! Forasteiros não passam!")
	return inimigos


func _chefe_caiu(missao: String) -> void:
	if missao == M2:
		progressao.contar_abate("guarda_do_ceu")
		_avisar("O capitão caiu!")


# ------------------------------------------------------------------ roteiros
func _planos_subida(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(-8, 4, 10), "para": p + Vector3(0, 2, 0), "fade_in": 0.5,
			"legenda": _legenda("Moradora", "\"Vocês vieram pela coluna d'água. Poucos sobem inteiros. Bem-vindos ao céu.\"")},
		{"dur": 3.4, "de": p + Vector3(10, 12, 16), "para": p + Vector3(0, 2, -20),
			"legenda": _legenda("", "Aqui o chão é nuvem e o mar também. Em algum lugar, o ouro canta.")},
	]


func _planos_feijoeiro(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.8, "de": p + Vector3(-8, 5, 10), "para": p + Vector3(0, 6, 0), "fade_in": 0.6,
			"legenda": _legenda("Moradora", "\"O feijoeiro sobe até a cidade de ouro. Dizem que nunca ninguém chegou ao topo.\"")},
		{"dur": 3.6, "de": p + Vector3(8, 4, 8), "para": p + Vector3(0, 14, 0),
			"legenda": _legenda("", "Os galhos se enroscam no céu, e a vista de lá é de outro mundo.")},
	]


func _planos_altar(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 10), "para": p + Vector3(0, 4, 0), "fade_in": 0.5,
			"legenda": _legenda("Moradora", "\"O sino de ouro ainda espera. Toquem-no, e o mundo inteiro ouvirá.\"")},
		{"dur": 3.4, "de": p + Vector3(-4, 2, 6), "para": p + Vector3(0, 12, -10),
			"legenda": _legenda("", "DONG... DONG... O som atravessa as nuvens e desce até o mar.")},
	]


func _planos_descida(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 8), "para": p + Vector3(0, 1.5, -4), "fade_in": 0.6,
			"legenda": _legenda("Moradora", "\"Hora de descer. O céu fica, e a viagem segue.\"")},
		{"dur": 3.6, "de": p + Vector3(-8, 6, -4), "para": p + Vector3(0, 12, 20),
			"legenda": _legenda("", "Lá embaixo, o mar azul espera.")},
	]
