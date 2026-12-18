extends SceneTree
## Protege NPCs de missão nos nascimentos, renascimentos e eventos da Dawn.

var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(condicao: bool, descricao: String) -> void:
	print(("OK: " if condicao else "FALHA: ") + descricao)
	if not condicao:
		falhas += 1

func _rodar() -> void:
	await process_frame
	var mundo := Node3D.new()
	root.add_child(mundo)
	var piso := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(100, 1, 100)
	col.shape = forma
	piso.add_child(col)
	piso.position.y = -0.5
	mundo.add_child(piso)
	var npc := NpcDaIlha.new()
	npc.tipo = "npc_makino"
	mundo.add_child(npc)
	var pop := PopulacaoDeAnimais.new()
	mundo.add_child(pop)
	var bib := BibliotecaDeModelos.padrao()
	var esp := "dawn_animal_gaivota"
	var ficha := bib.ficha_de_animal(esp)
	var area := {"id": "teste", "especie": esp, "quantidade": 1, "centro": Vector3.ZERO,
		"meio": Vector3.ZERO, "base": Basis.IDENTITY, "ficha": ficha, "ilha": PopulacaoDeAnimais.ILHA_DAWN,
		"seguro": Vector3.ZERO, "tentativas": 2, "caixa_da_ilha": Rect2()}
	await physics_frame
	ok(not ficha.is_empty() and not npc.missao().is_empty(), "ficha real da gaivota e NPC de missão")
	ok(not pop._longe_de_npc_de_missao(area, Vector3(19.9, 50, 0)), "protege no plano inclusive acima do NPC")
	ok(pop._longe_de_npc_de_missao(area, Vector3(20.1, 0, 0)), "ponto fora do raio é permitido")
	ok(pop.sortear_ponto(area) == Vector3.INF, "não usa reserva proibida quando não há ponto seguro")
	pop._povoar(bib, [area])
	await physics_frame
	await physics_frame
	ok(pop.animais.size() == 1 and not pop.animais[0].vivo() and not pop.animais[0].visible and pop.animais[0].collision_layer == 0,
		"nascimento comum espera invisível e sem colisão")
	var evento := pop.criar_de_evento(bib, esp, Vector3.ZERO, 0.0, {}, null, PopulacaoDeAnimais.ILHA_DAWN)
	ok(evento == null, "evento não nasce na área protegida")
	npc.remove_from_group("npc")
	var a: AnimalDaIlha = pop.animais[0]
	pop._tentar_renascer(a, true)
	ok(a.vivo() and a.global_position.is_finite(), "nascimento pendente prossegue quando a área fica livre")
	a.estado = AnimalDaIlha.Estado.MORTO
	npc.add_to_group("npc")
	pop._tentar_renascer(a)
	ok(not a.vivo(), "renascimento também espera enquanto o NPC está perto")
	npc.remove_from_group("npc")
	pop._tentar_renascer(a)
	ok(a.vivo(), "renascimento prossegue quando a área fica livre")
	print("SPAWN_DAWN_NPC: %d falhas" % falhas)
	quit(1 if falhas else 0)
