extends SceneTree
## Personagens selvagens (17/12/2026): nascem no mapa, comportam-se, são capturáveis com a bola e viram companheiros com classe própria.
var ok_n := 0
var falhas := 0

func ok(c: bool, m: String) -> void:
	if c: ok_n += 1
	else:
		falhas += 1
		print("  ❌ " + m)

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func rodar() -> void:
	var C: GDScript = load("res://src/historia/tripulantes/companheiros.gd")
	load("res://src/historia/captura/probabilidade_de_captura.gd").set("sorteio_fixo", 0.0)
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://test_selvagens.json")
	DirAccess.remove_absolute("user://test_selvagens.json")
	root.get_node("GameFlow").start_story()
	await quadros(900)
	var cena: Node = current_scene
	var dir: Node = cena.get_node_or_null("PersonagensSelvagens")
	ok(dir != null and dir._casas.size() == 6, "os 6 têm lugar no mapa (%d)" % (dir._casas.size() if dir != null else -1))
	var rec: Node = cena.get_node("Recrutamento")
	var j: Node3D = cena.jogador_local()
	for id: String in dir._casas:
		var casa: Vector3 = dir._casas[id]
		j.global_position = casa + Vector3(0, 30, 40)
		j.velocity = Vector3.ZERO
		var s: Node3D = null
		for i in 1200:
			await physics_frame
			j.global_position = casa + Vector3(0, 30, 40)
			var v: Variant = dir.vivos.get(id)
			if is_instance_valid(v):
				s = v
				break
		ok(s != null, id + " nasce perto do jogador (casa %s)" % str(casa))
		if s == null:
			continue
		ok(s._anim != null and s._anim.has_animation("idle"), id + " tem os clipes")
		s.health = s.max_health * 0.05
		var t: Dictionary = rec.sortear_arremesso(s, 2.0)
		ok(int(t.resultado) == 0, id + " pode ser capturado (%s)" % str(t.resultado))
		ok(int(rec.capturar(s, false)) == 0, id + " capturado")
		await quadros(5)
		ok(dir.capturado(id), id + " não nasce de novo")
	var prog = cena.progressao
	var classes := {}
	for m in prog.sistemas["sobrevivencia"]["membros"]:
		classes[C.dados(prog, m).classe] = true
	for c in ["zoro", "nami", "helmeppo", "dadan", "rika"]:
		ok(classes.has(c), "companheiro com a classe " + c)
	await quadros(400)
	var sis: Node = get_first_node_in_group("sobrevivencia_historia")
	ok(sis.corpos.size() >= 3, "os que seguem têm corpo no mundo (%d)" % sis.corpos.size())
	for id in sis.corpos:
		if not is_instance_valid(sis.corpos[id]): continue
		var visual = sis.corpos[id].get("visual")
		ok(visual != null and visual._clipes != null, str(C.dados(prog, id).classe) + ": corpo animado")
	print("SELVAGENS ok=%d falhas=%d" % [ok_n, falhas])
	quit(1 if falhas else 0)
