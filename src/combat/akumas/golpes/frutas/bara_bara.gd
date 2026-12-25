extends RefCounted
## Bara Bara no Mi (19/12/2026, especificação do dono + kit do Codex): clique Punho Lançado, Z Cortes Aéreos, X Gran Fiesta,
## C Buggy Ball, F Corte Dimensional. Números em `AkumaRegras`; corpo em `assets/animations/codex/bara_bara_*.res`.
## A detecção roda em TODOS os peers (o desenho do convidado para onde o do servidor para); dano só no servidor (`acertar`).

static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"M1": return Punho.new()
		"Z": return Cortes.new()
		"X": return GranFiesta.new()
		"C": return BuggyBall.new()
		"F": return CorteDimensional.new()
	return null


class Bara extends AkumaGolpe:
	const Pecas := preload("res://src/combat/akumas/bara_pecas.gd")
	const CLIPE := "res://assets/animations/codex/bara_bara_%s.res"
	const POSE := "codex"
	const B := GradeVoxel.BLOCO
	var _solta_em := -1.0

	## Corpo tocando o clipe do Blender até `fim` s; `preso` > 0 trava o dono esse tempo.
	func corpo(clipe: String, fim: float, preso: float) -> void:
		if dono.get("_yaw") != null:
			dono.set("_yaw", atan2(-dir.x, -dir.z))
		var anim := _animador()
		var caminho := CLIPE % clipe
		if anim != null and ResourceLoader.exists(caminho):
			anim.play_baked(load(caminho), 1.0, 0.0, "", fim)
		ocupado_ate = preso if preso > 0.0 else 0.3
		if preso > 0.0:
			dono.set_meta("custom_pose", POSE)
			_solta_em = preso
			firmar(preso)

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

	## Alvos que o segmento de→ate toca, do mais perto de `de` para o mais longe. Vale em qualquer peer.
	func tocados(de: Vector3, ate: Vector3, raio: float) -> Array[Node3D]:
		var saida := AkumaAcerto.alvos(get_tree(), dono).filter(func(a: Node3D) -> bool: return AkumaGolpe.na_linha(AlvosDeGolpe.centro(a), de, ate, raio))
		saida.sort_custom(func(a: Node3D, b: Node3D) -> bool: return AlvosDeGolpe.centro(a).distance_squared_to(de) < AlvosDeGolpe.centro(b).distance_squared_to(de))
		return saida

	## Base com +Z em `rumo_` (a frente das peças do GLB).
	static func virado(rumo_: Vector3) -> Basis:
		return Basis.looking_at(rumo_, Vector3.UP if absf(rumo_.y) < 0.99 else Vector3.RIGHT, true)

	func solto(nome: String, onde: Vector3, escala := 1.0, base := Basis.IDENTITY) -> MeshInstance3D:
		var m: MeshInstance3D = Pecas.peca(nome, self)
		m.top_level = true
		m.global_transform = Transform3D(base.scaled_local(Vector3.ONE * escala), onde)
		return m

	## Peça que cresce (ou encolhe) e some: anéis, clarões, rasgos.
	func estalo(nome: String, onde: Vector3, de: float, para: float, dur: float, base := Basis.IDENTITY) -> void:
		var m := solto(nome, onde, de, base)
		var tw := m.create_tween()
		tw.tween_property(m, "scale", Vector3.ONE * para, dur).set_ease(Tween.EASE_OUT)
		tw.tween_property(m, "scale", Vector3.ONE * 0.01, dur * 0.4)
		tw.tween_callback(m.queue_free)

	func cancelar() -> void:
		var anim := _animador() if is_instance_valid(dono) else null
		if anim != null:
			anim.play_baked(null)
		super.cancelar()

	func _exit_tree() -> void:
		_largar()
		super._exit_tree()


# ====================================================================================================== CLIQUE
class Punho extends Bara:
	const SAI := 0.12                  # s: até aqui o punho ainda está no braço
	const PICO := 0.35                 # s: fim do alcance
	const FIM := 0.65
	var _mao: Node3D                   # a mão de verdade do personagem (escondida enquanto voa)
	var _punho: Node3D                 # a cópia que voa
	var _antes := Vector3.ZERO
	var _volta_de := Vector3.ZERO
	var _volta_em := -1.0
	var _aneis := 0

	func _montar() -> void:
		var lado := "R" if int(dono.get_meta("bara_punho", 0)) % 2 == 0 else "L"
		dono.set_meta("bara_punho", int(dono.get_meta("bara_punho", 0)) + 1)
		corpo("M1" if lado == "R" else "M2", FIM, 0.0)
		var m := modelo()
		_mao = m.find_child("Wrist_" + lado, true, false) as Node3D if m != null else null
		som("whoosh", peito(), 1.5)

	func _passo(_dt: float) -> void:
		if _punho == null:
			if t < SAI:
				return
			_soltar_punho()
		var casa := _mao.global_position if is_instance_valid(_mao) else peito()
		var pos: Vector3
		if _volta_em < 0.0:
			var f := clampf((t - SAI) / (PICO - SAI), 0.0, 1.0)
			pos = casa.lerp(peito() + rumo(peito()) * float(g.alcance) * B, f)
			var parede := bate_parede(_antes, pos)
			var alvos_ := tocados(_antes, pos, float(g.raio))
			if not alvos_.is_empty():
				pos = AlvosDeGolpe.centro(alvos_[0])
				_impacto(alvos_[0])
				_voltar(pos)
			elif not parede.is_empty():
				pos = parede.position
				_voltar(pos)
			elif f >= 1.0:
				_voltar(pos)
			if int((t - SAI) / 0.05) > _aneis:
				_aneis += 1
				estalo("M1 | Anel quadrado", pos, 0.6, 1.5, 0.14, virado(rumo(peito())))
		else:
			var f := clampf((t - _volta_em) / maxf(FIM - PICO, 0.01), 0.0, 1.0)
			pos = _volta_de.lerp(casa, f)
			if f >= 1.0:
				_recolher()
				encerrar(0.15)
				return
		_antes = pos
		_punho.global_position = pos

	func _soltar_punho() -> void:
		if is_instance_valid(_mao):
			_punho = _mao.duplicate() as Node3D
			add_child(_punho)
			_punho.top_level = true
			_punho.global_transform = _mao.global_transform
			_mao.visible = false
		else:
			_punho = solto("M1 | Luz do punho", peito())
		_antes = _punho.global_position

	func _voltar(de: Vector3) -> void:
		_volta_de = de
		_volta_em = t

	func _impacto(a: Node3D) -> void:
		acertar(a, float(g.dano))                    # só o empurrão curto abaixo: o recuo do Minecraft somado jogava o alvo fora do próximo soco
		empurrar(a, dir, float(g.empurra))
		estouro(AlvosDeGolpe.centro(a), 0.5, 14, 4.0)
		som("impact", AlvosDeGolpe.centro(a), 1.5)

	func _recolher() -> void:
		if is_instance_valid(_mao):
			_mao.visible = true
		if is_instance_valid(_punho):
			_punho.queue_free()

	func _exit_tree() -> void:
		_recolher()
		super._exit_tree()


# ====================================================================================================== Z
class Cortes extends Bara:
	## CORTES DO NADA (19/12/2026, pedido do dono): surgem parados no ar em volta do inimigo mais próximo, cada um no seu ritmo,
	## aparecem e somem depressa. Sem bolinha nem voo que os explique.
	const COMECA := 0.45               # s: o gesto antes do primeiro corte
	const DURA := 1.95                 # s de cortes (1,5x os 1,3 s anteriores)
	const N := 40
	const PANCADAS := 9                # vezes que cada alvo dentro é ferido (9 x dano)
	const APARECE := 0.04
	const SOME := 0.07
	var _alvo: Node3D
	var _centro := Vector3.ZERO
	var _fila: Array = []              # {nasce, vive, desvio, giro, tam, peca}
	var _cortes: Array = []            # {no, ate}
	var _aberto := false
	var _proxima := 0.0
	var _levou := {}

	func _montar() -> void:
		corpo("Z", 1.2, 0.65)
		som("charge", peito(), 1.3)
		_semear(COMECA, DURA)

	func _semear(de: float, dura: float) -> void:
		for i in N:
			var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.5, 0.7), rng.randf_range(-1, 1)).normalized()
			_fila.append({"nasce": de + dura * pow(rng.randf(), 1.1), "vive": rng.randf_range(0.08, 0.36),
				"desvio": d * float(g.raio) * pow(rng.randf(), 0.6), "tam": rng.randf_range(0.9, 2.1), "peca": i % 9 + 1,
				"giro": Basis.from_euler(Vector3(rng.randf_range(-PI, PI), rng.randf_range(-PI, PI), rng.randf_range(-PI, PI)))})
		_fila.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.nasce < b.nasce)

	## O inimigo mais próximo do usuário, ao alcance e sem parede no meio.
	func _mais_proximo() -> Node3D:
		var melhor: Node3D
		var d := float(g.alcance) * B
		for a in AkumaAcerto.alvos(get_tree(), dono):
			var x := AlvosDeGolpe.centro(a).distance_to(peito())
			if x < d and bate_parede(peito(), AlvosDeGolpe.centro(a)).is_empty():
				d = x
				melhor = a
		return melhor

	func _abrir() -> void:
		_aberto = true
		_alvo = _mais_proximo()
		if _alvo != null:
			return
		var v := (ponto - peito()) if ponto != Vector3.ZERO else mira * float(g.alcance) * B
		v = v.limit_length(float(g.alcance) * B)
		var parede := bate_parede(peito(), peito() + v)
		_centro = (parede.position as Vector3) - v.normalized() * 0.5 if not parede.is_empty() else peito() + v
		_centro.y = maxf(_centro.y, pes().y + 1.0)

	func _passo(_dt: float) -> void:
		if t < COMECA:
			return
		if not _aberto:
			_abrir()
		if is_instance_valid(_alvo) and not _alvo.is_queued_for_deletion():
			_centro = AlvosDeGolpe.centro(_alvo)       # cortes novos nascem onde o alvo está; os já abertos ficam parados
		while not _fila.is_empty() and t >= float(_fila[0].nasce):
			_cortar(_fila.pop_front())
		for i in range(_cortes.size() - 1, -1, -1):
			if t >= float(_cortes[i].ate):
				(_cortes[i].no as Node3D).queue_free()
				_cortes.remove_at(i)
		if t < COMECA + DURA and t >= _proxima:
			_proxima = t + DURA / PANCADAS - 0.01
			for a in alvos_perto(_centro, float(g.raio)):
				if int(_levou.get(a, 0)) < PANCADAS:
					_levou[a] = int(_levou.get(a, 0)) + 1
					acertar(a, float(g.dano))             # sem empurrão: o alvo fica onde os cortes estão
					estouro(AlvosDeGolpe.centro(a), 0.35, 6, 4.0)
		if _fila.is_empty() and _cortes.is_empty() and t >= COMECA + DURA:
			encerrar(0.4)

	## Um corte: risca o ar de repente, fica o seu tempo e fecha como um fio.
	func _cortar(c: Dictionary) -> void:
		var tam: float = c.tam
		var no := solto("Z | Meia-lua %02d" % c.peca, _centro + (c.desvio as Vector3), 1.0, c.giro)
		var base := (c.giro as Basis)
		no.global_basis = base.scaled_local(Vector3(tam * 0.15, tam * 0.15, tam))
		var tw := no.create_tween()
		tw.tween_property(no, "scale", Vector3.ONE * tam, APARECE).set_ease(Tween.EASE_OUT)
		tw.tween_interval(c.vive)
		tw.tween_property(no, "scale", Vector3(tam * 1.3, 0.01, tam * 1.3), SOME)
		_cortes.append({"no": no, "ate": t + APARECE + float(c.vive) + SOME})
		som("snap", no.global_position, 1.3 + rng.randf() * 0.7)

	func _canal_voltou(seg: float) -> void:
		for c in _cortes:
			c.ate = float(c.ate) - seg
		_proxima = 0.0
		_levou.clear()
		_aberto = false                    # o alvo pode ter mudado: escolhe de novo
		_fila.clear()
		_semear(t, COMECA + DURA - t)


# ====================================================================================================== X
class GranFiesta extends Bara:
	const ABRE := 0.7
	const VOO := 0.9                   # 53 m em 0,9 s (antes 26 m em 0,85 s)
	const ESCALA := 2.6
	const MARCA := 5.0
	var _cortes: Array[MeshInstance3D] = []
	var _de := Vector3.ZERO
	var _frente := Vector3.FORWARD
	var _antes := Vector3.ZERO
	var _fim := false

	func _montar() -> void:
		corpo("X", 1.6, 1.2)
		som("charge", peito(), 0.8)

	func _passo(_dt: float) -> void:
		if t < ABRE:
			return
		if _cortes.is_empty():
			_abrir()
		if _fim:
			return
		var f := clampf((t - ABRE) / VOO, 0.0, 1.0)
		var eixo := _de + _frente * float(g.alcance) * B * f
		var parede := bate_parede(_antes, eixo)
		if not parede.is_empty():
			eixo = parede.position
		for a in tocados(_antes, eixo, float(g.raio)):
			if primeira_vez(a):
				_golpear(a)
		_antes = eixo
		var base := virado(_frente)
		var alto := Vector3.UP * sin(PI * f) * 1.4           # só o desenho sobe no giro, para as pontas não entrarem no chão
		for i in 2:
			var giro := (0.7 if i == 0 else -0.7) + TAU * f
			_cortes[i].global_transform = Transform3D(base.rotated(_frente, giro).scaled_local(Vector3.ONE * ESCALA), eixo + alto)
		if f >= 1.0 or not parede.is_empty():
			_fim = true
			estouro(eixo, 1.6, 40, 8.0)
			for c in _cortes:
				c.visible = false
			encerrar(0.6)

	func _abrir() -> void:
		_frente = rumo(peito())
		_de = peito() + _frente * 0.6
		_antes = peito()
		for lado in ["_L", "_R"]:
			_cortes.append(solto("X | Corte gigante " + lado, _de, ESCALA, virado(_frente)))
		som("boom", _de, 1.4)
		tremor(0.12, 0.3)

	func _golpear(a: Node3D) -> void:
		acertar(a, float(g.dano), pes())
		empurrar(a, _frente, float(g.empurra), 0.3)
		estouro(AlvosDeGolpe.centro(a), 1.2, 30, 6.0)
		som("impact", AlvosDeGolpe.centro(a), 0.8)
		_marcar(a)

	## Só visual: o X rosa no peito, pulsando 5 s e sumindo. Filho do alvo (anda com ele); uma nova marca renova.
	func _marcar(a: Node3D) -> void:
		var antiga := a.get_node_or_null("MarcaBara")
		if antiga != null:
			antiga.name = "MarcaBaraVelha"
			antiga.queue_free()
		var marca := Node3D.new()
		marca.name = "MarcaBara"
		a.add_child(marca)
		marca.global_position = AlvosDeGolpe.centro(a) - _frente * 0.45
		marca.global_basis = virado(-_frente)
		for i in 2:
			var risco: MeshInstance3D = Pecas.peca("X | Marca • " + ("_L" if i == 0 else "_R"), marca, 0.3)
			risco.rotation.z = 0.75 if i == 0 else -0.75
		AkumaVisual.nuvem(marca, 0.35, c1, 10, false, 0.7, 0.05)
		var pulsa := marca.create_tween().set_loops()
		pulsa.tween_property(marca, "scale", Vector3.ONE * 1.18, 0.2)
		pulsa.tween_property(marca, "scale", Vector3.ONE * 0.95, 0.2)
		var some := marca.create_tween()
		some.tween_interval(MARCA - 1.2)
		for m in marca.find_children("*", "MeshInstance3D", true, false):
			some.parallel().tween_property(m, "transparency", 1.0, 1.2).set_delay(MARCA - 1.2)
		some.chain().tween_callback(marca.queue_free)


# ====================================================================================================== C
class BuggyBall extends Bara:
	const MONTA := 0.55                # s: peças encaixadas
	const FOGO := 0.9
	const SOME := 1.6
	const VELOCIDADE := 30.0
	var _canhao: Node3D
	var _pecas: Array[MeshInstance3D] = []
	var _lugar: Array[Transform3D] = []
	var _bola: MeshInstance3D
	var _boca := Vector3.ZERO
	var _frente := Vector3.FORWARD
	var _base := Vector3.ZERO
	var _andou := 0.0
	var _atirou := false
	var _estourou := false

	func _montar() -> void:
		corpo("C", 1.5, 1.2)
		_base = pes() + dir * 2.0
		_boca = _base + Vector3.UP * 0.9 + dir * 1.1
		_canhao = Node3D.new()
		add_child(_canhao)
		_canhao.top_level = true
		_canhao.global_transform = Transform3D(virado(dir), _base)
		_pecas = Pecas.canhao(_canhao)
		for p in _pecas:
			_lugar.append(p.transform)
			p.scale = Vector3.ONE * 0.01
		estouro(_base + Vector3.UP * 0.6, 1.0, 24, 2.5)
		som("charge", _base, 0.6)

	func _passo(dt: float) -> void:
		for i in _pecas.size():
			if not is_instance_valid(_pecas[i]):
				continue
			var f := ease(clampf((t - 0.04 * i) / (MONTA - 0.04 * _pecas.size()), 0.0, 1.0), 0.4)
			var lugar := _lugar[i]
			lugar.origin += Vector3(signf(lugar.origin.x) * 0.5, 0.8, 0.0) * (1.0 - f)
			_pecas[i].transform = Transform3D(lugar.basis.scaled_local(Vector3.ONE * maxf(f, 0.01)), lugar.origin)
		if _bola == null and t >= MONTA:
			_bola = solto("C | Buggy Ball • projétil único", _boca, 0.01, virado(dir))
		if not _atirou:
			if _bola != null:
				_bola.scale = Vector3.ONE * 1.4 * clampf((t - MONTA) / 0.25, 0.01, 1.0)
			if t >= FOGO:
				_disparar()
		elif not _estourou:
			_voar(dt)
		if t >= SOME and _canhao != null:
			estouro(_base + Vector3.UP * 0.7, 1.2, 36, 3.5)           # o canhão vira cubos rosa
			_canhao.queue_free()
			_canhao = null
			_pecas.clear()
		if _estourou and _canhao == null:
			encerrar(1.2)

	func _disparar() -> void:
		_atirou = true
		_frente = rumo(_boca)
		_frente.y = clampf(_frente.y, -0.35, 0.6)
		_frente = _frente.normalized()
		estalo("C | Clarão", _boca, 0.8, 1.8, 0.08)
		estouro(_boca, 1.0, 30, 6.0)
		AkumaVisual.nuvem(_canhao, 0.9, Color("6a5570"), 24, false, 0.9, 0.35)
		_canhao.global_position -= dir * 0.3                          # recuo
		som("boom", _boca, 0.9)
		tremor(0.15, 0.3)
		if not bate_parede(peito(), _boca).is_empty():                # canhão montado dentro de uma parede: explode nela
			_explodir(peito())

	func _voar(dt: float) -> void:
		var de := _bola.global_position
		var passo := minf(VELOCIDADE * dt, float(g.alcance) * B - _andou)
		var onde := de + _frente * passo
		_andou += passo
		var parede := bate_parede(de, onde)
		if not parede.is_empty():
			onde = parede.position
		var alvos_ := tocados(de, onde, 1.0)
		if not alvos_.is_empty():
			onde = AlvosDeGolpe.centro(alvos_[0])
		_bola.global_position = onde
		_bola.rotate_object_local(Vector3.RIGHT, 9.0 * dt)
		if not parede.is_empty() or not alvos_.is_empty() or _andou >= float(g.alcance) * B - 0.01:
			_explodir(onde)

	func _explodir(onde: Vector3) -> void:
		_estourou = true
		_bola.visible = false
		var raio := float(g.raio) * B
		for a in alvos_perto(onde, raio):
			acertar(a, float(g.dano), onde)
			if not AkumaGolpe.e_chefe(a):
				AkumaAcerto.atirar(a, onde, float(g.atirar[0]), float(g.atirar[1]))
		estalo("C | Núcleo", onde, 0.5, raio * 0.45, 0.16)
		for i in 3:
			estalo("C | Onda de choque", onde + Vector3.UP * 0.2 * i, 0.3, raio, 0.3 + 0.08 * i)
		for i in 12:
			var fora := Vector3(rng.randf_range(-1, 1), rng.randf_range(0.0, 1.0), rng.randf_range(-1, 1)).normalized() * raio * rng.randf_range(0.2, 0.7)
			estalo("C | Detonação" + ("" if i == 0 else "_%03d" % i), onde + fora, 0.3, rng.randf_range(1.0, 2.2), 0.35)
		estouro(onde, raio * 0.6, 60, 14.0)
		AkumaVisual.nuvem(self, raio * 0.3, Color("45354f"), 30, false, 1.2, 0.6)
		som("boom", onde, 0.6)
		tremor(0.3, 0.6)


# ====================================================================================================== F
class CorteDimensional extends Bara:
	const SOLTA := 0.48
	const RASGA := 0.65
	const ARMA := 0.9                  # s: antes disto a ruptura ainda está abrindo e não leva ninguém
	const DURA := 8.0
	const LARGURA := 0.7
	var _mao: Node3D
	var _esfera: MeshInstance3D
	var _rasgos: Array[MeshInstance3D] = []
	var _entrada := Vector3.ZERO       # no chão
	var _saida := Vector3.ZERO
	var _frente := Vector3.FORWARD
	var _antes := {}                   # id -> posição no quadro anterior (travessia rápida não passa batido)
	var _fechado := false

	func _montar() -> void:
		corpo("F", 0.85, 0.7)
		var m := modelo()
		_mao = m.find_child("Wrist_R", true, false) as Node3D if m != null else null
		_esfera = solto("F | Esfera na mão", _na_mao(), 0.01)
		som("charge", peito(), 1.8)

	func _na_mao() -> Vector3:
		return _mao.global_position if is_instance_valid(_mao) else peito() + dir * 0.5

	func _passo(_dt: float) -> void:
		if t < SOLTA:
			_esfera.global_position = _na_mao()
			_esfera.scale = Vector3.ONE * clampf(t / 0.25, 0.01, 1.0)
			return
		if t < RASGA:
			_esfera.global_position = _na_mao() + dir * 1.0 * (t - SOLTA) / (RASGA - SOLTA)
			return
		if _rasgos.is_empty():
			_abrir()
		if _fechado:
			return
		var abre := clampf((t - RASGA) / 0.2, 0.05, 1.0)
		for r in _rasgos:
			r.scale = Vector3(abre * (1.0 + 0.05 * sin(t * 14.0)), 1.0, 1.0)
		if com_dano and t >= ARMA:
			_procurar_viajante()
		if t >= RASGA + DURA:
			_fechar()

	func _abrir() -> void:
		_frente = dir
		var alvo := _esfera.global_position
		_esfera.queue_free()
		_entrada = Vector3(alvo.x, pes().y, alvo.z)
		_saida = _ponto_de_saida()
		for onde in [_entrada, _saida]:
			_rasgos.append(solto("F | Entrada", onde + Vector3.UP * 1.2, 1.0, virado(_frente)))
			AkumaVisual.nuvem(_rasgos.back(), 0.9, c1, 26, false, 0.8, 0.09)
		som("snap", _entrada, 0.6)
		tremor(0.08, 0.2)

	## A saída fica entre o jogador e o ponto máximo, na direção do mouse: o que a cruz aponta, limitado ao alcance. Telhado vale.
	func _ponto_de_saida() -> Vector3:
		var de := peito()
		var maximo := float(g.alcance) * B
		var alvo := ponto if ponto != Vector3.ZERO else de + mira * maximo
		var v := alvo - de
		var no_ar := v.length() > maximo - 0.1
		if no_ar:
			v = v.normalized() * maximo
		return _destino_seguro(_entrada, de + v - (Vector3.UP * 1.0 if no_ar else Vector3.ZERO))

	## A última posição segura no caminho até `quer`: volta metro a metro até haver espaço para um corpo e chão lá embaixo (nunca no vazio).
	func _destino_seguro(de: Vector3, quer: Vector3) -> Vector3:
		var total := de.distance_to(quer)
		var forma := CapsuleShape3D.new()
		forma.radius = 0.4
		forma.height = 1.7
		var consulta := PhysicsShapeQueryParameters3D.new()
		consulta.shape = forma
		consulta.collision_mask = 1
		var espaco := get_world_3d().direct_space_state
		var d := total
		while d > 0.5:
			var p := de.lerp(quer, d / total)
			for sobe: float in [0.05, 0.5, 1.2]:          # o ponto mirado é uma superfície: os pés ficam em cima dela
				var pe := p + Vector3.UP * sobe
				consulta.transform = Transform3D(Basis.IDENTITY, pe + Vector3.UP * 0.9)
				if not espaco.intersect_shape(consulta, 1).is_empty():
					continue
				if not espaco.intersect_ray(PhysicsRayQueryParameters3D.create(pe + Vector3.UP * 0.5, pe + Vector3.DOWN * 200.0, 1)).is_empty():
					return pe
			d -= 1.0
		return de

	func _procurar_viajante() -> void:
		var candidatos: Array = [dono] + AlvosDeGolpe.todos(get_tree())
		for no in candidatos:
			if not (no is CharacterBody3D) or AkumaGolpe.e_chefe(no):
				continue
			var corpo_ := no as CharacterBody3D
			var agora := AlvosDeGolpe.centro(corpo_)
			var antes: Vector3 = _antes.get(corpo_.get_instance_id(), agora)
			_antes[corpo_.get_instance_id()] = agora
			if AkumaGolpe.na_linha(_entrada + Vector3.UP * 1.0, antes, agora, LARGURA):
				_levar(corpo_)
				return

	## O primeiro que atravessa: reaparece 2 blocos à frente da saída (e a ruptura fecha).
	func _levar(quem: CharacterBody3D) -> void:
		var centro_dos_pes := quem.global_position.y - _entrada.y          # o jogador guarda a posição no centro da cápsula
		var destino := _destino_seguro(_saida, _saida + _frente * 2.0 * B) + Vector3.UP * clampf(centro_dos_pes, 0.0, 1.2)
		var autoridade := quem.get_multiplayer_authority() if quem.is_in_group("player") else 0
		if quem == dono:
			teleportar(destino)
		else:
			quem.global_position = destino
			quem.velocity = Vector3.ZERO
			if autoridade != 0 and quem.get("_is_authority") != true and nativa != null:
				nativa.controlador.mostrar_akuma("teleporte_jogador", {"autoridade": autoridade, "destino": destino})
		_separar_em_blocos(quem)
		if nativa != null:
			nativa.controlador.mostrar_akuma("repetir", {"tecla": tecla})        # os outros peers fecham as rupturas
		_fechar()

	func _separar_em_blocos(quem: Node3D) -> void:
		var m: Node3D = quem.call("modelo_visual") if quem.has_method("modelo_visual") else null
		if m == null:
			return
		m.visible = false
		get_tree().create_timer(0.3).timeout.connect(func() -> void:
			if is_instance_valid(m):
				m.visible = true)

	func _fechar() -> void:
		_fechado = true
		for r in _rasgos:
			estouro(r.global_position, 1.1, 34, 4.0)
			var tw := r.create_tween()
			tw.tween_property(r, "scale", Vector3(0.01, 1.2, 0.01), 0.25)
			tw.tween_callback(r.queue_free)
		som("snap", _entrada, 1.4)
		encerrar(0.6)

	## Só nos outros peers: o servidor avisa que alguém atravessou. Apertar F de novo não mexe na ruptura.
	func repetir() -> bool:
		if not com_dano and not _fechado and not _rasgos.is_empty():
			_fechar()
		return false
