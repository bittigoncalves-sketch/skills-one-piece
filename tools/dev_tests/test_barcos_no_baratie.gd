extends SceneTree
## 23/12/2026 (dono: "navios do jogador não spawnam na área" do Baratie): cada barco da frota acha vaga no cais do Baratie, e nenhum tufo de grama nasce ali.
##   tools/dev_tests/testar.sh test_barcos_no_baratie
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
var falhas := 0


func _init() -> void:
	_rodar.call_deferred()


func ok(msg: String, c: bool) -> void:
	falhas += int(not c)
	print(("  ok    " if c else "  FALHA ") + msg)


## Diagnóstico: por que cada anel recusa (água, fundo ou volume) e em quem o raio bate.
func _diagnostico(b: CharacterBody3D, origem: Vector3) -> void:
	var esp := (current_scene as Node3D).get_world_3d().direct_space_state if current_scene is Node3D else root.get_world_3d().direct_space_state
	var casco: Vector3 = b.get("tamanho_casco")
	var calado := float((b.get("perfil") as Dictionary).get("calado", 0.5))
	print("  casco ", casco, " calado ", calado)
	for r: float in [20.0, 40.0, 60.0, 80.0, 90.0]:
		var conta := {}
		for i in 30:
			var a := deg_to_rad(i * 12.0)
			var p := origem + Vector3(cos(a), 0, sin(a)) * r
			var n := AguaDoMundo.nivel_em(p.x, p.z)
			var chave := "agua"
			if is_nan(n):
				chave = "sem_agua"
			else:
				var raio := PhysicsRayQueryParameters3D.create(Vector3(p.x, n + 0.5, p.z), Vector3(p.x, n - calado - 0.6, p.z), 1)
				var bate := esp.intersect_ray(raio)
				if not bate.is_empty():
					chave = "raio:%s y=%.1f" % [(bate["collider"] as Node).get_path().get_concatenated_names().right(60), bate["position"].y]
			conta[chave] = int(conta.get(chave, 0)) + 1
		print("  r=", r, " ", conta)


func _rodar() -> void:
	var arq := "user://test_barcos_no_baratie.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arq)
	var pe := ProgressaoDoPersonagem.carregar(arq)
	pe.corpo = "masculino"
	pe.salvar(arq)
	root.get_node("GameFlow").start_story()
	for i in 3000:
		await create_timer(0.05).timeout
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.has_method("ir_a_ilha") and current_scene.get("_hud") != null:
			break
	var cena := current_scene
	cena.get("progressao").desbloqueios["ilha_sexta"] = true
	cena.call("ir_a_ilha", Ilhas.SETIMA)
	await create_timer(14.0).timeout
	var j: Node3D = get_first_node_in_group("player")
	ok("o jogador fica no convés (y %.2f)" % j.global_position.y, j.global_position.y > 2.0)
	var cmd = cena.get("_navegacao")
	var v: Node3D = cmd.vendedor()
	ok("há vendedor de barcos perto (%s)" % (v.global_position if v else "nenhum"), v != null and v.global_position.distance_to(Vector3(5000, 2, -1050)) < 120.0)
	var amostra: CharacterBody3D = load("res://src/historia/navios/barco.gd").new()
	var bib = cmd.get("_bib")
	if amostra.configurar(bib, "boat", bib.tamanho_padrao("boat")):
		_diagnostico(amostra, v.global_position)
	amostra.free()
	for id: String in ["boat", "small_ship", "ship", "mpe_ship_going_merry"]:
		var erro: String = cmd.lancar(id)
		var b: Node3D = cmd.barco_do_jogador(id)
		ok("%s atraca (%s) %s" % [id, erro, b.global_position.snapped(Vector3.ONE * 0.1) if b else ""], erro == "" and b != null)
		await physics_frame
	var tufos := 0
	for g: MultiMeshInstance3D in root.find_children("Grama*", "MultiMeshInstance3D", true, false):
		if g.global_position.distance_to(Vector3(5000, 0, -1050)) < 170.0 and g.multimesh != null:
			tufos += g.multimesh.instance_count
	ok("nenhum tufo de grama no Baratie (%d)" % tufos, tufos == 0)
	print("BARCOS_NO_BARATIE falhas ", falhas)
	quit(falhas)
