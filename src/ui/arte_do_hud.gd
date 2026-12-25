class_name ArteDoHud
extends RefCounted
## Peças comuns do HUD do mockup do dono (19/12/2026): moldura de madeira com filete dourado e ícones em "pixels". Tudo desenhado em código.

const FUNDO := Color(0.10, 0.07, 0.05, 0.90)
const MADEIRA := Color(0.24, 0.15, 0.08)
const OURO := Color(0.86, 0.64, 0.24)
const OURO_CLARO := Color(1.0, 0.86, 0.45)
const VIDA := Color(0.88, 0.18, 0.18)
const ENERGIA := Color(0.20, 0.72, 0.95)
const FOME := Color(0.93, 0.58, 0.18)
const SEDE := Color(0.25, 0.60, 0.95)

const ICONES := {
	"coracao": [".XX.XX.", "XXXXXXX", "XXXXXXX", ".XXXXX.", "..XXX..", "...X..."],
	"raio": ["...XXX", "..XXX.", ".XXX..", "XXXXXX", "...XX.", "..XX..", ".XX..."],
	"carne": ["..XXX..", ".XXXXX.", ".XXXXX.", "..XXXX.", "...XX..", ".XXX...", ".X....."],
	"gota": ["...X...", "..XXX..", "..XXX..", ".XXXXX.", "XXXXXXX", "XXXXXXX", ".XXXXX."],
	"cara": [".XXXXX.", "XXXXXXX", "X.....X", "..X.X..", ".......", ".XXXXX."],
}


static func moldura(ci: CanvasItem, r: Rect2, destaque := false) -> void:
	ci.draw_rect(r.grow(1.0), Color(0, 0, 0, 0.55), false, 2.0)
	ci.draw_rect(r, FUNDO)
	ci.draw_rect(r.grow(-1.0), OURO_CLARO if destaque else OURO, false, 2.0)
	ci.draw_rect(r.grow(-3.0), MADEIRA, false, 2.0)
	for canto in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		ci.draw_rect(Rect2(canto - Vector2(3, 3), Vector2(6, 6)), OURO_CLARO if destaque else OURO)


static func icone(ci: CanvasItem, nome: String, centro: Vector2, px: float, cor: Color) -> void:
	var linhas: Array = ICONES[nome]
	var o := (centro - Vector2(str(linhas[0]).length(), linhas.size()) * px * 0.5).floor()
	for passada in 2:                                    # contorno escuro primeiro, cor por cima
		for y in linhas.size():
			for x in str(linhas[y]).length():
				if str(linhas[y])[x] == "X":
					var c := Rect2(o + Vector2(x, y) * px, Vector2(px, px))
					ci.draw_rect(c.grow(1.0) if passada == 0 else c, Color(0, 0, 0, 0.8) if passada == 0 else cor)


static func texto(ci: CanvasItem, pos: Vector2, t: String, tamanho: int, cor := Color.WHITE, largura := -1.0, lado := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var f := ThemeDB.fallback_font
	ci.draw_string_outline(f, pos, t, lado, largura, tamanho, 4, Color(0, 0, 0, 0.85))
	ci.draw_string(f, pos, t, lado, largura, tamanho, cor)
