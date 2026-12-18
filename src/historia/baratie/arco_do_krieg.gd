class_name ArcoDoKrieg
extends ArcoDeIlha
# ============================================================================
#  BARATIE — O ARCO DO DON KRIEG (10/12/2026; docs/BARATIE_PLANO.md). Mangá cap. 42–68.
#
#  Cinco missões em cadeia (missoes.gd), na ilha `ilha_baratie`:
#    1. `um_prato_de_comida` (Sanji)    — E no convés de proa: o Gin faminto                      → `gin_alimentado`
#    2. `a_defesa_do_baratie` (Zeff)    — DUAS LEVAS no convés; a segunda traz o PEARL            → `pearl`
#    3. `o_comandante_gin` (Zeff)       — GIN na plataforma de leste                              → `gin`
#    4. `o_don_krieg` (Sanji)           — DON KRIEG na plataforma de oeste                        → `don_krieg`
#    5. `rumo_ao_all_blue` (Zeff)       — E na ponta do píer: a despedida; o Sanji entra no bando → `partida_do_baratie`
#  Inimigos: IA e técnicas do mod (`ArcoDeIlha.nascer`). O Pearl não existe no mod: é um capanga reforçado com o nome dele.
#  GATILHO: cena do Mihawk (Zoro) e o salão por dentro (folhas B2) ficam para a 2ª passada — docs/BARATIE_PLANO.md.
# ============================================================================

const P := preload("res://src/historia/tripulantes/provisoes.gd")

const CENTRO := Vector3(5000, 0, -1050)           # centro da placa (gerar_ilha_baratie.gd)
const PROA := Vector2(0, 17)                      # o convés de proa, diante da porta
const LESTE := Vector2(25, 0)                     # as plataformas-nadadeiras
const OESTE := Vector2(-25, 0)
const CHEGADA := 48.0
const DESISTE := 130.0
const FACCAO := "raid:piratas_do_krieg"
const M1 := "um_prato_de_comida"
const M2 := "a_defesa_do_baratie"
const M3 := "o_comandante_gin"
const M4 := "o_don_krieg"
const M5 := "rumo_ao_all_blue"
const LUTAS := [[M2, "proa"], [M3, "leste"], [M4, "oeste"]]
## Calibração inicial: o jogador chega por volta do nível 13.
const VIDA_PEARL := 4.0                           # × a ficha do capanga
const VIDA_GIN := 3.0
const VIDA_KRIEG := 3.5
const NIVEL_DE_REFERENCIA := 13
const LEVAS := [4, 3]                             # capangas por leva; a última vem com o Pearl
const PAUSA_ENTRE_LEVAS := 3.0

var ponta_do_pier: Vector3
var leva := 0
var _proxima_leva := 0.0


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	ponta_do_pier = CENTRO + Vector3(14.6, 0.7, 36)
	for p: Dictionary in pecas:
		if str(p.get("id", "")) == "bt_pier":
			var t: Vector3 = p["tamanho"]
			var pos: Vector3 = p["posicao"]
			ponta_do_pier = Vector3(pos.x, pos.y + t.y * 0.5 - 1.2, pos.z + t.z * 0.5 - 1.5)
	for d: Array in [["proa", PROA], ["leste", LESTE], ["oeste", OESTE]]:
		criar_ponto(str(d[0]), CENTRO + Vector3((d[1] as Vector2).x, 2.4, (d[1] as Vector2).y), true)     # o convés tem altura fixa
	criar_ponto("pier", ponta_do_pier, true)


func _ready() -> void:
	name = "ArcoDoKrieg"
	nivel_de_referencia = NIVEL_DE_REFERENCIA
	super()


func _process(_delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	if _plano(j.global_position).distance_to(Vector2(CENTRO.x, CENTRO.z)) > 300.0:
		return
	for d: Array in [[M1, "proa", 2.6], [M5, "pier", 1.0]]:
		Marcador.marcar(_pontos[d[1]], str(d[0]), float(d[2]), _aceita(str(d[0])) and not cena.rodando())
	for d: Array in LUTAS:
		Marcador.marcar(_pontos[d[1]], str(d[0]), 1.0, _aceita(str(d[0])) and inimigos.is_empty() and leva == 0)
	_cuidar_dos_inimigos(j)


# ------------------------------------------------------------------ interação
func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando() or progressao == null:
		return {}
	for d: Array in [[M1, "proa", "E — ver quem caiu no convés"], [M5, "pier", "E — zarpar com o Sanji"]]:
		if _aceita(str(d[0])) and _plano(j.global_position).distance_to(_plano(ponto(str(d[1])))) < ALCANCE + 1.5:
			return {"missao": str(d[0]), "dica": str(d[2])}
	return {}


func realizar(missao: String) -> bool:
	if not _aceita(missao):
		return false
	match missao:
		M1:
			progressao.contar_abate("gin_alimentado")
			tocar(_planos_prato(ponto("proa")))
		M5:
			progressao.contar_abate("partida_do_baratie")
			_levar_o_sanji()
			tocar(_planos_partida(ponta_do_pier))
		_:
			return false
	return true


## O Sanji entra no bando (mesmo registro da roleta, sem custo) e, havendo vaga, já vai ao lado do jogador.
func _levar_o_sanji() -> void:
	progressao.recrutar_por_sorteio("sanji", 0)
	var id := Tripulacao.id_do_humano("sanji")
	if P.adicionar(progressao, id):
		var vaga: int = P.estado(progressao).vagas.find("")
		if vaga >= 0:
			P.atribuir(progressao, id, vaga)
	_avisar("Sanji entrou na tripulação (M › Pets)")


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
		leva = 0
		return
	var longe := _plano(j.global_position).distance_to(_plano(ponto(str(luta[1]))))
	if longe > DESISTE:
		sumir_inimigos()
		leva = 0
		return
	if not inimigos.is_empty() or cena.rodando() or longe > CHEGADA and leva == 0:
		_proxima_leva = _agora() + PAUSA_ENTRE_LEVAS
		return
	if leva > 0 and _agora() < _proxima_leva:
		return
	chamar(str(luta[0]))


func chamar(missao: String) -> Array[PersonagemMinePiece]:
	match missao:
		M2:
			_chamar_leva()
		M3:
			nascer("mp_gin", "Gin, o Demônio", ponto("leste"), missao, FACCAO, true, VIDA_GIN, -PI * 0.5)
			_avisar("GIN espera na plataforma de leste!")
		M4:
			nascer("mp_krieg", "Don Krieg", ponto("oeste"), missao, FACCAO, true, VIDA_KRIEG, PI * 0.5)
			_avisar("DON KRIEG, o almirante dos piratas!")
	return inimigos


func _chamar_leva() -> void:
	var k := mini(leva, LEVAS.size() - 1)
	leva = k + 1
	var base := ponto("proa") + Vector3(0, 1.0, 0)
	var n: int = LEVAS[k]
	for i in n:
		var x := (float(i) - float(n - 1) * 0.5) * 3.2
		nascer("mp_pirate_pirate4" if i % 2 == 0 else "mp_pirate_pirate5", "Pirata do Krieg", base + Vector3(x, 0, 6.0), M2, FACCAO)
	if leva == LEVAS.size():
		nascer("mp_pirate_pirate5", "Pearl, a Muralha de Ferro", base, M2, FACCAO, true, VIDA_PEARL, PI, "pi_pearl_ref")
		_avisar("PEARL abordou o Baratie!")
	else:
		_avisar("Os homens do Krieg estão abordando o convés!")


func _chefe_caiu(missao: String) -> void:
	match missao:
		M2:
			progressao.contar_abate("pearl")
			_avisar("Pearl caiu — o convés é seu!")
		M3:
			progressao.contar_abate("gin")
			_avisar("Gin caiu.")
		M4:
			progressao.contar_abate("don_krieg")
			_avisar("DON KRIEG CAIU! O Baratie está salvo.")


func _agora() -> float:
	return Time.get_ticks_msec() / 1000.0


# ------------------------------------------------------------------ roteiros
func _morador(tipo: String, onde: Vector3, olhar: Vector3) -> void:
	var a := _objeto(_modelo(tipo), onde)
	_encarar(a, olhar)
	if a != null and VisualDeMorador.tem(tipo) and VariantesDeHumanoide.substituto(tipo) == "":      # corpo do remaster já vem vestido
		var f := NpcDaIlha.ficha(tipo)
		VisualDeMorador.vestir(a, {"capa": f["capa"], "calca": f["calca"]})


func _planos_prato(p: Vector3) -> Array[Dictionary]:
	var gin := _objeto(_modelo("mp_gin"), p + Vector3(-2.5, 0, 0))
	_encarar(gin, p + Vector3(2.5, 0, 0))
	_morador("npc_sanji_baratie", p + Vector3(1.0, 0, 0), p + Vector3(-2.5, 0, 0))
	return [
		{"dur": 3.2, "de": p + Vector3(5, 3, 7), "para": p + Vector3(-1, 1.2, 0), "fade_in": 0.5,
			"legenda": _legenda("Gin", "\"Eu não tenho dinheiro... mas não como há três dias.\"")},
		{"dur": 3.6, "de": p + Vector3(2, 2.0, 4), "para": p + Vector3(1, 1.5, 0),
			"legenda": _legenda("Sanji", "\"Quem está com fome, come. No mar, essa é a única regra.\"")},
		{"dur": 3.4, "de": p + Vector3(-5, 2.2, 3), "para": p + Vector3(-2.5, 1.3, 0),
			"legenda": _legenda("Gin", "\"Nunca comi nada tão bom... Fujam. O Don Krieg vem aí.\"")},
	]


func _planos_partida(p: Vector3) -> Array[Dictionary]:
	_morador("npc_sanji_baratie", p + Vector3(0.8, 0, -3.0), p + Vector3(0, 0, -12.0))
	_morador("npc_zeff", p + Vector3(-0.8, 0, -9.0), p)
	return [
		{"dur": 3.6, "de": p + Vector3(12, 8, 6), "para": p + Vector3(-6, 3, -18), "fade_in": 0.6,
			"legenda": _legenda("Zeff", "\"Sanji. Não vá pegar um resfriado.\"")},
		{"dur": 3.8, "de": p + Vector3(3, 2.4, 1), "para": p + Vector3(0.8, 1.5, -3),
			"legenda": _legenda("Sanji", "\"Velho de uma figa... obrigado por tudo. Eu não vou esquecer!\"")},
		{"dur": 3.4, "de": p + Vector3(4, 7, 8), "para": p + Vector3(-8, 4, -20), "de_fim": p + Vector3(10, 12, 20),
			"legenda": _legenda("", "Sanji vai atrás do All Blue, o mar onde vivem todos os peixes.")},
	]
