extends SceneTree
# ============================================================================
#  META 04/12/2026 (pedido do dono), na cena REAL do Modo História:
#    • LOCALIZADOR: item na mochila; na barra e ativo, a bússola das missões aponta para o vendedor mais perto; botão direito = próximo;
#      só NPCs que VENDEM (a corrida e o treino não);
#    • VENDEDOR DE CARTAS na feira da Vila Inicial: abre a loja de cartas e vende;
#    • cartas de captura sem recarga (o resto do estoque está em `test_probabilidade_de_captura`).
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_localizador_e_cartas.gd
# ============================================================================
var falhas := 0
var oks := 0


func ok(msg: String, cond: bool) -> void:
	if cond:
		oks += 1
	else:
		falhas += 1
	print(("  ✅ " if cond else "  ❌ ") + msg)


func q(n: int) -> void:
	for i in n:
		await process_frame


func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var arq := "user://test_localizador_e_cartas.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arq)
	var pe := ProgressaoDoPersonagem.carregar(arq)
	pe.corpo = "masculino"
	pe.salvar(arq)
	root.get_node("GameFlow").start_story()
	for i in 3000:
		await create_timer(0.05).timeout
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.has_method("ir_a_ilha") and current_scene.get("_hud") != null:
			break
	await create_timer(4.0).timeout
	var cena = current_scene
	var prog: ProgressaoDoPersonagem = cena.get("progressao")
	var hud: Node = cena.get("_hud")
	var j: Node3D = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	var loc: LocalizadorDeVendedores = cena.get_node_or_null("LocalizadorDeVendedores")

	print("\n-- o item --")
	var t := ItensDoJogo.tag("localizador")
	var onde := -1
	for i in range(InventarioMinecraft.MOCHILA_INI, InventarioMinecraft.HOTBAR_FIM):
		if InventarioMinecraft.id_de(prog.inventario.pilha(i)) == t:
			onde = i
	ok("o localizador está no inventário, na MOCHILA (slot %d)" % onde, onde >= InventarioMinecraft.MOCHILA_INI and onde < InventarioMinecraft.MOCHILA_FIM)
	ok("e não ocupa a barra (%s)" % str(prog.itens_da_barra()), not prog.itens_da_barra().has("localizador"))
	ok("nome e ícone de bússola", ItensDoJogo.nome("localizador").begins_with("Localizador") and ItensDoJogo.textura("localizador") != null)
	ok("o nó do localizador existe e a bússola está escondida sem o item", loc != null and loc.bussola != null and not loc.bussola.visible)

	print("\n-- na barra e ativo --")
	var livre := -1
	for i in range(InventarioMinecraft.HOTBAR_INI, InventarioMinecraft.HOTBAR_FIM):
		if prog.inventario.pilha(i).isEmpty() and livre < 0:
			livre = i
	prog.inventario.slots[livre] = prog.inventario.slots[onde]
	prog.inventario.slots[onde] = InventarioMinecraft.vazia()
	prog.inventario.mudou.emit()
	prog.mudou.emit()
	ok("arrastado para a barra", prog.itens_da_barra().has("localizador"))
	ok("ativa o localizador", prog.ativar_item("localizador", false) and prog.item_em_uso() == "localizador")
	await q(10)
	var fila := loc.vendedores()
	var tipos: Array = fila.map(func(n): return n.tipo)
	print("     fila: ", tipos)
	ok("a fila tem os vendedores da ilha (%d)" % fila.size(), fila.size() >= 5)
	ok("só os da Ilha Inicial, onde o jogador está", fila.all(func(n): return str(cena.call("Ilhas_ilha_em", n.global_position)) == str(cena.call("Ilhas_ilha_em", j.global_position))))
	ok("a corrida e o treino NÃO entram (não vendem)", not tipos.has("npc_corrida") and not tipos.has("npc_treinador"))
	ok("o vendedor de cartas entra", tipos.has("npc_vendedor_cartas"))
	ok("NPC só de missão (a \"?\" amarela) não entra", fila.all(func(n: NpcDaIlha) -> bool: return not n.loja().get_script().resource_path.ends_with("loja_de_missao.gd")))
	ok("a bússola aparece e aponta para o MAIS PERTO", loc.bussola.visible and loc.alvo() == fila[0])
	var cam := root.get_viewport().get_camera_3d()
	var esperado := preload("res://src/ui/bussola_hud.gd").angulo_para(j.global_position, loc.alvo().global_position, cam.global_basis)
	ok("a agulha aponta para ele (%.1f° x %.1f°)" % [rad_to_deg(loc.bussola.call("angulo")), rad_to_deg(esperado)], absf(wrapf(loc.bussola.call("angulo") - esperado, -PI, PI)) < 0.05)
	ok("rótulo com nome e posição na fila: %s" % str(loc.bussola.get("nome_do_ponto")), str(loc.bussola.get("nome_do_ponto")).begins_with((fila[0] as NpcDaIlha).nome()) and str(loc.bussola.get("nome_do_ponto")).contains("(1/%d)" % fila.size()))
	var barra: Control = hud.get("_barra")
	ok("fica acima da barra de itens", loc.bussola.get_global_rect().end.y <= barra.get_global_rect().position.y)

	print("\n-- botão direito: próximo --")
	var clique := InputEventMouseButton.new()
	clique.button_index = MOUSE_BUTTON_RIGHT
	clique.pressed = true
	hud.call("_input", clique)
	await q(3)
	ok("o 2º mais perto (%s)" % str(loc.bussola.get("nome_do_ponto")), loc.alvo() == fila[1] and str(loc.bussola.get("nome_do_ponto")).contains("(2/"))
	for i in fila.size() - 1:
		loc.proximo()                        # do 2º ao último e de volta ao 1º
	ok("depois do último volta ao primeiro", loc.alvo() == fila[0])
	prog.ativar_item("luta", false)
	await q(3)
	ok("trocar de item esconde a bússola", not loc.bussola.visible)

	print("\n-- o vendedor de cartas na vila --")
	var vend: NpcDaIlha = null
	for n in (cena.get("_npcs") as NpcsDaIlha).npcs:
		if n.tipo == "npc_vendedor_cartas" and str(cena.call("Ilhas_ilha_em", n.global_position)) == "ilha_inicial":   # há outro nos Macacos
			vend = n
	ok("existe na Ilha Inicial", vend != null and str(cena.call("Ilhas_ilha_em", vend.global_position)) == "ilha_inicial")
	ok("na feira, perto do armeiro", vend != null and Vector2(vend.global_position.x - 175.9, vend.global_position.z - 38.1).length() < 8.0)
	ok("vende cartas (LojaDeCartas)", vend != null and vend.loja() != null and vend.loja().get_script().resource_path.ends_with("loja_de_cartas.gd"))
	j.global_position = vend.global_position - vend.global_basis.z * 2.0 + Vector3.UP
	await q(10)
	var npcs: NpcsDaIlha = cena.get("_npcs")
	ok("E perto dele abre a loja", npcs.interagir())
	await q(10)
	prog.ouro = 400
	var antes := CapturaDeInimigos.quantidade_em(prog)
	var aviso: String = vend.loja().executar(prog, null, "comprar", "carta_5")
	ok("comprou 5 cartas: %s" % aviso, CapturaDeInimigos.quantidade_em(prog) == antes + 5 and prog.ouro == 355)
	if hud.has_method("is_menu_open") and hud.call("is_menu_open") and hud.has_method("fechar_menus"):
		hud.call("fechar_menus")
	var sola := NpcDaIlha.mais_baixo(vend.get("_corpo"), vend.global_transform.affine_inverse())
	ok("com os pés no chão (sola %.2f m)" % sola, absf(sola) < 0.1)

	print("\n-- sem recarga --")
	var cap: CapturaDeInimigos = cena.get_node("CapturaDeInimigos")
	var n0 := cap.quantidade()
	await create_timer(3.0).timeout
	ok("o estoque não sobe sozinho (%d → %d)" % [n0, cap.quantidade()], cap.quantidade() == n0)
	print("\nLOCALIZADOR_E_CARTAS %d/%d" % [oks, oks + falhas])
	quit(1 if falhas > 0 else 0)
