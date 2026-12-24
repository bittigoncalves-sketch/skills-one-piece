class_name ModelosDeArvoreNoAnel
extends Node
# ============================================================================
#  Esconde o MODELO antigo de cada árvore enquanto a árvore EM BLOCOS (`ArvoresEmBlocos`) está desenhada no lugar dela (16/12/2026).
#
#  O modelo antigo de árvore NÃO aparece mais (17/12/2026, pedido do dono "deixar só as atuais"): fica invisível e sem colisão. Onde os blocos da
#  `GradeVoxel` já estão prontos valem eles; fora dali, uma malha leve com a mesma textura (`_malha_de`), recortada por pixel.
#  Limite: a árvore cortada volta a aparecer de longe (a malha distante é da árvore intacta).
#  GATILHO: o dono querer que o corte seja permanente → registrar a semente derrubada e não mostrar a malha dela.
# ============================================================================

const META := &"arvore_em_blocos_oculta"
const GRUPO := &"arvores_distantes"
static var distancia_2d := 0.0       # além disto a árvore é uma foto (0 = sempre em blocos); quem manda é o `PerfilGrafico`
const COPA_MAXIMA := 9.0            # m: meia copa da maior árvore; dentro do recorte menos isto a malha distante nem precisa ser desenhada
const INTERVALO := 0.2

var raiz: Node3D
var sementes: Array = []            # ArvoresEmBlocos.Semente
var grades: Array = []              # GradeVoxel de cada ilha: dizem onde os blocos já estão desenhados
var _material: Material
var _nos := {}                      # id → no (cache)
var _espera := 0.0
var _longe: Array[MeshInstance3D] = []
var _fotos: Array[MeshInstance3D] = []      # só existem depois da primeira vez que o 2D é pedido
var _malhas := {}
const ALCANCE_LONGE := 400.0                 # além disso o `LodDasIlhas` já desenha as copas simplificadas (`PERTO_ATE`)
const COR_TRONCO := Color("#6b4f2a")
const COR_FOLHAS := Color("#3f7d2e")
const FACES: Array[Vector3i] = [Vector3i.LEFT, Vector3i.RIGHT, Vector3i.DOWN, Vector3i.UP, Vector3i.FORWARD, Vector3i.BACK]      # −x, +x, −y, +y, −z, +z, como na malha


static func definir_2d(arvore: SceneTree, distancia: float) -> void:
	distancia_2d = distancia
	for no: ModelosDeArvoreNoAnel in arvore.get_nodes_in_group(GRUPO):
		no.aplicar_2d()


func aplicar_2d() -> void:
	if distancia_2d > 0.0 and _fotos.is_empty():
		var formatos := {}
		for i in _longe.size():
			var foto := MeshInstance3D.new()
			foto.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			foto.visibility_range_end = ALCANCE_LONGE
			foto.position = _longe[i].position
			add_child(foto)
			_fotos.append(foto)
			var m := _longe[i].mesh
			if not formatos.has(m):
				formatos[m] = []
			formatos[m].append(foto)
		Arvores2D.fotografar(self, formatos)          # uma foto por formato; chega alguns quadros depois
	for i in _fotos.size():
		var pronta := _fotos[i].mesh != null
		_fotos[i].visibility_range_begin = distancia_2d
		_fotos[i].visible = distancia_2d > 0.0 and pronta and _longe[i].visible
		_longe[i].visibility_range_end = distancia_2d if distancia_2d > 0.0 and pronta else ALCANCE_LONGE


func _ready() -> void:
	add_to_group(GRUPO)
	_material = GradeVoxel._material_de_blocos(false)      # a mesma textura dos blocos: longe e perto têm a mesma cara
	for s: ArvoresEmBlocos.Semente in sementes:
		var longe := MeshInstance3D.new()
		longe.mesh = _malha_de(s)
		longe.position = s.posicao
		longe.visibility_range_end = ALCANCE_LONGE
		longe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(longe)
		_longe.append(longe)
	aplicar_2d.call_deferred()


func _process(dt: float) -> void:
	_espera -= dt
	if _espera > 0.0 or not is_instance_valid(raiz):
		return
	_espera = INTERVALO
	var furo := Vector4.ZERO
	for g: Variant in grades:
		if is_instance_valid(g) and (g as GradeVoxel).furo_pronto != Vector4.ZERO:
			furo = (g as GradeVoxel).furo_pronto
			break
	var mat := _material as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("recorte", furo)          # recorte por pixel: blocos e malha nunca ocupam o mesmo lugar
	var dentro := Rect2(furo.x, furo.y, furo.z - furo.x, furo.w - furo.y).grow(-COPA_MAXIMA)
	for i in sementes.size():
		var s: ArvoresEmBlocos.Semente = sementes[i]
		var no := _no_de(s)
		if no != null and not bool(no.get_meta(META, false)):
			_esconder(no)                      # o modelo antigo nunca mais aparece (17/12/2026)
		if i < _longe.size():
			_longe[i].visible = not (dentro.size.x > 0.0 and dentro.size.y > 0.0 and dentro.has_point(Vector2(s.posicao.x, s.posicao.z)))
			if i < _fotos.size():
				_fotos[i].visible = distancia_2d > 0.0 and _fotos[i].mesh != null and _longe[i].visible


## A mesma árvore dos blocos, só com as faces expostas e a textura deles, para desenhar além do anel. Uma malha por formato (compartilhada).
func _malha_de(s: ArvoresEmBlocos.Semente) -> ArrayMesh:
	var chave := "%d_%d_%d" % [s.forma, s.altura, s.raio]
	if _malhas.has(chave):
		return _malhas[chave]
	var molde := ArvoresEmBlocos.Semente.new()
	molde.forma = s.forma
	molde.altura = s.altura
	molde.raio = s.raio
	molde.tronco = s.tronco
	molde.ruido = s.ruido
	var texturizado := _material is ShaderMaterial
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var b := ArvoresEmBlocos.BLOCO
	var caixa := ArvoresEmBlocos.caixa(molde)
	for y in range(caixa[0].y, caixa[1].y + 1):
		for z in range(caixa[0].z, caixa[1].z + 1):
			for x in range(caixa[0].x, caixa[1].x + 1):
				var tipo := ArvoresEmBlocos.tipo_em(molde, x, y, z)
				if tipo == TiposDeBloco.AR:
					continue
				var cor := COR_TRONCO if tipo == TiposDeBloco.TRONCO else COR_FOLHAS
				var centro := Vector3(x * b, (y + 0.5) * b, z * b)
				for face in FACES.size():
					var d: Vector3i = FACES[face]
					if ArvoresEmBlocos.tipo_em(molde, x + d.x, y + d.y, z + d.z) != TiposDeBloco.AR:
						continue
					var n := Vector3(d)
					var u := Vector3(n.y, n.z, n.x) * b * 0.5
					var v := n.cross(u)
					var c := centro + n * b * 0.5
					var q: Array[Vector3] = [c - u - v, c + u - v, c + u + v, c - u + v]
					if (q[2] - q[0]).cross(q[1] - q[0]).dot(n) < 0.0:
						q = [q[0], q[3], q[2], q[1]]
					st.set_color(cor if texturizado else cor.srgb_to_linear())
					st.set_normal(n)
					st.set_uv2(Vector2(float(TexturasDeBloco.camada(tipo, face)) if texturizado else -1.0, 0.0))
					for k: int in [0, 1, 2, 0, 2, 3]:
						st.set_uv(GradeVoxel._uv_do_ponto(q[k] + Vector3(b * 0.5, 0.0, b * 0.5), n))
						st.add_vertex(q[k])
	st.set_material(_material)
	_malhas[chave] = st.commit()
	return _malhas[chave]


func _no_de(s: ArvoresEmBlocos.Semente) -> Node3D:
	var guardado: Variant = _nos.get(s.id)          # pode ter sido liberado (ilha descarregada): Variant não estoura ao ler
	if guardado != null and is_instance_valid(guardado):
		return guardado as Node3D
	if raiz == null or not is_instance_valid(raiz):
		return null
	var no := raiz.get_node_or_null(NodePath(s.id)) as Node3D
	if no != null:
		_nos[s.id] = no
	else:
		_nos.erase(s.id)
	return no


static func _esconder(no: Node3D) -> void:
	no.set_meta(META, true)
	no.visible = false
	var corpo := no as CollisionObject3D
	if corpo != null:
		corpo.collision_layer = 0
