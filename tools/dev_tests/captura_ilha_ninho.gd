extends "res://tools/dev_tests/test_feras_ilhas_antigas.gd"
## FOTOS da Ilha do Ninho: vista do mar, bicada, vendaval e rasante. SOP_FOTO=<pasta> SOP_CAPTURA=captura_ilha_ninho flock /tmp/sop_godot.lock bash tools/dev_tests/run_captura_npcs.sh


func lugares() -> Array:
	return [["fera_passaro_gigante", "ilha_ninho", Vector3(4292, 0, 284)]]


func cenas() -> Dictionary:
	return {"nome": "ninho", "de": Vector3(4262, 26, 392), "para": Vector3(4302, 3, 296), "boss": Vector3(4284, 5, 278), "golpes": [["bicada", "aviso", 0.7, 5.0], ["vendaval", "aviso", 0.9, 8.0], ["rasante", "corrida", 0.35, 14.0]]}


func fotografar(cena: Node, p: CharacterBody3D, especie: String) -> void:
	var b: AnimalDaIlha = cena._animais.animais.filter(func(a) -> bool: return is_instance_valid(a) and a.especie == especie)[0]
	var k := cenas()
	var cam := Camera3D.new()
	cena.add_child(cam)
	cam.fov = 60.0
	cam.global_position = k.de
	cam.look_at(k.para)
	await foto(cam, "ilha")
	for g: Array in k.golpes:
		b.combate.cancelar()
		b.global_position = k.boss
		await quadros(40)
		p.global_position = b.global_position + Vector3(0.7, 0.8, 0.7).normalized() * Vector3(g[3], 1.0, g[3])
		p.velocity = Vector3.ZERO
		b.combate.iniciar(g[0], p)
		for i in 240:
			await physics_frame
			var c = b.combate
			if c.etapa == g[1] and (c.t > c._duracao * g[2] if g[1] == "aviso" else c.t > c._duracao + g[2]):
				break
		cam.global_position = b.global_position + Vector3(13, 6, -7 if g[1] == "corrida" else 12)
		cam.look_at(b.global_position + Vector3(1.5, 1.8, 1.5))
		await foto(cam, g[4] if g.size() > 4 else g[0])
	cam.queue_free()


func foto(cam: Camera3D, nome: String) -> void:
	cam.make_current()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var arq := OS.get_environment("SOP_FOTO").path_join("%s_%s.jpg" % [cenas().nome, nome])
	print("CAPTURA %s %s" % [arq, error_string(root.get_texture().get_image().save_jpg(arq, 0.85))])
