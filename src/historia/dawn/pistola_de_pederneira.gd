class_name PistolaDePederneira
extends RefCounted
## Pistola de pederneira do duelo do Higuma (03/12/2026): madeira, ferro e latão, em caixas (mesma escala e encaixe na mão da pistola da Mera,
## `PlayerModelKit.build_mera_pistol`: cano ao longo de −Y do antebraço, que aponta para a frente com o braço estendido). Sem brilho.

const MADEIRA := Color(0.36, 0.2, 0.1)
const MADEIRA_ESCURA := Color(0.2, 0.11, 0.05)
const FERRO := Color(0.2, 0.2, 0.22)
const LATAO := Color(0.78, 0.6, 0.22)


static func construir() -> Node3D:
	var arma := Node3D.new()
	arma.name = "Pederneira"
	var K := PlayerModelKit
	arma.add_child(K.hand_box(Vector3(0.075, 0.42, 0.075), Vector3(0, -0.24, 0.0), Vector3.ZERO, FERRO))          # cano
	arma.add_child(K.hand_box(Vector3(0.09, 0.30, 0.10), Vector3(0, -0.13, 0.012), Vector3.ZERO, MADEIRA))        # coronha sob o cano
	arma.add_child(K.hand_box(Vector3(0.095, 0.03, 0.105), Vector3(0, -0.43, 0.0), Vector3.ZERO, LATAO))          # boca
	arma.add_child(K.hand_box(Vector3(0.095, 0.03, 0.105), Vector3(0, -0.2, 0.0), Vector3.ZERO, LATAO))           # anel
	arma.add_child(K.hand_box(Vector3(0.03, 0.07, 0.06), Vector3(0.05, -0.02, -0.04), Vector3(0, 0, -20), FERRO)) # cão (pederneira)
	arma.add_child(K.hand_box(Vector3(0.08, 0.2, 0.11), Vector3(0, 0.06, 0.1), Vector3(30, 0, 0), MADEIRA_ESCURA)) # cabo
	arma.add_child(K.hand_box(Vector3(0.09, 0.04, 0.12), Vector3(0, 0.15, 0.15), Vector3(30, 0, 0), LATAO))       # pomo
	arma.add_child(K.hand_box(Vector3(0.05, 0.05, 0.06), Vector3(0, -0.01, 0.07), Vector3.ZERO, LATAO))           # guarda-mato
	return arma


## Põe a pistola na mão direita do modelo (Grip_R se o rig tiver; senão no antebraço, como a da Mera). Devolve a arma (ou null).
static func empunhar(modelo: Node3D) -> Node3D:
	if modelo == null:
		return null
	var grip := modelo.find_child("Grip_R", true, false) as Node3D
	var braco := grip if grip != null else modelo.find_child("ForeArm_R", true, false) as Node3D
	if braco == null:
		return null
	var arma := construir()
	arma.position = Vector3.ZERO if grip != null else Vector3(0, -0.36, 0.02)
	braco.add_child(arma)
	return arma


## Ponta do cano no mundo (de onde sai o clarão).
static func boca(arma: Node3D) -> Vector3:
	return arma.global_transform * Vector3(0, -0.46, 0.0) if is_instance_valid(arma) else Vector3.ZERO
