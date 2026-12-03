class_name HieGeloCenario
extends RefCounted
# ============================================================================
#  GELO NAS CASAS, ÁRVORES E PEDRAS (27/11/2026, pedido do dono: o V congela "casas, árvores e pedras também").
#
#  Esses são MODELOS 3D (não blocos da grade): o gelo entra como `material_overlay` com o shader `hie_gelo_cenario.gdshader`,
#  que lê as mesmas zonas dos blocos (`HieGelo`) — então a onda do V, o raio e o degelo são os mesmos. Branco (modelo de tom
#  claro) ou azul (escuro), pela cor média do material do próprio modelo.
#  Só o que está na camada de desenho do CENÁRIO (`MapaMontador.CAMADA_CENARIO`, bit 10: relevo, casas, árvores, pedras);
#  personagens, bichos e o mar não. MultiMesh (floresta) leva o overlay inteiro, mas só aparece dentro das zonas (o shader descarta o resto).
#  Quando as zonas acabam, `limpar` tira os overlays.
# ============================================================================

const CAMADA_CENARIO := 1 << 10             # igual a `MapaMontador.CAMADA_CENARIO` (citado por valor: aquela classe não entra no parse desta)
const SHADER := preload("res://src/combat/hie/hie_gelo_cenario.gdshader")

static var _branco: ShaderMaterial
static var _azul: ShaderMaterial
static var _marcados: Array[WeakRef] = []
static var _tom_da_textura := {}            # textura → luminância média


static func _material(claro: bool) -> ShaderMaterial:
	HieGelo.registrar_global()
	if _branco == null:
		_branco = ShaderMaterial.new()
		_branco.shader = SHADER
		_branco.set_shader_parameter("gelo", HieGelo.BRANCO)
		_azul = ShaderMaterial.new()
		_azul.shader = SHADER
		_azul.set_shader_parameter("gelo", HieGelo.AZUL)
		_azul.set_shader_parameter("base", Color(0.2, 0.42, 0.8))
	return _branco if claro else _azul


## Luminância média (sRGB) do material do modelo; sem material legível = 0,5 (claro).
static func _claro(g: GeometryInstance3D) -> bool:
	var mat: Material = null
	if g is MeshInstance3D:
		mat = (g as MeshInstance3D).get_active_material(0)
	elif g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh != null and (g as MultiMeshInstance3D).multimesh.mesh != null:
		mat = (g as MultiMeshInstance3D).multimesh.mesh.surface_get_material(0)
	var cor := Color(0.6, 0.6, 0.6)
	if mat is BaseMaterial3D:
		cor = (mat as BaseMaterial3D).albedo_color
		var tex := (mat as BaseMaterial3D).albedo_texture
		if tex != null:
			if not _tom_da_textura.has(tex):
				var img := tex.get_image()
				var media := Color(0.6, 0.6, 0.6)
				if img != null and not img.is_empty():
					var pequena := img.duplicate() as Image
					if pequena.is_compressed():
						pequena.decompress()
					pequena.resize(1, 1, Image.INTERPOLATE_BILINEAR)
					media = pequena.get_pixel(0, 0)
				_tom_da_textura[tex] = media
			var m: Color = _tom_da_textura[tex]
			cor = Color(cor.r * m.r, cor.g * m.g, cor.b * m.b)
	return HieRegras.luminancia(cor.srgb_to_linear()) >= HieRegras.TOM_CLARO


static func _toca_a_esfera(g: GeometryInstance3D, centro: Vector3, raio: float) -> bool:
	var caixa: AABB = g.global_transform * g.get_aabb()
	var perto := centro.clamp(caixa.position, caixa.end)
	return perto.distance_to(centro) <= raio


## Põe o overlay de gelo em tudo do cenário que toca a esfera (centro, raio). Devolve quantos modelos foram marcados.
static func aplicar(arvore: SceneTree, centro: Vector3, raio: float) -> int:
	if arvore == null or arvore.current_scene == null:
		return 0
	var n := 0
	for g: Node in arvore.current_scene.find_children("*", "GeometryInstance3D", true, false):
		var gi := g as GeometryInstance3D
		if gi == null or (gi.layers & CAMADA_CENARIO) == 0 or gi.material_overlay != null or not gi.is_visible_in_tree():
			continue
		if not (gi is MeshInstance3D or gi is MultiMeshInstance3D) or not _toca_a_esfera(gi, centro, raio):
			continue
		gi.material_overlay = _material(_claro(gi))
		_marcados.append(weakref(gi))
		n += 1
	return n


## Tira os overlays (as zonas acabaram).
static func limpar() -> void:
	for r in _marcados:
		var gi := r.get_ref() as GeometryInstance3D
		if gi != null and (gi.material_overlay == _branco or gi.material_overlay == _azul):
			gi.material_overlay = null
	_marcados.clear()


static func quantos() -> int:
	return _marcados.size()
