extends RefCounted
## Mero Mero no Mi (19/12/2026, kit do Codex em `remaster/0.1/mero_mero/novo_kit`): Z Chutes Petrificantes, X Pistol Kiss, C Slave Arrow,
## V Mero Mero Mellow. Decisão do dono: o alvo vira PEDRA (parado e cinza); chefe por menos tempo. Números em `AkumaRegras`.

const Kit := preload("res://src/combat/akumas/codex/codex_kit.gd")


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return Chutes.new()
		"X": return Beijo.new()
		"C": return Flechas.new()
		"V": return Mellow.new()
	return null


class Mero extends Kit:
	const PEDRA := Color(0.72, 0.66, 0.56)       # cinza QUENTE: o neutro virava azul sob a luz do céu

	## Vira pedra: cinza em todos os peers, parado no servidor. Um ciclo por vez (golpes seguidos não renovam).
	func petrificar(a: Node3D) -> void:
		if not is_instance_valid(a) or Time.get_ticks_msec() < int(a.get_meta("pedra_ate", 0)):
			return
		var seg := float(g.pedra_chefe if AkumaGolpe.imune_a_prisao(a) else g.pedra)
		a.set_meta("pedra_ate", Time.get_ticks_msec() + int(seg * 1000.0))
		if com_dano:
			PresoNoCombo.prender(a, seg)
		# `material_override` (o corpo em si), não `material_overlay`: o clarão de dano usa o overlay e apagava a pedra.
		var cinza := StandardMaterial3D.new()
		cinza.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST      # pedra em blocos, como o resto do mundo
		cinza.resource_name = "pedra"
		cinza.albedo_color = PEDRA
		cinza.albedo_texture = _granulado()
		cinza.uv1_triplanar = true
		cinza.uv1_scale = Vector3.ONE * 0.9
		cinza.roughness = 1.0
		cinza.emission_enabled = true
		cinza.emission = Color(0.16, 0.14, 0.11)
		var antes: Array = []
		for m: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false):
			if m.mesh is QuadMesh:               # barras e marcas coladas no alvo continuam legíveis
				continue
			antes.append([m.get_instance_id(), m.material_override])
			m.material_override = cinza
		estouro(AlvosDeGolpe.centro(a), 0.7)
		get_tree().create_timer(seg, false).timeout.connect(func() -> void:      # não captura o golpe: ele já pode ter saído
			for par: Array in antes:
				var m: Object = instance_from_id(par[0])
				if m != null:
					(m as MeshInstance3D).material_override = par[1])

	static var _grao: Texture2D

	static func _granulado() -> Texture2D:
		if _grao == null:
			var img := Image.create(32, 32, false, Image.FORMAT_RGB8)
			var sorte := RandomNumberGenerator.new()
			sorte.seed = 7
			for y in 32:
				for x in 32:
					var v := sorte.randf_range(0.68, 1.0)
					img.set_pixel(x, y, Color(v, v, v))
			_grao = ImageTexture.create_from_image(img)
		return _grao

	func _passo_base() -> void:
		vis.posicionar(pes(), dir)


class Chutes extends Mero:
	## 19/12 (pedido do dono): some, aparece no inimigo mais perto do centro da mira, chuta intangível (sem levar dano) e volta.
	const CHUTES: Array[float] = [0.33, 0.5, 0.67, 0.83, 1.0, 1.17]
	const FINAL := 1.43
	const VOLTA := 2.2
	const CONE := 25.0          # graus em volta da cruz da tela
	const PERTO := 1.6          # distância do alvo ao aparecer
	const FONTE := "mero_z"
	var _n := 0
	var _fim := false
	var _alvo: Node3D
	var _casa := Vector3.ZERO
	var _fora := false

	func recusa() -> bool:
		_alvo = _mirado()
		if _alvo == null:
			return true
		var rumo := _alvo.global_position - dono.global_position
		rumo.y = 0.0
		if rumo.length_squared() > 0.01:
			dir = rumo.normalized()
		return false

	## Menor ângulo com a mira (a partir da câmera de quem joga), dentro do alcance e sem parede no meio.
	func _mirado() -> Node3D:
		var olhos := dono.global_position + Vector3.UP * 0.7
		var de := olhos
		if e_dono_local() and dono.get("_cam") != null:
			de = dono.get("_cam").global_position
		var melhor: Node3D
		var menor := deg_to_rad(CONE)
		for a in AkumaAcerto.alvos(dono.get_tree(), dono):
			var c := AlvosDeGolpe.centro(a)
			var ang := mira.angle_to(c - de)
			if ang < menor and c.distance_to(olhos) <= float(g.alcance) and _raio(olhos, c).is_empty():
				menor = ang
				melhor = a
		return melhor

	func _raio(de: Vector3, ate: Vector3) -> Dictionary:
		var q := PhysicsRayQueryParameters3D.create(de, ate, 1)
		var fora: Array[RID] = []
		for no in [dono] + AkumaAcerto.alvos(dono.get_tree(), dono):
			if no is CollisionObject3D:
				fora.append((no as CollisionObject3D).get_rid())
		q.exclude = fora
		return dono.get_world_3d().direct_space_state.intersect_ray(q)

	func _montar() -> void:
		limite_z = 2.2
		if _alvo == null:                       # nos outros peers `recusa` não roda: o desenho só segue o dono
			_alvo = _mirado()
		_casa = dono.global_position
		if com_dano:
			YamiImunidade.ligar(dono, FONTE)
		_translucido(0.55)
		estouro(peito(), 1.2)
		if com_dano and is_instance_valid(_alvo):
			teleportar(_junto_do_alvo())
			_fora = true
			if not AkumaGolpe.imune_a_prisao(_alvo):
				PresoNoCombo.prender(_alvo, FINAL)
		visual()
		corpo("Z", 0.0, VOLTA, 1.6)
		tocar("Z")
		estouro(peito(), 1.2)

	## A `PERTO` m do alvo, do lado de onde se veio, com os pés no chão dele.
	func _junto_do_alvo() -> Vector3:
		var c := AlvosDeGolpe.centro(_alvo)
		var onde := c - dir * PERTO
		var parede := _raio(c, onde)
		if not parede.is_empty():
			onde = (parede.position as Vector3) + dir * 0.4
		var meia := dono.global_position.y - pes().y
		var chao := _raio(onde + Vector3.UP * 0.5, onde + Vector3.DOWN * 30.0)
		onde.y = (chao.position.y if not chao.is_empty() else c.y - meia) + meia
		return onde

	func _passo(_dt: float) -> void:
		_passo_base()
		while _n < CHUTES.size() and t >= CHUTES[_n]:
			_n += 1
			for a in alvos_no_cone(pes(), dir, float(g.corpo), 110.0):
				acertar(a, float(g.dano))                  # sem empurrão: o alvo fica ao alcance do chute seguinte
		if not _fim and t >= FINAL:
			_fim = true
			for a in alvos_no_cone(pes(), dir, float(g.corpo) + 0.4, 110.0):
				acertar(a, float(g.final), pes())
				petrificar(a)
			tremor(0.12, 0.25)
		if t >= VOLTA:
			_voltar()
			encerrar(0.2)

	func _voltar() -> void:
		if not is_instance_valid(dono):
			return
		if _fora:
			_fora = false
			estouro(peito(), 1.2)
			teleportar(_casa)
		_translucido(0.0)
		if com_dano:
			YamiImunidade.desligar(dono, FONTE)

	func _translucido(quanto: float) -> void:
		var m: Node3D = dono.call("modelo_visual") if is_instance_valid(dono) and dono.has_method("modelo_visual") else null
		if m != null:
			for malha: GeometryInstance3D in m.find_children("*", "GeometryInstance3D", true, false):
				malha.transparency = quanto

	func cancelar() -> void:
		if is_instance_valid(dono) and dono.get("morrendo") != true:
			_voltar()
		super.cancelar()

	func _exit_tree() -> void:
		if is_instance_valid(dono):
			_translucido(0.0)
			YamiImunidade.desligar(dono, FONTE)
		super._exit_tree()


class Beijo extends Mero:
	const SAI := 0.67
	const VEL := 95.0
	var _saiu := false

	func _montar() -> void:
		limite_z = 0.9
		visual()
		corpo("X", 0.0, 1.5, 1.0)
		tocar("X")

	func _passo(_dt: float) -> void:
		_passo_base()
		if not _saiu and t >= SAI:
			_saiu = true
			var de := peito() + dir * 0.6 + Vector3.UP * 0.2
			var v := (alvo_mirado(float(g.alcance)) - de).normalized()
			atirar_projetil(de, {"vel": v * VEL, "vida": float(g.alcance) / VEL, "raio": float(g.raio), "dano": float(g.dano),
				"visual": copia("X | Projétil", 0.4), "ao_bater": _bateu})
		if t >= 1.5 and tiros_no_ar() == 0:
			encerrar(0.4)

	func _bateu(onde: Vector3, alvo: Node3D) -> void:
		estouro(onde, 0.9)
		if alvo != null:
			petrificar(alvo)


class Flechas extends Mero:
	const N := 12
	const SAI := 0.8
	const ENTRE := 0.067
	const VEL := 40.0
	const CURVA := 1.4          # rad/s: curva PEQUENA na direção do inimigo mais perto da flecha (pedido do dono, 19/12)
	var _n := 0

	func _montar() -> void:
		limite_z = 0.9
		visual()
		corpo("C", 0.0, 2.2, 1.7)
		tocar("C")

	func _passo(_dt: float) -> void:
		_passo_base()
		while _n < N and t >= SAI + _n * ENTRE:
			var de := peito() + dir * 0.6
			var v := (alvo_mirado(float(g.alcance)) - de).normalized().rotated(Vector3.UP, deg_to_rad((_n % 5 - 2) * 3.0))
			atirar_projetil(de, {"vel": v * VEL, "vida": float(g.alcance) / VEL, "raio": float(g.raio), "dano": float(g.dano),
				"guiado": CURVA, "visual": copia("C | Flecha", 1.0), "ao_bater": _bateu})
			_n += 1
		if t >= 2.2 and tiros_no_ar() == 0:
			encerrar(0.4)

	func _bateu(onde: Vector3, alvo: Node3D) -> void:
		estouro(onde, 0.35)
		if alvo != null:
			petrificar(alvo)

	func _canal_voltou(_seg: float) -> void:
		_n = 0
		vis.pular_para(t)
		tocar("C", SAI)


class Mellow extends Mero:
	## 19/12: "muito maior e um pouco mais longe". As ondas do clipe são escondidas e redesenhadas aqui, crescendo até `ESCALA_FIM`.
	const DE := 0.93
	const ATE := 1.6
	const ONDAS := 5
	const ENTRE := 0.1
	const ESCALA_FIM := 4.5      # ~13 m de largura no fim
	var _ondas: Array[Node3D] = []

	func _montar() -> void:
		limite_z = 0.9
		visual()
		corpo("V", 0.0, 2.4, 1.7)
		tocar("V")

	func _passo(_dt: float) -> void:
		_passo_base()
		while _ondas.size() < ONDAS and t >= DE + _ondas.size() * ENTRE:
			var onda := copia("V | Onda %d" % (_ondas.size() + 1), 1.0)
			add_child(onda)
			onda.top_level = true
			_ondas.append(onda)
		for i in _ondas.size():
			var q := (t - DE - i * ENTRE) / (ATE - DE)
			var onda := _ondas[i]
			onda.visible = q <= 1.0
			var tam := lerpf(0.8, ESCALA_FIM, clampf(q, 0.0, 1.0))
			onda.global_position = origem + dir * lerpf(1.2, float(g.alcance), clampf(q, 0.0, 1.0)) + Vector3.UP * maxf(1.2, tam * 0.6)
			onda.global_basis = Basis.looking_at(dir, Vector3.UP) * Basis.from_scale(Vector3(tam, tam * 0.65, tam))
		if t >= DE and t <= ATE:
			var frente := lerpf(2.0, float(g.alcance), clampf((t - DE) / (ATE - DE), 0.0, 1.0))
			for a in alvos_no_cone(pes(), dir, frente, 100.0, 7.0):
				if primeira_vez(a, "onda"):
					acertar(a, float(g.dano))
					petrificar(a)
		if t >= 2.4:
			encerrar(0.3)
