class_name MaguBrasas
extends Node3D
## Brasa que se solta do meteoro/gota e cai para trás: bolinha incandescente (billboard aditivo do Codex) com vida curta. Só visual.

var _vel := Vector3.ZERO
var _t := 0.0
const VIDA := 0.7
static var _vivas := 0


static func solta(arvore: SceneTree, onde: Vector3) -> void:
	if _vivas >= 80 or DisplayServer.get_name() == "headless":
		return
	var b := MaguBrasas.new()
	arvore.current_scene.add_child(b)
	b.global_position = onde + Vector3(randf_range(-0.4, 0.4), randf_range(-0.4, 0.4), randf_range(-0.4, 0.4))
	b._vel = Vector3(randf_range(-1.0, 1.0), randf_range(0.5, 2.0), randf_range(-1.0, 1.0))
	_vivas += 1


func _ready() -> void:
	var s := Sprite3D.new()
	s.texture = MaguVisual.textura("brasa_64")
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.shaded = false
	s.transparent = true
	s.pixel_size = 0.012
	s.modulate = Color(1.0, 0.7, 0.3, 1.0)
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(s)


func _exit_tree() -> void:
	_vivas -= 1


func _process(dt: float) -> void:
	_t += dt
	_vel.y -= 6.0 * dt
	global_position += _vel * dt
	scale = Vector3.ONE * (1.0 - _t / VIDA)
	if _t >= VIDA:
		queue_free()
