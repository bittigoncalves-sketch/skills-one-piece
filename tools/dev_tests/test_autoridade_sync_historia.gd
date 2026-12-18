extends SceneTree
## O sincronizador criado depois do Player deve pertencer ao mesmo peer que move o corpo.

func _init() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	var p = modo.spawn_civil_data({"id": 42, "pos": [0.0, 2.0, 0.0]})
	var sync := p.get_node("Sync") as MultiplayerSynchronizer
	var corpo: int = p.get_multiplayer_authority()
	var dono: int = sync.get_multiplayer_authority()
	print("AUTORIDADE_SYNC: corpo=%d sync=%d" % [corpo, dono])
	p.free()
	quit(0 if corpo == 42 and dono == 42 else 1)
