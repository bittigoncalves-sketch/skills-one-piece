class_name ArcoDeAlabasta
extends ArcoDeIlha
# ============================================================================
#  ALABASTA — a areia e o homem do deserto (11/12/2026; docs/ALABASTA_PLANO.md). Mangá cap. 155–217, em 6 missões.
#
#    1. `a_terra_seca` (Vivi)               — E em Nanohana: a seca e a rebelião                  → `terra_seca`
#    2. `o_palhaco_do_deserto` (Vivi)       — Mr. 2 Bon Clay em Nanohana                          → `bon_clay`
#    3. `a_lamina_do_deserto` (Vivi)        — Mr. 1 (Daz Bones) e agentes, no deserto             → `mr_1`
#    4. `o_cassino_do_crocodile` (Vivi)     — E diante do Rain Dinner                             → `cassino`
#    5. `o_homem_da_areia` (Vivi)           — Crocodile (chefe)                                   → `crocodile`
#    6. `a_liberdade_de_alabasta` (Vivi)    — E no palácio de Alubarna                            → `liberdade`
# ============================================================================

const CENTRO := Vector3(9100, 0, 1200)
const VILA := Vector2(0, 60)
const DESERTO := Vector2(-90, 0)
const CASSINO := Vector2(85, -40)
const PALACIO := Vector2(0, -126)
const CHEGADA := 40.0
const DESISTE := 170.0
const FACCAO := "raid:baroque"
const M1 := "a_terra_seca"
const M2 := "o_palhaco_do_deserto"
const M3 := "a_lamina_do_deserto"
const M4 := "o_cassino_do_crocodile"
const M5 := "o_homem_da_areia"
const M6 := "a_liberdade_de_alabasta"
const VIDA_OFICIAL := 3.0
const VIDA_CROCODILE := 4.5
const NIVEL_DE_REFERENCIA := 27

var ponta_do_pier: Vector3


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	ponta_do_pier = CENTRO + Vector3(0, 0.7, 208)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "alb_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			ponta_do_pier = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + maxf(t.x, t.z) * 0.5 - 1.5)
	for d: Array in [["vila", VILA], ["deserto", DESERTO], ["cassino", CASSINO], ["palacio", PALACIO]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("pier", ponta_do_pier, true)


func _ready() -> void:
	name = "ArcoDeAlabasta"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(_delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 300.0:
		return
	medir_pontos(j)
	for d: Array in [[M1, "vila"], [M4, "cassino"], [M6, "palacio"]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 2.6, _aceita(str(d[0])) and not cena.rodando())
	var luta := _luta_ativa()
	Marcador.marcar(_pontos[luta[1]] if luta[0] != "" else _pontos["vila"], luta[0] if luta[0] != "" else M2, 1.0, luta[0] != "" and inimigos.is_empty())
	_cuidar_dos_inimigos(j)


## [missão, ponto] da luta em aberto; ["", ""] se não há.
func _luta_ativa() -> Array:
	if _aceita(M2):
		return [M2, "vila"]
	if _aceita(M3):
		return [M3, "deserto"]
	if _aceita(M5):
		return [M5, "cassino"]
	return ["", ""]


func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M1, "vila", "E — ouvir os moradores"], [M4, "cassino", "E — entrar no Rain Dinner"], [M6, "palacio", "E — entrar no palácio"]]:
		if _aceita(str(d[0])) and _plano(j.global_position).distance_to(_plano(ponto(str(d[1])))) < ALCANCE + 1.5:
			return {"missao": str(d[0]), "dica": str(d[2])}
	return {}


func realizar(missao: String) -> bool:
	if not _aceita(missao):
		return false
	match missao:
		M1:
			progressao.contar_abate("terra_seca")
			tocar(_planos_seca(ponto("vila")))
		M4:
			progressao.contar_abate("cassino")
			tocar(_planos_cassino(ponto("cassino")))
		M6:
			progressao.contar_abate("liberdade")
			tocar(_planos_liberdade(ponto("palacio")))
		_:
			return false
	return true


# ------------------------------------------------------------------ as lutas
func _cuidar_dos_inimigos(j: Node3D) -> void:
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
	var e := ponto(str(_luta_ativa()[1])) if missao != "" else ponto("vila")
	if missao == M2:
		nascer("mp_bon_clay", "Mr. 2 Bon Clay", e, missao, FACCAO, true, VIDA_OFICIAL, 0.0)
		_avisar("MR. 2! Okama-way!")
	elif missao == M3:
		nascer("mp_mr_1", "Mr. 1", e, missao, FACCAO, true, VIDA_OFICIAL, 0.0, "pi_mr_1_ref")      # corpo pedido aqui: Mr. 3 e Wapol também nascem de mp_mr_1
		for k in 2:
			nascer("mp_pirate_pirate%d" % (3 + k), "Agente da Baroque", e + Vector3(-5.0 + k * 10.0, 0, 6), missao, FACCAO, false, 1.4, 0.0)
		_avisar("MR. 1! A lâmina que corta tudo!")
	elif missao == M5:
		nascer("mp_crocodile", "Crocodile", e, missao, FACCAO, true, VIDA_CROCODILE, 0.0)
		_avisar("CROCODILE! O Sir Crocodile, Sete Corsários!")
	return inimigos


func _chefe_caiu(missao: String) -> void:
	if missao == M2:
		progressao.contar_abate("bon_clay")
	elif missao == M3:
		progressao.contar_abate("mr_1")
	elif missao == M5:
		progressao.contar_abate("crocodile")
		_avisar("O homem do deserto caiu!")


# ------------------------------------------------------------------ roteiros
func _planos_seca(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(-8, 4, 10), "para": p + Vector3(0, 1.6, 0), "fade_in": 0.5,
			"legenda": _legenda("Vivi", "\"Não chove aqui há três anos. A Baroque Works plantou a seca para derrubar meu pai.\"")},
		{"dur": 3.4, "de": p + Vector3(10, 14, 18), "para": p + Vector3(0, 2, -30),
			"legenda": _legenda("", "Alabasta: um reino de areia, com sede de água... e de verdade.")},
	]


func _planos_cassino(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(10, 6, 14), "para": p + Vector3(0, 5, 0), "fade_in": 0.5,
			"legenda": _legenda("Vivi", "\"O Rain Dinner. É aqui que Crocodile esconde a sede dele... bem na minha frente.\"")},
		{"dur": 3.4, "de": p + Vector3(-8, 4, -6), "para": p + Vector3(0, 4, 6),
			"legenda": _legenda("", "Entre os dourados do cassino, o dono da noite espera.")},
	]


func _planos_liberdade(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.8, "de": p + Vector3(-10, 6, 14), "para": p + Vector3(0, 6, 0), "fade_in": 0.6,
			"legenda": _legenda("Vivi", "\"Pai... o povo de Alabasta voltou a respirar.\"")},
		{"dur": 3.8, "de": p + Vector3(8, 4, 8), "para": p + Vector3(0, 8, 0),
			"legenda": _legenda("", "A chuva cai sobre a areia pela primeira vez em três anos.")},
	]
