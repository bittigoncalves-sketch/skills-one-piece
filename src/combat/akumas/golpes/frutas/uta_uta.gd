extends RefCounted
## UTA UTA (Uta), kit de 23/12/2026: notas que perseguem, pautas que amarram e o palco. docs/frutas/FRUTAS_SEM_KIT_23_12.md
const CORES := [Color("ff5b6e"), Color("ffd84a"), Color("6be0ff"), Color("c58bff")]


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return Notas.new()
		"X": return Pauta.new()
		"C": return Lancas.new()
		"V": return Palco.new()
	return null


class Canto extends GolpeDePacote:
	func nota(tam: float, cor: Color) -> Node3D:
		var n := Node3D.new()
		var m := material_vivo(cor, 1.6)
		bola(n, 0.26 * tam, m, Vector3(-0.1, -0.3, 0) * tam, Vector3(1.2, 0.85, 0.7))
		caixa(n, Vector3(0.07, 0.95, 0.07) * tam, m, Vector3(0.16, 0.12, 0) * tam)
		caixa(n, Vector3(0.36, 0.13, 0.07) * tam, m, Vector3(0.33, 0.5, 0) * tam, Vector3(0, 0, -28))
		return n


## Z · Colcheias: quatro notas em compasso, cada uma num tom, todas atrás do alvo.
class Notas extends Canto:
	func _montar() -> void:
		pose("akg_dedo", 0.8, 0.1)
		ocupado_ate = 0.5

	func _passo(_dt: float) -> void:
		for i in 4:
			if em(0.1 + i * 0.12):
				var de := peito() + dir * 0.6 + dir.cross(Vector3.UP) * (0.5 if i % 2 == 0 else -0.5) + Vector3.UP * 0.4
				teleguiado(de, rumo(de) + dir.cross(Vector3.UP) * (0.3 if i % 2 == 0 else -0.3), nota(1.0, CORES[i]), {"guiado": 7.0, "raio": 0.55, "ao_bater": func(p: Vector3, _a: Node3D) -> void:
					quadro("magic-holy-48", p, 2.0, 0.35, CORES[i])
					onda(p, 1.6, 0.25)})
				voz("bell_chime_synth", de, [1.0, 1.26, 1.5, 2.0][i], -4.0, "snap")
		if t > 0.6:
			encerrar(0.3)


## X · Pauta: cinco linhas correm 24 m pelo ar, fazem a curva até o inimigo e o amarram por 1,8 s.
class Pauta extends Canto:
	var _pos := Vector3.ZERO
	var _v := Vector3.FORWARD
	var _andou := 0.0
	var _preso: Node3D

	func _montar() -> void:
		pose("akg_garras", 0.8, 0.15)
		ocupado_ate = 0.45
		_pos = peito() + dir * 0.6
		_v = rumo(_pos)
		voz("glockenspiel_success_chime", _pos, 1.0, -4.0, "whoosh")

	func _passo(dt: float) -> void:
		if t < 0.14:
			return
		if _preso != null:
			if t > ocupado_ate + 0.1:
				encerrar(0.3)
			return
		var a := _mais_perto(_pos, 12.0)
		if a != null:
			var quer := (AlvosDeGolpe.centro(a) - _pos).normalized()
			var ang := _v.angle_to(quer)
			if ang > 0.001:
				_v = _v.slerp(quer, minf(1.0, 6.0 * dt / ang)).normalized()
		var passo := float(g.velocidade) * dt
		var prox := _pos + _v * passo
		var lado := _v.cross(Vector3.UP).normalized()
		var alto := lado.cross(_v).normalized()
		for i in 5:
			var fora := alto * (i - 2) * 0.22 + alto * sin(_andou * 1.3) * 0.25
			traco(_pos + fora, prox + fora * 1.0, CORES[i % 4], 0.5, 0.06)
		if em(0.2 + int(_andou / 3.0) * 100.0):
			var n := nota(0.6, CORES[int(_andou / 3.0) % 4])
			add_child(n)
			n.top_level = true
			n.global_position = _pos
			sumir_em(n, 0.5)
		_andou += passo
		for v in alvos_na_linha(_pos, prox, 1.0):
			_preso = v
			acertar(v, float(g.dano), pes())
			prender(v, float(g.prender))
			for i in 5:
				var an := anel(v.global_position + Vector3.UP * (i - 2) * 0.32, 0.75, CORES[i % 4], 0.05)
				sumir_em(an, float(g.prender))
			quadro("magic-holy-48", AlvosDeGolpe.centro(v), 3.0, 0.4)
			voz("fantasy_crystal_chime", v.global_position, 1.0, 0.0)
			ocupado_ate = maxf(ocupado_ate, t)
			break
		if not bate_parede(_pos, prox).is_empty() or _andou > float(g.alcance):
			encerrar(0.4)
		_pos = prox


## C · Lanças do Refrão: seis lanças douradas nascem no alto e descem, uma por batida, sobre quem estiver mais perto da mira.
class Lancas extends Canto:
	var _onde := Vector3.ZERO

	func recusa() -> bool:
		return chao_mirado(float(g.alcance)) == Vector3.ZERO

	func _montar() -> void:
		pose("akg_kanabo_alto", 0.8, 0.25)
		ocupado_ate = 0.5
		_onde = chao_mirado(float(g.alcance))
		circulo("alchemy_1", _onde + Vector3.UP * 9.0, 3.4, 1.8, Vector3.DOWN)

	func _passo(_dt: float) -> void:
		for i in 6:
			if em(0.35 + i * 0.16):
				var a := _mais_perto(_onde + Vector3.UP, 9.0)
				var p := chao(a.global_position) if a != null else chao(_onde + Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * 2.0)
				var de := _onde + Vector3.UP * 9.0 + Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * 2.2
				var n := Node3D.new()
				add_child(n)
				n.top_level = true
				var m := material_vivo(Color("ffe27a"), 2.0)
				caixa(n, Vector3(0.12, 0.12, 3.2), m, Vector3(0, 0, 1.2))
				caixa(n, Vector3(0.5, 0.1, 0.5), m, Vector3(0, 0, -0.5), Vector3(0, 45, 0))
				apontar(n, de, p - de)
				var tw := n.create_tween()
				tw.tween_property(n, "global_position", p, 0.12)
				tw.tween_callback(func() -> void:
					ferir(alvos_perto(p + Vector3.UP, 1.9), float(g.dano), p, 0.35)
					quadro("magic-holy-48", p + Vector3.UP, 2.8, 0.35)
					voz("bell_chime_synth", p, 0.75 + 0.12 * i, 0.0)
					tremor(0.1, 0.12))
				tw.tween_interval(0.35)
				tw.tween_property(n, "scale", Vector3.ONE * 0.01, 0.12)
				tw.tween_callback(n.queue_free)
		if t > 1.5:
			encerrar(0.6)

	func _canal_voltou(seg: float) -> void:
		super(seg)
		var novo := chao_mirado(float(g.alcance))
		if novo != Vector3.ZERO:
			_onde = novo
		circulo("alchemy_1", _onde + Vector3.UP * 9.0, 3.4, 1.4, Vector3.DOWN)


## V · Tot Musica: o palco abre 11 m em volta; por 3,2 s quem está dentro é levado pela música e apanha no compasso. O final explode.
class Palco extends Canto:
	var _notas: Array[Node3D] = []

	func _montar() -> void:
		pose("akg_margarida", 1.6, 0.3)
		ocupado_ate = 1.2
		var r := float(g.raio)
		circulo("kamon_2", pes(), r * 0.55, 3.6)
		circulo("arcane_1", pes(), r, 3.6, Vector3.UP, Color("ff9ad0"))
		for i in 12:
			var n := nota(1.2, CORES[i % 4])
			add_child(n)
			n.top_level = true
			_notas.append(n)
		voz("glockenspiel_success_chime", peito(), 0.7, 2.0, "charge")

	func _passo(_dt: float) -> void:
		var r := float(g.raio)
		for i in 12:
			var ang := t * 1.6 + i * TAU / 12
			_notas[i].global_position = pes() + Vector3(cos(ang), 0, sin(ang)) * r * (0.45 + 0.5 * float(i % 2)) + Vector3.UP * (1.4 + 0.6 * sin(t * 6.5 + i))
		for i in 6:
			if em(0.5 + i * 0.48):
				for a in alvos_perto(peito(), r):
					acertar(a, float(g.dano), pes(), {"atordoar": 0.5})
					if primeira_vez(a, "danca"):
						prender(a, 2.8)
					quadro("magic-holy-32", AlvosDeGolpe.centro(a) + Vector3.UP, 1.5, 0.35, CORES[i % 4])
				onda(pes(), r, 0.4)
				voz("bell_chime_synth", peito(), [1.0, 1.12, 1.26, 1.5, 1.26, 1.68][i], 2.0, "snap")
		if em(3.4):
			ferir(alvos_perto(peito(), r), float(g.final), pes(), 0.0, 6.0)
			for i in 12:
				quadro("explosion-gold-48", _notas[i].global_position, 3.6, 0.45, CORES[i % 4])
				_notas[i].visible = false
			voz("cinematic_impact_hit", peito(), 0.8, 2.0)
			tremor(0.4, 0.5)
			encerrar(0.6)
