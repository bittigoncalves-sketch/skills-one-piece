extends SceneTree
## Conteúdo do mod fora do jogo: caixas brancas, inimigos no combate básico, frutas sem golpes, navio ainda com convés.
##   godot --headless --path . --fixed-fps 60 -s tools/dev_tests/test_conteudo_em_branco.gd
var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(c: bool, m: String) -> void:
	print(("  ✅ " if c else "  ❌ ") + m)
	falhas += 0 if c else 1

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func _rodar() -> void:
	await process_frame
	var bib = load("res://src/world/biblioteca_modelos.gd").padrao()
	for id in ["mp_shanks", "mpe_ship_going_merry", "mpe_village_foosha_house1"]:
		var n: Node3D = bib.instanciar(id)
		ok(n != null and n.get_node_or_null("CaixaBranca") != null, "%s é caixa branca" % id)
		ok(bib.info(id)["nome"] != "", "%s mantém o nome: %s" % [id, bib.info(id)["nome"]])
		if n != null: n.free()
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://test_em_branco.json")
	var per = load("res://src/historia/progressao.gd").carregar(modo.progresso_forcado)
	per.corpo = "masculino"
	per.local_salvo = {}
	per.salvar(modo.progresso_forcado)
	root.get_node("GameFlow").start_story()
	await quadros(240)
	var j: Node3D = get_first_node_in_group("player")
	var P := load("res://src/historia/east_blue/personagem_mine_piece.gd")
	var inimigos := get_nodes_in_group("personagens_east_blue")
	ok(not inimigos.is_empty(), "há personagens no mapa (%d)" % inimigos.size())
	var com_mod := inimigos.filter(func(c): return c.ia_do_mod != null)
	ok(com_mod.is_empty(), "nenhum usa golpe do mod")
	var sem_golpe := inimigos.filter(func(c): return not c.lutador and c.get_node_or_null("AtiradorDeMosquete") == null)
	ok(sem_golpe.is_empty(), "todos socam ou atiram")
	var brancos := inimigos.filter(func(c): return c.find_child("CaixaBranca", true, false) != null)
	print("  caixas brancas entre os vivos: %d de %d" % [brancos.size(), inimigos.size()])
	ok(brancos.all(func(c): return c.get("_rotulo") != null and c.get("_rotulo").text != ""), "caixas têm nome")
	ok(inimigos.filter(func(c): return str(c.modelo_visual_id).begins_with("mp_")).size() == brancos.size(), "só o que era do mod virou caixa")
	var chefes := inimigos.filter(func(c): return bool(c.ficha.get("chefe", false)))
	ok(chefes.all(func(c): return c.cerebro.piso_de_dano() * 5.0 >= 25.0), "chefe continua machucando (%d chefes vivos)" % chefes.size())
	for fruta in ["gomu_gomu", "ope_ope", "bisu_bisu"]:
		modo.equipar_fruta(j, fruta)
		await quadros(10)
		ok(j.current_fruit_id == "estilo_de_combate_base", "%s não tem golpes: combate básico (%s)" % [fruta, j.current_fruit_id])
	modo.equipar_fruta(j, "yami_yami")
	await quadros(10)
	ok(j.current_fruit_id == "yami_yami", "fruta nossa segue com os golpes")
	ok(PerfilDeFrutas.imagem_na_loja("gomu_gomu").ends_with("em_branco.png"), "ícone branco")
	var fruta3d: Node3D = load("res://TreeAndFruitGenerator.gd").create_fruit_3d({"id": "gomu_gomu"})
	ok(fruta3d.find_child("CaixaBranca", true, false) != null, "fruta 3D é bloco branco")
	fruta3d.free()
	var barco: Node3D = load("res://src/historia/navios/barco.gd").new()
	current_scene.add_child(barco)
	ok(barco.call("configurar", bib, "mpe_ship_pirate_mini_1", bib.tamanho_padrao("mpe_ship_pirate_mini_1")) and barco.conves_do_modelo != null, "navio do mod vira caixa e tem convés")
	print("\n%s" % ("TUDO CERTO" if falhas == 0 else "%d FALHA(S)" % falhas))
	quit(1 if falhas else 0)
