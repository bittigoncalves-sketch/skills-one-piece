extends Control
## INVENTÁRIO DO NAVIO (18/12/2026, pedido do dono): uma segunda grade, igual à da mochila, AO LADO dela, com os itens do porão em desenho. Aparece
## só quando o jogador está no (ou ao lado do) próprio barco. Com um item preso ao mouse, clicar aqui guarda; clicar num item do navio o pega no
## mouse (esquerdo) ou manda direto para a mochila (direito ou Shift).

const COLUNAS := 9
const LINHAS := 6                      # 9 × 6 = `porao.VAGAS`
const MARGEM := 8.0
const TOPO := 24.0
const LARGURA := COLUNAS * 18.0 + MARGEM * 2.0
const ALTURA := TOPO + LINHAS * 18.0 + MARGEM

var porao: Node
var mochila: MochilaMinecraft
var progressao: ProgressaoDoPersonagem
var _sobre := -1


func _init() -> void:
	name = "GradeDoNavio"
	mouse_filter = Control.MOUSE_FILTER_STOP


func _process(_delta: float) -> void:
	var perto: bool = porao != null and not str(porao.navio_perto()).is_empty()
	if perto != visible:
		visible = perto
		mochila.largura_reservada = (LARGURA * mochila.escala + 10.0) if perto else 0.0
		mochila.ajustar_ao_espaco()
	if not visible:
		return
	custom_minimum_size = Vector2(LARGURA, ALTURA) * mochila.escala
	if is_visible_in_tree():
		queue_redraw()


func _itens() -> Array:
	return porao.itens(porao.navio_perto()) if porao != null else []


func vaga_em(p: Vector2) -> int:
	var local := p / mochila.escala - Vector2(MARGEM, TOPO)
	if local.x < 0.0 or local.y < 0.0:
		return -1
	var c := int(local.x / 18.0)
	var l := int(local.y / 18.0)
	return l * COLUNAS + c if c < COLUNAS and l < LINHAS else -1


func _draw() -> void:
	var e := mochila.escala
	draw_rect(Rect2(Vector2.ZERO, Vector2(LARGURA, ALTURA) * e), MochilaMinecraft.FUNDO)
	draw_rect(Rect2(Vector2.ZERO, Vector2(LARGURA, ALTURA) * e), MochilaMinecraft.OURO, false, maxf(1.0, e * 0.5))
	var fonte := get_theme_default_font()
	var itens := _itens()
	draw_string(fonte, Vector2(MARGEM, 16) * e, "NAVIO  %d / %d" % [itens.size(), LINHAS * COLUNAS], HORIZONTAL_ALIGNMENT_LEFT, -1, int(8 * e), MochilaMinecraft.OURO)
	for i in LINHAS * COLUNAS:
		var canto := Vector2(MARGEM + (i % COLUNAS) * 18.0, TOPO + (i / COLUNAS) * 18.0)
		draw_rect(Rect2(canto * e, Vector2(16, 16) * e), MochilaMinecraft.FUNDO_DO_SLOT)
		if i < itens.size():
			var id := str(itens[i].id)
			var textura := mochila._textura_de(id)
			if textura != null:
				draw_texture_rect(textura, Rect2(canto * e, Vector2(16, 16) * e), false)
			else:
				draw_string(fonte, (canto + Vector2(1, 9)) * e, mochila._nome_de(id).substr(0, 3), HORIZONTAL_ALIGNMENT_LEFT, -1, int(6 * e))
			if int(itens[i].n) > 1:
				draw_string(fonte, (canto + Vector2(0, 16)) * e, str(int(itens[i].n)), HORIZONTAL_ALIGNMENT_RIGHT, 16 * e, int(7 * e))
		if i == _sobre:
			draw_rect(Rect2(canto * e, Vector2(16, 16) * e), MochilaMinecraft.COR_DE_DESTAQUE)


func _get_tooltip(p: Vector2) -> String:
	var i := vaga_em(p)
	var itens := _itens()
	return mochila._nome_de(str(itens[i].id)) if i >= 0 and i < itens.size() else ""


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_sobre = vaga_em((e as InputEventMouseMotion).position)
	elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		var b := e as InputEventMouseButton
		if b.button_index == MOUSE_BUTTON_LEFT or b.button_index == MOUSE_BUTTON_RIGHT:
			clicar(vaga_em(b.position), b.button_index == MOUSE_BUTTON_RIGHT or b.shift_pressed)
			accept_event()


## Público para os testes: `direto` = botão direito / Shift.
func clicar(vaga: int, direto: bool) -> void:
	if not progressao.inventario.cursor.isEmpty():
		var motivo: String = porao.guardar_do_cursor()
		if not motivo.is_empty():
			mochila.avisou.emit(motivo)
		return
	if vaga < 0 or vaga >= _itens().size():
		return
	var texto: String = porao.pegar(vaga) if direto else porao.pegar_no_cursor(vaga)
	if not texto.is_empty():
		mochila.avisou.emit(texto)
