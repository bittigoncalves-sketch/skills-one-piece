class_name YamiPoses
extends RefCounted
## Yami X (09/12/2026): o braço direito estendido à frente, palma aberta segurando a esfera negra; o outro recua para equilibrar. Pés firmes (o corpo fica parado).

static func braco_a_frente(add: Callable, off: Dictionary, w: float, t: float) -> void:
	if w <= 0.001:
		return
	var tremor := sin(t * 26.0) * 0.015                          # a gravidade da esfera faz o braço vibrar
	add.call(off, "UpperArm_R", Vector3(-1.50 + tremor, 0.0, 0.12) * w)
	add.call(off, "ForeArm_R", Vector3(-0.10, 0.0, 0.0) * w)
	add.call(off, "UpperArm_L", Vector3(0.35, 0.0, -0.55) * w)
	add.call(off, "ForeArm_L", Vector3(0.55, 0.0, 0.0) * w)
	add.call(off, "Torso", Vector3(-0.06, 0.12, 0.0) * w)
	add.call(off, "Thigh_R", Vector3(-0.22, 0.0, 0.0) * w)
	add.call(off, "Thigh_L", Vector3(0.12, 0.0, 0.0) * w)
	add.call(off, "Shin_R", Vector3(0.35, 0.0, 0.0) * w)
