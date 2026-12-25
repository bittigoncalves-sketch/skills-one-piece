class_name Arvores2D
extends RefCounted
## ÁRVORES EM FOTO (19/12/2026, pedido do dono: com FPS baixo, "as árvores mais distantes passam para 2D"). O próprio jogo fotografa a
## malha em blocos de cada formato (uma vez por sessão) e a árvore distante vira um quadrado virado para a câmera: 2 triângulos.
## Em headless não há imagem: fica a árvore em blocos.
const PIXELS := 128
const SOMBREADOR := """
shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert;
uniform sampler2D foto : source_color, filter_linear_mipmap, repeat_disable;
void vertex() {
	vec3 lado = normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(lado, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(cross(lado, vec3(0.0, 1.0, 0.0)), 0.0), MODEL_MATRIX[3]);
}
void fragment() {
	vec4 c = texture(foto, UV);
	ALBEDO = c.rgb;
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 0.37;   // assinatura lida por contorno.gdshader: sem contorno
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);   // iluminada como o relvado: segue dia e noite
}
"""
static var _quadros := {}            # malha em blocos → QuadMesh já com a foto
static var _sombreador: Shader


## `formatos`: malha em blocos → os MeshInstance3D que vão mostrar a foto dela.
static func fotografar(dono: ModelosDeArvoreNoAnel, formatos: Dictionary) -> void:
	if DisplayServer.get_name() == "headless":
		return
	for malha: ArrayMesh in formatos:
		if not _quadros.has(malha):
			_quadros[malha] = await _quadro_de(dono, malha)
		if not is_instance_valid(dono):
			return
		for foto: MeshInstance3D in formatos[malha]:
			foto.mesh = _quadros[malha]
	dono.aplicar_2d()


static func _quadro_de(dono: Node, malha: ArrayMesh) -> QuadMesh:
	var caixa := malha.get_aabb()
	var lado := maxf(caixa.size.y, maxf(caixa.size.x, caixa.size.z))
	var vp := SubViewport.new()
	vp.size = Vector2i(PIXELS, PIXELS)
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var ambiente := Environment.new()
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color.WHITE
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	vp.add_child(mundo)
	var arvore := MeshInstance3D.new()
	arvore.mesh = malha
	var material := malha.surface_get_material(0)
	if material is ShaderMaterial:
		var copia := material.duplicate() as ShaderMaterial
		copia.set_shader_parameter("recorte", Vector4.ZERO)      # senão o furo do anel de blocos recorta a própria foto
		arvore.material_override = copia
	vp.add_child(arvore)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = lado
	camera.position = caixa.get_center() + Vector3(0.0, 0.0, lado * 2.0)
	camera.far = lado * 4.0
	vp.add_child(camera)
	dono.add_child(vp)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var imagem := vp.get_texture().get_image()
	vp.queue_free()
	imagem.generate_mipmaps()
	if _sombreador == null:
		_sombreador = Shader.new()
		_sombreador.code = SOMBREADOR
	var mat := ShaderMaterial.new()
	mat.shader = _sombreador
	mat.set_shader_parameter("foto", ImageTexture.create_from_image(imagem))
	var quadro := QuadMesh.new()
	quadro.size = Vector2(lado, lado)
	quadro.center_offset = Vector3(0.0, caixa.get_center().y, 0.0)
	quadro.material = mat
	return quadro
