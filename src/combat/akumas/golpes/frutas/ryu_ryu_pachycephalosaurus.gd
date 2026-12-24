extends RefCounted
## RYU RYU PACHYCEPHALOSAURUS (Ulti) — crânio, quadril e disputa de distância (plano §9). Só Z, X e C.

const OSSO := Color(0.84, 0.78, 0.70)


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return Cabecada.new()
		"X": return Morteiro.new()
		"C": return Meteoro.new()
	return null


# ====================================================================================================== Z
## Bote de até 2,2 m terminando numa testada: 80 no primeiro que encostar, empurra meio metro. Sem alvo, o bote sai igual.
class Cabecada extends AkumaGolpe:
	var _partiu := false
	var _parou := false
	var _pegou := false

	func _montar() -> void:
		ocupado_ate = 0.70
		pose("akg_cabeca", 0.70, 0.30)
		transformar(["Head"], 0.72)

	func assistencia() -> Dictionary:
		return {"alcance": ALCANCE_MINIMO, "graus": 60.0, "correcao": 15.0}

	func _passo(_dt: float) -> void:
		if not _pegou and interrompido():
			encerrar(0.2)
			return
		if not _partiu and t >= 0.16:
			_partiu = true
			aproximar(alvo_assistido(ALCANCE_MINIMO, 60.0, 1.0) if com_dano else null, 2.2, 1.2, 0.20)
			traco(pes() + Vector3.UP * 0.6, pes() + Vector3.UP * 0.6 - dir * 1.0, OSSO, 0.14, 0.16)
			som("whoosh", pes(), 0.9)
		if _partiu and not _pegou and t < 0.46:
			var de := pes() + Vector3.UP * 0.9
			var a := o_mais_perto(alvos_no_cone(de, dir, 1.5, 60.0, 1.0), de)
			if a != null and visivel(de, a):
				_pegou = true
				_parou = true
				firmar(0.34)
				_leque()
				acertar(a, 80.0, de, {"atordoar": 0.1})
				empurrar(a, dir, 0.5)
				estouro(AlvosDeGolpe.centro(a), 0.3, 12, 3.5)
				som("impact", AlvosDeGolpe.centro(a), 1.3)
				impacto("L")
		if not _parou and t >= 0.36:
			_parou = true
			firmar(0.34)
			_leque()
		if t >= 0.46:
			encerrar(0.3)

	## A área da testada, desenhada onde o bote TERMINA (desenhada na partida, ficava para trás).
	func _leque() -> void:
		volume_cone(pes() + Vector3.UP * 1.3, dir, 1.5, 60.0, OSSO, 0.2)
		arco(pes() + Vector3.UP * 1.55 + dir * 0.4, dir, 0.7, 110.0, Color.WHITE, 0.2, 0.12)


# ====================================================================================================== X
## Segurar 0,25–0,75 s: arranca de 2,8 a 5 m com o crânio à frente; o primeiro alvo/parede encerra. 150, empurra 2 m.
class Morteiro extends AkumaGolpe:
	const CORRIDA := 0.28
	var _solta_em := -1.0
	var _dist := 2.8
	var _partiu := false
	var _freou := false
	var _acabou := false
	var _testa: Node3D

	func _montar() -> void:
		pose("akg_cabeca", 1.6, 0.9)
		transformar(["Head", "RightLeg", "LeftLeg"])

	func assistencia() -> Dictionary:
		return {"alcance": lerpf(2.8, 5.0, clampf((carga - 0.25) / 0.5, 0.0, 1.0)) + 0.7, "graus": 30.0, "correcao": 8.0}

	func soltar() -> void:
		if _solta_em < 0.0:
			_solta_em = maxf(t, 0.25)

	func _passo(_dt: float) -> void:
		if _solta_em < 0.0 or t < _solta_em or _acabou:
			return
		if not _partiu:
			_partiu = true
			_dist = lerpf(2.8, 5.0, clampf((_solta_em - 0.25) / 0.5, 0.0, 1.0))
			_solta_em = t
			ocupado_ate = t + 0.80
			pose("akg_cabeca", 0.8, 0.08)
			mover(dir * (_dist / CORRIDA), CORRIDA)
			var chao_ := pes() + Vector3.UP * 0.05                  # o trajeto, rente ao chão
			var fim := ate_a_parede(chao_ + Vector3.UP * 0.5, dir, _dist + 0.9)
			var lado := dir.cross(Vector3.UP).normalized() * 0.8
			for x: float in [-1.0, 1.0]:
				traco(chao_ + lado * x, chao_ + lado * x + dir * fim, OSSO, CORRIDA + 0.1, 0.06)
			estouro(pes() + Vector3.UP * 0.1, 0.3, 10, 3.0)
			som("whoosh", pes(), 0.7)
			_testa = Node3D.new()                                   # o aríete de ar que vai à frente do crânio
			add_child(_testa)
			for i in 2:
				var anel := TorusMesh.new()
				anel.inner_radius = 0.45 + 0.28 * i
				anel.outer_radius = anel.inner_radius + 0.08
				malha(_testa, anel, material_vivo(OSSO, 1.2, 0.8 - 0.3 * i), Vector3(0, 0, 0.35 * i), Vector3(90, 0, 0))
		if not _freou and t >= _solta_em + CORRIDA + 0.03:  # a corrida acaba seca; o contato ainda vale 0,1 s
			_freou = true
			firmar(0.42)
		var testa := pes() + Vector3.UP * 0.9
		if is_instance_valid(_testa):
			apontar(_testa, testa + dir * 0.6, dir)
		estouro(pes() + Vector3.UP * 0.1, 0.12, 3, 1.5)
		var a := o_mais_perto(no_corredor(testa, dir, 1.1, 1.6, 1.6), testa)
		if a != null:
			acertar(a, 150.0, testa)
			empurrar(a, dir, 2.0)
			estouro(AlvosDeGolpe.centro(a), 0.5, 18, 5.0)
			som("impact", AlvosDeGolpe.centro(a), 0.7)
			impacto("M")
		if a != null or t >= _solta_em + CORRIDA + 0.10 or not bate_parede(testa, testa + dir * 0.6).is_empty():
			_acabou = true
			if is_instance_valid(_testa):
				_testa.queue_free()
			firmar(0.42)
			encerrar(0.3)


# ====================================================================================================== C
## Precisa de um alvo até 3,5 m: avança (até 2,1 m), agarra e desce UMA cabeçada de 230. Interromper o usuário solta.
class Meteoro extends AkumaGolpe:
	var _avancou := false
	var _freou := false
	var _feito := false
	var _alvo: Node3D
	var _capturou_em := -1.0

	func _vitima(alcance: float) -> Node3D:
		var de := pes() + Vector3.UP * 0.9
		var perto: Array[Node3D] = []
		for a in AkumaAcerto.alvos(get_tree() if is_inside_tree() else dono.get_tree(), dono):
			if no_cone(AlvosDeGolpe.centro(a), de, dir, alcance, 50.0, 1.0) and bate_parede(de, AlvosDeGolpe.centro(a)).is_empty():
				perto.append(a)
		return o_mais_perto(perto, de)

	func recusa() -> bool:
		return alvo_assistido(ALCANCE_MINIMO, 50.0, 1.0) == null

	func assistencia() -> Dictionary:
		return {"alcance": ALCANCE_MINIMO, "graus": 50.0, "correcao": 12.0}

	func _montar() -> void:
		ocupado_ate = 1.45
		pose("akg_cabeca", 1.45, 0.75)
		transformar(["Head", "Body", "RightArm", "LeftArm", "RightLeg", "LeftLeg"], 1.55)   # a híbrida inteira, como no J

	func _passo(_dt: float) -> void:
		if not _feito and interrompido():
			_soltar_presa()
			encerrar(0.2)
			return
		if not _avancou and t >= 0.15:
			_avancou = true
			aproximar(_vitima(ALCANCE_MINIMO) if com_dano else null, 2.1, 1.4, 0.20)
			som("whoosh", pes(), 0.8)
		if not _freou and t >= 0.35:
			_freou = true
			firmar(1.0)
		if _capturou_em < 0.0 and t >= 0.35:
			_alvo = _vitima(1.6) if com_dano else null                # quem saiu do cone no avanço escapa
			if _alvo != null or t >= 0.50 or not com_dano:
				_capturou_em = t
				volume_cone(pes() + Vector3.UP * 1.1, dir, 1.6, 50.0, OSSO, 0.3)    # onde os braços fecham
				if _alvo != null and prender(_alvo, 0.45):
					som("snap", AlvosDeGolpe.centro(_alvo), 0.7)
		if _feito or _capturou_em < 0.0 or t < _capturou_em + 0.30:
			return
		_feito = true
		var testa := pes() + Vector3.UP * 1.0
		var a: Node3D = null
		if is_instance_valid(_alvo) and AlvosDeGolpe.centro(_alvo).distance_to(testa) < 2.2:
			a = _alvo
			if not alvos_na_linha(testa, testa + dir * 1.6, 0.45 + 0.35).has(_alvo) and imune_a_prisao(_alvo):
				a = null                                             # chefe não foi preso: pode ter saído da frente
		_soltar_presa()
		if a != null:
			acertar(a, 230.0, testa)
			empurrar(a, dir, 2.0, 0.2)
			var costas := AlvosDeGolpe.centro(a) + dir * 0.4
			var anel := TorusMesh.new()
			anel.inner_radius = 0.45
			anel.outer_radius = 0.6
			var no := Node3D.new()
			add_child(no)
			no.top_level = true
			apontar(no, costas, dir)
			malha(no, anel, material_vivo(OSSO, 1.2, 0.7), Vector3.ZERO, Vector3(90, 0, 0))
			sumir_em(no, 0.2)
			var alto := AlvosDeGolpe.centro(a) - dir * 0.3 + Vector3.UP * 1.6
			var antes := alto                                           # o arco da cabeça que desce
			for k in range(1, 7):
				var u := k / 6.0
				var p := alto.lerp(AlvosDeGolpe.centro(a) + Vector3.UP * 0.25, u * u) + dir * 0.5 * sin(PI * u)
				traco(antes, p, OSSO, 0.2, 0.05 + 0.03 * k, 0.85)
				antes = p
			estouro(AlvosDeGolpe.centro(a), 0.6, 22, 6.0)
			som("impact", AlvosDeGolpe.centro(a), 0.55)
			impacto("F")
		encerrar(0.5)

	func _soltar_presa() -> void:
		soltar_presos()

	func cancelar() -> void:
		_soltar_presa()
		super()
