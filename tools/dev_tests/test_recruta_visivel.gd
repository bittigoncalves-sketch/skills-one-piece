extends SceneTree
## B7 (05/12/2026, bug dos jogadores de teste: "piratas capturados bugando ficando invisíveis"). No jogo real (mapa de teste):
##  • o pirata capturado vira recruta com o MODELO QUE O JOGADOR VIA (a variante `pi_*`), não a arte do mod (`mp_pirate`, fora desta cópia);
##  • o corpo do tripulante tem malha desenhável (antes nascia só com o nome);
##  • recruta ANTIGO gravado com `mp_pirate` também ganha corpo (`pi_pirate`), e um modelo inexistente cai no corpo base — nunca vazio;
##  • captura falha interrompida (a animação sai da árvore no meio) devolve o pirata visível e processando.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_recruta_visivel.gd
var _falhas := 0


func ok(rotulo: String, cond: bool) -> void:
	print(("  ok  " if cond else "  FALHA  ") + rotulo)
	if not cond:
		_falhas += 1


func q(n: int) -> void:
	for i in n:
		await physics_frame


func _init() -> void:
	_rodar.call_deferred()


func _malhas_visiveis(no: Node) -> int:
	var n := 0
	for m in no.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh != null and mi.is_visible_in_tree() and mi.get_aabb().size.length() > 0.05:
			n += 1
	return n


func _corpo_de(chave: String, prog: ProgressaoDoPersonagem, bib: BibliotecaDeModelos) -> Node3D:
	var t := TripulanteHumano.new()
	current_scene.add_child(t)
	t.montar(chave, bib, Tripulacao.ficha_recrutada(prog, chave))
	return t


func _rodar() -> void:
	var arquivo := "user://test_recruta_visivel.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", arquivo)
	root.get_node("GameFlow").start_story()
	var j: CharacterBody3D = null
	var limite := Time.get_ticks_msec() + 180000
	while Time.get_ticks_msec() < limite and j == null:
		await physics_frame
		j = get_first_node_in_group("player")
	await q(60)
	var sistema = get_first_node_in_group("recrutamento_historia")
	var prog: ProgressaoDoPersonagem = current_scene.get("progressao")
	var bib := MapaMontador.biblioteca_em_uso()
	ok("jogo montado com recrutamento", j != null and sistema != null and prog != null)
	if sistema == null:
		quit(1)
		return

	print("-- captura de um pirata --")
	var p := PersonagemMinePiece.new()
	p.montar(DadosEastBlue.ficha("pirate"), str(DadosEastBlue.ficha("pirate").get("modelo", "")))
	p.position = j.global_position + Vector3(0, 0, -4)
	current_scene.add_child(p)
	await q(5)
	print("  o pirata mostra: %s (ficha: %s)" % [p.modelo_visual_id, DadosEastBlue.ficha("pirate").get("modelo")])
	p.health = p.max_health * 0.1
	var r = sistema.capturar(p, false)
	ok("capturado (resultado %s: %s)" % [r, sistema.mensagem(r, p)], r == sistema.Resultado.CAPTURADO)
	var dados := prog.dados_de("recrutas")
	var chave := ""
	for k in dados:
		if str(k).begins_with("recruta_"):
			chave = str(k)
	var modelo := str((dados.get(chave, {}) as Dictionary).get("modelo", ""))
	ok("o recruta guarda o modelo que o jogador via (%s)" % modelo, modelo == p.modelo_visual_id)
	var corpo := _corpo_de(chave, prog, bib)
	await q(2)
	ok("o tripulante do pirata tem corpo desenhável (%d malhas)" % _malhas_visiveis(corpo), _malhas_visiveis(corpo) > 0)

	print("-- recruta antigo (mp_pirate) e modelo inexistente --")
	dados["recruta_antigo"] = {"modelo": "mp_pirate", "nome": "Pirata antigo", "vida": 20.0}
	dados["recruta_sumido"] = {"modelo": "mp_nao_existe_xyz", "nome": "Sumido", "vida": 20.0}
	prog.gravar_dados("recrutas", dados)
	var antigo := _corpo_de("recruta_antigo", prog, bib)
	var sumido := _corpo_de("recruta_sumido", prog, bib)
	await q(2)
	ok("recruta antigo gravado como mp_pirate ganha o corpo do pirata, não o base (%d malhas, %s)" % [_malhas_visiveis(antigo), antigo.find_child("Rig", true, false) == null], _malhas_visiveis(antigo) > 0 and antigo.find_child("Rig", true, false) == null)
	ok("modelo inexistente cai no corpo base (%d malhas)" % _malhas_visiveis(sumido), _malhas_visiveis(sumido) > 0)

	print("-- captura falha interrompida --")
	var p2 := PersonagemMinePiece.new()
	p2.montar(DadosEastBlue.ficha("pirate"), str(DadosEastBlue.ficha("pirate").get("modelo", "")))
	p2.position = j.global_position + Vector3(3, 0, -4)
	current_scene.add_child(p2)
	await q(5)
	var captura = current_scene.get_node_or_null("CapturaDeInimigos")
	ok("sistema de captura achado", captura != null)
	if captura != null:
		captura._animar_captura(p2, {"chacoalhadas": 3, "capturou": false, "chance": 0.1, "raridade": "comum"})
		await q(3)
		ok("durante a animação o pirata fica escondido", not p2.visible)
		for a in current_scene.get_children():
			if a is AnimacaoDeCaptura:
				a.queue_free()                                   # interrompida (troca de ilha, cena…)
		await q(3)
		ok("animação interrompida: o pirata volta visível e processando", p2.visible and p2.process_mode != Node.PROCESS_MODE_DISABLED and not p2.has_meta("em_captura"))

	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	print("\nRECRUTA_VISIVEL %s" % ("TUDO OK" if _falhas == 0 else "%d FALHAS" % _falhas))
	quit(1 if _falhas > 0 else 0)
