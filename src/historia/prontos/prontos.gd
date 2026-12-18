extends RefCounted
## PERSONAGENS PRONTOS do Modo História. Cada um é um script com ID, NOTA, TITULO, PROGRESSO (save próprio),
## `preparar(progressao)` e `vestir(jogador)`. Um personagem novo entra só nesta lista.
const LISTA := [
	preload("res://src/historia/lucci/personagem_lucci.gd"),
	preload("res://src/historia/jabra/personagem_jabra.gd"),
]


## O script do pronto `id`, ou null (personagem criado pelo jogador).
static func por_id(id: String) -> GDScript:
	for p: GDScript in LISTA:
		if p.ID == id:
			return p
	return null
