extends RefCounted
## HORO HORO (Perona), kit de 23/12/2026: fantasmas que atravessam, desanimam e explodem. docs/frutas/FRUTAS_SEM_KIT_23_12.md


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return Negativo.new()
		"X": return MiniFantasmas.new()
		"C": return FantasmaEspecial.new()
		"V": return Procissao.new()
	return null


class Assombro extends GolpeDePacote:
	## Fantasma: cabeça redonda, cauda em gotas, olhos e boca pretos. A frente é -Z.
	func fantasma(tam: float, cor := Color("f4eefc")) -> Node3D:
		var n := Node3D.new()
		var m := material_vivo(cor, 0.9, 0.82)
		var preto := material_vivo(Color("120a18"), 0.0)
		bola(n, 0.5 * tam, m)
		for i in 3:
			bola(n, (0.36 - 0.1 * i) * tam, m, Vector3(sin(i * 1.7) * 0.12, -0.18 - 0.16 * i, 0.32 + 0.3 * i) * tam)
		for x: float in [-1.0, 1.0]:
			bola(n, 0.1 * tam, preto, Vector3(0.18 * x, 0.1, -0.43) * tam)
			bola(n, 0.13 * tam, m, Vector3(0.52 * x, -0.08, -0.05) * tam)
		bola(n, 0.13 * tam, preto, Vector3(0, -0.16, -0.42) * tam, Vector3(1.2, 0.8, 0.5))
		return n

	func desanimar(a: Node3D, seg: float) -> void:
		prender(a, seg)
		if com_dano:
			AkumaAcerto.lentidao(a, 0.45, seg + 1.5)
		quadro("aura-arcane-48", AlvosDeGolpe.centro(a), 2.0, 0.6, Color(0.8, 0.7, 1.0), 2)


## Z · Negative Hollow: três fantasmas atravessam quem encontrarem; a vítima cai em desânimo (parada 1,6 s, depois lenta).
class Negativo extends Assombro:
	func _montar() -> void:
		pose("akg_dedo", 0.6, 0.15)
		ocupado_ate = 0.35

	func _passo(_dt: float) -> void:
		for i in 3:
			if em(0.12 + i * 0.12):
				var de := peito() + dir * 0.6 + dir.cross(Vector3.UP) * (i - 1) * 0.7
				teleguiado(de, rumo(de).rotated(Vector3.UP, (1 - i) * 0.25), fantasma(0.8), {"perfura": true, "guiado": 5.0, "raio": 0.7,
					"ao_bater": func(_p: Vector3, a: Node3D) -> void:
						if a != null and primeira_vez(a, "negativo"):
							desanimar(a, float(g.prender))})
				voz("shade_sound_15", de, 1.2 + 0.1 * i, -4.0, "whoosh")
		if t > 0.5:
			encerrar(0.3)


## X · Mini Hollow: oito fantasminhas saem dos dedos, perseguem e estalam.
class MiniFantasmas extends Assombro:
	func _montar() -> void:
		pose("akg_rajada", 0.9, 0.1)
		ocupado_ate = 0.6

	func _passo(_dt: float) -> void:
		for i in 8:
			if em(0.08 + i * 0.07):
				var de := peito() + Vector3.UP * 0.3 + dir * 0.4
				var v := (rumo(de) + dir.cross(Vector3.UP) * sin(i * 2.1) * 0.7 + Vector3.UP * (0.25 + 0.2 * cos(i * 1.3))).normalized()
				teleguiado(de, v, fantasma(0.35), {"guiado": 7.0, "raio": 0.4, "explosao": 1.5, "ao_bater": func(p: Vector3, _a: Node3D) -> void:
					quadro("magic-arcane-48", p, 2.4, 0.4)
					voz("crackly_bang_hit", p, 1.3, -6.0)})
				voz("mouth_pop_click", de, 1.4, -6.0, "whoosh")
		if t > 0.7:
			encerrar(0.3)


## C · Toku-Hollow: um fantasma enorme e lento que não larga o alvo; explode em 5 m.
class FantasmaEspecial extends Assombro:
	func _montar() -> void:
		pose("akg_margarida", 0.9, 0.35)
		ocupado_ate = 0.6
		quadro("magic-arcane-64", peito() + dir * 1.5 + Vector3.UP * 0.8, 4.0, 0.5)

	func _passo(_dt: float) -> void:
		if em(0.35):
			var de := peito() + dir * 1.8 + Vector3.UP * 0.8
			teleguiado(de, rumo(de), fantasma(2.6), {"guiado": 3.2, "raio": 1.2, "explosao": 5.0, "ao_bater": func(p: Vector3, _a: Node3D) -> void:
				quadro("explosion-frost-64", p, 9.0, 0.55, Color(0.9, 0.7, 1.0))
				onda(p, 6.0, 0.5)
				voz("dark_boom_impact", p, 0.9, 2.0)
				tremor(0.35, 0.4)})
			voz("ominous_stinger", de, 1.3, -4.0, "whoosh")
			encerrar(0.4)


## V · Procissão Negativa: dez fantasmas em espiral abrem até 10 m por 3 s; quem é tocado desaba e perde vida.
class Procissao extends Assombro:
	var _f: Array[Node3D] = []

	func _montar() -> void:
		pose("akg_asa", 1.2, 0.3)
		ocupado_ate = 0.9
		circulo("arcane_2", pes(), float(g.raio), 3.2)
		for i in 10:
			var n := fantasma(0.9 + 0.3 * (i % 3), Color("f4eefc") if i % 2 == 0 else Color("ffc4e4"))
			add_child(n)
			n.top_level = true
			_f.append(n)
		voz("shade_sound_15", peito(), 0.6, 0.0, "whoosh")

	func _passo(_dt: float) -> void:
		var r := lerpf(1.5, float(g.raio), minf(1.0, t / 2.4))
		for i in _f.size():
			var ang := t * 3.4 + i * TAU / _f.size()
			var fora := Vector3(cos(ang), 0, sin(ang))
			var p := peito() + fora * r * (0.6 + 0.4 * float(i % 2)) + Vector3.UP * (0.4 + 0.5 * sin(t * 4.0 + i))
			apontar(_f[i], p, fora.cross(Vector3.UP) * -1.0)
			for a in alvos_perto(p, 1.4):
				if primeira_vez(a, "v", 0.4):
					acertar(a, float(g.dano), p)
				if primeira_vez(a, "queda"):
					desanimar(a, 2.0)
		if t > 3.0:
			for n in _f:
				quadro("magic-arcane-32", n.global_position, 1.6, 0.3)
				n.visible = false
			encerrar(0.5)
