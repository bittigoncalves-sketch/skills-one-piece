extends "res://tools/dev_tests/test_golpes_proprios.gd"
## TODO GOLPE MEXE O CORPO (13/12, pedido do dono): equipa cada fruta, aperta cada tecla PELO TECLADO e mede o quanto cabeça, tronco,
## braços e pernas se afastam da pose parada. Abaixo do limite = golpe sem animação.
##   godot --headless --path . --script tools/dev_tests/test_animacao_todas_frutas.gd      (SOP_FRUTAS="a,b" só essas)
const JUNTAS := ["Neck", "Chest", "UpperArm_R", "UpperArm_L", "Thigh_R", "Thigh_L"]
const MINIMO := 18.0                                            # graus; o parado oscila poucos graus (medido no começo)
const TECLAS := {"Z": KEY_Z, "X": KEY_X, "C": KEY_C, "V": KEY_V, "B": KEY_B, "N": KEY_N}


func pose_atual() -> Array:
	var raiz := jogador.get("_char_model") as Node3D
	return JUNTAS.map(func(n: String) -> Quaternion:
		var j := raiz.find_child(n, true, false) as Node3D
		return j.basis.orthonormalized().get_rotation_quaternion() if j != null else Quaternion.IDENTITY)


func desvio(de: Array) -> float:
	var agora := pose_atual()
	var maior := 0.0
	for i in de.size():
		maior = maxf(maior, rad_to_deg((de[i] as Quaternion).angle_to(agora[i])))
	return maior


func tecla(t: String, apertou: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = TECLAS[t]
	e.physical_keycode = TECLAS[t]
	e.pressed = apertou
	Input.parse_input_event(e)


## Maior desvio nos `seg` s seguintes.
func medir(de: Array, seg: float) -> float:
	var maior := 0.0
	for i in int(seg * Engine.physics_ticks_per_second):
		await quadros(1)
		maior = maxf(maior, desvio(de))
	return maior


func controlador_da_fruta() -> Node:
	for n in jogador.get_children():
		if n.has_method("mapa_de_teclas") and not n.is_queued_for_deletion() and not (n.call("mapa_de_teclas") as Dictionary).is_empty():
			return n
	return null


func rodar() -> void:
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://animacao_frutas.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true)
	var avancos = McEntidade.de(jogador).conquistas_do_jogador()
	for def in McConquistas.definicoes().values():
		if def != null:
			for criterio in def.criterios:
				avancos.award(def, criterio)
	jogador.set_meta("damage_immune", true)
	jogador.global_position = Vector3(0.0, 1.6, -24.0)
	await quadros(90)
	base = jogador.global_position
	var parado := await medir(pose_atual(), 3.0)
	print("ruído do personagem parado: %.1f graus" % parado)
	var catalogo: GDScript = load("res://src/combat/frutas_mine_piece/catalogo.gd")
	var so := OS.get_environment("SOP_FRUTAS")
	var sem := []
	var frutas: Array = []
	for lista: Array in [(load("res://src/combat/frutas_do_mod/frutas_do_mod.gd") as GDScript).get_script_constant_map().FRUTAS,
			catalogo.call("ids"), modo.get_script_constant_map().PERFIS_DE_FRUTA.keys()]:
		for f: String in lista:
			if not frutas.has(f):
				frutas.append(f)
	print("frutas a auditar: %d" % frutas.size())
	for f: String in frutas:
		if so != "" and not (f in so.split(",")):
			continue
		await equipar(f)
		var ctrl := controlador_da_fruta()
		if ctrl == null:
			print("SEMCTRL %s" % f)
			continue
		for t: String in (ctrl.call("mapa_de_teclas") as Dictionary):
			if not TECLAS.has(t):
				continue
			jogador.global_position = base
			jogador.velocity = Vector3.ZERO
			for i in 300:
				await quadros(1)
				if jogador.is_on_floor() and jogador.corpo_livre_para_golpe() and str(jogador.get_meta("custom_pose", "")) == "":
					break
			await quadros(20)
			if ctrl.get("_recargas") != null:
				ctrl.get("_recargas").clear()
			jogador.energy = 3000.0
			var antes := pose_atual()
			var energia: float = jogador.energy
			tecla(t, true)
			var a := await medir(antes, 0.25)
			tecla(t, false)
			a = maxf(a, await medir(antes, 1.2))
			var usou: bool = jogador.energy < energia - 0.5
			total += 1
			var estado := "ok" if a >= MINIMO else "SEM"
			if a < MINIMO:
				falhas += 1
				sem.append("%s:%s" % [f, t])
			print("ANIM %s %s %s desvio=%.0f usou=%s" % [estado, f, t, a, usou])
			await quadros(60)
	print("sem animação: %s" % ", ".join(sem))
	print("test_animacao_todas_frutas: %d teclas, %d sem animação" % [total, falhas])
	quit(1 if falhas > 0 else 0)
