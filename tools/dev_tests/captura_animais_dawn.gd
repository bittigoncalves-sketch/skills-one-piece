extends SceneTree
## Modelos importados pelo mesmo caminho do AnimalDaIlha, em repouso e andando.

const ESPECIES := ["cabra", "cervo", "vaca", "ovelha", "porco", "galinha", "cachorro", "gato", "urso", "tigre", "javali", "crocodilo", "lobo", "serpente", "coelho", "rato", "sapo", "corvo", "gaivota", "caranguejo", "javali_rei", "lobo_alfa"]

func _init() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	root.size = Vector2i(1280, 720)
	var mundo := Node3D.new()
	root.add_child(mundo)
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.46, 0.62, 0.72)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.75
	ambiente.environment = env
	mundo.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-55, -30, 0)
	mundo.add_child(luz)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 5.0
	mundo.add_child(camera)
	camera.position = Vector3(0, 2.8, 9)
	camera.look_at(Vector3(0, 0.9, 0), Vector3.UP)
	camera.current = true
	var bib := BibliotecaDeModelos.padrao()
	for lote in ceili(float(ESPECIES.size()) / 4.0):
		var grupo := Node3D.new()
		mundo.add_child(grupo)
		var nomes: Array[String] = []
		var bichos: Array[AnimalDaIlha] = []
		for k in 4:
			var indice := lote * 4 + k
			if indice >= ESPECIES.size():
				break
			var nome: String = ESPECIES[indice]
			var id := "dawn_animal_" + nome
			var bicho := AnimalDaIlha.new()
			bicho.montar(bib, id, bib.ficha_de_animal(id), {})
			grupo.add_child(bicho)
			bicho.set_physics_process(false)
			bicho.position = Vector3((float(k) - 1.5) * 2.2, 0, 0)
			var tam := bib.tamanho_padrao(id)
			bicho.scale = Vector3.ONE * (1.8 / maxf(maxf(tam.x, tam.y), tam.z))
			bicho._visual.rotation.y = PI * 0.5
			nomes.append(nome)
			bichos.append(bicho)
		for etapa in ["repouso", "passo"]:
			if etapa == "passo":
				for b in bichos:
					var anim: AnimadorDeAnimal = b.animador
					anim._tocar("andando", 1.0)
					if anim._ap != null:
						anim._ap.seek(0.25, true)
						anim._ap.pause()
			await process_frame
			await RenderingServer.frame_post_draw
			var caminho := "res://art_src/validation/correcao_gameplay_dawn/animais_%d_%s.png" % [lote + 1, etapa]
			var erro := root.get_texture().get_image().save_png(caminho)
			print("ANIMAIS ", nomes, " ", etapa, " ", caminho, " status=", erro)
		grupo.queue_free()
		await process_frame
	quit()
