extends RefCounted
## IMU (23/12/2026, pedido do dono: "poderes rápidos e com perseguição, preferencialmente a longa distância"). Kit em docs/frutas/IMU.md.
## Z Flecha do Demônio (apêndice que sai do corpo), X Setas do Abismo, C Círculo do Abismo, V Julgamento dos Céus, F Domi Reversi.
## Todos os peers escolhem o alvo pela mesma geometria; dano e controle só no servidor.


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return FlechaDoDemonio.new()
		"X": return SetasDoAbismo.new()
		"C": return CirculoDoAbismo.new()
		"V": return JulgamentoDosCeus.new()
		"F": return DomiReversi.new()
	return null


## Toque: 14 m. Segurar até 1 s: 26 m e mais dano (140–220). Extensão 0,20 s + retração 0,25 s; fere só na ida, até 2 alvos.
class FlechaDoDemonio extends GolpeDePacote:
	const CARGA_MIN := 0.15
	const PERTO := 14.0
	const LONGE := 26.0
	const CARGA_MAX := 1.0

	var _solta_em := -1.0
	var _alcance := PERTO
	var _forca := 140.0
	var _fim := PERTO                    # alcance depois da parede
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
				_prever(lerpf(PERTO, LONGE, k))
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
		_alcance = lerpf(PERTO, LONGE, k)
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


## X · Setas do Abismo: cinco pontas saem das costas uma a uma, abrem em leque e PERSEGUEM (curva de até 9 rad/s). Cada uma fere uma vez.
class SetasDoAbismo extends GolpeDePacote:
	const N := 5
	const ENTRE := 0.07
	var _saiu := 0

	func _montar() -> void:
		pose("akg_rajada", 0.7, 0.12)
		ocupado_ate = 0.45

	func _passo(_dt: float) -> void:
		while _saiu < N and t >= 0.12 + _saiu * ENTRE:
			_atirar(_saiu)
			_saiu += 1
		for p in _tiros:
			traco(p.pos, p.pos - (p.vel as Vector3) * 0.045, c1, 0.22, 0.09)
		if _saiu >= N and not canal_preso and tiros_no_ar() == 0:
			encerrar(0.3)

	func _atirar(i: int) -> void:
		var lado := dir.cross(Vector3.UP).normalized()
		var k := float(i) - (N - 1) * 0.5
		var de := peito() + lado * k * 0.45 + Vector3.UP * (0.9 - absf(k) * 0.18) - dir * 0.3
		var v := (rumo(de) + lado * k * 0.22 + Vector3.UP * 0.12).normalized()
		var ponta := Node3D.new()
		AkumaVisual.modelo(ponta, "imu_ponta", 1.0)
		atirar_projetil(de, {"vel": v * float(g.velocidade), "vida": float(g.alcance) / float(g.velocidade) + 0.25, "raio": 0.45, "guiado": 9.0,
			"dano": float(g.dano), "extra": {"atordoar": 0.15}, "visual": ponta})
		som("whoosh", de, 1.1 + 0.08 * i)

	func _canal_voltou(seg: float) -> void:
		super(seg)
		_saiu = 0


## C · Círculo do Abismo: o círculo abre sob o alvo e o SEGUE por 0,55 s; aí trava, e lanças negras sobem dele. Prende quem pegar (chefe só apanha).
class CirculoDoAbismo extends GolpeDePacote:
	const SEGUE := 0.55
	const SOBE := 0.75
	var _alvo: Node3D
	var _onde := Vector3.ZERO
	var _anel: MeshInstance3D
	var _dentro: MeshInstance3D
	var _subiu := false

	func recusa() -> bool:
		return chao_mirado(float(g.alcance)) == Vector3.ZERO

	func _montar() -> void:
		pose("akg_dedo", 0.8, 0.2)
		ocupado_ate = 0.4
		_onde = chao_mirado(float(g.alcance))
		_alvo = _mais_perto(_onde + Vector3.UP, 3.0)
		_anel = anel(_onde, float(g.raio), c1)
		_dentro = anel(_onde, float(g.raio) * 0.62, c1, 0.05)
		som("charge", _onde, 0.55)

	func _passo(dt: float) -> void:
		if t < SEGUE and is_instance_valid(_alvo):
			var p := chao(_alvo.global_position)
			_onde = _onde.move_toward(p, float(g.velocidade) * dt)
		var alto := _onde + Vector3.UP * 0.08
		if _anel != null:
			var q := minf(1.0, t / 0.2)
			_anel.global_transform = Transform3D(Basis(Vector3.UP, t * 3.0) * Basis.from_scale(Vector3(q, 1, q)), alto)
			_dentro.global_transform = Transform3D(Basis(Vector3.UP, -t * 5.0) * Basis.from_scale(Vector3(q, 1, q)), alto)
		if not _subiu and t >= SOBE:
			_erguer()
		if t >= SOBE + 0.7:
			encerrar(0.1)

	func _erguer() -> void:
		_subiu = true
		for i in 9:
			var ang := i * TAU / 8.0
			var fora := Vector3.ZERO if i == 8 else Vector3(cos(ang), 0, sin(ang)) * float(g.raio) * 0.7
			var alto := 4.2 if i == 8 else rng.randf_range(2.2, 3.2)
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 0.34
			cone.height = alto
			cone.radial_segments = 4
			var m := malha(self, cone, material_vivo(c2, 0.4))
			malha(m, cone, material_vivo(c1, 1.6, 0.4)).scale = Vector3(1.25, 1.02, 1.25)
			m.top_level = true
			m.global_position = _onde + fora + Vector3.DOWN * alto * 0.5
			var tw := m.create_tween()
			tw.tween_property(m, "global_position:y", _onde.y + alto * 0.5, 0.09)
			tw.tween_interval(0.38)
			tw.tween_property(m, "scale", Vector3(0.01, 1, 0.01), 0.16)
			tw.tween_callback(m.queue_free)
		for a in alvos_perto(_onde + Vector3.UP, float(g.raio)):
			acertar(a, float(g.dano), _onde)
			prender(a, float(g.prender))
		estouro(_onde + Vector3.UP * 0.5, float(g.raio) * 0.7, 40, 7.0)
		som("impact", _onde, 0.6)
		tremor(0.18, 0.3)


## V · Julgamento dos Céus: a luz que apagou Lulusia. Um facho cai do céu e PERSEGUE o alvo por 2,4 s ferindo oito vezes por segundo; no fim, explode.
class JulgamentoDosCeus extends GolpeDePacote:
	const AVISO := 0.7
	const ALTO := 60.0
	const TIQUE := 0.125
	var _onde := Vector3.ZERO
	var _marca: MeshInstance3D
	var _facho: MeshInstance3D
	var _miolo: MeshInstance3D
	var _tiques := 0
	var _acabou := false

	func recusa() -> bool:
		return chao_mirado(float(g.alcance)) == Vector3.ZERO

	func _montar() -> void:
		pose("akg_dedo", 1.2, 0.35)
		ocupado_ate = 0.8
		firmar(0.8)
		_onde = chao_mirado(float(g.alcance))
		_marca = anel(_onde, float(g.raio), c1, 0.14)
		som("charge", _onde, 0.4)

	func _coluna(raio: float, mat: Material) -> MeshInstance3D:
		var forma := CylinderMesh.new()
		forma.top_radius = raio
		forma.bottom_radius = raio
		forma.height = ALTO
		forma.radial_segments = 16
		var m := malha(self, forma, mat)
		m.top_level = true
		return m

	func _passo(dt: float) -> void:
		if _acabou:
			return
		var alvo_ := _mais_perto(_onde + Vector3.UP, float(g.busca))
		if alvo_ != null:
			var quer := alvo_.global_position
			var novo := _onde.move_toward(Vector3(quer.x, _onde.y, quer.z), float(g.velocidade) * dt * (2.0 if t < AVISO else 1.0))
			_onde = chao(novo)
		var q := minf(1.0, t / AVISO)
		_marca.global_transform = Transform3D(Basis(Vector3.UP, t * 2.5) * Basis.from_scale(Vector3(1.6 - 0.6 * q, 1, 1.6 - 0.6 * q)), _onde + Vector3.UP * 0.1)
		if t < AVISO:
			return
		if _facho == null:
			_facho = _coluna(float(g.raio) * 0.8, material_vivo(c1, 1.6, 0.45))
			_miolo = _coluna(float(g.raio) * 0.42, material_vivo(Color(1.0, 0.93, 0.9), 2.4, 0.9))
			som("impact", _onde, 0.45)
			tremor(0.2, 0.5)
		var pulsa := 1.0 + 0.1 * sin(t * 42.0)
		_facho.global_transform = Transform3D(Basis.from_scale(Vector3(pulsa, 1, pulsa)), _onde + Vector3.UP * ALTO * 0.5)
		_miolo.global_transform = Transform3D(Basis.from_scale(Vector3(2.0 - pulsa, 1, 2.0 - pulsa)), _onde + Vector3.UP * ALTO * 0.5)
		while _tiques < int(float(g.dura) / TIQUE) and t >= AVISO + _tiques * TIQUE:
			_tiques += 1
			for a in alvos_perto(_onde + Vector3.UP, float(g.raio)):
				acertar(a, float(g.dano), _onde, {"atordoar": 0.25})
			if _tiques % 4 == 0:
				onda(_onde, float(g.raio) * 1.3, 0.35)
				tremor(0.08, 0.2)
		if t >= AVISO + float(g.dura):
			_acabou = true
			for a in alvos_perto(_onde + Vector3.UP, float(g.raio) * 1.7):
				acertar(a, float(g.final), _onde)
				empurrar(a, (a.global_position - _onde) * Vector3(1, 0, 1) + dir * 0.1, 5.0, 0.25)
			estouro(_onde + Vector3.UP, float(g.raio), 70, 11.0)
			onda(_onde, float(g.raio) * 2.0, 0.5)
			som("impact", _onde, 0.35)
			tremor(0.4, 0.6)
			for m in [_facho, _miolo, _marca]:
				var tw: Tween = m.create_tween()
				tw.tween_property(m, "scale", Vector3(0.01, 1, 0.01), 0.22)
				tw.tween_callback(m.queue_free)
			encerrar(0.7)


## F · Domi Reversi: três sombras rasantes caçam até três inimigos e entram neles: o possuído para, treme e perde vida por 2,5 s (chefe: só lento e o dano).
class DomiReversi extends GolpeDePacote:
	const N := 3
	var _possuidos: Array[Dictionary] = []
	var _presas: Array[Dictionary] = []          # {tiro, alvo}: cada sombra tem a SUA vítima
	var _saiu := false

	func _montar() -> void:
		pose("akg_margarida", 0.7, 0.2)
		ocupado_ate = 0.45

	## Até três inimigos diante do dono, do mais perto do centro da mira ao mais longe.
	func _vitimas() -> Array[Node3D]:
		var lista: Array[Node3D] = []
		for a in AkumaAcerto.alvos(get_tree(), dono):
			var rel := AlvosDeGolpe.centro(a) - peito()
			if rel.length() <= float(g.alcance) and rel.normalized().dot(mira.normalized()) > 0.5 and visivel(peito(), a):
				lista.append(a)
		lista.sort_custom(func(a: Node3D, b: Node3D) -> bool: return _fora(a) < _fora(b))
		return lista.slice(0, N)

	func _fora(a: Node3D) -> float:
		return (AlvosDeGolpe.centro(a) - peito()).cross(mira.normalized()).length()

	func _passo(dt: float) -> void:
		if not _saiu and t >= 0.2:
			_saiu = true
			var quem := _vitimas()
			for i in N:
				_soltar_sombra(i, quem[i % quem.size()] if not quem.is_empty() else null)
			som("whoosh", peito(), 0.5)
		for d in _presas:
			if is_instance_valid(d.alvo):
				var v: Vector3 = d.tiro.vel
				var quer: Vector3 = (AlvosDeGolpe.centro(d.alvo) - (d.tiro.pos as Vector3)).normalized()
				var ang := v.angle_to(quer)
				if ang > 0.001:
					d.tiro.vel = v.normalized().slerp(quer, minf(1.0, 8.0 * dt / ang)) * v.length()
		for p in _tiros:
			traco(p.pos, p.pos - (p.vel as Vector3) * 0.07, c2, 0.3, 0.3)
		for d in _possuidos:
			while d.levou < 5 and t >= float(d.desde) + 0.5 * (d.levou + 1):
				d.levou += 1
				if is_instance_valid(d.a):
					acertar(d.a, float(g.dreno))
					estouro(AlvosDeGolpe.centro(d.a), 0.6, 12, 3.0)
		if _saiu and tiros_no_ar() == 0 and _possuidos.all(func(d: Dictionary) -> bool: return d.levou >= 5 or not is_instance_valid(d.a)):
			encerrar(0.3)

	func _soltar_sombra(i: int, alvo_: Node3D) -> void:
		var v := (rumo(peito()).rotated(Vector3.UP, (i - 1) * 0.32)).normalized()
		var bola := SphereMesh.new()
		bola.radius = 0.34
		bola.height = 0.68
		bola.radial_segments = 8
		bola.rings = 4
		var no := Node3D.new()
		malha(no, bola, material_vivo(c2, 0.3))
		malha(no, bola, material_vivo(c1, 1.8, 0.35)).scale = Vector3.ONE * 1.35
		var tiro := atirar_projetil(peito() + v * 0.6, {"vel": v * float(g.velocidade), "vida": float(g.alcance) / float(g.velocidade) + 0.4, "raio": 0.6,
			"dano": float(g.dano), "visual": no, "ao_bater": _possuir})
		_presas.append({"tiro": tiro, "alvo": alvo_})

	func _possuir(_onde: Vector3, a: Node3D) -> void:
		if a == null or not primeira_vez(a, "possuido"):
			return
		_possuidos.append({"a": a, "desde": t, "levou": 0})
		if imune_a_prisao(a):
			if com_dano:
				AkumaAcerto.lentidao(a, 0.5, float(g.prender))
		else:
			prender(a, float(g.prender))
		var halo := anel(a.global_position + Vector3.UP * 0.1, 0.8, c1)
		var tw := halo.create_tween()
		tw.tween_property(halo, "global_position:y", a.global_position.y + 1.9, float(g.prender))
		tw.tween_callback(halo.queue_free)
		som("charge", a.global_position, 0.7)
