extends RefCounted
## A DOLL LUTA COMO O JOGADOR (18/12/2026, pedido do dono: "o combate corpo a corpo que o jogador está usando"). O corpo dela é o de blocos do
## Minecraft (sem cotovelo nem joelho), então o executor de poses do jogador não a move: o que se copia do estilo DO MOMENTO é o combo — quantos
## golpes, o peso de cada um, o ritmo e o tipo de arma — tocado com os clipes dela. O aviso vermelho e o dano seguem as regras dos inimigos.

const CLIPES := {
	"punhos": ["punch_right", "punch_left", "kick_right", "punch_overhead"],
	"lamina": ["sword_to_right", "sword_to_left", "sword_overhead", "sword_rotate"],
	"machado": ["sword_overhead", "sword_to_right", "sword_to_left", "sword_rotate"],
}


static func tipo_do_jogador(jogador: Node) -> String:
	var ex: Variant = jogador.get("combate_direcional")
	var estilo := str(ex.estilo.id) if ex != null and ex.estilo != null else ""
	if "machado" in estilo:
		return "machado"
	var espada := jogador.get_node_or_null("EspadaDaHistoria")
	return "lamina" if espada != null and bool(espada.get("ativa")) else "punhos"


## [{clipe, dano (fração do golpe mais forte), pausa (s)}], um por golpe de clique do estilo do jogador.
static func combo(jogador: Node) -> Array:
	var clipes: Array = CLIPES[tipo_do_jogador(jogador)]
	var ex: Variant = jogador.get("combate_direcional")
	var golpes: Array = []
	if ex != null and ex.estilo != null:
		for direcao in GolpeDirecional.DIRECOES_BASE:
			var g: GolpeDirecional = ex.estilo.golpe_para(direcao as GolpeDirecional.Direcao)
			if g != null:
				golpes.append(g)
	if golpes.is_empty():
		return [{"clipe": clipes[0], "dano": 1.0, "pausa": 1.0}]
	var forte := 0.001
	for g: GolpeDirecional in golpes:
		forte = maxf(forte, g.dano)
	var saida: Array = []
	for i in golpes.size():
		var g: GolpeDirecional = golpes[i]
		saida.append({"clipe": clipes[i % clipes.size()], "dano": g.dano / forte, "pausa": clampf(g.preparo + g.recuperacao, 0.25, 1.2)})
	return saida


## A katana dela some quando o jogador luta de mãos livres e volta quando ele pega uma arma.
static func mostrar_arma(corpo: Node3D, mostrar: bool) -> void:
	var mao := corpo.find_child("itemMainHand", true, false) as Node3D
	if mao != null:
		mao.visible = mostrar
