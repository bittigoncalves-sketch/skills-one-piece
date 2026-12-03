class_name MaguPoses
extends RefCounted
# ============================================================================
#  POSES DA MAGU MAGU NO MODO HISTÓRIA (reescrito em 29/11/2026 para a Magu nova, `src/combat/magu/`).
#
#  Z — Inugami Guren: `magu_z_prep` arma o braço direito para trás (torção do tronco contra o golpe) e `magu_z_soco` o estende; as duas são a
#  mesma pose com um cursor `s` (0 = armado, 1 = socando) para o animador misturar sem corte.
#  C — Ryusei Kazan: `magu_braco_c`, o braço direito ERGUIDO para o céu (é o braço de lava, que segue a pose).
#  X — Dai Funka: `magu_braco_x`, o braço direito ESTENDIDO para a frente (é o braço gigante de lava).
#  V — Corpo de Magma: sem pose de corpo (o monstro tem esqueleto próprio, `MaguMonstro`).
#  Como as outras poses de fruta, recebe o `_add` do animador (espelhamento e filtro de papéis ausentes ficam com ele).
# ============================================================================

static func soco(add: Callable, off: Dictionary, w: float, s: float, t: float) -> void:
	if w <= 0.001:
		return
	var a := clampf(s, 0.0, 1.0)
	# Braço do soco: ombro atrás e cotovelo dobrado -> braço inteiro à frente, esticado.
	add.call(off, "UpperArm_R", Vector3(-0.95, -0.10, 0.30).lerp(Vector3(1.50, 0.0, 0.10), a) * w)
	add.call(off, "ForeArm_R", Vector3(1.55, 0.0, 0.0).lerp(Vector3(0.05, 0.0, 0.0), a) * w)
	# Braço de trás: guarda no armar, recolhe ao quadril no golpe.
	add.call(off, "UpperArm_L", Vector3(0.55, 0.0, -0.30).lerp(Vector3(-0.60, 0.0, -0.40), a) * w)
	add.call(off, "ForeArm_L", Vector3(1.00, 0.0, 0.0) * w)
	# Tronco: gira o ombro direito para trás e, no golpe, o joga para a frente.
	add.call(off, "Torso", Vector3(-0.12, -0.55, 0.0).lerp(Vector3(-0.28, 0.55, 0.0), a) * w)
	add.call(off, "Head", Vector3(0.10, 0.0, 0.0).lerp(Vector3(0.18, -0.25, 0.0), a) * w)
	# Base: perna esquerda à frente flexionada, direita atrás empurrando o chão.
	add.call(off, "Thigh_L", Vector3(0.45, 0.0, -0.10).lerp(Vector3(0.75, 0.0, -0.12), a) * w)
	add.call(off, "Shin_L", Vector3(-0.65, 0.0, 0.0).lerp(Vector3(-0.95, 0.0, 0.0), a) * w)
	add.call(off, "Thigh_R", Vector3(-0.25, 0.0, 0.15).lerp(Vector3(-0.50, 0.0, 0.18), a) * w)
	add.call(off, "Shin_R", Vector3(-0.45, 0.0, 0.0).lerp(Vector3(-0.30, 0.0, 0.0), a) * w)
	add.call(off, "Foot_R", Vector3(0.25, 0.0, 0.0) * w)

## C (Ryusei Kazan, 29/11/2026): o braço direito ERGUIDO para o céu (é o braço de lava, que segue esta pose); o outro abre para o lado, pernas firmes, olhar para cima.
static func braco_alto(add: Callable, off: Dictionary, w: float, t: float) -> void:
	if w <= 0.001:
		return
	var tremor := sin(t * 20.0) * 0.012
	add.call(off, "UpperArm_R", Vector3(-2.95 + tremor, 0.0, 0.18) * w)
	add.call(off, "ForeArm_R", Vector3(-0.08, 0.0, 0.0) * w)
	add.call(off, "UpperArm_L", Vector3(0.20, 0.0, -0.45) * w)
	add.call(off, "ForeArm_L", Vector3(0.50, 0.0, 0.0) * w)
	add.call(off, "Torso", Vector3(-0.10, 0.0, 0.0) * w)
	add.call(off, "Head", Vector3(-0.28, 0.0, 0.0) * w)
	add.call(off, "Thigh_R", Vector3(-0.30, 0.0, 0.0) * w)
	add.call(off, "Thigh_L", Vector3(-0.30, 0.0, 0.0) * w)
	add.call(off, "Shin_R", Vector3(0.55, 0.0, 0.0) * w)
	add.call(off, "Shin_L", Vector3(0.55, 0.0, 0.0) * w)


## X (Dai Funka, 29/11/2026): o braço direito ESTENDIDO para a frente (é o braço gigante de lava, que aponta para a mira); o outro recua; base larga.
static func braco_a_frente(add: Callable, off: Dictionary, w: float, t: float) -> void:
	if w <= 0.001:
		return
	var tremor := sin(t * 24.0) * 0.012
	add.call(off, "UpperArm_R", Vector3(-1.55 + tremor, 0.0, 0.10) * w)
	add.call(off, "ForeArm_R", Vector3(-0.05, 0.0, 0.0) * w)
	add.call(off, "UpperArm_L", Vector3(0.60, 0.0, -0.40) * w)
	add.call(off, "ForeArm_L", Vector3(0.90, 0.0, 0.0) * w)
	add.call(off, "Torso", Vector3(-0.08, -0.25, 0.0) * w)
	add.call(off, "Thigh_L", Vector3(0.40, 0.0, -0.10) * w)
	add.call(off, "Thigh_R", Vector3(-0.30, 0.0, 0.12) * w)
	add.call(off, "Shin_L", Vector3(-0.55, 0.0, 0.0) * w)
	add.call(off, "Shin_R", Vector3(-0.35, 0.0, 0.0) * w)
