extends SceneTree
# Joga a cutscene da missão 3 (no motor, 03/12/2026) DENTRO do Modo História real, no mapa de verdade (com o Barba Negra), e fotografa cada momento.
#   DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json "$(./find_godot.sh)" --display-driver x11 --path . --script tools/dev_tests/captura_cutscene_missao3.gd
# (display invisível: ver docs/VILA_INICIAL_REORGANIZADA.md). O relógio do jogo PARA em cada foto (renderizador por software é lento: sem isso os momentos passam).
const SAIDA := "res://art_src/validation/cutscene_missao3"
const FOTOS_OFERTA := [[1.9, "o1_titulo"], [5.6, "o2_close_oferta"], [9.6, "o3_recompensa"], [12.5, "o4_aceno"], [14.6, "o5_vira"], [17.2, "o5_aponta"]]
const FOTOS_ENTREGA := [[1.8, "e1_chega_com_bau"], [5.0, "e2_pronta"], [7.9, "e3_pousa"], [10.6, "e4_abre_moedas"], [14.4, "e5_fruta_sobe"], [16.9, "e6_fruta_ao_jogador"], [20.5, "e7_final"]]


func _initialize() -> void:
	_rodar.call_deferred()


func foto(nome: String) -> void:
	Engine.time_scale = 0.0
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(SAIDA.path_join(nome + ".png")))
	print("foto ", nome)
	Engine.time_scale = 1.0


func segundos(s: float) -> void:
	await create_timer(s, true, false, true).timeout


func fotografar_ato(cena, fotos: Array) -> void:
	for par in fotos:
		while cena.rodando() and cena._t < float(par[0]):
			await process_frame
		if not cena.rodando():
			print("a cena acabou antes de ", par[1])
			return
		await foto(str(par[1]))


func _rodar() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAIDA))
	var MODO: GDScript = load("res://src/historia/ModoHistoria.gd")
	MODO.progresso_forcado = "user://captura_cutscene.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(MODO.progresso_forcado))
	root.size = Vector2i(1280, 720)
	root.get_node("GameFlow").start_story()
	for i in 6000:
		await physics_frame
		if current_scene != null and current_scene.has_method("jogador_local") and current_scene.jogador_local() != null and current_scene.resgate_do_bau != null:
			break
	await segundos(2.0)
	var j: Node3D = current_scene.jogador_local()
	var resgate = current_scene.resgate_do_bau
	var cena = resgate.cena
	var prog = current_scene.progressao
	var bn: Node3D = cena.barba_negra()
	if bn == null:
		print("ERRO: Barba Negra não está no mapa")
		quit(1)
		return
	# o jogador perto dele (como quem acabou de fechar a janela da loja)
	j.global_position = bn.global_position - bn.global_basis.z * 2.6 + Vector3.UP * 0.5
	await segundos(1.5)
	# aceita a missão 3 ao vivo → a OFERTA
	prog.missoes["resgate_do_bau"] = {"estado": "aceita", "abates": 0}
	prog.mudou.emit()
	for i in 400:
		await process_frame
		if cena.rodando():
			break
	print("oferta rodando: ", cena.rodando())
	await fotografar_ato(cena, FOTOS_OFERTA)
	while cena.rodando():
		await process_frame
	await _esperar_a_legenda_sair(resgate)
	await foto("o9_de_volta_ao_jogo")
	if OS.get_environment("CAPTURA_SO_OFERTA") == "1":
		quit(0)
		return
	# entrega ao vivo → a ENTREGA
	j.global_position = bn.global_position - bn.global_basis.z * 2.6 + Vector3.UP * 0.5
	prog.missoes["resgate_do_bau"] = {"estado": "pronta", "abates": 1}
	prog.mudou.emit()
	await segundos(1.0)
	var antes: int = prog.xp
	prog.entregar_missao("resgate_do_bau")
	for i in 400:
		await process_frame
		if cena.rodando():
			break
	print("entrega rodando: ", cena.rodando(), "  xp ", antes, " → ", prog.xp)
	await fotografar_ato(cena, FOTOS_ENTREGA)
	while cena.rodando():
		await process_frame
	await _esperar_a_legenda_sair(resgate)
	await foto("e9_de_volta_ao_jogo")
	print("fim: jogador travado=", j.get_meta("is_frozen", false))
	quit(0)


## Com Vulkan por software o jogo roda a 1–3 FPS e o Godot limita o delta de cada quadro: a saída da legenda (0,28 s) leva ~3 s REAIS aqui
## (medido 03/12/2026: entrada 0,83 → 0,08 em 2,5 s, fecha no 3º segundo). Espera fechar antes da foto de volta ao jogo.
func _esperar_a_legenda_sair(resgate) -> void:
	var c = resgate.cena.cena.caixa
	for i in 600:
		if c == null or not c.ativa():
			break
		await process_frame
	print("legenda fechada: ", c == null or not c.ativa())
