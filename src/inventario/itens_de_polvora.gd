class_name ItensDePolvora
extends RefCounted
## MOSQUETE, PÓLVORA E BALAS COMO ITENS DO INVENTÁRIO (26/11/2026, pedido do dono; imagens do Codex em `art_src/references/polvora_codex/`).
## Pilhas `arsenal:<id>`: `mosquete` (1), `polvora` e `bala` (64). Quem vende: o ARMEIRO da vila (`loja_do_armeiro.gd`). Os tiros (jogador e atiradores aliados)
## consomem 1 pólvora + 1 bala por disparo; o sistema de tiro vem depois (decisão do dono: atiradores entram mais tarde), então por ora são itens comprados e guardados.
const PREFIXO := "arsenal:"
const IDS: Array[String] = ["mosquete", "polvora", "bala"]
const NOMES := {"mosquete": "Mosquete", "polvora": "Pólvora", "bala": "Bala de chumbo"}
const LIMITES := {"mosquete": 1, "polvora": 64, "bala": 64}
## Quantas unidades vêm numa compra. Preços em moedas (decisão inicial, ajustar no playtest: preço por poder é a regra do projeto).
const PACOTE := {"mosquete": 1, "polvora": 10, "bala": 10}
const PRECOS := {"mosquete": 80, "polvora": 12, "bala": 10}
const PASTA_ICONES := "res://assets/ui/polvora/"
static var _texturas := {}


static func tag(id: String) -> String:
	return PREFIXO + id


static func e_de(tag_ou_id: String) -> bool:
	return tag_ou_id.begins_with(PREFIXO)


static func id_de(tag_ou_id: String) -> String:
	return tag_ou_id.trim_prefix(PREFIXO)


static func limite(tag_ou_id: String) -> int:
	return int(LIMITES.get(id_de(tag_ou_id), 64))


static func nome(tag_ou_id: String) -> String:
	return str(NOMES.get(id_de(tag_ou_id), id_de(tag_ou_id).capitalize()))


static func caminho_do_icone(tag_ou_id: String) -> String:
	return PASTA_ICONES + id_de(tag_ou_id) + ".png"


static func icone(tag_ou_id: String) -> Texture2D:
	var id := id_de(tag_ou_id)
	if _texturas.has(id):
		return _texturas[id]
	var caminho := caminho_do_icone(id)
	var tex: Texture2D = null
	if ResourceLoader.exists(caminho):
		tex = load(caminho) as Texture2D
	if tex == null:
		var img := Image.load_from_file(ProjectSettings.globalize_path(caminho))
		if img != null and not img.is_empty():
			tex = ImageTexture.create_from_image(img)
	_texturas[id] = tex
	return tex


static func preco_de(id: String) -> int:
	return ItensDoRemaster.preco(int(PRECOS[id])) if id == "mosquete" else int(PRECOS[id])


## Compra tudo-ou-nada: cobra `PRECOS[id]` e guarda `PACOTE[id]` no inventário. "" = comprou; senão o motivo (nada muda).
static func comprar(prog: ProgressaoDoPersonagem, id: String) -> String:
	if not IDS.has(id):
		return "Item desconhecido"
	var preco := preco_de(id)
	if prog.ouro < preco:
		return "Sem moedas"
	var pilha := InventarioMinecraft.nova(tag(id), int(PACOTE[id]))
	# cabe tudo? (vaga livre ou pilha incompleta) — a conta evita cobrar sem entregar
	var lugar := 0
	for i in range(InventarioMinecraft.MOCHILA_INI, InventarioMinecraft.HOTBAR_FIM):
		var s: McItem.Pilha = prog.inventario.slots[i]
		if s.isEmpty():
			lugar += limite(id)
		elif InventarioMinecraft.id_de(s) == tag(id):
			lugar += maxi(0, limite(id) - s.quantidade)
	if lugar < int(PACOTE[id]):
		return "Mochila cheia"
	prog.ouro -= preco
	prog.inventario.inserir(pilha)
	prog.mudou.emit()
	return ""
