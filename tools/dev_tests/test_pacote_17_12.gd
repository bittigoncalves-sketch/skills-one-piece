extends SceneTree
## Pacote de 17/12: corpos antigos apagados, mínimo de 1 tripulante, piratas/marinheiros lutadores e atiradores (rifle apontado e laser),
## aba de companheiros em cards, árvore antiga escondida e grama fora das casas.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_pacote_17_12.gd

var total := 0
var falhas := 0


func _init() -> void:
	rodar.call_deferred()


func ok(cond: bool, msg: String) -> void:
	total += 1
	falhas += 0 if cond else 1
	print(("  ✅ " if cond else "  ❌ ") + msg)


func quadros(n: int) -> void:
	for i in n:
		await physics_frame


func rodar() -> void:
	ok(Tripulacao.MINIMO == 1, "um tripulante basta para o navio")
	for ficha in ["pirate", "marine"]:
		ok(VariantesDeHumanoide.ids(ficha) == ["pi_%s_m_ref" % ficha, "pi_%s_f_ref" % ficha], ficha + ": só o masculino e o feminino atuais")
		ok(VariantesDeHumanoide.substituto("pi_%s_f2" % ficha) == "pi_%s_f_ref" % ficha, ficha + ": nome antigo feminino redireciona")
		ok(VariantesDeHumanoide.substituto("pi_%s_m1" % ficha) == "pi_%s_m_ref" % ficha, ficha + ": nome antigo masculino redireciona")
	ok(VariantesDeHumanoide.substituto("pi_pirate") == "pi_pirate_m_ref", "o pirata base antigo redireciona")

	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_pacote_17_12.json")
	root.get_node("GameFlow").start_story()
	await quadros(120)
	var jogador = get_first_node_in_group("player")
	jogador.set_meta("damage_immune", true)

	# semente 0..5: sexo = semente % 2; atirador quando (semente >> 1) % 3 == 0 → sementes 0 e 1
	for ficha in ["pirate", "marine"]:
		for semente in [0, 1, 2, 3]:
			var p := PersonagemMinePiece.new()
			p.set_meta("semente_da_variante", semente)
			p.montar(DadosEastBlue.ficha(ficha), "mp_" + ficha)
			p.position = jogador.global_position + Vector3(0, 0, -14)
			p.ponto_de_origem = p.position
			current_scene.add_child(p)
			await quadros(3)
			var nome := "%s %s" % [ficha, p.modelo_visual_id]
			var sabres := p.find_children("*_sabre", "MeshInstance3D", true, false)
			ok(sabres.all(func(m): return not m.visible), nome + ": sem sabre na mão")
			var a := p.get_node_or_null("AtiradorDeMosquete") as AtiradorDeMosquete
			if semente < 2:
				ok(a != null and not p.lutador, nome + ": atirador")
				ok(a != null and a._clipes_ok and is_instance_valid(a._arma), nome + ": rifle e poses instalados")
				p.cerebro.alvo = jogador
				var viu_laser := false
				var alinhado := false
				for i in 240:
					await physics_frame
					p.cerebro.alvo = jogador
					if a.estado == AtiradorDeMosquete.Estado.MIRANDO and a._laser != null and a._laser.visible:
						await process_frame
						await process_frame
						print("    punho-mão: %.3f m (escala %s, mão %s)" % [a._arma.global_position.distance_to(a._mao.global_position), a._arma.global_basis.get_scale(), a._mao.global_position - p.global_position])
						viu_laser = true
						var cano: Vector3 = -a._arma.global_basis.z.normalized()
						var esq := p.find_child("itemOffHand", true, false) as Node3D
						var rel := esq.global_position - a._arma.global_position
						var ao_longo := clampf(rel.dot(cano), 0.0, 0.9)
						print("    mão esquerda → cano: %.3f m (ao longo %.2f)" % [(rel - cano * ao_longo).length(), rel.dot(cano)])
						alinhado = cano.dot((a._mira - a._arma.global_position).normalized()) > 0.99
						ok(a._arma.global_position.distance_to(a._mao.global_position) < 0.05, nome + ": o punho do rifle na mão")
						break
				ok(viu_laser, nome + ": laser vermelho na mira")
				ok(alinhado, nome + ": cano apontado para a mira")
			else:
				ok(a == null and p.lutador and p.ia_do_mod == null, nome + ": lutador de mãos vazias")
				p.global_position = jogador.global_position + Vector3(0, 0, -1.0)
				var clipes := {}
				for i in 420:
					await physics_frame
					p.cerebro.alvo = jogador
					p.global_position = jogador.global_position + Vector3(0, 0, -1.0)
					if str(p._clipe_atual).begins_with("punch") or str(p._clipe_atual).begins_with("kick"):
						clipes[str(p._clipe_atual)] = true
				ok(clipes.size() == 3, nome + ": combo de soco, soco e chute (%s)" % [clipes.keys()])
			p.queue_free()
			await quadros(3)

	var prog = ItensDoMod.progressao(self)
	var menu := MenuDeComportamento.new()
	root.add_child(menu)
	menu.ligar(prog, null)
	prog.adicionar_pet("animal_crab", "Siri")
	var P = load("res://src/historia/tripulantes/provisoes.gd")
	for c in Tripulacao.disponiveis(prog):
		P.adicionar(prog, str(c.id))
	menu.visible = true
	menu.atualizar()
	var membros: int = P.estado(prog).membros.size()
	ok(menu._cartoes.size() == membros, "um card por companheiro (%d)" % membros)
	if membros > 0:
		var antes: Array = menu._cartoes.values().map(func(c): return c.no)
		menu.atualizar()
		ok(menu._cartoes.values().map(func(c): return c.no) == antes, "os cards são reaproveitados")

	print("PACOTE ok=%d falhas=%d" % [total - falhas, falhas])
	quit(1 if falhas > 0 else 0)
