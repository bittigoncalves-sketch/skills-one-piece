extends SceneTree
## Captura do duelo da Alvida por teclas (05/12/2026). Tela oculta (weston headless + Xwayland :98 + lavapipe):
##   DISPLAY=:98 VK_ICD_FILENAMES=.../lvp_icd.json godot --display-driver x11 --path . --script tools/dev_tests/captura_duelo_alvida.gd -- <pasta>
var saida := "/tmp/duelo_alvida"
func q(n: int) -> void:
	for i in n: await physics_frame
func foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [saida, nome])
	print("CAPTURA ", nome)
func esperar_tecla(m) -> void:
	for i in 900:
		if m.etapa != 3 or m.tecla_atual != "": return
		await physics_frame
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0: saida = a[0]
	DirAccess.make_dir_recursive_absolute(saida)
	root.size = Vector2i(1280, 720)
	_rodar.call_deferred()
func _rodar() -> void:
	var caminho := "user://captura_duelo_alvida.json"
	var prog := ProgressaoDoPersonagem.new()
	prog.aceitar_missao("treino"); prog.contar_abate("treino"); prog.entregar_missao("treino")
	prog.missoes["desafio_dos_copos"] = {"estado": "entregue", "abates": 0}
	prog.sistemas["desafio_buggy"] = {"fase": "copos_certo"}
	prog.missoes["resgate_do_bau"] = {"estado": "entregue", "abates": 1}
	prog.nivel = 9
	prog.salvar(caminho)
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", caminho)
	root.get_node("GameFlow").start_story()
	var p: Node3D = null
	var m = null
	for i in 2400:
		await physics_frame
		p = get_first_node_in_group("player")
		if p != null and current_scene != null and current_scene.get("missao_da_alvida") != null:
			m = current_scene.missao_da_alvida
			break
	await q(60)
	m.escala_de_tempo = 0.5
	p.set_meta("damage_immune", true)
	for i in 600:
		await physics_frame
		if prog.estado_da_missao("alvida_no_navio") == "aceita" or m.progressao.estado_da_missao("alvida_no_navio") == "aceita": break
	var v = m._achar_vendedor()
	p.global_position = v.global_position + Vector3(0, 0.3, 4.0)
	await q(10)
	v.loja().intercepta()
	for i in 2400:
		await physics_frame
		if m.etapa == 1 or m.etapa == 2: m.cena.pular()
		if m.etapa == 3: break
	await q(20)
	await foto("01_duelo_comeca")
	var viu_ataque := false
	var viu_defesa := false
	var viu_desvio := false
	var viu_levou := false
	for volta in 60:
		await esperar_tecla(m)
		if m.etapa != 3: break
		var defesa: bool = m.tipo_atual == RegrasDeLutaPorTeclas.Tipo.DEFESA
		if defesa and not viu_defesa:
			await q(20)
			await foto("03_tecla_F_desvie")
			viu_defesa = true
			m.apertar("F")
			await q(14)
			await foto("04_desviou")
			viu_desvio = true
		elif defesa and viu_desvio and not viu_levou:
			m.apertar("Q")
			await q(16)
			await foto("05_levou")
			viu_levou = true
		elif not defesa and not viu_ataque:
			await q(10)
			await foto("02_tecla_de_ataque")
			m.apertar(m.tecla_atual)
			await q(14)
			await foto("06_golpe")
			viu_ataque = true
		else:
			m.apertar(m.tecla_atual)
		if viu_ataque and viu_desvio and viu_levou: break
	for volta in 60:
		await esperar_tecla(m)
		if m.etapa != 3: break
		m.apertar(m.tecla_atual)
	await q(8)
	await foto("07_fim")
	print("CAPTURA_ALVIDA ok (resultado %s, vidas %d × %d)" % [m.resultado, m.duelo.vida_jogador, m.duelo.vida_oponente])
	quit(0)
