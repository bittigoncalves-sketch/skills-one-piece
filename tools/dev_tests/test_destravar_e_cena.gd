extends SceneTree
## B8 + B9 (05/12/2026, bugs dos jogadores de teste). No jogo real (mapa de teste, jogador de verdade):
##  B8 "apertar botões durante a aplicação da missão prendeu o jogador no solo": a cena de missão punha o CENTRO da cápsula no chão
##     (meio corpo enterrado). Aqui: oferta com teclas apertadas sem parar → os pés nunca ficam abaixo do chão, nem depois da cena.
##  B9 "botão respawn": F7/menu leva ao ponto de renascimento; recarga 10 s; recusado em cena e em luta de chefe.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_destravar_e_cena.gd
const Missoes := preload("res://src/historia/missoes/missoes.gd")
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


func _chao_em(j: Node3D, p: Vector3) -> float:
	var r := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 4.0, p + Vector3.DOWN * 20.0, 1)
	r.exclude = [(j as CollisionObject3D).get_rid()]
	var hit := j.get_world_3d().direct_space_state.intersect_ray(r)
	return float((hit["position"] as Vector3).y) if not hit.is_empty() else -INF


func _apertar(tecla: Key, sim: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = tecla
	ev.keycode = tecla
	ev.pressed = sim
	Input.parse_input_event(ev)


func _rodar() -> void:
	var arquivo := "user://test_destravar.json"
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
	await q(90)
	var hud: Node = current_scene.get("_hud")
	ok("jogo montado", j != null and hud != null)
	var meia := ConversaComNpc._meia_altura(j)
	print("  meia altura do jogador: %.2f m" % meia)

	print("-- B8: oferta de missão com teclas apertadas --")
	var d: Dictionary = Missoes.dados("treino")
	var npc := NpcDaIlha.new()
	npc.tipo = str(d.npc)
	current_scene.add_child(npc)
	npc.global_position = j.global_position + Vector3(3.0, -meia, 0.0)
	await q(5)
	var cena := CenaDeMissao.new()
	current_scene.add_child(cena)
	cena.jogador_de = func() -> Node3D: return j
	ok("a oferta começa", cena.tocar_missao("treino", CenaDeMissao.OFERTA))
	var no_teleporte := (j.global_position.y - meia) - _chao_em(j, j.global_position)
	ok("no teleporte da cena os pés ficam NO chão, não 0,8 m dentro dele (%.2f m)" % no_teleporte, absf(no_teleporte) < 0.1)
	var pior := INF
	var teclas: Array[Key] = [KEY_SPACE, KEY_Z, KEY_X, KEY_C, KEY_E, KEY_F, KEY_W, KEY_SHIFT, KEY_CTRL, KEY_Q]
	var quadro := 0
	while cena.rodando() and quadro < 3000:
		var t: Key = teclas[quadro % teclas.size()]
		_apertar(t, quadro % 2 == 0)
		await physics_frame
		quadro += 1
		var pes := j.global_position.y - meia
		pior = minf(pior, pes - _chao_em(j, j.global_position))
	for t in teclas:
		_apertar(t, false)
	ok("durante a cena (%d quadros de teclas) os pés nunca ficaram enterrados (pior: %.2f m)" % [quadro, pior], pior > -0.05)
	await q(90)
	var depois := (j.global_position.y - meia) - _chao_em(j, j.global_position)
	ok("depois da cena o jogador está em pé no chão, não dentro dele (%.2f m)" % depois, depois > -0.15 and depois < 0.6)
	ok("e anda: livre, sem congelar", not bool(j.get_meta("is_frozen", false)))
	npc.queue_free()

	print("-- B9: destravar --")
	var agora := func() -> float: return Time.get_ticks_msec() / 1000.0
	j.global_position = j.ponto_de_renascimento + Vector3(40, -3.0, 0)          # preso na terra, longe
	ok("enterrado: F7 leva ao ponto de renascimento", hud.destravar_jogador() and j.global_position.distance_to(j.ponto_de_renascimento) < 1.0)
	ok("logo de novo: recusado pela recarga (%s)" % Destravar.motivo_para_nao(j, agora.call()), Destravar.motivo_para_nao(j, agora.call()).begins_with("Destravar de novo"))
	j.remove_meta(Destravar.META_ULTIMO)
	j.set_meta("em_cena", true)
	ok("em cena: recusado", Destravar.motivo_para_nao(j, agora.call()).contains("cena"))
	j.set_meta("em_cena", false)
	var chefe := PersonagemMinePiece.new()
	var ficha := DadosEastBlue.ficha("alvida")
	chefe.montar(ficha, str(ficha.get("modelo", "")))
	chefe.renasce = false
	chefe.position = j.global_position + Vector3(8, 0, 0)
	current_scene.add_child(chefe)
	await q(3)
	chefe.cerebro.alvo = j
	ok("luta de chefe (chefe a 8 m com o jogador de alvo): recusado", Destravar.em_luta_de_chefe(j) and Destravar.motivo_para_nao(j, agora.call()).contains("chefe"))
	chefe.cerebro.alvo = null
	ok("o mesmo chefe sem brigar com o jogador: liberado", Destravar.motivo_para_nao(j, agora.call()).is_empty())
	chefe.queue_free()
	var menu: Node = null
	hud.toggle_main_menu()
	await q(2)
	menu = hud.find_child("MenuDePausa", true, false)
	ok("o menu de pausa tem o botão Destravar", menu != null and menu.find_child("Destravar", true, false) is Button)
	hud.toggle_main_menu()

	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	print("\nDESTRAVAR_E_CENA %s" % ("TUDO OK" if _falhas == 0 else "%d FALHAS" % _falhas))
	quit(1 if _falhas > 0 else 0)
