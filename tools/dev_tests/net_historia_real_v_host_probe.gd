extends SceneTree
## SONDA DO CO-OP COM O MAPA REAL (30/11/2026) — HOST: o V (Ground Secco) da Suna pedido pelo convidado converte blocos REAIS do mundo em AREIA.
##   SOP_REAL=1 SOP_TECLA=V godot --headless --path . --script tools/dev_tests/net_historia_suna_client_probe.gd     (depois do host, ~2 min de carga)
## Conta, na vizinhança de 14 m do convidado, quantas células não vazias viram areia (máximo visto: a areia volta depois de um tempo).
var falhas := 0

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1

func _init() -> void:
	rodar.call_deferred()

func areia_em_volta(centro: Vector3) -> Array:
	var c0: Vector3i = load("res://src/voxel/grade_voxel.gd").celula_em(centro)
	var areia := 0
	var solidos := 0
	for g in current_scene.get_tree().get_nodes_in_group(&"grade_voxel"):
		for x in range(c0.x - 16, c0.x + 17):
			for z in range(c0.z - 16, c0.z + 17):
				for y in range(c0.y - 6, c0.y + 3):
					var v: int = g.obter(Vector3i(x, y, z))
					if v == 4:
						areia += 1
					elif v != 0:
						solidos += 1
	return [areia, solidos]

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://coop_host.json")
	root.get_node("GameFlow").create_room_historia()
	var jogadores: Node = null
	var convidado := ""
	for i in 60000:
		await physics_frame
		jogadores = current_scene.get_node_or_null("Players") if current_scene != null else null
		if jogadores != null and jogadores.get_child_count() >= 2:
			for n in jogadores.get_children():
				if n.name != &"1":
					convidado = str(n.name)
			if convidado != "":
				break
	ok(convidado != "", "HOST(real): o convidado entrou e nasceu (id %s)" % convidado)
	var pc = jogadores.get_node_or_null(convidado)
	var grades := current_scene.get_tree().get_nodes_in_group(&"grade_voxel").size()
	for i in 300:
		await physics_frame
	var antes := areia_em_volta((pc as Node3D).global_position)
	print("HOST(real): grades no mundo=%d, em volta do convidado: areia=%d sólidos=%d" % [grades, antes[0], antes[1]])
	var maximo: int = antes[0]
	for i in 1500:
		await physics_frame
		if i % 20 == 0 and is_instance_valid(pc):
			maximo = maxi(maximo, int(areia_em_volta((pc as Node3D).global_position)[0]))
	print("HOST(real): areia máxima vista = %d (antes %d)" % [maximo, antes[0]])
	ok(int(antes[1]) > 0, "HOST(real): há blocos sólidos em volta do convidado no mapa real (%d)" % int(antes[1]))
	ok(maximo > int(antes[0]), "HOST(real): o V do convidado converteu blocos REAIS em areia (%d → %d)" % [antes[0], maximo])
	print("net_historia_real_v_host_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
