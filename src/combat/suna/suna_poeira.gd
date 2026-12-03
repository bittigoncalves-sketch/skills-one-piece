class_name SunaPoeira
extends Node3D
## Nuvem de poeira de areia (flipbook 4x4 do Codex) num billboard que sobe um pouco e some em 0,85 s. Só visual.

const VIDA := 0.85
var _t := 0.0
var _mat: ShaderMaterial


static func criar(arvore: SceneTree, onde: Vector3, tamanho: float) -> void:
	if arvore == null or arvore.current_scene == null or DisplayServer.get_name() == "headless" or not SunaVisual.tem("poeira_areia_flipbook_4x4"):
		return
	var p := SunaPoeira.new()
	arvore.current_scene.add_child(p)
	p.global_position = onde + Vector3.UP * tamanho * 0.25
	var q := QuadMesh.new()
	q.size = Vector2.ONE * tamanho
	var mi := MeshInstance3D.new()
	mi.mesh = q
	p._mat = ShaderMaterial.new()
	p._mat.shader = load("res://src/combat/suna/suna_poeira.gdshader")
	p._mat.set_shader_parameter("tex", SunaVisual.textura("poeira_areia_flipbook_4x4"))
	mi.material_override = p._mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.add_child(mi)


func _process(dt: float) -> void:
	_t += dt
	var k := clampf(_t / VIDA, 0.0, 1.0)
	_mat.set_shader_parameter("quadro", float(mini(int(k * 16.0), 15)))
	_mat.set_shader_parameter("desbotar", 1.0 - k * k * 0.5)
	global_position.y += dt * 0.5
	if k >= 1.0:
		queue_free()
