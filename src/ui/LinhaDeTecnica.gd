class_name LinhaDeTecnica
extends Control
## O quadro de UMA técnica (19/12/2026, mockup do dono: quadros no canto inferior direito, com a tecla embaixo). Só desenha; quem decide o
## estado é a `TecnicasHud`, e os textos (tecla, tempo) são Labels dela por cima.

const LADO := 56.0
const OURO := Color(1.0, 0.76, 0.24)
const ROXO := Color(0.84, 0.45, 1.0)

var icone: Texture2D = null
var tecla := ""
## "soco", "soco_pesado" ou "sequencia" (Luta); vazio = símbolo pela tecla.
var glifo := ""
var apagada := false
var destacada := false
## 0 = acabou de usar; 1 = pronta.
var progresso := 1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func mostrar(nova_apagada: bool, nova_destacada: bool, novo_progresso: float) -> void:
	var p := snappedf(clampf(novo_progresso, 0.0, 1.0), 1.0 / 120.0)
	if apagada == nova_apagada and destacada == nova_destacada and is_equal_approx(progresso, p):
		return
	apagada = nova_apagada
	destacada = nova_destacada
	progresso = p
	queue_redraw()


func definir_icone(novo: Texture2D) -> void:
	if icone != novo:
		icone = novo
		queue_redraw()


func _draw() -> void:
	ArteDoHud.moldura(self, Rect2(Vector2.ZERO, Vector2(LADO, LADO)), destacada)
	var c := Vector2(LADO * 0.5, LADO * 0.42)
	draw_circle(c, 17.0, Color(ROXO, 0.16))
	var cor := Color(0.55, 0.50, 0.60) if apagada else ROXO
	if glifo == "sequencia":
		for i in 3:
			var x := c.x - 12.0 + i * 9.0
			draw_polyline(PackedVector2Array([Vector2(x, c.y - 9), Vector2(x + 7, c.y), Vector2(x, c.y + 9)]), cor, 3.0, true)
	elif glifo != "":
		var colunas := 4 if glifo == "soco_pesado" else 3
		for col in colunas:
			for f in 3:
				draw_rect(Rect2(c.x - colunas * 3.0 + col * 6.0, c.y - 8.0 + f * 6.0, 5.0, 5.0), cor)
	else:
		_simbolo(c, cor)
	if progresso < 1.0:                                   # a sombra da recarga desce conforme o tempo passa
		draw_rect(Rect2(3.0, 3.0, LADO - 6.0, (LADO - 6.0) * (1.0 - progresso)), Color(0, 0, 0, 0.62))
		draw_rect(Rect2(3.0, LADO - 6.0, (LADO - 6.0) * progresso, 3.0), OURO)


func _simbolo(c: Vector2, cor: Color) -> void:
	match tecla:
		"Z":                                              # turbilhão
			draw_arc(c, 14.0, 0.3, 4.9, 24, cor, 5.0, true)
			draw_arc(c, 7.0, 3.4, 7.6, 18, cor, 3.5, true)
		"X":                                              # três cortes
			for i in 3:
				var d := Vector2(i * 8.0 - 8.0, i * 2.0 - 2.0)
				draw_colored_polygon(PackedVector2Array([c + d + Vector2(8, -14), c + d + Vector2(3, 1), c + d + Vector2(-8, 13), c + d + Vector2(-2, -2)]), cor)
		"C":                                              # estouro
			var p := PackedVector2Array()
			for i in 16:
				p.append(c + Vector2.from_angle(i * TAU / 16.0) * (16.0 if i % 2 == 0 else 7.0))
			draw_colored_polygon(p, cor)
		"V":                                              # estrela
			var e := PackedVector2Array()
			for i in 10:
				e.append(c + Vector2.from_angle(i * TAU / 10.0 - PI * 0.5) * (16.0 if i % 2 == 0 else 6.5))
			draw_colored_polygon(e, cor)
		"F":                                              # asas
			for lado in [-1.0, 1.0]:
				draw_colored_polygon(PackedVector2Array([c + Vector2(2 * lado, 2), c + Vector2(17 * lado, -13), c + Vector2(13 * lado, -1),
					c + Vector2(16 * lado, 4), c + Vector2(9 * lado, 5), c + Vector2(8 * lado, 12), c + Vector2(1 * lado, 7)]), cor)
		_:
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -14), c + Vector2(11, 0), c + Vector2(0, 14), c + Vector2(-11, 0)]), cor)
