class_name ArcoDoCaboGemeo
extends ArcoDeIlha
# ============================================================================
#  CABO GÊMEO — a porta da Grand Line (11/12/2026; docs/CABO_GEMEO_PLANO.md). Mangá cap. 101–105.
#
#    1. `o_guardiao_do_farol` (Crocus)   — E no farol: quem é a baleia                            → `ouvir_crocus`
#    2. `os_cacadores_de_baleia` (Crocus) — MR. 9 e os agentes da Baroque Works na costa          → `cacadores_de_baleia` (3)
#    3. `a_promessa_a_laboon` (Crocus)   — E na costa, diante da cabeça dela                      → `prometer_a_laboon`
#    4. `o_log_pose` (Crocus)            — E na ponta do píer, rumo a Whiskey Peak                → `partida_do_cabo`
# ============================================================================

const CENTRO := Vector3(5900, 0, 1200)            # centro da placa (gerar_ilha_cabo_gemeo.gd)
const FAROL := Vector2(-56, 0)
const COSTA := Vector2(100, 0)
const LABOON := Vector3(172, -6.0, 0)            # no mar a leste, a cabeça virada para o cabo
const ESCALA_DA_LABOON := 1.5                      # ~84 m: tem que impressionar da costa
const CHEGADA := 40.0
const DESISTE := 140.0
const FACCAO := "raid:baroque"
const M1 := "o_guardiao_do_farol"
const M2 := "os_cacadores_de_baleia"
const M3 := "a_promessa_a_laboon"
const M4 := "o_log_pose"
const VIDA_MR9 := 3.0
const VIDA_AGENTE := 1.6
const NIVEL_DE_REFERENCIA := 19

var ponta_do_pier: Vector3
var baleia: Node3D
var _modelo_da_baleia := ""


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	ponta_do_pier = CENTRO + Vector3(0, 0.7, 152)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "cg_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			ponta_do_pier = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + maxf(t.x, t.z) * 0.5 - 1.5)     # o píer sai para o sul
	for d: Array in [["farol", FAROL], ["costa", COSTA]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("pier", ponta_do_pier, true)


func _ready() -> void:
	name = "ArcoDoCaboGemeo"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(_delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 260.0:
		return
	medir_pontos(j)
	_cuidar_da_laboon()
	Marcador.marcar(_pontos["farol"], M1, 2.6, _aceita(M1) and not cena.rodando())
	Marcador.marcar(_pontos["costa"], M2 if _aceita(M2) else M3, 2.6, (_aceita(M2) and inimigos.is_empty()) or (_aceita(M3) and not cena.rodando()))
	Marcador.marcar(_pontos["pier"], M4, 1.0, _aceita(M4) and not cena.rodando())
	_cuidar_dos_inimigos(j)


# ------------------------------------------------------------------ interação
func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M1, "farol", "E — ouvir o Crocus"], [M3, "costa", "E — fazer a promessa à Laboon"], [M4, "pier", "E — seguir o Log Pose"]]:
		if _aceita(str(d[0])) and _plano(j.global_position).distance_to(_plano(ponto(str(d[1])))) < ALCANCE + 1.5:
			return {"missao": str(d[0]), "dica": str(d[2])}
	return {}


func realizar(missao: String) -> bool:
	if not _aceita(missao):
		return false
	match missao:
		M1:
			progressao.contar_abate("ouvir_crocus")
			tocar(_planos_crocus(ponto("farol")))
		M3:
			progressao.contar_abate("prometer_a_laboon")
			tocar(_planos_promessa(ponto("costa")))
		M4:
			progressao.contar_abate("partida_do_cabo")
			tocar(_planos_partida(ponta_do_pier))
		_:
			return false
	return true


# ------------------------------------------------------------------ a baleia
## A Laboon não é peça do mapa: o arco a põe para poder trocar a lisa pela pintada depois da promessa (fica no save).
## Sem colisão: está no mar, além da borda da ilha.
func _cuidar_da_laboon() -> void:
	var estado := progressao.estado_da_missao(M3)
	var modelo := "cg_laboon_pintada" if estado == Missoes.PRONTA or estado == Missoes.ENTREGUE else "cg_laboon"
	if modelo == _modelo_da_baleia and is_instance_valid(baleia):
		return
	var nova := _modelo(modelo)
	if nova == null:
		return
	if is_instance_valid(baleia):
		baleia.queue_free()
	baleia = nova
	_modelo_da_baleia = modelo
	add_child(baleia)
	baleia.global_position = CENTRO + LABOON
	baleia.rotation.y = -PI * 0.5
	baleia.scale = Vector3.ONE * ESCALA_DA_LABOON


# ------------------------------------------------------------------ a luta
func _cuidar_dos_inimigos(j: Node3D) -> void:
	podar_inimigos()
	if not _aceita(M2):
		sumir_inimigos()
		return
	var longe := _plano(j.global_position).distance_to(_plano(ponto("costa")))
	if longe > DESISTE:
		sumir_inimigos()
		return
	if inimigos.is_empty() and not cena.rodando() and medido("costa") and longe <= CHEGADA:
		chamar(M2)


func chamar(missao: String) -> Array[PersonagemMinePiece]:
	var e := ponto("costa")
	var faltam := 3 - int(progressao.missoes.get(missao, {}).get("abates", 0))
	var elenco := [["mp_mr_9", "Mr. 9", VIDA_MR9, Vector3(-6, 0, 0)], ["mp_pirate_pirate5", "Agente da Baroque Works", VIDA_AGENTE, Vector3(-4, 0, 5)],
		["mp_pirate_pirate5", "Agente da Baroque Works", VIDA_AGENTE, Vector3(-4, 0, -5)]]
	for k in clampi(faltam, 0, 3):
		var d: Array = elenco[k]
		nascer(d[0], d[1], e + (d[3] as Vector3), missao, FACCAO, k == 0, d[2], -PI * 0.5)
	_avisar("Caçadores de baleia! Defenda a Laboon!")
	return inimigos


func _chefe_caiu(missao: String) -> void:
	if missao != M2:
		return
	progressao.contar_abate("cacadores_de_baleia")
	if progressao.estado_da_missao(M2) == Missoes.PRONTA:
		_avisar("Os caçadores fugiram!")


# ------------------------------------------------------------------ roteiros
func _morador(tipo: String, onde: Vector3, olhar: Vector3) -> void:
	var a := _objeto(_modelo(tipo), onde)
	_encarar(a, olhar)
	if a != null and VisualDeMorador.tem(tipo) and VariantesDeHumanoide.substituto(tipo) == "":      # corpo do remaster já vem vestido
		var f := NpcDaIlha.ficha(tipo)
		VisualDeMorador.vestir(a, {"capa": f["capa"], "calca": f["calca"]})


func _planos_crocus(p: Vector3) -> Array[Dictionary]:
	_morador("npc_crocus", p + Vector3(2.0, 0, 0), p + Vector3(-3.0, 0, 0))
	return [
		{"dur": 3.6, "de": p + Vector3(-5, 2.6, 5), "para": p + Vector3(2, 1.2, 0), "fade_in": 0.5,
			"legenda": _legenda("Crocus", "\"Ela se chama Laboon. Há cinquenta anos espera uns piratas que prometeram voltar.\"")},
		{"dur": 3.6, "de": p + Vector3(8, 9, 12), "para": p + Vector3(40, 3, 0),
			"legenda": _legenda("Crocus", "\"Desde então ela bate a cabeça na Red Line, chamando por eles.\"")},
	]


func _planos_promessa(p: Vector3) -> Array[Dictionary]:
	return [
		{"dur": 3.4, "de": p + Vector3(-9, 5, 8), "para": p + Vector3(22, 6, 0), "fade_in": 0.5,
			"legenda": _legenda("", "\"A nossa luta ainda não terminou!\"")},
		{"dur": 3.6, "de": p + Vector3(-4, 3, -6), "para": p + Vector3(20, 8, 0),
			"legenda": _legenda("", "\"Quando eu der a volta na Grand Line, a gente luta de novo. Não apague a bandeira!\"")},
		{"dur": 3.2, "de": p + Vector3(-14, 10, 4), "para": p + Vector3(22, 5, 0),
			"legenda": _legenda("", "A Laboon solta um longo canto.")},
	]


func _planos_partida(p: Vector3) -> Array[Dictionary]:
	_morador("npc_crocus", p + Vector3(0.5, 0, -9.0), p)
	return [
		{"dur": 3.6, "de": p + Vector3(8, 5, 8), "para": p + Vector3(0, 1.5, -3), "fade_in": 0.6,
			"legenda": _legenda("Crocus", "\"Na Grand Line a bússola não serve. Siga o Log Pose.\"")},
		{"dur": 3.6, "de": p + Vector3(-8, 6, -4), "para": p + Vector3(0, 2, 20), "de_fim": p + Vector3(-14, 12, -10),
			"legenda": _legenda("Nami", "\"A agulha travou. Próxima ilha: Whiskey Peak.\"")},
	]
