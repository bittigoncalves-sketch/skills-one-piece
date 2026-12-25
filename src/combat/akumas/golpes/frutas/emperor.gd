extends RefCounted
## EMPEROR (Stand, LISTA 5 de 24/12/2026, pedido do dono: "Revólver com projéteis controláveis"). Clique Tiro que Curva; Z Bala Controlada;
## X Descarga; C Tiro Impossível; V Tempestade de Balas; F Recuo do Pistoleiro. Números em `AkumaRegras.GOLPES.emperor` (PROVISÓRIOS até o playtest).

static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"M1": return Tiro.new()
		"Z": return Controlada.new()
		"X": return Descarga.new()
		"C": return Impossivel.new()
		"V": return Tempestade.new()
		"F": return Recuo.new()
	return null


class Tiro extends "res://src/combat/akumas/stands/tecnica_de_arma.gd":
	var _foi := false

	func mirar_assistido() -> void:
		travar(float(g.alcance), 30.0)

	func _montar() -> void:
		empunhar(0.3)
		ocupado_ate = 0.16

	func _passo(dt: float) -> void:
		segurar_arma(dt)
		if t >= 0.07 and not _foi:
			_foi = true
			var de := peito() + dir * 0.7
			atirar_projetil(de, {"vel": rumo(de) * float(g.velocidade), "vida": float(g.alcance) / float(g.velocidade), "raio": float(g.raio), "dano": float(g.dano),
				"guiado": 4.0, "visual": bala(), "extra": {"empurrao": dir * float(g.empurra)}})
			estampido()
		if _foi and t > 0.3 and tiros_no_ar() == 0:
			encerrar(0.05)


## O jogador dirige a bala com a câmera: ela persegue a linha da mira e atravessa quem estiver no caminho.
class Controlada extends "res://src/combat/akumas/stands/tecnica_de_arma.gd":
	var _p := {}
	var _longe := 5.0
	var _pede := 0.0

	func _montar() -> void:
		empunhar(0.4)
		ocupado_ate = 0.35

	func _passo(dt: float) -> void:
		if t < 0.6:
			segurar_arma(dt)
		elif com_stand():
			devolver_stand()
		if t >= 0.14 and _p.is_empty():
			var de := peito() + dir * 0.8
			_p = atirar_projetil(de, {"vel": rumo(de) * float(g.velocidade), "vida": float(g.dura), "raio": float(g.raio), "dano": float(g.dano), "perfura": true,
				"ricochetes": 12, "visual": bala(1.9), "extra": {"atordoar": 0.35}})
			estampido(true)
			impacto("M")
		if _p.is_empty():
			return
		if e_dono_local() and nativa != null and not com_dano:          # convidado: o servidor precisa da câmera dele o tempo todo
			_pede -= dt
			if _pede <= 0.0:
				_pede = 0.1
				nativa.controlador.pedir_mira_gura(nativa.controlador.olhar())
		if tiros_no_ar() == 0:
			encerrar(0.25)
			return
		var olhos := peito()
		if (com_dano or e_dono_local()) and nativa != null:
			var m: Vector3 = (nativa.ponto_mirado(float(g.alcance)) - olhos).normalized()          # a linha que passa pela cruz da tela
			if m.y < 0.0 and no_chao():          # a câmera olha um pouco para baixo: sem isto a bala rolava no chão
				m = Vector3(m.x, 0.0, m.z).normalized()
			_longe = clampf(((_p.pos as Vector3) - olhos).dot(m) + 5.0, 5.0, float(g.alcance))
			var quer := (olhos + m * _longe - (_p.pos as Vector3)).normalized()
			var v := (_p.vel as Vector3).normalized()
			var perto := _mais_perto(_p.pos, 3.0)          # ajuda curta: passar raspando conta
			if perto != null and not _marcas.has("%s:%d" % [_p.chave, perto.get_instance_id()]) and v.dot((AlvosDeGolpe.centro(perto) - (_p.pos as Vector3)).normalized()) > 0.2:
				quer = (AlvosDeGolpe.centro(perto) - (_p.pos as Vector3)).normalized()
			if v.dot(quer) < -0.95:
				quer = (quer + Vector3.UP.cross(v)).normalized()
			_p.vel = v.slerp(quer, minf(1.0, float(g.curva) * dt)).normalized() * float(g.velocidade)
		else:
			_p.guiado = 5.0          # terceiros não têm a câmera do dono: a bala deles só se aproxima
		_p.chave = "volta%d" % int(float(_p.idade) / float(g.repete))          # cada passada fere de novo


class Descarga extends "res://src/combat/akumas/stands/tecnica_de_arma.gd":
	const TIQUE := 0.15
	var _prox := 0.2
	var _n := 0

	func mirar_assistido() -> void:
		travar(float(g.alcance), 34.0)

	func _montar() -> void:
		empunhar(1.3)
		ocupado_ate = 1.15

	func _canal_voltou(seg: float) -> void:
		_prox -= seg

	func _passo(dt: float) -> void:
		var m := mira_viva()
		if (com_dano or e_dono_local()) and Vector2(m.x, m.z).length() > 0.01:
			mira = m.normalized()
			dir = Vector3(m.x, 0.0, m.z).normalized()
		segurar_arma(dt, mira)
		if t >= _prox and t < 1.1:
			_prox += TIQUE
			_n += 1
			var de := peito() + dir * 0.7
			var abre := mira.rotated(Vector3.UP, (0.16 + 0.05 * (_n % 3)) * (1 if _n % 2 == 0 else -1)).normalized()          # saem abertas e fecham no alvo
			atirar_projetil(de, {"vel": abre * float(g.velocidade), "vida": 1.0, "raio": float(g.raio), "dano": float(g.dano), "guiado": 6.0, "visual": bala(), "extra": {}})
			estampido()
			impacto("L")
		if t >= 1.15 and tiros_no_ar() == 0:
			tocar(SOM_ARMA % "recarga", peito(), -6.0)
			encerrar(0.1)


## A bala some no ar e sai pelas costas do alvo travado.
class Impossivel extends "res://src/combat/akumas/stands/tecnica_de_arma.gd":
	const SOME := 0.34
	const VOLTA := 0.62
	const ACERTA := 0.70
	var _no: Node3D
	var _fase := 0
	var _de := Vector3.ZERO

	func mirar_assistido() -> void:
		extra = {"travou": travar(float(g.alcance), 55.0)}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		empunhar(0.5)
		firmar(0.3)
		ocupado_ate = 0.45

	func _passo(dt: float) -> void:
		segurar_arma(dt)
		if _fase == 0 and t >= 0.16:
			_fase = 1
			_de = peito() + dir * 0.8
			_no = bala(1.6)
			add_child(_no)
			_no.top_level = true
			estampido(true)
		if _fase == 1:
			var r := rumo(_de)
			AkumaGolpe.apontar(_no, _de + r * (t - 0.16) * 26.0, r)
			if t >= SOME:
				_fase = 2
				_no.visible = false
				onda(_no.global_position, 1.0, 0.25)
				tocar(SOM_ARMA % "vazio", _no.global_position, -8.0, 1.6)
		if _fase < 2 or t < VOLTA:
			return
		var alvo := quem_estava(ponto) if bool(extra.get("travou", false)) else null
		if alvo == null:
			encerrar(0.2)
			return
		var c := AlvosDeGolpe.centro(alvo)
		var fora := (c - peito()) * Vector3(1, 0, 1)
		var costas := c + fora.normalized() * 2.8 + Vector3.UP * 0.4
		if _fase == 2:
			_fase = 3
			_no.visible = true
			onda(costas, 1.0, 0.25)
		AkumaGolpe.apontar(_no, costas.lerp(c, clampf((t - VOLTA) / (ACERTA - VOLTA), 0.0, 1.0)), (c - costas).normalized())
		if t >= ACERTA:
			rasto(costas, c, 0.6, OURO, 0.3)
			parar(alvo, float(g.prende))
			acertar(alvo, float(g.dano), costas)
			explodir(c, 1.6)
			impacto("F")
			_no.queue_free()
			encerrar(0.4)


## Doze balas giram em volta do ponto mirado e fecham juntas.
class Tempestade extends "res://src/combat/akumas/stands/tecnica_de_arma.gd":
	const QUANTAS := 12
	const ABRE := 0.7
	var _balas: Array[Node3D] = []
	var _centro := Vector3.ZERO
	var _prox := ABRE
	var _fim := false

	func mirar_assistido() -> void:
		travar(float(g.alcance), 40.0)

	func _montar() -> void:
		empunhar(0.9)
		firmar(0.6)
		_centro = chao_mirado(float(g.alcance))
		if _centro == Vector3.ZERO:
			_centro = pes() + dir * 6.0
		for i in QUANTAS:
			var b := bala(1.5)
			add_child(b)
			b.top_level = true
			b.visible = false
			_balas.append(b)
		ocupado_ate = 0.8

	func _passo(dt: float) -> void:
		segurar_arma(dt)
		var dura := float(g.dura)
		var fecha := clampf((t - ABRE - dura) / 0.25, 0.0, 1.0)
		for i in QUANTAS:
			var saiu := t - 0.12 - i * 0.045
			if saiu < 0.0:
				continue
			if not _balas[i].visible:
				_balas[i].visible = true
				if i % 2 == 0:
					estampido()
			var a := t * (5.0 + (i % 3)) * (1 if i % 2 == 0 else -1) + TAU * i / QUANTAS
			var r := float(g.raio) * (0.35 + 0.6 * float(i % 4) / 3.0) * (1.0 - fecha)
			var gira := _centro + Vector3(cos(a) * r, 0.6 + 0.35 * (i % 5) * (1.0 - fecha * 0.6), sin(a) * r)
			var p := peito().lerp(gira, clampf(saiu / 0.3, 0.0, 1.0))
			var antes := _balas[i].global_position
			AkumaGolpe.apontar(_balas[i], p, (p - antes).normalized() if p.distance_to(antes) > 0.02 else dir)
			if saiu > dt and i % 2 == 0:
				rasto(antes, p, 0.28, OURO, 0.24)
		if t >= _prox and t < ABRE + dura:
			_prox += float(g.tique)
			for a in alvos_perto(_centro, float(g.raio)):
				acertar(a, float(g.pulso), Vector3.ZERO)
			tocar(SOM_ARMA % "ricochete", _centro, -10.0, rng.randf_range(1.0, 1.6))
		if fecha >= 1.0 and not _fim:
			_fim = true
			for a in alvos_perto(_centro, float(g.raio)):
				acertar(a, float(g.dano), _centro, {"atirar": [5.0, 5.0], "de_atirar": _centro})
			for b in _balas:
				b.visible = false
			explodir(_centro + Vector3.UP * 0.8, float(g.raio) * 0.6)
			tocar(SOM_ARMA % "bomba", _centro, 0.0)
			onda(_centro, float(g.raio), 0.4)
			impacto("F")
			encerrar(0.6)


## Atira para a frente e o coice joga o dono para trás.
class Recuo extends "res://src/combat/akumas/stands/tecnica_de_arma.gd":
	var _foi := false

	func mirar_assistido() -> void:
		travar(float(g.alcance), 30.0)
		extra = {"longe": maxf(0.0, ate_a_parede(peito(), -dir, float(g.recua)) - 0.6)}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		empunhar(0.4)
		ocupado_ate = 0.25

	func _passo(dt: float) -> void:
		segurar_arma(dt)
		if not _foi:
			_foi = true
			var de := peito() + dir * 0.7
			atirar_projetil(de, {"vel": rumo(de) * 44.0, "vida": float(g.alcance) / 44.0, "raio": float(g.raio), "dano": float(g.dano), "guiado": 4.0, "visual": bala(1.4),
				"extra": {"empurrao": dir * float(g.empurra)}})
			mover(-dir * float(g.velocidade), float(extra.get("longe", 0.0)) / float(g.velocidade))
			estampido(true)
			impacto("M")
		if t > 0.45 and tiros_no_ar() == 0:
			encerrar(0.05)
