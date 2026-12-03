extends SceneTree
# Joga a cutscene da missão 3 DENTRO do Modo História real (renderer de verdade) e fotografa o jogo com o vídeo na tela (27/11/2026).
#   DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json "$(./find_godot.sh)" --display-driver x11 --path . --script tools/dev_tests/captura_cutscene_missao3.gd
# (fica em tools/dev_tests/ para o jogo pular a escolha de corpo; display invisível: ver docs/VILA_INICIAL_REORGANIZADA.md)
const SAIDA := "res://art_src/validation/cutscene_missao3"
var j


func _initialize() -> void:
	_rodar.call_deferred()


func foto(nome: String) -> void:
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(SAIDA.path_join(nome + ".png")))
	print("foto ", nome)


func segundos(s: float) -> void:
	await create_timer(s, true, false, true).timeout


func _rodar() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAIDA))
	var MODO: GDScript = load("res://src/historia/ModoHistoria.gd")
	MODO.mapa_forcado = "res://tools/dev_tests/fixtures/mapa_baseplate.json"
	MODO.progresso_forcado = "user://captura_cutscene.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(MODO.progresso_forcado))
	root.size = Vector2i(1280, 720)
	root.get_node("GameFlow").start_story()
	for i in 4000:
		await physics_frame
		if current_scene != null and current_scene.has_method("jogador_local") and current_scene.jogador_local() != null and current_scene.resgate_do_bau != null:
			break
	await segundos(2.0)
	j = current_scene.jogador_local()
	var resgate = current_scene.resgate_do_bau
	var prog = current_scene.progressao
	await foto("0_jogo_antes")
	# aceita a missão 3 ao vivo → a oferta deve tocar
	prog.missoes["resgate_do_bau"] = {"estado": "aceita", "abates": 0}
	prog.mudou.emit()
	for i in 200:
		await process_frame
		if resgate._cutscene_atual != null and is_instance_valid(resgate._cutscene_atual):
			break
	print("oferta tocando: ", is_instance_valid(resgate._cutscene_atual), "  pausado: ", paused)
	await segundos(2.5)
	await foto("1_oferta_no_jogo")
	if is_instance_valid(resgate._cutscene_atual):
		resgate._cutscene_atual.pular()
	for i in 10:
		await process_frame
	print("depois de pular: pausado=", paused, " fase=", load("res://src/historia/resgate_bau/regras_do_resgate_do_bau.gd").fase(prog))
	await foto("2_de_volta_ao_jogo")
	# entrega ao vivo → a entrega deve tocar
	prog.missoes["resgate_do_bau"] = {"estado": "pronta", "abates": 1}
	prog.mudou.emit()
	await segundos(1.0)
	var antes = prog.xp
	prog.entregar_missao("resgate_do_bau")
	for i in 300:
		await process_frame
		if resgate._cutscene_atual != null and is_instance_valid(resgate._cutscene_atual):
			break
	print("entrega tocando: ", is_instance_valid(resgate._cutscene_atual), "  xp ", antes, " → ", prog.xp, "  fruta guardada: ", prog.frutas_guardadas if "frutas_guardadas" in prog else "?")
	await segundos(2.5)
	await foto("3_entrega_no_jogo")
	if is_instance_valid(resgate._cutscene_atual):
		resgate._cutscene_atual.pular()
	await segundos(0.5)
	print("fim: pausado=", paused)
	quit(0)
