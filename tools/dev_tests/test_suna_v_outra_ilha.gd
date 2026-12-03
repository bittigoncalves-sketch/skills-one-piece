extends SceneTree
## V da Suna em OUTRA ilha do mapa real (30/11/2026): `SunaAcerto.grade(arvore, perto)` escolhe a grade que tem o bloco; antes pegava sempre a 1ª das 11.
## godot --headless --path . --script tools/dev_tests/test_suna_v_outra_ilha.gd   (~2 min: carrega a história de verdade)
var falhas := 0

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1

func _init() -> void:
	rodar.call_deferred()

func areia_em_volta(centro: Vector3) -> int:
	var c0: Vector3i = load("res://src/voxel/grade_voxel.gd").celula_em(centro)
	var areia := 0
	for g in current_scene.get_tree().get_nodes_in_group(&"grade_voxel"):
		for x in range(c0.x - 16, c0.x + 17):
			for z in range(c0.z - 16, c0.z + 17):
				for y in range(c0.y - 6, c0.y + 3):
					if g.obter(Vector3i(x, y, z)) == 4:
						areia += 1
	return areia

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://teste_v_ilha.json")
	await physics_frame
	change_scene_to_file("res://src/historia/ModoHistoria.tscn")
	var j = null
	for i in 60000:
		await physics_frame
		if current_scene != null and current_scene.has_method("jogador_local"):
			j = current_scene.jogador_local()
			if j != null and current_scene.get("_ilhas") != null:
				break
	ok(j != null, "o jogador da história nasceu")
	var caixas: Dictionary = current_scene._ilhas.caixas
	print("ilhas: ", caixas.keys())
	var alvo := ""
	for k in caixas.keys():
		if str(k) != "ilha_inicial" and str(k).contains("vila"):
			alvo = str(k)
			break
	if alvo == "":
		for k in caixas.keys():
			if str(k) != "ilha_inicial":
				alvo = str(k)
				break
	print("ilha de teste: ", alvo)
	current_scene.ir_a_ilha(alvo)
	for i in 600:
		await physics_frame
	var antes := areia_em_volta(j.global_position)
	current_scene.get_script().get("equipar_fruta")
	current_scene.equipar_fruta(j, "suna_suna")
	for i in 120:
		await physics_frame
	var ctrl = j.get_node_or_null("FrutaMinePiece")
	ok(ctrl != null and ctrl.suna_nova != null, "a Suna nova está no jogador")
	var gs := get_nodes_in_group(&"grade_voxel")
	print("grades=", gs.size(), " jogador em ", j.global_position)
	ctrl._pedir("tecla_v", true)
	for i in 70:
		await physics_frame
	ctrl._pedir("tecla_v", false)
	var maximo := antes
	for i in 600:
		await physics_frame
		if i % 15 == 0:
			maximo = maxi(maximo, areia_em_volta(j.global_position))
	print("areia: antes %d, máximo %d" % [antes, maximo])
	ok(maximo > antes, "o V converteu blocos da ilha %s em areia (%d → %d)" % [alvo, antes, maximo])
	print("test_suna_v_outra_ilha: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
