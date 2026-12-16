extends SceneTree
## Copia a textura padrão do jogador do Modo História para uso no Blender.

func _init() -> void:
	var imagem := Image.load_from_file("res://assets/textures/skins_historia/masculino.svg")
	if imagem == null or imagem.is_empty():
		push_error("Não foi possível carregar o atlas do jogador")
		quit(1)
		return
	var erro := imagem.save_png("res://remaster/0.1/uo_uo_seiryu/skin_historia_masculino.png")
	print("SEIRYU_SKIN ", imagem.get_size(), " status=", erro)
	quit(0 if erro == OK else 1)
