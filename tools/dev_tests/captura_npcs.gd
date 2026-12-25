extends SceneTree
# Retratos de moradores no jogo (tela oculta): run_captura_npcs.sh <id_da_ilha> <pasta> <npc...>
# ex.: run_captura_npcs.sh ilha_syrup syrup_village npc_usopp npc_merry → art_src/validation/<pasta>/jogo/<npc>_{a,b}.png

func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var arq := "user://captura_npcs_syrup.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arq)
	var pe := ProgressaoDoPersonagem.carregar(arq)
	pe.corpo = "masculino"
	pe.salvar(arq)
	root.get_node("GameFlow").start_story()
	for i in 3000:
		await create_timer(0.05).timeout
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.has_method("ir_a_ilha") and current_scene.get("_hud") != null:
			break
	await create_timer(4.0).timeout
	var args := OS.get_cmdline_user_args()
	var saida := "res://art_src/validation/%s/jogo/" % args[1]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(saida))
	var cena := current_scene
	var j: Node3D = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	cena.call("ir_a_ilha", args[0])
	await create_timer(14.0).timeout
	for camada in root.find_children("*", "CanvasLayer", true, false):
		(camada as CanvasLayer).visible = false
	var cam := Camera3D.new()
	cam.fov = 35.0
	root.add_child(cam)
	j.visible = false
	for tipo in args.slice(2):
		for n: Node3D in (cena.get("_npcs") as NpcsDaIlha).npcs:
			if not is_instance_valid(n) or n.tipo != tipo:
				continue
			j.global_position = n.global_position + Vector3(0, 1.0, 9.0)
			await create_timer(3.0).timeout
			var frente := -n.global_basis.z
			var modelo := n.find_children("*", "Skeleton3D", true, false)
			if not modelo.is_empty():
				frente = (modelo[0] as Node3D).global_basis.z
			frente = Vector3(frente.x, 0, frente.z).normalized()
			for v: Array in [["a", frente], ["b", frente.rotated(Vector3.UP, 1.2)]]:
				cam.global_position = n.global_position + (v[1] as Vector3) * 4.2 + Vector3(0, 1.5, 0)
				cam.look_at(n.global_position + Vector3(0, 1.1, 0), Vector3.UP)
				cam.make_current()
				for k in 15:
					await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(ProjectSettings.globalize_path(saida + "%s_%s.png" % [tipo, v[0]]))
			print("CAPTURA ", tipo)
	quit(0)
