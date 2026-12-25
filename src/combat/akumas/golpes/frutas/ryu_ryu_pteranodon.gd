extends RefCounted
## RYU RYU PTERANODON (King) — asa como lâmina e um voo curto (plano §10). Só Z e X.

const MARFIM := Color(0.93, 0.89, 0.80)
const FERRUGEM := Color(0.82, 0.44, 0.31)


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return ArqueiroImperial.new()
		"X": return FundasImperiais.new()
	return null


class Pecas:
	const PARTES := ["Head", "RightArm", "LeftArm"]        # crista e asas da forma; os braços humanos saem

	## Bate as asas da forma (graus, + = para cima) por cima da pose do braço.
	static func bater(forma: FormaZoan, graus_dir: float, graus_esq: float) -> void:
		if is_instance_valid(forma):
			forma.giro_extra = {"RightArm": Basis(Vector3.BACK, deg_to_rad(-graus_dir)), "LeftArm": Basis(Vector3.BACK, deg_to_rad(graus_esq))}


# ====================================================================================================== Z
## Tankyūdon: abre as asas, voa baixo até 7 m (para a 1,5 m do inimigo) e VARRE uma asa. Só a varrida fere: 170, até 3.
class ArqueiroImperial extends AkumaGolpe:
	const PARTIDA := 0.30
	var _asas: FormaZoan
	var _voando := false
	var _varre_em := -1.0
	var _cortados := 0

	func _montar() -> void:
		ocupado_ate = 1.35
		pose("akg_asa", 1.35, 0.75)
		_asas = transformar(Pecas.PARTES)
		mover(Vector3.UP * 2.0, PARTIDA, true)
		som("whoosh", pes(), 0.5)

	func _passo(_dt: float) -> void:
		var varrida := 0.0 if _varre_em < 0.0 else clampf((t - _varre_em) / 0.15, 0.0, 1.0)
		Pecas.bater(_asas, 25.0 * sin(t * 14.0) if _varre_em < 0.0 else lerpf(35.0, -35.0, varrida), 25.0 * sin(t * 14.0) if _varre_em < 0.0 else 40.0)
		if t < PARTIDA:
			return
		if not _voando:
			_voando = true
			mover(dir * 20.0, 0.35)
		if _varre_em < 0.0:
			var de := pes() + Vector3.UP * 0.9
			var perto := not alvos_no_cone(de, dir, 1.5 + 0.35, 90.0, 1.2).is_empty()
			var parede := not bate_parede(de, de + dir * 0.7).is_empty()
			if t >= PARTIDA + 0.35 or perto or parede:
				_varre_em = t
				firmar(0.65)
				ocupado_ate = t + 0.65
				arco(pes() + Vector3.UP * 1.1, dir, 2.4, 120.0, MARFIM, 0.22, 0.22)
				som("whoosh", pes(), 0.8)
			return
		if t <= _varre_em + 0.15:
			var centro := pes() + Vector3.UP * 0.9
			for a in alvos_no_cone(centro, dir, 2.6 + 0.35, 120.0, 1.0):
				if _cortados < 3 and visivel(centro, a) and primeira_vez(a):
					_cortados += 1
					acertar(a, 170.0, centro)
					empurrar(a, dir.rotated(Vector3.UP, deg_to_rad(40.0)), 3.0, 0.2)
					estouro(AlvosDeGolpe.centro(a), 0.5, 18, 5.0)
					som("impact", AlvosDeGolpe.centro(a), 0.8)
					impacto("M")
		if t >= _varre_em + 0.45:
			Pecas.bater(_asas, 0.0, 0.0)
			encerrar(0.3)


# ====================================================================================================== X
## Barizōdon: sobe 1,8 m e bate as asas três vezes (0,45 / 0,75 / 1,05), dois cortes por batida (32 cada). Deriva lenta; soltar pousa.
class FundasImperiais extends AkumaGolpe:
	const BATIDAS := [0.45, 0.75, 1.05]
	var _asas: FormaZoan
	var _batidas := 0
	var _solto := false
	var _pousando := -1.0
	var _derivado := 0.0

	func _montar() -> void:
		ocupado_ate = 1.75
		pose("akg_voo", 1.75, 0.45)
		_asas = transformar(Pecas.PARTES)
		som("whoosh", pes(), 0.5)

	func soltar() -> void:
		_solto = true

	func _passo(dt: float) -> void:
		mira = mira_viva()
		var h := Vector3(mira.x, 0.0, mira.z)
		if h.length_squared() > 0.001:
			dir = h.normalized()
		var batendo := 0.0
		if _batidas > 0:
			batendo = 40.0 * sin(clampf((t - float(BATIDAS[_batidas - 1])) / 0.3, 0.0, 1.0) * TAU)
		Pecas.bater(_asas, batendo if _batidas % 2 == 1 else batendo * 0.3, batendo if _batidas % 2 == 0 else batendo * 0.3)
		if _pousando >= 0.0:
			if t >= _pousando + 0.40:
				Pecas.bater(_asas, 0.0, 0.0)
				encerrar(0.2)
			return
		var deriva := Vector3.ZERO
		if e_dono_local() and _derivado < 1.8:
			var q: Variant = dono.get("_quadro")
			if q != null:
				deriva = Vector3(q.dir.x, 0.0, q.dir.z).limit_length(1.0) * 2.0
		_derivado += deriva.length() * dt
		mover_continuo(deriva + Vector3.UP * (4.0 if t < 0.45 else 0.0), true)
		while _batidas < 3 and t >= float(BATIDAS[_batidas]) and (not _solto or _batidas == 0):
			_bater_asas()
			_batidas += 1
		if (_solto and _batidas >= 1) or (_batidas >= 3 and t >= 1.35):
			_pousando = t
			ocupado_ate = t + 0.40

	func _bater_asas() -> void:
		var de := peito() + Vector3.UP * 0.2
		if nativa != null and com_dano:
			ponto = nativa.ponto_mirado()
		var r := rumo(de)
		var lado := r.cross(Vector3.UP).normalized()
		for s: float in [-1.0, 1.0]:
			var v := r.rotated(Vector3.UP, deg_to_rad(5.0 * s))
			var no := Node3D.new()
			var anel := TorusMesh.new()
			anel.inner_radius = 0.48
			anel.outer_radius = 0.6
			anel.rings = 16
			anel.ring_segments = 6
			var m := malha(no, anel, material_vivo(MARFIM, 1.2, 0.9), Vector3.ZERO, Vector3(72, 0, 0))     # quase de pé: lê de lado e de trás
			m.scale = Vector3(1.15, 0.5, 0.7)
			var borda := TorusMesh.new()
			borda.inner_radius = 0.6
			borda.outer_radius = 0.74
			var contorno := malha(no, borda, material_vivo(Color(0.82, 0.44, 0.31), 1.2, 0.75), Vector3.ZERO, Vector3(72, 0, 0))
			contorno.scale = m.scale
			risco(de + lado * 0.35 * s, de + lado * 0.35 * s + v * 3.2, MARFIM, 0.18, 0.12)
			atirar_projetil(de + lado * 0.35 * s, {"vel": v * 22.0, "vida": 18.0 / 22.0, "raio": 0.3 + 0.35, "dano": 32.0, "extra": {"atordoar": 0.0}, "visual": no})
		som("snap", de, 0.7)
		if _batidas == 0:
			impacto("L")

	func _canal_voltou(_seg: float) -> void:
		_batidas -= 2


