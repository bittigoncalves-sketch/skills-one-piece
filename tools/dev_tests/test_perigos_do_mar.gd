extends SceneTree
## Piratas com canhão, tsunami e furacão (17/12/2026) contra um barco da frota no mar.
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
	for i in n: await physics_frame

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://test_perigos.json")
	DirAccess.remove_absolute("user://test_perigos.json")
	root.get_node("GameFlow").start_story()
	await quadros(900)
	var cena: Node = current_scene
	var perigos: Node = cena.get_node("Mar/Perigos")
	var prog = cena.progressao
	var nav = cena.get_node("PoraoDoNavio").navegacao
	prog.barcos["galeao_pirata"] = {"nome": "teste"}
	nav.lancar("galeao_pirata")
	await quadros(30)
	var barco: Node3D = nav.barco_do_jogador("galeao_pirata")
	ok(barco != null, "tem barco")
	var cheio := float(barco.max_health)
	var navio: Node3D = perigos.surgir("pirata", barco)
	ok(navio.is_in_group("enemy") and navio.find_children("*", "MeshInstance3D", true, false).size() > 0, "navio pirata com casco visível e atacável")
	var d0 := navio.global_position.distance_to(barco.global_position)
	await quadros(1500)
	ok(navio.global_position.distance_to(barco.global_position) < d0, "o pirata se aproxima (%.0f → %.0f m)" % [d0, navio.global_position.distance_to(barco.global_position)])
	ok(float(barco.health) < cheio, "as balas de canhão ferem o casco (%.0f/%.0f)" % [barco.health, cheio])
	var ouro: int = prog.ouro
	navio.take_damage(10000.0)
	ok(prog.ouro == ouro + 120, "afundar o pirata paga")
	await quadros(300)
	ok(not is_instance_valid(navio), "o pirata some")
	# tsunami: de proa e de lado
	for caso in [["proa", 0.0, 0.05], ["lado", PI * 0.5, 0.30]]:
		barco.health = cheio
		var onda: Node3D = perigos.surgir("tsunami", barco)
		barco.global_rotation.y = atan2(-onda.rumo.x, -onda.rumo.z) + float(caso[1])
		await quadros(600)
		var perdeu := (cheio - float(barco.health)) / cheio
		ok(absf(perdeu - float(caso[2])) < 0.02, "tsunami de %s tira %.0f%% (tirou %.1f%%)" % [caso[0], float(caso[2]) * 100, perdeu * 100])
		if is_instance_valid(onda): onda.free()
	barco.health = cheio
	var f: Node3D = perigos.surgir("furacao", barco)
	f.global_position = barco.global_position + Vector3(15, 0, 0)
	var antes := barco.global_position.distance_to(f.global_position)
	await quadros(200)
	ok(float(barco.health) < cheio and barco.global_position.distance_to(f.global_position) < antes, "o furacão puxa e desgasta")
	f.free()
	barco.health = 1.0
	perigos.surgir("pirata", barco)
	perigos.ferir(0.5)
	await quadros(500)
	ok(not prog.barcos.has("galeao_pirata"), "o casco zerado afunda e o navio se perde")
	ok(not is_instance_valid(perigos.perigo), "o perigo acaba junto")
	print("PERIGOS ok=%d falhas=%d" % [ok_n, falhas])
	quit(1 if falhas else 0)
