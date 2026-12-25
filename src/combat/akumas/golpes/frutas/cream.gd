extends RefCounted
## CREAM (Stand, lista 5 de 24/12/2026, pedido do dono: "Esfera de destruição"). Clique Talho; Z Mergulho no Vazio; X Rota do Vazio (a câmera guia);
## C Boca do Vazio (paralisa); V Espiral do Vazio; F Passo pelo Vazio. Dentro da esfera o dono some e nenhum golpe direto o alcança. Números PROVISÓRIOS.

static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"M1": return Talho.new()
		"Z": return Mergulho.new()
		"X": return Rota.new()
		"C": return Boca.new()
		"V": return Espiral.new()
		"F": return PassoVazio.new()
	return null


class Talho extends "res://src/combat/akumas/golpes/frutas/the_world.gd".Muda:
	pass


class Vazio extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	const VIOLETA := Color("9a5cff")
	const RUIDO := "res://assets/textures/terceiros/vefects_distorcao/T_VFX_Noises_Packed_01.tga"          # Vefects; fora do git
	var _dentro := false
	var _pede := 0.0

	func esfera(raio: float) -> MeshInstance3D:
		var forma := SphereMesh.new()
		forma.radius = raio
		forma.height = raio * 2.0
		forma.radial_segments = 24
		forma.rings = 12
		var mat := ShaderMaterial.new()
		mat.shader = load("res://src/combat/akumas/stands/vazio.gdshader")
		if ResourceLoader.exists(RUIDO):
			mat.set_shader_parameter("ruido", load(RUIDO))
		var m := AkumaGolpe.malha(self, forma, mat)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.top_level = true
		m.visible = false
		return m

	## O Stand engole o dono e a si mesmo.
	func sumir(sim: bool) -> void:
		if sim != _dentro:
			tocar(SOM_ARMA % ("vazio" if sim else "fenda"), peito(), -2.0, 1.0 if sim else 1.3)
		_dentro = sim
		if is_instance_valid(_guardiao):
			_guardiao.oculto = sim
		if is_instance_valid(dono):
			var humano: Node3D = dono.modelo_visual() if dono.has_method("modelo_visual") else null
			if humano != null:
				humano.visible = not sim
			if sim and com_dano:
				dono.set_meta("esquiva_de_golpe", self)
			elif not sim and dono.get_meta("esquiva_de_golpe", null) == self:
				dono.remove_meta("esquiva_de_golpe")

	## Chamado pelo `Player.take_damage` no servidor.
	func esquivar() -> bool:
		return _dentro

	func _exit_tree() -> void:
		if _dentro:
			sumir(false)
		atravessar(false)
		super()

	## Fita que começa três passos atrás: as tiras se sobrepõem e o rastro sai contínuo.
	func cauda(de: Vector3, ate: Vector3, largura: float, dura: float) -> void:
		rasto(de - (ate - de).limit_length(1.6) * 3.0, ate, largura, VIOLETA, dura)

	func riscos(centro: Vector3, raio: float, n := 2) -> void:
		for i in n:          # ar sugado para a esfera
			var v := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.4, 1), rng.randf_range(-1, 1)).normalized()
			traco(centro + v * (raio + 1.6), centro + v * raio, VIOLETA, 0.12, 0.05)


## Vira esfera e atravessa a linha, apagando o que estiver nela.
class Mergulho extends Vazio:
	const SAI := 0.28
	var _bola: MeshInstance3D
	var _antes := Vector3.ZERO
	var _dur := 0.0
	var _foi := false
	var _saiu := false

	func mirar_assistido() -> void:
		travar(float(g.alcance), 30.0)
		extra = {"longe": maxf(1.0, ate_a_parede(peito(), dir, float(g.alcance)) - 0.7)}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		corpo.posar("abre", 26.0)
		corpo.mandibula(0.8)
		firmar(SAI)
		_dur = float(extra.get("longe", g.alcance)) / float(g.velocidade)
		_bola = esfera(float(g.raio) * 0.75)
		ocupado_ate = SAI + _dur + 0.15

	func _passo(dt: float) -> void:
		_bola.global_position = peito()
		if t < SAI:
			levar(ao_lado(0.5, 0.0), -dir, dt, 30.0)
			_bola.visible = t > SAI * 0.4
			_bola.scale = Vector3.ONE * clampf(t / SAI, 0.05, 1.0)
			return
		if not _foi:
			_foi = true
			sumir(true)
			_antes = peito()
			atravessar(true, peito() + dir * float(g.alcance) * 0.5, float(g.alcance))
			mover(dir * float(g.velocidade), _dur)
		if not _saiu:
			sumir(true)
			var agora := peito() + dir * 0.8
			for a in alvos_na_linha(_antes, agora, float(g.raio)):
				if primeira_vez(a):
					acertar(a, float(g.dano), pes(), {"atordoar": 0.5})
			cauda(_antes, peito(), float(g.raio), 0.22)
			_antes = peito()
			riscos(peito(), float(g.raio))
			if t >= SAI + _dur:
				_saiu = true
				mover(Vector3.ZERO, 0.05)
				atravessar(false)
				sumir(false)
				_bola.visible = false
				Prontos.trevas(get_tree(), peito(), dir, 2.2)
				estouro(peito(), 0.9, 12)
				impacto("M")
				encerrar(0.2)


## Três segundos dentro da esfera, guiada pela câmera.
class Rota extends Vazio:
	const SAI := 0.3
	var _bola: MeshInstance3D
	var _prox := SAI
	var _antes := Vector3.ZERO
	var _saiu := false

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		corpo.posar("abre", 26.0)
		corpo.mandibula(0.8)
		firmar(SAI)
		_bola = esfera(float(g.raio) * 0.8)
		_antes = peito()
		ocupado_ate = SAI + float(g.dura)

	func _passo(dt: float) -> void:
		_bola.global_position = peito()
		if _saiu:
			return
		if t < SAI:
			levar(ao_lado(0.5, 0.0), -dir, dt, 30.0)
			_bola.visible = t > SAI * 0.4
			_bola.scale = Vector3.ONE * clampf(t / SAI, 0.05, 1.0)
			return
		if e_dono_local() and nativa != null and not com_dano:          # convidado: o servidor precisa da câmera dele o tempo todo
			_pede -= dt
			if _pede <= 0.0:
				_pede = 0.1
				nativa.controlador.pedir_mira_gura(nativa.controlador.olhar())
		sumir(true)
		if com_dano or e_dono_local():
			var m := mira_viva() * Vector3(1, 0, 1)
			if m.length_squared() > 0.01:
				var gira := dir.signed_angle_to(m.normalized(), Vector3.UP)
				dir = dir.rotated(Vector3.UP, clampf(gira, -float(g.vira) * dt, float(g.vira) * dt)).normalized()
		if t >= _prox:
			_prox += 0.1
			atravessar(false)
			atravessar(true, peito(), 8.0)
			mover(dir * float(g.velocidade), 0.16)
		for a in alvos_na_linha(_antes, peito(), float(g.raio)):
			if primeira_vez(a, "v", 0.3):
				acertar(a, float(g.pulso), pes(), {"atordoar": 0.35})
		if _antes.distance_to(peito()) > 0.5:
			cauda(_antes, peito(), float(g.raio) * 0.9, 0.3)
			_antes = peito()
			riscos(peito(), float(g.raio))
		if t >= SAI + float(g.dura):
			_saiu = true
			mover(Vector3.ZERO, 0.05)
			atravessar(false)
			sumir(false)
			_bola.visible = false
			for a in alvos_perto(peito(), float(g.raio) + 1.6):
				acertar(a, float(g.dano), pes(), {"atirar": [7.0, 4.0], "de_atirar": pes()})
			Prontos.trevas(get_tree(), peito(), dir, 3.0)
			estouro(peito(), 1.2, 16)
			onda(pes(), float(g.raio) + 1.6, 0.35)
			impacto("F")
			encerrar(0.25)


## A boca se abre, prende quem está na frente e fecha.
class Boca extends Vazio:
	const ABRE := 0.25
	const MORDE := 1.15
	var _bola: MeshInstance3D
	var _prox := ABRE
	var _mordeu := false

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		pose("akg_asa", MORDE, ABRE)
		firmar(MORDE + 0.1)
		corpo.posar("inala", 18.0)
		corpo.mandibula(1.0)
		_bola = esfera(0.55)
		tocar(SOM_ARMA % "vazio", peito(), 0.0, 0.8)
		ocupado_ate = MORDE + 0.2

	func _na_boca(a: Node3D) -> bool:
		return AkumaGolpe.no_cone(AlvosDeGolpe.centro(a), pes(), dir, float(g.alcance), float(g.cone), 4.0)

	func _passo(dt: float) -> void:
		levar(ao_lado(1.0, 0.0), dir, dt, 28.0)
		var boca := corpo.global_position + Vector3.UP * 2.05 + dir * 0.5
		_bola.global_position = boca
		_bola.visible = t >= ABRE * 0.5 and not _mordeu
		_bola.scale = Vector3.ONE * lerpf(0.1, 1.3, clampf(t / MORDE, 0.0, 1.0))
		if t >= _prox and t < MORDE - 0.05:
			_prox += 0.1
			for a in em_volta(pes() + dir * float(g.alcance) * 0.5, float(g.alcance)):
				if _na_boca(a) and visivel(peito(), a):
					if primeira_vez(a, "presa"):
						parar(a, float(g.prende))
					var v := (pes() + dir * 2.4 - a.global_position) * Vector3(1, 0, 1)
					if v.length() > 0.4:
						empurrar(a, v.normalized(), minf(v.length(), float(g.puxa) * 0.1), 0.1)
			for i in 3:
				var longe := peito() + dir.rotated(Vector3.UP, deg_to_rad(rng.randf_range(-0.5, 0.5) * float(g.cone))) * rng.randf_range(3.0, float(g.alcance))
				traco(longe, longe.lerp(boca, 0.45), VIOLETA, 0.14, 0.06)
		if t >= MORDE and not _mordeu:
			_mordeu = true
			corpo.mandibula(0.0)
			corpo.posar("esmaga", 60.0)
			for a in alvos_no_cone(pes(), dir, 5.0, 110.0, 4.0):
				acertar(a, float(g.dano), pes(), {"atirar": [8.0, 4.0], "de_atirar": pes()})
			var onde := peito() + dir * 2.2
			batida(onde, true)
			tocar(SOM_ARMA % "fenda", onde, 2.0, 0.85)
			tremor(0.4, 0.3)
			impacto("F")
		if t >= MORDE + 0.35:
			encerrar(0.05)


## Some no lugar; a esfera varre a área de fora para dentro e se fecha no centro.
class Espiral extends Vazio:
	const SAI := 0.35
	const VOLTAS := 3.5
	var _bola: MeshInstance3D
	var _centro := Vector3.ZERO
	var _antes := Vector3.ZERO
	var _piso := 0.0
	var _fim := false

	func mirar_assistido() -> void:
		extra = {"centro": chao(chao_mirado(float(g.alcance)) + Vector3.UP)}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		_centro = extra.get("centro", pes())
		corpo.posar("abre", 26.0)
		corpo.mandibula(0.8)
		firmar(SAI + float(g.dura) + 0.2)
		_bola = esfera(1.7)
		_antes = _lugar(0.0)
		_piso = _centro.y
		onda(_centro + Vector3.UP * 0.1, float(g.raio), 0.6)
		ocupado_ate = SAI + float(g.dura) + 0.2

	func _lugar(q: float) -> Vector3:
		var a := TAU * VOLTAS * q + float(semente % 628) * 0.01
		return _centro + Vector3(cos(a), 0.0, sin(a)) * float(g.raio) * (1.0 - q) + Vector3.UP * 1.2

	func _passo(dt: float) -> void:
		if _fim:
			return
		if t < SAI:
			levar(ao_lado(0.5, 0.0), -dir, dt, 30.0)
			return
		sumir(true)
		var q := clampf((t - SAI) / float(g.dura), 0.0, 1.0)
		var onde := _lugar(q)
		_piso = lerpf(_piso, chao(Vector3(onde.x, _centro.y, onde.z)).y, 1.0 - exp(-14.0 * dt))
		onde.y = _piso + 1.2
		_bola.visible = true
		_bola.global_position = onde
		for a in alvos_na_linha(_antes, onde, float(g.passa)):
			if primeira_vez(a, "volta", 0.35):
				acertar(a, float(g.pulso), Vector3.ZERO, {"atordoar": 0.4})
		if _antes.distance_to(onde) > 0.9 or q >= 1.0:
			cauda(_antes, onde, 1.5, 0.35)
			_antes = onde
			riscos(onde, 1.7, 1)
		if q >= 1.0:
			_fim = true
			_bola.visible = false
			for a in alvos_perto(_centro + Vector3.UP, float(g.centro)):
				acertar(a, float(g.dano), _centro, {"atirar": [6.0, 7.0], "de_atirar": _centro})
			Prontos.trevas(get_tree(), _centro + Vector3.UP, Vector3.UP, 5.0)
			Prontos.poeira(get_tree(), _centro, float(g.centro) + 2.0)
			estouro(_centro + Vector3.UP, 2.6, 30, 14.0)
			onda(_centro + Vector3.UP * 0.1, float(g.centro) + 1.0, 0.5)
			tocar(SOM_ARMA % "fenda", _centro, 4.0, 0.7)
			tremor(0.6, 0.45)
			impacto("F")
			sumir(false)
			encerrar(0.4)


## Entra no vazio aqui e sai ali.
class PassoVazio extends Vazio:
	const ENTRA := 0.12
	const SAI := 0.42
	var _foi := false
	var _saiu := false

	func mirar_assistido() -> void:
		var destino := pes() + dir * maxf(0.0, ate_a_parede(peito(), dir, float(g.alcance)) - 0.7)
		destino.y = chao(destino + Vector3.UP).y
		extra = {"destino": destino}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		tomar_stand()
		firmar(SAI)
		estouro(peito(), 0.8, 20)
		ocupado_ate = SAI

	func _passo(_dt: float) -> void:
		if t >= ENTRA and not _saiu:
			sumir(true)
		if t >= SAI - 0.12 and not _foi:
			_foi = true
			var para: Vector3 = extra.get("destino", pes())
			teleportar(para + (dono.global_position - pes()))
			onda(para + Vector3.UP * 0.1, 1.8, 0.3)
		if t >= SAI and not _saiu:
			_saiu = true
			sumir(false)
			estouro(peito(), 0.8, 20)
			encerrar(0.1)
