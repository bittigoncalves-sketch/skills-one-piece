extends SceneTree
## Mede os arquivos originais, sem depender da versão importada no cache.

func _init() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	var medidas := {}
	for esp: String in ["cabra", "cervo", "cachorro", "gato"]:
		var id := "dawn_animal_" + esp
		var caminho := "res://mapas/modelos/" + id + ".glb"
		var cena := BibliotecaDeModelos.carregar_glb(caminho)
		if cena == null:
			push_error("Não foi possível medir " + id)
			quit(1)
			return
		var resultado := BibliotecaDeModelos.medir(cena)
		var caixa: AABB = resultado["aabb"]
		var centro := caixa.get_center()
		medidas[id] = {"sha256": FileAccess.get_sha256(caminho), "centro": [centro.x, centro.y, centro.z],
			"tamanho": [caixa.size.x, caixa.size.y, caixa.size.z], "triangulos": (resultado["faces"] as PackedVector3Array).size() / 3}
		cena.free()
	var arquivo := FileAccess.open("/tmp/sop-dawn-animais-medidas.json", FileAccess.WRITE)
	arquivo.store_string(JSON.stringify(medidas))
	arquivo.close()
	print("MEDIDAS_ANIMAIS ", JSON.stringify(medidas))
	quit()
