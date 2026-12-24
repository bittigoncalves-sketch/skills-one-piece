extends Control
## Rosa dos ventos do canto superior direito (19/12/2026, mockup do dono). Sempre visível: gira com a câmera. A agulha aponta o destino da
## primeira bússola ativa (`bussola_hud`, grupo "bussola_hud"); sem destino, o norte.

const RAIO := 52.0
var _norte := 0.0
var _agulha := 0.0


func _ready() -> void:
	name = "RosaDoHud"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2.ONE * RAIO * 2.0
	set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -(RAIO * 2.0 + VidaEnergiaHud.MARGEM)
	offset_right = -VidaEnergiaHud.MARGEM
	offset_top = 24.0                       # abaixo do contador de FPS
	offset_bottom = 24.0 + RAIO * 2.0


func _process(_delta: float) -> void:
	var hud := get_parent()
	var cam := get_viewport().get_camera_3d()
	visible = cam != null and not (hud != null and hud.has_method("is_menu_open") and hud.call("is_menu_open"))
	if not visible:
		return
	var norte: float = preload("res://src/ui/bussola_hud.gd").angulo_para(Vector3.ZERO, Vector3.FORWARD, cam.global_basis)
	var agulha := norte
	for b in get_tree().get_nodes_in_group("bussola_hud"):
		if (b as Control).visible:
			agulha = b.angulo()
			break
	if absf(wrapf(norte - _norte, -PI, PI)) > 0.01 or absf(wrapf(agulha - _agulha, -PI, PI)) > 0.01:
		_norte = norte
		_agulha = agulha
		queue_redraw()


func _draw() -> void:
	var c := Vector2.ONE * RAIO
	draw_circle(c, RAIO, ArteDoHud.OURO)
	draw_circle(c, RAIO - 4.0, ArteDoHud.MADEIRA)
	draw_circle(c, RAIO - 16.0, Color(0.87, 0.80, 0.62))
	for i in 8:
		var d := Vector2.from_angle(_norte + i * TAU / 8.0)
		draw_line(c + d * (RAIO - 24.0), c + d * (RAIO - 17.0), ArteDoHud.MADEIRA, 2.0, true)
	var letras := ["N", "L", "S", "O"]
	for i in 4:
		var a := _norte + i * PI * 0.5
		var p := c + Vector2(sin(a), -cos(a)) * (RAIO - 10.0)
		ArteDoHud.texto(self, p + Vector2(-8.0, 5.0), letras[i], 13, ArteDoHud.VIDA if i == 0 else ArteDoHud.OURO_CLARO, 16.0, HORIZONTAL_ALIGNMENT_CENTER)
	var dir := Vector2(sin(_agulha), -cos(_agulha))
	var lado := Vector2(-dir.y, dir.x) * 7.0
	draw_colored_polygon(PackedVector2Array([c + dir * (RAIO - 19.0), c + lado, c - lado]), ArteDoHud.VIDA)
	draw_colored_polygon(PackedVector2Array([c - dir * (RAIO - 19.0), c + lado, c - lado]), Color(0.35, 0.36, 0.40))
	draw_circle(c, 5.0, ArteDoHud.OURO)
