class_name CutsceneDeVideo
extends CanvasLayer
# ============================================================================
#  CUTSCENE EM VÍDEO (27/11/2026). Toca um .ogv (Theora, único formato de vídeo do Godot) em tela cheia por cima de tudo, com o jogo PAUSADO, e devolve o jogo como estava.
#  Origem dos vídeos: projeto Unity `~/dev/unity-assets-cutscenes` (Timeline + Cinemachine → quadros → ffmpeg/libtheora); ver docs/CUTSCENES_UNITY.md.
#  Pular: Esc, Enter, Espaço ou clique, depois de 0,4 s (para a tecla que fechou o diálogo não pular junto). Arquivo ausente/inválido: não toca e avisa `terminou` na hora.
#  Decisão (benefício / custo / risco): vídeo pré-renderizado leva a cena do Unity ao jogo sem reimplementar Timeline/Cinemachine no Godot; custo: não reage ao visual do jogador
#  (roupa, fruta), sem áudio por ora e ~2–3 MB por ato. Gatilho para trocar: quando a cutscene precisar usar o corpo/aparência real do jogador → refazer em Godot (AnimationPlayer).
# ============================================================================
signal terminou(pulada: bool)

const GRACA_DO_PULO := 0.4
const CAMADA := 120

var caminho := ""
var _video: VideoStreamPlayer
var _pausado_antes := false
var _tempo := 0.0
var _acabou := false


## Cria e toca. `pai` precisa estar na árvore. Devolve o nó (ou null se o arquivo não existe: aí `terminou` não é emitido, quem chamou segue direto).
static func tocar(pai: Node, arquivo: String) -> CutsceneDeVideo:
	if not ResourceLoader.exists(arquivo):
		push_warning("[Cutscene] vídeo ausente: " + arquivo)
		return null
	var c := CutsceneDeVideo.new()
	c.caminho = arquivo
	pai.add_child(c)
	return c


func _ready() -> void:
	name = "CutsceneDeVideo"
	layer = CAMADA
	process_mode = Node.PROCESS_MODE_ALWAYS          # roda com o jogo pausado
	_pausado_antes = get_tree().paused
	get_tree().paused = true
	var fundo := ColorRect.new()
	fundo.color = Color.BLACK
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(fundo)
	_video = VideoStreamPlayer.new()
	_video.set_anchors_preset(Control.PRESET_FULL_RECT)
	_video.expand = true
	_video.stream = load(caminho)
	_video.finished.connect(func(): _encerrar(false))
	fundo.add_child(_video)
	var dica := Label.new()
	dica.text = "Esc · pular"
	dica.add_theme_color_override("font_color", Color(1, 1, 1, 0.55))
	dica.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	dica.offset_left = -170
	dica.offset_top = -40
	fundo.add_child(dica)
	_video.play()
	if not _video.is_playing():                      # stream inválido: não prende o jogador numa tela preta
		_encerrar(false)


func _process(delta: float) -> void:
	_tempo += delta


func _input(evento: InputEvent) -> void:
	if _acabou or _tempo < GRACA_DO_PULO:
		return
	var tecla := false
	if evento is InputEventKey:
		var k := evento as InputEventKey
		tecla = k.pressed and not k.echo and k.keycode in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]
	var clique := evento is InputEventMouseButton and (evento as InputEventMouseButton).pressed
	if tecla or clique:
		get_viewport().set_input_as_handled()
		pular()


func pular() -> void:
	_encerrar(true)


func _encerrar(pulada: bool) -> void:
	if _acabou:
		return
	_acabou = true
	if is_instance_valid(_video):
		_video.stop()
	get_tree().paused = _pausado_antes
	terminou.emit(pulada)
	queue_free()


func tocando() -> bool:
	return not _acabou and is_instance_valid(_video) and _video.is_playing()
