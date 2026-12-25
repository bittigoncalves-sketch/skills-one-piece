extends RefCounted
## Efeito voxel dos golpes de chefe: cubos que leem a forma e o tema do golpe. Só apresentação (o dano é do executor).

const CUBOS := 22
static var _cubo: BoxMesh
static var _materiais := {}


static func _mi(cor: Color, lado: float) -> MeshInstance3D:
	if _cubo == null:
		_cubo = BoxMesh.new()
		_cubo.size = Vector3.ONE
	if not _materiais.has(cor):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = cor
		_materiais[cor] = m
	var mi := MeshInstance3D.new()
	mi.mesh = _cubo
	mi.material_override = _materiais[cor]
	mi.scale = Vector3.ONE * lado
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


static func _cena(corpo: Node3D) -> Node:
	var arvore := corpo.get_tree()
	return arvore.current_scene if arvore.current_scene != null else arvore.root


## O que voa: um punhado de cubos no formato do golpe. Quem move e libera é o executor.
static func projetil(corpo: Node3D, golpe: Dictionary) -> Node3D:
	var raiz := Node3D.new()
	raiz.name = "ProjetilDeChefe"
	_cena(corpo).add_child(raiz)
	var cor: Color = golpe.get("cor", Color.WHITE)
	var fx := str(golpe.get("fx", ""))
	var pecas: Array = [[Vector3.ZERO, 0.4]]
	match fx:
		"mao":      # a mão do Buggy com três facas entre os dedos
			pecas = [[Vector3.ZERO, 0.35], [Vector3(-0.2, 0.3, 0), 0.12], [Vector3(0, 0.35, 0), 0.12], [Vector3(0.2, 0.3, 0), 0.12]]
		"bomba", "gas":
			pecas = [[Vector3.ZERO, 0.8], [Vector3(0, 0.5, 0), 0.2]]
		"chakram":
			pecas = []
			for i in 8:
				pecas.append([Vector3(cos(i * TAU / 8.0), 0, sin(i * TAU / 8.0)) * 0.35, 0.14])
		"balas", "laminas", "mordida":
			pecas = []
			for i in 7:
				pecas.append([Vector3((i - 3) * 0.3, (i % 3) * 0.18, (i % 2) * 0.25), 0.16])
		"onda", "areia":
			pecas = []
			for i in 9:
				var a := (i - 4) * 0.3
				pecas.append([Vector3(sin(a) * 1.4, cos(a) * 1.0 - 0.6, 0), 0.3])
	for p in pecas:
		var mi := _mi(cor, p[1])
		mi.position = p[0]
		raiz.add_child(mi)
	return raiz


## Onde o projétil está na fração `f` do voo (disco: em arco até o centro; o resto: reto até a ponta).
static func ponto_do_voo(de: Vector3, area: Dictionary, f: float) -> Vector3:
	var disco := str(area.forma) == "disco"
	var p := de.lerp((area.a if disco else area.b) + Vector3.UP * 0.6, f)
	if disco:
		p.y += sin(f * PI) * 2.5
	return p


## O nome do golpe sobre a cabeça de `pai`.
static func rotulo(pai: Node3D, altura: float) -> Label3D:
	var r := Label3D.new()
	r.name = "NomeDoGolpe"
	r.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	r.font_size = 56
	r.pixel_size = 0.004
	r.outline_size = 12
	r.modulate = Color("#ffd24a")
	r.position.y = altura + 0.85
	pai.add_child(r)
	return r


## Explosão de cubos sobre a área no contato; some sozinha.
static func impacto(corpo: Node3D, golpe: Dictionary, area: Dictionary) -> void:
	var cena := _cena(corpo)
	var cor: Color = golpe.get("cor", Color.WHITE)
	var fx := str(golpe.get("fx", ""))
	var lento := fx in ["gas", "fumaca", "areia", "hipnose"]
	var sobe := 2.2 if fx in ["fogo", "explosao", "bomba", "gas", "fumaca", "shakushi"] else 1.0
	for i in CUBOS:
		var p := _ponto(area, i)
		var mi := _mi(cor if i % 4 != 0 else cor.lightened(0.45), randf_range(0.12, 0.32))
		if fx in ["corte", "garras", "shakushi"]:
			mi.scale = Vector3(mi.scale.x * 3.0, mi.scale.y * 0.3, mi.scale.z * 0.3)
			mi.rotation = Vector3(0, randf() * TAU, randf_range(-0.8, 0.8))
		elif fx in ["espinhos", "cera", "racha"]:
			mi.scale.y *= 3.0
		mi.add_to_group("cubo_de_golpe")
		cena.add_child(mi)
		mi.global_position = p + Vector3.UP * (0.15 if fx in ["racha", "cera", "espinhos"] else randf_range(0.2, 1.3))
		var dura := 0.9 if lento else 0.4
		var t := mi.create_tween().set_parallel()
		t.tween_property(mi, "global_position", mi.global_position + Vector3(randf_range(-0.4, 0.4), randf() * sobe, randf_range(-0.4, 0.4)), dura)
		t.tween_property(mi, "scale", Vector3.ONE * 0.02, dura).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
		t.chain().tween_callback(mi.queue_free)


## Pontos espalhados DENTRO da área desenhada (o efeito não mente sobre o alcance).
static func _ponto(area: Dictionary, i: int) -> Vector3:
	var a: Vector3 = area.a
	var f := (i + 0.5) / CUBOS
	var dir: Vector3 = area.dir
	match str(area.forma):
		"linha":
			var lado := dir.cross(Vector3.UP)
			return a + dir * f * float(area.comprimento) + lado * randf_range(-0.45, 0.45) * float(area.largura)
		"cone":
			return a + dir.rotated(Vector3.UP, randf_range(-1.0, 1.0) * float(area.meio)) * float(area.raio) * sqrt(randf_range(0.1, 1.0))
		"anel":
			return a + Vector3.RIGHT.rotated(Vector3.UP, f * TAU) * randf_range(float(area.interno), float(area.raio))
	return a + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * float(area.raio) * sqrt(f)
