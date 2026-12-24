extends RefCounted
## Sobreposição só do tronco/braços. Recursos editáveis, sem root motion.
const COMER = preload("res://assets/animations/alimentacao/comer.tres")
const BEBER = preload("res://assets/animations/alimentacao/beber.tres")
const PAPEIS := ["UpperArm_R", "ForeArm_R", "Head", "UpperArm_L"]

## FLECHA DO STAND (23/12/2026): ergue, toma fôlego, crava no peito (`CRAVA` s), o corpo arqueia e a flecha sai. O braço direito é do contato (IK).
const CRAVA := 1.0
static var _flecha: Animation


static func _clipe_da_flecha() -> Animation:
	if _flecha != null:
		return _flecha
	_flecha = Animation.new()
	_flecha.length = 2.4
	var faixas := {
		"UpperArm_R": {0.0: Vector3(0.15, 0, 0.08), 0.5: Vector3(1.25, 0, 0.2), 0.9: Vector3(1.4, 0, 0.25), 1.0: Vector3(0.95, 0, 0.3), 1.8: Vector3(0.95, 0, 0.3), 2.4: Vector3(0.3, 0, 0.1)},
		"ForeArm_R": {0.0: Vector3(0.35, 0, 0), 0.5: Vector3(0.7, 0, 0), 0.9: Vector3(0.55, 0, 0), 1.0: Vector3(1.6, 0, 0), 1.8: Vector3(1.6, 0, 0), 2.4: Vector3(0.4, 0, 0)},
		"UpperArm_L": {0.0: Vector3.ZERO, 0.5: Vector3(0.1, 0, -0.1), 0.9: Vector3(-0.15, 0, -0.2), 1.06: Vector3(-0.55, 0, -0.75), 1.75: Vector3(-0.4, 0, -0.6), 2.4: Vector3.ZERO},
		"ForeArm_L": {0.0: Vector3.ZERO, 0.9: Vector3(0.5, 0, 0), 1.06: Vector3(1.1, 0, 0), 1.75: Vector3(0.9, 0, 0), 2.4: Vector3.ZERO},
		"Head": {0.0: Vector3.ZERO, 0.5: Vector3(-0.3, 0, 0), 0.92: Vector3(-0.35, 0, 0), 1.08: Vector3(0.55, 0, 0), 1.7: Vector3(0.45, 0, 0), 2.1: Vector3(-0.1, 0, 0), 2.4: Vector3.ZERO},
		"Torso": {0.0: Vector3.ZERO, 0.9: Vector3(-0.08, 0, 0), 1.08: Vector3(0.24, 0, 0), 1.7: Vector3(0.18, 0, 0), 2.1: Vector3(-0.05, 0, 0), 2.4: Vector3.ZERO}}
	for papel: String in faixas:
		var i := _flecha.add_track(Animation.TYPE_VALUE)
		_flecha.track_set_path(i, NodePath(papel + ":rotation"))
		for t: float in faixas[papel]:
			_flecha.track_insert_key(i, t, faixas[papel][t])
	return _flecha


## Distância da mão ao centro do peito (m): ameaça, recua, crava e sai.
static func mao_da_flecha(t: float) -> float:
	if t < 0.9:
		return lerpf(0.52, 0.60, smoothstep(0.55, 0.9, t))
	if t < CRAVA:
		return lerpf(0.60, 0.24, (t - 0.9) / (CRAVA - 0.9))
	return lerpf(0.24, 0.56, smoothstep(1.75, 2.05, t)) + 0.006 * sin(t * 70.0) * (1.0 - smoothstep(1.2, 1.7, t))


static func clipe(tipo: String) -> Animation:
	if tipo == "flecha":
		return _clipe_da_flecha()
	return BEBER if tipo == "agua" else COMER

static func aplicar(off: Dictionary, jogador: Node) -> void:
	var dados: Dictionary = jogador.get_meta("alimentacao_pose", {})
	if dados.is_empty(): return
	var anim := clipe(str(dados.tipo))
	var t := clampf(float(dados.tempo), 0.0, anim.length)
	var peso := smoothstep(0.0, .18, t) * (1.0 - smoothstep(anim.length - .25, anim.length, t))
	for i in anim.get_track_count():
		var papel := str(anim.track_get_path(i)).get_slice(":", 0)
		off[papel] = (off.get(papel, Vector3.ZERO) as Vector3).lerp(anim.value_track_interpolate(i, t), peso)
