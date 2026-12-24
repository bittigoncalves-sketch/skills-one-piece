extends RefCounted
## KAGE KAGE (Moria), kit de 23/12/2026: a própria sombra vira morcego, chifre, substituto e caixa. docs/frutas/FRUTAS_SEM_KIT_23_12.md
const BREU := Color("0c0712")
const ROXO := Color("7a3cff")


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return Morcegos.new()
		"X": return Chifre.new()
		"C": return Troca.new()
		"V": return CaixaNegra.new()
	return null


## Z · Brick Bat: nove morcegos de sombra num enxame que persegue.
class Morcegos extends GolpeDePacote:
	var _asas: Array[Array] = []

	func _montar() -> void:
		pose("akg_garras", 0.7, 0.12)
		ocupado_ate = 0.45

	func _morcego() -> Node3D:
		var n := Node3D.new()
		var m := material_vivo(BREU, 0.1)
		caixa(n, Vector3(0.2, 0.2, 0.3), m)
		var par := []
		for x: float in [-1.0, 1.0]:
			var asa := Node3D.new()
			n.add_child(asa)
			caixa(asa, Vector3(0.42, 0.04, 0.26), m, Vector3(0.28 * x, 0, 0))
			caixa(asa, Vector3(0.04, 0.05, 0.28), material_vivo(ROXO, 1.4), Vector3(0.48 * x, 0, 0))
			caixa(n, Vector3(0.05, 0.05, 0.03), material_vivo(Color("ff4d6d"), 2.0), Vector3(0.06 * x, 0.04, -0.16))
			par.append(asa)
		_asas.append(par)
		return n

	func _passo(_dt: float) -> void:
		for i in 9:
			if em(0.1 + i * 0.045):
				var de := peito() + Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.3, 0.8), 0)
				var v := (rumo(de) + Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(0.0, 0.7), rng.randf_range(-0.6, 0.6))).normalized()
				teleguiado(de, v, _morcego(), {"guiado": 8.0, "raio": 0.45, "ao_bater": func(p: Vector3, _a: Node3D) -> void: quadro("hit-spark-arcane-32", p, 1.3, 0.25)})
				if i % 3 == 0:
					voz("shade_sound_15", de, 1.6, -5.0, "whoosh")
		for par in _asas:
			if is_instance_valid(par[0]):
				par[0].rotation.z = sin(t * 38.0) * 0.8
				par[1].rotation.z = -sin(t * 38.0) * 0.8
		if t > 0.55 and tiros_no_ar() == 0:
			encerrar(0.2)


## X · Tsuno-Tokage: a sombra corre pelo chão atrás do alvo e sobe em chifres de 20 m de percurso.
class Chifre extends GolpeDePacote:
	var _onde := Vector3.ZERO
	var _rumo := Vector3.FORWARD
	var _passos := 0

	func _montar() -> void:
		pose("akg_kanabo", 0.8, 0.2)
		ocupado_ate = 0.5
		_onde = pes() + dir * 1.2
		_rumo = dir
		voz("fast_air_whoosh", _onde, 0.6, -2.0, "whoosh")

	func _passo(_dt: float) -> void:
		while _passos < 16 and t >= 0.18 + _passos * 0.045:
			var a := _mais_perto(_onde + Vector3.UP, 12.0)
			if a != null:
				var quer := (a.global_position - _onde) * Vector3(1, 0, 1)
				if quer.length() > 0.3:
					var giro := _rumo.signed_angle_to(quer.normalized(), Vector3.UP)
					_rumo = _rumo.rotated(Vector3.UP, clampf(giro, -0.35, 0.35))
			var prox := _onde + _rumo * 1.25
			if not bate_parede(_onde + Vector3.UP, prox + Vector3.UP).is_empty():
				_passos = 16
				break
			_onde = chao(prox)
			_erguer(_onde, 1.4 + 0.09 * _passos)
			for v in alvos_perto(_onde + Vector3.UP, 1.5):
				if primeira_vez(v):
					acertar(v, float(g.dano), pes())
					erguer(v, 2.2)
					impacto("M")
			_passos += 1
		if _passos >= 16:
			encerrar(0.6)

	func _erguer(p: Vector3, alto: float) -> void:
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.38
		cone.height = alto
		cone.radial_segments = 5
		var m := malha(self, cone, material_vivo(BREU, 0.1))
		malha(m, cone, material_vivo(ROXO, 1.4, 0.35)).scale = Vector3(1.3, 1.02, 1.3)
		m.top_level = true
		m.global_position = p + Vector3.DOWN * alto * 0.5
		m.rotation = Vector3(0, 0, rng.randf_range(-0.2, 0.2))
		var tw := m.create_tween()
		tw.tween_property(m, "global_position:y", p.y + alto * 0.5, 0.07)
		tw.tween_interval(0.35)
		tw.tween_property(m, "scale", Vector3(0.02, 1, 0.02), 0.18)
		tw.tween_callback(m.queue_free)
		if _passos % 4 == 0:
			voz("sword_slash", p, 0.7, -5.0, "snap")


## C · Kagemusha: troca de lugar com a sombra lançada até 22 m; a que ficou para trás estoura, e a chegada também corta.
class Troca extends GolpeDePacote:
	var _de := Vector3.ZERO
	var _ate := Vector3.ZERO
	var _vulto: Node3D

	func recusa() -> bool:
		return chao_mirado(float(g.alcance)) == Vector3.ZERO

	func _montar() -> void:
		pose("akg_desvio", 0.4, 0.1)
		ocupado_ate = 0.3
		_de = pes()
		_ate = pouso(chao_mirado(float(g.alcance)))
		_vulto = Node3D.new()
		add_child(_vulto)
		_vulto.top_level = true
		var m := material_vivo(BREU, 0.1)
		caixa(_vulto, Vector3(0.6, 0.75, 0.32), m, Vector3(0, 1.05, 0))
		caixa(_vulto, Vector3(0.44, 0.44, 0.44), m, Vector3(0, 1.66, 0))
		for x: float in [-1.0, 1.0]:
			caixa(_vulto, Vector3(0.24, 0.72, 0.26), m, Vector3(0.15 * x, 0.36, 0))
			caixa(_vulto, Vector3(0.18, 0.7, 0.22), m, Vector3(0.4 * x, 1.05, 0))
			caixa(_vulto, Vector3(0.1, 0.05, 0.02), material_vivo(ROXO, 2.5), Vector3(0.1 * x, 1.7, -0.23))
		apontar(_vulto, _de, dir)
		quadro("smoke-gray-48", _de + Vector3.UP, 2.6, 0.4, ROXO)
		voz("electric_teleport", _de, 0.7, -4.0, "dash")

	func _passo(_dt: float) -> void:
		if em(0.12):
			teleportar(_ate + Vector3.UP * (dono.global_position.y - _de.y))
			quadro("smoke-gray-48", _ate + Vector3.UP, 2.6, 0.4, ROXO)
			ferir(alvos_perto(_ate + Vector3.UP, 2.6), float(g.dano) * 0.6, _ate)
			arco(_ate + Vector3.UP, dir, 2.4, 300.0, ROXO, 0.25)
		if em(0.75):
			_vulto.visible = false
			ferir(alvos_perto(_de + Vector3.UP, float(g.raio)), float(g.dano), _de, 0.8)
			quadro("magic-arcane-64", _de + Vector3.UP, 7.0, 0.5)
			onda(_de, float(g.raio) * 1.3, 0.4)
			voz("dark_boom_impact", _de, 1.2, 0.0)
			tremor(0.2, 0.25)
			encerrar(0.5)


## V · Caixa Negra: a sombra fecha um cubo sobre até quatro inimigos no ponto mirado, aperta por 1,8 s e esmaga.
class CaixaNegra extends GolpeDePacote:
	var _pegos: Array[Node3D] = []
	var _lados: Array[MeshInstance3D] = []
	var _onde := Vector3.ZERO

	func recusa() -> bool:
		return chao_mirado(float(g.alcance)) == Vector3.ZERO

	func _montar() -> void:
		pose("akg_cruz", 1.0, 0.3)
		ocupado_ate = 0.7
		_onde = chao_mirado(float(g.alcance))
		circulo("infernal_2", _onde, float(g.raio), 2.6)
		for i in 6:
			_lados.append(caixa(self, Vector3.ONE, material_vivo(BREU, 0.1, 0.9)))
			_lados[i].top_level = true
			caixa(_lados[i], Vector3(1.0, 0.03, 1.02), material_vivo(ROXO, 1.8, 0.6), Vector3(0, 0.3, 0))
		voz("ominous_stinger", _onde, 0.7, 0.0, "charge")

	func _passo(_dt: float) -> void:
		var r := float(g.raio)
		if t < 0.5:
			var perto := _mais_perto(_onde + Vector3.UP, r + 3.0)
			if perto != null:
				_onde = chao(_onde.lerp(perto.global_position, 0.12))
		if em(0.5):
			for a in alvos_perto(_onde + Vector3.UP, r).slice(0, 4):
				_pegos.append(a)
				prender(a, float(g.prender))
				acertar(a, float(g.dano) * 0.2, _onde)
			voz("break_crack_door", _onde, 0.5, 0.0)
			tremor(0.2, 0.2)
		# paredes: sobem do chão, param e apertam
		var fecha := clampf(t / 0.5, 0.0, 1.0)
		var aperta := lerpf(1.0, 0.35, smoothstep(1.4, 2.25, t))
		var l := r * 0.8 * aperta
		var alto := 4.0 * fecha * lerpf(1.0, 0.5, smoothstep(1.4, 2.25, t))
		for i in 4:
			var fora := Vector3.FORWARD.rotated(Vector3.UP, i * PI * 0.5)
			_lados[i].global_transform = Transform3D(Basis.looking_at(fora, Vector3.UP) * Basis.from_scale(Vector3(l * 2.0, maxf(alto, 0.05), 0.12)), _onde + fora * l + Vector3.UP * alto * 0.5)
		for i in 2:
			_lados[4 + i].global_transform = Transform3D(Basis.from_scale(Vector3(l * 2.0, 0.1, l * 2.0)), _onde + Vector3.UP * (alto if i == 1 else 0.05))
			_lados[4 + i].visible = t > 0.45
		if em(2.3):
			for a in _pegos:
				if is_instance_valid(a):
					acertar(a, float(g.dano), _onde)
			for m in _lados:
				m.visible = false
			quadro("magic-arcane-64", _onde + Vector3.UP * 1.5, 8.0, 0.5)
			onda(_onde, r * 1.6, 0.5)
			voz("cinematic_impact_hit", _onde, 0.7, 2.0)
			tremor(0.4, 0.4)
			encerrar(0.6)
