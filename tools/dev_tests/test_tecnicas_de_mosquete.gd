extends SceneTree
## Z/X/C/V do mosquete: munição, energia, dano, atravessar, leque, investida e explosão.
##   godot --headless --path . --fixed-fps 60 -s tools/dev_tests/test_tecnicas_de_mosquete.gd
const PROGRESSO := "user://test_mosquete_tec.json"
var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(c: bool, m: String) -> void:
	print(("  ✅ " if c else "  ❌ ") + m)
	falhas += 0 if c else 1

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", PROGRESSO)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	var per = load("res://src/historia/progressao.gd").carregar(PROGRESSO)
	per.corpo = "masculino"
	per.salvar(PROGRESSO)
	root.get_node("GameFlow").start_story()
	await quadros(120)
	var j: Node3D = get_first_node_in_group("player")
	var inv = current_scene.progressao.inventario
	var arma := j.get_node("MosqueteDoJogador")
	var tec: TecnicasDeMosquete = arma.tecnicas
	var Pilhas = load("res://src/inventario/inventario_minecraft.gd")
	var sel: int = inv.indice_na_mao() if inv.has_method("indice_na_mao") else Pilhas.HOTBAR_INI + inv.selecionado
	ok(not tec.usar("Z"), "sem o mosquete na mão, nada")
	inv.slots[sel] = Pilhas.nova("arsenal:mosquete", 1)
	j.set("_yaw", 0.0)
	j.set("_pitch", 0.0)
	await quadros(30)
	var fonte := GDScript.new()
	fonte.source_code = "extends StaticBody3D\nvar health := 100000.0\nfunc take_damage(a, _o = null, _k = null, _h = null, _x = null):\n\thealth -= a\n"
	fonte.reload()
	var mira: Vector3 = j._aim_target_point()
	var frente := Vector3(mira.x - j.global_position.x, 0, mira.z - j.global_position.z).normalized()
	var base: Vector3 = j.global_position
	var bonecos: Array = []
	for i in 3:
		var b := StaticBody3D.new()
		b.set_script(fonte)
		b.add_to_group("enemy")
		var forma := CollisionShape3D.new()
		var caixa := BoxShape3D.new()
		caixa.size = Vector3(1.0, 3.0, 0.6)
		forma.shape = caixa
		b.add_child(forma)
		current_scene.add_child(b)
		b.global_position = base + frente * (6.0 + i * 2.0) + Vector3(0, 1.2, 0)
		bonecos.append(b)
	var dano := func() -> Array:
		return bonecos.map(func(b): return roundi(100000.0 - b.health))
	var zerar := func() -> void:
		for b in bonecos: b.health = 100000.0
		j.global_position = base
		j.energy = j.max_energy
		for s in tec.recarga: tec.recarga[s] = 0.0
		j.set("_yaw", 0.0)

	ok(not tec.usar("Z"), "sem pólvora e bala o Z não sai")
	inv.inserir(Pilhas.nova("arsenal:polvora", 40))
	inv.inserir(Pilhas.nova("arsenal:bala", 40))
	await quadros(5)

	arma.atirar()
	await quadros(60)
	var d: Array = dano.call()
	ok(d[0] > 0 and d[1] == 0, "tiro comum para no primeiro alvo %s" % str(d))
	await quadros(200)

	zerar.call()
	var p0: int = inv.contar("arsenal:polvora")
	var e0: float = j.energy
	ok(tec.usar("Z") and not tec.usar("X"), "Z sai e trava as outras enquanto dura")
	await quadros(60)
	d = dano.call()
	ok(d[0] > 0 and d[1] > 0 and d[2] > 0, "Z atravessa os três %s" % str(d))
	ok(inv.contar("arsenal:polvora") == p0 - 1 and j.energy < e0, "Z cobra 1 de munição e energia")
	ok(not tec.usar("Z"), "Z em recarga")

	zerar.call()
	p0 = inv.contar("arsenal:polvora")
	ok(tec.usar("X"), "X sai")
	await quadros(70)
	var lado := (j.global_position - base).dot(frente.cross(Vector3.UP))
	ok(absf(lado) > 2.5, "X esquiva de lado (%.1f m)" % lado)
	ok(inv.contar("arsenal:polvora") == p0 - 3, "X gasta 3 de munição")

	zerar.call()
	p0 = inv.contar("arsenal:polvora")
	bonecos[0].global_position = base + frente * 7.0 + Vector3(0, 1.2, 0)
	ok(tec.usar("C"), "C sai")
	await quadros(90)
	d = dano.call()
	ok(d[0] >= 80, "C: estocada e coronhada acertam %s" % str(d))
	ok((j.global_position - base).dot(frente) > 3.0, "C avança (%.1f m)" % (j.global_position - base).dot(frente))
	ok(inv.contar("arsenal:polvora") == p0, "C não gasta munição")

	zerar.call()
	ok(tec.usar("V"), "V sai")
	await quadros(30)
	ok(dano.call() == [0, 0, 0], "V carrega antes de disparar")
	await quadros(90)
	d = dano.call()
	ok(d == [130, 130, 130], "V explode UMA vez e pega o grupo %s" % str(d))

	print("\n%s" % ("TUDO CERTO" if falhas == 0 else "%d FALHA(S)" % falhas))
	quit(1 if falhas else 0)
