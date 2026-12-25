extends RefCounted
## THE WORLD (Stand do DIO, 23/12/2026, pedido do dono). Clique "Muda!"; Z Soco Perfurante; X Chuva de Facas; C MUDA MUDA MUDA; V ZA WARUDO (o tempo para);
## F Passo no Tempo; G ROLO COMPRESSOR. Quem se move é o Stand; os números moram em `AkumaRegras.GOLPES.the_world` (PROVISÓRIOS até o playtest).

static var _lamina: BoxMesh
static var _cabo: BoxMesh


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"M1": return Muda.new()
		"Z": return Perfurante.new()
		"X": return Facas.new()
		"C": return Metralhadora.new()
		"V": return TempoParado.new()
		"F": return Passo.new()
		"G": return Rolo.new()
	return null


## Faca de arremesso (ponta em -Z).
static func faca() -> Node3D:
	if _lamina == null:
		_lamina = BoxMesh.new()
		_lamina.size = Vector3(0.07, 0.018, 0.42)
		_cabo = BoxMesh.new()
		_cabo.size = Vector3(0.05, 0.04, 0.18)
	var no := Node3D.new()
	AkumaGolpe.malha(no, _lamina, AkumaGolpe.material_vivo(Color("e6edf2")), Vector3(0, 0, -0.18))
	AkumaGolpe.malha(no, _cabo, AkumaGolpe.material_vivo(Color("3a2f1c")), Vector3(0, 0, 0.12))
	return no


class Muda extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	var _bateu := false

	func mirar_assistido() -> void:
		travar(float(g.alcance) + 1.0, 70.0)

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		pose("akg_vetor", 0.3, 0.1)
		var lado := "d" if semente % 2 == 0 else "e"
		corpo.sequencia([["arma_d", 0.04, 45.0], ["soco_" + lado, 0.3, 42.0]])
		som("whoosh")
		ocupado_ate = 0.22

	func _passo(dt: float) -> void:
		levar(ao_lado(1.5, 0.3), dir, dt, 34.0)
		if t >= 0.11 and not _bateu:
			_bateu = true
			for a in alvos_no_cone(pes(), dir, float(g.alcance), 80.0):
				acertar(a, float(g.dano), pes(), {"empurrao": dir * float(g.empurra)})
			batida(peito() + dir * 2.4)
			tocar(SOM_PUNHO % "punho", peito() + dir * 2.0, -6.0, 1.05)
		if t >= 0.3:
			encerrar(0.02)


class Perfurante extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	const SAI := 0.2
	const VEL := 46.0
	var _foi := 0.0
	var _longe := 0.0
	var _bateu_em := -1.0

	func mirar_assistido() -> void:
		var tem := travar(float(g.alcance), 55.0)
		var plano := (ponto - pes()) * Vector3(1, 0, 1)
		var d := clampf(plano.length() - 1.0, 1.5, float(g.alcance)) if tem else float(g.alcance)
		extra = {"longe": ate_a_parede(peito(), dir, d), "sobe": clampf(ponto.y - peito().y, -6.0, 6.0) if tem else 0.0}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		_longe = float(extra.get("longe", g.alcance))
		tomar_stand()
		virar_dono(dir)
		pose("akg_vetor", 0.7, SAI)
		firmar(0.35)
		corpo.sequencia([["arma_d", SAI, 26.0], ["soco_d", 0.6, 40.0]])
		ocupado_ate = 0.5

	func _onde() -> Vector3:
		var q := _foi / maxf(_longe, 0.1)
		return origem + dir * (0.8 + _foi) + Vector3.UP * (0.12 + float(extra.get("sobe", 0.0)) * q)

	func _passo(dt: float) -> void:
		if t < SAI:
			levar(ao_lado(0.7), dir, dt)
			return
		if _bateu_em < 0.0:
			var antes := _onde() + Vector3.UP * 1.3
			_foi = minf(_foi + VEL * dt, _longe)
			if com_stand():
				corpo.colocar(_onde(), dir)
			var agora := _onde() + Vector3.UP * 1.3 + dir * 0.9
			for a in alvos_na_linha(antes, agora, float(g.raio)):
				if primeira_vez(a):
					parar(a, 0.8)
					acertar(a, float(g.dano), origem, {"empurrao": dir * float(g.empurra)})
			if _foi >= _longe:
				_bateu_em = t
				batida(agora, true)
				tocar(SOM_PUNHO % "punho_pesado", agora, 0.0)
				impacto("F")
				for a in em_volta(agora, 1.8):          # o convidado também vê o aviso
					Aviso.mostrar(a, 0.8)
		elif t >= _bateu_em + 0.28:
			encerrar(0.1)


class Facas extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	const QUANTAS := 9
	var _foram := false

	func mirar_assistido() -> void:
		extra = {"travou": travar(float(g.alcance), 45.0)}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		pose("akg_cruz", 0.55, 0.2)
		corpo.sequencia([["bracos_cruzados", 0.18, 30.0], ["abre", 0.4, 36.0]])
		ocupado_ate = 0.4

	func _passo(dt: float) -> void:
		levar(ao_lado(0.5, 0.7), dir, dt)
		if t >= 0.2 and not _foram:
			_foram = true
			var de := peito() + dir * 0.7
			var para := rumo(de)
			var lado := para.cross(Vector3.UP).normalized()
			for i in QUANTAS:
				var f := float(i) / (QUANTAS - 1) - 0.5
				var sai := de + lado * f * 3.0 + Vector3.UP * (0.9 - absf(f) * 1.6)
				# Com alvo travado as facas nascem em arco e fecham nele; sem alvo, abrem em leque.
				var v := (ponto - sai).normalized() if bool(extra.get("travou", false)) else para.rotated(Vector3.UP, -f * deg_to_rad(float(g.leque)))
				atirar_projetil(sai, {"vel": v * float(g.velocidade), "vida": float(g.alcance) / float(g.velocidade),
					"raio": float(g.raio), "dano": float(g.dano), "visual": load("res://src/combat/akumas/golpes/frutas/the_world.gd").faca()})
			som("snap", de, 1.3)
			som("whoosh", de, 1.4)
		if t >= 0.6:
			encerrar(0.05)

	func _canal_voltou(_seg: float) -> void:
		_foram = false
		corpo.sequencia([["bracos_cruzados", 0.12, 40.0], ["abre", 0.35, 40.0]])


class Metralhadora extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	const DURA := 2.6
	const TIQUE := 0.2
	var _prox := 0.18
	var _fim := false

	func mirar_assistido() -> void:
		travar(float(g.alcance) + 2.0, 70.0)

	func _montar() -> void:
		tomar_stand()
		corpo.rajada(float(g.alcance) - 1.6)
		pose("akg_rajada", DURA, 0.15)
		ocupado_ate = DURA

	func cancelar() -> void:
		super()
		devolver_stand()

	func _passo(dt: float) -> void:
		if interrompido():
			encerrar(0.05)
			devolver_stand()
			return
		var m := mira_viva() if e_dono_local() else Vector3.ZERO          # o dono pode corrigir a mira durante a rajada
		m.y = 0.0
		if m.length_squared() > 0.01 and com_dano:
			dir = dir.slerp(m.normalized(), minf(1.0, 4.0 * dt)).normalized() if dir.dot(m.normalized()) > -0.9 else dir
		virar_dono(dir)
		levar(ao_lado(1.3, 0.25), dir, dt, 26.0)
		if t < DURA - 0.25 and t >= _prox:
			var tique := float(g.get("tique", TIQUE))
			_prox += tique
			mover(Vector3.ZERO, tique + 0.05)
			for a in alvos_no_cone(pes(), dir, float(g.alcance), float(g.get("cone", 80.0)), 3.0):
				acertar(a, float(g.pulso), Vector3.ZERO)
				parar(a, 0.45)
			if not com_dano:          # `alvos_no_cone` é só do servidor: aqui o aviso sai pela área à frente
				for a in em_volta(peito() + dir * float(g.alcance) * 0.55, float(g.alcance) * 0.5):
					parar(a, 0.45)
			var onde := peito() + dir * rng.randf_range(2.0, float(g.alcance) - 0.6) + Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.4, 0.7), rng.randf_range(-0.6, 0.6))
			batida(onde)
			som_da_batida(onde)
			impacto("L")
		elif t >= DURA - 0.25 and not _fim:
			_fim = true
			corpo.rajada(0.0)
			corpo.sequencia([["arma_d", 0.1, 40.0], ["soco_d", 0.5, 46.0]])
		elif _fim and t >= DURA - 0.08:
			for a in alvos_no_cone(pes(), dir, float(g.alcance) + 0.6, 90.0, 3.0):
				if primeira_vez(a, "fim"):
					acertar(a, float(g.dano), pes(), {"empurrao": dir * float(g.empurra), "atirar": [float(g.empurra), 4.0]})
			var frente := peito() + dir * 2.8
			batida(frente, true)
			som_final(frente)
			impacto("F")
			encerrar(0.35)

	func _canal_voltou(seg: float) -> void:
		_prox -= seg

	## Trocados pelos Stands que reusam a rajada (SILVER CHARIOT).
	func som_da_batida(onde: Vector3) -> void:
		tocar(SOM_PUNHO % ("tp_soco_%d" % rng.randi_range(1, 3)), onde, -5.0, rng.randf_range(0.95, 1.12))

	func som_final(onde: Vector3) -> void:
		tocar(SOM_PUNHO % "tp_soco_final", onde, 0.0)


## O TEMPO PARA: a esfera cresce, o mundo perde a cor e quem está dentro não age. Facas pousam no ar em volta de cada um e só ferem quando o tempo volta.
class TempoParado extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	const GRITO := 0.45
	const FACAS := 6
	const MAX_CERCADOS := 6
	var _esfera: MeshInstance3D
	var _mat: ShaderMaterial
	var _prox := GRITO
	var _voltou := false
	var _paradas: Array = []          # [faca, alvo, deslocamento]

	func _montar() -> void:
		tomar_stand()
		pose("akg_asa", GRITO + 0.35, GRITO)
		firmar(GRITO)
		corpo.sequencia([["bracos_cruzados", 0.22, 20.0], ["abre", 0.7, 40.0], ["bracos_cruzados", 1.0, 8.0]])
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://src/combat/akumas/stands/tempo_parado.gdshader")
		var forma := SphereMesh.new()
		forma.radius = 1.0
		forma.height = 2.0
		_esfera = AkumaGolpe.malha(self, forma, _mat)
		_esfera.top_level = true
		_esfera.global_position = peito()
		_esfera.scale = Vector3.ONE * 0.01
		_esfera.extra_cull_margin = 40.0
		tocar(SOM_PUNHO % "pulso", peito(), 2.0, 0.6)
		ocupado_ate = GRITO + 0.1

	func _passo(dt: float) -> void:
		var raio := float(g.raio)
		var fim := GRITO + float(g.dura)
		if t < fim:
			levar(ao_lado(0.4, 0.8, 0.35), dir, dt)
		var cresce := clampf((t - GRITO * 0.5) / 0.35, 0.0, 1.0) * clampf((fim + 0.3 - t) / 0.3, 0.0, 1.0)
		_esfera.scale = Vector3.ONE * maxf(0.01, raio * ease(cresce, 0.4))
		_mat.set_shader_parameter("virada", clampf(1.0 - absf(t - GRITO) / 0.18, 0.0, 1.0))
		if t >= _prox and t < fim - 0.1:          # quem entrar depois também para
			_prox = t + 0.2
			for a in em_volta(_esfera.global_position, raio):
				if primeira_vez(a, "parou"):
					parar(a, minf(fim - t, float(g.chefe)) if e_chefe(a) else fim - t)
					_cercar(a)
			if t < GRITO + 0.1:
				impacto("F")
		for p in _paradas:
			if is_instance_valid(p[1]) and is_instance_valid(p[0]):
				var c: Vector3 = AlvosDeGolpe.centro(p[1])
				var perto := 1.0 if t < fim else maxf(0.0, 1.0 - (t - fim) / 0.14)
				(p[0] as Node3D).global_position = c + (p[2] as Vector3) * (0.25 + 0.75 * perto)
				(p[0] as Node3D).look_at(c, Vector3.UP)
		if t >= fim and not _voltou:
			_voltou = true
			tocar(SOM_PUNHO % "expulsao", peito(), 0.0, 0.8)
		if t >= fim + 0.16:
			for p in _paradas:
				if is_instance_valid(p[0]):
					(p[0] as Node3D).visible = false
				if is_instance_valid(p[1]) and primeira_vez(p[1], "facas"):
					acertar(p[1], float(g.dano), pes())
					estouro(AlvosDeGolpe.centro(p[1]), 0.8, 14)
			_paradas.clear()
			if t >= fim + 0.3:
				_esfera.visible = false
				encerrar(0.1)

	func _cercar(a: Node3D) -> void:
		if _paradas.size() >= FACAS * MAX_CERCADOS:
			if com_dano:          # sem faca desenhada, o dano da volta do tempo vale do mesmo jeito
				_paradas.append([null, a, Vector3.ZERO])
			return
		for i in FACAS:
			var f: Node3D = load("res://src/combat/akumas/golpes/frutas/the_world.gd").faca()
			add_child(f)
			f.top_level = true
			_paradas.append([f, a, Vector3(cos(TAU * i / FACAS), 0.25 + 0.3 * (i % 2), sin(TAU * i / FACAS)) * 1.9])


class Passo extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	func mirar_assistido() -> void:
		var alc := float(g.alcance)
		var pe := pes()
		var destino := pe + dir * alc
		if travar(alc, 50.0):
			destino = _travado.global_position + dir * 1.6          # às costas do alvo
			destino.y = chao(AlvosDeGolpe.centro(_travado) + dir * 1.6).y
			if not bate_parede(AlvosDeGolpe.centro(_travado), AlvosDeGolpe.centro(_travado) + dir * 2.0).is_empty():
				destino = pe + dir * maxf(0.0, ((ponto - pe) * Vector3(1, 0, 1)).length() - 1.4)
		else:
			destino = pe + dir * maxf(0.0, ate_a_parede(peito(), dir, alc) - 0.6)
			destino.y = chao(destino + Vector3.UP).y
		extra = {"destino": destino, "alvo": ponto if _travado != null else Vector3.ZERO}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		var de := pes()
		var para: Vector3 = extra.get("destino", de)
		estouro(de + Vector3.UP, 0.7, 18)
		tocar(SOM_PUNHO % "pulso", de, -4.0, 1.5)
		teleportar(para + (dono.global_position - de))          # `global_position` do jogador é o CENTRO da cápsula
		var alvo: Vector3 = extra.get("alvo", Vector3.ZERO)
		if alvo != Vector3.ZERO:
			virar_dono((alvo - para) * Vector3(1, 0, 1))
		onda(para, 1.8, 0.3)
		ocupado_ate = 0.12

	func _passo(_dt: float) -> void:
		if t >= 0.12:
			encerrar(0.1)


class Rolo extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	const CAI := 0.55
	const BATE := 0.95
	const ESTOURA := 2.3
	const ALTO := 16.0
	const MODELO := "res://assets/models/stands/rolo_compressor.glb"
	var _rolo: Node3D
	var _chao := Vector3.ZERO
	var _bateu := false
	var _prox := BATE + 0.15

	func mirar_assistido() -> void:
		var tem := travar(float(g.alcance), 45.0)
		var onde := chao(ponto) if tem else chao_mirado(float(g.alcance))
		if onde == Vector3.ZERO:
			onde = chao(pes() + dir * 6.0)
		extra = {"onde": onde}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		_chao = extra.get("onde", pes() + dir * 6.0)
		tomar_stand()
		virar_dono(dir)
		pose("akg_kanabo_alto", 1.1, BATE)
		firmar(0.9)
		corpo.posar("braco_erguido", 18.0)
		if ResourceLoader.exists(MODELO):
			_rolo = (load(MODELO) as PackedScene).instantiate()
			add_child(_rolo)
			Corpo.pintar(_rolo)
			_rolo.top_level = true
			_rolo.visible = false
		onda(_chao, float(g.raio), BATE)
		ocupado_ate = 1.0

	func _passo(dt: float) -> void:
		var q := clampf((t - CAI) / (BATE - CAI), 0.0, 1.0)
		if t < CAI:
			levar(ao_lado(0.4, 0.7, 0.6), dir, dt)
		else:
			var alto := ALTO * (1.0 - q * q)
			if _rolo != null:
				_rolo.visible = t < ESTOURA
				var treme := Vector3.ZERO if q < 1.0 else Vector3(rng.randf_range(-0.05, 0.05), 0.0, rng.randf_range(-0.05, 0.05))
				_rolo.global_transform = Transform3D(Basis.looking_at(dir, Vector3.UP) * Basis(Vector3.RIGHT, -0.35 * (1.0 - q)), _chao + Vector3.UP * alto + treme)
			if com_stand() and t < ESTOURA:          # o Stand desce em cima do rolo, socando
				corpo.colocar(_chao + Vector3.UP * (alto + 3.2) - dir * 0.2, dir)
		if q >= 1.0 and not _bateu:
			_bateu = true
			corpo.posar("esmaga", 40.0)
			impacto("F")
			tremor(0.5, 0.35)
			Prontos.poeira(get_tree(), _chao, float(g.raio) + 2.0)
			estouro(_chao, float(g.raio) * 0.6, 30, 12.0)
			onda(_chao, float(g.raio) + 1.0, 0.45)
			tocar(SOM_PUNHO % "punho_gigante", _chao, 4.0)
			for a in em_volta(_chao, float(g.raio)):
				parar(a, ESTOURA - BATE + 0.2)
				acertar(a, float(g.dano), _chao)
		if _bateu and t >= _prox and t < ESTOURA - 0.1:
			_prox = t + 0.15
			corpo.posar("soco_d" if rng.randi() % 2 == 0 else "soco_e", 46.0)
			tocar(SOM_PUNHO % ("tp_soco_%d" % rng.randi_range(1, 3)), _chao + Vector3.UP * 3.0, -3.0, rng.randf_range(0.8, 0.95))
			batida(_chao + Vector3.UP * 3.1)
			impacto("L")
		if t >= ESTOURA:
			for a in em_volta(_chao, float(g.raio) + 1.0):
				if primeira_vez(a, "estouro"):
					acertar(a, float(g.estouro), _chao, {"atirar": [8.0, 5.0], "de_atirar": _chao})
			Prontos.fogo(get_tree(), _chao + Vector3.UP, float(g.raio) * 0.8)
			estouro(_chao + Vector3.UP, float(g.raio), 40, 16.0)
			onda(_chao, float(g.raio) + 2.0, 0.5)
			som("cannon", _chao, 0.7)
			impacto("F")
			if _rolo != null:
				_rolo.visible = false
			encerrar(0.4)
