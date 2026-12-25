extends RefCounted
## NIKYU NIKYU (Kuma), kit de 23/12/2026: tudo que a almofada toca é repelido, até o ar. docs/frutas/FRUTAS_SEM_KIT_23_12.md
const ROSA := Color("ff9ec0")


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return PadHo.new()
		"X": return Tsuppari.new()
		"C": return Repelir.new()
		"V": return UrsusShock.new()
	return null


class Almofada extends GolpeDePacote:
	## Pata translúcida: a almofada e quatro dedos, de frente para -Z.
	func pata(tam: float, alfa := 0.6) -> Node3D:
		var n := Node3D.new()
		var ar := material_vivo(Color("dff4ff"), 0.9, alfa * 0.5)
		var m := material_vivo(ROSA, 1.1, alfa)
		bola(n, 0.62 * tam, ar, Vector3.ZERO, Vector3(1, 1, 0.45))
		bola(n, 0.27 * tam, m, Vector3(0, -0.12, -0.12) * tam, Vector3(1.15, 0.9, 0.6))
		for i in 4:
			var a := PI * (0.2 + 0.2 * i)
			bola(n, 0.1 * tam, m, Vector3(cos(a) * 0.38, sin(a) * 0.32, -0.12) * tam, Vector3(0.9, 1.2, 0.6))
		return n


## Z · Pad Hō: uma pata de ar à velocidade da luz (44 m/s), empurra 6 m.
class PadHo extends Almofada:
	func _montar() -> void:
		pose("akg_vetor", 0.5, 0.12)
		ocupado_ate = 0.3

	func _passo(_dt: float) -> void:
		if em(0.12):
			var de := peito() + dir * 0.8
			var r := rumo(de)
			teleguiado(de, r, pata(1.6), {"guiado": 2.0, "raio": 0.9, "ao_bater": func(p: Vector3, a: Node3D) -> void:
				onda(p, 2.2, 0.3)
				quadro("explosion-frost-48", p, 2.6, 0.35)
				voz("deep_punch_impact", p, 1.2, 0.0)
				if a != null:
					empurrar(a, r, 6.0)})
			aneis_de_pressao(de, r, 2.5, 0.7, ROSA, 0.2)
			voz("space_swoosh", de, 1.2, -4.0, "whoosh")
			encerrar(0.3)


## X · Tsuppari Pad Hō: segure para uma saraivada de patas que perseguem (até 2,6 s). Solte para parar.
class Tsuppari extends Almofada:
	var _corta := 9.0
	var _n := 0

	func _montar() -> void:
		pose("akg_punhos", 3.0, 0.1)

	func soltar() -> void:
		_corta = minf(_corta, maxf(t, 0.3))

	func ocupa() -> bool:
		return t < minf(_corta, 2.6)

	func _passo(_dt: float) -> void:
		if t >= minf(_corta, 2.6):
			if is_instance_valid(dono) and dono.get_meta("custom_pose", "") == "akg_punhos":
				dono.remove_meta("custom_pose")
			encerrar(0.2)
			return
		while t >= 0.1 + _n * 0.11:
			var r := remirar()
			var lado := r.cross(Vector3.UP).normalized()
			var s := 1.0 if _n % 2 == 0 else -1.0
			var de := peito() + r * 0.7 + lado * 0.45 * s + Vector3.UP * sin(_n * 1.9) * 0.4
			teleguiado(de, r + lado * s * 0.1, pata(0.8), {"guiado": 5.0, "raio": 0.6, "extra": {"atordoar": 0.25}, "ao_bater": func(p: Vector3, _a: Node3D) -> void: quadro("hit-spark-white-32", p, 1.4, 0.2)})
			voz("soft_poof", de, 1.3, -4.0, "whoosh")
			_n += 1

	func _canal_voltou(seg: float) -> void:
		_n -= roundi(seg / 0.11)


## C · Repelir: bate a palma no próprio corpo e reaparece até 26 m adiante; o ar deslocado derruba quem está na chegada.
class Repelir extends Almofada:
	var _de := Vector3.ZERO
	var _ate := Vector3.ZERO

	func recusa() -> bool:
		return chao_mirado(float(g.alcance)) == Vector3.ZERO

	func _montar() -> void:
		pose("akg_desvio", 0.4, 0.1)
		ocupado_ate = 0.3
		_de = pes()
		_ate = pouso(chao_mirado(float(g.alcance)))
		var p := pata(2.0)
		add_child(p)
		p.top_level = true
		apontar(p, peito() + dir * 0.4, -dir)
		sumir_em(p, 0.25)
		voz("soft_poof", _de, 0.7, 2.0, "dash")

	func _passo(_dt: float) -> void:
		if em(0.12):
			teleportar(_ate + Vector3.UP * (dono.global_position.y - _de.y))
			traco(_de + Vector3.UP, _ate + Vector3.UP, ROSA, 0.3, 0.5, 0.4)
			ferir(alvos_perto(_ate + Vector3.UP, float(g.raio)), float(g.dano), _ate, 0.0, 5.0)
			onda(_ate, float(g.raio) * 1.4, 0.4)
			quadro("steam-48", _ate + Vector3.UP, 4.0, 0.6)
			voz("deep_boom_hit", _ate, 1.2, 0.0)
			tremor(0.15, 0.2)
			encerrar(0.4)


## V · Ursus Shock: comprime o ar por 1,1 s numa bolha com a marca da pata, lança-a devagar, e ela persegue até estourar em 9 m.
class UrsusShock extends Almofada:
	var _bolha: Node3D

	func _montar() -> void:
		pose("akg_garras", 1.4, 1.0)
		ocupado_ate = 1.2
		firmar(1.1)
		_bolha = pata(1.0, 0.8)
		add_child(_bolha)
		_bolha.top_level = true
		circulo("celestial_2", pes(), 4.0, 1.2, Vector3.UP, ROSA)
		voz("reverse_whoosh", peito(), 0.5, 0.0, "charge")

	func _passo(_dt: float) -> void:
		if t < 1.1:
			var k := lerpf(6.0, 0.9, smoothstep(0.0, 1.0, t))          # de enorme a do tamanho da mão: é ar COMPRIMIDO
			apontar(_bolha, peito() + dir * 1.3, dir)
			_bolha.scale = Vector3.ONE * k
			if primeira_vez(dono, "anel", 0.2):
				onda(pes(), k * 1.2, 0.2)
		if em(1.1):
			_bolha.visible = false
			var de := peito() + dir * 1.3
			teleguiado(de, rumo(de), pata(1.1, 0.9), {"guiado": 4.0, "raio": 0.8, "explosao": float(g.raio), "ao_bater": func(p: Vector3, _a: Node3D) -> void: _estourar(p)})
			encerrar(0.4)

	func _estourar(p: Vector3) -> void:
		var r := float(g.raio)
		for a in alvos_perto(p, r):
			empurrar(a, (a.global_position - p) * Vector3(1, 0, 1) + dir * 0.1, 8.0, 0.25)
		var e := bola(self, r, material_vivo(Color("ffe3ee"), 1.6, 0.35))
		e.top_level = true
		e.global_position = p
		e.scale = Vector3.ONE * 0.1
		var tw := e.create_tween()
		tw.tween_property(e, "scale", Vector3.ONE, 0.22).set_ease(Tween.EASE_OUT)
		tw.tween_property(e, "scale", Vector3.ONE * 0.01, 0.25)
		tw.tween_callback(e.queue_free)
		for i in 3:
			onda(p, r * (0.7 + 0.3 * i), 0.4 + 0.15 * i)
		quadro("explosion-frost-64", p, r * 1.6, 0.6, Color(1, 0.85, 0.92))
		voz("big_explosion_burst", p, 0.6, 4.0)
		tremor(0.55, 0.7)
