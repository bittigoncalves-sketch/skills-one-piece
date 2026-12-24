class_name SoruHud
extends Control
## Ícone pequeno do Soru (19/12/2026, pedido do dono): a tecla R e a recarga. Só aparece com o Soru comprado; fica acima das técnicas.

const ESCALA := 0.8
const LADO := LinhaDeTecnica.LADO * ESCALA
const MARGEM := 16.0

var tecnicas: Control                 # para não cobrir o menu de técnicas, que cresce em linhas
var _quadro: LinhaDeTecnica
var _tempo: Label
var _motivo: Label
var _negado_ate_ms := 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(LADO, LADO)
	_quadro = LinhaDeTecnica.new()
	_quadro.glifo = "sequencia"
	_quadro.scale = Vector2.ONE * ESCALA
	add_child(_quadro)
	var letra := _texto(11, HORIZONTAL_ALIGNMENT_RIGHT, VERTICAL_ALIGNMENT_BOTTOM)
	letra.text = "R"
	letra.size = Vector2(LADO - 4.0, LADO - 2.0)
	_tempo = _texto(13, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	_tempo.size = Vector2(LADO, LADO * 0.64)          # em cima: não cobre o R
	_motivo = _texto(12, HORIZONTAL_ALIGNMENT_RIGHT, VERTICAL_ALIGNMENT_BOTTOM)
	_motivo.size = Vector2(420.0, 20.0)
	_motivo.position = Vector2(LADO - 420.0, -22.0)   # acima do ícone, alinhado à direita
	_motivo.add_theme_color_override("font_color", Color(1.0, 0.55, 0.45))
	visible = false


## O Soru foi recusado: o ícone pisca em vermelho e diz por quê.
func negar(motivo: String) -> void:
	if _motivo == null:
		return
	_motivo.text = motivo
	_negado_ate_ms = Time.get_ticks_msec() + 1600


func _texto(tamanho: int, h: HorizontalAlignment, v: VerticalAlignment) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = h
	l.vertical_alignment = v
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(l)
	return l


func atualizar(jogador: Node, prog: Variant) -> void:
	visible = jogador != null and is_instance_valid(jogador) and prog != null and bool(prog.desbloqueios.get("soru", false))
	if not visible:
		return
	var soru := MiraESoru.de(jogador)
	var resta := soru.recarga_restante()
	var sem_energia: bool = float(jogador.energy) + 0.001 < MiraESoru.CUSTO_DO_SORU
	_quadro.mostrar(sem_energia, resta <= 0.0 and not sem_energia, 1.0 - resta / MiraESoru.RECARGA_DO_SORU)
	_tempo.text = "%.1f" % resta if resta > 0.0 else ""
	var negado := Time.get_ticks_msec() < _negado_ate_ms
	_motivo.visible = negado
	_quadro.modulate = Color(1.0, 0.45, 0.4) if negado else Color.WHITE
	var base := get_viewport_rect().size.y - MARGEM
	if tecnicas != null and tecnicas.visible:
		for filho in tecnicas.get_children():
			if filho is Control and (filho as Control).visible:
				base = minf(base, (filho as Control).get_global_rect().position.y - 6.0)
	global_position = Vector2(get_viewport_rect().size.x - MARGEM - LADO, base - LADO)
