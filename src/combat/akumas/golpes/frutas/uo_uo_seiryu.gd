extends RefCounted
## UO UO SEIRYU (Kaido) — kanabo, pressão e respiração de dragão (plano §7). Seis técnicas.

const VIOLETA := Color(0.42, 0.20, 0.62)
const PRETO := Color(0.08, 0.04, 0.10)
const VENTO := Color(0.72, 0.89, 1.0)


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return Bagua.new()
		"X": return FlechaVajra.new()
		"C": return Vendaval.new()
		"V": return SoproDestruidor.new()
		"B": return Ragnaraku.new()
		"N": return SoberaniaIkoku.new()
	return null


class Pecas:
	## O porrete na mão: `rumo` é para onde a cabeça dele aponta agora.
	static func kanabo(golpe: AkumaGolpe, dur: float) -> Node3D:
		# A arma equipada acompanha o rig; evita criar um segundo kanabo solto.
		if is_instance_valid(golpe.nativa) and is_instance_valid(golpe.nativa.kanabo_seiryu) and golpe.nativa.kanabo_seiryu.disponivel():
			return golpe.nativa.kanabo_seiryu.arma
		return golpe.peca("kanabo", golpe.pes() + Vector3.UP * 1.2, -golpe.dir, dur)

	static func apontar(golpe: AkumaGolpe, no: Node3D, pos: Vector3, rumo: Vector3) -> void:
		if not is_instance_valid(no):
			return
		# O kanabo do jogador se move sozinho pela tabela `SeiryuManobra`; só a peça solta (sem rig) é apontada aqui.
		if not _do_jogador(golpe, no):
			AkumaGolpe.apontar(no, pos, rumo)

	static func _do_jogador(golpe: AkumaGolpe, no: Node3D) -> bool:
		return is_instance_valid(golpe.nativa) and is_instance_valid(golpe.nativa.kanabo_seiryu) and golpe.nativa.kanabo_seiryu.arma == no

	## Diz ao kanabo do jogador para onde é a frente deste golpe (a maça segue a tabela da manobra a partir dela).
	static func frente(golpe: AkumaGolpe) -> void:
		if is_instance_valid(golpe.nativa) and is_instance_valid(golpe.nativa.kanabo_seiryu):
			golpe.nativa.kanabo_seiryu.apontar_frente(golpe.dir)

	## Gira o kanabo no plano horizontal, de `de_graus` a `ate_graus` em torno da frente (0 = apontando para a frente).
	static func girar(golpe: AkumaGolpe, no: Variant, de_graus: float, ate_graus: float, k: float) -> void:
		if not is_instance_valid(no):
			return
		var r := golpe.dir.rotated(Vector3.UP, deg_to_rad(lerpf(de_graus, ate_graus, clampf(k, 0.0, 1.0))))
		apontar(golpe, no, golpe.pes() + Vector3.UP * 1.25 + r * 0.35, r)


# ====================================================================================================== Z
## Raimei Hakke: avança até 3 m varrendo o kanabo num arco de 100° (2,2 m). 155, até 3 alvos, empurra 2 m.
class Bagua extends AkumaGolpe:
	var _kanabo: Node3D
	var _avancou := false
	var _cortados := 0

	func _montar() -> void:
		ocupado_ate = 0.91
		pose("akg_seiryu_z", 0.91, 0.467)
		_kanabo = Pecas.kanabo(self, 0.91)
		Pecas.frente(self)

	func _passo(_dt: float) -> void:
		Pecas.girar(self, _kanabo, 130.0, -70.0, (t - 0.28) / 0.18)      # só a peça solta; a do jogador segue a manobra
		if t < 0.28:
			return
		if not _avancou:
			_avancou = true
			mover(dir * (3.0 / 0.18), 0.18)
			arco(pes() + Vector3.UP * 1.2 + dir * 1.5, dir, 2.0, 100.0, VIOLETA, 0.25, 0.18)
			som("whoosh", pes(), 0.6)
		if t <= 0.46:
			var de := pes() + Vector3.UP * 0.9
			for a in alvos_no_cone(de, dir, 2.2 + 0.35, 100.0, 1.0):
				if _cortados < 3 and visivel(de, a) and primeira_vez(a):
					_cortados += 1
					acertar(a, 155.0, de)
					empurrar(a, dir, 2.0)
					estouro(AlvosDeGolpe.centro(a), 0.4, 14, 5.0)
					risco(AlvosDeGolpe.centro(a) + Vector3(-0.5, 0.6, 0), AlvosDeGolpe.centro(a) + Vector3(0.5, -0.6, 0), PRETO, 0.2, 0.09, 1.0)
					som("impact", AlvosDeGolpe.centro(a), 0.7)
					impacto("M")
		else:
			encerrar(0.4)


# ====================================================================================================== X
## Kongō Kabura: o kanabo lança uma onda de choque estreita, 24 m/s por 18 m; atravessa até 3 (135), a parede encerra.
class FlechaVajra extends AkumaGolpe:
	var _onda_no: Node3D
	var _kanabo: Node3D
	var _inicio := Vector3.ZERO
	var _andado := 0.0
	var _cortados := 0

	func _montar() -> void:
		ocupado_ate = 0.82
		pose("akg_seiryu_x", 0.9, 0.42)
		_kanabo = Pecas.kanabo(self, 0.9)
		Pecas.frente(self)
		firmar(0.60)

	func _passo(dt: float) -> void:
		Pecas.girar(self, _kanabo, 120.0, 0.0, t / 0.42)
		if t < 0.42:
			return
		if _onda_no == null:
			_inicio = peito() + dir * 1.2
			_onda_no = Node3D.new()
			add_child(_onda_no)
			_onda_no.top_level = true
			apontar(_onda_no, _inicio, dir)
			for i in 3:
				var anel := TorusMesh.new()
				anel.inner_radius = 0.5 - i * 0.13
				anel.outer_radius = anel.inner_radius + 0.14
				malha(_onda_no, anel, material_vivo(Color.WHITE if i == 0 else VIOLETA, 1.2, 0.85), Vector3(0, 0, i * 0.55), Vector3(90, 0, 0))
			som("cannon", _inicio, 1.3)
		var passo := minf(24.0 * dt, 18.0 - _andado)
		var bateu := not bate_parede(_inicio + dir * _andado, _inicio + dir * (_andado + passo)).is_empty()
		if not bateu:
			for a in na_frente(_inicio - dir * 0.8, dir, _andado, _andado + passo + 1.5, 0.65 + 0.35, 0.65 + 0.6):
				if _cortados < 3 and primeira_vez(a):
					_cortados += 1
					acertar(a, 135.0, _inicio)
					empurrar(a, dir, 1.5)
					estouro(AlvosDeGolpe.centro(a), 0.5, 16, 5.0)
					if _cortados == 1:
						impacto("M")
			_andado += passo
			_onda_no.global_position = _inicio + dir * _andado
		if bateu or _andado >= 18.0 or _cortados >= 3:
			_onda_no.visible = false
			encerrar(0.3)


# ====================================================================================================== C
## Kaifū: o dragão sopra cinco lâminas de vento em leque (−24° … +24°), uma a cada 0,1 s; 55 cada, no máximo 3 por alvo.
class Vendaval extends AkumaGolpe:
	const ANGULOS := [-24.0, -12.0, 0.0, 12.0, 24.0]
	var _laminas: Array = []
	var _soltas := 0
	var _levou := {}

	func _montar() -> void:
		ocupado_ate = 1.35
		pose("akg_seiryu_c", 1.35, 0.50)
		firmar(1.35)
		transformar(["Head", "Body"], 1.45)
		som("whoosh", pes(), 0.5)

	func _passo(dt: float) -> void:
		while _soltas < 5 and t >= 0.50 + 0.10 * _soltas:
			var r := dir.rotated(Vector3.UP, deg_to_rad(ANGULOS[_soltas]))
			var de := pes() + Vector3.UP * 1.1 + r * 1.2
			var no := Node3D.new()
			add_child(no)
			no.top_level = true
			apontar(no, de, r)
			for i in range(-3, 4):
				var caixa := BoxMesh.new()
				caixa.size = Vector3(0.28, 0.07, 0.16 - absf(i) * 0.035)
				malha(no, caixa, material_vivo(VENTO if absi(i) < 3 else Color.WHITE, 1.2, 0.9), Vector3(i * 0.27, 0, i * i * 0.06), Vector3(0, -i * 12.0, 0))
			_laminas.append({"de": de, "dir": r, "andado": 0.0, "no": no, "i": _soltas})
			som("snap", de, 0.8 + _soltas * 0.1)
			if _soltas == 0:
				impacto("L")
			_soltas += 1
		for j in range(_laminas.size() - 1, -1, -1):
			var l: Dictionary = _laminas[j]
			var passo := minf(18.0 * dt, 16.0 - float(l.andado))
			var fim: bool = not bate_parede(l.de + l.dir * l.andado, l.de + l.dir * (l.andado + passo)).is_empty()
			if not fim:
				var quem := na_frente(l.de, l.dir, l.andado, l.andado + passo, 0.9 + 0.3, 0.125 + 0.7)
				if not quem.is_empty():
					var a: Node3D = quem[0]
					var id := a.get_instance_id()
					if int(_levou.get(id, 0)) < 3:
						_levou[id] = int(_levou.get(id, 0)) + 1
						acertar(a, 55.0, l.de, {"atordoar": 0.0})
						estouro(AlvosDeGolpe.centro(a), 0.25, 8, 3.0)
					fim = true
				l.andado += passo
				(l.no as Node3D).global_position = l.de + l.dir * l.andado
			if fim or l.andado >= 16.0:
				(l.no as Node3D).queue_free()
				_laminas.remove_at(j)
		if _soltas >= 5 and _laminas.is_empty():
			encerrar(0.3)


# ====================================================================================================== V
## Bolo Breath: P 0,7, depois até 6 tiques de 35 num feixe de 20 m que a parede corta; a mira gira no máximo 15°/s. Soltar interrompe.
class SoproDestruidor extends AkumaGolpe:
	const PREPARO := 0.70
	var _tiques := 0
	var _solto_em := -1.0
	var _rumo := Vector3.ZERO
	var _nucleo: MeshInstance3D
	var _aneis: Array = []
	var _casca: MeshInstance3D

	func _montar() -> void:
		ocupado_ate = 2.5
		pose("akg_seiryu_v", 2.5, PREPARO)
		transformar(["Head", "Body"])
		som("whoosh", pes(), 0.35)

	func soltar() -> void:
		if _solto_em < 0.0:
			_solto_em = t

	func _boca() -> Vector3:
		return pes() + Vector3.UP * 1.5 + dir * 0.6

	func _passo(dt: float) -> void:
		var quer := rumo(_boca())
		if _rumo == Vector3.ZERO or t < PREPARO:
			_rumo = quer
		else:
			var ang := _rumo.angle_to(quer)
			if ang > 0.001:
				_rumo = _rumo.slerp(quer, minf(1.0, deg_to_rad(15.0) * dt / ang)).normalized()
		var segue := _solto_em < 0.0
		while _tiques < 6 and t >= PREPARO + 0.2 * _tiques and (_tiques == 0 or segue or _solto_em >= PREPARO + 0.2 * _tiques):
			_queimar()
			_tiques += 1
		if t >= PREPARO:
			_desenhar()
		var acabou := _tiques >= 6 and t >= PREPARO + 1.2
		if not acabou and not (_solto_em >= 0.0 and t >= maxf(_solto_em, PREPARO) + 0.2):
			firmar(dt * 2.0)
			return
		ocupado_ate = t + 0.60
		firmar(0.60)
		if _nucleo != null:
			_nucleo.queue_free()
			_casca.queue_free()
			_nucleo = null
			for no: MeshInstance3D in _aneis:
				no.queue_free()
			_aneis.clear()
		encerrar(0.3)

	func _ponta() -> Vector3:
		var de := _boca()
		var hit := bate_parede(de, de + _rumo * 20.0)
		return hit.position if not hit.is_empty() else de + _rumo * 20.0

	func _queimar() -> void:
		var de := pes() + Vector3.UP * 1.2 + dir * 0.3
		var ate := _ponta()
		for a in alvos_na_linha(de, ate, 0.65 + 0.35):
			if visivel(de, a):
				acertar(a, 35.0, de, {"atordoar": 0.0})
		estouro(ate, 0.7, 14, 3.0)
		if _tiques == 0:
			som("cannon", de, 0.6)
			impacto("M")

	func _desenhar() -> void:
		if _nucleo == null:
			_nucleo = _cilindro(0.3, Color(1.0, 0.95, 0.65), 1.0)
			_casca = _cilindro(0.62, Color(1.0, 0.38, 0.05), 0.75)      # mais densa: de trás a ligação boca–alvo sumia
		var de := _boca()
		var ate := _ponta()
		var comprimento := maxf(de.distance_to(ate), 0.05)
		for c: MeshInstance3D in [_nucleo, _casca]:
			apontar(c, de.lerp(ate, 0.5), _rumo)
			c.rotate_object_local(Vector3.RIGHT, PI * 0.5)
			var pulso := 1.0 + 0.09 * sin(t * 46.0)
			c.scale = Vector3(pulso, comprimento, pulso)
		if _aneis.is_empty():                         # anéis de calor correndo pelo jato e uma bola de fogo na boca
			for i in 4:
				var toro := TorusMesh.new()
				toro.inner_radius = 0.62
				toro.outer_radius = 0.72
				var anel := malha(self, toro, material_vivo(Color(1.0, 0.75, 0.3), 1.3, 0.7))
				anel.top_level = true
				_aneis.append(anel)
			var bola := SphereMesh.new()
			bola.radius = 0.45
			bola.height = 0.9
			var boca := malha(self, bola, material_vivo(Color(1.0, 0.85, 0.45), 1.4, 0.8))
			boca.top_level = true
			_aneis.append(boca)
		for i in 4:
			var f := fmod(t * 1.9 + i * 0.25, 1.0)
			apontar(_aneis[i], de.lerp(ate, f), _rumo)
			_aneis[i].rotate_object_local(Vector3.RIGHT, PI * 0.5)
			_aneis[i].scale = Vector3.ONE * (0.55 + 0.75 * f)
		_aneis[4].global_position = de
		_aneis[4].scale = Vector3.ONE * (1.0 + 0.18 * sin(t * 33.0))

	func _cilindro(raio: float, cor: Color, alfa: float) -> MeshInstance3D:
		var forma := CylinderMesh.new()
		forma.top_radius = raio * 1.35               # o jato abre da boca para a ponta
		forma.bottom_radius = raio * 0.55
		forma.height = 1.0
		forma.radial_segments = 16
		forma.cap_top = false
		forma.cap_bottom = false
		var mi := malha(self, forma, material_vivo(cor, 1.3, alfa))
		mi.top_level = true
		return mi

	func _canal_voltou(seg: float) -> void:
		_tiques -= roundi(seg / 0.2)


# ====================================================================================================== B
## Kōsanze Ragnaraku: salto de 2,5 m e o kanabo desce no ponto de chão mirado (até 7 m). Arma 240; onda de chão (2,5 m) 100. Sem chão/teto, recusa.
class Ragnaraku extends AkumaGolpe:
	var _destino := Vector3.ZERO
	var _desceu := false
	var _feito := false
	var _marca: MeshInstance3D
	var _kanabo: Node3D

	func recusa() -> bool:
		return chao_mirado(7.0) == Vector3.ZERO or not teto_livre(1.0) or not no_chao()

	func _montar() -> void:
		ocupado_ate = 1.65
		pose("akg_seiryu_b", 1.65, 0.90)
		_kanabo = Pecas.kanabo(self, 1.3)
		Pecas.frente(self)
		_destino = chao_mirado(7.0)
		mover(Vector3.UP * (2.5 / 0.45), 0.45, true)

	func _passo(dt: float) -> void:
		if t < 0.30:
			var novo := chao_mirado(7.0)
			if novo != Vector3.ZERO:
				_destino = novo
		elif _marca == null:
			var anel := TorusMesh.new()
			anel.inner_radius = 2.35
			anel.outer_radius = 2.5
			_marca = malha(self, anel, material_vivo(VIOLETA, 1.1, 0.7))
			_marca.top_level = true
			_marca.global_position = _destino + Vector3.UP * 0.06
			_marca.scale = Vector3(1.0, 0.1, 1.0)
		if is_instance_valid(_kanabo):
			var cima := (Vector3.UP * 2.0 - dir).normalized()
			var queda := clampf((t - 0.65) / 0.25, 0.0, 1.0)
			Pecas.apontar(self, _kanabo, pes() + Vector3.UP * 1.6, cima.slerp((dir + Vector3.DOWN * 0.7).normalized(), queda))
		if t >= 0.45 and t < 0.60:
			firmar(dt * 2.0)
		if not _desceu and t >= 0.60:
			_desceu = true
			var ate := _destino - dir * 1.2 - pes()
			mover(ate / 0.30, 0.30, true)
		if not _feito and t >= 0.90:
			_feito = true
			_golpear_o_chao()
			firmar(0.75)
			encerrar(0.6)

	func _golpear_o_chao() -> void:
		onda(_destino + Vector3.UP * 0.1, 3.2, 0.55)                       # o impacto se vê: onda e raios pelo chão
		for k in 10:
			var rumo_k := Vector3.FORWARD.rotated(Vector3.UP, TAU * k / 10.0)
			risco(_destino + rumo_k * 0.5 + Vector3.UP * 0.2, _destino + rumo_k * 3.0 + Vector3.UP * (0.3 + 0.5 * (k % 2)), Color(0.78, 0.66, 1.0), 0.35, 0.16, 1.4)
		var de := _destino - dir * 1.0 + Vector3.UP * 0.9
		var ate := _destino + dir * 1.0 + Vector3.UP * 0.9
		for a in alvos_na_linha(de, ate, 0.50 + 0.35):
			primeira_vez(a)
			acertar(a, 240.0, pes(), {"atordoar": 0.0 if e_chefe(a) else 0.5})
		for a in alvos_no_anel(_destino + Vector3.UP * 0.9, 0.0, 2.5 + 0.35, 0.6):
			if primeira_vez(a) and visivel(_destino + Vector3.UP * 0.9, a):
				acertar(a, 100.0, _destino, {"atordoar": 0.0 if e_chefe(a) else 0.5})
		onda(_destino, 2.5, 0.35)
		estouro(_destino + Vector3.UP * 0.3, 1.0, 30, 7.0)
		for i in 6:
			var r := dir.rotated(Vector3.UP, TAU * i / 6.0 + 0.4)
			risco(_destino + Vector3.UP * 0.05 + r * 0.4, _destino + Vector3.UP * 0.05 + r * 2.4, PRETO, 1.2, 0.1, 1.0)
		som("impact", _destino, 0.4)
		impacto("F")
		if _marca != null:
			_marca.queue_free()
			_marca = null


# ====================================================================================================== N
## Ikoku: segurar 0,8–1,4 s; a frente de pressão tem 3 a 5 m conforme a carga, 25 m/s por 22,5 m. 280 uma vez, até 8 alvos.
class SoberaniaIkoku extends AkumaGolpe:
	var _solta_em := -1.0
	var _largura := 3.0
	var _frente_no: Node3D
	var _inicio := Vector3.ZERO
	var _andado := 0.0
	var _cortados := 0
	var _kanabo: Node3D

	func _montar() -> void:
		pose("akg_seiryu_n_carga", 3.2, 1.6)
		_kanabo = Pecas.kanabo(self, 2.0)
		Pecas.frente(self)

	func soltar() -> void:
		if _solta_em < 0.0:
			_solta_em = maxf(t, 0.8)

	## Folha curva: `avanco` desloca no sentido do golpe, `altura` encolhe a folha; as pontas de cima e de baixo somem em alfa.
	func _lamina(cor: Color, alfa: float, avanco: float, altura: float) -> void:
		var v := PackedVector3Array()
		var c := PackedColorArray()
		var ponto_de := func(u: float, h: float) -> Vector3:
			return Vector3(u * _largura * 0.5, h * 1.5 * altura, -(1.3 * (1.0 - h * h) + 0.35 * (1.0 - u * u) + avanco))     # -Z é a frente
		var cor_de := func(u: float, h: float) -> Color:
			return Color(1, 1, 1, clampf(1.8 * (1.0 - absf(h)), 0.0, 1.0) * clampf(1.4 - absf(u), 0.6, 1.0))     # miolo cheio; só as pontas somem
		for i in 8:
			for j in 10:
				var u0 := -1.0 + i / 4.0
				var h0 := -1.0 + j / 5.0
				for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
					var u := u0 + q.x * 0.25
					var h := h0 + q.y * 0.2
					v.append(ponto_de.call(u, h))
					c.append(cor_de.call(u, h))
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_COLOR] = c
		var folha := ArrayMesh.new()
		folha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mat := material_vivo(cor, 1.0, alfa)          # energia 1: sem estourar para o branco e sumir contra o céu
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA      # alfa 1 nascia opaco e virava uma placa
		mat.albedo_texture = null                        # os veios comiam metade do alfa: a lâmina quase não aparecia
		mat.uv1_triplanar = false                        # sem textura, a folha não precisa de tangentes de projeção
		mat.vertex_color_use_as_albedo = true
		malha(_frente_no, folha, mat)

	func _passo(dt: float) -> void:
		if _frente_no == null:
			Pecas.girar(self, _kanabo, 150.0, 130.0, t / 0.8)
			if _solta_em < 0.0 or t < _solta_em:
				return
			_largura = lerpf(3.0, 5.0, clampf((_solta_em - 0.8) / 0.6, 0.0, 1.0))
			_solta_em = t
			ocupado_ate = t + 1.80
			firmar(1.80)
			pose("akg_seiryu_n_solta", 1.2, 0.15)
			_inicio = pes() + Vector3.UP * 1.5 + dir * 1.0
			_frente_no = Node3D.new()
			add_child(_frente_no)
			_frente_no.top_level = true
			apontar(_frente_no, _inicio, dir)
			# lâmina de vento curva (mesma largura e altura de sempre): abaulada para a frente, lê de frente como parede e de lado como crescente
			_lamina(VIOLETA, 0.95, 0.0, 1.0)
			_lamina(Color(0.95, 0.92, 1.0), 1.0, 0.28, 0.5)
			_lamina(VIOLETA.darkened(0.2), 0.75, -0.55, 0.85)
			som("cannon", _inicio, 0.45)
			impacto("F")
		Pecas.girar(self, _kanabo, 130.0, -90.0, (t - _solta_em) / 0.2)
		var passo := minf(25.0 * dt, 22.5 - _andado)
		for a in na_frente(_inicio, dir, _andado, _andado + passo + 1.0, _largura * 0.5 + 0.35, 1.5 + 0.3):
			if _cortados < 8 and primeira_vez(a):
				_cortados += 1
				acertar(a, 280.0, _inicio)
				empurrar(a, dir, 4.0, 0.25)
				estouro(AlvosDeGolpe.centro(a), 0.7, 20, 7.0)
		_andado += passo
		_frente_no.global_position = _inicio + dir * _andado
		sumir_em(fita(self, chao(_frente_no.global_position) + Vector3.UP * 0.05, chao(_frente_no.global_position - dir * passo) + Vector3.UP * 0.05, material_vivo(VIOLETA, 0.6, 0.5), _largura * 0.6, 0.02), 0.5)
		if _andado >= 22.5:
			_frente_no.visible = false
			encerrar(0.6)
