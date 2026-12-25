extends SceneTree
## Teste sem janela: a maça fica nas COSTAS fora dos golpes e vai às mãos em Z/X/B/N seguindo a tabela `seiryu_manobra.gd`.
## Uso: python3 ~/dev/agent-skills-suite/scripts/resumo_teste.py -- godot --headless --path . --script tools/dev_tests/test_seiryu_manobra.gd
const Manobra = preload("res://src/combat/akumas/seiryu_manobra.gd")
var falhas := 0
var verificacoes := 0
var jogador: Node3D


func _init() -> void:
	_rodar.call_deferred()


func _v(ok: bool, msg: String) -> void:
	verificacoes += 1
	print("MANOBRA ", "PASS " if ok else "FALHA ", msg)
	if not ok:
		falhas += 1


func _q(n: int) -> void:
	for i in n:
		await physics_frame


func _costas(arma: Node3D, peito: Node3D, pomo: Vector3) -> bool:
	var local: Vector3 = peito.global_transform.affine_inverse() * arma.global_position
	var eixo: Vector3 = peito.global_basis.orthonormalized().inverse() * (-arma.global_basis.z.normalized())
	return local.distance_to(pomo) < 0.08 and eixo.y > 0.5 and eixo.x < -0.3


func _rodar() -> void:
	# tabela pura
	for id in Manobra.TEMPOS:
		var dur: float = Manobra.TEMPOS[id][0]
		var contato: float = Manobra.TEMPOS[id][1]
		var u := contato * 0.6 / dur
		var armado := Manobra.corpo(id, u, preload("res://src/anim/AkumaPoses.gd").NEUTRO)
		var fim := Manobra.corpo(id, 1.0, preload("res://src/anim/AkumaPoses.gd").NEUTRO)
		_v(armado.size() == 13 and fim.size() == 13, id + ": 13 papéis")
	for id in Manobra.COM_MACA:
		var dur: float = Manobra.TEMPOS[id][0]
		var menor := 9.0
		for i in 61:
			var d := Manobra.maca(id, dur * i / 60.0)
			var r := Manobra.rumo(Vector3.FORWARD, d.yaw, d.pitch)
			var mao: Vector3 = d.mao
			# hand ~1,45 m do chão no ombro; ponta = mão + 2 m de haste
			var ponta_y := 1.45 + mao.y + r.y * 2.0
			menor = minf(menor, ponta_y)
		_v(menor > -0.1, "%s: a ponta nunca fica abaixo do chão (mín %.2f m)" % [id, menor])
	# jogo
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_seiryu_manobra.json")
	root.get_node("GameFlow").start_story()
	for i in 1200:
		await physics_frame
		if current_scene != null and current_scene.has_method("jogador_local") and current_scene.jogador_local() != null:
			break
	jogador = current_scene.jogador_local()
	jogador.set_meta("damage_immune", true)
	jogador.capacidades.can_use_fruit = true
	jogador.global_position = Vector3(0, 2, -24)
	await _q(70)
	var origem: Vector3 = jogador.global_position
	modo.equipar_fruta(jogador, "uo_uo_seiryu")
	await _q(40)
	var c = jogador.get_node_or_null("FrutaMinePiece")
	var k = c.akuma.kanabo_seiryu
	var peito: Node3D = jogador._proc_anim._n["Chest"]
	_v(is_instance_valid(k.arma) and k.arma.visible, "kanabo visível ao equipar")
	_v(_costas(k.arma, peito, k.COSTAS_POMO), "equipado: nas costas (pomo no peito, haste subindo à esquerda)")
	for tecla in ["Z", "X", "C", "V", "B", "N"]:
		var tentativas := 0
		while not await _tecla(tecla, origem, modo) and tentativas < 3:
			tentativas += 1
			print("MANOBRA INFO ", tecla, ": o jogo soltou a fruta no meio, repetindo (", tentativas, ")")
	print("test_seiryu_manobra: %d verificações, %d falhas" % [verificacoes, falhas])
	quit(1 if falhas > 0 else 0)

## Roda uma tecla. Devolve false se o jogo soltou a fruta no meio (cenário de teste): aí o chamador repete.
func _tecla(tecla: String, origem: Vector3, modo: Variant) -> bool:
	var c
	var k
	var peito: Node3D
	jogador.global_position = origem
	jogador.velocity = Vector3.ZERO
	await _q(4)
	modo.equipar_fruta(jogador, "")                    # cada golpe parte de um equipamento novo: neste cenário o jogo solta a fruta depois de alguns segundos
	await _q(5)
	modo.equipar_fruta(jogador, "uo_uo_seiryu")
	await _q(40)
	c = jogador.get_node_or_null("FrutaMinePiece")
	k = c.akuma.kanabo_seiryu
	peito = jogador._proc_anim._n["Chest"]
	c._recargas.clear()
	jogador.energy = 1000
	jogador.max_energy = 1000
	_v(c.akuma.iniciar(tecla), tecla + " iniciou")
	if tecla != "V" and tecla != "N":
		c.akuma.soltar(tecla)
	await _q(int({"Z": 20, "X": 32, "C": 40, "V": 55, "B": 55, "N": 90}[tecla]))
	if tecla == "N":
		c.akuma.soltar(tecla)
		await _q(10)
	if not is_instance_valid(k):
		print("MANOBRA INFO ", tecla, ": akuma liberada durante o golpe; fruta=", jogador.current_fruit_id, " pose=", jogador.get_meta("custom_pose", ""))
		return false
	var arma: Node3D = k.arma
	if tecla in ["Z", "X", "B", "N"]:
		var ponta: Vector3 = -arma.global_basis.z.normalized()
		_v(k.mix > 0.95, tecla + ": sacou o kanabo (mix %.2f)" % k.mix)
		_v(arma.global_position.distance_to(jogador._rig.item_handle.global_position) < 0.30, tecla + ": a mão direita fica no cabo (%.2f m)" % arma.global_position.distance_to(jogador._rig.item_handle.global_position))
		var pe: Vector3 = arma.global_position
		var d_esq: float = Geometry3D.get_closest_point_to_segment(jogador._rig.item_handle_l.global_position, pe, pe + ponta * 2.0).distance_to(jogador._rig.item_handle_l.global_position)
		_v(d_esq < 0.12, tecla + ": a mão esquerda segura o cabo (a %.2f m do eixo)" % d_esq)
		var haste_y: float = arma.global_position.y + ponta.y * 2.0
		_v(haste_y > jogador.global_position.y - 1.0, tecla + ": a ponta não atravessa o chão")
	else:
		_v(k.mix < 0.05 and _costas(arma, peito, k.COSTAS_POMO), tecla + ": não usa o kanabo, ele fica nas costas")
	c.akuma.cancelar()
	await _q(int({"Z": 70, "X": 70, "C": 90, "V": 150, "B": 130, "N": 100}[tecla]))      # a pose só sai quando o tempo dela acaba
	if not is_instance_valid(k):
		return false
	_v(k.mix < 0.01 and _costas(k.arma, peito, k.COSTAS_POMO), tecla + ": o kanabo volta às costas")
	return true
