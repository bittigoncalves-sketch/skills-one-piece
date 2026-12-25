class_name HieVisual
extends RefCounted
## Modelos (GLB do Blender) e texturas (PNG do Codex) da Hie Hie, em `assets/hie/`. Filtro mais próximo: arte pixelada.

const PASTA := "res://assets/hie/"


## `brilho` = emissão da própria textura. Em 0 por padrão: a 0,35 o azul do atlas da águia/da bola era lavado até virar quase branco (A/B em `captura_hie_aguia.gd`, 27/11/2026).
static func material(textura: String, tom := Color.WHITE, brilho := 0.0, translucido := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var t := load(PASTA + "texturas/%s.png" % textura) as Texture2D
	m.albedo_texture = t
	m.albedo_color = tom
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.roughness = 0.45
	if brilho > 0.0:
		m.emission_enabled = true
		m.emission_texture = t
		m.emission = Color.WHITE
		m.emission_energy_multiplier = brilho
	if translucido:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Modelo na pasta `modelos/`. O +X do modelo (a frente no Blender) vira −Z (a frente no Godot).
static func modelo(glb: String, textura: String, escala: float, tom := Color.WHITE) -> Node3D:
	var raiz := Node3D.new()
	var cena := load(PASTA + "modelos/%s.glb" % glb) as PackedScene
	if cena != null:
		var no := cena.instantiate() as Node3D
		no.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		raiz.add_child(no)
		var mat := material(textura, tom)
		for mi: Node in no.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).material_override = mat
			(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.scale = Vector3.ONE * escala
	return raiz
