extends SceneTree
## CUSTO DE CPU do OCEAN MAN (V e G; `SOP_TECLAS` muda) no Modo História, com 8 piratas na área (22/12/2026). Rodar com `--fixed-fps 60`:
## o tempo entre dois `process_frame` é a CPU do quadro inteiro. Base = a MESMA cena parada, medida antes de cada técnica. GPU não é medida.
var alvos: Array[Node3D] = []


func _init() -> void:
	rodar.call_deferred()


func rodar() -> void:
	seed(12345)
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://dr_custo_ocean.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://dr_custo_ocean.json"))
	root.get_node("GameFlow").start_story()
	var j: Node3D = null
	for i in 3000:
		await process_frame
		j = get_first_node_in_group("player")
		if j != null and i > 200:
			break
	j.set_meta("damage_immune", true)
	var prog = current_scene.progressao          # pelo progresso: o jogo reaplica a fruta dele a cada mudança e trocaria a equipada à mão
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.fruta = "ocean_man"
	prog.fruta_ativa = true
	prog.item_ativo = "fruta"
	prog.mudou.emit()
	for i in 120:
		await process_frame
	for i in 8:
		var p := PersonagemMinePiece.new()
		p.set_meta("semente_da_variante", i * 7919)
		p.montar(DadosEastBlue.ficha_do_modelo("mp_pirate_pirate1").duplicate(true), "mp_pirate_pirate1")
		p.capanga = false
		current_scene.add_child(p)
		p.cerebro.set_physics_process(false)
		p.max_health = 1.0e6
		alvos.append(p)
	var teclas := OS.get_environment("SOP_TECLAS") if OS.get_environment("SOP_TECLAS") != "" else "V,G"
	for t: String in teclas.split(","):
		for vez in 6:
			_arrumar(j)
			for i in 60:
				await process_frame
			var parado := await medir(180)
			j._vida.energia_max = 4000.0
			j._vida.energia = 4000.0
			var ctrl = j.get_node("FrutaMinePiece")
			ctrl._recargas.clear()
			_arrumar(j)
			await process_frame
			var a := Time.get_ticks_usec()
			ctrl._pedir("tecla_" + t.to_lower(), true)
			var disparo := (Time.get_ticks_usec() - a) / 1000.0
			var saiu := not get_nodes_in_group("golpe_de_akuma").is_empty()
			var em_cena := await medir(int({"V": 4.8, "G": 5.65}.get(t, 3.5) * 60.0), disparo)
			ctrl._pedir("tecla_" + t.to_lower(), false)
			print("OCEAN %s vez=%d saiu=%s disparo=%.2f ms | parado mediana=%.2f p99=%.2f pior=%.2f | em cena mediana=%.2f p99=%.2f pior=%.2f no quadro %d | sem o disparo pior=%.2f no quadro %d" % [t, vez + 1, saiu, disparo,
				parado.mediana, parado.p99, parado.pior, em_cena.mediana, em_cena.p99, em_cena.pior, em_cena.qual, em_cena.pior2, em_cena.qual2])
			for i in 120:
				await process_frame
	partes(j)
	quit()


func _arrumar(j: Node3D) -> void:
	j.global_position = Vector3(0, 1.0, 0)
	j.set("_yaw", 0.0)
	for i in alvos.size():
		alvos[i].global_position = Vector3(-2.1 + (i % 4) * 1.4, 0.05, -3.2 - (i / 4) * 1.4)
		alvos[i].velocity = Vector3.ZERO
		alvos[i].health = 1.0e6


## `soma_no_1`: o disparo roda dentro do primeiro quadro e entra nele.
func medir(n: int, soma_no_1 := 0.0) -> Dictionary:
	var t: Array[float] = []
	var antes := Time.get_ticks_usec()
	for i in n:
		await process_frame
		var agora := Time.get_ticks_usec()
		t.append((agora - antes) / 1000.0 + (soma_no_1 if i == 0 else 0.0))
		antes = agora
	var d := {"pior": 0.0, "qual": 0, "pior2": 0.0, "qual2": 0}
	for i in t.size():
		if t[i] > d.pior:
			d.pior = t[i]
			d.qual = i
		if i > 0 and t[i] > d.pior2:
			d.pior2 = t[i]
			d.qual2 = i
	t.sort()
	d["mediana"] = t[t.size() / 2]
	d["p99"] = t[int(t.size() * 0.99)]
	return d


func partes(j: Node3D) -> void:
	var Palco: GDScript = load("res://src/combat/akumas/ocean_man/palco.gd")
	var criar: Array[int] = []
	var passo: Array[int] = []
	for i in 20:
		var a := Time.get_ticks_usec()
		var p = Palco.criar(j)
		criar.append(Time.get_ticks_usec() - a)
		p.tocar("V_Dominio_dos_Sete_Mares")
		p.k = 1.2
		for k in 20:
			a = Time.get_ticks_usec()
			p.passo(1.0 / 60.0)
			passo.append(Time.get_ticks_usec() - a)
		p.free()
	criar.sort()
	passo.sort()
	print("PARTE Palco.criar mediana=%.2f pior=%.2f ms (20x)" % [criar[10] / 1000.0, criar[-1] / 1000.0])
	print("PARTE Palco.passo (clipe V) mediana=%.3f pior=%.3f ms (400x)" % [passo[200] / 1000.0, passo[-1] / 1000.0])
