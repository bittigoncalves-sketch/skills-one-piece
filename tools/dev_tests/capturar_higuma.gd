extends SceneTree
## Retrato do Higuma do duelo (NpcDaIlha "npc_higuma", 03/12/2026) para comparar com a referência do anime (art_src/references/higuma/).
## ABRE JANELA: só na tela oculta.
##   DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json "$(./find_godot.sh)" --display-driver x11 --path . --script tools/dev_tests/capturar_higuma.gd
## Saída: art_src/validation/dawn_island/higuma_<vista>.png
const PASTA := "res://art_src/validation/dawn_island"


func _init() -> void: _rodar.call_deferred()


func _rodar() -> void:
	await process_frame
	root.size = Vector2i(900, 900)
	var cena := Node3D.new()
	root.add_child(cena)
	var amb := WorldEnvironment.new()
	amb.environment = Environment.new()
	amb.environment.background_mode = Environment.BG_COLOR
	amb.environment.background_color = Color(0.55, 0.62, 0.7)
	amb.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.environment.ambient_light_color = Color(0.75, 0.75, 0.78)
	amb.environment.ambient_light_energy = 0.7
	cena.add_child(amb)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-40, 30, 0)
	cena.add_child(sol)
	var chao := MeshInstance3D.new()
	chao.mesh = PlaneMesh.new()
	(chao.mesh as PlaneMesh).size = Vector2(10, 10)
	cena.add_child(chao)
	var h := NpcDaIlha.new()
	h.tipo = "npc_higuma"
	h.biblioteca = BibliotecaDeModelos.padrao()
	cena.add_child(h)
	h.global_position = Vector3.ZERO
	for i in 30:
		await process_frame
	var caixa := AABB()
	var primeira := true
	for mi in h.find_children("*", "MeshInstance3D", true, false):
		var c := (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		caixa = c if primeira else caixa.merge(c)
		primeira = false
	print("HIGUMA caixa ", caixa)
	var topo := caixa.end.y
	var cam := Camera3D.new()
	cena.add_child(cam)
	cam.current = true
	cam.fov = 30.0
	var frente := -h.global_basis.z
	var lado := h.global_basis.x
	for vista: Array in [["frente", frente * 4.2], ["tres_quartos", (frente + lado * 0.8).normalized() * 4.2], ["costas", -frente * 4.2]]:
		var alvo := Vector3(0, topo * 0.55, 0)
		cam.global_position = alvo + (vista[1] as Vector3) + Vector3.UP * 0.4
		cam.look_at(alvo)
		await _foto("higuma_" + vista[0])
	# rosto de perto
	var rosto := Vector3(0, topo - 0.35, 0)
	cam.global_position = rosto + frente * 1.5 + lado * 0.5
	cam.look_at(rosto)
	await _foto("higuma_rosto")
	quit()


func _foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [PASTA, nome])
	print("FOTO ", nome)
