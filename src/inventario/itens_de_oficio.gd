class_name ItensDeOficio
extends RefCounted
# ============================================================================
#  ITENS DE OFÍCIO (16/12/2026, pedido do dono): o que se COLOCA no mundo (bancada, fogueira, fornalha, baú, cabana, bote) e o martelo de ferro.
#  Pilhas `oficio:<id>`. Mesmo molde de `ItensDePolvora`: nome, limite e ícone aqui, e `RegrasDeItens` delega.
#  Os ícones são DESENHADOS em código (16×16, paleta própria): sem arquivo, sem arte do Minecraft.
#
#  `COLOCAVEIS`: id → tamanho (m, largura × altura × profundidade) e cor, usados pela prévia verde/vermelha (`ColocadorDeObjetos`) e pelo objeto
#  colocado (`ObjetoColocado`). Cabana e bote não são objetos fixos: a cabana vira BLOCOS na grade (`CabanaDeBlocos`) e o bote vira um barco.
# ============================================================================

const PREFIXO := "oficio:"
const IDS: Array[String] = ["bancada", "fogueira", "fornalha", "bau", "cabana", "bote", "martelo_de_ferro"]
const NOMES := {"bancada": "Bancada de trabalho", "fogueira": "Fogueira", "fornalha": "Fornalha", "bau": "Baú", "cabana": "Cabana",
	"bote": "Bote pequeno", "martelo_de_ferro": "Martelo de ferro"}
const LIMITES := {"bancada": 4, "fogueira": 4, "fornalha": 4, "bau": 4, "cabana": 1, "bote": 1, "martelo_de_ferro": 1}
## Objetos fixos: tamanho (m) e cor do corpo. A bancada é uma mesa RETANGULAR (decisão do dono); o baú e a fornalha ocupam um bloco.
const COLOCAVEIS := {
	"bancada": {"tamanho": Vector3(2.0, 0.92, 1.0), "cor": Color("#8a5a2f")},
	"fogueira": {"tamanho": Vector3(0.8, 0.5, 0.8), "cor": Color("#5a3d22")},
	"fornalha": {"tamanho": Vector3(0.88, 0.88, 0.88), "cor": Color("#7a7c82")},
	"bau": {"tamanho": Vector3(0.88, 0.7, 0.66), "cor": Color("#9a6a35")},
}
static var _texturas := {}


static func tag(id: String) -> String:
	return PREFIXO + id


static func e_de(tag_ou_id: String) -> bool:
	return tag_ou_id.begins_with(PREFIXO)


static func id_de(tag_ou_id: String) -> String:
	return tag_ou_id.trim_prefix(PREFIXO)


static func limite(tag_ou_id: String) -> int:
	return int(LIMITES.get(id_de(tag_ou_id), 1))


static func nome(tag_ou_id: String) -> String:
	return str(NOMES.get(id_de(tag_ou_id), id_de(tag_ou_id).capitalize()))


## Vai para o mundo como objeto fixo (bancada, fogueira, fornalha, baú)?
static func e_colocavel(tag_ou_id: String) -> bool:
	return COLOCAVEIS.has(id_de(tag_ou_id))


# ------------------------------------------------------------------ ícones (código)
static func icone(tag_ou_id: String) -> Texture2D:
	var id := id_de(tag_ou_id)
	if not _texturas.has(id):
		_texturas[id] = ImageTexture.create_from_image(_pintar(id))
	return _texturas[id]


static func _ret(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for j in range(y, y + h):
		for i in range(x, x + w):
			if i >= 0 and j >= 0 and i < img.get_width() and j < img.get_height():
				img.set_pixel(i, j, c)


static func _pintar(id: String) -> Image:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var madeira := Color("#9a6a35")
	var escura := Color("#5f3f1f")
	var pedra := Color("#8d8f95")
	var pedra_esc := Color("#5d5f66")
	match id:
		"bancada":
			_ret(img, 1, 6, 14, 3, madeira)           # tampo
			_ret(img, 1, 6, 14, 1, Color("#c08a4c"))
			_ret(img, 2, 9, 2, 6, escura)             # pernas
			_ret(img, 12, 9, 2, 6, escura)
			_ret(img, 4, 4, 2, 2, pedra)              # ferramentas em cima
			_ret(img, 9, 3, 1, 3, Color("#c9ccd1"))
		"fogueira":
			_ret(img, 2, 12, 12, 2, escura)           # toras
			_ret(img, 3, 10, 10, 2, madeira)
			_ret(img, 6, 4, 4, 7, Color("#e8892b"))   # chama
			_ret(img, 7, 2, 2, 6, Color("#f5c542"))
			_ret(img, 7, 6, 2, 3, Color("#fff2b0"))
		"fornalha":
			_ret(img, 2, 2, 12, 12, pedra)
			_ret(img, 2, 2, 12, 2, Color("#a9abb0"))
			_ret(img, 5, 7, 6, 5, Color("#2a2a2e"))   # boca
			_ret(img, 6, 9, 4, 3, Color("#e8892b"))
			_ret(img, 2, 13, 12, 1, pedra_esc)
		"bau":
			_ret(img, 2, 5, 12, 9, madeira)
			_ret(img, 2, 5, 12, 3, Color("#b98445"))
			_ret(img, 2, 8, 12, 1, escura)
			_ret(img, 7, 7, 2, 3, Color("#d8d8dc"))   # fecho
			_ret(img, 2, 13, 12, 1, escura)
		"cabana":
			_ret(img, 3, 8, 10, 6, Color("#b98445"))  # parede
			_ret(img, 7, 10, 3, 4, escura)            # porta
			for k in 6:                               # telhado em degraus
				_ret(img, 1 + k, 7 - k, 14 - 2 * k, 1, Color("#a8362d"))
		"bote":
			_ret(img, 1, 9, 14, 3, madeira)           # casco
			_ret(img, 3, 12, 10, 2, escura)
			_ret(img, 7, 2, 1, 7, escura)             # mastro
			_ret(img, 8, 3, 5, 5, Color("#e8e8e8"))   # vela
		"martelo_de_ferro":
			_ret(img, 7, 6, 2, 9, madeira)            # cabo
			_ret(img, 3, 2, 10, 5, Color("#aeb2b8"))  # cabeça
			_ret(img, 3, 2, 10, 1, Color("#d6d9de"))
			_ret(img, 3, 6, 10, 1, Color("#7e828a"))
		_:
			_ret(img, 3, 3, 10, 10, Color("#c0c0c0"))
	return img
