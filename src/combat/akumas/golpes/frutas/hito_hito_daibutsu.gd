extends RefCounted
## HITO HITO, modelo Daibutsu (Sengoku), kit de 23/12/2026: palmas de ouro e ondas de choque. docs/frutas/FRUTAS_SEM_KIT_23_12.md
const OURO := Color("ffcf45")


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return Palma.new()
		"X": return Pisada.new()
		"C": return Iluminacao.new()
		"V": return OndaDeChoque.new()
	return null


class Dourado extends GolpeDePacote:
	func ouro() -> StandardMaterial3D:
		var m := solido(OURO)
		m.metallic = 0.45
		m.roughness = 0.35
		m.emission_enabled = true
		m.emission = OURO
		m.emission_energy_multiplier = 0.25
		return m

	## Mão aberta de ouro, palma para -Z.
	func mao(esc: float) -> Node3D:
		var n := Node3D.new()
		var m := ouro()
		caixa(n, Vector3(1.0, 1.0, 0.3) * esc, m)
		for i in 4:
			caixa(n, Vector3(0.2, 0.75 - absf(i - 1.6) * 0.08, 0.24) * esc, m, Vector3((i - 1.5) * 0.25, 0.85, 0) * esc)
		caixa(n, Vector3(0.22, 0.6, 0.24) * esc, m, Vector3(-0.62, 0.15, 0) * esc, Vector3(0, 0, 35))
		return n


## Z · Palma do Buda: a mão gigante voa 20 m, atravessa os inimigos e os leva junto.
class Palma extends Dourado:
	func _montar() -> void:
		pose("akg_vetor", 0.7, 0.2)
		ocupado_ate = 0.45

	func _passo(_dt: float) -> void:
		if em(0.2):
			var de := peito() + dir * 0.8
			var r := rumo(de)
			teleguiado(de, r, mao(1.5), {"perfura": true, "guiado": 0.0, "raio": 1.6, "vida": float(g.alcance) / float(g.velocidade),
				"ao_bater": func(p: Vector3, a: Node3D) -> void:
					quadro("explosion-gold-48", p, 3.0, 0.35)
					voz("deep_boom_hit", p, 0.9, 0.0)
					if a != null:
						empurrar(a, r, 6.0)})
			aneis_de_pressao(de, r, 5.0, 1.4, OURO, 0.3)
			voz("big_whoosh_swipe", de, 0.7, -2.0, "whoosh")
			impacto("M")
			encerrar(0.4)


## X · Pisada do Buda: um pé de ouro desce no ponto mirado e afunda o chão; quem está embaixo fica preso 1 s.
class Pisada extends Dourado:
	var _onde := Vector3.ZERO
	var _pe: Node3D

	func recusa() -> bool:
		return chao_mirado(float(g.alcance)) == Vector3.ZERO

	func _montar() -> void:
		pose("akg_kanabo_alto", 0.8, 0.45)
		ocupado_ate = 0.5
		_onde = chao_mirado(float(g.alcance))
		circulo("xianxia_1", _onde, float(g.raio), 1.0, Vector3.UP, OURO)
		_pe = Node3D.new()
		add_child(_pe)
		_pe.top_level = true
		var m := ouro()
		caixa(_pe, Vector3(2.2, 0.9, 4.0), m, Vector3(0, 0.45, 0))
		caixa(_pe, Vector3(1.7, 5.0, 1.7), m, Vector3(0, 3.0, 1.1))
		for i in 5:
			caixa(_pe, Vector3(0.38, 0.55, 0.6), m, Vector3((i - 2) * 0.44, 0.3, -2.2))
		voz("shade_sound_15", _onde, 0.6, -4.0, "whoosh")

	func _passo(_dt: float) -> void:
		var q := clampf((t - 0.25) / 0.2, 0.0, 1.0)
		apontar(_pe, _onde + Vector3.UP * 11.0 * (1.0 - q * q), dir)
		if em(0.45):
			ferir(alvos_perto(_onde + Vector3.UP, float(g.raio)), float(g.dano), _onde, 1.0)
			onda(_onde, float(g.raio) * 1.6, 0.5)
			quadro("smoke-dust-48", _onde + Vector3.UP, 5.0, 0.6)
			voz("dark_boom_impact", _onde, 0.8, 2.0)
			tremor(0.4, 0.4)
		if t > 0.9:
			_pe.scale = Vector3.ONE * maxf(0.01, 1.0 - (t - 0.9) / 0.2)
		if t > 1.1:
			_pe.visible = false
			encerrar(0.3)


## C · Iluminação: 1,2 s em posição de lótus; o halo cura 18% da vida e repele quem chegar perto.
class Iluminacao extends Dourado:
	func _montar() -> void:
		pose("akg_cruz", 1.4, 0.3)
		ocupado_ate = 1.2
		firmar(1.2)
		circulo("alchemy_1", pes(), float(g.raio), 1.6, Vector3.UP, OURO)
		circulo("xianxia_1", peito() + Vector3.UP * 0.8 - dir * 0.5, 1.3, 1.6, dir, OURO)
		quadro("aura-gold-48", peito(), 3.0, 0.7, Color.WHITE, 2)
		voz("bell_chime_synth", peito(), 0.6, 0.0, "snap")

	func _passo(_dt: float) -> void:
		for i in 6:
			if em(0.2 + i * 0.2):
				curar(0.03)
				ferir(alvos_perto(peito(), float(g.raio)), float(g.dano), pes(), 0.0, 1.6)
				onda(pes(), float(g.raio), 0.3)
		if t > 1.3:
			encerrar(0.4)


## V · Onda de Choque do Daibutsu: as duas palmas abrem uma esfera de ouro que cresce até 15 m. Fere na hora em que passa por cada um.
class OndaDeChoque extends Dourado:
	var _esfera: MeshInstance3D

	func _montar() -> void:
		pose("akg_garras", 1.5, 0.6)
		ocupado_ate = 1.1
		firmar(1.0)
		_esfera = bola(self, 1.0, material_vivo(OURO, 1.4, 0.3))
		_esfera.top_level = true
		quadro("aura-gold-48", peito(), 4.0, 0.6)
		voz("ominous_stinger", peito(), 0.8, -4.0, "charge")

	func _passo(_dt: float) -> void:
		var r := 0.6 + 0.8 * minf(1.0, t / 0.6)
		if t > 0.6:
			r = lerpf(1.4, float(g.raio), 1.0 - pow(1.0 - minf(1.0, (t - 0.6) / 0.55), 2.0))
			for a in na_esfera(peito(), r):
				if primeira_vez(a):
					ferir([a] as Array[Node3D], float(g.dano), pes(), 0.0, 9.0)
					quadro("explosion-gold-48", AlvosDeGolpe.centro(a), 3.0, 0.35)
		_esfera.global_position = peito()
		_esfera.scale = Vector3.ONE * r
		if em(0.6):
			voz("cinematic_impact_hit", peito(), 0.6, 3.0)
			for i in 3:
				onda(pes(), float(g.raio) * (0.6 + 0.2 * i), 0.4 + 0.15 * i)
			tremor(0.5, 0.6)
		if t > 1.2:
			_esfera.visible = false
			encerrar(0.5)
