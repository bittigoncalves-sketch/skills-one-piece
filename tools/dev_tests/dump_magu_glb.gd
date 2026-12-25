extends SceneTree
## Sonda dos GLB da Magu: orientação, tamanho, esqueleto e UV2. `godot --headless --path . -s tools/dev_tests/dump_magu_glb.gd`
func _initialize() -> void:
	for nome in ["monstrolava", "bracolava", "bracogigante", "cabecacao", "punhometeoro"]:
		var ps: PackedScene = load("res://assets/magu/modelos/%s.glb" % nome)
		if ps == null:
			print("FALHOU ", nome); continue
		var raiz: Node3D = ps.instantiate()
		root.add_child(raiz)
		await process_frame
		var malhas: Array = raiz.find_children("*", "MeshInstance3D", true, false)
		for m: MeshInstance3D in malhas:
			var aabb: AABB = m.global_transform * m.get_aabb()
			var arr := m.mesh.surface_get_arrays(0)
			print(nome, " malha=", m.name, " aabb pos=", aabb.position.snapped(Vector3(0.01, 0.01, 0.01)), " tam=", aabb.size.snapped(Vector3(0.01, 0.01, 0.01)),
				" uv2=", arr[Mesh.ARRAY_TEX_UV2] != null, " superfícies=", m.mesh.get_surface_count(), " materiais=", m.mesh.get_surface_count())
		var sk: Skeleton3D = raiz.find_child("*", true, false) as Skeleton3D
		for n in raiz.find_children("*", "Skeleton3D", true, false):
			sk = n
		if sk != null:
			print("  esqueleto ossos=", sk.get_bone_count())
			for i in sk.get_bone_count():
				var g: Transform3D = sk.global_transform * sk.get_bone_global_rest(i)
				print("   ", i, " ", sk.get_bone_name(i), " pai=", sk.get_bone_parent(i), " pos=", g.origin.snapped(Vector3(0.01, 0.01, 0.01)))
		raiz.queue_free()
	quit()
