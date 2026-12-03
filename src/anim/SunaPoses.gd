class_name SunaPoses
extends RefCounted
## Poses da Suna Suna (29/11/2026). `add.call(off, osso, Vector3(rot))` soma a rotação ao osso, como em `HiePoses`/`MaguPoses`.

## Z — Desert Spada: os dois braços à frente, baixos, apontando a linha da lâmina; tronco inclinado, uma perna à frente.
static func spada(add: Callable, off: Dictionary, w: float, t: float) -> void:
	if w <= 0.001:
		return
	var tremor := sin(t * 18.0) * 0.012
	add.call(off, "UpperArm_R", Vector3(-1.15 + tremor, 0.0, 0.10) * w)
	add.call(off, "UpperArm_L", Vector3(-1.15 + tremor, 0.0, -0.10) * w)
	add.call(off, "ForeArm_R", Vector3(-0.20, 0.0, 0.0) * w)
	add.call(off, "ForeArm_L", Vector3(-0.20, 0.0, 0.0) * w)
	add.call(off, "Torso", Vector3(0.18, 0.0, 0.0) * w)
	add.call(off, "Thigh_R", Vector3(0.38, 0.0, 0.0) * w)
	add.call(off, "Shin_R", Vector3(-0.45, 0.0, 0.0) * w)
	add.call(off, "Thigh_L", Vector3(-0.28, 0.0, 0.0) * w)


## X — Sables: braços erguidos e abertos, girando a areia; cabeça para cima.
static func sables(add: Callable, off: Dictionary, w: float, t: float) -> void:
	if w <= 0.001:
		return
	var tremor := sin(t * 14.0) * 0.06
	add.call(off, "UpperArm_R", Vector3(-2.6, 0.0, 0.5 + tremor) * w)
	add.call(off, "UpperArm_L", Vector3(-2.6, 0.0, -0.5 - tremor) * w)
	add.call(off, "ForeArm_R", Vector3(-0.15, 0.0, 0.0) * w)
	add.call(off, "ForeArm_L", Vector3(-0.15, 0.0, 0.0) * w)
	add.call(off, "Torso", Vector3(-0.10, 0.0, 0.0) * w)
	add.call(off, "Head", Vector3(-0.25, 0.0, 0.0) * w)


## C — Desert Girasole: agachado, braços para baixo e abertos, palmas no chão.
static func girasole(add: Callable, off: Dictionary, w: float, _t: float) -> void:
	if w <= 0.001:
		return
	add.call(off, "UpperArm_R", Vector3(-0.55, 0.0, 0.9) * w)
	add.call(off, "UpperArm_L", Vector3(-0.55, 0.0, -0.9) * w)
	add.call(off, "Torso", Vector3(0.35, 0.0, 0.0) * w)
	add.call(off, "Head", Vector3(-0.30, 0.0, 0.0) * w)
	add.call(off, "Thigh_R", Vector3(-0.45, 0.0, 0.0) * w)
	add.call(off, "Thigh_L", Vector3(-0.45, 0.0, 0.0) * w)
	add.call(off, "Shin_R", Vector3(0.75, 0.0, 0.0) * w)
	add.call(off, "Shin_L", Vector3(0.75, 0.0, 0.0) * w)


## V — Ground Secco: ajoelhado, a mão direita no chão.
static func ajoelhado(add: Callable, off: Dictionary, w: float, _t: float) -> void:
	if w <= 0.001:
		return
	add.call(off, "Torso", Vector3(0.55, 0.0, 0.0) * w)
	add.call(off, "Head", Vector3(-0.40, 0.0, 0.0) * w)
	add.call(off, "UpperArm_R", Vector3(-1.05, 0.0, 0.10) * w)
	add.call(off, "ForeArm_R", Vector3(-0.20, 0.0, 0.0) * w)
	add.call(off, "UpperArm_L", Vector3(0.45, 0.0, -0.55) * w)
	add.call(off, "Thigh_R", Vector3(-1.45, 0.0, 0.0) * w)
	add.call(off, "Shin_R", Vector3(2.2, 0.0, 0.0) * w)
	add.call(off, "Thigh_L", Vector3(-0.55, 0.0, 0.0) * w)
	add.call(off, "Shin_L", Vector3(0.9, 0.0, 0.0) * w)
