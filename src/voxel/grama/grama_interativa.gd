class_name GramaInterativa
extends Node
## GRAMA INTERATIVA (12/12/2026, meta do dono: grama no mapa que reage a quem passa e, na 2ª etapa, ao vento; desempenho acima de tudo).
##
## Como é barato:
##  - o MESHER (já em thread) planta os tufos nas faces de topo da grama (`semear`): posição determinística pelo hash da célula do mundo,
##    então refazer uma seção devolve a MESMA grama; só dados (16 floats por tufo), nada de nó por lâmina;
##  - cada seção ganha UM `MultiMeshInstance3D` (1 draw call) com a malha de tufo e o material compartilhados;
##  - pisada e vento são do SHADER (`grama.gdshader`); aqui só se atualizam ~20×/s os 16 "corpos" que empurram a grama e a direção do vento.
## GATILHOS: se o desenho da grama passar de ~2 ms de GPU no mapa real, baixar `DENSIDADE`/`DIST_*`; se passarem de 16 os corpos que precisam dobrar a grama, subir `N_CORPOS` no shader e aqui.
const N_CORPOS := 16
const MAX_VIVOS := 6                     # corpos "de verdade" (mais próximos da câmera); o resto das vagas é trilha
const TRILHA_VIDA := 1.4                 # s para a grama voltar de pé depois que alguém passa
const TRILHA_PASSO := 0.45               # m andados entre dois pontos da trilha
const RAIO_PADRAO := 0.9
const DIST_BUSCA := 40.0
const DIST_FIM := 38.0                   # igual a `dist_fim` do shader; a instância sai do desenho um pouco depois
const DENSIDADE := 0.8                   # tufos por octante de topo (meio bloco = 0,44 m de lado): ≈ 4 tufos/m²
const ARQUIVO_SHADER := "res://src/voxel/grama/grama.gdshader"
const FLOATS_POR_TUFO := 16              # transform 3D (12) + custom data (4)
const LAMINAS := 5

static var ligada := OS.get_environment("GRAMA") != "0"      # GRAMA=0 desliga (comparar/depurar)
static var _material: ShaderMaterial
static var _malha: ArrayMesh
static var _instancia: GramaInterativa

var _corpos := PackedVector4Array()
var _trilha: Array = []                                      # [Vector3 pos, float idade, float raio]
var _ultima_trilha := {}                                     # instance_id → Vector3
var _relogio := 0.0
var _fase_vento := 0.0
var _vento := Vector4(1.0, 0.0, 0.0, 0.0)


# =================================================================== COMPARTILHADOS
static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = load(ARQUIVO_SHADER) as Shader
		var vazio := PackedVector4Array()
		vazio.resize(N_CORPOS)
		_material.set_shader_parameter("corpos", vazio)
		_material.set_shader_parameter("vento", Vector4(1.0, 0.0, 0.0, 0.0))
		var m := _cor_media_do_chao()
		_material.set_shader_parameter("cor_base", m * 0.72)
		_material.set_shader_parameter("cor_ponta", m.lerp(Color(0.80, 0.95, 0.45), 0.35))
	return _material


## Média da textura do topo da grama (a arte autoral): a lâmina nasce na cor do chão e clareia até a ponta.
static func _cor_media_do_chao() -> Color:
	var img := TexturasDeBloco.GRAMA_PERSONALIZADA.get_image()
	if img == null or img.is_empty():
		return Color(0.42, 0.68, 0.22)
	var pequena := img.duplicate() as Image
	pequena.convert(Image.FORMAT_RGB8)
	pequena.resize(1, 1, Image.INTERPOLATE_LANCZOS)
	return pequena.get_pixel(0, 0)


## Um tufo = `LAMINAS` lâminas finas de 3 fileiras (a de cima é uma ponta): 25 vértices e 15 triângulos. UV.y = altura relativa (0 raiz, 1 ponta).
static func malha() -> ArrayMesh:
	if _malha != null:
		return _malha
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261212
	for i in LAMINAS:
		var a := (float(i) + rng.randf_range(-0.25, 0.25)) / LAMINAS * TAU
		var r := rng.randf_range(0.04, 0.12)
		var raiz := Vector3(cos(a) * r, 0.0, sin(a) * r)
		var olhar := rng.randf() * TAU                        # para onde a face da lâmina aponta
		var lado := Vector3(cos(olhar), 0.0, sin(olhar))
		var alt := rng.randf_range(0.24, 0.42)
		var largura := rng.randf_range(0.05, 0.075)
		var inclina := Vector3(cos(a), 0.0, sin(a)) * rng.randf_range(0.04, 0.13)   # a ponta cai para fora do tufo
		var b := v.size()
		for k in 3:
			var t := [0.0, 0.55, 1.0][k] as float
			var w := largura * [1.0, 0.72, 0.0][k] as float
			var centro := raiz + inclina * (t * t) + Vector3(0.0, alt * t, 0.0)
			if k < 2:
				v.append(centro - lado * w * 0.5)
				v.append(centro + lado * w * 0.5)
				uv.append(Vector2(0.0, t))
				uv.append(Vector2(1.0, t))
			else:
				v.append(centro)
				uv.append(Vector2(0.5, t))
		idx.append_array(PackedInt32Array([b, b + 1, b + 3, b, b + 3, b + 2, b + 2, b + 3, b + 4]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	m.custom_aabb = AABB(Vector3(-0.8, 0.0, -0.8), Vector3(1.6, 1.4, 1.6))      # folga para a pisada/vento empurrarem a ponta sem sair do AABB
	_malha = m
	return m


static func garantir(no: Node) -> void:
	if not ligada or is_instance_valid(_instancia) or not no.is_inside_tree():
		return
	_instancia = GramaInterativa.new()
	_instancia.name = "GramaInterativa"
	no.get_tree().root.add_child.call_deferred(_instancia)


# =================================================================== SEMEAR (roda no thread do mesher: só dados)
static func _hash(a: int, b: int, c: int) -> int:
	var h := a * 374761393 + b * 668265263 + c * 2147483629
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return h & 0x7FFFFFFF


## Planta os tufos nas faces de topo (`faces`: bit = nível+1 por coluna de octantes) que não têm água em cima. Coordenadas locais da seção (m).
## Devolve nada: acrescenta `FLOATS_POR_TUFO` floats por tufo a `saida`.
static func semear(saida: PackedFloat32Array, faces: PackedInt64Array, agua: PackedInt64Array, largura: int, oct: int, origem: Vector3i, meio: float) -> void:
	for z in oct:
		for x in oct:
			var c := (x + 1) + largura * (z + 1)
			var f := faces[c]
			if f == 0:
				continue
			for nivel in oct:
				var bit := nivel + 1
				if (f >> bit) & 1 == 0:
					continue
				if (agua[c] >> (bit + 1)) & 1 == 1:
					continue                                         # debaixo d'água não nasce grama
				var wx := origem.x * oct + x
				var wy := origem.y * oct + nivel
				var wz := origem.z * oct + z
				var h := _hash(wx, wy, wz)
				if float(h & 0xFFFF) / 65535.0 >= DENSIDADE:
					continue
				var h2 := _hash(wz, wx, wy + 17)
				var jx := float(h2 & 0xFF) / 255.0
				var jz := float((h2 >> 8) & 0xFF) / 255.0
				var esc := 0.85 + 0.45 * float((h2 >> 16) & 0xFF) / 255.0
				var escy := 0.8 + 0.65 * float((h >> 16) & 0x7FFF) / 32767.0
				var ox := (float(x) + 0.12 + 0.76 * jx) * meio
				var oz := (float(z) + 0.12 + 0.76 * jz) * meio
				var oy := float(nivel + 1) * meio
				saida.append_array(PackedFloat32Array([esc, 0.0, 0.0, ox, 0.0, escy, 0.0, oy, 0.0, 0.0, esc, oz,
					float((h2 >> 4) & 0xFFF) / 4095.0,          # custom.x: giro do tufo
					float(h & 0xFFFF) / 65535.0 / DENSIDADE,    # custom.y: ordem de afinamento por distância (0..1, uniforme)
					float((h >> 5) & 0xFFF) / 4095.0, 0.0]))    # custom.z: tom e fase da rajada


## `MultiMeshInstance3D` de UMA seção. Reaproveita o existente quando a seção é refeita.
static func aplicar(pai: Node3D, buffer: PackedFloat32Array) -> void:
	var existente := pai.get_node_or_null("Grama") as MultiMeshInstance3D
	if buffer.is_empty():
		if existente != null:
			existente.queue_free()
			pai.remove_child(existente)
		return
	var n := buffer.size() / FLOATS_POR_TUFO
	var mmi := existente
	if mmi == null:
		mmi = MultiMeshInstance3D.new()
		mmi.name = "Grama"
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = malha()
		mmi.multimesh = mm
		mmi.material_override = material()
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mmi.visibility_range_end = DIST_FIM + 6.0
		pai.add_child(mmi)
	mmi.multimesh.instance_count = n
	mmi.multimesh.buffer = buffer


# =================================================================== CORPOS E VENTO (ao vivo)
func _ready() -> void:
	process_priority = 100
	_corpos.resize(N_CORPOS)
	set_process(true)


func _exit_tree() -> void:
	if _instancia == self:
		_instancia = null


func _process(dt: float) -> void:
	_fase_vento += dt * VentoDaGrama.velocidade()
	_vento = VentoDaGrama.vetor(_fase_vento)
	_relogio -= dt
	if _relogio > 0.0:
		_material_vento()
		return
	_relogio = 0.05
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var origem := cam.global_position
	var proximos: Array = []
	for g in ["player", "enemy", "npc"]:
		for n in get_tree().get_nodes_in_group(g):
			var b := n as Node3D
			if b == null or not b.is_visible_in_tree():
				continue
			var d := b.global_position.distance_to(origem)
			if d <= DIST_BUSCA:
				proximos.append([d, b])
	proximos.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var quantos := mini(proximos.size(), MAX_VIVOS)
	for i in range(N_CORPOS):
		_corpos[i] = Vector4.ZERO
	for i in quantos:
		var b := proximos[i][1] as Node3D
		var p := b.global_position
		_corpos[i] = Vector4(p.x, p.y, p.z, RAIO_PADRAO)
		var anterior: Variant = _ultima_trilha.get(b.get_instance_id())
		if anterior == null or (anterior as Vector3).distance_to(p) >= TRILHA_PASSO:
			_ultima_trilha[b.get_instance_id()] = p
			if anterior != null:
				_trilha.append([p, 0.0, RAIO_PADRAO])
	# trilha: a grama volta de pé aos poucos (o raio encolhe com a idade)
	var vagas := N_CORPOS - quantos
	var vivas: Array = []
	for t: Array in _trilha:
		t[1] = float(t[1]) + 0.05
		if float(t[1]) < TRILHA_VIDA:
			vivas.append(t)
	if vivas.size() > vagas:
		vivas = vivas.slice(vivas.size() - vagas)
	_trilha = vivas
	for k in _trilha.size():
		var t: Array = _trilha[k]
		var p := t[0] as Vector3
		_corpos[quantos + k] = Vector4(p.x, p.y, p.z, float(t[2]) * (1.0 - float(t[1]) / TRILHA_VIDA))
	if _ultima_trilha.size() > 64:
		_ultima_trilha.clear()
	material().set_shader_parameter("corpos", _corpos)
	_material_vento()


func _material_vento() -> void:
	material().set_shader_parameter("vento", _vento)
