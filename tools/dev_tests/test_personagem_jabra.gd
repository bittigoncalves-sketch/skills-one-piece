extends SceneTree
# Personagem pronto Jabra e a alcateia do V. Rodar com saves isolados:
#   XDG_DATA_HOME=/tmp/jabra_teste godot --headless --path . --script tools/dev_tests/test_personagem_jabra.gd
var _falhas := 0


## Inimigo parado que só conta o dano recebido.
class Saco extends StaticBody3D:
	var health := 1000.0
	var golpes := 0
	var autor := 0
	func take_damage(dano: float, _de := Vector3.ZERO, _kb := Vector3.ZERO, _stun := 0.0) -> void:
		health -= dano
		golpes += 1
		autor = int(get_meta("autor_do_dano", 0))


func _ok(cond: bool, texto: String) -> void:
	print(("  ok   " if cond else "  FALHA ") + texto)
	if not cond:
		_falhas += 1


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _lobos() -> Array:
	return get_nodes_in_group("lobos_da_alcateia").filter(func(n): return not n.is_queued_for_deletion())


func _init() -> void:
	await process_frame
	var modo: GDScript = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("exigir_escolha_de_corpo", true)
	var padrao: String = modo.get("PROGRESSO_PADRAO")
	get_root().get_node("GameFlow").start_story()
	var botao: Button = null
	for i in 900:
		await process_frame
		botao = get_root().find_child("PersonagemPronto_jabra", true, false) as Button
		if botao != null:
			break
	_ok(botao != null, "botão do Jabra na entrada")
	if botao == null:
		quit(1)
		return
	botao.pressed.emit()
	var jogador: Node3D = null
	for i in 900:
		await process_frame
		if current_scene != null and current_scene.has_method("jogador_local"):
			jogador = current_scene.call("jogador_local")
		if i > 60 and jogador != null and jogador.has_node("FrutaMinePiece"):
			break
	await _quadros(60)
	_ok(jogador != null, "jogador nasceu")
	if jogador == null:
		quit(1)
		return
	var prog = current_scene.get("progressao")
	var rep = load("res://src/historia/reputacao/reputacao.gd")
	_ok(str(modo.call("caminho_do_progresso")).ends_with("progresso_jabra.json"), "usa o save próprio")
	_ok(not FileAccess.file_exists(padrao), "o save do personagem comum não foi criado nem tocado")
	_ok(prog.fruta == "inu_inu_wolf" and str(jogador.get("current_fruit_id")) == "inu_inu_wolf", "começa com a Inu Inu Lobo")
	rep.registrar(prog, "matar_marinheiro", 50)
	_ok(rep.lado(prog) == "marinha", "é da Marinha para sempre")
	var visual = jogador.get_node_or_null("VisualJabra")
	var alcateia = jogador.get_node_or_null("AlcateiaDoJabra")
	var fruta = jogador.get_node_or_null("FrutaMinePiece")
	_ok(visual != null and alcateia != null and fruta != null, "visual, alcateia e fruta no jogador")
	if visual == null or alcateia == null or fruta == null:
		quit(1)
		return
	_ok(jogador.get_node_or_null("VisualLucci") == null, "sem o visual do Lucci")
	var anim: AnimationPlayer = visual.get("_anim")
	for nome in ["Idle", "Walk", "Run", "Jump", "Fall", "Land", "Howl", "Fang", "Claws"]:
		_ok(anim.has_animation(nome), "clipe " + nome)
	_ok(int(fruta.mapa_de_teclas().get("V", 0)) == 90, "V é o chamado da alcateia")
	var linha: Array = fruta.estado_das_tecnicas().filter(func(t): return t.tecla == "V")
	_ok(linha.size() == 1 and linha[0].nome == "Chamado da Alcateia", "HUD mostra o chamado no V")

	fruta.transformar()
	await _quadros(30)
	var modelo: Node3D = visual.get("_modelo")
	_ok(fruta.forma_atual() > 0 and modelo.visible, "J transforma no modelo do Blender")
	_ok(not (jogador.get("_char_model") as Node3D).visible, "corpo humano escondido")

	var saco := Saco.new()
	current_scene.add_child(saco)
	saco.add_to_group("enemy")
	var frente := -(jogador.get("_char_model") as Node3D).global_basis.z.normalized()
	saco.global_position = jogador.global_position + frente * 7.0
	fruta.usar_tecla("V", true)
	fruta.usar_tecla("V", false)
	await _quadros(5)
	_ok(_lobos().size() == 2, "V chama dois lobos (%d)" % _lobos().size())
	_ok(anim.assigned_animation == "Howl", "o Jabra uiva (%s)" % anim.assigned_animation)
	_ok(fruta.recarga_da_tecnica(90) > 44.0, "recarga de 45 s iniciada")
	await create_timer(6.0).timeout
	_ok(saco.golpes >= 4, "os lobos mordem o inimigo (%d mordidas)" % saco.golpes)
	_ok(saco.autor == jogador.get_instance_id(), "o dano conta para o jogador")
	var dist: Array = _lobos().map(func(l): return snappedf(l.global_position.distance_to(saco.global_position), 0.01))
	_ok(dist.size() == 2 and dist.max() < 2.5, "os dois chegaram ao alvo %s" % str(dist))
	var alturas: Array = _lobos().map(func(l): return snappedf(l.global_position.y - (jogador.get("_char_model") as Node3D).global_position.y, 0.01))
	_ok(alturas.all(func(y): return absf(y) < 0.3), "lobos no chão %s" % str(alturas))
	fruta.usar_tecla("V", true)
	await _quadros(5)
	_ok(_lobos().size() == 2, "V na recarga não chama mais lobos")
	saco.queue_free()
	await create_timer(3.0).timeout
	var perto: Array = _lobos().map(func(l): return snappedf(l.global_position.distance_to(jogador.global_position), 0.01))
	_ok(perto.size() == 2 and perto.max() < 4.0, "sem inimigo, voltam para o dono %s" % str(perto))
	await create_timer(13.0).timeout
	_ok(_lobos().is_empty(), "somem depois de 20 s")
	for par in [["Z", "Fang"], ["X", "Claws"], ["C", "Howl"]]:
		jogador.set("energy", jogador.get("max_energy"))
		await create_timer(1.5).timeout
		fruta.usar_tecla(par[0], true)
		fruta.usar_tecla(par[0], false)
		await _quadros(3)
		_ok(anim.assigned_animation == par[1], "%s toca %s (%s)" % [par[0], par[1], anim.assigned_animation])
	modo.set("exigir_escolha_de_corpo", false)
	modo.set("mapa_forcado", "")
	print("\nRESULTADO: %d falha(s)" % _falhas)
	quit(1 if _falhas > 0 else 0)
