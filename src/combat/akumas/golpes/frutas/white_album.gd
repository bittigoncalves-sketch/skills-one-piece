extends RefCounted
## WHITE ALBUM (Stand, lista 5 de 24/12/2026, pedido do dono: "Gelo e armadura"). A armadura é vestida, não luta sozinha. Clique Soco Congelante; Z Patinada;
## X Zero Absoluto; C Gently Weeps (congela em volta e devolve tiro); V Era do Gelo; F Armadura Completa. X, C e V paralisam. Números PROVISÓRIOS.

static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"M1": return Soco.new()
		"Z": return Patinada.new()
		"X": return Zero.new()
		"C": return Chora.new()
		"V": return Era.new()
		"F": return Armadura.new()
	return null


class Gelo extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	const AZUL := Color("bfe8ff")
	const SPRITE := "res://assets/textures/terceiros/gelo_pixel/%s.png"          # Free Pixel Effects, CC0
	static var _mat: StandardMaterial3D
	static var _forma: CylinderMesh
	var _cristais: Array = []          # [nó, nasce em, altura]
	var _sprites: Array = []           # [nó, nasce em]

	func cristal(onde: Vector3, alto: float, inclina := 0.0, atraso := 0.0) -> void:
		if _mat == null:
			_mat = AkumaGolpe.material_vivo(Color("9fd8f5"), 1.0, 0.82)
			_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
			_mat.roughness = 0.12
			_mat.emission_enabled = true
			_mat.emission = Color("4aa6dc")
			_mat.emission_energy_multiplier = 0.45
			_forma = CylinderMesh.new()          # lasca de cinco faces
			_forma.top_radius = 0.0
			_forma.bottom_radius = 0.34
			_forma.height = 1.0
			_forma.radial_segments = 5
			_forma.rings = 1
		var m := AkumaGolpe.malha(self, _forma, _mat)
		m.top_level = true
		m.global_transform = Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, inclina), onde)
		m.visible = false
		_cristais.append([m, t + atraso, alto, onde])

	func geada(onde: Vector3, metros: float, nome := "explosion-frost-64") -> void:
		if not ResourceLoader.exists(SPRITE % nome):
			return
		# Soma de luz: o azul-escuro do desenho vira névoa, em vez de uma mancha na frente do golpe.
		var mat := StandardMaterial3D.new()          # `material_vivo` com brilho projeta a textura no mundo e estraga a folha
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(1.3, 1.45, 1.6)
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.billboard_keep_scale = true
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.albedo_texture = load(SPRITE % nome)
		mat.uv1_scale = Vector3(1.0 / 12.0, 1.0, 1.0)
		var forma := QuadMesh.new()
		forma.size = Vector2.ONE * metros
		var m := AkumaGolpe.malha(self, forma, mat)
		m.top_level = true
		m.global_position = onde
		_sprites.append([m, t, mat])

	## Os cristais brotam do chão em 0,12 s.
	func gelar() -> void:
		for c in _cristais:
			var q := clampf((t - float(c[1])) / 0.12, 0.0, 1.0)
			var m: MeshInstance3D = c[0]
			if is_instance_valid(m) and q > 0.0:
				m.visible = true
				var alto := float(c[2]) * q
				var b := m.global_basis.orthonormalized()
				var largo := maxf(0.6, float(c[2]) * 0.7)
				m.global_transform = Transform3D(b * Basis.from_scale(Vector3(largo, alto, largo)), (c[3] as Vector3) + b.y * (alto * 0.5 - 0.08))
		for s in _sprites:
			var i := int((t - float(s[1])) * 18.0)
			(s[0] as Node3D).visible = i < 12
			(s[2] as StandardMaterial3D).uv1_offset.x = clampi(i, 0, 11) / 12.0

	func quebrar() -> void:
		var i := 0
		for c in _cristais:
			if is_instance_valid(c[0]) and (c[0] as Node3D).visible:
				if i % 4 == 0:          # um estilhaço grande a cada quatro cristais: todos juntos passariam do limite
					Prontos.gelo(get_tree(), (c[0] as Node3D).global_position, 0.6 + float(c[2]) * 0.6)
				i += 1
				estouro((c[0] as Node3D).global_position + Vector3.UP * float(c[2]) * 0.4, 0.4, 5, 5.0)
				(c[0] as Node3D).queue_free()
		_cristais.clear()
		tocar(SOM_ZA % "glassy_shimmer", peito(), -2.0, 0.8)


class Soco extends Gelo:
	var _bateu := false

	func mirar_assistido() -> void:
		travar(float(g.alcance) + 1.0, 70.0)

	func _montar() -> void:
		virar_dono(dir)
		pose("akg_punhos", 0.3, 0.1)
		som("whoosh")
		ocupado_ate = 0.22

	func _passo(_dt: float) -> void:
		gelar()
		if t >= 0.11 and not _bateu:
			_bateu = true
			for a in alvos_no_cone(pes(), dir, float(g.alcance), 80.0):
				acertar(a, float(g.dano), pes(), {"empurrao": dir * float(g.empurra), "lento": [0.7, 1.2]})
			geada(peito() + dir * 1.8, 1.7, "magic-ice-48")
			rasto(peito() + dir * 0.4, peito() + dir * 2.2, 0.5, AZUL, 0.2)
			tocar(SOM_ARMA % "soco", peito() + dir, -7.0, 1.3)
		if t >= 0.3:
			encerrar(0.4)


## Lâminas nos pés: corre no gelo e corta quem estiver no caminho.
class Patinada extends Gelo:
	const SAI := 0.12
	var _antes := Vector3.ZERO
	var _marca := Vector3.ZERO
	var _dur := 0.0
	var _foi := false
	var _fim := false

	func mirar_assistido() -> void:
		travar(float(g.alcance), 30.0)
		extra = {"longe": maxf(1.0, ate_a_parede(peito(), dir, float(g.alcance)) - 0.7)}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		virar_dono(dir)
		_dur = float(extra.get("longe", g.alcance)) / float(g.velocidade)
		pose("akg_asa", SAI + _dur + 0.15, SAI)
		firmar(SAI)
		ocupado_ate = SAI + _dur + 0.1

	func _passo(_dt: float) -> void:
		gelar()
		if t < SAI or _fim:
			return
		if not _foi:
			_foi = true
			_antes = peito()
			_marca = pes()
			atravessar(true, peito() + dir * float(g.alcance) * 0.5, float(g.alcance))
			mover(dir * float(g.velocidade), _dur)
			tocar(SOM_ZA % "fast_metal_whoosh", peito(), 0.0, 1.1)
		var agora := peito() + dir * 0.9
		for a in alvos_na_linha(_antes, agora, float(g.raio)):
			if primeira_vez(a):
				acertar(a, float(g.dano), pes(), {"atordoar": 0.5, "lento": [0.5, 2.0]})
				tocar(SOM_ZA % "sword_slash_hit", AlvosDeGolpe.centro(a), -2.0, 1.2)
		_antes = peito()
		if _marca.distance_to(pes()) > 0.9:
			rasto(_marca + Vector3.UP * 0.12, pes() + Vector3.UP * 0.12, 0.6, AZUL, 0.7)
			_marca = pes()
			var lado := Vector3.UP.cross(dir) * (0.8 if _cristais.size() % 2 == 0 else -0.8)
			cristal(pes() + lado, rng.randf_range(0.5, 0.9), rng.randf_range(-0.3, 0.3))
		if t >= SAI + _dur:
			_fim = true
			mover(Vector3.ZERO, 0.05)
			atravessar(false)
			geada(peito() + dir, 2.6)
			Prontos.gelo(get_tree(), chao(pes() + dir * 1.4), 1.5)
			impacto("M")
			encerrar(0.7)

	func _exit_tree() -> void:
		atravessar(false)
		super()


## O frio corre pelo chão e prende quem ele alcança.
class Zero extends Gelo:
	const SAI := 0.3
	var _frente := 0.0
	var _prox := 1.6
	var _longe := 0.0
	var _fim := false

	func mirar_assistido() -> void:
		travar(float(g.alcance), 35.0)
		extra = {"longe": ate_a_parede(peito(), dir, float(g.alcance))}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		virar_dono(dir)
		_longe = float(extra.get("longe", g.alcance))
		pose("akg_cruz", 0.8, SAI)
		firmar(0.6)
		tocar(SOM_ARMA % "gelo", peito(), 0.0)
		ocupado_ate = 0.6

	func _passo(dt: float) -> void:
		gelar()
		if t < SAI or _fim:
			return
		var antes := _frente
		_frente = minf(_longe, _frente + float(g.velocidade) * dt)
		var de := pes() + dir * antes + Vector3.UP
		var ate := pes() + dir * _frente + Vector3.UP
		for a in em_volta(ate, float(g.raio) + 1.5):
			if AkumaGolpe.na_linha(AlvosDeGolpe.centro(a), de, ate, float(g.raio)) and primeira_vez(a):
				parar(a, float(g.prende))
				acertar(a, float(g.dano), Vector3.ZERO, {"lento": [0.5, float(g.prende) + 1.5]})
				var pe := chao(AlvosDeGolpe.centro(a))
				for i in 4:
					cristal(pe + Vector3(cos(i * TAU / 4.0), 0, sin(i * TAU / 4.0)) * 0.75, rng.randf_range(1.2, 1.7), rng.randf_range(-0.25, 0.25))
				geada(AlvosDeGolpe.centro(a), 3.0)
		while _prox <= _frente:
			var pe := chao(pes() + dir * _prox + Vector3.UP)
			for l in [-1.0, 0.0, 1.0]:
				cristal(pe + Vector3.UP.cross(dir) * float(l) * float(g.raio) * 0.7, rng.randf_range(0.5, 1.3), rng.randf_range(-0.35, 0.35))
			_prox += 1.3
		if _frente >= _longe - 0.01:
			_fim = true
			impacto("M")
			encerrar(1.3)


## O ar em volta congela: quem está perto fica preso, e tiro de longe bate no gelo e volta.
class Chora extends Gelo:
	const SAI := 0.2
	var _foi := false
	var _cupula: MeshInstance3D

	func _montar() -> void:
		pose("akg_cruz", 0.7, SAI)
		firmar(0.4)
		var forma := SphereMesh.new()
		forma.radius = 1.0
		forma.height = 2.0
		forma.radial_segments = 14
		forma.rings = 7
		_cupula = AkumaGolpe.malha(self, forma, AkumaGolpe.material_vivo(AZUL, 1.0, 0.10))
		_cupula.top_level = true
		tocar(SOM_ARMA % "gelo", peito(), 0.0, 1.25)
		ocupado_ate = 0.4
		if com_dano and is_instance_valid(dono):
			dono.set_meta("esquiva_de_golpe", self)

	## Chamado pelo `Player.take_damage` no servidor. Só o que vem de longe volta: soco e espada passam.
	func esquivar() -> bool:
		if t > float(g.dura) or not is_instance_valid(dono) or not dono.has_meta("autor_do_dano"):
			return false
		var n := int(dono.get_meta("autor_do_dano"))
		var autor := instance_from_id(n) as Node3D if is_instance_id_valid(n) else null
		if autor == null or autor == dono or AlvosDeGolpe.centro(autor).distance_to(peito()) < float(g.de_longe):
			return false
		var v := (AlvosDeGolpe.centro(autor) - peito()).normalized()
		atirar_projetil(peito() + v, {"vel": v * 42.0, "vida": 1.5, "raio": 0.7, "dano": float(g.devolve)})
		tocar(SOM_ARMA % "ricochete", peito(), -2.0, 1.5)
		return true

	func _passo(_dt: float) -> void:
		gelar()
		_cupula.global_position = peito()
		_cupula.scale = Vector3.ONE * float(g.raio) * 0.55 * clampf(t / SAI, 0.05, 1.0) * clampf((float(g.dura) - t) / 0.3, 0.05, 1.0)
		if t >= SAI and not _foi:
			_foi = true
			for a in em_volta(peito(), float(g.raio)):
				if visivel(peito(), a):
					parar(a, float(g.prende))
					acertar(a, float(g.dano), Vector3.ZERO, {"lento": [0.6, 3.0]})
					geada(AlvosDeGolpe.centro(a), 2.4)
			onda(pes() + Vector3.UP * 0.1, float(g.raio), 0.4)
			geada(peito(), 4.5)
			for i in 10:
				var a := i * TAU / 10.0
				cristal(chao(pes() + Vector3(cos(a), 0.3, sin(a)) * float(g.raio) * 0.8), rng.randf_range(0.6, 1.1), 0.0, i * 0.01)
			impacto("M")
		if fmod(t, 0.12) < _dt:          # neve parada no ar
			var p := peito() + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.5, 1), rng.randf_range(-1, 1)) * float(g.raio) * 0.5
			traco(p, p + Vector3.UP * 0.12, Color.WHITE, 0.4, 0.08)
		if t >= float(g.dura):
			quebrar()
			_cupula.visible = false
			encerrar(0.6)

	func _exit_tree() -> void:
		if is_instance_valid(dono) and dono.get_meta("esquiva_de_golpe", null) == self:
			dono.remove_meta("esquiva_de_golpe")
		super()


## Tudo em volta congela; dois segundos depois, estilhaça.
class Era extends Gelo:
	const SAI := 0.55
	var _foi := false
	var _fim := false
	var _centro := Vector3.ZERO
	var _congelados: Array[Node3D] = []

	func _montar() -> void:
		_centro = pes()
		pose("akg_asa", SAI + 0.6, SAI)
		firmar(SAI + 0.5)
		onda(_centro + Vector3.UP * 0.1, float(g.raio), SAI)
		tocar(SOM_ARMA % "gelo", _centro, 3.0, 0.7)
		ocupado_ate = SAI + 0.5

	func _passo(_dt: float) -> void:
		gelar()
		if t >= SAI and not _foi:
			_foi = true
			for a in em_volta(_centro + Vector3.UP, float(g.raio)):
				if visivel(_centro + Vector3.UP * 1.2, a):
					_congelados.append(a)
					parar(a, float(g.dura) + 0.1)
					acertar(a, float(g.congela), Vector3.ZERO, {"lento": [0.5, 5.0]})
					var pe := chao(AlvosDeGolpe.centro(a))
					for i in 5:
						cristal(pe + Vector3(cos(i * TAU / 5.0), 0, sin(i * TAU / 5.0)) * 0.8, rng.randf_range(1.6, 2.4), rng.randf_range(-0.2, 0.2), 0.05)
			for i in 34:
				var a := i * 2.399963
				var r := float(g.raio) * sqrt((i + 4.0) / 38.0)
				cristal(chao(_centro + Vector3(cos(a) * r, 1.0, sin(a) * r)), rng.randf_range(0.6, 2.0), rng.randf_range(-0.35, 0.35), r * 0.018)
			geada(_centro + Vector3.UP * 1.6, 8.0)
			Prontos.gelo(get_tree(), chao(_centro + Vector3.UP), minf(float(g.raio) * 0.3, 2.0))
			tremor(0.4, 0.35)
			impacto("F")
		if _foi and not _fim and t >= SAI + float(g.dura):
			_fim = true
			for a in _congelados:
				if is_instance_valid(a):
					acertar(a, float(g.dano), _centro, {"atirar": [5.0, 5.0], "de_atirar": _centro})
					geada(AlvosDeGolpe.centro(a), 3.4)
			quebrar()
			tocar(SOM_ZA % "break_crack_door", _centro, 3.0, 1.2)
			tremor(0.5, 0.35)
			impacto("F")
			encerrar(0.8)


## Fecha o elmo: metade do dano e patins ligados.
class Armadura extends Gelo:
	func _montar() -> void:
		pose("akg_punhos", 0.4, 0.15)
		_elmo(true)
		tocar(SOM_ARMA % "armadura", peito(), 0.0)
		geada(peito(), 3.2)
		onda(pes() + Vector3.UP * 0.1, 2.2, 0.4)
		if is_instance_valid(dono):
			dono.set_meta("reducao_de_golpe", float(g.reduz))
			dono.set_meta("akg_fator_andar", float(g.anda))
		ocupado_ate = 0.25

	func _elmo(sim: bool) -> void:
		var guarda: Node = nativa.get_node_or_null(NO_DO_STAND) if nativa != null and is_instance_valid(nativa) else null
		if guarda != null and is_instance_valid(guarda.corpo):
			guarda.corpo.fechar(sim)

	func _passo(dt: float) -> void:
		gelar()
		if fmod(t, 0.18) < dt and is_instance_valid(dono) and Vector2(dono.velocity.x, dono.velocity.z).length() > 2.0:
			rasto(pes() + Vector3.UP * 0.1, pes() - dono.velocity.normalized() * 1.2 + Vector3.UP * 0.1, 0.45, AZUL, 0.5)
		if t >= float(g.dura):
			encerrar(0.05)

	func _exit_tree() -> void:
		_elmo(false)
		if is_instance_valid(dono):
			dono.remove_meta("reducao_de_golpe")
			dono.remove_meta("akg_fator_andar")
		super()
