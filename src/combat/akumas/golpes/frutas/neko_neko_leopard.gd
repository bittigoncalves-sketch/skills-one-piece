extends RefCounted
## NEKO LEOPARD (Lucci) — predador de curta distância: ferida, corte vertical, ave de ar, mão inteira e descarga dos dois punhos (plano §5).

const AMBAR := Color(1.0, 0.69, 0.18)
const AR := Color(0.93, 0.95, 1.0)


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return PistolaDeGarra.new()
		"X": return ChuteTempestade.new()
		"C": return PassaroDaVitoria.new()
		"V": return PistolaDeMao.new()
		"B": return SeisReis.new()
	return null


# ====================================================================================================== Z
## Três garras rasgam o ar à frente (corredor de 3,5 × 1,3 × 1,4 m): 70 no primeiro e a ferida sangra 8 em +0,5 s e +1 s. A ferida nova substitui a antiga.
class PistolaDeGarra extends AkumaGolpe:
	const FERIDA := "ferida_de_leopardo"
	var _aberto := false
	var _de := Vector3.ZERO
	var _r := Vector3.FORWARD
	var _alvo: Node3D
	var _tiques := 0

	func _montar() -> void:
		ocupado_ate = 0.48
		pose("akg_dedo", 0.48, 0.14)
		transformar(["RightArm"], 0.6)

	func assistencia() -> Dictionary:
		return {"alcance": ALCANCE_MINIMO, "graus": 40.0, "correcao": 12.0}

	func _passo(_dt: float) -> void:
		if not _aberto and t >= 0.14:
			_aberto = true
			_de = peito()
			_r = rumo(_de)
			volume_corredor(_de, _r, ALCANCE_MINIMO, 1.3, 1.4, AMBAR, 0.16)
			garras(_de, _r, ALCANCE_MINIMO, 0.38, AMBAR, 0.18)
			som("whoosh", _de, 1.2)
		if _aberto and _alvo == null and t < 0.30:
			_alvo = o_mais_perto(no_corredor(_de, _r, ALCANCE_MINIMO, 1.3, 1.4), _de)
			if _alvo != null:
				acertar(_alvo, 70.0, _de, {"atordoar": 0.0})
				_alvo.set_meta(FERIDA, get_instance_id())
				estouro(AlvosDeGolpe.centro(_alvo), 0.2, 8, 2.0)
				som("snap", AlvosDeGolpe.centro(_alvo), 1.2)
				impacto("L")
		if _alvo != null and _tiques < 2 and t >= 0.64 + 0.5 * _tiques:
			_tiques += 1
			if is_instance_valid(_alvo) and _alvo.get_meta(FERIDA, 0) == get_instance_id():
				acertar(_alvo, 8.0, Vector3.ZERO, {"atordoar": 0.0})
				estouro(AlvosDeGolpe.centro(_alvo), 0.15, 4, 1.5)
		if t >= 0.30 and (_alvo == null or _tiques >= 2):
			encerrar(0.3)


# ====================================================================================================== X
## Chute ascendente: crescente VERTICAL (2,4 m de alto, fino) a 24 m/s até 13,2 m; 100, até 2 alvos, levanta um pouco.
class ChuteTempestade extends AkumaGolpe:
	var _onda_no: Node3D
	var _inicio := Vector3.ZERO
	var _andado := 0.0
	var _cortados := 0

	func _montar() -> void:
		ocupado_ate = 1.05
		pose("akg_chute", 1.05, 0.23)
		transformar(["RightLeg", "LeftLeg"], 1.05)

	func _passo(dt: float) -> void:
		if t < 0.23:
			return
		if _onda_no == null:
			_inicio = pes() + Vector3.UP * 1.2 + dir * 0.6
			_onda_no = Node3D.new()
			add_child(_onda_no)
			apontar(_onda_no, _inicio, dir)
			_onda_no.top_level = true
			for i in range(-4, 5):                                   # meia-lua em pé
				var caixa := BoxMesh.new()
				caixa.size = Vector3(0.06, 0.34, 0.22 - absf(i) * 0.03)
				malha(_onda_no, caixa, material_vivo(AR if absi(i) < 3 else AMBAR, 1.1), Vector3(0, i * 0.27, i * i * 0.04))
			som("whoosh", _inicio, 1.4)
		var passo := minf(24.0 * dt, 13.2 - _andado)
		var bateu := not bate_parede(_inicio + dir * _andado, _inicio + dir * (_andado + passo)).is_empty()
		if not bateu:
			for a in na_frente(_inicio, dir, _andado, _andado + passo, 0.175 + 0.4, 1.2 + 0.6):
				if _cortados < 2 and primeira_vez(a):
					_cortados += 1
					acertar(a, 100.0, _inicio, {"atordoar": 0.2})
					erguer(a, 0.8)
					risco(AlvosDeGolpe.centro(a) + Vector3.DOWN * 0.6, AlvosDeGolpe.centro(a) + Vector3.UP * 0.6, AR, 0.15)
					impacto("L")
			_andado += passo
			_onda_no.global_position = _inicio + dir * _andado
		if bateu or _andado >= 13.2 or _cortados >= 2:
			_onda_no.visible = false
			encerrar(0.3)


# ====================================================================================================== C
## Frente em forma de ave (duas asas de ar, 6 m de envergadura) a 20 m/s por 18 m; 160 uma vez por alvo, até 5.
class PassaroDaVitoria extends AkumaGolpe:
	var _ave: Node3D
	var _inicio := Vector3.ZERO
	var _rumo := Vector3.FORWARD
	var _andado := 0.0
	var _cortados := 0

	func _montar() -> void:
		ocupado_ate = 1.95
		pose("akg_garras", 1.3, 0.55)
		transformar(["RightArm", "LeftArm"], 1.3)
		firmar(0.95)

	func _passo(dt: float) -> void:
		if t < 0.55:
			return
		if _ave == null:
			_rumo = dir
			_inicio = pes() + Vector3.UP * 1.0 + _rumo * 1.0
			_ave = Node3D.new()
			add_child(_ave)
			_ave.top_level = true
			apontar(_ave, _inicio, _rumo)
			for lado: float in [-1.0, 1.0]:
				for i in 6:                                              # a asa: penas de ar recuando para as pontas
					var pena := BoxMesh.new()
					pena.size = Vector3(0.55, 0.05, 0.42 - i * 0.05)
					malha(_ave, pena, material_vivo(AR if i < 5 else AMBAR, 1.2, 0.85), Vector3(lado * (0.25 + i * 0.52), i * 0.05, i * 0.22), Vector3(0, -lado * 22.0, lado * 6.0))
			som("cannon", _inicio, 1.8)
		var passo := minf(20.0 * dt, 18.0 - _andado)
		for a in na_frente(_inicio, _rumo, _andado, _andado + passo, 3.0 + 0.25, 0.25 + 0.8, 0.4):
			if _cortados < 5 and primeira_vez(a):
				_cortados += 1
				acertar(a, 160.0, _inicio, {"atordoar": 0.2})
				estouro(AlvosDeGolpe.centro(a), 0.4, 14, 4.0)
				if _cortados == 1:
					impacto("M")
		_andado += passo
		_ave.global_position = _inicio + _rumo * _andado
		if _andado >= 18.0 or not bate_parede(_inicio + _rumo * (_andado - passo), _inicio + _rumo * _andado).is_empty() and _andado > 1.0 and not _largo():
			_ave.visible = false
			encerrar(0.3)

	## Ainda há passagem em algum dos lados? (a parede corta cada asa localmente)
	func _largo() -> bool:
		var lado := _rumo.cross(Vector3.UP).normalized() * 2.5
		return bate_parede(_inicio + lado, _inicio + lado + _rumo * _andado).is_empty() or bate_parede(_inicio - lado, _inicio - lado + _rumo * _andado).is_empty()


# ====================================================================================================== V
## Segurar 0,25–0,7 s: os cinco dedos unidos numa lança de ar (corredor de 3,6 × 1,1 × 1,2 m), 130–180, empurra 1,2 m. Um único acerto.
class PistolaDeMao extends AkumaGolpe:
	var _solta_em := -1.0
	var _forca := 130.0
	var _aberto := false
	var _de := Vector3.ZERO
	var _r := Vector3.FORWARD
	var _pegou := false

	func _montar() -> void:
		pose("akg_vetor", 1.2, 0.7)
		transformar(["RightArm"], 1.5)

	func assistencia() -> Dictionary:
		return {"alcance": 3.6, "graus": 30.0, "correcao": 10.0}

	func soltar() -> void:
		if _solta_em < 0.0:
			_solta_em = maxf(t, 0.25)

	func _passo(_dt: float) -> void:
		if _solta_em < 0.0 or t < _solta_em:
			return
		if ocupado_ate < _solta_em:
			_forca = lerpf(130.0, 180.0, clampf((_solta_em - 0.25) / 0.42, 0.0, 1.0))
			ocupado_ate = _solta_em + 0.64
			firmar(0.64)
			pose("akg_dedo", 0.64, 0.08)
		if not _aberto and t >= _solta_em + 0.08:
			_aberto = true
			_de = peito()
			_r = rumo(_de)
			volume_corredor(_de, _r, 3.6, 1.1, 1.2, AMBAR, 0.18)
			var fim := ate_a_parede(_de, _r, 3.6)
			var lado := _r.cross(Vector3.UP).normalized()
			for i in range(-2, 3):                                   # cinco fios que convergem na lança
				var junta := _de + _r * minf(0.8, fim)
				traco(_de + lado * i * 0.22, junta, AMBAR, 0.18, 0.04)
			traco(_de + _r * minf(0.8, fim), _de + _r * fim, Color(1.0, 0.92, 0.7), 0.18, 0.12)
			aneis_de_pressao(_de, _r, 3.6, 0.55, AMBAR, 0.18)
			som("whoosh", _de, 0.9)
		if _aberto and not _pegou and t < _solta_em + 0.26:
			var a := o_mais_perto(no_corredor(_de, _r, 3.6, 1.1, 1.2), _de)
			if a != null:
				_pegou = true
				acertar(a, _forca, _de)
				empurrar(a, dir, 1.2)
				estouro(AlvosDeGolpe.centro(a), 0.4, 14, 3.5)
				som("impact", AlvosDeGolpe.centro(a), 0.8)
				impacto("M")
		if t >= _solta_em + 0.26:
			encerrar(0.38)


# ====================================================================================================== B
## Rokuogan: encosta os punhos (avança até 2,2 m), firma e descarrega UM impacto de 260 num volume curto colado, empurra 3 m.
class SeisReis extends AkumaGolpe:
	var _avancou := false
	var _firmou := false
	var _aberto := false
	var _pegou := false
	var _presa: Node3D

	func _montar() -> void:
		ocupado_ate = 1.20
		pose("akg_punhos", 1.20, 0.50)
		transformar(["RightArm", "LeftArm"], 1.2)
		firmar(0.18)
		for lado: float in [-0.22, 0.22]:                            # anéis de compressão nos punhos
			_anel(peito() + dir * 0.45 + dir.cross(Vector3.UP) * lado, 0.09, 0.45)

	func assistencia() -> Dictionary:
		return {"alcance": ALCANCE_MINIMO, "graus": 40.0, "correcao": 15.0}

	func _anel(pos: Vector3, raio: float, dur: float) -> void:
		var anel := TorusMesh.new()
		anel.inner_radius = raio
		anel.outer_radius = raio + 0.05
		var no := Node3D.new()
		add_child(no)
		no.top_level = true
		apontar(no, pos, dir)
		malha(no, anel, material_vivo(AR, 1.0, 0.75), Vector3.ZERO, Vector3(90, 0, 0))
		sumir_em(no, dur)

	func _passo(_dt: float) -> void:
		if not _aberto and interrompido():
			encerrar(0.2)
			return
		if not _avancou and t >= 0.18:
			_avancou = true
			_presa = alvo_assistido(ALCANCE_MINIMO, 40.0) if com_dano else null
			if _presa != null:
				aproximar(_presa, 2.2, 1.2, 0.20)
			traco(pes() + Vector3.UP * 0.15, pes() + Vector3.UP * 0.15 - dir * 0.8, AMBAR, 0.2, 0.12)
			som("whoosh", pes(), 0.6)
		if not _firmou and t >= 0.38:
			_firmou = true
			firmar(0.82)
		if t >= 0.50 and t < 0.66 and not _pegou:
			var de := peito()
			var r := rumo(de)
			if not _aberto:
				_aberto = true
				volume_corredor(de, r, 1.6, 1.6, 1.4, AR, 0.16)
			var a := o_mais_perto(no_corredor(de, r, 1.6, 1.6, 1.4), de)
			if a != null:
				_pegou = true
				acertar(a, 260.0, de)
				empurrar(a, dir, 3.0, 0.22)
				var junto := AlvosDeGolpe.centro(a) - dir * 0.35
				for i in 3:
					_anel(junto + dir * 0.12 * i, 0.22 + 0.15 * i, 0.10 + 0.04 * i)
				estouro(AlvosDeGolpe.centro(a), 0.6, 24, 5.0)
				som("impact", junto, 0.45)
				impacto("F")
		if t >= 0.66:
			encerrar(0.54)
