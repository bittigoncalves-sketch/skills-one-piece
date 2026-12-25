class_name SonsDoDueloOeste
extends RefCounted
## Sons SINTETIZADOS do duelo do Higuma (03/12/2026), no mesmo formato dos da morte (`MorteDoJogador._wav`, 22 050 Hz, mono, 16 bits):
## o tiro de pederneira, o estilhaço de mesa/garrafa e a pancada seca de cada Z. Gerados uma vez e guardados.
const TAXA := MorteDoJogador.TAXA
static var _cache := {}


static func tiro() -> AudioStreamWAV:
	return _de("tiro", _tiro)


static func estilhaco() -> AudioStreamWAV:
	return _de("estilhaco", _estilhaco)


static func pancada_do_z() -> AudioStreamWAV:
	return _de("z", _pancada)


static func _de(chave: String, gerar: Callable) -> AudioStreamWAV:
	if not _cache.has(chave):
		_cache[chave] = MorteDoJogador._wav(gerar.call())
	return _cache[chave]


## Estalo da pederneira (clique agudo), estampido de ruído com corpo grave e uma cauda que ecoa.
static func _tiro() -> PackedFloat32Array:
	var n := int(TAXA * 1.1)
	var a := PackedFloat32Array()
	a.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3122026
	var baixo := 0.0
	for i in n:
		var t := float(i) / TAXA
		var ruido := rng.randf_range(-1.0, 1.0)
		baixo = lerpf(baixo, ruido, 0.08)                                   # ruído filtrado = o corpo do estampido
		var v := 0.0
		if t < 0.012:
			v += sin(TAU * 2400.0 * t) * 0.5                                 # a pederneira
		var t2 := t - 0.015
		if t2 > 0.0:
			v += (ruido * 0.55 * exp(-t2 * 38.0) + baixo * 2.4 * exp(-t2 * 9.0)) + sin(TAU * 70.0 * t2) * 0.5 * exp(-t2 * 14.0)
			var t3 := t2 - 0.18
			if t3 > 0.0:
				v += baixo * 0.9 * exp(-t3 * 7.0)                             # eco na praça
		a[i] = clampf(v, -1.0, 1.0) * 0.95
	return a


## Mesa partindo e garrafas: um baque de madeira e tilintares agudos espalhados.
static func _estilhaco() -> PackedFloat32Array:
	var n := int(TAXA * 0.9)
	var a := PackedFloat32Array()
	a.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1997
	var tilins: Array = []
	for k in 7:
		tilins.append([rng.randf_range(0.03, 0.5), rng.randf_range(2600.0, 5200.0)])
	for i in n:
		var t := float(i) / TAXA
		var v := rng.randf_range(-1.0, 1.0) * 0.6 * exp(-t * 22.0) + sin(TAU * 95.0 * t) * 0.6 * exp(-t * 16.0)
		for tl in tilins:
			var d := t - float(tl[0])
			if d > 0.0:
				v += sin(TAU * float(tl[1]) * d) * 0.22 * exp(-d * 30.0)
		a[i] = clampf(v, -1.0, 1.0) * 0.9
	return a


## Cada Z: uma pancada grave e curta, como um coração no peito.
static func _pancada() -> PackedFloat32Array:
	var n := int(TAXA * 0.25)
	var a := PackedFloat32Array()
	a.resize(n)
	for i in n:
		var t := float(i) / TAXA
		a[i] = (sin(TAU * lerpf(90.0, 50.0, t * 4.0) * t) * exp(-t * 20.0)) * 0.95
	return a
