extends SceneTree
## Há um chef com facho em cada vila do mapa (18/12/2026).
const PROGRESSO := "user://test_chefs.json"
var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(sim: bool, msg: String) -> void:
	print(("OK " if sim else "FALHA ") + msg)
	falhas += 0 if sim else 1

func _rodar() -> void:
	await process_frame
	var M = load("res://src/world/mapa_arquivo.gd")
	var I = load("res://src/historia/ilhas/ilhas.gd")
	var mapa: Dictionary = M.carregar("res://mapas/historia/baseplate.json")["mapa"]
	var C: GDScript = load("res://src/historia/npcs/npcs_do_cais.gd")
	var pontos: Array = C.pontos_das_vilas(mapa)
	var caixas: Dictionary = I.caixas(mapa)
	var por := {}
	for d in pontos:
		var id: String = I.ilha_em(caixas, d["pos"], 0.0)
		por[id] = int(por.get(id, 0)) + 1
	print("chefs de vila por ilha: ", por)
	ok(pontos.size() >= 8 and por.has("ilha_inicial") and por.has("ilha_loguetown"), "%d vilas com chef" % pontos.size())
	# ilha a ilha, como o streaming liga: toda ilha com cais ou vila tem ao menos um chef
	var sem: Array = []
	var com := 0
	for id in caixas:
		var sub := {"pecas": mapa["pecas"].filter(func(p: Dictionary) -> bool: return p.has("posicao") and I.ilha_em(caixas, p["posicao"], 40.0) == id)}
		var tem: bool = not C.pontos_das_vilas(sub).is_empty() or not C.pontos(sub["pecas"]).is_empty() \
			or sub["pecas"].any(func(p: Dictionary) -> bool: return str(p.get("modelo", "")).begins_with("npc_comida"))
		if tem:
			com += 1
		else:
			sem.append(id)
	print("ilhas sem lugar para chef: ", sem)
	ok(sem.size() <= 2, "%d de %d ilhas têm chef" % [com, caixas.size()])
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", PROGRESSO)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	root.get_node("GameFlow").start_story()
	for i in 900:
		await physics_frame
	var chefs := get_nodes_in_group("npc").filter(func(n: Node) -> bool: return n.get("tipo") == "npc_comida")
	var na_inicial := chefs.filter(func(n: Node3D) -> bool: return I.ilha_em(caixas, n.global_position, 40.0) == "ilha_inicial")
	ok(not na_inicial.is_empty(), "a ilha inicial tem %d chef(s)" % na_inicial.size())
	ok(na_inicial.all(func(n: Node) -> bool: return n.has_node("FachoDeComida")), "todo chef tem o facho amarelo")
	var alturas := na_inicial.map(func(n: Node3D) -> float: return snappedf(n.global_position.y, 0.1))
	ok(alturas.all(func(y: float) -> bool: return y > -1.0 and y < 40.0), "chefs no chão (y = %s)" % str(alturas))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	print("CHEFS falhas=%d" % falhas)
	quit(1 if falhas else 0)
