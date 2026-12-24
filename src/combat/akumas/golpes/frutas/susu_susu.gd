extends RefCounted
## Susu Susu no Mi, fuligem (19/12/2026, especificação do dono + kit do Codex): Z Caçada de Karasu, X Lanças de Fuligem,
## C Enxame de Corvos, F Voo dos Sete Corvos. Números em `AkumaRegras`. Os corvos se movem e detectam em TODOS os peers; dano só no servidor.

static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return Karasu.new()
		"X": return Lancas.new()
		"C": return Enxame.new()
		"F": return Voo.new()
	return null


class Fuligem extends AkumaGolpe:
	const Pecas := preload("res://src/combat/akumas/susu_pecas.gd")
	const CLIPE := "res://assets/animations/codex/susu_susu_%s.res"
	const POSE := "codex"
	const FUMO := Color("1a1622")
	const BRASA := Color("ff8a2a")
	var _solta_em := -1.0

	func corpo(clipe: String, de: float, ate: float, segura := false) -> void:
		if dono.get("_yaw") != null:
			dono.set("_yaw", atan2(-dir.x, -dir.z))
		var anim := _animador()
		var caminho := CLIPE % clipe
		if anim != null and ResourceLoader.exists(caminho):
			anim.play_baked(load(caminho), 1.0, de, "", ate, segura)

	func travar_pose(seg: float) -> void:
		ocupado_ate = t + seg
		dono.set_meta("custom_pose", POSE)
		_solta_em = t + seg

	func _physics_process(dt: float) -> void:
		if _solta_em >= 0.0 and t >= _solta_em:
			_largar()
		super._physics_process(dt)

	func _largar() -> void:
		_solta_em = -1.0
		if is_instance_valid(dono) and dono.get_meta("custom_pose", "") == POSE:
			dono.remove_meta("custom_pose")

	func _animador() -> Node:
		var rig = dono.get("_rig")
		return rig.procedural() if rig != null and rig.has_method("procedural") else null

	func modelo() -> Node3D:
		return dono.call("modelo_visual") if dono.has_method("modelo_visual") else null

	func visiveis() -> Array[Node3D]:
		return AkumaAcerto.alvos(get_tree(), dono)

	static func virado(rumo_: Vector3) -> Basis:
		return Basis.looking_at(rumo_, Vector3.UP if absf(rumo_.y) < 0.99 else Vector3.RIGHT, true)

	func solto(nome: String, onde: Vector3, escala := 1.0, base := Basis.IDENTITY) -> MeshInstance3D:
		var m: MeshInstance3D = Pecas.peca(nome, self)
		m.top_level = true
		m.global_transform = Transform3D(base.scaled_local(Vector3.ONE * escala), onde)
		return m

	## Nuvem de fuligem que incha e some.
	func baforada(onde: Vector3, raio: float, dur := 0.45, nome := "Z | Acerto 1 • fumaça") -> void:
		var m := solto(nome, onde, raio * 0.3, Basis(Vector3.UP, rng.randf() * TAU))
		var tw := m.create_tween()
		tw.tween_property(m, "scale", Vector3.ONE * raio, dur * 0.4).set_ease(Tween.EASE_OUT)
		tw.tween_property(m, "scale", Vector3.ONE * 0.01, dur * 0.6)
		tw.tween_callback(m.queue_free)

	func cinzas(onde: Vector3, raio := 0.6, n := 18) -> void:
		var p := poeira(self, n, 0.7, 0.11, FUMO)
		p.top_level = true
		p.global_position = onde
		p.emission_sphere_radius = raio * 0.5
		p.one_shot = true
		p.explosiveness = 0.95
		p.initial_velocity_max = 2.0 + raio * 2.0
		p.finished.connect(p.queue_free)
		AkumaVisual.estouro(get_tree(), onde, FUMO, BRASA, raio, maxi(n / 5, 3), 4.0)      # poucas brasas laranja

	## Cinza em cubinhos OPACOS. (As partículas do projeto somam luz: preto nelas some.)
	func poeira(pai: Node3D, n: int, vida: float, tam: float, cor: Color) -> CPUParticles3D:
		var p := CPUParticles3D.new()
		p.amount = mini(n, 80)
		p.lifetime = vida
		p.local_coords = false
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		p.emission_sphere_radius = 0.08
		p.spread = 180.0
		p.initial_velocity_min = 0.1
		p.initial_velocity_max = 0.6
		p.gravity = Vector3(0, -1.0, 0)
		var cubo := BoxMesh.new()
		cubo.size = Vector3.ONE * tam
		p.mesh = cubo
		p.material_override = AkumaGolpe.material_vivo(cor)
		var curva := Curve.new()
		curva.add_point(Vector2(0, 1))
		curva.add_point(Vector2(1, 0))
		p.scale_amount_curve = curva
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pai.add_child(p)
		p.emitting = true
		return p

	## Um trecho de fita escura (rastro), de comprimento 1 no eixo Z: quem move escala.
	func fita_escura(alfa: float) -> MeshInstance3D:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(FUMO.r, FUMO.g, FUMO.b, alfa)
		var m := AkumaGolpe.malha(self, BoxMesh.new(), mat)
		m.top_level = true
		m.visible = false
		return m

	# ---- corvos: posição própria, rumo pela tangente, asas batendo, rastro curvo ----
	func ave(onde: Vector3, escala: float, segmentos := 4) -> Dictionary:
		var no: Node3D = Pecas.corvo(self, escala)
		no.global_position = onde
		var rastro: Array[MeshInstance3D] = []
		for i in segmentos:
			rastro.append(fita_escura(0.75 * (1.0 - i / float(segmentos))))
		poeira(no, 6, 0.6, 0.07, FUMO)
		return {"no": no, "pos": onde, "escala": escala, "fase": rng.randf() * TAU, "antes": [onde], "rastro": rastro, "conta": 0}

	func voar(c: Dictionary, onde: Vector3, dt: float) -> void:
		var de: Vector3 = c.pos
		var v := onde - de
		c.pos = onde
		var no: Node3D = c.no
		var base := virado(v.normalized()) if v.length_squared() > 0.00001 else no.global_basis.orthonormalized()
		no.global_transform = Transform3D(base.scaled_local(Vector3.ONE * float(c.escala)), onde)
		c.fase += dt * 20.0
		Pecas.bater(no, c.fase)
		c.conta += 1
		if int(c.conta) % 3 == 0:                     # o rastro guarda posições a cada 3 quadros: acompanha a curva
			(c.antes as Array).push_front(onde)
			if (c.antes as Array).size() > (c.rastro as Array).size() + 1:
				(c.antes as Array).pop_back()
		var pontos: Array = [onde] + c.antes
		for i in (c.rastro as Array).size():
			var m: MeshInstance3D = c.rastro[i]
			if i + 1 >= pontos.size() or (pontos[i] as Vector3).distance_to(pontos[i + 1]) < 0.02:
				m.visible = false
				continue
			m.visible = true
			var trecho: Vector3 = (pontos[i + 1] as Vector3) - (pontos[i] as Vector3)
			var largo := 0.16 * float(c.escala) * (1.0 - 0.8 * i / float((c.rastro as Array).size()))
			m.global_transform = Transform3D(virado(trecho.normalized()).scaled_local(Vector3(largo, largo, trecho.length())), pontos[i])

	func sumir(c: Dictionary, com_estouro := true) -> void:
		if com_estouro:
			baforada(c.pos, 0.5 * float(c.escala))
			cinzas(c.pos, 0.3, 8)
		(c.no as Node3D).queue_free()
		for m in c.rastro:
			(m as Node3D).queue_free()

	func cancelar() -> void:
		var anim := _animador() if is_instance_valid(dono) else null
		if anim != null:
			anim.play_baked(null)
		super.cancelar()

	func _exit_tree() -> void:
		_largar()
		super._exit_tree()


# ====================================================================================================== Z — Caçada de Karasu
class Karasu extends Fuligem:
	const N := 6
	const SAI := 0.4                   # s: o primeiro corvo deixa o braço
	const ENTRE := 0.1
	const MERGULHO := 1.25             # s: o primeiro avança; os outros em sequência
	const PASSO := 0.27
	const VEL := 17.0
	const SEM_ALVO := 2.5              # s de voo em frente quando não há quem caçar
	var _aves: Array = []
	var _alvo: Node3D
	var _marca: MeshInstance3D
	var _fuligem: CPUParticles3D

	func _montar() -> void:
		corpo("Z", 0.0, 1.6)
		travar_pose(0.9)
		_alvo = _escolher()
		baforada(peito() + dir * 0.4, 0.7, 0.6)
		cinzas(peito(), 0.8, 30)
		som("charge", peito(), 0.8)
		if _alvo != null:
			_marca = solto("Z | Trava automática", _topo(), 1.6)

	## O inimigo mais próximo dentro do alcance, sem parede no meio.
	func _escolher() -> Node3D:
		var melhor: Node3D
		var d := float(g.alcance)
		for a in visiveis():
			var x := AlvosDeGolpe.centro(a).distance_to(peito())
			if x < d and bate_parede(peito(), AlvosDeGolpe.centro(a)).is_empty():
				d = x
				melhor = a
		return melhor

	func _topo() -> Vector3:
		return AlvosDeGolpe.centro(_alvo) + Vector3.UP * 1.3

	func _passo(dt: float) -> void:
		while _aves.size() < N and t >= SAI + _aves.size() * ENTRE:
			var i := _aves.size()
			var lado := virado(dir).x * (-0.55 if i % 2 == 0 else 0.25)
			var c := ave(peito() + lado + Vector3.UP * 0.2 * (i % 3), 1.6 if i == N - 1 else 1.0)
			c.i = i
			c.nasce = t
			c.morto = false
			c.rumo = (dir + virado(dir).x * (0.9 if i % 2 == 0 else -0.9) + Vector3.UP * (0.2 + 0.15 * (i % 3))).normalized()
			_aves.append(c)
			som("whoosh", c.pos, 1.3 + i * 0.05)
		if _alvo != null and not is_instance_valid(_alvo):
			_alvo = null
		if is_instance_valid(_marca):
			_marca.visible = _alvo != null
			if _alvo != null:
				var cam := get_viewport().get_camera_3d()
				var frente := (cam.global_position - _topo()).normalized() if cam != null else -dir
				_marca.global_transform = Transform3D(virado(frente).scaled_local(Vector3.ONE * (1.6 + 0.15 * sin(t * 12.0))), _topo())
		for c in _aves:
			if not c.morto:
				_cacar(c, dt)
		if _aves.size() == N and _aves.all(func(c: Dictionary) -> bool: return c.morto):
			if is_instance_valid(_marca):
				_marca.queue_free()
			encerrar(1.0)

	func _cacar(c: Dictionary, dt: float) -> void:
		var i: int = c.i
		var pos: Vector3 = c.pos
		var quer: Vector3
		var mergulhando := false
		if _alvo == null:
			quer = pos + dir * 4.0 + virado(dir).x * sin(t * 4.0 + i) * 1.5
			if t - float(c.nasce) > SEM_ALVO:
				c.morto = true
				sumir(c)
				return
		else:
			mergulhando = t >= MERGULHO + i * PASSO
			var centro := AlvosDeGolpe.centro(_alvo)
			var a := TAU * i / N + t * 2.2                   # cercam por lados diferentes até a vez de cada um
			quer = centro if mergulhando else centro + Vector3(cos(a) * 2.3, 0.5 + 0.35 * sin(a * 2.0), sin(a) * 2.3)
		# vira aos poucos (curva); no mergulho vira depressa para não passar reto
		var rumo_: Vector3 = (c.rumo as Vector3).slerp((quer - pos).normalized(), minf(1.0, dt * (14.0 if mergulhando else 6.0))).normalized()
		var passo := rumo_ * VEL * dt * (1.3 if mergulhando else 1.0)
		if not mergulhando and _alvo != null and pos.distance_to(quer) < passo.length():
			passo = quer - pos
		var parede := bate_parede(pos, pos + passo + rumo_ * 0.5)
		if not parede.is_empty():
			# obstáculo pequeno: passa por cima; parede grande (também bloqueia 1,4 m acima) interrompe a perseguição
			if bate_parede(pos, pos + passo + rumo_ * 0.5 + Vector3.UP * 1.4).is_empty():
				passo = (rumo_ + Vector3.UP * 1.6).normalized() * VEL * dt
			else:
				c.morto = true
				sumir(c)
				return
		c.rumo = rumo_
		voar(c, pos + passo, dt)
		if _alvo != null and mergulhando:
			var meio := AlvosDeGolpe.centro(_alvo)
			# quem já está em cima do alvo acerta: sem a folga, um corvo ficava girando a 90 cm sem nunca bater
			if na_linha(meio, pos, c.pos, 0.7) or meio.distance_to(c.pos) < 1.1:
				_bicar(c)
		if not c.morto and t > MERGULHO + i * PASSO + 2.0:          # alvo que foge mais que o corvo: a ave se desfaz
			c.morto = true
			sumir(c)

	func _bicar(c: Dictionary) -> void:
		c.morto = true
		var onde := AlvosDeGolpe.centro(_alvo)
		acertar(_alvo, float(g.dano))                       # sem recuo: os corvos seguintes precisam achar o alvo
		_sujar(_alvo)
		som("impact", onde, 1.4)
		if int(c.i) == N - 1:
			for a in alvos_perto(onde, float(g.raio)):
				acertar(a, float(g.explosao), onde)
			if com_dano:
				_alvo.set_meta("cego_ate", Time.get_ticks_msec() + int(float(g.cego) * 1000.0))
			var nuvem := solto("Z | Obscurecer visão", onde + Vector3.UP * 0.5, 0.4)
			var tw := nuvem.create_tween()
			tw.tween_property(nuvem, "scale", Vector3.ONE * 1.6, 0.25)
			tw.tween_interval(float(g.cego) - 0.8)
			tw.tween_property(nuvem, "scale", Vector3.ONE * 0.01, 0.5)
			tw.tween_callback(nuvem.queue_free)
			baforada(onde, float(g.raio), 0.7)
			cinzas(onde, 1.6, 50)
			som("boom", onde, 1.2)
			tremor(0.14, 0.3)
		sumir(c)

	## Fuligem acumulada no alvo: cresce a cada corvo e some sozinha.
	func _sujar(a: Node3D) -> void:
		var antiga := a.get_node_or_null("FuligemSusu") as CPUParticles3D
		if antiga == null:
			antiga = AkumaVisual.nuvem(a, 0.5, FUMO, 6, false, 0.8, 0.12)
			antiga.name = "FuligemSusu"
			antiga.position = a.to_local(AlvosDeGolpe.centro(a))
			get_tree().create_timer(4.0).timeout.connect(antiga.queue_free)
		else:
			antiga.amount = mini(antiga.amount + 6, 40)


# ====================================================================================================== X — Lanças de Fuligem
class Lancas extends Fuligem:
	const N := 5
	const FORMA := 0.55                # s para as lanças se formarem (soltar antes espera isto)
	const ENTRE := 0.16
	const VEL := 48.0
	const DISPARA := 0.9               # s: segurado, a leva sai sozinha daqui
	var _lancas: Array = []
	var _linha: MeshInstance3D
	var _reticulo: MeshInstance3D
	var _solto := false
	var _soltou_em := -1.0
	var _destino := Vector3.ZERO

	func _montar() -> void:
		corpo("X", 0.0, 1.0, true)
		retencao = false                # segurar é próprio daqui (`segurar` na regra), o relógio não para
		_formar()
		baforada(peito() - dir * 0.6, 1.0, 0.7)
		som("charge", peito(), 0.6)
		if e_dono_local():              # mira: linha fina e retículo, só para quem atira
			var fio := BoxMesh.new()
			fio.size = Vector3(0.015, 0.015, 1.0)
			_linha = AkumaGolpe.malha(self, fio, AkumaGolpe.material_vivo(BRASA, 1.0, 0.55))
			_linha.top_level = true
			_reticulo = solto("Z | Trava automática", ponto, 0.7)

	func _formar() -> void:
		for i in N:
			var m := solto("X | Lança %02d" % (i + 1), _vaga(i), 0.01)
			_lancas.append({"no": m, "i": i, "nasce": t, "voando": false, "fim": false, "andou": 0.0, "rumo": dir, "acertos": [], "rastro": null})

	func _canal_voltou(seg: float) -> void:
		_lancas = _lancas.filter(func(l: Dictionary) -> bool: return not l.fim)
		for l in _lancas:
			l.nasce = float(l.nasce) - seg
		_formar()

	## O lugar da lança atrás do corpo (leque).
	func _vaga(i: int) -> Vector3:
		var j := i - 2
		var base := virado(mira if _solto else _mira_viva())
		var lado := Vector3(base.x.x, 0.0, base.x.z).normalized()
		var tras := Vector3(dir.x, 0.0, dir.z).normalized() * -(0.56 + 0.16 * absi(j))
		return pes() + lado * 0.745 * j + Vector3.UP * (2.49 - 0.46 * absi(j)) + tras

	func _mira_viva() -> Vector3:
		return nativa._mira() if e_dono_local() and nativa != null else mira

	func soltar() -> void:
		if _solto:
			return
		_solto = true
		_soltou_em = maxf(t, FORMA)
		_destino = ponto if ponto != Vector3.ZERO else peito() + mira * float(g.alcance)
		dir = Vector3(mira.x, 0.0, mira.z).normalized() if Vector2(mira.x, mira.z).length() > 0.01 else dir
		corpo("X", 1.3, 2.7)
		travar_pose(maxf(FORMA - t, 0.0) + N * ENTRE)
		for l in [_linha, _reticulo]:
			if is_instance_valid(l):
				l.queue_free()

	func _passo(dt: float) -> void:
		if not _solto:
			if interrompido() or t > float(g.carga_max) + 1.0:
				cancelar()
				return
			_mirar_ao_vivo()
		var restam := 0
		for l: Dictionary in _lancas:
			var i: int = l.i
			if l.fim:
				continue
			restam += 1
			var no: Node3D = l.no
			if not l.voando:
				var onde := _vaga(i)
				var alvo: Vector3 = _destino if _solto else (nativa.ponto_mirado(float(g.mira_ate)) if (e_dono_local() or com_dano) and nativa != null else ponto)
				var cresce := clampf((t - float(l.nasce) - i * 0.07) / 0.3, 0.01, 1.0)
				no.global_transform = Transform3D(virado((alvo - onde).normalized()).scaled_local(Vector3.ONE * cresce), onde)
				if (_solto and t >= _soltou_em + i * ENTRE) or (canal_preso and t >= DISPARA + i * ENTRE):
					l.voando = true
					l.rumo = (alvo - onde).normalized()
					l.rastro = fita_escura(0.7)
					(l.rastro as MeshInstance3D).visible = true
					poeira(no, 24, 0.5, 0.1, FUMO)
					l.de = onde
					som("whoosh", onde, 0.7 + i * 0.06)
					tremor(0.05, 0.1)
			else:
				_avancar(l, dt)
		if restam == 0 and not canal_preso:
			encerrar(0.8)

	func _mirar_ao_vivo() -> void:
		if not e_dono_local() or nativa == null or not is_instance_valid(_reticulo):
			return
		var alvo: Vector3 = nativa.ponto_mirado(float(g.mira_ate))
		var mao := peito()
		var v := alvo - mao
		var cam := get_viewport().get_camera_3d()
		if cam != null:
			_reticulo.global_transform = Transform3D(virado((cam.global_position - alvo).normalized()).scaled_local(Vector3.ONE * 0.7), alvo)
		if v.length() > 0.5:
			_linha.global_transform = Transform3D(virado(v.normalized()).scaled_local(Vector3(1, 1, v.length())), mao + v * 0.5)

	func _avancar(l: Dictionary, dt: float) -> void:
		var no: Node3D = l.no
		var de := no.global_position
		var passo := minf(VEL * dt, float(g.alcance) - float(l.andou))
		var onde: Vector3 = de + (l.rumo as Vector3) * passo
		l.andou += passo
		var parede := bate_parede(de, onde)
		if not parede.is_empty():
			onde = parede.position
		var parou: bool = not parede.is_empty() or float(l.andou) >= float(g.alcance) - 0.01
		var toca := visiveis().filter(func(a: Node3D) -> bool: return a not in l.acertos and AkumaGolpe.na_linha(AlvosDeGolpe.centro(a), de, onde, 0.7))
		toca.sort_custom(func(a: Node3D, b: Node3D) -> bool: return AlvosDeGolpe.centro(a).distance_squared_to(de) < AlvosDeGolpe.centro(b).distance_squared_to(de))
		for a: Node3D in toca:
			(l.acertos as Array).append(a)
			acertar(a, float(g.dano) if (l.acertos as Array).size() == 1 else float(g.dano_2), pes())
			_explodir(AlvosDeGolpe.centro(a))
			if (l.acertos as Array).size() >= 2:        # atravessa o primeiro, para no segundo
				onde = AlvosDeGolpe.centro(a)
				parou = true
				break
		no.global_position = onde
		var rastro: MeshInstance3D = l.rastro
		var origem_: Vector3 = l.de
		var comprido := minf(origem_.distance_to(onde), 4.0)
		if comprido > 0.05:
			rastro.global_transform = Transform3D(virado(-(l.rumo as Vector3)).scaled_local(Vector3(0.14, 0.14, comprido)), onde - (l.rumo as Vector3) * (0.6 + comprido * 0.5))
		if parou:
			l.fim = true
			if (l.acertos as Array).size() < 2:
				_explodir(onde)
			no.queue_free()
			rastro.queue_free()

	func _explodir(onde: Vector3) -> void:
		var espinhos := solto("X | Espinhos de impacto", onde, 0.2, Basis(Vector3.UP, rng.randf() * TAU))
		var tw := espinhos.create_tween()
		tw.tween_property(espinhos, "scale", Vector3.ONE, 0.08).set_ease(Tween.EASE_OUT)
		tw.tween_interval(0.25)
		tw.tween_property(espinhos, "scale", Vector3.ONE * 0.01, 0.2)
		tw.tween_callback(espinhos.queue_free)
		baforada(onde, 0.8, 0.4, "X | Ponta • fumaça")
		cinzas(onde, 0.7, 20)
		som("impact", onde, 0.9)


# ====================================================================================================== C — Enxame de Corvos
class Enxame extends Fuligem:
	const GRUPOS := 3
	const POR_GRUPO := 12
	const SOME := 0.4                  # s: o corpo termina de virar fuligem
	const CERCA := 1.0                 # s: a tempestade fechou
	const MERGULHOS: Array[float] = [1.4, 2.1, 2.8]
	const CONVERGE := 3.5
	const EXPLODE := 4.0
	const VOLTA := 4.6
	const RAIO := 8.4                  # dobro do primeiro (19/12, pedido do dono)
	const MERGULHO_RAIO := 6.0
	var _aves: Array = []
	var _alvo: Node3D
	var _centro := Vector3.ZERO
	var _de := Vector3.ZERO            # de onde o jogador saiu
	var _casa := Vector3.ZERO          # onde o corpo se refaz
	var _foco: Node3D
	var _golpeados := 0
	var _explodiu := false
	var _fim := false

	## O inimigo mais perto do que a cruz aponta, dentro do alcance do usuário.
	func _escolher() -> Node3D:
		var melhor: Node3D
		var d := INF
		for a in AkumaAcerto.alvos(dono.get_tree(), dono):
			if AlvosDeGolpe.centro(a).distance_to(dono.global_position) > float(g.alcance):
				continue
			var x := AlvosDeGolpe.centro(a).distance_to(ponto if ponto != Vector3.ZERO else dono.global_position)
			if x < d:
				d = x
				melhor = a
		return melhor

	## Sem inimigo o golpe sai assim mesmo (antes recusava em silêncio): vai ao ponto mirado, dentro do alcance.
	func _ponto_sem_alvo() -> Vector3:
		var v := (ponto - peito()) if ponto != Vector3.ZERO else mira * 8.0
		return peito() + v.limit_length(float(g.alcance))

	func _montar() -> void:
		ocupado_ate = VOLTA
		_alvo = _escolher()
		_de = dono.global_position
		_centro = AlvosDeGolpe.centro(_alvo) if _alvo != null else _ponto_sem_alvo()
		_casa = _de
		YamiImunidade.ligar(dono, "susu")
		dono.set_meta("custom_pose", POSE)
		dono.set_meta("sumido", true)
		if nativa != null:
			nativa.piloto = self
		baforada(peito(), 1.6, 0.8, "C | Metamorfose • nuvem")
		cinzas(peito(), 1.4, 60)
		som("boom", peito(), 0.5)
		for i in GRUPOS * POR_GRUPO:
			var c := ave(peito() + Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(-0.8, 0.8), rng.randf_range(-0.5, 0.5)), rng.randf_range(1.6, 2.4), 2)
			c.i = i
			_aves.append(c)
		if e_dono_local():
			_foco = Node3D.new()
			add_child(_foco)
			_foco.top_level = true
			_foco.global_position = peito()

	func velocidade(_atual: Vector3) -> Vector3:
		return Vector3.ZERO

	func _passo(dt: float) -> void:
		if _fim:
			return
		if is_instance_valid(_alvo) and not _alvo.is_queued_for_deletion() and _alvo.get("health") != 0.0:
			_centro = AlvosDeGolpe.centro(_alvo)          # sumiu/caiu: fica a última posição conhecida
		if t >= SOME and modelo() != null:
			modelo().visible = false
		_mover_camera(dt)
		var converge := clampf((t - CONVERGE) / (EXPLODE - CONVERGE), 0.0, 1.0)
		var volta := clampf((t - EXPLODE - 0.15) / (VOLTA - EXPLODE - 0.15), 0.0, 1.0)
		for c in _aves:
			var i: int = c.i
			var grupo := i % GRUPOS
			var a := TAU * float(i) / _aves.size() + t * 4.0
			var alto := 0.8 + 5.2 * fmod(float(i) * 0.37, 1.0)
			var orbita := _centro + Vector3(cos(a) * RAIO, alto - 1.2, sin(a) * RAIO)
			var mergulho := sin(PI * clampf((t - MERGULHOS[grupo] + 0.3) / 0.6, 0.0, 1.0))        # vai ao centro e volta
			var onde := orbita.lerp(_centro, mergulho * 0.92)
			onde = onde.lerp(_centro, ease(converge, 2.0))
			if t < CERCA:
				onde = (c.pos as Vector3).lerp(onde, ease(clampf((t - SOME * 0.5) / (CERCA - SOME * 0.5), 0.0, 1.0), 2.0))
			if volta > 0.0:
				onde = _centro.lerp(_casa + Vector3(cos(a), sin(a * 3.0), sin(a)) * 0.6 * (1.0 - volta), volta)
			voar(c, onde, dt)
		while _golpeados < GRUPOS and t >= MERGULHOS[_golpeados]:
			_golpear(_golpeados)
			_golpeados += 1
		if not _explodiu and t >= EXPLODE:
			_explodir()
		if t >= VOLTA:
			_refazer()

	## Câmera: afasta e sobe olhando o centro da tempestade; volta a chegar perto na convergência.
	func _mover_camera(dt: float) -> void:
		if not is_instance_valid(_foco) or dono.get("_camera") == null:
			return
		var rig = dono.get("_camera")
		var longe := t > SOME * 0.5 and t < CONVERGE + 0.2
		var quer := (_centro + Vector3.UP * 1.5) if t > SOME * 0.5 and t < EXPLODE + 0.2 else (_casa + Vector3.UP)
		_foco.global_position = _foco.global_position.lerp(quer, minf(1.0, dt * 6.0))
		rig.seguir_foco(_foco)
		rig.pedir_folga(16.0 if longe else 3.0, 0.0)
		if longe:
			dono.set("_pitch", lerpf(float(dono.get("_pitch")), -0.55, minf(1.0, dt * 3.0)))
			dono.call("_update_pivot")

	func _golpear(grupo: int) -> void:
		for a in alvos_perto(_centro, MERGULHO_RAIO):
			acertar(a, float(g.dano))
		baforada(_centro + Vector3(rng.randf_range(-2, 2), rng.randf_range(-0.8, 1.6), rng.randf_range(-2, 2)), 2.8, 0.5, "C | Mergulho • fumaça")
		cinzas(_centro, 2.4, 40)
		som("impact", _centro, 0.8 + grupo * 0.15)
		tremor(0.08, 0.15)

	func _explodir() -> void:
		_explodiu = true
		for a in alvos_perto(_centro, float(g.raio)):
			acertar(a, float(g.final), _centro)
			if not AkumaGolpe.e_chefe(a):
				AkumaAcerto.atirar(a, _centro, 9.0, 6.0)
		for i in 9:
			var fora := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.3, 1), rng.randf_range(-1, 1)).normalized() * rng.randf_range(1.0, 5.0)
			baforada(_centro + fora, rng.randf_range(3.2, 6.0), 0.8, "C | Colapso • fumaça")
		var onda_ := solto("C | Onda de choque", _centro, 0.5)
		var tw := onda_.create_tween()
		tw.tween_property(onda_, "scale", Vector3.ONE * float(g.raio) * 1.6, 0.35)
		tw.tween_callback(onda_.queue_free)
		estouro(_centro, 6.0, 90, 18.0)
		cinzas(_centro, 5.0, 80)
		som("boom", _centro, 0.5)
		tremor(0.3, 0.55)
		if e_dono_local() and get_node_or_null("/root/ScreenFX") != null:
			var fx := get_node("/root/ScreenFX")
			if fx.has_method("flash"):
				fx.call("flash", Color(0.1, 0.05, 0.05, 0.6), 0.18)
		_casa = _lugar_perto_do_alvo()
		teleportar(_casa)

	## Um ponto livre a 2,5 m do centro, do lado de onde o jogador veio.
	func _lugar_perto_do_alvo() -> Vector3:
		var para := _de - _centro
		para.y = 0.0
		var base := para.normalized() if para.length() > 0.1 else -dir
		var forma := CapsuleShape3D.new()
		forma.radius = 0.4
		forma.height = 1.7
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = forma
		q.collision_mask = 1
		var espaco := mundo_fisico()
		for i in 8:
			var p := _centro + base.rotated(Vector3.UP, i * PI / 4.0) * 2.5
			var chao_ := espaco.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 2.5, p + Vector3.DOWN * 12.0, 1))
			if chao_.is_empty():
				continue
			var meio: Vector3 = (chao_.position as Vector3) + Vector3.UP * 0.9
			q.transform = Transform3D(Basis.IDENTITY, meio)
			if espaco.intersect_shape(q, 1).is_empty() and bate_parede(_centro, meio).is_empty():
				return meio
		return _de

	func _refazer() -> void:
		_fim = true
		baforada(_casa, 1.4, 0.6, "C | Metamorfose • nuvem")
		for c in _aves:
			sumir(c, false)
		_aves.clear()
		_devolver()
		encerrar(1.0)

	func _devolver() -> void:
		if nativa != null and nativa.piloto == self:
			nativa.piloto = null
		if not is_instance_valid(dono):
			return
		if modelo() != null:
			modelo().visible = true
		dono.remove_meta("sumido")
		YamiImunidade.desligar(dono, "susu")
		_largar()
		if dono.get_meta("custom_pose", "") == POSE:
			dono.remove_meta("custom_pose")
		if is_instance_valid(_foco) and dono.get("_camera") != null:
			dono.get("_camera").soltar_foco()
			dono.get("_camera").pedir_folga(0.0, 0.0)
			_foco.queue_free()
			_foco = null

	func _exit_tree() -> void:
		if not _fim:                    # cancelado no meio (morte, troca de fruta): o corpo tem de voltar
			_devolver()
		super._exit_tree()


# ====================================================================================================== F — Voo dos Sete Corvos
class Voo extends Fuligem:
	const SOME := 0.35
	const LUGARES: Array[Vector3] = [Vector3(0, 0, 0), Vector3(-0.9, 0.15, -0.6), Vector3(0.9, 0.15, -0.6), Vector3(-1.8, 0.0, -1.2),
		Vector3(1.8, 0.0, -1.2), Vector3(-2.7, -0.15, -1.8), Vector3(2.7, -0.15, -1.8)]
	var _aves: Array = []
	var _rumo := Vector3.FORWARD
	var _antes := Vector3.ZERO
	var _fim := false

	func _montar() -> void:
		ocupado_ate = 0.5
		_rumo = dir
		_antes = pes()
		if nativa != null:
			nativa.piloto = self
		baforada(peito(), 1.2, 0.7, "F | Metamorfose • nuvem")
		cinzas(peito(), 1.0, 45)
		som("whoosh", peito(), 0.5)
		for i in LUGARES.size():
			var c := ave(peito(), 1.45 if i == 0 else 1.0, 6)
			c.i = i
			_aves.append(c)
		var brilho := OmniLight3D.new()            # o líder é a posição do jogador
		brilho.light_color = BRASA
		brilho.light_energy = 1.2
		brilho.omni_range = 2.0
		(_aves[0].no as Node3D).add_child(brilho)

	## Chamada pelo corpo do DONO (quem manda é o computador dele): W/S, A/D, Espaço/Ctrl e Shift; para onde a câmera olha.
	func velocidade(_atual: Vector3) -> Vector3:
		if not e_dono_local():
			return Vector3.ZERO
		var frente: Vector3 = dono.call("_mira_do_voo")
		var lado := frente.cross(Vector3.UP).normalized()
		var v := Vector3.ZERO
		if Input.is_physical_key_pressed(KEY_W):
			v += frente
		if Input.is_physical_key_pressed(KEY_S):
			v -= frente * 0.5
		if Input.is_physical_key_pressed(KEY_D):
			v += lado * 0.7
		if Input.is_physical_key_pressed(KEY_A):
			v -= lado * 0.7
		var rapido := Input.is_physical_key_pressed(KEY_SHIFT)
		v = v.limit_length(1.0) * float(g.acelerado if rapido else g.velocidade)
		if Input.is_physical_key_pressed(KEY_SPACE):
			v.y += float(g.sobe)
		if Input.is_physical_key_pressed(KEY_CTRL):
			v.y -= float(g.sobe)
		return v

	func _passo(dt: float) -> void:
		if _fim:
			return
		if not is_instance_valid(dono) or dono.get("morrendo") == true:
			cancelar()
			return
		if t >= SOME and modelo() != null:
			modelo().visible = false
		var andou := peito() - _antes
		_antes = peito()
		var frente: Vector3 = dono.call("_mira_do_voo") if e_dono_local() else (andou.normalized() if andou.length() > 0.02 else _rumo)
		_rumo = _rumo.slerp(frente.normalized(), minf(1.0, dt * 7.0)).normalized()
		var base := virado(_rumo)
		var abre := ease(clampf(t / 0.6, 0.0, 1.0), 0.5)
		for c in _aves:
			var i: int = c.i
			var lugar: Vector3 = LUGARES[i] + Vector3(0, sin(t * 7.0 + i * 1.3) * 0.12, 0)
			var onde := peito() + base * (lugar * abre)
			voar(c, (c.pos as Vector3).lerp(onde, minf(1.0, dt * (30.0 if i == 0 else 12.0))), dt)
			(c.no as Node3D).global_basis = base.scaled_local(Vector3.ONE * float(c.escala))     # todos olham para onde a formação vai
		_camera(andou.length() / maxf(dt, 0.001))
		if e_dono_local() and t > 0.5 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			encerrar_voo()

	func _camera(vel: float) -> void:
		var rig = dono.get("_camera")
		if not e_dono_local() or rig == null:
			return
		var rapido := vel > float(g.velocidade) + 3.0
		rig.fator_fov = 1.22 if rapido else 1.12        # pedido desta técnica; o resto do jogo segue sem FOV dinâmico
		rig.pedir_folga(3.2 if rapido else 1.6, 0.4)

	## Apertar F de novo (ou atacar) refaz o corpo onde está o corvo central.
	func repetir() -> bool:
		if _fim or t < 0.3:
			return false
		encerrar_voo()
		return true

	func encerrar_voo() -> void:
		if _fim:
			return
		_fim = true
		baforada(peito(), 1.2, 0.6, "F | Metamorfose • nuvem")
		cinzas(peito(), 1.0, 40)
		for c in _aves:
			sumir(c, false)
		_aves.clear()
		_devolver()
		encerrar(0.8)

	func _devolver() -> void:
		if nativa != null and nativa.piloto == self:
			nativa.piloto = null
		if not is_instance_valid(dono):
			return
		if modelo() != null:
			modelo().visible = true
		var rig = dono.get("_camera")
		if e_dono_local() and rig != null:
			rig.fator_fov = 1.0
			rig.pedir_folga(0.0, 0.0)

	func _exit_tree() -> void:
		if not _fim:
			_devolver()
		super._exit_tree()
