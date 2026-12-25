extends SceneTree
# ============================================================================
#  FOTOS DA META 04/12/2026 (localizador, cartas de captura, vendedor de cartas, NPCs no chão) para o dono aprovar.
#    DISPLAY=:1 "$(./find_godot.sh)" --path . --script tools/dev_tests/capturar_localizador_cartas.gd -- <pasta>
#  ⚠️ Abre janela na tela: só com o dono avisado.
# ============================================================================
var saida := ""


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


func mirar(j: Node3D, alvo: Vector3, pitch := -0.08) -> void:
	for i in 60:
		var d := alvo - j.global_position
		j.call("aplicar_mira", atan2(-d.x, -d.z), pitch, 1.0 / 60.0, 20.0)
		await q(1)


func _executar() -> void:
	var args := OS.get_cmdline_user_args()
	saida = args[0] if args.size() > 0 else "user://capturas_localizador"
	DirAccess.make_dir_recursive_absolute(saida)
	root.size = Vector2i(1280, 720)
	var arq := "user://capturar_localizador.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arq)
	var pe := ProgressaoDoPersonagem.carregar(arq)
	pe.corpo = "masculino"
	pe.salvar(arq)
	root.get_node("GameFlow").start_story()
	for i in 6000:
		await q(1)
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.has_method("ir_a_ilha") and current_scene.get("_hud") != null:
			break
	await q(240)
	var cena := current_scene
	var prog: ProgressaoDoPersonagem = cena.get("progressao")
	var hud: Node = cena.get("_hud")
	var j: Node3D = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	var vend: NpcDaIlha = null
	var guarda: NpcDaIlha = null
	for n in (cena.get("_npcs") as NpcsDaIlha).npcs:
		if n.tipo == "npc_vendedor_cartas": vend = n
	# 1) feira: vendedor de cartas ao lado do armeiro, pés no chão
	var frente := -vend.global_basis.z
	j.global_position = vend.global_position + Vector3(frente.x, 0, frente.z).normalized() * 4.0 + Vector3.UP
	j.velocity = Vector3.ZERO
	await mirar(j, vend.global_position + Vector3.UP * 1.0, -0.15)
	await q(60)
	await foto("1_feira_vendedor_de_cartas")
	# 2) loja de cartas aberta
	j.global_position = vend.global_position + Vector3(frente.x, 0, frente.z).normalized() * 2.0 + Vector3.UP
	await mirar(j, vend.global_position + Vector3.UP * 1.4)
	(cena.get("_npcs") as NpcsDaIlha).interagir()
	await q(120)
	await foto("2_loja_de_cartas")
	hud.call("fechar_loja")
	await q(30)
	# 3) mochila com o localizador
	hud.call("abrir_mochila")
	await q(40)
	await foto("3_mochila_com_localizador")
	hud.call("alternar_central")
	await q(30)
	# 4) localizador na barra e ativo
	var t := ItensDoJogo.tag("localizador")
	var onde := -1
	for i in range(InventarioMinecraft.MOCHILA_INI, InventarioMinecraft.HOTBAR_FIM):
		if InventarioMinecraft.id_de(prog.inventario.pilha(i)) == t: onde = i
	var livre := -1
	for i in range(InventarioMinecraft.HOTBAR_INI, InventarioMinecraft.HOTBAR_FIM):
		if prog.inventario.pilha(i).isEmpty() and livre < 0: livre = i
	if onde >= InventarioMinecraft.MOCHILA_INI and onde < InventarioMinecraft.MOCHILA_FIM:
		prog.inventario.slots[livre] = prog.inventario.slots[onde]
		prog.inventario.slots[onde] = InventarioMinecraft.vazia()
		prog.inventario.mudou.emit()
		prog.mudou.emit()
	j.global_position = vend.global_position + Vector3(0, 1, 25)
	await mirar(j, j.global_position + Vector3(0, 0, -10))
	prog.ativar_item("localizador", false)
	await q(60)
	await foto("4_localizador_ativo")
	var loc: LocalizadorDeVendedores = cena.get_node("LocalizadorDeVendedores")
	loc.proximo()
	loc.proximo()
	await q(30)
	await foto("5_localizador_terceiro_vendedor")
	# 6) carta na mão e em voo (câmera de perto, só para a foto)
	prog.ativar_item("pokebola", false)
	await q(40)
	var cap: CapturaDeInimigos = cena.get_node("CapturaDeInimigos")
	var mao: Node3D = j.get("_rig").get("item_handle")
	var carta: Node3D = mao.find_child("CartaNaMao", true, false)
	var cam := Camera3D.new()
	cena.add_child(cam)
	cam.fov = 40.0
	var ponto := carta.global_position
	cam.global_position = ponto + j.global_basis.x * 0.7 + j.global_basis.z * -0.9 + Vector3.UP * 0.25
	cam.look_at(ponto)
	cam.current = true
	await q(10)
	await foto("6_carta_na_mao")
	# preparo e soltura vistos de frente (câmera diante do jogador, um pouco à esquerda dele)
	var frente_j := -j.global_basis.z
	cam.global_position = j.global_position + frente_j * 2.6 + j.global_basis.x * -0.8 + Vector3.UP * 1.5
	cam.look_at(j.global_position + Vector3.UP * 1.2)
	cam.fov = 50.0
	cap.comecar_a_puxar()
	await q(40)
	await foto("7_preparo_mao_no_ombro")
	cap.soltar()
	await q(2)
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(saida.path_join("8_soltura.png"))
	# voo: câmera de lado, pegando a trajetória
	await q(2)
	var voo: Node3D = cena.find_child("CartaArremessada", true, false)
	if voo != null:
		cam.global_position = j.global_position - frente_j * 2.5 + j.global_basis.x * 1.2 + Vector3.UP * 2.6
		cam.look_at(voo.global_position + frente_j * 3.0)
		cam.fov = 45.0
		var ys := []
		for k in 3:
			ys.append(snappedf(voo.global_position.y, 0.001) if is_instance_valid(voo) else -1)
			await q(2)
		await RenderingServer.frame_post_draw
		root.get_viewport().get_texture().get_image().save_png(saida.path_join("9_carta_em_voo_reto.png"))
		print("foto: voo, alturas ", ys)
	cam.current = false
	await q(20)
	await foto("10_aviso_apos_arremesso")
	quit(0)
