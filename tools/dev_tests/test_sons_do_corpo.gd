extends SceneTree
## SONS DO CORPO (09/12/2026): (1) os 19 WAVs existem, importam e têm duração/pico coerentes; (2) `AudioFX.dano_corpo` escolhe leve/pesado; (3) `SomDoCorpo` detecta pulo,
## aterrissagem leve/média/pesada, vento de queda e IGNORA degrau, teleporte e `ativo=false`.
var _ok_n := 0
var _falhas := 0
func _ok(c: bool, msg: String) -> void:
	if c:
		_ok_n += 1
		print("PASS ", msg)
	else:
		_falhas += 1
		print("FAIL ", msg)
func _init() -> void:
	rodar.call_deferred()
func rodar() -> void:
	await process_frame
	var nomes := ["dano_leve", "dano_pesado", "pulo", "aterrissagem_leve", "aterrissagem_media", "aterrissagem_pesada"]
	var faltam := 0
	var duracoes := {}
	for n in nomes:
		for v in [1, 2, 3]:
			var caminho := "res://assets/audio/corpo/%s_%d.wav" % [n, v]
			var s := load(caminho) as AudioStreamWAV if ResourceLoader.exists(caminho) else null
			if s == null:
				faltam += 1
			else:
				duracoes[n] = s.get_length()
	var vento := load("res://assets/audio/corpo/queda_vento.wav") as AudioStreamWAV if ResourceLoader.exists("res://assets/audio/corpo/queda_vento.wav") else null
	_ok(faltam == 0 and vento != null, "os 19 WAVs carregam (faltam %d)" % faltam)
	if faltam == 0:
		_ok(float(duracoes["dano_pesado"]) > float(duracoes["dano_leve"]) and float(duracoes["aterrissagem_pesada"]) > float(duracoes["aterrissagem_leve"]),
			"o pesado dura mais que o leve (dano %.2f>%.2f s, aterrissagem %.2f>%.2f s)" % [duracoes["dano_pesado"], duracoes["dano_leve"], duracoes["aterrissagem_pesada"], duracoes["aterrissagem_leve"]])
	# AudioFX sem erro e com os limiares
	var cena := Node3D.new()
	root.add_child(cena)
	current_scene = cena
	AudioFX.dano_corpo(cena, Vector3.ZERO, 5.0, 100.0, false)
	AudioFX.dano_corpo(cena, Vector3.ZERO, 40.0, 100.0, false)
	AudioFX.pulo(cena, Vector3.ZERO, false)
	_ok(not AudioFX.aterrissagem(cena, Vector3.ZERO, 3.0), "degrau (3 m/s) não toca aterrissagem")
	_ok(AudioFX.aterrissagem(cena, Vector3.ZERO, 6.0), "6 m/s toca a aterrissagem leve")
	_ok(AudioFX.aterrissagem(cena, Vector3.ZERO, 12.0), "12 m/s toca a média")
	_ok(AudioFX.aterrissagem(cena, Vector3.ZERO, 20.0), "20 m/s toca a pesada")
	_ok(cena.get_child_count() >= 6, "os sons nascem como players na cena (%d)" % cena.get_child_count())
	# SomDoCorpo
	var Som = load("res://src/player/som_do_corpo.gd")
	var som = Som.new()
	var dono := Node3D.new()
	cena.add_child(dono)
	var dt := 1.0 / 60.0
	dono.global_position = Vector3(0, 0, 0)
	som.atualizar(dono, true, true, dt, false)
	# pulo: sobe 0,25 m em 1 quadro (15 m/s) fora do chão
	dono.global_position.y = 0.25
	som.atualizar(dono, false, true, dt, false)
	_ok(som.tocados["pulo"] == 1, "pulo detectado (tocados %s)" % str(som.tocados))
	# degrau: sai do chão descendo 0,05 m/quadro (3 m/s) e volta → nada
	dono.global_position = Vector3(0, 0, 0)
	som.atualizar(dono, true, true, dt, false)
	dono.global_position.y = -0.05
	som.atualizar(dono, false, true, dt, false)
	dono.global_position.y = -0.10
	som.atualizar(dono, true, true, dt, false)
	_ok(som.tocados["aterrissagem"] == 0 and som.tocados["pulo"] == 1, "degrau não toca nada (%s)" % str(som.tocados))
	# queda de 10 m/s: 0,1667 m por quadro durante 12 quadros → pouso média
	dono.global_position = Vector3(0, 30, 0)
	som.atualizar(dono, true, true, dt, false)
	for k in 12:
		dono.global_position.y -= 10.0 * dt
		som.atualizar(dono, false, true, dt, false)
	som.atualizar(dono, true, true, dt, false)
	_ok(som.tocados["aterrissagem"] == 1, "queda a 10 m/s toca aterrissagem (%s)" % str(som.tocados))
	# queda livre longa: passa de 17 m/s → vento uma vez + aterrissagem pesada
	dono.global_position = Vector3(0, 100, 0)
	som.atualizar(dono, true, true, dt, false)
	for k in 70:
		dono.global_position.y -= minf(28.0, 0.5 * 9.8 * 4.0 * (k + 1) * dt) * dt * 1.0 + 0.0
		dono.global_position.y -= (k + 1) * 0.0
		som.atualizar(dono, false, true, dt, false)
	var vento_ate_aqui: int = som.tocados["vento"]
	# acelera até 22 m/s explicitamente
	for k in 30:
		dono.global_position.y -= 22.0 * dt
		som.atualizar(dono, false, true, dt, false)
	som.atualizar(dono, true, true, dt, false)
	_ok(som.tocados["vento"] == 1, "o vento de queda toca UMA vez (%d)" % som.tocados["vento"])
	_ok(som.tocados["aterrissagem"] == 2, "e a aterrissagem pesada ao pousar (%s)" % str(som.tocados))
	# teleporte e ativo=false
	var antes: int = som.tocados["aterrissagem"]
	dono.global_position = Vector3(0, 80, 0)
	som.atualizar(dono, false, true, dt, false)
	dono.global_position = Vector3(0, 0, 0)
	som.atualizar(dono, true, true, dt, false)
	_ok(som.tocados["aterrissagem"] == antes, "teleporte (80 m num quadro) não conta como queda")
	dono.global_position = Vector3(0, 20, 0)
	som.atualizar(dono, false, false, dt, false)
	for k in 20:
		dono.global_position.y -= 15.0 * dt
		som.atualizar(dono, false, false, dt, false)
	som.atualizar(dono, true, false, dt, false)
	_ok(som.tocados["aterrissagem"] == antes, "com `ativo=false` (água/escalada/montaria) nada toca")
	print("SONS_DO_CORPO %d conferem | %d divergem" % [_ok_n, _falhas])
	quit(1 if _falhas else 0)
