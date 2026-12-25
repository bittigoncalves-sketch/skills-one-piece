extends SceneTree
## Quadros da cena do Higuma (03/12/2026): a Makino reagindo à chegada, a bala em câmera lenta e a morte. ABRE JANELA: só na tela oculta.
##   DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json "$(./find_godot.sh)" --display-driver x11 --path . --script tools/dev_tests/capturar_tiro_higuma.gd
## Saída: art_src/validation/dawn_island/tiro_<n>.png
const PASTA := "res://art_src/validation/dawn_island"
const SAVE := "user://capturar_tiro_higuma.json"


func _init() -> void: _rodar.call_deferred()


func _rodar() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	var modo_gd = load("res://src/historia/ModoHistoria.gd")
	modo_gd.set("progresso_forcado", SAVE)
	modo_gd.set("ilha_de_teste", "ilha_vila_comercio")
	root.get_node("GameFlow").start_story()
	var p: CharacterBody3D = null
	for i in 3600:
		await physics_frame
		p = get_first_node_in_group("player")
		if p != null and p.global_position.x > 1900.0:
			break
	var m := root.find_child("MissaoDoHiguma", true, false) as MissaoDoHiguma
	var g := m.geometria()
	p.global_position = (g["centro"] as Vector3) + Vector3.UP * 0.5
	for i in 200:
		await physics_frame
	var tq := Time.get_ticks_msec()
	for i in 15:
		await process_frame
	print("ANTES 15 quadros em %d ms (rua do bar, câmera do jogador)" % (Time.get_ticks_msec() - tq))
	m.progressao.aceitar_missao(MissaoDoHiguma.MISSAO)
	var t0 := Time.get_ticks_msec()
	while m.etapa == MissaoDoHiguma.Etapa.OCIOSO and Time.get_ticks_msec() - t0 < 5000:
		await process_frame
	# chegada: fala da Makino (~1 s depois de ele chegar à porta)
	await _ate(func() -> bool: var mk := m.makino(); return mk != null and mk.falando() and "Higuma" in str(mk.get("_fala").text), 40.0)
	await process_frame
	await _foto("tiro_1_makino")
	await _ate(func() -> bool: return m.regras != null, 30.0)
	for k in m.regras.pedidos:
		m._ao_apertar_z()
	await create_timer(0.3, true, false, true).timeout
	var cam := root.get_camera_3d()
	var hh := m.higuma
	var pj := p.global_position
	print("FRENTE dot(−z, para o jogador) = %.2f" % (-hh.global_basis.z).dot((pj - hh.global_position).normalized()))
	var tc := Time.get_ticks_msec()
	m._ao_clicar(cam.unproject_position(m.higuma.global_position + Vector3.UP * 1.0))
	if OS.has_environment("SOP_SO_MEDIR"):
		await _ate(func() -> bool: return m.bala == null, 5.0)
		print("VOO %d ms" % (Time.get_ticks_msec() - tc))
		var ti := Time.get_ticks_msec()
		for i in 60:
			await process_frame
			if i % 10 == 0 and is_instance_valid(hh):
				print("MORTE t=%d ms rot.x=%.0f pos=%s" % [Time.get_ticks_msec() - ti, rad_to_deg(hh.rotation.x), str(hh.global_position)])
		quit()
		return
	# Por ESTADO (na tela oculta cada quadro leva ~0,5 s: relógio não serve). Bala: logo depois do clique e no meio do caminho.
	await process_frame
	await _foto("tiro_2_bala_0")
	var de := hh.global_position.distance_to(pj)
	await _ate(func() -> bool: return m.bala == null or m.bala.global_position.distance_to(hh.global_position) < de * 0.5, 10.0)
	await _foto("tiro_2_bala_1")
	await _ate(func() -> bool: return m.bala == null or m.bala.global_position.distance_to(hh.global_position) < 2.0, 10.0)
	await _foto("tiro_2_bala_2")
	await _ate(func() -> bool: return m.bala == null, 10.0)
	await process_frame
	await _foto("tiro_3_morte_0")
	await _ate(func() -> bool: return hh.global_position.distance_to(pj) > de + 0.9, 30.0)
	await _foto("tiro_3_morte_1")
	await _ate(func() -> bool: return hh.rotation.x > deg_to_rad(40.0), 60.0)
	await _foto("tiro_3_morte_2")
	await _ate(func() -> bool: return hh.rotation.x > deg_to_rad(85.0), 60.0)
	await process_frame
	await _foto("tiro_3_morte_3")
	quit()


func _ate(cond: Callable, limite: float) -> void:
	var fim := Time.get_ticks_msec() + int(limite * 1000)
	while not cond.call() and Time.get_ticks_msec() < fim:
		await process_frame


func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [PASTA, nome])
	print("FOTO ", nome)
