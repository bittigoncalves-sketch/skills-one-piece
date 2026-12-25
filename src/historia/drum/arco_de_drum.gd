class_name ArcoDeDrum
extends ArcoDeIlha
# ============================================================================
#  DRUM ISLAND — o reino sem médico (11/12/2026; docs/DRUM_PLANO.md). Mangá cap. 130–154.
#
#    1. `o_reino_do_inverno` (Vivi)   — os soldados do Wapol na vila                        → `soldados_do_wapol` (6)
#    2. `a_subida_da_montanha` (Vivi) — E na porta do castelo, no alto                      → `chegar_ao_castelo`
#    3. `o_rei_sem_reino` (Vivi)      — Wapol no castelo (chefe, com dois soldados)         → `wapol`
#    4. `a_flor_do_hiriluk` (Vivi)    — E na cerejeira: a história do Doutor e a promessa   → `cerejeira`
#    5. `rumo_a_alabasta_de_novo` (Vivi) — E na ponta do píer                               → `partida_de_drum`
#  O Wapol usa PROVISORIAMENTE o modelo do Mr. 1 (sem modelo próprio ainda).
# ============================================================================

const CENTRO := Vector3(8300, 0, 1200)
const VILA := Vector2(0, 52)
const CASTELO := Vector2(0, -92)
const CEREJEIRA := Vector2(-95, -40)
const CHEGADA := 40.0
const DESISTE := 160.0
const FACCAO := "raid:wapol"
const M1 := "o_reino_do_inverno"
const M2 := "a_subida_da_montanha"
const M3 := "o_rei_sem_reino"
const M4 := "a_flor_do_hiriluk"
const M5 := "rumo_a_alabasta_de_novo"
const VIDA_SOLDADO := 1.5
const VIDA_WAPOL := 3.2
const NIVEL_DE_REFERENCIA := 25

var ponta_do_pier: Vector3
var leva := 0
var _proxima_leva := 0.0


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	ponta_do_pier = CENTRO + Vector3(0, 0.7, 178)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "drm_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			ponta_do_pier = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + maxf(t.x, t.z) * 0.5 - 1.5)
	for d: Array in [["vila", VILA], ["castelo", CASTELO], ["cerejeira", CEREJEIRA]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("pier", ponta_do_pier, true)


func _ready() -> void:
	name = "ArcoDeDrum"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 280.0:
		return
	medir_pontos(j)
	for d: Array in [[M2, "castelo"], [M4, "cerejeira"], [M5, "pier"]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 2.6, _aceita(str(d[0])) and not cena.rodando())
	var luta := _luta_ativa()
	Marcador.marcar(_pontos[luta[1]] if luta[0] != "" else _pontos["vila"], luta[0] if luta[0] != "" else M1, 1.0, luta[0] != "" and inimigos.is_empty())
	_cuidar_dos_inimigos(j, delta)


## [missão, ponto] da luta em aberto; ["", ""] se não há.
func _luta_ativa() -> Array:
	if _aceita(M1):
		return [M1, "vila"]
	if _aceita(M3):
		return [M3, "castelo"]
	return ["", ""]


func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M2, "castelo", "E — bater à porta do castelo"], [M4, "cerejeira", "E — ver a cerejeira"], [M5, "pier", "E — zarpar"]]:
		if _aceita(str(d[0])) and _plano(j.global_position).distance_to(_plano(ponto(str(d[1])))) < ALCANCE + 1.5:
			return {"missao": str(d[0]), "dica": str(d[2])}
	return {}


func realizar(missao: String) -> bool:
	if not _aceita(missao):
		return false
	match missao:
		M2:
			progressao.contar_abate("chegar_ao_castelo")
			tocar(_planos_castelo(ponto("castelo")))
		M4:
			progressao.contar_abate("cerejeira")
			tocar(_planos_cerejeira(ponto("cerejeira")))
		M5:
			progressao.contar_abate("partida_de_drum")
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
		leva = 0
		return
	if not inimigos.is_empty() or cena.rodando() or not medido(luta[1]):
		return
	_proxima_leva -= delta
	if _proxima_leva <= 0.0 and _plano(j.global_position).distance_to(_plano(ponto(luta[1]))) <= CHEGADA:
		chamar(luta[0])


func chamar(missao: String) -> Array[PersonagemMinePiece]:
	var e := ponto("vila") if missao == M1 else ponto("castelo")
	if missao == M1:
		var faltam := int(Missoes.dados(M1).get("meta", 6)) - int(progressao.missoes.get(M1, {}).get("abates", 0))
		var quantos := mini(3, faltam)
		for k in quantos:
			var ang := PI * (0.15 + 0.7 * k / maxf(quantos - 1, 1.0))
			nascer("mp_pirate_pirate%d" % (3 + k % 3), "Soldado do Wapol", e + Vector3(cos(ang) * 10.0, 0, -sin(ang) * 7.0), missao, FACCAO, false, VIDA_SOLDADO, 0.0)
		leva += 1
		_proxima_leva = 2.0
		_avisar("Soldados do Wapol! Leva %d" % leva)
	else:
		nascer("mp_mr_1", "Wapol", e, missao, FACCAO, true, VIDA_WAPOL, 0.0, "pi_wapol_ref")
		for k in 2:
			nascer("mp_pirate_pirate%d" % (3 + k), "Soldado do Wapol", e + Vector3(-5.0 + k * 10.0, 0, 6), missao, FACCAO, false, 1.4, 0.0)
		_avisar("WAPOL! Cuidado com o Baku Baku no Mi!")
	return inimigos


## Os soldados não são chefes (a base só conta chefe): cada um da missão M1 conta aqui.
func _ao_derrotar(p: PersonagemMinePiece) -> void:
	super(p)
	if str(p.get_meta("arco_missao", "")) == M1:
		progressao.contar_abate("soldados_do_wapol")


func _chefe_caiu(missao: String) -> void:
	if missao == M3:
		progressao.contar_abate("wapol")
		_avisar("Wapol caiu!")


# ------------------------------------------------------------------ roteiros
func _planos_castelo(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(-8, 4, 12), "para": p + Vector3(0, 6, 0), "fade_in": 0.5,
			"legenda": _legenda("Vivi", "\"É aqui. O Castelo de Drum... a Dra. Kureha tem que estar lá dentro.\"")},
		{"dur": 3.4, "de": p + Vector3(10, 14, 20), "para": p + Vector3(0, 3, -10),
			"legenda": _legenda("", "A porta se abre. Do outro lado, a única médica de Drum.")},
	]


func _planos_cerejeira(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.8, "de": p + Vector3(-10, 6, 12), "para": p + Vector3(0, 7, 0), "fade_in": 0.6,
			"legenda": _legenda("Dra. Kureha", "\"Hiriluk dizia que não existe doença sem cura. E que a neve também pode florir.\"")},
		{"dur": 3.8, "de": p + Vector3(8, 4, 8), "para": p + Vector3(0, 8, 0),
			"legenda": _legenda("", "As cerejeiras florescem sobre a neve. Um pequeno médico escolheu seguir viagem.")},
	]


func _planos_partida(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 8), "para": p + Vector3(0, 1.5, -4), "fade_in": 0.6,
			"legenda": _legenda("Vivi", "\"A Nami está curada. Agora, Alabasta!\"")},
		{"dur": 3.6, "de": p + Vector3(-8, 6, -4), "para": p + Vector3(0, 2, 20),
			"legenda": _legenda("", "O Log Pose gira e aponta para o deserto: Alabasta, o reino de Vivi.")},
	]
