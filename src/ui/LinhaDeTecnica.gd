class_name LinhaDeTecnica
extends Control
## A faixa de UMA técnica no HUD compacto (18/12/2026, mockup do dono): pontas em bico com
## filete dourado, caixa da tecla, ícone e barra de recarga. Só desenha; quem decide o
## estado é a `TecnicasHud`, e os textos (tecla, nome, tempo) são Labels dela por cima.

const ALTURA := 30.0
const BICO := 11.0          # quanto a ponta avança de cada lado
const LADO_DA_TECLA := 26.0
const X_DA_TECLA := BICO + 1.0
const X_DO_ICONE := X_DA_TECLA + LADO_DA_TECLA + 8.0
const LADO_DO_ICONE := 20.0
const X_DO_NOME := X_DO_ICONE + LADO_DO_ICONE + 8.0

const FUNDO := Color(0.05, 0.07, 0.06, 0.80)
const BORDA := Color(0.75, 0.75, 0.68, 0.38)
const OURO := Color(1.0, 0.76, 0.24)

var icone: Texture2D = null
## "soco", "soco_pesado" ou "sequencia": desenhado em código no lugar do ícone (Luta).
var glifo := ""
var apagada := false
var destacada := false
## 0 = acabou de usar; 1 = pronta (a barra some).
var progresso := 1.0

var _caixa := StyleBoxFlat.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caixa.bg_color = Color(0.03, 0.04, 0.04, 0.92)
	_caixa.set_border_width_all(2)
	_caixa.set_corner_radius_all(5)


func mostrar(nova_apagada: bool, nova_destacada: bool, novo_progresso: float) -> void:
	# Degraus de 1/120: a barra anda lisa sem redesenhar quando nada muda na tela.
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
	var l := size.x
	var meio := ALTURA * 0.5
	var alfa := 0.62 if apagada else 1.0
	var forma := PackedVector2Array([Vector2(0, meio), Vector2(BICO, 0), Vector2(l - BICO, 0),
		Vector2(l, meio), Vector2(l - BICO, ALTURA), Vector2(BICO, ALTURA)])
	draw_colored_polygon(forma, Color(FUNDO, FUNDO.a * alfa))
	var borda := Color(OURO, 0.85) if destacada else Color(BORDA, BORDA.a * alfa)
	draw_line(forma[1], forma[2], borda, 1.0)
	draw_line(forma[5], forma[4], borda, 1.0)
	var ouro := Color(OURO, alfa)
	draw_polyline(PackedVector2Array([forma[1], forma[0], forma[5]]), ouro, 2.0, true)
	draw_polyline(PackedVector2Array([forma[2], forma[3], forma[4]]), ouro, 2.0, true)
	_caixa.border_color = Color(0.68, 0.68, 0.66, alfa)
	draw_style_box(_caixa, Rect2(X_DA_TECLA, (ALTURA - LADO_DA_TECLA) * 0.5, LADO_DA_TECLA, LADO_DA_TECLA))
	var area := Rect2(X_DO_ICONE, (ALTURA - LADO_DO_ICONE) * 0.5, LADO_DO_ICONE, LADO_DO_ICONE)
	var tinta := Color(0.75, 0.75, 0.75, 0.55) if apagada else Color.WHITE
	if glifo == "sequencia":
		for i in 3:
			var x := area.position.x + i * 7.0
			draw_polyline(PackedVector2Array([Vector2(x, area.position.y + 4), Vector2(x + 5, meio),
				Vector2(x, area.end.y - 4)]), ouro if not apagada else tinta, 2.5, true)
	elif glifo != "":
		_punho(area, ouro if not apagada else tinta, glifo == "soco_pesado")
	elif icone != null:
		draw_texture_rect(icone, area, false, tinta)
	if progresso < 1.0:
		var x0 := X_DO_NOME
		var comprimento := l - BICO - 4.0 - x0
		draw_rect(Rect2(x0, ALTURA - 4.0, comprimento, 3.0), Color(0.4, 0.4, 0.38, 0.55))
		draw_rect(Rect2(x0, ALTURA - 4.0, comprimento * progresso, 3.0), OURO)


## Punho em "pixels", como no mockup; o pesado é mais largo. Medidas inteiras: com fração
## de pixel os vãos entre os dedos sumiam (captura de 18/12/2026).
func _punho(area: Rect2, cor: Color, pesado: bool) -> void:
	var colunas := 4 if pesado else 3
	var x0 := floorf(area.position.x + (area.size.x - colunas * 5.0) * 0.5) + 1.0
	var y0 := floorf(area.position.y) + 1.0
	for c in colunas:
		for f in 3:
			draw_rect(Rect2(x0 + c * 5.0, y0 + f * 5.0, 4.0, 4.0), cor)
	draw_rect(Rect2(x0 - 4.0, y0 + 7.0, 3.0, 7.0), cor)                    # polegar
	draw_rect(Rect2(x0 + 2.0, y0 + 15.0, colunas * 5.0 - 6.0, 4.0), cor)   # pulso
