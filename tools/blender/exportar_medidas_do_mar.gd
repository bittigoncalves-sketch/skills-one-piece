extends SceneTree
## Grava `remaster/mar/medidas.json`: como o jogo põe cada navio na água e amostras da onda, para `tools/blender/mar_do_jogo.py`.
##   godot --headless --path . -s tools/blender/exportar_medidas_do_mar.gd
const NAVIOS := ["navio_base", "navio_going_merry", "navio_creme", "galeao_pirata", "galeao_naval"]

func _init() -> void:
	var bib = load("res://src/world/biblioteca_modelos.gd").padrao()
	var perfil = load("res://src/historia/navios/perfil_barco.gd")
	var saida := {"navios": [], "amostras": []}
	for id in NAVIOS:
		var p: Dictionary = perfil.criar(bib, id, bib.tamanho_padrao(id))
		var e: Vector3 = p["escala"]
		var o: Vector3 = p["origem_arquivo"]
		saida["navios"].append({"id": id, "nome": bib.info(id)["nome"], "yaw": p["yaw_modelo"], "escala": [e.x, e.y, e.z], "origem": [o.x, o.y, o.z]})
	var oceano = load("res://src/world/oceano_historia.gd").new()
	oceano.nivel = 0.0
	# Uma ilha de 60×40 m girada, para conferir também o raso e a arrebentação.
	oceano.terras = [{"posicao": Vector3(0, 0, 0), "tamanho": Vector3(60, 2, 40), "rotacao_graus": Vector3(0, 25, 0)}] as Array[Dictionary]
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 200:
		var x := rng.randf_range(-120.0, 120.0)
		var z := rng.randf_range(-120.0, 120.0)
		var t := rng.randf_range(0.0, 20.0)
		oceano._tempo_simulado = t
		saida["amostras"].append([x, z, t, oceano.superficie_em(x, z)])
	var f := FileAccess.open("res://remaster/mar/medidas.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(saida, " "))
	oceano.free()
	print("medidas gravadas: ", saida["navios"].size(), " navios")
	quit()
