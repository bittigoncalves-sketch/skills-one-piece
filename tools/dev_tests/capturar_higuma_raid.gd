extends SceneTree
## Retrato do HIGUMA chefe da raid (mp_higuma + UniformesFaccoes: pele e volumes do anime, 03/12/2026). ABRE JANELA: só na tela oculta.
##   DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json "$(./find_godot.sh)" --display-driver x11 --path . --script tools/dev_tests/capturar_higuma_raid.gd
## Saída: art_src/validation/dawn_island/higuma_raid_<vista>.png
const PASTA := "res://art_src/validation/dawn_island"
const Uniformes := preload("res://src/historia/east_blue/uniformes_faccoes.gd")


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
	var m := (load("res://mapas/modelos/mp_higuma.glb") as PackedScene).instantiate() as Node3D
	cena.add_child(m)
	if OS.get_environment("SOP_SEM_UNIFORME") != "1":
		Uniformes.aplicar(m, "mp_higuma")
	var ap := m.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap != null and ap.has_animation("idle"):
		ap.play("idle")
	for i in 10:
		await process_frame
	var caixa := AABB()
	var primeira := true
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		if not (mi as MeshInstance3D).is_visible_in_tree():
			continue
		var c := (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		caixa = c if primeira else caixa.merge(c)
		primeira = false
	var cab := m.find_child("head", true, false) as MeshInstance3D
	print("RAID caixa ", caixa, " cabeça ", cab.get_aabb() if cab else "?", " frente_global ", cab.global_basis.z if cab else "?")
	var cam := Camera3D.new()
	cena.add_child(cam)
	cam.current = true
	cam.fov = 30.0
	var alvo := caixa.get_center()
	var dist := caixa.size.y * 2.2
	for vista: Array in [["mais_z", Vector3(0, 0, 1)], ["tres_quartos", Vector3(0.7, 0, 0.7)], ["menos_z", Vector3(0, 0, -1)]]:
		cam.global_position = alvo + (vista[1] as Vector3).normalized() * dist + Vector3.UP * 0.3
		cam.look_at(alvo)
		await _foto("higuma_raid_" + vista[0])
	quit()


func _foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [PASTA, nome])
	print("FOTO ", nome)
