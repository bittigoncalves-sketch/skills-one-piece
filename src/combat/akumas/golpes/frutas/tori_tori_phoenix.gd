extends RefCounted
## TORI TORI, modelo Fênix (Marco), kit de 23/12/2026: chama azul que fere e cura. docs/frutas/FRUTAS_SEM_KIT_23_12.md
const AZUL := Color("35b8ff")
const OURO := Color("ffd84a")


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return Garra.new()
		"X": return Penas.new()
		"C": return Restauracao.new()
		"V": return Ascensao.new()
	return null


class Chama extends GolpeDePacote:
	func fogo(onde: Vector3, tam: float, dur := 0.4) -> void:
		quadro("flame-frost-48", onde, tam, dur, Color(0.75, 0.95, 1.0))

	## Ave de chama com asas abertas, voando para -Z. Devolve [nó, asa esquerda, asa direita].
	func ave(tam: float) -> Array:
		var n := Node3D.new()
		var m := material_vivo(AZUL, 1.8, 0.85)
		var o := material_vivo(OURO, 1.8, 0.9)
		bola(n, 0.4 * tam, m, Vector3.ZERO, Vector3(0.8, 0.8, 1.6))
		bola(n, 0.22 * tam, m, Vector3(0, 0.22, -0.65) * tam)
		caixa(n, Vector3(0.1, 0.1, 0.3) * tam, o, Vector3(0, 0.2, -0.95) * tam)
		for i in 3:
			caixa(n, Vector3(0.12, 0.04, 1.3) * tam, o if i == 1 else m, Vector3((i - 1) * 0.2, 0, 1.2) * tam, Vector3(0, (i - 1) * 14.0, 0))
		var asas := []
		for x: float in [-1.0, 1.0]:
			var a := Node3D.new()
			n.add_child(a)
			for i in 5:
				caixa(a, Vector3(0.36, 0.06, 0.95 - 0.13 * i) * tam, m if i < 4 else o, Vector3((0.45 + 0.34 * i) * x, 0.03 * i, 0.08 * i) * tam)
			asas.append(a)
		return [n, asas[0], asas[1]]


## Z · Garra da Fênix: voa em chamas até 14 m na direção da mira e chuta tudo o que atravessa.
class Garra extends Chama:
	var _fim := 0.0
	var _ave: Array = []

	func _montar() -> void:
		pose("akg_chute", 0.7, 0.2)
		var r := rumo(peito())
		var d := ate_a_parede(peito(), r, float(g.comprimento))
		_fim = maxf(d - 0.8, 0.5) / float(g.velocidade)
		ocupado_ate = 0.1 + _fim
		mover(r * float(g.velocidade), _fim, true)
		_ave = ave(1.3)
		add_child(_ave[0])
		_ave[0].top_level = true
		mira = r
		voz("fire_magic_fireball", peito(), 1.3, -2.0, "dash")

	func _passo(_dt: float) -> void:
		apontar(_ave[0], peito() + mira * 0.4, mira)
		_ave[1].rotation.z = -sin(t * 24.0) * 0.6
		_ave[2].rotation.z = sin(t * 24.0) * 0.6
		fogo(peito() - mira * 0.8, 1.6)
		for a in alvos_perto(peito(), 1.8):
			if primeira_vez(a):
				ferir([a] as Array[Node3D], float(g.dano), pes(), 0.0, 4.0)
				quadro("explosion-frost-48", AlvosDeGolpe.centro(a), 3.0, 0.35)
				voz("deep_punch_impact", a.global_position, 1.1, 0.0)
				impacto("M")
		if t > _fim + 0.08:
			_ave[0].visible = false
			encerrar(0.3)


## X · Penas Azuis: oito penas em chamas abrem como leque e fecham sobre os inimigos.
class Penas extends Chama:
	func _montar() -> void:
		pose("akg_asa", 0.8, 0.15)
		ocupado_ate = 0.5

	func _passo(_dt: float) -> void:
		for i in 8:
			if em(0.12 + i * 0.04):
				var k := (i - 3.5) / 3.5
				var lado := dir.cross(Vector3.UP)
				var de := peito() + lado * k * 1.6 + Vector3.UP * (0.9 - absf(k) * 0.5)
				var n := Node3D.new()
				caixa(n, Vector3(0.18, 0.05, 0.8), material_vivo(AZUL, 2.0))
				caixa(n, Vector3(0.05, 0.07, 0.9), material_vivo(OURO, 2.0))
				quadro("flame-frost-48", Vector3(0, 0, 0.5), 0.9, 0.4, Color.WHITE, 0, n)
				teleguiado(de, rumo(de) + lado * k * 0.9 + Vector3.UP * 0.2, n, {"guiado": 9.0, "raio": 0.45, "ao_bater": func(p: Vector3, _a: Node3D) -> void: quadro("hit-spark-frost-32", p, 1.6, 0.25)})
				if i % 2 == 0:
					voz("fast_air_whoosh", de, 1.4, -6.0, "whoosh")
		if t > 0.6:
			encerrar(0.3)


## C · Chama da Restauração: 2 s de chama azul; cura 24% da vida de quem usa e metade disso dos jogadores a até 6 m.
class Restauracao extends Chama:
	func _montar() -> void:
		pose("akg_cruz", 1.2, 0.3)
		ocupado_ate = 0.6
		circulo("celestial_2", pes(), 6.0, 2.3, Vector3.UP, Color(0.6, 0.9, 1.0))
		voz("magical_heal_chime", peito(), 0.9, 0.0, "whoosh")

	func _passo(_dt: float) -> void:
		for i in 8:
			if em(0.2 + i * 0.25):
				curar(0.03)
				if com_dano:
					for p in get_tree().get_nodes_in_group("player"):
						if p != dono and (p as Node3D).global_position.distance_to(dono.global_position) <= 6.0 and float(p.health) > 0.0:
							p.health = minf(float(p.max_health), float(p.health) + float(p.max_health) * 0.015)
				for k in 4:
					var a := k * TAU / 4 + i
					fogo(pes() + Vector3(cos(a), 0.3 + 0.16 * i, sin(a)) * Vector3(1.0, 1.0, 1.0), 1.1, 0.5)
		if t > 2.2:
			encerrar(0.4)


## V · Ascensão da Fênix: a ave gigante nasce do chão, sobe em espiral e três anéis de fogo azul varrem 10 m.
class Ascensao extends Chama:
	var _ave: Array = []

	func _montar() -> void:
		pose("akg_asa", 1.5, 0.45)
		ocupado_ate = 1.1
		firmar(1.0)
		circulo("xianxia_1", pes(), float(g.raio), 2.0, Vector3.UP, AZUL)
		_ave = ave(3.4)
		add_child(_ave[0])
		_ave[0].top_level = true
		voz("fireball_spell_burst", peito(), 0.7, 0.0, "charge")

	func _passo(_dt: float) -> void:
		var ang := t * 5.0
		var fora := Vector3(cos(ang), 0, sin(ang))
		var alto := lerpf(-2.0, 11.0, smoothstep(0.1, 1.7, t))
		apontar(_ave[0], pes() + fora * 3.2 + Vector3.UP * alto, Vector3(-sin(ang), 0.6, cos(ang)))
		_ave[1].rotation.z = -sin(t * 11.0) * 0.5
		_ave[2].rotation.z = sin(t * 11.0) * 0.5
		fogo((_ave[0] as Node3D).global_position, 3.0, 0.5)
		for i in 3:
			var ini := 0.45 + i * 0.4
			if em(ini):
				onda(pes(), float(g.raio), 0.45)
				voz("fireball_spell_burst", peito(), 0.9 + 0.1 * i, 2.0)
				tremor(0.25, 0.3)
				for k in 12:
					var a := k * TAU / 12
					fogo(pes() + Vector3(cos(a), 0.12, sin(a)) * float(g.raio) * (0.4 + 0.25 * i), 3.0, 0.5)
				ferir(alvos_perto(peito(), float(g.raio)), float(g.dano), pes(), 0.5 if i < 2 else 0.0, 7.0 if i == 2 else 0.0)
		if t > 1.8:
			_ave[0].visible = false
			quadro("explosion-frost-64", (_ave[0] as Node3D).global_position, 8.0, 0.6)
			encerrar(0.5)
