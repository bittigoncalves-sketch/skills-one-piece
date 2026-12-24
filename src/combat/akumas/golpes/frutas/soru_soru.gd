extends RefCounted
## SORU SORU (Big Mom), kit de 23/12/2026: Prometheus, Zeus, almas arrancadas e Ikoku. docs/frutas/FRUTAS_SEM_KIT_23_12.md


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return Prometheus.new()
		"X": return Zeus.new()
		"C": return VidaOuPrazer.new()
		"V": return Ikoku.new()
	return null


class Homie extends GolpeDePacote:
	func rosto(n: Node3D, tam: float, cor := Color("2a0c06")) -> void:
		var m := material_vivo(cor, 0.0)
		for x: float in [-1.0, 1.0]:
			bola(n, 0.1 * tam, m, Vector3(0.2 * x, 0.12, -0.46) * tam, Vector3(0.8, 1.3, 0.5))
		caixa(n, Vector3(0.42, 0.09, 0.05) * tam, m, Vector3(0, -0.16, -0.47) * tam)


## Z · Prometheus: o sol vivo sai rindo atrás do inimigo e explode em 3 m, deixando fogo por 2 s.
class Prometheus extends Homie:
	var _fogo := Vector3.INF
	var _desde := 0.0

	func _montar() -> void:
		pose("akg_vetor", 0.7, 0.2)
		ocupado_ate = 0.4

	func _passo(_dt: float) -> void:
		if em(0.2):
			var de := peito() + Vector3.UP * 0.6 + dir * 0.8
			var n := Node3D.new()
			bola(n, 0.55, material_vivo(Color("ffb52e"), 1.8))
			for i in 10:
				var a := i * TAU / 10
				caixa(n, Vector3(0.16, 0.5, 0.16), material_vivo(Color("ff5a1e"), 1.8), Vector3(cos(a), sin(a), 0) * 0.72, Vector3(0, 0, rad_to_deg(a) - 90))
			rosto(n, 1.1)
			quadro("flame-fire-64", Vector3(0, 0.3, 0.4), 2.4, 0.5, Color.WHITE, 0, n)
			teleguiado(de, rumo(de), n, {"guiado": 5.0, "raio": 0.8, "explosao": 3.0, "ao_bater": func(p: Vector3, _a: Node3D) -> void:
				_fogo = chao(p)
				_desde = t
				quadro("explosion-fire-64-a", p, 6.0, 0.5)
				voz("fireball_spell_burst", p, 0.8, 0.0)
				tremor(0.2, 0.25)})
			voz("fire_magic_fireball", de, 0.8, -2.0, "whoosh")
		if _fogo != Vector3.INF:
			for i in 5:
				if t >= _desde + 0.4 * (i + 1) and not _ja.has("f%d" % i):
					_ja["f%d" % i] = true
					ferir(alvos_perto(_fogo + Vector3.UP, 3.0), float(g.fogo), _fogo)
					for k in 3:
						quadro("flame-fire-48", _fogo + Vector3(rng.randf_range(-2, 2), 0.7, rng.randf_range(-2, 2)), 1.8, 0.45)
		if t > 0.5 and tiros_no_ar() == 0 and (_fogo == Vector3.INF or t > _desde + 2.1):
			encerrar(0.4)


## X · Zeus: a nuvem corre sobre o alvo e desce quatro raios, um a cada 0,3 s, sempre em cima de onde ele está.
class Zeus extends Homie:
	var _nuvem: Node3D
	var _onde := Vector3.ZERO

	func recusa() -> bool:
		return chao_mirado(float(g.alcance)) == Vector3.ZERO

	func _montar() -> void:
		pose("akg_dedo", 0.7, 0.2)
		ocupado_ate = 0.45
		_onde = chao_mirado(float(g.alcance))
		_nuvem = Node3D.new()
		add_child(_nuvem)
		_nuvem.top_level = true
		var m := material_vivo(Color("f3f0ff"), 0.5)
		for i in 7:
			bola(_nuvem, 0.7 + 0.25 * (i % 3), m, Vector3(cos(i * 0.9) * 1.1, sin(i * 1.7) * 0.25, sin(i * 0.9) * 0.8))
		rosto(_nuvem, 2.2, Color("2b1440"))
		_nuvem.global_position = peito() + Vector3.UP * 3.0

	func _passo(dt: float) -> void:
		var a := _mais_perto(_onde + Vector3.UP, 8.0)
		if a != null:
			_onde = chao(_onde.move_toward(Vector3(a.global_position.x, _onde.y, a.global_position.z), 9.0 * dt))
		var quer := _onde + Vector3.UP * 7.0
		_nuvem.global_position = _nuvem.global_position.lerp(quer, 1.0 - exp(-12.0 * dt))
		for i in 4:
			if em(0.4 + i * 0.3):
				_raio(_onde)
		if t > 1.7:
			quadro("smoke-gray-64", _nuvem.global_position, 4.0, 0.5)
			_nuvem.visible = false
			encerrar(0.4)

	func _raio(p: Vector3) -> void:
		var antes := _nuvem.global_position
		for k in 6:
			var ate := p if k == 5 else antes.lerp(p, 1.0 / (6 - k)) + Vector3(rng.randf_range(-0.7, 0.7), 0, rng.randf_range(-0.7, 0.7))
			traco(antes, ate, Color.WHITE, 0.14, 0.16)
			traco(antes, ate, Color("ffe14d"), 0.24, 0.42, 0.5)
			antes = ate
		ferir(alvos_perto(p + Vector3.UP, 2.2), float(g.dano), p, 0.0, 0.0, {"atordoar": 0.4})
		quadro("hit-spark-48", p + Vector3.UP * 0.4, 3.2, 0.25)
		onda(p, 2.6, 0.3)
		voz("crackly_bang_hit", p, 0.8, 2.0)
		tremor(0.14, 0.15)


## C · Vida ou Prazer: até quatro inimigos num cone de 14 m têm a alma puxada; cada fio cura 5% da vida do usuário.
class VidaOuPrazer extends Homie:
	var _pegos: Array[Node3D] = []

	func _montar() -> void:
		pose("akg_garras", 1.2, 0.3)
		ocupado_ate = 0.8
		circulo("infernal_2", pes(), 3.0, 1.3, Vector3.UP, Color("ff9ad0"))
		voz("ominous_stinger", peito(), 1.0, -2.0, "charge")

	func _passo(_dt: float) -> void:
		if em(0.3):
			_pegos.assign(alvos_no_cone(pes(), dir, float(g.alcance), 90.0, 4.0).slice(0, 4))
			for a in _pegos:
				prender(a, float(g.prender))
		for i in 4:
			if em(0.4 + i * 0.22):
				for a in _pegos:
					if is_instance_valid(a):
						acertar(a, float(g.dano), peito())
						_alma(AlvosDeGolpe.centro(a))
						if i == 3:
							curar(0.05)
		if t > 1.4:
			encerrar(0.4)

	func _alma(de: Vector3) -> void:
		var n := Node3D.new()
		add_child(n)
		n.top_level = true
		bola(n, 0.2, material_vivo(Color("ffd1f0"), 2.0, 0.85))
		quadro("aura-arcane-32", Vector3.ZERO, 0.9, 0.5, Color(1, 0.7, 0.9), 0, n)
		n.global_position = de
		var meio := de.lerp(peito(), 0.5) + Vector3.UP * 1.8
		var tw := n.create_tween()
		tw.tween_method(func(q: float) -> void: n.global_position = de.lerp(meio, q).lerp(meio.lerp(peito(), q), q), 0.0, 1.0, 0.45)
		tw.tween_callback(n.queue_free)


## V · Ikoku: a lâmina de Napoleon solta uma lança de ar de 34 m que abre o caminho inteiro.
class Ikoku extends Homie:
	var _antes := 0.0
	var _r := Vector3.FORWARD
	var _frente: Node3D

	func _montar() -> void:
		pose("akg_kanabo_alto", 1.3, 0.65)
		ocupado_ate = 1.0
		firmar(0.95)
		quadro("aura-fire-48", peito() + Vector3.UP * 0.6, 3.6, 0.6)
		voz("electric_power_up", peito(), 0.6, 0.0, "charge")

	func _passo(_dt: float) -> void:
		if em(0.65):
			_r = rumo(peito())
			if absf(_r.y) < 0.35:
				_r = Vector3(_r.x, 0, _r.z).normalized()
			_frente = Node3D.new()
			add_child(_frente)
			_frente.top_level = true
			var m := material_vivo(Color("ff7ab8"), 2.0, 0.55)
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 1.9
			cone.height = 7.0
			cone.radial_segments = 12
			malha(_frente, cone, m, Vector3(0, 0, 1.5), Vector3(-90, 0, 0))
			malha(_frente, cone, material_vivo(Color.WHITE, 2.4, 0.8), Vector3(0, 0, 0.8), Vector3(-90, 0, 0)).scale = Vector3(0.45, 0.9, 0.45)
			voz("cinematic_impact_hit", peito(), 0.6, 4.0)
			tremor(0.5, 0.6)
		if _frente == null:
			return
		var alc := ate_a_parede(peito(), _r, float(g.alcance))
		var d := minf(alc, (t - 0.65) * float(g.velocidade))
		apontar(_frente, peito() + _r * d, _r)
		for a in alvos_na_linha(peito() + _r * _antes, peito() + _r * d, float(g.raio)):
			if primeira_vez(a):
				ferir([a] as Array[Node3D], float(g.dano), pes(), 0.0, 8.0)
				quadro("explosion-fire-64-b", AlvosDeGolpe.centro(a), 4.4, 0.4)
				voz("deep_boom_hit", a.global_position, 0.9, 0.0)
		if int(d / 3.0) != int(_antes / 3.0):
			onda(chao(peito() + _r * d), 3.4, 0.35)
			quadro("smoke-dust-48", chao(peito() + _r * d) + Vector3.UP * 0.6, 3.0, 0.5)
		_antes = d
		if d >= alc:
			quadro("explosion-fire-64-a", peito() + _r * alc, 7.0, 0.5)
			_frente.visible = false
			_frente = null
			encerrar(0.6)
