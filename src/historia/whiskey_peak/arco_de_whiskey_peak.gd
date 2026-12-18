class_name ArcoDeWhiskeyPeak
extends ArcoDeIlha
# ============================================================================
#  WHISKEY PEAK — a festa que era armadilha (11/12/2026; docs/WHISKEY_PEAK_PLANO.md). Mangá cap. 106–114.
#
#    1. `as_boas_vindas` (Igaram)          — E na rua: a festa                                   → `entrar_na_festa`
#    2. `os_cacadores_da_madrugada` (Igaram) — três levas de caçadores de recompensa             → `cacadores_da_madrugada` (11)
#    3. `os_agentes_da_ordem` (Vivi)       — MR. 5 vem calar a princesa                          → `mr_5`
#    4. `o_pedido_da_princesa` (Vivi)      — E ao lado dela: levar a Vivi até Alabasta           → `ouvir_vivi`
#    5. `rumo_a_alabasta` (Igaram)         — E na ponta do píer                                  → `partida_de_whiskey_peak`
# ============================================================================

const CENTRO := Vector3(6700, 0, 1200)            # centro da placa (gerar_ilha_whiskey_peak.gd)
const FESTA := Vector2(-4, 18)
const RUA := Vector2(0, -8)
const PRINCESA := Vector2(8, 22)
const CHEGADA := 40.0
const DESISTE := 150.0
const FACCAO := "raid:baroque"
const M1 := "as_boas_vindas"
const M2 := "os_cacadores_da_madrugada"
const M3 := "os_agentes_da_ordem"
const M4 := "o_pedido_da_princesa"
const M5 := "rumo_a_alabasta"
const LEVAS := [4, 4, 3]
const VIDA_CACADOR := 1.4
const VIDA_MR5 := 3.5
const NIVEL_DE_REFERENCIA := 21

var ponta_do_pier: Vector3
var leva := 0
var _proxima_leva := 0.0


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	ponta_do_pier = CENTRO + Vector3(0, 0.7, 168)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "wp_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			ponta_do_pier = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + maxf(t.x, t.z) * 0.5 - 1.5)     # o píer sai para o sul
	for d: Array in [["festa", FESTA], ["rua", RUA], ["princesa", PRINCESA]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("pier", ponta_do_pier, true)


func _ready() -> void:
	name = "ArcoDeWhiskeyPeak"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 260.0:
		return
	medir_pontos(j)
	for d: Array in [[M1, "festa"], [M4, "princesa"], [M5, "pier"]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 2.6, _aceita(str(d[0])) and not cena.rodando())
	Marcador.marcar(_pontos["rua"], M2 if _aceita(M2) else M3, 1.0, (_aceita(M2) or _aceita(M3)) and inimigos.is_empty())
	_cuidar_dos_inimigos(j, delta)


# ------------------------------------------------------------------ interação
func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M1, "festa", "E — entrar na festa"], [M4, "princesa", "E — ouvir a Vivi"], [M5, "pier", "E — zarpar para Alabasta"]]:
		if _aceita(str(d[0])) and _plano(j.global_position).distance_to(_plano(ponto(str(d[1])))) < ALCANCE + 1.5:
			return {"missao": str(d[0]), "dica": str(d[2])}
	return {}


func realizar(missao: String) -> bool:
	if not _aceita(missao):
		return false
	match missao:
		M1:
			progressao.contar_abate("entrar_na_festa")
			tocar(_planos_festa(ponto("festa")))
		M4:
			progressao.contar_abate("ouvir_vivi")
			tocar(_planos_vivi(ponto("princesa")))
		M5:
			progressao.contar_abate("partida_de_whiskey_peak")
			tocar(_planos_partida(ponta_do_pier))
		_:
			return false
	return true


# ------------------------------------------------------------------ as lutas
func _cuidar_dos_inimigos(j: Node3D, delta: float) -> void:
	podar_inimigos()
	var missao := M2 if _aceita(M2) else (M3 if _aceita(M3) else "")
	if missao == "" or _plano(j.global_position).distance_to(_plano(ponto("rua"))) > DESISTE:
		sumir_inimigos()
		leva = 0
		return
	if not inimigos.is_empty() or cena.rodando() or not medido("rua"):
		return
	_proxima_leva -= delta
	if _proxima_leva <= 0.0 and _plano(j.global_position).distance_to(_plano(ponto("rua"))) <= CHEGADA:
		chamar(missao)


func chamar(missao: String) -> Array[PersonagemMinePiece]:
	var e := ponto("rua")
	if missao == M3:
		nascer("mp_mr_5", "Mr. 5", e, missao, FACCAO, true, VIDA_MR5, 0.0)
		_avisar("MR. 5! Cuidado com as explosões!")
		return inimigos
	var faltam := int(Missoes.dados(M2).get("meta", 11)) - int(progressao.missoes.get(M2, {}).get("abates", 0))
	var quantos := mini(LEVAS[mini(leva, LEVAS.size() - 1)], faltam)
	for k in quantos:
		var ang := PI * (0.15 + 0.7 * k / maxf(quantos - 1, 1.0))
		nascer("mp_pirate_pirate%d" % (3 + k % 3), "Caçador de recompensa", e + Vector3(cos(ang) * 9.0, 0, -sin(ang) * 6.0), missao, FACCAO, false, VIDA_CACADOR, 0.0)
	leva += 1
	_proxima_leva = 2.0
	_avisar("Caçadores! Leva %d de %d" % [mini(leva, LEVAS.size()), LEVAS.size()])
	return inimigos


## Os caçadores não são chefes (a base só conta chefe): cada um conta aqui.
func _ao_derrotar(p: PersonagemMinePiece) -> void:
	super(p)
	if str(p.get_meta("arco_missao", "")) == M2:
		progressao.contar_abate("cacadores_da_madrugada")
		if progressao.estado_da_missao(M2) == Missoes.PRONTA:
			_avisar("A cidade inteira no chão.")


func _chefe_caiu(missao: String) -> void:
	if missao == M3:
		progressao.contar_abate("mr_5")
		_avisar("Mr. 5 caiu!")


# ------------------------------------------------------------------ roteiros
func _morador(tipo: String, onde: Vector3, olhar: Vector3) -> void:
	var a := _objeto(_modelo(tipo), onde)
	_encarar(a, olhar)
	if a != null and VisualDeMorador.tem(tipo) and VariantesDeHumanoide.substituto(tipo) == "":      # corpo do remaster já vem vestido
		var f := NpcDaIlha.ficha(tipo)
		VisualDeMorador.vestir(a, {"capa": f["capa"], "calca": f["calca"]})


func _planos_festa(p: Vector3) -> Array[Dictionary]:
	_morador("npc_igaram", p + Vector3(2.0, 0, 0), p + Vector3(-3.0, 0, 0))
	return [
		{"dur": 3.4, "de": p + Vector3(-6, 3, 7), "para": p + Vector3(2, 1.4, 0), "fade_in": 0.5,
			"legenda": _legenda("Mr. 8", "\"Ma-maa... Bem-vindos a Whiskey Peak! Aqui piratas são heróis!\"")},
		{"dur": 3.4, "de": p + Vector3(0, 12, 16), "para": p + Vector3(0, 1, -12),
			"legenda": _legenda("", "Comida, bebida e música até a madrugada. A cidade espera todos dormirem.")},
	]


func _planos_vivi(p: Vector3) -> Array[Dictionary]:
	_morador("npc_vivi", p + Vector3(1.8, 0, 0), p + Vector3(-3.0, 0, 0))
	return [
		{"dur": 3.6, "de": p + Vector3(-4, 2.4, 4), "para": p + Vector3(1.8, 1.4, 0), "fade_in": 0.5,
			"legenda": _legenda("Vivi", "\"Sou Nefertari Vivi, princesa de Alabasta. O homem por trás da Baroque Works quer o meu país.\"")},
		{"dur": 3.4, "de": p + Vector3(-1, 1.8, -3), "para": p + Vector3(1.8, 1.6, 0),
			"legenda": _legenda("Nami", "\"Um dos Sete Guerreiros do Mar... Sem chance. Tá, a gente leva você.\"")},
	]


func _planos_partida(p: Vector3) -> Array[Dictionary]:
	_morador("npc_vivi", p + Vector3(1.0, 0, -1.5), p + Vector3(10.0, 0, 0))
	_morador("npc_igaram", p + Vector3(0, 0, -9.0), p)
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 8), "para": p + Vector3(0, 1.5, -4), "fade_in": 0.6,
			"legenda": _legenda("Mr. 8", "\"Cuidem da princesa.\"")},
		{"dur": 3.6, "de": p + Vector3(-8, 6, -4), "para": p + Vector3(0, 2, 20), "de_fim": p + Vector3(-14, 12, -10),
			"legenda": _legenda("", "O Log Pose aponta para um jardim pré-histórico. Alabasta fica depois.")},
	]
