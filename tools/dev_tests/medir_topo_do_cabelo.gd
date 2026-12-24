extends SceneTree
## 23/12/2026 ("topo da cabeça alternando entre o cabelo preto e a cor de pele"): olha a cabeça DE CIMA numa grade e compara a altura do cabelo com a do crânio
## (0,48). Perto demais (≤ 8 mm) = pisca de longe; conta também as malhas com LOD (a versão simplificada afunda no crânio quando a câmera afasta).
##   tools/dev_tests/godot_seguro.sh -s res://tools/dev_tests/medir_topo_do_cabelo.gd
const Detalhes := preload("res://src/player/detalhes_historia.gd")
const N := 24
const PERTO := 0.008


func _init() -> void:
	var ruins := 0
	for f in DirAccess.get_files_at("res://assets/models/cabelos/"):
		if not f.ends_with(".glb"):
			continue
		var c := (load("res://assets/models/cabelos/" + f) as PackedScene).instantiate() as Node3D
		c.transform = Detalhes.transformacao_do_cabelo()
		Detalhes.afastar_da_cabeca(c)
		var tris := PackedVector3Array()
		var lods := 0
		for mi: MeshInstance3D in c.find_children("*", "MeshInstance3D", true, false):
			if mi.mesh == null:
				continue
			var t: Transform3D = c.transform * Detalhes._ate(mi, c)
			for p in mi.mesh.get_faces():
				tris.append(t * p)
			if mi.mesh is ArrayMesh:
				for s in mi.mesh.get_surface_count():
					lods += (RenderingServer.mesh_get_surface(mi.mesh.get_rid(), s).get("lods", []) as Array).size()
		var perto := 0
		var pele := 0
		for ix in N:
			for iz in N:
				var o := Vector3(lerpf(-.235, .235, (ix + .5) / N), 2.0, lerpf(-.235, .235, (iz + .5) / N))
				var alto := -INF
				for i in range(0, tris.size(), 3):
					var h = Geometry3D.ray_intersects_triangle(o, Vector3.DOWN, tris[i], tris[i + 1], tris[i + 2])
					if h != null:
						alto = maxf(alto, h.y)
				perto += int(absf(alto - .48) <= PERTO)
				pele += int(alto < .48)
		ruins += int(perto > 0 or lods > 0)
		print("%-34s perto do crânio %3d/%d  pele à vista %3d  lods %d" % [f, perto, N * N, pele, lods])
		c.free()
	print("CABELOS_RUINS ", ruins)
	quit(0)
