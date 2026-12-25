extends RefCounted
## ROB LUCCI PRONTO (09/12/2026, pedido do dono): personagem pré-montado do Modo História. Tem save PRÓPRIO (o personagem
## criado pelo jogador não é tocado), começa com a Neko Neko no Mi Leopardo e é da Marinha para sempre (`Reputacao.fixar_lado`).
const ID := "lucci"
const TITULO := "Rob Lucci"
const NOTA := "Rob Lucci: Neko Neko Leopardo, sempre da Marinha. Save separado."
const PROGRESSO := "user://historia/progresso_lucci.json"
const FRUTA := "neko_neko_leopard"
const CORPO := "masculino"
## Visual CP9: terno preto, cartola, cabelo longo e preto (só opções que o catálogo já tem).
const APARENCIA := {"porte": "musculoso", "cabelo": "cabelo_longo_camadas", "cor_cabelo": "preto", "roupa": "terno",
	"cor_roupa": "preto", "calca": "escura", "sapatos": "pretos", "acc_cabeca": "cartola", "acc_rosto": "barba_curta",
	"sobrancelhas": "retas"}
const VisualLucci := preload("res://src/historia/lucci/visual_lucci.gd")


## Só monta o personagem na PRIMEIRA vez; nas seguintes o save manda (nível, itens, aparência mudada…).
static func preparar(progressao: ProgressaoDoPersonagem) -> void:
	if progressao.corpo.is_empty():
		progressao.corpo = CORPO
		progressao.aparencia = ProgressaoDoPersonagem.AparenciaHistoria.normalizar(APARENCIA)
		progressao.comer_fruta(FRUTA)      # fruta, skill e item na mão de uma vez
	Reputacao.fixar_lado(progressao, Reputacao.MARINHA)


static func vestir(jogador: Player) -> void:
	if jogador == null or jogador.has_node("VisualLucci"):
		return
	var visual := VisualLucci.new()
	visual.name = "VisualLucci"
	jogador.add_child(visual)
