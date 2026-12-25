class_name VisualDoZoro
extends RefCounted
# ============================================================================
#  O ZORO DE SHELLS TOWN (05/12/2026), pela folha do Codex art_src/references/shells_town_codex/zoro_amarrado_e_de_pe.png:
#  bandana preta (tools/blender/shells_town_visual.py), cabelo verde, camisa clara, haramaki verde (a barriga pintada), calça
#  verde-escura, 3 brincos e as 3 espadas na cintura — o mesmo corpo em caixas dos moradores (`MoradorDaDawn.vestir_corpo`).
#  Um visual só para a cruz, as cenas do arco e o tripulante recrutado (`TripulanteHumano` com `recrutado.visual`).
#  Amarrado, ele está SEM as espadas (estão com o Helmeppo até a missão 3).
# ============================================================================
const P := preload("res://src/historia/tripulantes/provisoes.gd")
const NOME := "Roronoa Zoro"
const ID := "zoro"
## Pose amarrado na cruz (graus; somada pelo `ProceduralAnimator` via meta `pose_de_skill` no nó "Corpo"): braços abertos na trave,
## cabeça baixa de cansaço, pernas juntas.
const POSE_AMARRADO_GRAUS := {
	"UpperArm_L": Vector3(0, 0, -84), "UpperArm_R": Vector3(0, 0, 84),        # (+84/−84 dobrava os braços para DENTRO, na frente do peito)
	"ForeArm_L": Vector3(0, 0, -4), "ForeArm_R": Vector3(0, 0, 4),
	"Head": Vector3(16, 0, 0),
}


## O visual (JSON-seguro: cores em hex) — também é o que se grava com o recruta.
static func visual(com_espadas := true) -> Dictionary:
	var aparencia := {"porte": "musculoso", "cabelo": "curto", "cor_cabelo": "verde", "acc_cabeca": "bandana_zoro",
		"acc_orelhas": "brincos_longos_piercing"}
	if com_espadas:
		aparencia["acc_cintura"] = "espadas_zoro"
	return {"corpo": "masculino", "tom": "claro", "aparencia": aparencia,
		"capa": "e8e2d4", "barriga": "3f8f3a", "calca": "283328"}


## O corpo pronto, filho de `pai` (rótulo com o nome, idle animado). `vida` vale para o tripulante.
## Entra na árvore ANTES de montar, como o `AliadoDaTripulacao`: montado fora dela, o rig nascia com 6–9 m de altura (05/12/2026).
static func montar(pai: Node, com_espadas := true, vida := 100.0) -> TripulanteHumano:
	var t := TripulanteHumano.new()
	pai.add_child(t)
	t.montar(ID, null, {"visual": visual(com_espadas), "nome": NOME, "vida": vida, "modelo": ""})
	return t


# ------------------------------------------------------------------ a entrada na tripulação (05/12/2026)
## Chave fixa nos recrutas: começa com `recruta_` (o prefixo que `Tripulacao.disponiveis` lê) e não colide com a sequência das capturas.
const CHAVE := "recruta_zoro"
const VIDA := 420.0
enum Entrada { ENTROU, PENDENTE, JA_ESTAVA }


## Grava o Zoro como recruta (uma vez) e tenta pô-lo na tripulação. Tripulação cheia → fica `pendente` e entra quando abrir vaga
## (chamar de novo). Depois que entrou, `pendente` vira false: se o jogador o tirar, ele não volta sozinho.
static func recrutar(prog: ProgressaoDoPersonagem) -> Entrada:
	var dados := prog.dados_de("recrutas")                  # CÓPIA profunda: toda mudança volta por `gravar_dados`
	if dados.has(CHAVE) and not bool((dados[CHAVE] as Dictionary).get("pendente", false)):
		return Entrada.JA_ESTAVA
	if not dados.has(CHAVE):
		dados[CHAVE] = {"modelo": "", "nome": NOME, "vida": VIDA, "visual": visual(true), "perfil": ID, "pendente": true}
		prog.gravar_dados("recrutas", dados)               # o registro vai para o save mesmo sem vaga (e `Tripulacao.aliado` já o enxerga)
	var id := Tripulacao.id_do_humano(CHAVE)
	if not P.adicionar(prog, id):
		return Entrada.PENDENTE
	(dados[CHAVE] as Dictionary)["pendente"] = false
	prog.gravar_dados("recrutas", dados)
	var vaga: int = P.estado(prog).vagas.find("")
	if vaga >= 0:
		P.atribuir(prog, id, vaga)
	return Entrada.ENTROU


static func na_tripulacao(prog: ProgressaoDoPersonagem) -> bool:
	var r: Variant = prog.dados_de("recrutas").get(CHAVE)
	return r is Dictionary and not bool((r as Dictionary).get("pendente", false))


static func amarrar(t: TripulanteHumano, sim: bool) -> void:
	var corpo := t.corpo() if t != null else null
	if corpo == null:
		return
	if not sim:
		corpo.remove_meta("pose_de_skill")
		return
	var pose := {}
	for osso: String in POSE_AMARRADO_GRAUS:
		pose[osso] = (POSE_AMARRADO_GRAUS[osso] as Vector3) * PI / 180.0
	corpo.set_meta("pose_de_skill", pose)
