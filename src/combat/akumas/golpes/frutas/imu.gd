extends RefCounted
## IMU — só a Flecha do Demônio (docs/PLANO_MECANICAS_FRUTAS_CODEX.md §4): um apêndice escuro que SAI DO CORPO, estende e retrai.


static func novo(tecla: String) -> AkumaGolpe:
	return FlechaDoDemonio.new() if tecla == "Z" else null


## Segurar 0,35–1 s carrega alcance (6–12 m) e dano (140–220). Extensão 0,20 s + retração 0,25 s; fere só na ida, até 2 alvos.
class FlechaDoDemonio extends AkumaGolpe:
	const CARGA_MIN := 0.35
	const CARGA_MAX := 1.0

	var _solta_em := -1.0
	var _alcance := 6.0
	var _forca := 140.0
	var _fim := 6.0                    # alcance depois da parede
	var _rumo := Vector3.FORWARD
	var _antes := 0.0
	var _cortados := 0
	var _haste: MeshInstance3D
	var _ponta: Node3D
	var _previa: MeshInstance3D

	func _montar() -> void:
		pose("akg_vetor", 1.7, 1.1)

	func soltar() -> void:
		if _solta_em < 0.0:
			_solta_em = maxf(t, CARGA_MIN)

	func _raiz() -> Vector3:
		return pes() + Vector3.UP * 1.35 + _rumo * 0.3

	func _passo(_dt: float) -> void:
		if _haste == null:
			_rumo = rumo(pes() + Vector3.UP * 1.35)
			if absf(_rumo.y) < 0.3:                  # ataque de corredor: inclinação leve da câmera não enterra a ponta no chão
				_rumo = Vector3(_rumo.x, 0.0, _rumo.z).normalized()
			var k := clampf((t - CARGA_MIN) / (CARGA_MAX - CARGA_MIN), 0.0, 1.0)
			if e_dono_local() and _solta_em < 0.0:
				_prever(lerpf(6.0, 12.0, k))
			if _solta_em < 0.0 or t < _solta_em:
				return
			_estender()
		var idade := t - _solta_em
		var comprimento := 0.0
		if idade <= 0.20:
			comprimento = _fim * idade / 0.20
			_ferir(comprimento)
		elif idade <= 0.45:
			if _antes < _fim:                       # o último pedaço da ida
				_ferir(_fim)
			comprimento = _fim * (1.0 - (idade - 0.20) / 0.25)
		_desenhar(maxf(comprimento, 0.05))
		if idade > 0.45:
			_haste.visible = false
			_ponta.visible = false
			encerrar(0.3)

	func _estender() -> void:
		var k := clampf((_solta_em - CARGA_MIN) / (CARGA_MAX - 0.05 - CARGA_MIN), 0.0, 1.0)
		_alcance = lerpf(6.0, 12.0, k)
		_forca = lerpf(140.0, 220.0, k)
		_solta_em = t
		ocupado_ate = t + 0.90
		firmar(0.45)
		var de := _raiz()
		var hit := bate_parede(de, de + _rumo * _alcance)
		_fim = de.distance_to(hit.position) if not hit.is_empty() else _alcance
		if _previa != null:
			_previa.queue_free()
			_previa = null
		_haste = MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = Vector3(0.18, 0.18, 1.0)
		_haste.mesh = caixa
		_haste.material_override = material_vivo(c2, 1.0)
		add_child(_haste)
		for x: float in [-1.0, 1.0]:                          # filetes carmim acompanhando a extensão; a haste segue preta
			var filete := BoxMesh.new()
			filete.size = Vector3(0.04, 0.04, 1.0)
			malha(_haste, filete, material_vivo(Color(0.85, 0.08, 0.16), 1.4, 0.95), Vector3(0.11 * x, 0.11, 0))
		_haste.top_level = true
		_ponta = peca("imu_ponta", de, _rumo)
		som("whoosh", de, 0.6)

	func _ferir(ate_m: float) -> void:
		var de := _raiz()
		for a in alvos_na_linha(de + _rumo * _antes, de + _rumo * ate_m, 0.30 + 0.35):
			if _cortados < 2 and primeira_vez(a):
				_cortados += 1
				acertar(a, _forca, de, {"lento": [0.25, 0.6], "atordoar": 0.1})
				som("impact", AlvosDeGolpe.centro(a), 1.4)
				estouro(AlvosDeGolpe.centro(a), 0.35, 14, 4.0)
				impacto("M")
		_antes = ate_m

	func _desenhar(comprimento: float) -> void:
		var de := _raiz()
		apontar(_haste, de + _rumo * comprimento * 0.5, _rumo)
		_haste.scale = Vector3(1.0, 1.0, comprimento)
		apontar(_ponta, de + _rumo * maxf(comprimento - 0.8, 0.0), _rumo)

	func _prever(comprimento: float) -> void:
		if _previa == null:
			_previa = MeshInstance3D.new()
			var caixa := BoxMesh.new()
			caixa.size = Vector3(0.12, 0.01, 1.0)
			_previa.mesh = caixa
			_previa.material_override = material_vivo(c1, 1.0, 0.5)
			add_child(_previa)
			_previa.top_level = true
		var plano := Vector3(_rumo.x, 0.0, _rumo.z).normalized()
		apontar(_previa, pes() + Vector3.UP * 0.05 + plano * comprimento * 0.5, plano)
		_previa.scale = Vector3(1.0, 1.0, comprimento)
