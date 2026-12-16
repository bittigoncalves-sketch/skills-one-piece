extends RefCounted
## BATTO BATTO — precisão do Rokushiki, pós-imagem e mordida do sono (docs/PLANO_MECANICAS_FRUTAS_CODEX.md §3).


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return PistolaDeDedo.new()
		"X": return ChuteTempestade.new()
		"C": return PistolaVoadora.new()
		"V": return PosImagem.new()
		"B": return MePerdoe.new()
	return null


class Pecas:
	const VINHO := Color(0.60, 0.24, 0.38)
	const ROSA := Color(0.81, 0.51, 0.59)

	## As asas da forma Zoan (as do J), nas costas, pelo tempo do golpe.
	static func asas(golpe: AkumaGolpe, _abertura: float, dur: float) -> void:
		golpe.transformar(["Body"], dur)


# ====================================================================================================== Z
class PistolaDeDedo extends AkumaGolpe:
	var _aberto := false
	var _de := Vector3.ZERO
	var _r := Vector3.FORWARD
	var _pegou := false

	func _montar() -> void:
		ocupado_ate = 0.42
		pose("akg_dedo", 0.42, 0.12)
		Pecas.asas(self, 0.35, 0.42)

	func assistencia() -> Dictionary:
		return {"alcance": ALCANCE_MINIMO, "graus": 35.0, "correcao": 12.0}

	func _passo(_dt: float) -> void:
		if not _aberto and t >= 0.12:
			_aberto = true
			_de = peito()
			_r = rumo(_de)
			volume_corredor(_de, _r, ALCANCE_MINIMO, 0.9, 1.0, Pecas.ROSA, 0.14)
			var fim := ate_a_parede(_de, _r, ALCANCE_MINIMO)
			traco(_de + _r * 0.5, _de + _r * fim, Color.WHITE, 0.14, 0.07)
			var lado := _r.cross(Vector3.UP).normalized()
			for x: float in [-1.0, 1.0]:                        # duas curvas curtas, como asas, junto à mão
				traco(_de + _r * 0.5 + lado * 0.08 * x, _de + _r * 1.0 + lado * 0.42 * x + Vector3.UP * 0.18, Pecas.ROSA, 0.14, 0.05)
				traco(_de + _r * 1.0 + lado * 0.42 * x + Vector3.UP * 0.18, _de + _r * 1.6 + lado * 0.2 * x, Pecas.ROSA, 0.14, 0.03)
			aneis_de_pressao(_de, _r, ALCANCE_MINIMO, 0.4, Pecas.ROSA, 0.14)
			som("snap", _de, 1.5)
		if _aberto and not _pegou and t < 0.26:
			var a := o_mais_perto(no_corredor(_de, _r, ALCANCE_MINIMO, 0.9, 1.0), _de)
			if a != null:
				_pegou = true
				acertar(a, 60.0, _de, {"atordoar": 0.1})
				estouro(AlvosDeGolpe.centro(a), 0.18, 8, 2.0)
				impacto("L")
		if t >= 0.26:
			encerrar(0.16)


# ====================================================================================================== X
## Salto de 0,7 m e crescente HORIZONTAL (2,8 × 0,35 m) na altura do peito de partida: 20 m/s, 13 m, 90, até 2 alvos.
class ChuteTempestade extends AkumaGolpe:
	var _onda_no: Node3D
	var _pos := Vector3.ZERO
	var _andado := 0.0
	var _cortados := 0

	func _montar() -> void:
		ocupado_ate = 1.23
		pose("akg_chute", 0.9, 0.3)
		mover(Vector3.UP * 2.5, 0.28, true)
		Pecas.asas(self, 0.8, 0.9)

	func _passo(dt: float) -> void:
		if t < 0.28:
			return
		if _onda_no == null:
			_pos = origem + Vector3.UP * 1.0 + dir * 0.8
			_onda_no = Node3D.new()
			add_child(_onda_no)
			_onda_no.global_transform = Transform3D(Basis.looking_at(dir, Vector3.UP), _pos)
			for i in range(-3, 4):                                       # a meia-lua: sete lascas recuando nas pontas
				var caixa := BoxMesh.new()
				caixa.size = Vector3(0.42, 0.06, 0.20 - absf(i) * 0.03)
				malha(_onda_no, caixa, material_vivo(Color(0.93, 0.9, 0.92) if absi(i) < 2 else Pecas.VINHO), Vector3(i * 0.4, 0, i * i * 0.07), Vector3(0, -i * 11.0, 0))
			som("whoosh", _pos, 1.6)
		var de := _pos
		var passo := minf(20.0 * dt, 13.0 - _andado)
		var ate := de + dir * passo
		var parede := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, ate, 1))
		var bateu := not parede.is_empty() and not (parede.collider as Node).is_in_group(AlvosDeGolpe.GRUPO)
		if bateu:
			ate = parede.position
		var lado := dir.cross(Vector3.UP).normalized()
		for a in alvos():
			var rel := AlvosDeGolpe.centro(a) - de
			var frente := rel.dot(dir)
			if _cortados >= 2 or frente < -0.2 or frente > de.distance_to(ate) + 0.3 or absf(rel.dot(lado)) > 1.4 + 0.3 or absf(rel.y) > 0.175 + 0.6:
				continue
			if primeira_vez(a):
				_cortados += 1
				acertar(a, 90.0, de)
				empurrar(a, dir, 1.0)
				impacto("L")
		_pos = ate
		_andado += passo
		_onda_no.global_position = _pos
		if bateu or _andado >= 13.0 or _cortados >= 2:
			_onda_no.visible = false
			encerrar(0.4)


# ====================================================================================================== C
## Até três balas: a 1ª em 0,16; apertar de novo em [0,20;0,40] e [0,42;0,62] solta as outras em 0,44 e 0,72, com a mira de cada toque.
class PistolaVoadora extends AkumaGolpe:
	const SAIDAS := [0.16, 0.44, 0.72]
	const JANELAS := [[0.20, 0.40], [0.42, 0.62]]
	var _miras: Array[Vector3] = []
	var _emitidas := 0

	func _montar() -> void:
		_miras = [rumo(peito())]
		ocupado_ate = 0.41
		pose("akg_rajada", 1.0, 0.16)
		Pecas.asas(self, 0.55, 1.0)

	func repetir() -> bool:
		var n := _miras.size() - 1
		if n >= JANELAS.size() or t < JANELAS[n][0] or t > JANELAS[n][1]:
			return false
		_miras.append(rumo(peito()))
		ocupado_ate = float(SAIDAS[_miras.size() - 1]) + 0.25
		return true

	func _passo(_dt: float) -> void:
		if _emitidas < _miras.size() and t >= float(SAIDAS[_emitidas]):
			_bala(_miras[_emitidas].normalized())
			_emitidas += 1
		var mais := _miras.size() <= JANELAS.size() and t <= float(JANELAS[_miras.size() - 1][1])
		if _emitidas >= _miras.size() and not mais:
			encerrar(0.6)

	func _bala(rumo: Vector3) -> void:
		var de := peito() + Vector3.UP * 0.35 + rumo * 0.4
		var no := Node3D.new()
		var anel := TorusMesh.new()
		anel.inner_radius = 0.06
		anel.outer_radius = 0.11
		malha(no, anel, material_vivo(Color.WHITE, 1.1), Vector3.ZERO, Vector3(90, 0, 0))
		for camada in [[0.10, 1.4, Pecas.ROSA], [0.04, 1.3, Color.WHITE]]:            # cauda que acompanha o projétil (atrás é +Z)
			var cauda := BoxMesh.new()
			cauda.size = Vector3(camada[0], camada[0], camada[1])
			malha(no, cauda, material_vivo(camada[2], 1.3, 0.85), Vector3(0, 0, camada[1] * 0.5))
		atirar_projetil(de, {"vel": rumo * 35.0, "vida": 18.0 / 35.0, "raio": 0.10 + 0.35, "dano": 36.0, "extra": {"atordoar": 0.0}, "visual": no})
		som("snap", de, 1.8)
		if _emitidas == 0:
			impacto("L")


# ====================================================================================================== V
## Janela de 0,55 s: o primeiro golpe direto é negado e o corpo desliza até 2 m para o lado. Sem ataque, só expira.
class PosImagem extends AkumaGolpe:
	var _usada := false
	var _esperando := false

	func _montar() -> void:
		ocupado_ate = 0.88
		pose("akg_desvio", 0.7, 0.2)
		for x: float in [-1.0, 1.0]:                          # a guarda se vê: dois traços junto ao corpo na janela da esquiva
			var ombro := peito() + dir.cross(Vector3.UP).normalized() * 0.55 * x
			traco(ombro + Vector3.UP * 0.5, ombro - Vector3.UP * 0.6 - dir * 0.3, Pecas.ROSA, 0.55, 0.08)

	func _passo(_dt: float) -> void:
		if not _usada and not _esperando and t >= 0.08 and t < 0.63 and (com_dano or e_dono_local()):
			_esperando = true
			dono.set_meta("esquiva_de_golpe", self)
		if t >= 0.63:
			_largar()
			encerrar(0.3)

	## Chamada pelo `Player.take_damage`. false = não há para onde sair: o golpe entra.
	func esquivar() -> bool:
		if _usada:
			return false
		_usada = true
		_largar()
		var frente := Vector3(mira.x, 0.0, mira.z).normalized()
		var direita := frente.cross(Vector3.UP)
		var corpo := dono as CharacterBody3D
		var preferido := direita if corpo.velocity.dot(direita) >= 0.0 else -direita
		for lado: Vector3 in [preferido, -preferido]:
			var solto := corpo.global_transform
			solto.origin.y += 0.2                            # sem isso o próprio chão conta como parede
			if not corpo.test_move(solto, lado * 2.0):
				_imagem()
				if nativa != null and (com_dano or e_dono_local()):
					nativa.iniciar_dash(lado * (2.0 / 0.12), 0.12)
				impacto("L")
				som("whoosh", pes(), 1.9)
				return true
		return false

	func _imagem() -> void:
		var vulto := Node3D.new()
		add_child(vulto)
		vulto.top_level = true
		vulto.global_position = pes()
		var capsula := CapsuleMesh.new()
		capsula.radius = 0.32
		capsula.height = 1.7
		malha(vulto, capsula, material_vivo(Pecas.ROSA, 1.0, 0.4), Vector3.UP * 0.85)
		sumir_em(vulto, 0.30)
		Pecas.asas(self, 0.8, 0.3)

	func _largar() -> void:
		if is_instance_valid(dono) and dono.get_meta("esquiva_de_golpe", null) == self:
			dono.remove_meta("esquiva_de_golpe")

	func cancelar() -> void:
		_largar()
		super()

	func _exit_tree() -> void:
		super()
		_largar()


# ====================================================================================================== B
## Precisa de um alvo até 3,5 m: avança de asas abertas (até 2,4 m) e morde. 70 + sono de 1,8 s que qualquer outro dano interrompe. Chefe só toma o dano.
class MePerdoe extends AkumaGolpe:
	var _avancou := false
	var _aberto := false
	var _mordeu := false
	var _alvo: Node3D
	var _vida := 0.0
	var _zzz: Label3D

	func _vitima(alcance: float, graus: float) -> Node3D:
		var de := pes() + Vector3.UP * 0.9
		var no_alcance := AkumaAcerto.alvos(get_tree() if is_inside_tree() else dono.get_tree(), dono).filter(
			func(a: Node3D) -> bool: return no_cone(AlvosDeGolpe.centro(a), de, dir, alcance, graus, 0.8) and bate_parede(de, AlvosDeGolpe.centro(a)).is_empty())
		var tipados: Array[Node3D] = []
		tipados.assign(no_alcance)
		return o_mais_perto(tipados, de)

	func recusa() -> bool:
		return alvo_assistido(ALCANCE_MINIMO, 50.0, 0.8) == null

	func assistencia() -> Dictionary:
		return {"alcance": ALCANCE_MINIMO, "graus": 50.0, "correcao": 15.0}

	func _montar() -> void:
		ocupado_ate = 0.90
		pose("akg_mordida", 0.90, 0.38)
		Pecas.asas(self, 1.0, 0.90)

	func _passo(_dt: float) -> void:
		if not _avancou and t >= 0.14:
			_avancou = true
			aproximar(_vitima(ALCANCE_MINIMO, 50.0) if com_dano else null, 2.4, 1.0, 0.24)
			traco(pes() + Vector3.UP * 0.3, pes() + Vector3.UP * 0.3 - dir * 1.0, Pecas.ROSA, 0.22, 0.14)
			som("whoosh", pes(), 1.3)
		if t >= 0.38 and not _aberto:
			_aberto = true
			firmar(0.52)
			volume_cone(pes() + Vector3.UP * 1.1, dir, 1.5, 50.0, Pecas.VINHO, 0.16)
			var boca := pes() + Vector3.UP * 1.4 + dir * 0.6
			for lado: float in [-1.0, 1.0]:                            # presas
				var dente := PrismMesh.new()
				dente.size = Vector3(0.09, 0.20, 0.05)
				var no := Node3D.new()
				add_child(no)
				no.top_level = true
				no.global_position = boca + dir.cross(Vector3.UP).normalized() * 0.13 * lado
				malha(no, dente, material_vivo(Color(0.97, 0.95, 0.88), 1.3), Vector3.ZERO, Vector3(180, 0, 0))
				sumir_em(no, 0.3)
		if t >= 0.38 and t < 0.54 and not _mordeu:
			_alvo = _vitima(1.5, 50.0) if com_dano else null          # revalida: quem fugiu no avanço escapa
			if _alvo != null:
				_mordeu = true
				som("impact", AlvosDeGolpe.centro(_alvo), 1.7)
				acertar(_alvo, 70.0, pes(), {"atordoar": 0.1})
				impacto("L")
				if prender(_alvo, 1.8):
					_vida = float(_alvo.get("health"))
					_zzz = Label3D.new()
					_zzz.text = "Zzz"
					_zzz.font_size = 72
					_zzz.pixel_size = 0.006
					_zzz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
					_zzz.modulate = Pecas.VINHO
					add_child(_zzz)
					_zzz.top_level = true
		if t >= 0.54:
			encerrar(0.36)

	func _physics_process(dt: float) -> void:
		super(dt)
		if _zzz == null:
			return
		if _presos.is_empty() or not is_instance_valid(_alvo) or float(_alvo.get("health")) < _vida - 0.01:
			_presos.clear()                                         # qualquer dano acorda
			_zzz.queue_free()
			_zzz = null
			return
		_zzz.global_position = AlvosDeGolpe.centro(_alvo) + Vector3.UP * 1.3
