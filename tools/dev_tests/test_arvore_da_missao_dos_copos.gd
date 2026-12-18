extends SceneTree
## A casa na árvore do Colubo (missão dos copos de sakê, Dawn) NÃO vira árvore de blocos: o modelo fica visível e sem semente (16/12/2026). Mapa real, sem janela.
var ok := 0
var falhas := 0
func _init() -> void:
	rodar.call_deferred()
func confere(c: bool, m: String) -> void:
	if c: ok += 1
	else:
		falhas += 1
		print("FALHOU: ", m)
func rodar() -> void:
	confere(not ArvoresEmBlocos.vira_blocos("dawn_casa_arvore") and ArvoresEmBlocos.vira_blocos("floresta_tree_oak_large_green"), "só a casa na árvore é exceção")
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "user://test_copos_arvore.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_copos_arvore.json"))
	root.get_node("GameFlow").start_story()
	for i in 3000:
		await physics_frame
		if get_first_node_in_group("player") != null and i > 200: break
	await create_timer(1.0).timeout
	var m = current_scene
	var p: Node3D = get_first_node_in_group("player")
	p.set_meta("damage_immune", true)
	p.velocity = Vector3.ZERO
	p.global_position = Vector3(2300, 45, -70)                   # a Dawn, ao pé da casa na árvore (carrega a ilha)
	var casa: Node3D = null
	var raiz: Node3D = m.get("_raiz_do_mapa")
	for i in 2400:
		await physics_frame
		casa = raiz.get_node_or_null("dw_construcao_arvore_0") as Node3D
		if casa != null: break
	confere(casa != null, "a casa na árvore (dw_construcao_arvore_0) foi carregada")
	for i in 120: await physics_frame
	var esconde: Node = null
	for n in m.find_children("ModelosDeArvoreNoAnel", "", true, false):
		esconde = n
	confere(esconde != null, "o esconde-modelos das árvores em blocos existe")
	var seed_da_casa := false
	if esconde != null:
		for s in esconde.sementes:
			if s.id == "dw_construcao_arvore_0": seed_da_casa = true
	confere(not seed_da_casa, "a casa NÃO tem semente de árvore de blocos")
	confere(casa != null and casa.visible, "o modelo da casa está visível com o jogador ao lado")
	var outra_escondida := false
	if esconde != null:
		for s in esconde.sementes:
			var no := esconde.raiz.get_node_or_null(NodePath(s.id)) as Node3D
			if no != null and not no.visible and Vector2(no.global_position.x - 2300, no.global_position.z + 70).length() < 40.0:
				outra_escondida = true
				break
	confere(outra_escondida, "as outras árvores perto (floresta) continuam virando blocos (modelo escondido)")
	print("ARVORE_DOS_COPOS ok=%d falhas=%d" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
