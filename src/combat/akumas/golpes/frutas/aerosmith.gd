extends RefCounted
## AEROSMITH (Stand, LISTA 5 de 24/12/2026, pedido do dono: "Avião com metralhadora e bombas"). Clique Metralha; Z Rasante; X Vola Vola;
## C Linha de Bombas; V Bombardeio; F Carona. Números em `AkumaRegras.GOLPES.aerosmith` (PROVISÓRIOS até o playtest).

static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"M1": return Metralha.new()
		"Z": return Rasante.new()
		"X": return VolaVola.new()
		"C": return LinhaDeBombas.new()
		"V": return Bombardeio.new()
		"F": return Carona.new()
	return null


class Voo extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	const CHUMBO := Color("ffcf6b")
	var _motor: AudioStreamPlayer3D
	var _caindo: Array = []          # [nó, de, até, começa]

	func decolar(com_motor := true) -> void:
		tomar_stand()
		virar_dono(dir)
		var som_motor := SOM_ARMA % "motor"
		if com_motor and DisplayServer.get_name() != "headless" and ResourceLoader.exists(som_motor):
			_motor = AudioStreamPlayer3D.new()
			_motor.stream = load(som_motor)
			_motor.volume_db = -8.0
			_motor.pitch_scale = 1.5
			_motor.unit_size = 9.0
			add_child(_motor)
			_motor.top_level = true
			_motor.play()

	## Leva o avião inteiro (com o nariz) até `para`.
	func voar(para: Vector3, frente: Vector3, dt: float, pressa := 14.0) -> void:
		if com_stand():
			corpo.colocar(corpo.global_position.lerp(para, 1.0 - exp(-pressa * dt)), (-corpo.global_basis.z).slerp(frente.normalized(), minf(1.0, pressa * dt)) if (-corpo.global_basis.z).dot(frente.normalized()) > -0.95 else frente)
			if _motor != null:
				_motor.global_position = corpo.global_position

	## Uma rajada curta das duas metralhadoras até `ate` (só desenho e som).
	func metralhar(ate: Vector3) -> void:
		if not is_instance_valid(corpo):
			return
		corpo.tiro()
		for s in [-0.4, 0.4]:
			var de: Vector3 = corpo.mao() + corpo.global_basis.x * s
			rasto(de, ate + Vector3(rng.randf_range(-0.35, 0.35), rng.randf_range(-0.3, 0.3), rng.randf_range(-0.35, 0.35)), 0.16, CHUMBO, 0.12)
			Prontos.clarao(get_tree(), de, ate - de, 0.6)
		Prontos.bala(get_tree(), ate, (corpo.global_position - ate).normalized(), false, 0.8)
		tocar(SOM_ARMA % "tiro_leve", corpo.global_position, -12.0, rng.randf_range(1.35, 1.55))

	func largar_bomba(de: Vector3, ate: Vector3) -> void:
		var forma := CapsuleMesh.new()
		forma.radius = 0.16
		forma.height = 0.6
		forma.radial_segments = 8
		forma.rings = 2
		var no := AkumaGolpe.malha(self, forma, AkumaGolpe.material_vivo(Color("4b525c"), 1.0))
		no.top_level = true
		no.global_position = de
		_caindo.append([no, de, ate, t])
		tocar(SOM_ARMA % "foguete", de, -12.0, 1.4)

	## Bombas no ar; `true` enquanto alguma não caiu.
	func cair(tempo: float) -> bool:
		for i in range(_caindo.size() - 1, -1, -1):
			var b: Array = _caindo[i]
			var q := clampf((t - float(b[3])) / tempo, 0.0, 1.0)
			var p: Vector3 = (b[1] as Vector3).lerp(b[2], q)
			p.y = lerpf((b[1] as Vector3).y, (b[2] as Vector3).y, q * q)
			(b[0] as Node3D).global_position = p
			if q < 1.0:
				continue
			for a in alvos_perto(b[2], float(g.explode)):
				acertar(a, float(g.dano), b[2], {"atirar": [3.0, 4.0], "de_atirar": b[2]})
			explodir(b[2] + Vector3.UP * 0.4, float(g.explode))
			onda(b[2], float(g.explode), 0.3)
			tocar(SOM_ARMA % "bomba", b[2], -3.0, rng.randf_range(0.95, 1.15))
			impacto("M")
			(b[0] as Node3D).queue_free()
			_caindo.remove_at(i)
		return not _caindo.is_empty()


class Metralha extends Voo:
	var _n := 0

	func mirar_assistido() -> void:
		travar(float(g.alcance), 34.0)

	func _montar() -> void:
		decolar(false)
		pose("akg_vetor", 0.35, 0.08)
		ocupado_ate = 0.2

	func _passo(dt: float) -> void:
		var de := peito()
		var r := rumo(de)
		voar(pes() + dir * 1.1 + Vector3.UP * 2.1, r + Vector3.DOWN * 0.08, dt, 30.0)
		if _n < 3 and t >= 0.10 + _n * 0.07:
			_n += 1
			var ate := de + r * ate_a_parede(de, r, float(g.alcance))
			var a := o_mais_perto(alvos_na_linha(de, ate, float(g.raio)), de)          # a metralha para no primeiro
			if a != null:
				acertar(a, float(g.dano), pes(), {"empurrao": dir * float(g.empurra)})
			var visto := quem_na_linha(de, ate)
			metralhar(visto if visto != Vector3.ZERO else ate)
		if t >= 0.36:
			encerrar(0.05)

	func quem_na_linha(de: Vector3, ate: Vector3) -> Vector3:
		var lista: Array[Node3D] = []
		lista.assign(na_linha_de_todos(de, ate))
		var a := o_mais_perto(lista, de)
		return AlvosDeGolpe.centro(a) if a != null else Vector3.ZERO


## Mergulha por trás do dono e corta o corredor rente ao chão.
class Rasante extends Voo:
	const DESCE := 0.32
	const PASSA := 0.75
	var _longe := 0.0
	var _antes := Vector3.ZERO
	var _prox := 0.0

	func mirar_assistido() -> void:
		travar(float(g.alcance), 34.0)
		extra = {"longe": ate_a_parede(peito(), dir, float(g.alcance))}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		_longe = float(extra.get("longe", g.alcance))
		decolar()
		pose("akg_vetor", 0.6, 0.25)
		ocupado_ate = 0.45

	func _passo(dt: float) -> void:
		if t < DESCE:
			voar(origem - dir * 3.0 + Vector3.UP * 3.4, dir + Vector3.DOWN * 0.7, dt, 12.0)
			return
		var q := clampf((t - DESCE) / PASSA, 0.0, 1.0)
		var p := origem + dir * (_longe * q) + Vector3.UP * lerpf(2.6, 1.15, minf(1.0, q * 5.0))
		voar(p, dir, dt, 45.0)
		if _antes == Vector3.ZERO:
			_antes = origem + Vector3.UP
		for a in alvos_na_linha(_antes, p, float(g.raio)):
			if primeira_vez(a):
				acertar(a, float(g.dano), origem, {"atirar": [4.0, 5.0], "de_atirar": origem})
				impacto("M")
		_antes = p
		if t >= _prox:
			_prox = t + 0.08
			metralhar(chao(p + dir * 3.0 + Vector3.UP * 0.5))
		if q >= 1.0:
			encerrar(0.3)


## Segurar mantém o fogo; a mira acompanha a câmera.
class VolaVola extends Voo:
	const TIQUE := 0.12
	const DURA := 2.0
	var _prox := 0.25
	var _fim := false

	func mirar_assistido() -> void:
		travar(float(g.alcance), 40.0)

	func _montar() -> void:
		decolar()
		pose("akg_vetor", DURA, 0.15)
		ocupado_ate = DURA

	func _canal_voltou(seg: float) -> void:
		_prox -= seg

	func _passo(dt: float) -> void:
		var m := mira_viva()
		if (com_dano or e_dono_local()) and Vector2(m.x, m.z).length() > 0.01:
			mira = mira.slerp(m.normalized(), minf(1.0, 6.0 * dt)).normalized() if mira.dot(m.normalized()) > -0.9 else m.normalized()
			dir = Vector3(mira.x, 0.0, mira.z).normalized()
		voar(pes() + dir * 0.8 + Vector3.UP * 2.3, mira + Vector3.DOWN * 0.06, dt, 20.0)
		var de := peito()
		if t >= _prox and t < DURA - 0.3:
			_prox += TIQUE
			for a in alvos_no_cone(pes(), dir, float(g.alcance), float(g.cone), 3.0):
				acertar(a, float(g.pulso), Vector3.ZERO)
			var perto_ := em_volta(de + dir * float(g.alcance) * 0.5, float(g.alcance) * 0.5)
			var a2 := o_mais_perto(perto_, de)
			metralhar(AlvosDeGolpe.centro(a2) if a2 != null else de + mira * float(g.alcance))
			impacto("L")
		elif t >= DURA - 0.3 and not _fim:          # o último disparo é um foguete
			_fim = true
			atirar_projetil(corpo.mao() if is_instance_valid(corpo) else de, {"vel": rumo(de) * 34.0, "vida": 1.0, "raio": 0.8, "dano": float(g.dano), "guiado": 5.0, "explosao": 3.0,
				"ao_bater": func(onde: Vector3, _a: Node3D) -> void: explodir(onde, 3.0)})
			tocar(SOM_ARMA % "foguete", de, -2.0)
		if _fim and tiros_no_ar() == 0:
			encerrar(0.3)


class LinhaDeBombas extends Voo:
	var _n := 0
	var _ate: PackedVector3Array = []

	func mirar_assistido() -> void:
		travar(float(g.alcance), 34.0)
		extra = {"longe": ate_a_parede(peito(), dir, float(g.alcance))}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		decolar()
		pose("akg_vetor", 0.7, 0.3)
		var longe := float(extra.get("longe", g.alcance))
		for i in int(g.bombas):
			_ate.append(chao(origem + dir * minf(longe, 4.0 + (float(g.alcance) - 4.0) * i / (int(g.bombas) - 1)) + Vector3.UP * 1.5))
		ocupado_ate = 0.5

	func _passo(dt: float) -> void:
		var q := (t - 0.3) / 0.9
		voar(origem + dir * (float(g.alcance) * maxf(q, -0.15) + 1.0) + Vector3.UP * 5.0, dir, dt, 18.0)
		if _n < _ate.size() and t >= 0.35 + _n * 0.2:
			largar_bomba(corpo.global_position if is_instance_valid(corpo) else _ate[_n] + Vector3.UP * 5.0, _ate[_n])
			_n += 1
		if not cair(0.45) and _n >= _ate.size():
			encerrar(0.4)


class Bombardeio extends Voo:
	var _centro := Vector3.ZERO
	var _n := 0

	func mirar_assistido() -> void:
		travar(float(g.alcance), 40.0)

	func _montar() -> void:
		decolar()
		pose("akg_vetor", 0.9, 0.4)
		firmar(0.4)
		_centro = chao_mirado(float(g.alcance))
		if _centro == Vector3.ZERO:
			_centro = pes() + dir * 8.0
		onda(_centro, float(g.raio), 0.8)
		ocupado_ate = 0.8

	func _passo(dt: float) -> void:
		var a := t * 2.6
		var r := float(g.raio) * 0.6
		voar(_centro + Vector3(cos(a) * r, 7.0, sin(a) * r), Vector3(-sin(a), 0.0, cos(a)), dt, 7.0)
		if _n < int(g.bombas) and t >= 0.7 + _n * float(g.dura) / int(g.bombas):
			var b := _n * 2.39996          # ângulo áureo: cobre a área sem sorteio, igual em todas as telas
			var rr := float(g.raio) * sqrt((_n + 0.5) / int(g.bombas)) * 0.85
			var onde := chao(_centro + Vector3(cos(b) * rr, 2.0, sin(b) * rr))
			largar_bomba(onde + Vector3.UP * 7.0, onde)
			_n += 1
		if not cair(0.5) and _n >= int(g.bombas):
			encerrar(0.6)


## O dono agarra o trem de pouso e é levado para a frente e para cima.
class Carona extends Voo:
	var _foi := false

	func _montar() -> void:
		decolar()
		pose("akg_voo", float(g.dura), 0.1)
		ocupado_ate = float(g.dura) * 0.7

	func _passo(dt: float) -> void:
		var m := mira_viva() if e_dono_local() or com_dano else dir
		m.y = 0.0
		if m.length_squared() > 0.01:
			dir = m.normalized()
		voar(pes() + Vector3.UP * 2.35, dir + Vector3.UP * 0.15, dt, 60.0)
		if not _foi:
			_foi = true
			mover(dir * float(g.velocidade) + Vector3.UP * float(g.sobe), float(g.dura), true)
		if t >= float(g.dura):
			encerrar(0.2)
