extends RefCounted
## Poses de quem está sentado numa cadeira ou deitado numa cama (27/11/2026, `src/historia/casas/assentos_das_casas.gd`).
## Mesmo contrato de `montaria_poses.gd`: preenche `off` (papel → rotação em radianos) para os papéis do rig procedural.
## O corpo INTEIRO deitar (girar 90°) é do controlador; aqui só entram os membros.

const SENTADO := "sentado"
const DEITADO := "deitado"

static func aplicar(off: Dictionary, papeis: Dictionary, tempo: float, pose: String) -> void:
	for papel in papeis:
		off[papel] = Vector3.ZERO
	var respiracao := sin(tempo * 1.7) * 0.012
	if pose == DEITADO:
		off["Torso"] = Vector3(respiracao, 0, 0)
		off["Head"] = Vector3(0.0, 0, 0)
		for lado: String in ["L", "R"]:
			var sinal := -1.0 if lado == "L" else 1.0
			off["UpperArm_" + lado] = Vector3(0.05, 0, sinal * 0.12)     # braços soltos junto do corpo
			off["ForeArm_" + lado] = Vector3(0.18, 0, 0)
			off["Thigh_" + lado] = Vector3(0.0, 0, sinal * -0.05)
			off["Foot_" + lado] = Vector3(0.1, 0, 0)
		return
	# SENTADO: coxas à frente, canelas para baixo, mãos no colo, tronco ereto com um respiro.
	off["Torso"] = Vector3(respiracao - 0.02, 0, 0)
	off["Head"] = Vector3(0.03, 0, 0)
	for lado: String in ["L", "R"]:
		var sinal := -1.0 if lado == "L" else 1.0
		off["Thigh_" + lado] = Vector3(1.5, 0, sinal * 0.06)
		off["Shin_" + lado] = Vector3(-1.5, 0, 0)
		off["Foot_" + lado] = Vector3(0.0, 0, 0)
		off["UpperArm_" + lado] = Vector3(0.42, 0, sinal * 0.1)
		off["ForeArm_" + lado] = Vector3(1.05, 0, 0)
