extends SceneTree
## B10 (05/12/2026, jogadores de teste: "raízes das árvores da Ilha dos Macacos transpassáveis"). No mapa real, para cada tipo de árvore da
## ilha: uma CÁPSULA do tamanho do jogador avança de fora em direção ao tronco, rente ao chão, em 12 direções (`cast_motion`), e tem de parar
## ANTES de entrar na raiz visível (corte da malha de TRONCO desenhada a 0,3 m do chão naquela direção; copa não colide por projeto). Antes da correção ela ia até o cilindro do tronco.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_raizes_macacos.gd
const FOLGA := 0.6          # m que a cápsula pode "morder" da raiz visível (a raiz é fina nas pontas; o convexo é a envoltória)
var _falhas := 0


func ok(rotulo: String, cond: bool) -> void:
	print(("  ok  " if cond else "  FALHA  ") + rotulo)
	if not cond:
		_falhas += 1


func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var arq := "user://test_raizes.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arq)
	root.get_node("GameFlow").start_story()
	for i in 6000:
		await create_timer(0.05).timeout
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.has_method("ir_a_ilha") and current_scene.get("_hud") != null: break
	var cena = current_scene
	var j: CharacterBody3D = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	cena.call("ir_a_ilha", "ilha_dos_macacos")
	await create_timer(25.0).timeout
	var modelo_de := {}
	for p in (JSON.parse_string(FileAccess.get_file_as_string("res://mapas/historia/baseplate.json")) as Dictionary)["pecas"]:
		if str(p["id"]).begins_with("macacos_floresta_"):
			modelo_de[str(p["id"])] = str(p.get("modelo", ""))
	var espaco := j.get_world_3d().direct_space_state
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.35
	capsula.height = 1.6
	var vistos := {}
	for n in _todos(cena):
		var m := str(modelo_de.get(str(n.name), ""))
		if not m.begins_with("floresta_tree") or vistos.has(m) or not (n is CollisionObject3D):
			continue
		vistos[m] = true
		var a := n as Node3D
		var qc := PhysicsRayQueryParameters3D.create(a.global_position + Vector3.UP * 30, a.global_position + Vector3.DOWN * 80, 1)
		qc.exclude = [(a as CollisionObject3D).get_rid(), j.get_rid()]
		var chao := espaco.intersect_ray(qc)
		if chao.is_empty():
			continue
		var y0: float = (chao["position"] as Vector3).y
		var vis := _raio_visivel(a, y0 + 0.3)
		var entrou := 0
		var pior := 0.0
		for k in 12:
			if vis[k] < 0.3:
				continue
			var dir := Vector3(cos(k * TAU / 12.0), 0, sin(k * TAU / 12.0))
			var de: Vector3 = Vector3(a.global_position.x, y0 + 0.05 + 0.8, a.global_position.z) + dir * (float(vis[k]) + 6.0)
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = capsula
			q.transform = Transform3D(Basis(), de)
			q.motion = -dir * (float(vis[k]) + 6.0)
			q.collision_mask = 1
			q.exclude = [j.get_rid()]
			var fr := espaco.cast_motion(q)
			var parou: Vector3 = de - dir * (float(vis[k]) + 6.0) * fr[0]
			var r := Vector2(parou.x - a.global_position.x, parou.z - a.global_position.z).length() - capsula.radius
			var mordida: float = float(vis[k]) - r
			pior = maxf(pior, mordida)
			if mordida > FOLGA:
				entrou += 1
				print("    %s direção %d: raiz visível até %.2f m, a cápsula parou a %.2f m" % [m, k, vis[k], r])
		ok("%s: a cápsula do jogador para na raiz visível em todas as direções (entrou em %d/12; pior %.2f m)" % [m, entrou, pior], entrou == 0)
	ok("árvores medidas (%d tipos)" % vistos.size(), vistos.size() >= 8)
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", "")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	print("\nRAIZES_MACACOS %s" % ("TUDO OK" if _falhas == 0 else "%d FALHAS" % _falhas))
	quit(1 if _falhas > 0 else 0)


## Até onde vai a malha de TRONCO desenhada na altura `y` no CAMINHO da cápsula (faixa de 0,35 m em torno de cada uma das 12 direções).
func _raio_visivel(a: Node3D, y: float) -> Array:
	var r := []
	r.resize(12)
	r.fill(0.0)
	for mi in a.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null or not m.is_visible_in_tree(): continue
		var f := PackedVector3Array()
		for sup in m.mesh.get_surface_count():
			var mat := m.get_active_material(sup)
			if mat == null or not mat.resource_name.to_lower().contains("tronco"): continue          # só tronco/raiz (copa não colide por projeto)
			var arr := m.mesh.surface_get_arrays(sup)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			if idx.is_empty():
				f.append_array(vs)
			else:
				for k in idx: f.append(vs[k])
		var t := m.global_transform
		for i in range(0, f.size(), 3):
			var p0 := t * f[i]; var p1 := t * f[i + 1]; var p2 := t * f[i + 2]
			if minf(p0.y, minf(p1.y, p2.y)) > y or maxf(p0.y, maxf(p1.y, p2.y)) < y: continue
			for par in [[p0, p1], [p1, p2], [p2, p0]]:
				var u: Vector3 = par[0]; var v: Vector3 = par[1]
				if (u.y - y) * (v.y - y) <= 0.0 and absf(v.y - u.y) > 0.0001:
					var p := u.lerp(v, (y - u.y) / (v.y - u.y))
					var d := Vector2(p.x - a.global_position.x, p.z - a.global_position.z)
					for k in 12:
						# o que a CÁPSULA encontra no caminho dela: pontos a até 0,35 m da linha da direção k, à frente do centro
						var eixo := Vector2(cos(k * TAU / 12.0), sin(k * TAU / 12.0))
						var ao_longo := d.dot(eixo)
						if ao_longo > 0.0 and absf(d.cross(eixo)) <= 0.35:
							r[k] = maxf(r[k], ao_longo)
	return r


func _todos(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		out.append(c)
		if c.get_child_count() > 0 and c.get_child_count() < 6000:
			out.append_array(_todos(c))
	return out
