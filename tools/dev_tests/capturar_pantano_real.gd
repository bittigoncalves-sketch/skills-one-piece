extends SceneTree
# ============================================================================
#  Fotos de Shells Town, fase A (04/12/2026, docs/SHELLS_TOWN_PLANO.md): chegada, porto e navio, praça, rua até o platô, portão e quartel,
#  pátio, e duas vistas do alto (câmera própria). Sem janela na tela do dono: rodar na tela oculta (weston headless + Xwayland :98 + lavapipe).
#    DISPLAY=:98 VK_ICD_FILENAMES=.../lvp_icd.json godot --display-driver x11 --path . --script tools/dev_tests/capturar_shells_town.gd -- <pasta>
# ============================================================================
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const C := Vector3(3000, 0, -800)
var saida := ""
var j: Node3D


func _init() -> void:
	_executar.call_deferred()


func q(n: int) -> void:
	for i in n:
		await process_frame


func foto(nome: String) -> void:
	await q(4)
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(saida.path_join(nome + ".png"))
	print("foto: ", saida.path_join(nome + ".png"))


func mirar(alvo: Vector3, pitch := -0.08) -> void:
	for i in 60:
		var d := alvo - j.global_position
		j.call("aplicar_mira", atan2(-d.x, -d.z), pitch, 1.0 / 60.0, 20.0)
		await q(1)


## Põe o jogador num ponto local (x, z) da ilha, no chão, olhando para outro ponto local.
func ver(de: Vector2, para: Vector2, pitch := -0.05, nome := "") -> void:
	j.global_position = C + Vector3(de.x, 60, de.y)
	j.set("velocity", Vector3.ZERO)
	await q(90)
	await mirar(C + Vector3(para.x, j.global_position.y, para.y), pitch)
	await q(40)
	print("  %s: jogador em %s" % [nome, j.global_position])
	await foto(nome)


func do_alto(pos: Vector3, alvo: Vector3, nome: String) -> void:
	var cam := Camera3D.new()
	cam.far = 3000.0
	root.add_child(cam)
	cam.global_position = C + pos
	cam.look_at(C + alvo)
	cam.make_current()
	await q(30)
	await foto(nome)
	cam.queue_free()
	await q(2)


func _executar() -> void:
	var args := OS.get_cmdline_user_args()
	saida = args[0] if args.size() > 0 else "user://capturas_shells_town"
	DirAccess.make_dir_recursive_absolute(saida)
	root.size = Vector2i(1280, 720)
	var arq := "user://capturar_shells_town.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arq)
	var pe := ProgressaoDoPersonagem.carregar(arq)
	pe.corpo = "masculino"
	pe.salvar(arq)
	root.get_node("GameFlow").start_story()
	for i in 20000:
		await q(1)
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.has_method("ir_a_ilha") and current_scene.get("_hud") != null:
			break
	await q(240)
	var cena := current_scene
	j = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	cena.call("ir_a_ilha", Ilhas.QUARTA)
	await q(900)
	j.global_position = C + Vector3(-14, 60, 100)
	j.set("velocity", Vector3.ZERO)
	await q(120)
	var P = load("res://src/combat/akumas/yami_pantano.gd")
	var pn = P.criar(j, false, 11)
	pn.g = pn.g.duplicate()
	pn.g["duracao"] = 120.0                      # só na captura: o render lento não pode deixar a skill acabar antes das fotos
	await q(200)
	print("PANTANO real: colunas=%d grade=%s raio=%.1f" % [pn._colunas.size(), pn._grade != null, pn.raio_atual])
	var ys := []
	for k in pn._colunas.keys():
		ys.append(pn._colunas[k])
	ys.sort()
	if ys.size() > 0:
		print("PANTANO real: y das lajes de %d a %d (células)" % [ys[0], ys[-1]])
	var B := GradeVoxel.BLOCO
	var cols: Dictionary = pn._colunas
	var out := []
	for k in cols.keys():
		var vz := []
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if cols.has(k + d):
				vz.append(float(cols[k + d]))
		if vz.size() < 3:
			continue
		var mx: float = vz.max()
		var mn: float = vz.min()
		var y: float = cols[k]
		if y > mx + 0.3 or y < mn - 0.3:
			out.append([k, y, mn, mx])
	print("PANTANO real: colunas destoantes=%d" % out.size())
	for i in mini(out.size(), 6):
		var o: Array = out[i]
		print("  destoa: celula=%s y=%.2f vizinhos %.2f..%.2f  mundo(local)=(%.1f, %.1f)" % [o[0], o[1], o[2], o[3], (o[0].x + 0.5) * B - C.x, (o[0].y + 0.5) * B - C.z])
	if out.size() > 0:
		var o0: Array = out[0]
		var alvo := Vector3((o0[0].x + 0.5) * B, float(o0[1]), (o0[0].y + 0.5) * B)
		var cam := Camera3D.new()
		cam.far = 3000.0
		root.add_child(cam)
		cam.global_position = alvo + Vector3(3.5, 2.2, 3.5)
		cam.look_at(alvo)
		cam.make_current()
		await q(30)
		await foto("pantano_real_destoa")
	await do_alto(Vector3(6, 9, 118), Vector3(-22, 3, 100), "pantano_real_lado")
	print("CAPTURA_PANTANO_REAL ok")
	quit(0)
