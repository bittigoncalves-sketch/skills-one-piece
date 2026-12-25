extends RefCounted
## NEKO SABERTIGER (Who's-Who) — prender o ritmo de perto: recuar, picotar com os dedos e morder (plano §6).

const MARFIM := Color(0.95, 0.92, 0.82)
const BRASA := Color(0.62, 0.22, 0.17)


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"Z": return PistolaDeDedo.new()
		"X": return Manchas.new()
		"C": return PistolaDePresas.new()
		"V": return ClaraoDasPresas.new()
	return null


# ====================================================================================================== Z
## Estocada de pressão até 3,5 m (80, lento) e RECUA 0,8 m depois. A parede ou a beira seguram o recuo.
class PistolaDeDedo extends AkumaGolpe:
	var _aberto := false
	var _de := Vector3.ZERO
	var _r := Vector3.FORWARD
	var _pegou := false
	var _recuou := false

	func _montar() -> void:
		ocupado_ate = 0.62
		pose("akg_dedo", 0.62, 0.18)
		transformar(["RightArm"], 0.62)

	func assistencia() -> Dictionary:
		return {"alcance": ALCANCE_MINIMO, "graus": 30.0, "correcao": 10.0}

	func _passo(_dt: float) -> void:
		if not _aberto and t >= 0.18:
			_aberto = true
			_de = peito()
			_r = rumo(_de)
			volume_corredor(_de, _r, ALCANCE_MINIMO, 0.9, 1.1, BRASA, 0.16)
			var fim := ate_a_parede(_de, _r, ALCANCE_MINIMO)
			traco(_de + _r * 0.6, _de + _r * fim, MARFIM, 0.16, 0.09)
			traco(_de + _r * 0.6 + Vector3.UP * 0.12, _de + _r * fim, BRASA, 0.16, 0.04)
			aneis_de_pressao(_de, _r, ALCANCE_MINIMO, 0.45, MARFIM, 0.16)
			som("snap", _de, 0.8)
		if _aberto and not _pegou and t < 0.34:
			var a := o_mais_perto(no_corredor(_de, _r, ALCANCE_MINIMO, 0.9, 1.1), _de)
			if a != null:
				_pegou = true
				acertar(a, 80.0, _de, {"lento": [0.2, 0.5], "atordoar": 0.1})
				estouro(AlvosDeGolpe.centro(a), 0.25, 8, 2.5)
				impacto("L")
		if not _recuou and t >= 0.34:
			_recuou = true
			aproximar(null, 0.8, 0.0, 0.20, -dir)
			traco(pes() + Vector3.UP * 0.1, pes() + Vector3.UP * 0.1 + dir * 0.7, MARFIM, 0.12, 0.08)
			som("whoosh", pes(), 1.1)
		if _recuou and t >= 0.54:
			firmar(0.08)                                  # o recuo para seco: sem deslizar além dos 0,8 m
			encerrar(0.3)


# ====================================================================================================== X
## Segurar: seis perfurações alternadas de 3,5 m (a cada 0,16 s), 24 cada, mira girando devagar. Soltar cancela as que faltam (a PRIMEIRA sai sempre: toque curto não é golpe perdido).
class Manchas extends AkumaGolpe:
	const GOLPES_EM := [0.18, 0.34, 0.50, 0.66, 0.82, 0.98]
	var _dados := 0
	var _solto := false
	var _rumo := Vector3.ZERO
	var _de := Vector3.ZERO
	var _ate_quando := 0.0
	var _pegou := true

	func _montar() -> void:
		ocupado_ate = 1.34
		pose("akg_garras", 1.34, 0.18)
		transformar(["RightArm", "LeftArm"], 1.5)

	func assistencia() -> Dictionary:
		return {"alcance": ALCANCE_MINIMO, "graus": 40.0, "correcao": 10.0}

	func soltar() -> void:
		if _solto:
			return
		_solto = true
		if _dados < GOLPES_EM.size():
			ocupado_ate = maxf(t, float(GOLPES_EM[0])) + 0.36
			pose("akg_dedo", ocupado_ate - t, 0.05)

	func _passo(dt: float) -> void:
		if t >= _ate_quando:                              # a direção só gira ENTRE as perfurações
			var quer := rumo(peito())
			if _rumo == Vector3.ZERO:
				_rumo = quer
			var ang := _rumo.angle_to(quer)
			if ang > 0.001:
				_rumo = _rumo.slerp(quer, minf(1.0, deg_to_rad(60.0) * dt / ang)).normalized()
		while (not _solto or _dados == 0) and _dados < GOLPES_EM.size() and t >= float(GOLPES_EM[_dados]):
			_furar(-1.0 if _dados % 2 == 0 else 1.0)
			_dados += 1
		if not _pegou and t < _ate_quando:
			var a := o_mais_perto(no_corredor(_de, _rumo, ALCANCE_MINIMO, 1.0, 1.2), _de)
			if a != null:
				_pegou = true
				acertar(a, 24.0, _de, {"atordoar": 0.0})
				estouro(AlvosDeGolpe.centro(a), 0.15, 5, 2.0)
				if _dados == GOLPES_EM.size():
					impacto("L")
		if ((_solto and _dados > 0) or _dados >= GOLPES_EM.size()) and t >= _ate_quando:
			encerrar(0.24)

	func _furar(lado: float) -> void:
		_de = peito()
		_ate_quando = t + 0.12
		_pegou = false
		pose("akg_vetor" if lado > 0.0 else "akg_vetor2", 0.15, 0.06)
		var desvio := _rumo.cross(Vector3.UP).normalized() * 0.2 * lado + Vector3.UP * (0.18 if _dados % 3 == 0 else -0.08)
		volume_corredor(_de, _rumo, ALCANCE_MINIMO, 1.0, 1.2, BRASA, 0.12)
		var fim := ate_a_parede(_de, _rumo, ALCANCE_MINIMO)
		traco(_de + desvio + _rumo * 0.6, _de + desvio * 0.3 + _rumo * fim, MARFIM, 0.18, 0.12)
		for k in 3:                                        # as "manchas": pintas ao longo da perfuração
			estouro(_de + desvio * 0.5 + _rumo * minf(1.2 + k * 1.0, fim), 0.05, 1, 0.5)
		# três lâminas paralelas varrendo de cima para baixo, alternando o lado: a rajada se lê como garras
		var corte := _rumo.cross(Vector3.UP).normalized() * 0.55 * lado
		var alvo_ := _de + _rumo * minf(fim, 2.4)
		for k: float in [-1.0, 0.0, 1.0]:
			var desloc := Vector3.UP * 0.24 * k
			traco(alvo_ - corte + Vector3.UP * 0.5 + desloc, alvo_ + desloc, BRASA, 0.2, 0.07)
			traco(alvo_ + desloc, alvo_ + corte - Vector3.UP * 0.45 + desloc, MARFIM, 0.2, 0.07)
		som("snap", _de, 0.9 + 0.06 * _dados)

	func _canal_voltou(seg: float) -> void:
		_dados -= 4
		_ate_quando -= seg


# ====================================================================================================== C
## Um maxilar de ar (Gagan): projétil único, 22 m/s por 17,6 m, 130, para no primeiro que pegar.
class PistolaDePresas extends AkumaGolpe:
	var _feito := false

	func _montar() -> void:
		ocupado_ate = 0.67
		pose("akg_mordida", 0.67, 0.32)
		transformar(["Head"], 0.67)

	func _passo(_dt: float) -> void:
		if not _feito and t >= 0.32:
			_feito = true
			var de := peito() + Vector3.UP * 0.35
			var r := rumo(de)
			var no := Node3D.new()
			no.add_child(FormaZoan.copia(fruta, "Head", 1.2))          # a cabeça de tigre da forma, em ar
			atirar_projetil(de + r * 0.5, {"vel": r * 22.0, "vida": 17.6 / 22.0, "raio": 0.45 + 0.35, "dano": 130.0, "extra": {"atordoar": 0.2}, "visual": no,
				"ao_bater": func(onde: Vector3, alvo: Node3D) -> void:
					som("impact", onde, 1.5)
					if alvo != null:
						empurrar(alvo, r, 1.0)
						impacto("M")})
			som("whoosh", de, 0.9)
			encerrar(0.4)


# ====================================================================================================== V
## Bote com presas endurecidas (Tekkai Kibasen): P 0,40, até 6,4 m em linha reta; o primeiro inimigo/parede encerra. 190. Recebe 75 % durante o bote.
class ClaraoDasPresas extends AkumaGolpe:
	const FIM_DO_BOTE := 0.72
	var _partiu := false
	var _acabou := false

	func _montar() -> void:
		ocupado_ate = 1.32
		pose("akg_cabeca", 1.32, 0.45)
		transformar(["Head", "RightArm", "LeftArm"], 1.4)
		firmar(0.40)

	func _passo(_dt: float) -> void:
		if not _partiu and t >= 0.40:
			_partiu = true
			mover(dir * 20.0, FIM_DO_BOTE - 0.40)
			if com_dano or e_dono_local():
				dono.set_meta("reducao_de_golpe", 0.75)
			som("cannon", pes(), 1.6)
		if not _partiu or _acabou:
			return
		var boca := pes() + Vector3.UP * 1.1
		risco(boca - dir * 0.3, boca - dir * 1.0, BRASA, 0.15)
		var a := o_mais_perto(alvos_na_linha(boca, boca + dir * 0.8, 0.55 + 0.35), boca)
		if a != null:
			acertar(a, 190.0, boca)
			empurrar(a, dir, 2.5, 0.2)
			estouro(AlvosDeGolpe.centro(a), 0.6, 20, 5.0)
			som("impact", AlvosDeGolpe.centro(a), 0.8)
			impacto("M")
		if a != null or t >= FIM_DO_BOTE or not bate_parede(boca, boca + dir * 0.6).is_empty():
			_acabou = true
			firmar(0.60)
			ocupado_ate = t + 0.60
			_largar()
			encerrar(0.3)

	func _largar() -> void:
		if is_instance_valid(dono) and dono.has_meta("reducao_de_golpe"):
			dono.remove_meta("reducao_de_golpe")

	func cancelar() -> void:
		_largar()
		super()

	func _exit_tree() -> void:
		super()
		_largar()
