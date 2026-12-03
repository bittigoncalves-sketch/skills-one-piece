class_name HiePoses
extends RefCounted
## Poses da Hie Hie (27/11/2026). `add.call(off, osso, Vector3(rot))` soma a rotação ao osso, como em `FruitPoses`.

## Ice Ball (C): braço direito ESTICADO PARA CIMA (mão a ~2,1 m do chão), a bola nasce em cima dele; o esquerdo
## equilibra ao lado e o tronco se inclina um pouco para trás, olhando para o alto.
static func bola_no_alto(add: Callable, off: Dictionary, w: float, t: float) -> void:
	if w <= 0.001:
		return
	var tremor := sin(t * 22.0) * 0.015                                # a carga treme de leve
	add.call(off, "UpperArm_R", Vector3(-2.95 + tremor, 0.0, 0.18) * w)    # quase vertical (−π = reto para cima)
	add.call(off, "ForeArm_R", Vector3(-0.12, 0.0, 0.0) * w)
	add.call(off, "UpperArm_L", Vector3(0.18, 0.0, -0.45) * w)             # o outro braço abre para o lado (equilíbrio)
	add.call(off, "ForeArm_L", Vector3(0.35, 0.0, 0.0) * w)
	add.call(off, "Torso", Vector3(-0.14, 0.0, 0.0) * w)
	add.call(off, "Head", Vector3(-0.28, 0.0, 0.0) * w)


## Ice Age (V): AGACHADO, o punho direito bate no chão (a onda de gelo nasce dali); o outro braço vai para trás, o tronco desce.
static func soco_no_chao(add: Callable, off: Dictionary, w: float, t: float) -> void:
	if w <= 0.001:
		return
	var pulso := sin(t * 30.0) * 0.02                                  # o impacto treme de leve
	add.call(off, "Torso", Vector3(0.75, 0.0, 0.0) * w)               # tronco para a frente
	add.call(off, "Head", Vector3(-0.55, 0.0, 0.0) * w)               # mas o olhar fica à frente
	add.call(off, "UpperArm_R", Vector3(-0.35 + pulso, 0.0, 0.12) * w) # braço direito esticado para baixo, na frente
	add.call(off, "ForeArm_R", Vector3(-0.1, 0.0, 0.0) * w)
	add.call(off, "UpperArm_L", Vector3(0.7, 0.0, -0.55) * w)          # o esquerdo para trás e para o lado (contrapeso)
	add.call(off, "ForeArm_L", Vector3(0.3, 0.0, 0.0) * w)
	add.call(off, "Thigh_R", Vector3(-0.9, 0.0, 0.0) * w)              # agachado
	add.call(off, "Thigh_L", Vector3(-0.9, 0.0, 0.0) * w)
	add.call(off, "Shin_R", Vector3(1.3, 0.0, 0.0) * w)
	add.call(off, "Shin_L", Vector3(1.3, 0.0, 0.0) * w)
