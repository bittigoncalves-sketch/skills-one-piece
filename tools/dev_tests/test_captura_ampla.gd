extends SceneTree
# Bola captura qualquer ser que não seja boss/vendedor/de missão; categorias; bônus de nível; armaduras no Mestre ferreiro (17/12/2026).
#   godot --headless --path . --script tools/dev_tests/test_captura_ampla.gd

var total := 0
var falhas := 0


func ok(c: bool, m: String) -> void:
	total += 1
	falhas += 0 if c else 1
	print(("  ✅ " if c else "  ❌ ") + m)


func quadros(n: int) -> void:
	for i in n:
		await physics_frame


func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://test_captura_ampla.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_captura_ampla.json"))
	root.get_node("GameFlow").start_story()
	await quadros(240)
	var prog: ProgressaoDoPersonagem = current_scene.get("progressao")
	var sistema = get_first_node_in_group("recrutamento_historia")
	var Regras = load("res://src/historia/tripulantes/regras_de_aliados.gd")
	var Prob = load("res://src/historia/captura/probabilidade_de_captura.gd")
	var Loja = load("res://src/historia/npcs/loja_do_mestre_ferreiro.gd")
	var Categorias = load("res://src/historia/tripulantes/categorias.gd")

	print("-- quem a bola aceita --")
	var vendedores := get_nodes_in_group("npc").filter(func(n): return not n.is_in_group("moradores"))
	ok(vendedores.size() > 0 and vendedores.all(func(n): return not Regras.pode_capturar(n)), "nenhum dos %d vendedores/personagens é capturável" % vendedores.size())
	var animais := get_nodes_in_group("animais").filter(func(n): return n.has_method("boss") and not n.boss() and n.health > 0 and not n.has_meta("membro_tripulacao"))
	var chefes := get_nodes_in_group("animais").filter(func(n): return n.has_method("boss") and n.boss())
	var gente := get_nodes_in_group("personagens_east_blue").filter(func(p): return not p.is_in_group("npc") and not bool(p.ficha.get("chefe", false)) and not bool(p.ficha.get("mini_chefe", false)))
	print("   animais=%d chefes=%d inimigos=%d" % [animais.size(), chefes.size(), gente.size()])
	ok(chefes.all(func(n): return not Regras.pode_capturar(n)), "boss nunca")
	ok(gente.all(func(n): return Regras.pode_capturar(n)), "todo inimigo comum (bandido inclusive)")
	ok(animais.size() > 0 and animais.all(func(n): return Regras.pode_capturar(n)), "todo animal comum")

	var capitaes := get_nodes_in_group("personagens_east_blue").filter(func(p): return bool(p.ficha.get("mini_chefe", false)))
	print("   capitães no mapa: %d" % capitaes.size())
	ok(capitaes.all(func(p): return not Regras.pode_capturar(p)), "capitão é mini-chefe: não se captura")
	var cap := PersonagemMinePiece.new()
	cap.set_meta("capitao", true)
	cap.set_meta("semente_da_variante", 4)
	cap.montar(DadosEastBlue.ficha("marine"), "mp_marine")
	current_scene.add_child(cap)
	var tropa := TropaDoCapitao.comandados(DadosEastBlue.ficha("marine"), cap)
	for t in tropa:
		current_scene.add_child(t)
	await quadros(5)
	ok(cap.modelo_visual_id.contains("capitao") and cap.max_health == 60.0 and tropa.size() == 5 and cap.lutador, "capitão: %s, vida %.0f, tropa %d" % [cap.modelo_visual_id, cap.max_health, tropa.size()])
	var morgan := PersonagemMinePiece.new()
	morgan.montar(DadosEastBlue.ficha("morgan"), "mp_morgan")
	current_scene.add_child(morgan)
	ok(morgan.modelo_visual_id == "pi_morgan_ref" and morgan.altura_base > cap.altura_base, "Morgan usa o corpo novo (%.2f m)" % morgan.altura_base)
	print("-- captura e categoria --")
	var bicho: Node3D = animais[0]
	var antes: int = prog.pets.size()
	var r: int = sistema.capturar(bicho)
	ok(r == 0 and prog.pets.size() == antes + 1, "animal capturado vira pet (%s, resultado %d)" % [bicho.get("especie"), r])
	if r == 0:
		var id: String = str(prog.pets.keys().back())
		var texto: String = Categorias.resumo(prog, sistema.biblioteca, id)
		ok(not texto.is_empty() and texto.contains(":"), "categoria do animal: " + texto)
	var pessoa: Node3D = gente.filter(func(p): return str(p.get_meta("modelo_recrutavel", "")) == "mp_bandit")[0] if gente.any(func(p): return str(p.get_meta("modelo_recrutavel", "")) == "mp_bandit") else gente[0]
	pessoa.capanga = false
	var esperada: String = Categorias.classe_de(pessoa)
	r = sistema.capturar(pessoa)
	ok(r == 0, "inimigo comum capturado (%s, resultado %d)" % [pessoa.get_meta("modelo_recrutavel", ""), r])
	if r == 0:
		var chave: String = str(prog.dados_de("recrutas").keys().filter(func(k): return str(k).begins_with("recruta_")).back())
		ok(str(prog.dados_de("recrutas")[chave].get("classe", "")) == esperada, "categoria gravada: " + esperada)
		print("   " + Categorias.resumo(prog, sistema.biblioteca, "humano_" + chave))

	var voador := get_nodes_in_group("animais").filter(func(n): return n.health > 0 and not n.has_meta("membro_tripulacao") and not n.has_meta("capturado") and FichaDeAnimal.voa(n.ficha))
	if not voador.is_empty() and sistema.capturar(voador[0]) == 0:
		var id_v: String = str(prog.pets.keys().back())
		ok(Categorias.resumo(prog, sistema.biblioteca, id_v).contains("Voador"), "ave capturada é Voador (%s)" % voador[0].get("especie"))
		ok(current_scene.get("progressao").pets[id_v].has("ficha"), "a ficha do corpo vai com o pet")
	print("-- nível --")
	ok(Prob.bonus_de_nivel(5, 5) == 1.0 and Prob.bonus_de_nivel(3, 9) == 1.0, "mesmo nível ou acima: sem bônus")
	ok(Prob.bonus_de_nivel(7, 5) == 2.0 and Prob.bonus_de_nivel(60, 1) == 4.0, "abaixo do nível: mais fácil, teto 4×")

	print("-- Mestre ferreiro --")
	var loja = Loja.new()
	prog.ouro = 2000
	for id in ["minecraft:iron_chestplate", "veste:acc_cabeca:kabuto_samurai", "veste:roupa:armadura"]:
		var texto: String = loja.executar(prog, sistema.biblioteca, "comprar", id)
		ok(prog.inventario.contar(id) == 1, "comprou %s: %s" % [id, texto])
	ok(loja.linhas(prog, sistema.biblioteca).size() > 20, "linhas da loja montam (%d)" % loja.linhas(prog, sistema.biblioteca).size())
	var sem: int = prog.pontos_de_armadura()
	prog.inventario.slots[InventarioMinecraft.ARMADURA_INI + 1] = InventarioMinecraft.nova("minecraft:iron_chestplate", 1)
	ok(prog.pontos_de_armadura() >= sem + 3 and prog.pontos_de_armadura() >= 6, "peitoral de ferro protege (%d → %d)" % [sem, prog.pontos_de_armadura()])
	print("\n%d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas else 0)
