extends RefCounted
## JABRA PRONTO (09/12/2026, pedido do dono): CP9, Inu Inu no Mi modelo Lobo, sempre da Marinha, save próprio.
## No V ele chama a alcateia (lobo branco e preto) no lugar da técnica que a fruta tinha nessa tecla.
const ID := "jabra"
const TITULO := "Jabra"
const NOTA := "Jabra: Inu Inu Lobo, sempre da Marinha. V chama os dois lobos. Save separado."
const PROGRESSO := "user://historia/progresso_jabra.json"
const FRUTA := "inu_inu_wolf"
const CORPO := "masculino"
## Visual CP9: jaqueta preta, trança, óculos na testa e cavanhaque (só opções que o catálogo já tem).
const APARENCIA := {"porte": "musculoso", "cabelo": "cabelo_tranca_lateral", "cor_cabelo": "preto", "roupa": "jaqueta",
	"cor_roupa": "preto", "calca": "escura", "sapatos": "pretos", "acc_cabeca": "goggles_steampunk",
	"acc_rosto": "barba_curta", "sobrancelhas": "espessas"}
const VisualJabra := preload("res://src/historia/jabra/visual_jabra.gd")
const Alcateia := preload("res://src/historia/jabra/alcateia_do_jabra.gd")


## Só monta o personagem na PRIMEIRA vez; nas seguintes o save manda.
static func preparar(progressao: ProgressaoDoPersonagem) -> void:
	if progressao.corpo.is_empty():
		progressao.corpo = CORPO
		progressao.aparencia = ProgressaoDoPersonagem.AparenciaHistoria.normalizar(APARENCIA)
		progressao.comer_fruta(FRUTA)
	Reputacao.fixar_lado(progressao, Reputacao.MARINHA)


static func vestir(jogador: Player) -> void:
	if jogador == null or jogador.has_node("VisualJabra"):
		return
	var alcateia := Alcateia.new()
	alcateia.name = "AlcateiaDoJabra"        # o ControladorFrutaDoMod procura por este nome
	jogador.add_child(alcateia)
	var visual := VisualJabra.new()
	visual.name = "VisualJabra"
	jogador.add_child(visual)
