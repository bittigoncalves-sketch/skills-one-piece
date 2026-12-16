extends RefCounted
## SUPA SUPA — o corpo é a lâmina (docs/PLANO_MECANICAS_FRUTAS_CODEX.md §2).


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return CorteProjetado.new()
		"X": return PatinacaoAtomica.new()
		"C": return MargaridaCortante.new()
		"V": return RupturaCruzada.new()
	return null


class Pecas:
	const ACO := Color(0.93, 0.95, 0.90)
	const CINZA := Color(0.55, 0.62, 0.66)

	static func barra(pai: Node3D, tam: Vector3, pos := Vector3.ZERO, giro := Vector3.ZERO, energia := 1.1) -> MeshInstance3D:
		var caixa := BoxMesh.new()
		caixa.size = tam
		return AkumaGolpe.malha(pai, caixa, AkumaGolpe.material_vivo(ACO, energia), pos, giro)

	## Antebraço-lâmina de 0,65 m, fixo ao corpo, apontando para a frente. `lado` = -1 ou 1.
	static func braco(golpe: AkumaGolpe, lado: float, dur: float, giro_x := 0.0) -> Node3D:
		var n := Node3D.new()
		golpe.dono.add_child(n)
		var frente := Basis.looking_at(golpe.dir, Vector3.UP)
		n.global_transform = Transform3D(frente, golpe.pes() + Vector3.UP * 1.15 + frente.x * 0.42 * lado)
		n.rotate_object_local(Vector3.RIGHT, giro_x)
		barra(n, Vector3(0.025, 0.14, 0.65), Vector3(0, 0, -0.35))
		golpe.sumir_em(n, dur)
		return n


# ====================================================================================================== Z
## P 0,22; o corte vertical (2 m de alto, 0,25 de largo) viaja 15 m a 25 m/s, atravessa até 3, para na parede. 1 × 90.
class CorteProjetado extends AkumaGolpe:
	var _lamina: Node3D
	var _pos := Vector3.ZERO
	var _andado := 0.0
	var _cortados := 0

	func _montar() -> void:
		ocupado_ate = 1.1
		pose("akg_sabre", 0.55, 0.22)
		Pecas.braco(self, 1.0, 0.45, 0.6)

	func _passo(dt: float) -> void:
		if t < 0.22:
			return
		if _lamina == null:
			_pos = pes() + Vector3.UP * 1.0 + dir * 0.6
			_lamina = Node3D.new()
			add_child(_lamina)
			_lamina.global_transform = Transform3D(Basis.looking_at(dir, Vector3.UP), _pos)
			Pecas.barra(_lamina, Vector3(0.05, 2.0, 0.25))
			Pecas.barra(_lamina, Vector3(0.12, 1.7, 0.08), Vector3(0, 0, 0.16), Vector3.ZERO, 0.7)
			som("snap", _pos, 0.8)
		var de := _pos
		var passo := minf(25.0 * dt, 15.0 - _andado)
		var ate := de + dir * passo
		var q := PhysicsRayQueryParameters3D.create(de, ate, 1)
		var parede := get_world_3d().direct_space_state.intersect_ray(q)
		var bateu := not parede.is_empty() and not (parede.collider as Node).is_in_group(AlvosDeGolpe.GRUPO)
		if bateu:
			ate = parede.position
		_cortar(de, ate)
		_pos = ate
		_andado += passo
		_lamina.global_position = _pos
		var risco := chao(_pos)
		if absf(_pos.y - risco.y) < 1.6:
			sumir_em(fita(self, risco - dir * passo + Vector3.UP * 0.03, risco + Vector3.UP * 0.03, material_vivo(Pecas.CINZA, 0.8), 0.08, 0.02), 0.9)
		if bateu or _andado >= 15.0 or _cortados >= 3:
			_lamina.visible = false
			encerrar(1.0)

	func _cortar(de: Vector3, ate: Vector3) -> void:
		var lado := dir.cross(Vector3.UP).normalized()
		for a in alvos():
			var rel := AlvosDeGolpe.centro(a) - de
			var frente := rel.dot(dir)
			if _cortados >= 3 or frente < -0.2 or frente > de.distance_to(ate) + 0.3 or absf(rel.dot(lado)) > 0.125 + 0.4 or absf(rel.y) > 1.0 + 0.5:
				continue
			if not primeira_vez(a):
				continue
			_cortados += 1
			acertar(a, 90.0, de)
			estouro(AlvosDeGolpe.centro(a), 0.5, 14, 5.0)
			impacto("L")


# ====================================================================================================== X
## Segurar: P 0,18, patina até 1,2 s a 9 m/s guiando pela mira (75°/s), soltar freia em 0,32. Só no chão. 1 × 105 por alvo no cast.
class PatinacaoAtomica extends AkumaGolpe:
	var _rumo := Vector3.FORWARD
	var _freio_em := -1.0
	var _sem_chao := 0.0
	var _laminas: Array[Node3D] = []
	var _antes := Vector3.ZERO

	func recusa() -> bool:
		return not no_chao()

	func _montar() -> void:
		_rumo = dir
		_antes = pes()
		ocupado_ate = 1.7
		pose("akg_patim", 1.7, 0.18)
		for lado: float in [-1.0, 1.0]:
			var braco := Pecas.braco(self, lado, 2.0)
			_laminas.append(braco)
			var sola := Node3D.new()
			braco.add_child(sola)
			sola.position = Vector3(-0.2 * lado, -1.12, 0.0)
			Pecas.barra(sola, Vector3(0.035, 0.12, 0.35))

	func soltar() -> void:
		if _freio_em < 0.0:
			_freio_em = maxf(t, 0.18)

	func _passo(dt: float) -> void:
		if _freio_em < 0.0 and t >= 1.38:
			_freio_em = t
		if t < 0.18:
			return
		var corpo := dono as CharacterBody3D
		if com_dano or e_dono_local():
			_sem_chao = 0.0 if corpo.is_on_floor() or not dono.get("_is_authority") else _sem_chao + dt
		var quer := mira_viva()
		quer.y = 0.0
		if quer.length_squared() > 0.001:
			var ang := _rumo.signed_angle_to(quer.normalized(), Vector3.UP)
			_rumo = _rumo.rotated(Vector3.UP, clampf(ang, -deg_to_rad(75.0) * dt, deg_to_rad(75.0) * dt))
		var vel := 9.0 if _freio_em < 0.0 else 9.0 * clampf(1.0 - (t - _freio_em) / 0.32, 0.0, 1.0)
		if vel > 0.0:
			mover_continuo(_rumo * vel)
		var lado := _rumo.cross(Vector3.UP).normalized()
		for i in _laminas.size():
			if is_instance_valid(_laminas[i]):
				var s := -1.0 if i == 0 else 1.0
				_laminas[i].global_transform = Transform3D(Basis.looking_at(_rumo, Vector3.UP), peito() + lado * 0.45 * s + Vector3.UP * 0.1)
		# as duas lâminas varrem o caminho que o corpo andou neste tick
		for s: float in [-0.45, 0.45]:
			var lat := lado * s + Vector3.UP * 1.0
			for a in alvos_na_linha(_antes + lat, pes() + lat + _rumo * 0.85, 0.25 + 0.35):
				if primeira_vez(a):
					acertar(a, 105.0, _antes)
					empurrar(a, _rumo, 1.0)
					estouro(AlvosDeGolpe.centro(a), 0.5, 14, 5.0)
					impacto("L")
		if Engine.get_physics_frames() % 3 == 0:
			var p := chao(pes())
			sumir_em(fita(self, p - _rumo * 0.45 + Vector3.UP * 0.03, p + Vector3.UP * 0.03, material_vivo(Pecas.CINZA, 0.8), 0.5, 0.02), 0.6)
		if Engine.get_physics_frames() % 14 == 0 and _freio_em < 0.0:
			som("dash", pes(), 1.7)
		_antes = pes()
		if _sem_chao > 0.1 or (_freio_em >= 0.0 and t >= _freio_em + 0.32):
			_terminar()

	func _terminar() -> void:
		ocupado_ate = t
		for n in _laminas:
			if is_instance_valid(n):
				n.queue_free()
		encerrar(0.2)


# ====================================================================================================== C
## P 0,35; cone 45° de 3 m (150) + fio axial até 5 m (70, só quem ficou fora do cone). Passo de 1 m. R 0,42.
class MargaridaCortante extends AkumaGolpe:
	var _feito := false

	func _montar() -> void:
		ocupado_ate = 0.95
		pose("akg_margarida", 0.95, 0.35)

	func _passo(_dt: float) -> void:
		if _feito or t < 0.35:
			return
		_feito = true
		var base := pes()
		var maos := base + Vector3.UP * 1.1
		mover(dir * (1.0 / 0.18), 0.18)
		var lado := dir.cross(Vector3.UP).normalized()
		for i in 5:                                    # cinco fios em pétala, só na frente
			var ang := deg_to_rad(-22.0 + 11.0 * i)
			var ponta := maos + dir.rotated(Vector3.UP, ang) * 3.0 + Vector3.UP * (0.45 - absf(i - 2) * 0.22)
			sumir_em(fita(self, maos + lado * (i - 2) * 0.09, ponta, material_vivo(Pecas.ACO, 1.2), 0.05, 0.14), 0.22)
		sumir_em(fita(self, maos + dir * 3.0, maos + dir * 5.0, material_vivo(Pecas.ACO, 1.0, 0.6), 0.06, 0.06), 0.25)
		som("snap", maos, 0.7)
		som("impact", maos + dir, 1.5)
		var no_cone_ids := {}
		for a in alvos_no_cone(base + Vector3.UP * 0.9, dir, 3.0, 45.0, 1.5):
			no_cone_ids[a.get_instance_id()] = true
			acertar(a, 150.0, base)
			empurrar(a, dir, 1.5)
			estouro(AlvosDeGolpe.centro(a), 0.6, 18, 5.0)
		for a in alvos_na_linha(base + Vector3.UP * 0.9 + dir * 3.0, base + Vector3.UP * 0.9 + dir * 5.0, 0.25 + 0.35):
			if not no_cone_ids.has(a.get_instance_id()):
				acertar(a, 70.0, base)
		impacto("M")
		encerrar(0.3)


# ====================================================================================================== V
## P 0,50; dois planos horizontais (5 m de largo, 6 m de alcance, na altura do tórax) em 0,50 e 0,70; 2 × 95; o 2º empurra 2 m.
class RupturaCruzada extends AkumaGolpe:
	var _corte := 0

	func _montar() -> void:
		ocupado_ate = 1.4
		pose("akg_cruz", 1.2, 0.5)
		Pecas.braco(self, -1.0, 0.75)
		Pecas.braco(self, 1.0, 0.75)

	func _passo(_dt: float) -> void:
		if (_corte == 0 and t >= 0.5) or (_corte == 1 and t >= 0.7):
			_corte += 1
			_cortar(_corte)
		if _corte >= 2:
			encerrar(0.5)

	func _cortar(n: int) -> void:
		var base := origem + Vector3.UP * 1.05
		var lado := dir.cross(Vector3.UP).normalized()
		var mao := 1.0 if n == 1 else -1.0
		# cinco trechos da largura; cada um para na própria parede
		for i in 5:
			var de := base + lado * (i - 2) * 1.0
			var ate := de + dir * 6.0
			var q := PhysicsRayQueryParameters3D.create(de, ate, 1)
			var parede := get_world_3d().direct_space_state.intersect_ray(q)
			if not parede.is_empty() and not (parede.collider as Node).is_in_group(AlvosDeGolpe.GRUPO):
				ate = parede.position
			var inclina := Vector3.UP * (i - 2) * 0.06 * mao
			sumir_em(fita(self, de + dir * 0.6 + inclina, de + inclina + (ate - de) * 0.95, material_vivo(Pecas.ACO, 1.2, 0.85), 0.96, 0.04), 0.14)
			sumir_em(fita(self, ate - lado * 0.5 + inclina, ate + lado * 0.5 + inclina, material_vivo(Pecas.CINZA, 1.0), 0.08, 0.1), 0.6)
		som("impact", base + dir * 2.0, 1.25 if n == 1 else 1.05)
		for a in alvos():
			var rel := AlvosDeGolpe.centro(a) - base
			var frente := rel.dot(dir)
			if frente < 0.0 or frente > 6.0 or absf(rel.dot(lado)) > 2.5 + 0.3 or absf(rel.y) > 0.25 + 0.6:
				continue
			var q := PhysicsRayQueryParameters3D.create(base + lado * rel.dot(lado), AlvosDeGolpe.centro(a), 1)
			var parede := get_world_3d().direct_space_state.intersect_ray(q)
			if not parede.is_empty() and not (parede.collider as Node).is_in_group(AlvosDeGolpe.GRUPO):
				continue
			acertar(a, 95.0, origem)
			if n == 2:
				empurrar(a, dir, 2.0)
		if n == 2:
			impacto("M")
