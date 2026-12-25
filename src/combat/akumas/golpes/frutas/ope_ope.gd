extends RefCounted
## OPE OPE (Law), kit de 23/12/2026: dentro da Room, distância não protege ninguém. docs/frutas/FRUTAS_SEM_KIT_23_12.md
const SALA := Color("6fd6ff")


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return InjectionShot.new()
		"X": return Takt.new()
		"C": return Shambles.new()
		"V": return GammaKnife.new()
		"F": return RadioKnife.new()
	return null


class Cirurgia extends GolpeDePacote:
	## A Room: cúpula azul translúcida que abre de estalo e some.
	func room(centro: Vector3, raio: float, dur: float) -> void:
		var m := bola(self, raio, material_vivo(SALA, 0.8, 0.14))
		m.top_level = true
		m.global_position = centro
		m.scale = Vector3.ONE * 0.05
		var tw := m.create_tween()
		tw.tween_property(m, "scale", Vector3.ONE, 0.12).set_ease(Tween.EASE_OUT)
		tw.tween_interval(dur)
		tw.tween_property(m, "scale", Vector3.ONE * 0.01, 0.15)
		tw.tween_callback(m.queue_free)
		circulo("holo_1", chao(centro), raio, dur + 0.25)
		voz("glassy_shimmer", centro, 0.7, -6.0, "whoosh")


## Z · Injection Shot: estocada que atravessa 18 m num risco de luz.
class InjectionShot extends Cirurgia:
	func _montar() -> void:
		pose("akg_vetor", 0.5, 0.14)
		ocupado_ate = 0.32
		voz("sword_unsheathe_2", peito(), 1.4, -6.0, "snap")

	func _passo(_dt: float) -> void:
		if em(0.14):
			var de := peito() + dir * 0.5
			var r := rumo(de)
			var fim := ate_a_parede(de, r, float(g.alcance))
			traco(de, de + r * fim, Color.WHITE, 0.16, 0.1)
			traco(de, de + r * fim, SALA, 0.28, 0.3, 0.5)
			for i in 4:
				circulo("holo_1", de + r * fim * (0.15 + 0.22 * i), 0.7, 0.35, r)
			for a in alvos_na_linha(de, de + r * fim, 0.8):
				acertar(a, float(g.dano), de, {"atordoar": 0.5})
				quadro("hit-spark-frost-32", AlvosDeGolpe.centro(a), 2.2, 0.3)
				impacto("M")
			voz("sword_slash", de, 1.3, -2.0, "snap")
			encerrar(0.4)


## X · Takt: ergue cinco pedaços de chão com o dedo e os arremessa; cada pedra procura o alvo.
class Takt extends Cirurgia:
	var _pedras: Array[Node3D] = []

	func _montar() -> void:
		pose("akg_dedo", 1.0, 0.4)
		ocupado_ate = 0.6
		room(peito(), 5.0, 0.7)
		for i in 5:
			var n := Node3D.new()
			add_child(n)
			n.top_level = true
			var m := solido(Color("8c8478"))
			caixa(n, Vector3(0.9, 0.7, 0.8), m)
			caixa(n, Vector3(0.6, 0.5, 0.9), m, Vector3(0.2, 0.3, 0.1), Vector3(20, 30, 10))
			caixa(n, Vector3(0.92, 0.12, 0.82), solido(Color("5f9440")), Vector3(0, 0.38, 0))
			_pedras.append(n)

	func _passo(_dt: float) -> void:
		var lado := dir.cross(Vector3.UP)
		for i in 5:
			var de := pes() + lado * (i - 2) * 1.5 + Vector3.UP * (2.6 + 0.4 * (i % 2)) * minf(1.0, t / 0.4) + dir * 0.6
			if not _ja.has(0.45 + i * 0.09):
				_pedras[i].global_position = de
				_pedras[i].rotation = Vector3(t * 2.0, t * 3.0 + i, 0)
			if em(0.45 + i * 0.09):
				remove_child(_pedras[i])
				teleguiado(de, rumo(de), _pedras[i], {"guiado": 6.0, "raio": 0.8, "explosao": 1.8, "ao_bater": func(p: Vector3, _a: Node3D) -> void:
					quadro("smoke-dust-48", p, 3.0, 0.5)
					voz("deep_boom_hit", p, 1.2, -4.0)
					tremor(0.1, 0.15)})
				voz("fast_air_whoosh", de, 0.9, -5.0, "whoosh")
		if t > 0.95:
			encerrar(0.3)


## C · Shambles: troca de lugar com o inimigo mirado (até 32 m), que chega atordoado. Chefe não sai do lugar: o usuário aparece às costas dele.
class Shambles extends Cirurgia:
	var _alvo: Node3D
	var _de := Vector3.ZERO

	func recusa() -> bool:
		return da_mira() == null

	func _montar() -> void:
		pose("akg_dedo", 0.5, 0.12)
		ocupado_ate = 0.3
		_alvo = da_mira()
		_de = dono.global_position
		if _alvo != null:
			room((peito() + AlvosDeGolpe.centro(_alvo)) * 0.5, peito().distance_to(_alvo.global_position) * 0.5 + 3.0, 0.3)

	func _passo(_dt: float) -> void:
		if em(0.16):
			if is_instance_valid(_alvo):
				var la := _alvo.global_position
				var chefe := imune_a_prisao(_alvo)
				if chefe:
					var costas := _alvo.global_basis.z.normalized() * Vector3(1, 0, 1)
					teleportar(la + (costas.normalized() if costas.length() > 0.1 else dir) * 2.2)
				else:
					teleportar(la)
					if com_dano:
						_alvo.global_position = _de
						prender(_alvo, float(g.prender))
				acertar(_alvo, float(g.dano), la, {"atordoar": 0.5})
				for p: Vector3 in [la, _de]:
					quadro("magic-ice-48", p + Vector3.UP * 0.3, 2.8, 0.4)
				voz("electric_teleport", la, 1.1, 0.0, "dash")
				voz("electric_teleport", _de, 0.9, -4.0, "dash")
			encerrar(0.4)


## V · Gamma Knife: salta até o alvo (12 m) e crava a lâmina de radiação: dano de dentro para fora, em três ondas.
class GammaKnife extends Cirurgia:
	var _faca: Node3D
	var _alvo: Node3D
	var _verde := Color("7dffb0")

	func _montar() -> void:
		pose("akg_vetor2", 1.2, 0.35)
		ocupado_ate = 0.9
		room(peito(), 9.0, 1.1)
		_alvo = da_mira()
		if _alvo != null:
			var rel := (_alvo.global_position - dono.global_position) * Vector3(1, 0, 1)
			var falta := clampf(rel.length() - 1.4, 0.0, 12.0)
			if falta > 0.2:
				mover(rel.normalized() * falta / 0.24, 0.24)
		_faca = Node3D.new()
		add_child(_faca)
		_faca.top_level = true
		caixa(_faca, Vector3(0.1, 0.1, 1.3), material_vivo(Color.WHITE, 2.4, 0.95), Vector3(0, 0, -0.65))
		caixa(_faca, Vector3(0.26, 0.26, 1.4), material_vivo(_verde, 1.6, 0.4), Vector3(0, 0, -0.65))
		voz("electric_power_up", peito(), 1.3, -4.0, "charge")

	func _passo(_dt: float) -> void:
		apontar(_faca, peito() + dir * (0.3 + 0.5 * smoothstep(0.26, 0.36, t)), dir)
		_faca.visible = t < 0.9
		if em(0.34):
			var pegos := alvos_na_linha(peito(), peito() + dir * 2.8, 1.0)
			_alvo = o_mais_perto(pegos, peito())
			if _alvo != null:
				prender(_alvo, float(g.prender))
				tremor(0.15, 0.15)
		for i in 3:
			if em(0.36 + i * 0.22) and is_instance_valid(_alvo):
				acertar(_alvo, float(g.dano) * [0.2, 0.3, 0.5][i], peito(), {"atordoar": 0.5})
				quadro("explosion-toxic-64", AlvosDeGolpe.centro(_alvo), 2.4 + 1.6 * i, 0.35)
				onda(AlvosDeGolpe.centro(_alvo), 1.5 + 1.5 * i, 0.3)
				voz("crackly_bang_hit" if i < 2 else "cinematic_impact_hit", _alvo.global_position, 0.8, 0.0)
				impacto("F" if i == 2 else "L")
		if t > 1.0:
			_faca.visible = false
			encerrar(0.4)


## F · Radio Knife: um corte circular que alcança 14 m em 200°; os cortados não se mexem por 1,4 s.
class RadioKnife extends Cirurgia:
	func _montar() -> void:
		pose("akg_sabre", 0.7, 0.2)
		ocupado_ate = 0.5
		room(peito(), float(g.alcance), 0.45)

	func _passo(_dt: float) -> void:
		if em(0.2):
			var r := float(g.alcance)
			for i in 4:
				arco(peito() + Vector3.UP * (i - 1.5) * 0.12, dir, r * (0.55 + 0.15 * i), 200.0, Color.WHITE if i % 2 == 0 else SALA, 0.28, 0.16)
			for a in alvos_no_cone(pes(), dir, r, 200.0, 3.0):
				acertar(a, float(g.dano), peito())
				prender(a, float(g.prender))
				quadro("hit-spark-frost-32", AlvosDeGolpe.centro(a), 2.4, 0.3)
			voz("sword_slash", peito(), 0.8, 2.0, "snap")
			impacto("M")
			encerrar(0.5)
