class_name KiroPoses
extends RefCounted
## Poses procedurais autorais da Kiro Kiro. Os tempos são relativos à fase
## recebida por RPC; nenhuma animação do Blender é reproduzida.

const Z_PREP := {
	"Torso": Vector3(0.16, 0.0, -0.05), "UpperArm_R": Vector3(0.62, 0.0, -0.44),
	"ForeArm_R": Vector3(0.50, 0.0, 0.0), "UpperArm_L": Vector3(-0.18, 0.0, 0.16),
	"Thigh_L": Vector3(0.12, 0.0, -0.10), "Thigh_R": Vector3(0.12, 0.0, 0.10),
	"Shin_L": Vector3(-0.10, 0.0, 0.0), "Shin_R": Vector3(-0.10, 0.0, 0.0),
}
const Z_HIT := {
	"Torso": Vector3(-0.19, 0.10, 0.0), "UpperArm_R": Vector3(-1.48, 0.0, -0.24),
	"ForeArm_R": Vector3(-0.16, 0.0, 0.0), "UpperArm_L": Vector3(0.16, 0.0, 0.08),
	"Thigh_L": Vector3(0.08, 0.0, -0.08), "Thigh_R": Vector3(0.08, 0.0, 0.08),
}
const X_LIFT := {
	"Torso": Vector3(0.12, 0.0, 0.0), "Thigh_R": Vector3(0.95, 0.0, 0.0),
	"Shin_R": Vector3(-0.85, 0.0, 0.0), "Thigh_L": Vector3(0.12, 0.0, -0.13),
	"Shin_L": Vector3(-0.32, 0.0, 0.0), "UpperArm_R": Vector3(-0.42, 0.0, -0.16),
	"UpperArm_L": Vector3(-0.34, 0.0, 0.18), "ForeArm_L": Vector3(0.20, 0.0, 0.0),
}
const X_HIT := {
	"Torso": Vector3(-0.16, 0.0, 0.0), "Thigh_R": Vector3(0.0, 0.0, 0.0),
	"Shin_R": Vector3(0.08, 0.0, 0.0), "Thigh_L": Vector3(0.28, 0.0, -0.16),
	"Shin_L": Vector3(-0.52, 0.0, 0.0), "UpperArm_R": Vector3(0.18, 0.0, -0.28),
	"UpperArm_L": Vector3(0.18, 0.0, 0.28), "ForeArm_L": Vector3(-0.08, 0.0, 0.0),
}
const ZERO := {}


static func e_fase(fase: String) -> bool:
	return fase in ["Z_PREP", "Z", "Z_RECUP", "X_PREP", "X", "X_RECUP"]


static func aplicar(add: Callable, off: Dictionary, peso: float, fase: String, t: float) -> void:
	if peso <= 0.001:
		return
	var pose: Dictionary = {}
	match fase:
		"Z_PREP":
			pose = _misturar(ZERO, Z_PREP, _ease(clampf(t / 0.20, 0.0, 1.0)))
		"Z":
			var k := _ease(clampf(t / 0.075, 0.0, 1.0))
			pose = _misturar(Z_PREP, Z_HIT, k)
			if t > 0.075:
				pose = _misturar(Z_HIT, Z_HIT, 1.0 - 0.12 * minf((t - 0.075) / 0.44, 1.0))
		"Z_RECUP":
			pose = _misturar(Z_HIT, ZERO, _ease(clampf(t / 0.26, 0.0, 1.0)))
		"X_PREP":
			pose = _misturar(ZERO, X_LIFT, _ease(clampf(t / 0.32, 0.0, 1.0)))
		"X":
			pose = _misturar(X_LIFT, X_HIT, _ease(clampf(t / 0.10, 0.0, 1.0)))
		"X_RECUP":
			pose = _misturar(X_HIT, ZERO, _ease(clampf(t / 0.47, 0.0, 1.0)))
	for papel in pose:
		add.call(off, papel, (pose[papel] as Vector3) * peso)


static func _misturar(a: Dictionary, b: Dictionary, peso: float) -> Dictionary:
	var resultado: Dictionary = {}
	for chave in a:
		resultado[chave] = (a[chave] as Vector3).lerp(b.get(chave, Vector3.ZERO), peso)
	for chave in b:
		if not resultado.has(chave):
			resultado[chave] = Vector3.ZERO.lerp(b[chave], peso)
	return resultado


static func _ease(t: float) -> float:
	var u := clampf(t, 0.0, 1.0)
	return u * u * (3.0 - 2.0 * u)
