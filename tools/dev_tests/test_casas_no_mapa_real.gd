extends SceneTree
## Casas interativas no MAPA REAL da história (27/11/2026): a vila inteira (casas, estalagem, ferraria) entra no registro ao carregar a ilha.
var MODO: GDScript

func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	MODO = load("res://src/historia/ModoHistoria.gd")
	MODO.progresso_forcado = "user://teste_casas_mapa_real.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(MODO.progresso_forcado))
	root.get_node("GameFlow").start_story()
	for i in 200:
		await physics_frame
	var casas: CasasInterativas = current_scene.casas
	var portas := casas.folhas.filter(func(f): return f["tipo"] == "porta").size()
	var janelas := casas.folhas.filter(func(f): return f["tipo"] == "janela").size()
	var camas := casas.assentos.marcadores.filter(func(m): return m["tipo"] == "cama").size()
	var cadeiras := casas.assentos.marcadores.filter(func(m): return m["tipo"] == "cadeira").size()
	print("MAPA REAL: portas=%d veneziana=%d camas=%d cadeiras=%d" % [portas, janelas, camas, cadeiras])
	var tipos := {}
	for o in casas.objetos.objetos:
		tipos[o["tipo"]] = tipos.get(o["tipo"], 0) + 1
	print("OBJETOS: ", tipos)
	# interação na VILA REAL: perto de uma porta real ela abre; longe fica fechada; um NPC (grupo "npc") também a abre
	var j = current_scene.jogador_local()
	var porta: Dictionary = casas.folhas.filter(func(f): return f["tipo"] == "porta")[0]
	var pivo: Vector3 = (porta["no"] as Node3D).global_position
	j.global_position = pivo + Vector3(0, 40, 0)
	await physics_frame
	casas.assentar_agora()
	var fechada_longe := float(porta["t"]) < 0.01
	var npc := Node3D.new()
	npc.add_to_group("npc")
	current_scene.add_child(npc)
	npc.global_position = pivo + Vector3(0.7, 0.9, 1.5)
	casas.assentar_agora()
	var npc_abre := float(porta["t"]) > 0.99
	npc.queue_free()
	print("REAL: porta longe fechada=%s, NPC perto abre=%s" % [fechada_longe, npc_abre])
	# fauna retirada (27/11/2026): nenhum bicho da lista nasce no mapa real; os demais continuam
	var especies := {}
	for an in get_nodes_in_group("animais"):
		if an is AnimalDaIlha:
			especies[(an as AnimalDaIlha).especie] = int(especies.get((an as AnimalDaIlha).especie, 0)) + 1
	print("FAUNA: ", especies)
	var removidos := especies.keys().filter(func(e): return FaunaRemovida.removida(str(e)))
	var fauna_ok: bool = removidos.is_empty() and not especies.is_empty()
	print("  ✅ fauna retirada" if fauna_ok else "  ❌ ainda nascem: %s" % str(removidos))
	var cavalo := (current_scene._raiz_do_mapa as Node3D).get_node_or_null(NodePath("animals__farm__horse_1__base_1"))
	var cavalo_ok: bool = cavalo == null or cavalo.is_queued_for_deletion()
	print("  ✅ cavalo da vila retirado" if cavalo_ok else "  ❌ cavalo da vila ainda no mapa")
	var falhou: bool = not cavalo_ok or not fauna_ok or not (fechada_longe and npc_abre) or not (tipos.has("Forja") and tipos.has("Bigorna") and tipos.has("Fole") and tipos.has("Balcao") and tipos.has("Fogao") and tipos.has("Bau") and tipos.has("Lampiao") and tipos.get("Escada", 0) >= 4) or portas < 5 or janelas < 20 or camas < 3 or cadeiras < 8
	print("  ✅ vila registrada" if not falhou else "  ❌ vila NÃO registrada")
	quit(1 if falhou else 0)
