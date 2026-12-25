extends SceneTree
# Sonda (16/12/2026): perfil do chão terra adentro a partir do píer/cais de algumas ilhas (y do chão a cada 4 m), para escolher a distância do trio do cais. Rodar:
#   godot --headless --path . --fixed-fps 60 --script res://tools/dev_tests/sonda_cais_perfil.gd
func frames(n: int) -> void:
	for i in n: await physics_frame

func _init() -> void: _rodar.call_deferred()

func _rodar() -> void:
	await process_frame
	var caminho := "user://teste_cais.json"
	var prog := ProgressaoDoPersonagem.new()
	prog.nivel = 5
	prog.salvar(caminho)
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", caminho)
	root.get_node("GameFlow").start_story()
	var p: Node3D = null
	for i in 3000:
		await physics_frame
		p = get_first_node_in_group("player")
		if p != null and current_scene != null and current_scene.get("_streaming") != null:
			break
	await frames(60)
	p.set_meta("damage_immune", true)
	var st = current_scene._streaming
	var Ilhas = load("res://src/historia/ilhas/ilhas.gd")
	var alvo := {"ilha_dos_macacos": "macacos_vila_cais", "ilha_whiskey_peak": "wp_pier", "ilha_little_garden": "lgd_pier", "ilha_skypiea": "sk_pier", "ilha_water7": "wt_pier", "ilha_baratie": "bt_pier", "ilha_amazon_lily": "am_pier"}
	for id in alvo:
		await st.garantir(id)
		var peca: Dictionary = {}
		for q: Dictionary in st.mapa["pecas"]:
			if q["id"] == alvo[id]: peca = q
		if peca.is_empty(): continue
		var terra := NpcsDoCais.CAIS_MANUAIS[alvo[id]]["terra"] as Vector2 if NpcsDoCais.CAIS_MANUAIS.has(alvo[id]) else NpcsDoCais._terra_adentro(peca, st.sub_mapa(id)["pecas"])
		var o := Vector2(peca["posicao"].x, peca["posicao"].z)
		print("== %s  pier=(%.0f,%.0f) terra=%s" % [id, o.x, o.y, str(terra)])
		var linha := ""
		for d in range(0, 121, 4):
			var q := o + terra * d
			if d % 16 == 0:
				p.global_position = Vector3(q.x, 12.0, q.y)
				p.velocity = Vector3.ZERO
				await frames(40)
			var r := PhysicsRayQueryParameters3D.create(Vector3(q.x, 30.0, q.y), Vector3(q.x, -6.0, q.y))
			r.collision_mask = 1
			var h := p.get_world_3d().direct_space_state.intersect_ray(r)
			linha += "%d:%s " % [d, ("%.1f" % h["position"].y) if not h.is_empty() else "-"]
		print(linha)
	quit(0)
