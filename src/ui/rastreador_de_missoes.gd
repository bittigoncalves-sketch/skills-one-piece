extends Label
# ============================================================================
#  MISSÕES EM ANDAMENTO NA TELA (08/10/2026): "Bandidos no campo — 2 / 5", e quando
#  a meta chega, "volte ao Guarda da vila". Abaixo das barras de vida e energia (17/10/2026,
#  pedido do dono; era o canto superior direito); sem missão em andamento mostra a PRÓXIMA
#  que já dá para começar. Some sem texto e com menu aberto. Atualiza quando o progresso muda.
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")

## Ilhas onde a tela mostra UMA missão por vez (04/12/2026, pedido do dono: "na ilha dos macacos só deve aparecer uma missão por vez").
## Qual: a de NPC em andamento (aceita/pronta) > a paralela da ilha (O Rei da Selva) > a primeira "Próxima". Os ícones seguem a escolhida.
## GATILHO: outra ilha pedir o mesmo → só acrescentar aqui; pedir para TODAS → trocar a lista por uma regra geral.
const UMA_POR_VEZ := [Ilhas.MACACOS]

const ESPACO := 10.0
const LARGURA := 340.0   # a das barras

var progressao: ProgressaoDoPersonagem
var abaixo_de: Control   # as barras de vida e energia
var espaco_extra := 0.0
var _ilha_vista := ""
var _crise_vista := ""          # a linha da crise (tempo e quedas) muda sem `mudou`
const Consequencias := preload("res://src/historia/consequencias/regras.gd")
var _icones: HBoxContainer      # ícones (do Codex) das missões em andamento que têm `icone`, abaixo do texto (Ilha dos Macacos v2)


func _ready() -> void:
	name = "RastreadorDeMissoes"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(20.0, 120.0)
	size = Vector2(LARGURA, 0.0)
	horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	# Texto longo ("volte ao Guarda da vila") quebra dentro da caixa, não passa da borda.
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_theme_font_size_override("font_size", 17)
	add_theme_color_override("font_shadow_color", Color.BLACK)
	add_theme_constant_override("shadow_offset_x", 1)
	add_theme_constant_override("shadow_offset_y", 1)
	add_theme_color_override("font_color", ArteDoHud.OURO_CLARO)
	var quadro := StyleBoxFlat.new()
	quadro.bg_color = ArteDoHud.FUNDO
	quadro.set_border_width_all(2)
	quadro.border_color = ArteDoHud.OURO
	quadro.set_corner_radius_all(4)
	quadro.content_margin_left = 42.0                 # o pergaminho
	quadro.content_margin_right = 10.0
	quadro.content_margin_top = 6.0
	quadro.content_margin_bottom = 6.0
	add_theme_stylebox_override("normal", quadro)
	_icones = HBoxContainer.new()
	_icones.name = "Icones"
	_icones.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icones.add_theme_constant_override("separation", 6)
	add_child(_icones)
	if progressao != null:
		progressao.mudou.connect(atualizar)
	atualizar()


## Pergaminho na margem do quadro.
func _draw() -> void:
	if text.is_empty():
		return
	draw_rect(Rect2(12, 10, 18, 22), Color(0.90, 0.80, 0.55))
	draw_rect(Rect2(9, 7, 24, 5), ArteDoHud.OURO)
	draw_rect(Rect2(9, 30, 24, 5), ArteDoHud.OURO)
	for i in 3:
		draw_rect(Rect2(15, 15 + i * 5, 12, 2), ArteDoHud.MADEIRA)


func _process(_delta: float) -> void:
	if progressao != null and progressao.ilha != _ilha_vista:
		_ilha_vista = progressao.ilha            # trocar de ilha muda as missões "Próxima" (o detector não emite `mudou`)
		atualizar()
	if Consequencias.linha_de_tela(progressao) != _crise_vista:
		atualizar()
	if abaixo_de != null:
		position = abaixo_de.position + Vector2(0.0, abaixo_de.size.y + ESPACO + espaco_extra)
		size = Vector2(LARGURA, 0.0)   # a altura encolhe até o texto
	if _icones != null:
		_icones.position = Vector2(0.0, get_combined_minimum_size().y + 4.0)
	var hud := get_parent()
	visible = not text.is_empty() and not (hud != null and hud.has_method("is_menu_open") and hud.call("is_menu_open"))


func atualizar() -> void:
	var entradas := escolher(entradas_de(progressao), str(progressao.get("ilha")) if progressao != null else "")
	var partes: PackedStringArray = []
	_crise_vista = Consequencias.linha_de_tela(progressao)
	if not _crise_vista.is_empty():
		partes.append(_crise_vista)
	_ids_na_tela.clear()
	for e in entradas:
		partes.append(str(e["texto"]))
		_ids_na_tela.append(str(e["id"]))
	text = "\n".join(partes)
	_atualizar_icones()


var _ids_na_tela: Array[String] = []


## Só as missões ACEITAS (19/12/2026, pedido do dono), na ordem da tabela: {id, texto, prioridade} (0 = missão de NPC, 1 = paralela).
static func entradas_de(prog: Object) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	if prog == null:
		return saida
	for id in Missoes.TABELA:
		var d := Missoes.dados(id)
		var prioridade := 1 if bool(d.get("paralela", false)) else 0
		match prog.call("estado_da_missao", id):
			Missoes.ACEITA:
				saida.append({"id": id, "prioridade": prioridade, "texto": "◆ %s — %s" % [d["nome"], Missoes.contagem(id, prog)]})
			Missoes.PRONTA:
				saida.append({"id": id, "prioridade": prioridade, "texto": "◆ %s — volte ao %s" % [d["nome"], NpcDaIlha.ficha(str(d["npc"])).get("nome", "NPC")]})
	return saida


## Nas ilhas de `UMA_POR_VEZ` fica só a de menor prioridade (empate: a primeira da tabela); nas outras, todas.
static func escolher(entradas: Array[Dictionary], ilha: String) -> Array[Dictionary]:
	if not UMA_POR_VEZ.has(ilha) or entradas.size() <= 1:
		return entradas
	var melhor := entradas[0]
	for e in entradas:
		if int(e["prioridade"]) < int(melhor["prioridade"]):
			melhor = e
	var saida: Array[Dictionary] = [melhor]
	return saida


func _atualizar_icones() -> void:
	if _icones == null:
		return
	for filho in _icones.get_children():
		filho.queue_free()
	if progressao == null:
		return
	for id in Missoes.TABELA:
		var d := Missoes.dados(id)
		var estado: String = progressao.estado_da_missao(id)
		if not d.has("icone") or not (estado == Missoes.ACEITA or estado == Missoes.PRONTA) or not _ids_na_tela.has(id):
			continue
		var imagem := Image.load_from_file(ProjectSettings.globalize_path(str(d["icone"])))
		if imagem == null:
			continue
		var tr := TextureRect.new()
		tr.texture = ImageTexture.create_from_image(imagem)
		tr.custom_minimum_size = Vector2(36, 36)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tr.tooltip_text = str(d["nome"])
		tr.modulate = Color(0.75, 1.0, 0.75) if estado == Missoes.PRONTA else Color.WHITE
		_icones.add_child(tr)
