extends RefCounted
## BISU BISU (Cracker), kit de 23/12/2026: biscoito duro como armadura, espada e exército. docs/frutas/FRUTAS_SEM_KIT_23_12.md
const MASSA := Color("c98a45")
const CASCA := Color("8a5525")


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return Rosca.new()
		"X": return Soldados.new()
		"C": return Escudo.new()
		"V": return Chuva.new()
	return null


class Assado extends GolpeDePacote:
	## Espada-pretzel: lâmina trançada com a ponta em -Z.
	func espada(pai: Node3D, comprimento: float) -> void:
		var massa := solido(MASSA)
		var casca := solido(CASCA)
		var n := int(comprimento / 0.35)
		for i in n:
			caixa(pai, Vector3(0.34, 0.14, 0.42), massa if i % 2 == 0 else casca, Vector3(0, 0, -i * 0.35), Vector3(0, 0, i * 35.0))
		caixa(pai, Vector3(0.16, 0.12, 0.5), massa, Vector3(0, 0, -n * 0.35))

	func migalhas(onde: Vector3, tam: float) -> void:
		AkumaVisual.estouro(get_tree(), onde, MASSA, CASCA, tam * 0.4, 18, 4.0)
		quadro("smoke-dust-48", onde, tam * 1.4, 0.5)


## Z · Rosca de Pretzel: a espada gira como broca e fura 10 m à frente.
class Rosca extends Assado:
	var _lamina: Node3D

	func _montar() -> void:
		pose("akg_vetor", 0.6, 0.16)
		ocupado_ate = 0.4

	func _passo(_dt: float) -> void:
		if em(0.14):
			_lamina = Node3D.new()
			add_child(_lamina)
			_lamina.top_level = true
			espada(_lamina, 3.2)
			voz("sword_unsheathe_2", peito(), 1.0, -4.0, "snap")
		if _lamina == null:
			return
		var alc := float(g.comprimento)
		var q := clampf((t - 0.14) / 0.2, 0.0, 1.0)
		var de := peito() + dir * 0.6
		var r := rumo(de)
		var fim := ate_a_parede(de, r, alc)
		apontar(_lamina, de + r * maxf(fim * q - 3.2, 0.0), r)
		_lamina.rotate_object_local(Vector3.FORWARD, t * 30.0)
		for a in no_corredor(de, r, fim * q + 0.1, 1.8, 2.4):
			if primeira_vez(a):
				acertar(a, float(g.dano), de)
				empurrar(a, r, 2.5)
				migalhas(AlvosDeGolpe.centro(a), 1.2)
				voz("break_crack_door", a.global_position, 1.3)
		if t > 0.5:
			_lamina.visible = false
			encerrar(0.3)


## X · Soldados Biscoito: três bonecos saem do chão, correm atrás do inimigo por 3 s e batem três vezes cada.
class Soldados extends Assado:
	var _tropa: Array[Dictionary] = []

	func _montar() -> void:
		pose("akg_margarida", 0.6, 0.2)
		ocupado_ate = 0.4

	func _boneco() -> Node3D:
		var n := Node3D.new()
		add_child(n)
		n.top_level = true
		var m := solido(MASSA)
		var c := solido(CASCA)
		caixa(n, Vector3(0.6, 0.7, 0.36), m, Vector3(0, 1.05, 0))
		caixa(n, Vector3(0.42, 0.42, 0.42), c, Vector3(0, 1.65, 0))
		for x: float in [-1.0, 1.0]:
			caixa(n, Vector3(0.2, 0.7, 0.24), c, Vector3(0.17 * x, 0.35, 0))
			caixa(n, Vector3(0.2, 0.62, 0.22), m, Vector3(0.42 * x, 1.05, 0))
			caixa(n, Vector3(0.08, 0.08, 0.02), material_vivo(Color.WHITE, 1.0), Vector3(0.1 * x, 1.7, -0.22))
		var e := Node3D.new()
		n.add_child(e)
		e.position = Vector3(0.45, 0.9, -0.2)
		espada(e, 1.1)
		return n

	func _passo(dt: float) -> void:
		if em(0.2):
			var lado := dir.cross(Vector3.UP)
			for i in 3:
				var p := chao(pes() + dir * 1.6 + lado * (i - 1) * 1.5)
				var n := _boneco()
				n.global_position = p
				migalhas(p + Vector3.UP * 0.5, 1.4)
				_tropa.append({"n": n, "bateu": 0, "pronto": 0.0, "alvo": null})
			voz("break_crack_door", pes(), 0.8)
		for i in _tropa.size():
			var d := _tropa[i]
			var n: Node3D = d.n
			if not is_instance_valid(d.alvo):
				var lista := alvos_perto(n.global_position + Vector3.UP, 26.0)
				lista.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.global_position.distance_squared_to(n.global_position) < b.global_position.distance_squared_to(n.global_position))
				d.alvo = lista[i % lista.size()] if not lista.is_empty() else null
			var rel := dir * 5.0
			if is_instance_valid(d.alvo):
				rel = ((d.alvo as Node3D).global_position - n.global_position) * Vector3(1, 0, 1)
			if rel.length() > 1.5:
				var p := n.global_position + rel.normalized() * float(g.velocidade) * dt
				n.global_position = chao(p)
				apontar(n, n.global_position, rel)
				n.rotate_object_local(Vector3.FORWARD, sin(t * 18.0 + i) * 0.12)
			elif t >= d.pronto and d.bateu < 3 and is_instance_valid(d.alvo):
				d.pronto = t + 0.45
				d.bateu += 1
				acertar(d.alvo, float(g.dano), n.global_position)
				arco(n.global_position + Vector3.UP * 1.1, rel.normalized(), 1.4, 110.0, MASSA)
				voz("sword_slash", n.global_position, 1.1, -6.0, "snap")
		if t > 3.4:
			for d in _tropa:
				migalhas((d.n as Node3D).global_position + Vector3.UP, 1.4)
				(d.n as Node3D).visible = false
			encerrar(0.4)


## C · Armadura de Biscoito: 1,6 s imune atrás do escudo; ao quebrar, os estilhaços ferem um cone de 9 m.
class Escudo extends Assado:
	var _disco: Node3D

	func _montar() -> void:
		pose("akg_cruz", 1.7, 0.2)
		ocupado_ate = 1.6
		if com_dano:
			YamiImunidade.ligar(dono, "bisu_c")
		_disco = Node3D.new()
		add_child(_disco)
		_disco.top_level = true
		var cil := CylinderMesh.new()
		cil.top_radius = 1.25
		cil.bottom_radius = 1.25
		cil.height = 0.22
		cil.radial_segments = 12
		malha(_disco, cil, solido(MASSA), Vector3.ZERO, Vector3(90, 0, 0))
		for i in 9:          # furinhos do biscoito
			var a := i * TAU / 8.0
			bola(_disco, 0.09, solido(CASCA), Vector3.ZERO if i == 8 else Vector3(cos(a), sin(a), 0) * 0.8 + Vector3(0, 0, -0.1))
		voz("deep_punch_impact", peito(), 0.7)

	func _soltar() -> void:
		if com_dano and is_instance_valid(dono):
			YamiImunidade.desligar(dono, "bisu_c")

	func _exit_tree() -> void:
		_soltar()
		super()

	func _passo(_dt: float) -> void:
		if t < 1.6:
			apontar(_disco, peito() + dir * 0.9, dir)
			_disco.scale = Vector3.ONE * minf(1.0, t * 8.0)
		if em(1.6):
			_disco.visible = false
			_soltar()
			var de := peito()
			ferir(alvos_no_cone(pes(), dir, 9.0, 80.0), float(g.dano), pes(), 0.0, 4.0)
			volume_cone(de, dir, 9.0, 80.0, MASSA, 0.25)
			for i in 5:
				migalhas(de + dir.rotated(Vector3.UP, (i - 2) * 0.3) * (2.0 + i % 3 * 2.0), 1.6)
			voz("break_crack_door", de, 0.7, 0.0)
			tremor(0.2, 0.2)
			encerrar(0.4)


## V · Chuva de Pretzel: dezesseis espadas gigantes cravam-se em volta do ponto mirado, perseguindo quem corre.
class Chuva extends Assado:
	var _onde := Vector3.ZERO

	func recusa() -> bool:
		return chao_mirado(float(g.alcance)) == Vector3.ZERO

	func _montar() -> void:
		pose("akg_kanabo_alto", 0.9, 0.3)
		ocupado_ate = 0.6
		_onde = chao_mirado(float(g.alcance))
		circulo("arcane_1", _onde, float(g.raio), 2.4)
		voz("big_whoosh_swipe", _onde, 0.7, -4.0, "whoosh")

	func _passo(dt: float) -> void:
		var perto := _mais_perto(_onde + Vector3.UP, 10.0)
		if perto != null and t < 2.0:
			_onde = chao(_onde.move_toward(Vector3(perto.global_position.x, _onde.y, perto.global_position.z), 4.0 * dt))
		for i in 16:
			if em(0.4 + i * 0.1):
				var ang := i * 2.4
				var p := chao(_onde + Vector3(cos(ang), 0, sin(ang)) * float(g.raio) * (0.15 + 0.8 * fmod(i * 0.37, 1.0)))
				if i % 4 == 0 and perto != null:
					p = chao(perto.global_position)
				_cair(p, i)
		if t > 2.4:
			encerrar(0.6)

	func _cair(p: Vector3, i: int) -> void:
		var n := Node3D.new()
		add_child(n)
		n.top_level = true
		espada(n, 2.8)
		var de := p + Vector3(rng.randf_range(-2, 2), 14.0, rng.randf_range(-2, 2))
		apontar(n, de, p - de)
		var tw := n.create_tween()
		tw.tween_property(n, "global_position", p + (de - p).normalized() * 2.2, 0.16)
		tw.tween_callback(func() -> void:
			ferir(alvos_perto(p + Vector3.UP, 2.0), float(g.dano), p)
			migalhas(p + Vector3.UP * 0.3, 1.5)
			if i % 2 == 0:
				voz("break_crack_door", p, 1.1, -5.0)
				tremor(0.08, 0.12))
		tw.tween_interval(0.7)
		tw.tween_property(n, "scale", Vector3.ONE * 0.01, 0.2)
		tw.tween_callback(n.queue_free)

	func _canal_voltou(seg: float) -> void:
		super(seg)
		var novo := chao_mirado(float(g.alcance))
		if novo != Vector3.ZERO:
			_onde = novo
		circulo("arcane_1", _onde, float(g.raio), 2.0)


