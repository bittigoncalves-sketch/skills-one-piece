class_name ArcoDeLoguetown
extends ArcoDeIlha
# ============================================================================
#  LOGUETOWN — a cidade do começo e do fim (11/12/2026; docs/LOGUETOWN_PLANO.md). Mangá cap. 96–100.
#
#    1. `as_novas_espadas` (Ipponmatsu)      — E na loja: Sandai Kitetsu e Yubashiri               → `escolher_espadas`
#    2. `onde_o_rei_morreu` (Ipponmatsu)     — E no pé do cadafalso, na praça                      → `ver_o_cadafalso`
#    3. `a_vinganca_do_buggy` (Ipponmatsu)   — BUGGY e ALVIDA, dois chefes na praça                → `vinganca_do_buggy` (2)
#    4. `a_espadachim_da_marinha` (Ipponmatsu) — TASHIGI junto à loja                              → `tashigi`
#    5. `a_tempestade` (Ipponmatsu)          — SMOKER caça o jogador; chegar à ponta do píer       → `fugir_de_loguetown`
#  Chefes só nascem durante a missão. Todos "raid:loguetown": atacam o jogador mesmo do lado da Marinha e não brigam entre si.
# ============================================================================

const CENTRO := Vector3(3050, 0, 1200)            # centro da placa (gerar_ilha_loguetown.gd)
const LOJA := Vector2(-70, 5)
const CADAFALSO := Vector2(0, 11)                 # no pé da escada (o cadafalso fica logo ao norte)
const PRACA := Vector2(-14, 12)
const BECO := Vector2(-52, 10)
const CHEGADA := 40.0
const DESISTE := 220.0                            # a fuga atravessa a ilha inteira
const FACCAO := "raid:loguetown"
const M1 := "as_novas_espadas"
const M2 := "onde_o_rei_morreu"
const M3 := "a_vinganca_do_buggy"
const M4 := "a_espadachim_da_marinha"
const M5 := "a_tempestade"
const LUTAS := [[M3, "praca"], [M4, "beco"], [M5, "praca"]]
const VIDA_BUGGY := 3.0
const VIDA_ALVIDA := 2.6
const VIDA_TASHIGI := 3.0
const VIDA_SMOKER := 8.0                          # não é para vencer: é para fugir
const NIVEL_DE_REFERENCIA := 17

var biblioteca_pronta := false
var ponta_do_pier: Vector3


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	ponta_do_pier = CENTRO + Vector3(0, 0.7, 185)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "lg_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			ponta_do_pier = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + maxf(t.x, t.z) * 0.5 - 1.5)     # o píer sai para o sul
	for d: Array in [["loja", LOJA], ["cadafalso", CADAFALSO], ["praca", PRACA], ["beco", BECO]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("pier", ponta_do_pier, true)


func _ready() -> void:
	name = "ArcoDeLoguetown"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(_delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 300.0:
		return
	medir_pontos(j)
	for d: Array in [[M1, "loja", 2.6], [M2, "cadafalso", 2.6], [M5, "pier", 1.0]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), float(d[2]), _aceita(str(d[0])) and not cena.rodando())
	for d: Array in [[M3, "praca"], [M4, "beco"]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 1.0, _aceita(str(d[0])) and inimigos.is_empty())
	_cuidar_dos_inimigos(j)


# ------------------------------------------------------------------ interação
func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M1, "loja", "E — escolher as espadas"], [M2, "cadafalso", "E — olhar o cadafalso"], [M5, "pier", "E — zarpar na tempestade"]]:
		if _aceita(str(d[0])) and _plano(j.global_position).distance_to(_plano(ponto(str(d[1])))) < ALCANCE + 1.5:
			return {"missao": str(d[0]), "dica": str(d[2])}
	return {}


func realizar(missao: String) -> bool:
	if not _aceita(missao):
		return false
	match missao:
		M1:
			progressao.contar_abate("escolher_espadas")
			tocar(_planos_espadas(ponto("loja")))
		M2:
			progressao.contar_abate("ver_o_cadafalso")
			tocar(_planos_cadafalso(ponto("cadafalso")))
		M5:
			progressao.contar_abate("fugir_de_loguetown")
			sumir_inimigos()
			tocar(_planos_tempestade(ponta_do_pier))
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
		return
	var longe := _plano(j.global_position).distance_to(_plano(ponto(str(luta[1]))))
	if longe > DESISTE:
		sumir_inimigos()
		return
	if inimigos.is_empty() and not cena.rodando() and medido(str(luta[1])) and longe <= CHEGADA:
		chamar(str(luta[0]))


func chamar(missao: String) -> Array[PersonagemMinePiece]:
	match missao:
		M3:
			var e := ponto("praca")
			nascer("mp_buggy", "Buggy, o Palhaço", e + Vector3(-5.0, 0, 0), missao, FACCAO, true, VIDA_BUGGY, 0.0)
			nascer("mp_alvida_2", "Alvida, a Bela", e + Vector3(5.0, 0, 0), missao, FACCAO, true, VIDA_ALVIDA, 0.0)
			_avisar("BUGGY e ALVIDA querem vingança!")
		M4:
			nascer("mp_tashigi", "Tashigi, a sargento", ponto("beco"), missao, FACCAO, true, VIDA_TASHIGI, PI * 0.5)
			_avisar("TASHIGI quer as suas espadas!")
		M5:
			nascer("mp_smoker", "Smoker, o Caçador Branco", ponto("praca"), missao, FACCAO, true, VIDA_SMOKER, 0.0)
			_avisar("SMOKER! Corra para o píer!")
	return inimigos


func _chefe_caiu(missao: String) -> void:
	match missao:
		M3:
			progressao.contar_abate("vinganca_do_buggy")
			_avisar("Um já foi!" if progressao.estado_da_missao(M3) != Missoes.PRONTA else "Buggy e Alvida caíram!")
		M4:
			progressao.contar_abate("tashigi")
			_avisar("Tashigi caiu!")


# ------------------------------------------------------------------ roteiros
func _morador(tipo: String, onde: Vector3, olhar: Vector3) -> void:
	var a := _objeto(_modelo(tipo), onde)
	_encarar(a, olhar)
	if a != null and VisualDeMorador.tem(tipo) and VariantesDeHumanoide.substituto(tipo) == "":      # corpo do remaster já vem vestido
		var f := NpcDaIlha.ficha(tipo)
		VisualDeMorador.vestir(a, {"capa": f["capa"], "calca": f["calca"]})


func _planos_espadas(p: Vector3) -> Array[Dictionary]:
	_morador("npc_ipponmatsu", p + Vector3(2.0, 0, 0), p + Vector3(-3.0, 0, 0))
	return [
		{"dur": 3.6, "de": p + Vector3(-5, 2.6, 4), "para": p + Vector3(2, 1.2, 0), "fade_in": 0.5,
			"legenda": _legenda("Ipponmatsu", "\"Essa é a Sandai Kitetsu. É amaldiçoada. Ninguém que a levou voltou.\"")},
		{"dur": 3.4, "de": p + Vector3(-1, 1.8, -3), "para": p + Vector3(1, 1.6, 0),
			"legenda": _legenda("", "A lâmina gira no ar, passa rente ao braço e crava no chão.")},
		{"dur": 3.4, "de": p + Vector3(-3, 2.0, 2), "para": p + Vector3(2, 1.5, 0),
			"legenda": _legenda("Ipponmatsu", "\"...Leve também a Yubashiri. É o tesouro da família. De graça.\"")},
	]


func _planos_cadafalso(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(0, 2, 14), "para": p + Vector3(0, 8, 0), "fade_in": 0.5, "de_fim": p + Vector3(0, 6, 14),
			"legenda": _legenda("", "Há vinte e dois anos, o Rei dos Piratas sorriu aqui em cima.")},
		{"dur": 3.6, "de": p + Vector3(12, 14, 10), "para": p + Vector3(0, 6, 0),
			"legenda": _legenda("Gol D. Roger", "\"Querem o meu tesouro? Procurem! Deixei tudo naquele lugar.\"")},
		{"dur": 3.0, "de": p + Vector3(-9, 3, 9), "para": p + Vector3(0, 3, 0),
			"legenda": _legenda("", "E a Grande Era dos Piratas começou.")},
	]


func _planos_tempestade(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.6, "de": p + Vector3(7, 5, -9), "para": p + Vector3(0, 1.5, 0), "fade_in": 0.6,
			"legenda": _legenda("", "O vento vira de repente. A tempestade engole a fumaça do Smoker.")},
		{"dur": 3.4, "de": p + Vector3(-4, 2.4, 3), "para": p + Vector3(0, 1.5, 0),
			"legenda": _legenda("Nami", "\"Ali está o farol. É o caminho para a Grand Line!\"")},
		{"dur": 3.8, "de": p + Vector3(10, 8, -6), "para": p + Vector3(0, 3, 30), "de_fim": p + Vector3(18, 16, -16),
			"legenda": _legenda("", "Um pé em cima do barril. Cada um jura o próprio sonho.")},
	]
