extends RefCounted
## BOMU BOMU (Mr. 5), kit de 23/12/2026: o corpo inteiro é explosivo. docs/frutas/FRUTAS_SEM_KIT_23_12.md


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return Canhao.new()
		"X": return ChuteBomba.new()
		"C": return Revolver.new()
		"V": return CorpoInteiro.new()
	return null


class Explosivo extends GolpeDePacote:
	func explodir(onde: Vector3, tam: float, tom := 1.0) -> void:
		quadro("explosion-fire-64-a" if tam > 2.5 else "explosion-fire-48-b", onde + Vector3.UP * tam * 0.35, tam * 1.5, 0.45)
		quadro("smoke-gray-64", onde + Vector3.UP * tam * 0.7, tam * 1.1, 0.8, Color(1, 1, 1, 0.6))
		onda(onde, tam * 1.2, 0.3)
		voz("big_explosion_burst" if tam > 2.5 else "grenade_explosion_impact", onde, tom)
		tremor(0.05 * tam, 0.25)

	func bomba(raio: float) -> Node3D:
		var n := Node3D.new()
		bola(n, raio, solido(Color("3a302c")))
		quadro("flame-fire-32", Vector3(0, raio, 0), raio * 2.4, 0.4, Color.WHITE, 0, n)
		return n


## Z · Canhão do Nariz: uma bolinha rápida que curva um pouco e explode em 2,6 m.
class Canhao extends Explosivo:
	func _montar() -> void:
		pose("akg_dedo", 0.5, 0.12)
		ocupado_ate = 0.3

	func _passo(_dt: float) -> void:
		if em(0.12):
			var de := peito() + Vector3.UP * 0.45 + dir * 0.4
			teleguiado(de, rumo(de), bomba(0.16), {"guiado": 3.0, "raio": 0.4, "explosao": 2.6, "ao_bater": func(p: Vector3, _a: Node3D) -> void: explodir(p, 2.6)})
			voz("mouth_pop_click", de, 0.8, 0.0, "cannon")
			encerrar(0.3)


## X · Chute-Bomba: avança 5 m com a perna acesa e detona no contato.
class ChuteBomba extends Explosivo:
	func _montar() -> void:
		pose("akg_chute", 0.7, 0.28)
		ocupado_ate = 0.5
		mover(dir * 18.0, 0.28)
		voz("fast_air_whoosh", pes(), 0.9, -4.0, "dash")

	func _passo(_dt: float) -> void:
		if t < 0.28:
			quadro("flame-fire-32", pes() + Vector3.UP * 0.4, 0.8, 0.25)
		if em(0.30) or (t > 0.1 and not _ja.has(0.30) and not alvos_perto(peito() + dir, 1.4).is_empty()):
			_ja[0.30] = true
			var c := peito() + dir * 1.3
			ferir(alvos_perto(c, float(g.raio)), float(g.dano), pes(), 0.0, 5.0)
			explodir(c, float(g.raio))
			encerrar(0.4)


## C · Revólver de Bafo: seis tiros invisíveis em leque que perseguem de leve; só o clarão mostra onde bateram.
class Revolver extends Explosivo:
	func _montar() -> void:
		pose("akg_rajada", 0.8, 0.1)
		ocupado_ate = 0.55

	func _passo(_dt: float) -> void:
		for i in 6:
			if em(0.1 + i * 0.075):
				var de := peito() + dir * 0.6
				var v := rumo(de).rotated(Vector3.UP, (i - 2.5) * 0.09)
				var n := Node3D.new()
				bola(n, 0.12, material_vivo(Color(1, 0.8, 0.6), 0.6, 0.35))
				teleguiado(de, v, n, {"guiado": 4.0, "raio": 0.4, "explosao": 1.5, "ao_bater": func(p: Vector3, _a: Node3D) -> void: explodir(p, 1.5, 1.2)})
				quadro("smoke-dust-48", de, 0.7, 0.3)
				voz("soft_poof", de, 1.2, -2.0, "whoosh")
		if t > 0.6:
			encerrar(0.3)


## V · Bomba de Corpo Inteiro: 0,9 s incandescendo parado, depois tudo em 8 m voa. Quem está colado leva mais.
class CorpoInteiro extends Explosivo:
	var _brasa: MeshInstance3D

	func _montar() -> void:
		pose("akg_punhos", 1.3, 0.9)
		ocupado_ate = 1.2
		firmar(1.1)
		_brasa = bola(self, 1.0, material_vivo(Color("ff6a1e"), 2.0, 0.35))
		_brasa.top_level = true
		circulo("alchemy_1", pes(), float(g.raio), 0.95, Vector3.UP, Color(1, 0.5, 0.2))
		voz("electric_power_up", peito(), 0.7)

	func _passo(_dt: float) -> void:
		if t < 0.9:
			_brasa.global_position = peito()
			_brasa.scale = Vector3.ONE * (0.9 + 0.5 * t + 0.12 * sin(t * t * 60.0))
		if em(0.9):
			_brasa.visible = false
			var r := float(g.raio)
			ferir(alvos_perto(peito(), r), float(g.dano), pes(), 0.0, 7.0)
			ferir(alvos_perto(peito(), r * 0.4), float(g.dano) * 0.4, pes())
			explodir(peito(), r * 0.45, 0.7)
			for i in 8:
				quadro("explosion-fire-64-b", peito() + Vector3(cos(i * TAU / 8), 0.1, sin(i * TAU / 8)) * r * 0.75 + Vector3.UP * 0.4, 2.6, 0.4 + 0.03 * i)
			encerrar(0.8)
