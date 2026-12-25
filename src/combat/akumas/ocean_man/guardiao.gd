extends Node
## O Stand flutuando atrás do dono enquanto a fruta está equipada. Filho do `AkumaNativa` (existe em todos os peers e some na troca de fruta).
## Some enquanto uma técnica está em cena: o golpe traz o Stand coreografado no palco dele.

const Palco := preload("res://src/combat/akumas/ocean_man/palco.gd")
const Golpes := preload("res://src/combat/akumas/golpes/frutas/ocean_man.gd")
const POSE := "Pose_Capitao_das_Mares"
const PARADO := 0.87          # s do clipe: a pose de guarda (quadro 26)

var nativa: AkumaNativa
var palco: Node3D
var _t := 0.0
var _rumo := Vector3.ZERO


func _ready() -> void:
	palco = Palco.criar(self)
	palco.com_efeitos = false
	palco.tocar(POSE)
	palco.passo(PARADO)
	# Opaco de propósito: `transparency` nas ~60 peças desligava a profundidade e as de dentro apareciam por cima das de fora (relato do dono, 23/12/2026).


func _process(dt: float) -> void:
	var a := nativa.ator()
	if not is_instance_valid(a):
		return
	_t += dt
	var modelo: Node3D = a.modelo_visual() if a.has_method("modelo_visual") else null
	var frente := -modelo.global_basis.z if modelo != null else -a.global_basis.z
	frente.y = 0.0
	frente = frente.normalized()
	_rumo = frente if _rumo == Vector3.ZERO or _rumo.dot(frente) < -0.9 or _rumo.dot(frente) > 0.9999 else _rumo.slerp(frente, 1.0 - exp(-10.0 * dt))
	var alvo: Vector3 = nativa._pes() + Vector3.UP * sin(_t * 1.8) * 0.08
	var pos := alvo if palco.global_position.distance_to(alvo) > 6.0 else palco.global_position.lerp(alvo, 1.0 - exp(-12.0 * dt))
	palco.posicionar(pos, _rumo)
	palco.visible = not a.morrendo and not Golpes.em_cena(a)
