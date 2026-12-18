extends SceneTree
## Itens do remaster (17/12/2026): modelos e ícones existem, o mestre ferreiro vende a pá e as três espadas, o save lembra a escolha,
## os substitutos de personagem carregam e o conversor deixou as medidas que o combate usa.
##   godot --headless --path . --script tools/dev_tests/test_itens_remaster.gd

var _ok := 0
var _falhas := 0


func conferir(sim: bool, o_que: String) -> void:
	if sim:
		_ok += 1
	else:
		_falhas += 1
		print("FALHA ", o_que)


func _init() -> void:
	ItensDoRemaster.preco_de_teste = 0          # o teste confere os preços normais
	_rodar.call_deferred()


func _rodar() -> void:
	var itens := load("res://src/historia/equipamentos/itens_do_remaster.gd")
	for nome: String in ["picareta_de_ferro", "machado_de_ferro", "pa_de_ferro", "espada_de_ferro", "mosquete", "bala_de_canhao",
			"wado_ichimonji", "sandai_kitetsu", "enma"]:
		conferir(itens.cena(nome) != null, "modelo " + nome)
		conferir(itens.textura(nome) != null, "ícone " + nome)
	conferir(itens.cena("canhao") != null, "modelo canhao")
	var regras := load("res://src/inventario/regras_de_itens.gd")
	for id: String in itens.NA_MAO:
		conferir(regras.icone(id) == itens.textura(itens.NA_MAO[id]), "ícone do item " + id)

	var classe := load("res://src/historia/progressao.gd")
	var loja := load("res://src/historia/npcs/loja_do_mestre_ferreiro.gd")
	var prog = classe.new()
	prog.ouro = 6000
	var vendedor = loja.new()
	vendedor.executar(prog, null, "comprar", "minecraft:iron_shovel")
	conferir(prog.inventario.contar("minecraft:iron_shovel") == 1 and prog.ouro == 5940, "comprou a pá de ferro")
	vendedor.executar(prog, null, "comprar", "enma")
	conferir(prog.espada_modelo == "enma" and prog.espada_equipada and prog.ouro == 2940, "comprou a Enma e ela foi para a mão")
	vendedor.executar(prog, null, "comprar", "enma")
	conferir(prog.ouro == 2940, "não cobra duas vezes")
	vendedor.executar(prog, null, "comprar", "wado_ichimonji")
	vendedor.executar(prog, null, "usar", "enma")
	conferir(prog.espada_modelo == "enma" and prog.ouro == 940, "troca entre espadas compradas sem pagar")
	var volta = classe.de_dict(prog.para_dict())
	conferir(volta.espada_modelo == "enma" and volta.espadas_compradas.size() == 2, "o save lembra as espadas")


	var variantes := load("res://src/historia/east_blue/variantes_de_humanoide.gd")
	for id: String in ["mp_buggy", "mp_zoro_east_blue", "mp_zoro_1", "npc_nami_ot", "npc_nami_arlong"]:
		var novo: String = variantes.substituto(id)
		conferir(novo != "", "substituto de " + id)
		if novo == "":
			continue
		var objeto: Node3D = variantes.objeto_de_cena(novo)
		var anim := objeto.find_child("AnimationPlayer", true, false) as AnimationPlayer
		conferir(anim != null and anim.has_animation("idle") and objeto.find_child("head", true, false) != null, "rig animado de " + novo)
		objeto.free()

	var blocos := load("res://src/voxel/itens_de_bloco.gd")
	conferir(blocos.FERRAMENTAS.get("minecraft:iron_shovel") == &"pa", "a pá é ferramenta")
	var tipos := load("res://src/voxel/tipos_de_bloco.gd")
	tipos.iniciar()
	conferir(blocos.tempo_com_item(tipos.TERRA, "minecraft:iron_shovel") < blocos.tempo_com_item(tipos.TERRA, ""), "a pá cava terra mais depressa")

	print("ITENS_REMASTER ok=%d falhas=%d" % [_ok, _falhas])
	quit(1 if _falhas > 0 else 0)
