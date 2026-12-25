extends SceneTree
## Exporta as malhas e UVs da própria FormaZoan do jogo para referência Blender.

func _init() -> void:
	_exportar.call_deferred()

func _donos(no: Node, raiz: Node) -> void:
	for filho in no.get_children():
		filho.owner = raiz
		_donos(filho, raiz)

func _exportar() -> void:
	var forma = load("res://src/minecraft/forma_zoan.gd")
	var pasta := "res://remaster/0.1/uo_uo_seiryu/"
	var falhas := 0
	for parte in ["Head", "Body"]:
		# Usa a origem da junta, sem recentralizar a caixa: cabeça e corpo
		# parciais em FormaZoan._seguir ficam apoiados na junta Neck.
		var raiz := Node3D.new()
		var forma_parcial: Node3D = forma.new()
		forma_parcial.set("_k", 0.88 / 16.0 * 0.9375)
		raiz.add_child(forma_parcial)
		forma_parcial._construir("uo_uo_seiryu", [parte])
		forma_parcial.basis = Basis(Vector3.UP, PI).scaled_local(Vector3.ONE * 1.25)
		root.add_child(raiz)
		_donos(raiz, raiz)
		var documento := GLTFDocument.new()
		var estado := GLTFState.new()
		var resultado := documento.append_from_scene(raiz, estado)
		if resultado == OK:
			resultado = documento.write_to_filesystem(estado, pasta + "seiryu_ancora_" + parte.to_lower() + ".glb")
		print("SEIRYU_EXPORT ", parte, " meshes=", raiz.find_children("*", "MeshInstance3D", true, false).size(), " status=", resultado)
		if resultado != OK:
			falhas += 1
		raiz.queue_free()
	quit(1 if falhas else 0)
