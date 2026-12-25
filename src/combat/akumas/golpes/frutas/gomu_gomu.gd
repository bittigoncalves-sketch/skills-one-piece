extends RefCounted
## GOMU GOMU (Luffy), kit de 23/12/2026: o braço que ataca ESTICA de verdade, e o do corpo some enquanto isso. docs/frutas/FRUTAS_SEM_KIT_23_12.md
const PELE := Color("e0a479")


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return Pistola.new()
		"X": return Metralhadora.new()
		"C": return Bazuca.new()
		"V": return Elefante.new()
		"F": return Foguete.new()
	return null


class Borracha extends GolpeDePacote:
	const TAMANHO := 0.19

	## Um soco esticado: {braco, punho}. `desenhar` leva o punho até `ate`.
	func membro(grosso := 1.0, cor := PELE) -> Dictionary:
		var punho := Node3D.new()
		add_child(punho)
		punho.top_level = true
		var m := solido(cor)
		caixa(punho, Vector3(0.34, 0.32, 0.36) * grosso, m)
		for i in 4:
			caixa(punho, Vector3(0.075, 0.1, 0.06) * grosso, m, Vector3((i - 1.5) * 0.085, 0.06, -0.2) * grosso)
		return {"braco": barra(null, peito(), peito() + dir * 0.1, TAMANHO * grosso, m), "punho": punho}

	func desenhar(d: Dictionary, de: Vector3, ate: Vector3, grosso := 1.0) -> void:
		barra(d.braco, de, ate, TAMANHO * minf(grosso, 2.4))
		apontar(d.punho, ate, ate - de)

	func esconder(d: Dictionary) -> void:
		(d.braco as Node3D).visible = false
		(d.punho as Node3D).visible = false

	func ombro(lado_ := 1.0) -> Vector3:
		return peito() + Vector3.UP * 0.25 + dir.cross(Vector3.UP) * 0.34 * lado_ + dir * 0.2


## Z · Pistola: um soco reto de 18 m, ida em 0,14 s; volta como elástico.
class Pistola extends Borracha:
	var _m := {}
	var _r := Vector3.FORWARD
	var _fim := 0.0

	func _montar() -> void:
		pose("akg_vetor", 0.7, 0.16)
		ocupado_ate = 0.42

	func _passo(_dt: float) -> void:
		if em(0.16):
			_m = membro()
			_r = rumo(ombro())
			_fim = ate_a_parede(ombro(), _r, float(g.alcance))
			voz("bright_springy_boing", ombro(), 1.3, -8.0, "whoosh")
		if _m.is_empty():
			return
		var u := t - 0.16
		var d := _fim * (u / 0.14 if u < 0.14 else maxf(0.0, 1.0 - (u - 0.14) / 0.2))
		desenhar(_m, ombro(), ombro() + _r * maxf(d, 0.2))
		if u <= 0.16:
			for a in alvos_na_linha(ombro(), ombro() + _r * minf(d, _fim), 0.75):
				if primeira_vez(a):
					acertar(a, float(g.dano), pes())
					empurrar(a, _r, 3.5)
					quadro("hit-spark-48", AlvosDeGolpe.centro(a), 1.8, 0.25)
					voz("cartoon_punch", a.global_position, 0.9, 0.0)
					impacto("M")
		if u > 0.34:
			esconder(_m)
			encerrar(0.2)


## X · Metralhadora: segure; a parede de punhos dura até 3 s e segue a mira. Solte para parar.
class Metralhadora extends Borracha:
	const N := 10
	var _ms: Array[Dictionary] = []
	var _tique := 0
	var _corta := 9.0

	func _montar() -> void:
		pose("akg_punhos", 3.4, 0.12)
		for i in N:
			_ms.append(membro())

	func soltar() -> void:
		_corta = minf(_corta, maxf(t, 0.35))

	func ocupa() -> bool:
		return t < minf(_corta, 3.0)

	func _passo(_dt: float) -> void:
		var r := remirar()
		var lado := dir.cross(Vector3.UP)
		var alc := ate_a_parede(peito(), r, float(g.comprimento))
		for i in N:
			var fase := fmod(t * 6.0 + i * 0.37, 1.0)
			var alvo_ := peito() + r * alc * (1.0 - absf(fase * 2.0 - 1.0)) + (lado * sin(i * 2.4) + Vector3.UP * cos(i * 2.4)) * (0.25 + 0.09 * i)
			desenhar(_ms[i], ombro(1.0 if i % 2 == 0 else -1.0), alvo_)
		while t >= 0.12 + _tique * 0.1 and t < _corta:
			_tique += 1
			for a in no_corredor(peito(), r, alc, 2.4, 2.6):
				acertar(a, float(g.dano), pes(), {"atordoar": 0.25})
				quadro("hit-spark-32-a", AlvosDeGolpe.centro(a) + Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(-0.6, 0.6), 0), 1.1, 0.18)
			if _tique % 2 == 0:
				voz("cartoon_punch", peito() + r * 2.0, 1.2, -8.0)
		if t >= minf(_corta, 3.0):
			for a in no_corredor(peito(), r, alc, 2.4, 2.6):
				empurrar(a, r, 3.0)
			for m in _ms:
				esconder(m)
			if is_instance_valid(dono) and dono.get_meta("custom_pose", "") == "akg_punhos":
				dono.remove_meta("custom_pose")
			encerrar(0.15)

	func _canal_voltou(seg: float) -> void:
		_tique -= roundi(seg / 0.1)


## C · Bazuca: as duas palmas voltam de trás e empurram um corredor largo 9 m para longe.
class Bazuca extends Borracha:
	var _a := {}
	var _b := {}

	func _montar() -> void:
		pose("akg_garras", 0.8, 0.3)
		ocupado_ate = 0.55
		_a = membro(1.2)
		_b = membro(1.2)
		voz("reverse_whoosh", peito(), 1.2, -8.0, "whoosh")

	func _passo(_dt: float) -> void:
		var alc := ate_a_parede(peito(), dir, float(g.comprimento))
		var d := -5.0 * minf(1.0, t / 0.22)
		if t > 0.26:
			d = lerpf(-5.0, alc, minf(1.0, (t - 0.26) / 0.1))
		if t > 0.42:
			d = alc * maxf(0.0, 1.0 - (t - 0.42) / 0.16)
		desenhar(_a, ombro(), ombro() + dir * d)
		desenhar(_b, ombro(-1.0), ombro(-1.0) + dir * d)
		if em(0.34):
			ferir(no_corredor(peito(), dir, alc, 2.6, 2.6), float(g.dano), pes(), 0.0, 9.0)
			aneis_de_pressao(peito(), dir, alc, 1.3, Color.WHITE, 0.25)
			quadro("explosion-gold-48", peito() + dir * minf(alc, 5.0), 3.4, 0.35)
			voz("deep_punch_impact", peito() + dir * 2.0, 0.8, 0.0)
			impacto("F")
		if t > 0.6:
			esconder(_a)
			esconder(_b)
			encerrar(0.2)


## V · Elephant Gun: o braço infla e endurece, e um punho de 3 m atravessa 24 m.
class Elefante extends Borracha:
	const GRANDE := 9.0
	var _m := {}
	var _r := Vector3.FORWARD

	func _montar() -> void:
		pose("akg_kanabo", 1.4, 0.7)
		ocupado_ate = 1.1
		firmar(1.0)
		_m = membro(GRANDE, Color("4a3038"))
		voz("dark_boom_impact", peito(), 0.6, -6.0)

	func _passo(_dt: float) -> void:
		var de := peito() + Vector3.UP * 0.8
		if t < 0.62:          # infla acima do ombro
			var k := clampf(t / 0.55, 0.05, 1.0)
			_r = rumo(peito())
			desenhar(_m, ombro(), de - dir * 2.0 + Vector3.UP * 2.6 * k, 1.0)
			(_m.punho as Node3D).scale = Vector3.ONE * k
			return
		var u := (t - 0.62) / 0.24
		var alc := float(g.alcance)
		if em(0.62):
			voz("big_whoosh_swipe", de, 0.6, 0.0, "whoosh")
		var d := alc * minf(1.0, u)
		var ate := de + _r * d
		desenhar(_m, ombro(), ate, 2.4)
		if u <= 1.1:
			for a in alvos_na_linha(de, ate, float(g.raio)):
				if primeira_vez(a):
					ferir([a] as Array[Node3D], float(g.dano), pes(), 0.0, 9.0)
					quadro("explosion-gold-48", AlvosDeGolpe.centro(a), 5.0, 0.4)
					voz("cinematic_impact_hit", a.global_position, 0.8, 0.0)
					impacto("F")
		if em(0.88):
			onda(ate, 5.0, 0.4)
			tremor(0.35, 0.35)
		if t > 1.05:
			esconder(_m)
			encerrar(0.4)


## F · Foguete: agarra o ponto mirado (até 28 m) e se arremessa até ele; quem está no caminho leva a cabeçada.
class Foguete extends Borracha:
	var _m := {}
	var _ate := Vector3.ZERO
	var _dur := 0.0

	func _montar() -> void:
		pose("akg_cabeca", 1.1, 0.2)
		_m = membro()
		var de := peito()
		var r := rumo(de)
		_ate = de + r * maxf(ate_a_parede(de, r, float(g.alcance)) - 1.0, 1.0)
		_dur = de.distance_to(_ate) / float(g.velocidade)
		ocupado_ate = 0.2 + _dur

	func _passo(_dt: float) -> void:
		var de := ombro()
		if t < 0.16:
			desenhar(_m, de, de.lerp(_ate, t / 0.16))
			return
		if em(0.16):
			mover((_ate - peito()).normalized() * float(g.velocidade), _dur, true)
			voz("bright_springy_boing", de, 0.9, -4.0, "dash")
		if peito().distance_to(_ate) > 1.0 and t < 0.16 + _dur:
			desenhar(_m, de, _ate)
			traco(peito(), peito() - (_ate - peito()).normalized() * 1.5, Color.WHITE, 0.2, 0.3, 0.4)
		else:
			esconder(_m)
		for a in alvos_perto(peito(), 1.6):
			if primeira_vez(a):
				ferir([a] as Array[Node3D], float(g.dano), pes(), 0.0, 4.0)
				quadro("hit-spark-48", AlvosDeGolpe.centro(a), 2.0, 0.25)
				voz("cartoon_punch", a.global_position, 0.7, 0.0)
		if t > 0.24 + _dur:
			esconder(_m)
			encerrar(0.2)
