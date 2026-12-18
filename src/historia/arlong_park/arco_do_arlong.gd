class_name ArcoDoArlong
extends ArcoDeIlha
# ============================================================================
#  ARLONG PARK — a libertação da Vila Cocoyasi (10/12/2026; docs/ARLONG_PARK_PLANO.md). Mangá cap. 69–95.
#
#  Seis missões em cadeia (missoes.gd), na ilha `ilha_arlong` (a Arlong Island de 02/12):
#    1. `a_vila_cocoyasi` (Nojiko)       — E no caminho da vila: o que o Arlong fez            → `ouvir_cocoyasi`
#    2. `o_pedido_da_nami` (Nami)        — E no portão do parque: "me ajude"                   → `prometer_a_nami`
#    3. `os_oficiais_de_arlong` (Genzo)  — HATCHAN e CHU, dois chefes                          → `oficiais_de_arlong` (2)
#    4. `o_karate_dos_peixes` (Genzo)    — KUROOBI                                             → `kuroobi`
#    5. `a_queda_de_arlong` (Nami)       — ARLONG diante do forte                              → `arlong`
#    6. `a_navegadora` (Nojiko)          — E na ponta do píer: a Nami entra no bando           → `partida_de_cocoyasi`
#  Os chefes só nascem durante a missão (a regra "sem chefe solto" de 02/12 continua valendo no mapa).
#  GATILHO: folhas A1–A3 do Codex → o Arlong Park (pagode, piscina), a Vila Cocoyasi e os personagens próprios.
# ============================================================================

const P := preload("res://src/historia/tripulantes/provisoes.gd")

const CENTRO := Vector3(2250, 0, 1200)            # centro da placa (gerar_ilha_arlong.gd)
const VILA := Vector2(-72, 0)                     # o caminho do cais, onde se conta a história
const PORTAO := Vector2(-4, -4)                   # fora do portão-tubarão, a entrada oeste do parque
const PRACA := Vector2(11, -4)
const PISCINA := Vector2(27, 10)
const FORTE := Vector2(39, -4)                    # diante da torre
const CHEGADA := 40.0
const DESISTE := 130.0
const FACCAO := "pirata:arlong"                   # a mesma dos homens-peixe do parque: não brigam entre si
const M1 := "a_vila_cocoyasi"
const M2 := "o_pedido_da_nami"
const M3 := "os_oficiais_de_arlong"
const M4 := "o_karate_dos_peixes"
const M5 := "a_queda_de_arlong"
const M6 := "a_navegadora"
const LUTAS := [[M3, "praca"], [M4, "piscina"], [M5, "forte"]]
const VIDA_OFICIAIS := 2.6
const VIDA_KUROOBI := 3.0
const VIDA_ARLONG := 3.5
const NIVEL_DE_REFERENCIA := 15

var ponta_do_pier: Vector3


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	ponta_do_pier = CENTRO + Vector3(-150, 0.7, 0)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "al_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			ponta_do_pier = Vector3(pos.x - maxf(t.x, t.z) * 0.5 + 1.5, pos.y + t.y * 0.5 - 1.2, pos.z)     # o píer sai para oeste
	for d: Array in [["vila", VILA], ["portao", PORTAO], ["praca", PRACA], ["piscina", PISCINA], ["forte", FORTE]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 3.0, (d[1] as Vector2).y))
	criar_ponto("pier", ponta_do_pier, true)


func _ready() -> void:
	name = "ArcoDoArlong"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(_delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 300.0:
		return
	medir_pontos(j)
	for d: Array in [[M1, "vila", 2.6], [M2, "portao", 2.6], [M6, "pier", 1.0]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), float(d[2]), _aceita(str(d[0])) and not cena.rodando())
	for d: Array in LUTAS:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 1.0, _aceita(str(d[0])) and inimigos.is_empty())
	_cuidar_dos_inimigos(j)


# ------------------------------------------------------------------ interação
func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M1, "vila", "E — ouvir a história da vila"], [M2, "portao", "E — falar com a Nami"], [M6, "pier", "E — zarpar com a Nami"]]:
		if _aceita(str(d[0])) and _plano(j.global_position).distance_to(_plano(ponto(str(d[1])))) < ALCANCE + 1.5:
			return {"missao": str(d[0]), "dica": str(d[2])}
	return {}


func realizar(missao: String) -> bool:
	if not _aceita(missao):
		return false
	match missao:
		M1:
			progressao.contar_abate("ouvir_cocoyasi")
			tocar(_planos_vila(ponto("vila")))
		M2:
			progressao.contar_abate("prometer_a_nami")
			tocar(_planos_pedido(ponto("portao")))
		M6:
			progressao.contar_abate("partida_de_cocoyasi")
			_levar_a_nami()
			tocar(_planos_partida(ponta_do_pier))
		_:
			return false
	return true


## A Nami entra no bando (mesmo registro da roleta, sem custo) e, havendo vaga, já vai ao lado do jogador.
func _levar_a_nami() -> void:
	progressao.recrutar_por_sorteio("nami", 0)
	var id := Tripulacao.id_do_humano("nami")
	if P.adicionar(progressao, id):
		var vaga: int = P.estado(progressao).vagas.find("")
		if vaga >= 0:
			P.atribuir(progressao, id, vaga)
	_avisar("Nami entrou na tripulação (M › Pets)")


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
			nascer("mp_hatchan", "Hatchan, o das seis espadas", e + Vector3(0, 0, 5.0), missao, FACCAO, true, VIDA_OFICIAIS, -PI * 0.5)
			nascer("mp_chu", "Chu, o atirador d'água", e + Vector3(2.0, 0, -5.0), missao, FACCAO, true, VIDA_OFICIAIS, -PI * 0.5)
			_avisar("HATCHAN e CHU, os oficiais do Arlong!")
		M4:
			nascer("mp_kuroobi", "Kuroobi, o carateca", ponto("piscina"), missao, FACCAO, true, VIDA_KUROOBI, -PI * 0.5)
			_avisar("KUROOBI!")
		M5:
			nascer("mp_arlong", "Arlong, o Dente de Serra", ponto("forte"), missao, FACCAO, true, VIDA_ARLONG, -PI * 0.5)
			_avisar("ARLONG saiu do forte!")
	return inimigos


func _chefe_caiu(missao: String) -> void:
	match missao:
		M3:
			progressao.contar_abate("oficiais_de_arlong")
			_avisar("Um oficial caiu!" if progressao.estado_da_missao(M3) != Missoes.PRONTA else "Hatchan e Chu caíram!")
		M4:
			progressao.contar_abate("kuroobi")
			_avisar("Kuroobi caiu!")
		M5:
			progressao.contar_abate("arlong")
			_avisar("ARLONG CAIU! Cocoyasi está livre.")


# ------------------------------------------------------------------ roteiros
func _morador(tipo: String, onde: Vector3, olhar: Vector3) -> void:
	var a := _objeto(_modelo(tipo), onde)
	_encarar(a, olhar)
	if a != null and VisualDeMorador.tem(tipo) and VariantesDeHumanoide.substituto(tipo) == "":      # corpo do remaster já vem vestido
		var f := NpcDaIlha.ficha(tipo)
		VisualDeMorador.vestir(a, {"capa": f["capa"], "calca": f["calca"]})


func _planos_vila(p: Vector3) -> Array[Dictionary]:
	_morador("npc_nojiko", p + Vector3(2.0, 0, -1.5), p + Vector3(-2.0, 0, 0))
	_morador("npc_genzo", p + Vector3(2.5, 0, 2.0), p + Vector3(-2.0, 0, 0))
	return [
		{"dur": 3.6, "de": p + Vector3(-7, 4, 5), "para": p + Vector3(2, 1.4, 0), "fade_in": 0.5,
			"legenda": _legenda("Genzo", "\"Há oito anos o Arlong cobra imposto pela vida de cada um de nós.\"")},
		{"dur": 3.8, "de": p + Vector3(-3, 2.2, -4), "para": p + Vector3(2, 1.5, -1.5),
			"legenda": _legenda("Nojiko", "\"A Nami não é traidora. Ela está juntando cem milhões para comprar a vila de volta.\"")},
		{"dur": 3.2, "de": p + Vector3(5, 6, 8), "para": p + Vector3(30, 4, 0),
			"legenda": _legenda("", "Do outro lado da ilha, as torres do Arlong Park.")},
	]


func _planos_pedido(p: Vector3) -> Array[Dictionary]:
	_morador("npc_nami_arlong", p + Vector3(1.5, 0, 0), p + Vector3(-4.0, 0, 0))
	return [
		{"dur": 3.4, "de": p + Vector3(-5, 3, 5), "para": p + Vector3(1.5, 1.2, 0), "fade_in": 0.5,
			"legenda": _legenda("", "Nami está de joelhos na entrada do parque, sem força para continuar.")},
		{"dur": 3.2, "de": p + Vector3(-2, 1.8, 2.5), "para": p + Vector3(1.5, 1.4, 0),
			"legenda": _legenda("Nami", "\"...Me ajude.\"")},
		{"dur": 3.4, "de": p + Vector3(-9, 2.5, -4), "para": p + Vector3(14, 3, 0),
			"legenda": _legenda("", "\"É claro que sim!\"")},
	]


func _planos_partida(p: Vector3) -> Array[Dictionary]:
	_morador("npc_nami_arlong", p + Vector3(3.0, 0, 0.8), p + Vector3(12.0, 0, 0))
	_morador("npc_nojiko", p + Vector3(10.0, 0, -1.0), p)
	_morador("npc_genzo", p + Vector3(10.5, 0, 1.2), p)
	return [
		{"dur": 3.6, "de": p + Vector3(-8, 5, 9), "para": p + Vector3(8, 1.5, 0), "fade_in": 0.6,
			"legenda": _legenda("Genzo", "\"Se um dia você tirar o sorriso do rosto dela, eu vou atrás de você.\"")},
		{"dur": 3.4, "de": p + Vector3(0, 2.4, 4), "para": p + Vector3(3, 1.5, 0.8),
			"legenda": _legenda("Nami", "\"Eu volto! Quando tiver o mapa do mundo inteiro!\"")},
		{"dur": 3.6, "de": p + Vector3(10, 7, 10), "para": p + Vector3(-14, 2, 0), "de_fim": p + Vector3(22, 12, 14),
			"legenda": _legenda("", "A navegadora está a bordo. Rumo à Grand Line.")},
	]
