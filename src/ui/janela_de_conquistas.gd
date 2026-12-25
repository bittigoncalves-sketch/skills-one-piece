class_name JanelaDeConquistas
extends VBoxContainer
## JANELA DE CONQUISTAS. As 123 conquistas do Mine Piece (09/11/2026, item 10 da auditoria) eram concedidas e travavam golpes, mas o jogador não via nenhuma;
## desde 11/11/2026 a aba mostra a ÁRVORE DE RAÍZES (`ArvoreDeConquistas`): o caminho entre as conquistas, a dificuldade em cor e forma, o que já foi
## aceso. Aqui só moram o cabeçalho (total feito) e os botões da vista. Só LÊ: o estado é `ProgressaoDoPersonagem.conquistas_mod` ({id: [critérios
## feitos]}) e as definições são `McConquistas`. As de gatilho `tick` (concedidas sozinhas, sem aviso) não contam no total: não são conquistas que o jogador "faz".

var progressao: ProgressaoDoPersonagem
var arvore: ArvoreDeConquistas
var _titulo: Label
var _barra: ProgressBar
var _total: Label
var _chips := {}                      # nível → Label colorida "Fácil 12/40"


func ligar(prog: ProgressaoDoPersonagem) -> void:
	progressao = prog
	if is_node_ready():
		_ligar_progressao()


## Cabeçalho remodelado (16/12/2026, pedido do dono): uma barra de PROGRESSO real (antes só o texto "CONQUISTAS · n / N") e, ao lado, o placar por
## dificuldade — a legenda que ficava dentro do desenho da árvore subiu para cá, com a mesma cor de cada nível.
func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 6)
	var topo := HBoxContainer.new()
	topo.name = "Cabecalho"
	topo.add_theme_constant_override("separation", 12)
	add_child(topo)
	_titulo = EstiloDaHistoria.rotulo("CONQUISTAS", EstiloDaHistoria.DOURADO, 18)
	topo.add_child(_titulo)
	_barra = ProgressBar.new()
	_barra.name = "Progresso"
	_barra.show_percentage = false
	_barra.custom_minimum_size = Vector2(220, 14)
	_barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0, 0, 0, 0.45)
	fundo.set_corner_radius_all(3)
	fundo.border_color = Color(EstiloDaHistoria.DOURADO, 0.35)
	fundo.set_border_width_all(1)
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = EstiloDaHistoria.DOURADO
	cheio.set_corner_radius_all(3)
	_barra.add_theme_stylebox_override("background", fundo)
	_barra.add_theme_stylebox_override("fill", cheio)
	topo.add_child(_barra)
	_total = EstiloDaHistoria.rotulo("", EstiloDaHistoria.TEXTO, 15)
	topo.add_child(_total)
	for nv: String in ArvoreDeConquistas.ORDEM_DOS_NIVEIS:
		var info: Dictionary = ArvoreDeConquistas.NIVEIS[nv]
		var chip := EstiloDaHistoria.rotulo("", (info["cor"] as Color).lerp(Color.WHITE, 0.2), 14)
		chip.name = "Nivel_" + nv
		_chips[nv] = chip
		topo.add_child(chip)
	var espaco := Control.new()
	espaco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(espaco)
	arvore = ArvoreDeConquistas.new()
	arvore.name = "Arvore"
	topo.add_child(EstiloDaHistoria.botao("Ver tudo", func(): arvore.ver_tudo()))
	topo.add_child(EstiloDaHistoria.botao("Centralizar", func(): arvore.centralizar()))
	add_child(arvore)
	if progressao != null:
		_ligar_progressao()


func _ligar_progressao() -> void:
	arvore.ligar(progressao)
	if not progressao.mudou.is_connected(_ao_mudar):
		progressao.mudou.connect(_ao_mudar)
	atualizar()


func _ao_mudar() -> void:
	if is_visible_in_tree():
		atualizar()


## Conquistas que o jogador faz: definidas, com título e que não são as automáticas do primeiro tick.
static func visiveis() -> Array:
	var saida := []
	for id: String in McConquistas.definicoes():
		var d: Variant = McConquistas.definicoes()[id]
		if d != null and d.titulo != "" and d.gatilho != "tick":
			saida.append(d)
	return saida


static func feita(prog: ProgressaoDoPersonagem, d) -> bool:
	if prog == null:
		return false
	var feitos: Array = prog.conquistas_mod.get(d.id, [])
	return not d.criterios.is_empty() and d.criterios.all(func(c): return feitos.has(c))


func atualizar() -> void:
	if arvore == null:
		return
	arvore.atualizar()
	var cont := arvore.contagem()
	var feitas := 0
	var todas := 0
	for nv: String in ArvoreDeConquistas.ORDEM_DOS_NIVEIS:
		var f: Array = cont[nv]
		feitas += int(f[0])
		todas += int(f[1])
		(_chips[nv] as Label).text = "%s %d/%d" % [ArvoreDeConquistas.NIVEIS[nv]["nome"], f[0], f[1]]
	_barra.max_value = maxf(float(todas), 1.0)
	_barra.value = float(feitas)
	_total.text = "%d / %d" % [feitas, todas]
