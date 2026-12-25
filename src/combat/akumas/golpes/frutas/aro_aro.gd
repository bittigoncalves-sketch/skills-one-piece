extends RefCounted
## ARO ARO — setas vetoriais materiais (docs/PLANO_MECANICAS_FRUTAS_CODEX.md §1). Só Z e X: o mod só tem duas técnicas.

const PONTA := Vector3(0.35, 0.55, 0.08)        # largura, comprimento, espessura
const FITA := 0.20


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return SetaVetorial.new()
		"X": return ComboDeSetas.new()
	return null


## A ponta marfim, apontando para -Z do nó (é para onde `look_at` mira).
class Pecas:
	static func ponta(pai: Node3D, cor: Color) -> Node3D:
		var n := Node3D.new()
		pai.add_child(n)
		var prisma := PrismMesh.new()
		prisma.size = PONTA
		AkumaGolpe.malha(n, prisma, AkumaGolpe.material_vivo(cor, 1.3), Vector3.ZERO, Vector3(-90, 0, 0))
		return n


# ====================================================================================================== Z — SETA VETORIAL
## Segurar (até 0,8 s) mostra o caminho; a mira do momento da soltura define UM cotovelo de até 60°. Toque = reta. 14 m, 20 m/s, 1 × 100.
class SetaVetorial extends AkumaGolpe:
	const TOTAL := 14.0
	const VEL := 20.0
	const CARGA_MIN := 0.2
	const GIRO_MAX := 60.0

	var _a0 := Vector3.FORWARD
	var _pontos := PackedVector3Array()
	var _andado := 0.0
	var _trecho := 0
	var _lancar_em := -1.0
	var _voando := false
	var _previa: Node3D
	var _ponta_no: Node3D

	func _montar() -> void:
		_a0 = rumo(pes() + Vector3.UP * 1.2)
		pose("akg_vetor", 1.3, 1.0)
		if e_dono_local():
			_previa = Node3D.new()
			add_child(_previa)

	func soltar() -> void:
		if _lancar_em < 0.0:
			_lancar_em = maxf(t, CARGA_MIN)
			ocupado_ate = _lancar_em + 0.25

	## Os pontos do caminho (2 ou 3): reta, ou um cotovelo na metade. Parede corta o resto.
	func caminho(inicio: Vector3, primeira: Vector3, segunda: Vector3) -> PackedVector3Array:
		var a := primeira.normalized()
		var b := segunda.normalized()
		var ang := a.angle_to(b)
		if ang > deg_to_rad(GIRO_MAX):
			b = a.slerp(b, deg_to_rad(GIRO_MAX) / ang)
		var quebras := PackedVector3Array([inicio, inicio + a * (TOTAL * 0.5)])
		quebras.append(quebras[1] + b * (TOTAL * 0.5))
		var saida := PackedVector3Array([inicio])
		for i in range(1, quebras.size()):
			var q := PhysicsRayQueryParameters3D.create(quebras[i - 1], quebras[i], 1)
			if dono is CollisionObject3D:
				q.exclude = [dono.get_rid()]
			var hit := get_world_3d().direct_space_state.intersect_ray(q)
			if not hit.is_empty() and not (hit.collider as Node).is_in_group(AlvosDeGolpe.GRUPO):
				saida.append(hit.position)
				return saida
			saida.append(quebras[i])
		return saida

	func _inicio() -> Vector3:
		return pes() + Vector3.UP * 1.2 + _a0 * 0.6

	func _passo(dt: float) -> void:
		if not _voando:
			if _previa != null and _lancar_em < 0.0:
				_desenhar_previa()
			if _lancar_em >= 0.0 and t >= _lancar_em:
				_lancar()
			return
		var de := global_position
		var passo := VEL * dt
		while passo > 0.0 and _trecho < _pontos.size() - 1:
			var alvo_ponto := _pontos[_trecho + 1]
			var falta := de.distance_to(alvo_ponto)
			var anda := minf(passo, falta)
			var ate := de.move_toward(alvo_ponto, anda)
			fita(self, de, ate, material_vivo(c1), FITA)
			if _acertar_no_trecho(de, ate):
				global_position = ate
				_fim_do_voo()
				return
			de = ate
			passo -= anda
			if falta - anda <= 0.001:
				_trecho += 1
				if _trecho < _pontos.size() - 1:
					som("snap", de, 1.6)                       # o assobio no cotovelo
		global_position = de
		_apontar()
		if _trecho >= _pontos.size() - 1:
			_fim_do_voo()

	func _acertar_no_trecho(de: Vector3, ate: Vector3) -> bool:
		var no_caminho := alvos_na_linha(de, ate, 0.30 + 0.35)       # 0,30 da ponta + o raio do corpo (a linha é contra o centro)
		if no_caminho.is_empty():
			return false
		var a := o_mais_perto(no_caminho, de)
		var tangente := (ate - de).normalized()
		acertar(a, 100.0)
		empurrar(a, tangente, 2.0)
		estouro(AlvosDeGolpe.centro(a), 0.6, 18, 4.0)
		som("impact", a.global_position, 1.3)
		impacto("L")
		return true

	func _desenhar_previa() -> void:
		for filho in _previa.get_children():
			filho.queue_free()
		var agora: Vector3 = nativa._mira() if nativa != null else mira
		var pts := caminho(_inicio(), _a0, agora)
		var mat: Material = material_vivo(c1, 1.0, 0.35)
		for i in range(1, pts.size()):
			fita(_previa, pts[i - 1], pts[i], mat, 0.07)

	func _lancar() -> void:
		_voando = true
		ocupado_ate = t + 0.25
		pose("akg_vetor", 0.35, 0.06)
		if _previa != null:
			_previa.queue_free()
			_previa = null
		_pontos = caminho(_inicio(), _a0, rumo(_inicio()))
		global_position = _pontos[0]
		_ponta_no = Pecas.ponta(self, c2)
		_apontar()
		som("snap", global_position, 1.1)

	func _apontar() -> void:
		if _trecho < _pontos.size() - 1:
			var rumo := _pontos[_trecho + 1] - global_position
			if rumo.length_squared() > 0.001 and absf(rumo.normalized().y) < 0.99:
				_ponta_no.look_at(global_position + rumo, Vector3.UP)

	func _fim_do_voo() -> void:
		if _ponta_no != null:
			_ponta_no.visible = false
		encerrar(0.3)


# ====================================================================================================== X — COMBO DE DUAS SETAS
## P 0,25 → seta 1 (4 m, 70, empurra 1 m para o lado). Repetir X entre 0,40 e 0,80 → seta 2 em 0,95 (5 m, 110, empurra 2 m), com a mira da repetição.
class ComboDeSetas extends AkumaGolpe:
	var _confirmada := false
	var _etapa := 0
	var _dir2 := Vector3.FORWARD

	func _montar() -> void:
		ocupado_ate = 1.0
		pose("akg_vetor", 0.7, 0.25)

	func repetir() -> bool:
		if _confirmada or t < 0.40 or t > 0.80:
			return false
		_confirmada = true
		_dir2 = rumo(peito())
		ocupado_ate = 1.45
		pose("akg_vetor2", maxf(0.3, 1.3 - t), maxf(0.1, 0.95 - t))
		return true

	func _passo(_dt: float) -> void:
		if _etapa == 0 and t >= 0.25:
			_etapa = 1
			var lado := dir.cross(Vector3.UP).normalized()
			if lado.dot(mira) < -0.01:
				lado = -lado
			_seta(dir, 4.0, 70.0, lado, 1.0, "L", 1.25)
		if _etapa == 1 and _confirmada and t >= 0.95:
			_etapa = 2
			_seta(_dir2, 5.0, 110.0, _dir2, 2.0, "M", 0.9)
			encerrar(0.4)
		elif _etapa == 1 and not _confirmada and t > 0.80:
			encerrar(0.3)

	func _seta(rumo: Vector3, alcance: float, dano: float, empurra_para: Vector3, metros: float, peso: String, tom: float) -> void:
		var de := peito() + rumo * 0.5
		var ate := peito() + rumo * alcance
		var mat: Material = material_vivo(c1)
		var fita_no: MeshInstance3D = fita(self, de, ate, mat, FITA)
		var ponta_no: Node3D = Pecas.ponta(self, c2)
		ponta_no.top_level = true
		ponta_no.global_position = ate
		if absf(rumo.y) < 0.99:
			ponta_no.look_at(ate + rumo, Vector3.UP)
		sumir_em(fita_no, 0.15)
		sumir_em(ponta_no, 0.15)
		som("snap", de, tom)
		var na_frente := alvos_na_linha(de, ate, 0.45 + 0.35)
		if na_frente.is_empty():
			return
		var a := o_mais_perto(na_frente, de)
		acertar(a, dano)
		empurrar(a, empurra_para, metros)
		estouro(AlvosDeGolpe.centro(a), 0.6, 18, 4.0)
		impacto(peso)
