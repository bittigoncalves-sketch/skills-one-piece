extends SceneTree
## Quem foi derrotado entra no recrutador, com o corpo dele e o combate de pirata comum (18/12/2026).
const PROGRESSO := "user://test_recrutar_derrotado.json"
var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(sim: bool, msg: String) -> void:
	print(("OK " if sim else "FALHA ") + msg)
	falhas += 0 if sim else 1

func q(n: int) -> void:
	for i in n:
		await physics_frame

func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", PROGRESSO)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	var p = load("res://src/historia/progressao.gd").carregar(PROGRESSO)
	p.corpo = "masculino"
	p.salvar(PROGRESSO)
	root.get_node("GameFlow").start_story()
	await q(120)
	var j: Node3D = get_first_node_in_group("player")
	var prog = current_scene.progressao
	var loja: GDScript = load("res://src/historia/npcs/loja_do_recrutador.gd")
	var dados: GDScript = load("res://src/historia/east_blue/dados_east_blue.gd")
	ok(loja.ofertas(prog).size() == 4, "no começo: três portes de pirata e o marinheiro")
	var chefe: Node = load("res://src/historia/east_blue/personagem_mine_piece.gd").new()
	var ficha: Dictionary = dados.ficha("morgan")
	chefe.montar(ficha, str(ficha.get("modelo", "")))
	chefe.position = j.global_position + Vector3(30, 1, 30)
	chefe.ponto_de_origem = chefe.position
	current_scene.add_child(chefe)
	await q(10)
	chefe.set_meta("autor_do_dano", j.get_instance_id())
	for i in 400:
		if not chefe.vivo():
			break
		chefe.take_damage(100000.0, j.global_position)
		await q(2)
	ok(not chefe.vivo(), "o chefe caiu")
	var lista: Array = loja.ofertas(prog)
	ok(lista.size() == 5, "o chefe derrotado entrou na lista (%d ofertas)" % lista.size())
	if lista.size() == 5:
		var o: Dictionary = lista[4]
		prog.ouro = 1000
		var l = loja.new()
		var antes: int = prog.dados_de("recrutas").size()
		var texto: String = l.executar(prog, null, "comprar", str(o.id))
		var r: Dictionary = prog.dados_de("recrutas")
		ok(prog.ouro == 960 and r.size() > antes, "recrutado por 40: " + texto)
		var achou := false
		for k in r:
			if r[k] is Dictionary and str(r[k].get("modelo", "")) == str(o.modelo):
				achou = str(r[k].get("perfil", "")) == "pirate" and float(r[k].get("vida", 0)) == 100.0
		ok(achou, "corpo do derrotado (%s), perfil de pirata e vida 100" % o.modelo)
		await q(120)
		var aliados := get_nodes_in_group("pets_historia").filter(func(n: Node) -> bool: return n.has_meta("membro_tripulacao"))
		ok(not aliados.is_empty(), "o companheiro nasce ao lado do jogador")
	for id: String in ["pirata_magro", "pirata_gordo", "pirata_normal"]:
		prog.ouro = 1000
		var loja_ = loja.new()
		var porte := id.trim_prefix("pirata_")
		loja_.executar(prog, null, "comprar", id)
		var meu: Array = prog.dados_de("recrutas").values().filter(func(r): return r is Dictionary and r.get("oferta", "") == id)
		ok(meu.size() == 1 and porte in str(meu[0].modelo), "%s: veio o porte certo (%s)" % [id, meu[0].modelo if not meu.is_empty() else "?"])
		var ouro_antes: int = prog.ouro
		var recusa: String = loja_.executar(prog, null, "comprar", id)
		ok(prog.ouro == ouro_antes and "já é" in recusa, "%s não se compra duas vezes" % id)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	print("RECRUTAR_DERROTADO falhas=%d" % falhas)
	quit(1 if falhas else 0)
