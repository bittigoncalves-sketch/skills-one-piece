extends SceneTree
## Gera os sons procedurais que os golpes Seiryu pedem a AudioFX.

func _init() -> void:
	_exportar.call_deferred()

func _exportar() -> void:
	var audio = load("res://src/effects/AudioFX.gd")
	var falhas := 0
	for nome in ["whoosh", "snap", "impact", "cannon"]:
		var stream: AudioStreamWAV = audio.call("_" + nome + "_stream")
		var erro := stream.save_to_wav("res://remaster/0.1/uo_uo_seiryu/som_" + nome + ".wav")
		print("SEIRYU_SOM ", nome, " ", erro)
		if erro != OK:
			falhas += 1
	quit(1 if falhas else 0)
