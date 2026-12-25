extends RefCounted
## SILVER CHARIOT (Stand, lista 5 de 24/12/2026, pedido do dono: "Esgrima veloz"). Clique Estocada; Z Investida do Cavaleiro; X Disparo da Lâmina;
## C Chuva de Estocadas; V Sem Armadura; F Passo de Esgrima. Números em `AkumaRegras.GOLPES.silver_chariot` (PROVISÓRIOS até o playtest).

static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"M1": return Estocada.new()
		"Z": return Investida.new()
		"X": return Disparo.new()
		"C": return Chuva.new()
		"V": return SemArmadura.new()
		"F": return Passo.new()
	return null


## A lâmina solta (ponta em -Z).
static func lamina() -> Node3D:
	var no := Node3D.new()
	var fio := BoxMesh.new()
	fio.size = Vector3(0.05, 0.035, 1.25)
	AkumaGolpe.malha(no, fio, AkumaGolpe.material_vivo(Color("eef6ff"), 1.4))
	return no


class Prata extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	const KIT := "res://src/combat/akumas/golpes/frutas/silver_chariot.gd"
	const ACO := Color("e9f4ff")

	## Risco de uma estocada, da mão até `ate`.
	func fio(ate: Vector3, largura := 0.05) -> void:
		rasto(corpo.mao(true) if is_instance_valid(corpo) else peito(), ate, largura * 5.0, ACO)

	func espada(visivel_: bool) -> void:
		var e: Node3D = corpo.find_child("espada", true, false) if is_instance_valid(corpo) else null
		if e != null:
			e.visible = visivel_


class Estocada extends Prata:
	var _bateu := false

	func mirar_assistido() -> void:
		travar(float(g.alcance) + 0.8, 65.0)

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		pose("akg_vetor", 0.24, 0.08)
		corpo.sequencia([["estocada_arma", 0.03, 60.0], ["estocada", 0.25, 60.0]])
		tocar(SOM_ZA % "fast_metal_whoosh", peito(), -7.0, 1.3)
		ocupado_ate = 0.15

	func _passo(dt: float) -> void:
		levar(ao_lado(1.3, 0.25), dir, dt, 40.0)
		if t >= 0.08 and not _bateu:
			_bateu = true
			var de := peito()
			var ate := de + rumo(de) * float(g.alcance)
			for a in alvos_na_linha(de, ate, float(g.raio)):
				acertar(a, float(g.dano), pes(), {"empurrao": dir * float(g.empurra)})
			fio(ate + Vector3(rng.randf_range(-0.2, 0.2), rng.randf_range(-0.25, 0.25), rng.randf_range(-0.2, 0.2)))
			tocar(SOM_ZA % "sword_slash", ate, -6.0, rng.randf_range(1.15, 1.35))
		if t >= 0.24:
			encerrar(0.02)


## O dono e o Stand atravessam a linha; quem estiver nela é cortado um instante depois.
class Investida extends Prata:
	const SAI := 0.16
	var _dur := 0.0
	var _foi := false
	var _cortes: Array = []
	var _antes := Vector3.ZERO
	var _fecha := -1.0

	func mirar_assistido() -> void:
		travar(float(g.alcance), 45.0)
		extra = {"longe": maxf(0.0, ate_a_parede(peito(), dir, float(g.alcance)) - 0.6)}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		_dur = float(extra.get("longe", g.alcance)) / float(g.velocidade)
		tomar_stand()
		virar_dono(dir)
		pose("akg_vetor", SAI + _dur + 0.2, SAI)
		firmar(SAI)
		corpo.sequencia([["estocada_arma", SAI, 30.0], ["estocada", 0.6, 60.0]])
		ocupado_ate = SAI + _dur + 0.1

	func _passo(dt: float) -> void:
		levar(ao_lado(1.2, 0.2), dir, dt, 60.0)
		if t < SAI:
			return
		if not _foi:
			_foi = true
			_antes = peito()
			atravessar(true, peito() + dir * float(g.alcance) * 0.5, float(g.alcance))
			mover(dir * float(g.velocidade), _dur)
			som("dash")
			tocar(SOM_ZA % "sword_unsheathe_2", peito(), -3.0, 1.2)
		if _fecha < 0.0:
			var agora := peito() + dir * 1.4
			for a in alvos_na_linha(_antes, agora, float(g.raio)):
				if primeira_vez(a):
					_cortes.append(a)
			if t >= SAI + _dur:
				_fecha = t + 0.12
				mover(Vector3.ZERO, 0.05)
				atravessar(false)
				rasto(origem + Vector3.UP * 1.2, agora, 0.7, ACO, 0.4)
		elif t >= _fecha:
			for a in _cortes:
				if is_instance_valid(a):
					acertar(a, float(g.dano), origem, {"atordoar": 0.6})
			for a in na_linha_de_todos(origem + Vector3.UP, peito()):
				var c := AlvosDeGolpe.centro(a)
				Prontos.acerto(get_tree(), c, -dir, ACO, Prontos.Estilo.CRITICO, 1.8)
				for i in 3:
					var v := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized()
					traco(c - v * 1.1, c + v * 1.1, ACO, 0.22, 0.06)
			tocar(SOM_ZA % "sword_slash_hit", peito(), 0.0)
			impacto("F")
			encerrar(0.3)

	func _exit_tree() -> void:
		atravessar(false)
		super()


## O último recurso de Polnareff: a lâmina sai voando e ricocheteia.
class Disparo extends Prata:
	const SOLTA := 0.18
	var _foi := false

	func mirar_assistido() -> void:
		extra = {"travou": travar(float(g.alcance), 35.0)}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		pose("akg_vetor", 0.5, SOLTA)
		corpo.sequencia([["estocada_arma", SOLTA, 30.0], ["estocada", 0.5, 60.0]])
		ocupado_ate = 0.35

	func _passo(dt: float) -> void:
		levar(ao_lado(1.1, 0.25), dir, dt, 30.0)
		if t >= SOLTA and not _foi:
			_foi = true
			espada(false)
			var de := peito() + dir * 1.2
			var para := (ponto - de).normalized() if bool(extra.get("travou", false)) and ponto.distance_to(de) > 0.4 else rumo(de)
			atirar_projetil(de, {"vel": para * float(g.velocidade), "vida": 1.6, "raio": float(g.raio), "dano": float(g.dano), "ricochetes": int(g.ricochetes),
				"perfura": true, "visual": load(KIT).lamina(), "extra": {"atordoar": 0.5}})
			tocar(SOM_ARMA % "ricochete", de, -2.0, 1.4)
			som("cannon", de, 1.9)
			impacto("M")
		if _foi and tiros_no_ar() == 0:
			encerrar(0.2)

	func _exit_tree() -> void:
		espada(true)          # a lâmina volta com o Stand, mesmo se o golpe for cancelado
		super()


## A rajada do THE WORLD com o florete: mais longa, mais rápida e mais estreita.
class Chuva extends "res://src/combat/akumas/golpes/frutas/the_world.gd".Metralhadora:
	func som_da_batida(onde: Vector3) -> void:
		tocar(SOM_ZA % "sword_slash", onde, -9.0, rng.randf_range(1.2, 1.6))
		rasto(peito() + dir * 0.8, onde + dir * 0.8, 0.24, Color("e9f4ff"), 0.16)

	func som_final(onde: Vector3) -> void:
		tocar(SOM_ZA % "sword_slash_hit", onde, 0.0, 0.9)
		rasto(peito(), onde + dir * 3.5, 0.8, Color.WHITE, 0.34)


## A armadura cai e a velocidade vira imagens: sete Chariots cortam tudo em volta do dono.
class SemArmadura extends Prata:
	const SOLTA := 0.55
	const IMAGENS := 5
	const TIQUE := 0.25
	var _copias: Array[Node3D] = []
	var _placas: Array = []
	var _soltou := false
	var _prox := SOLTA + 0.1
	var _fim := false

	func _montar() -> void:
		tomar_stand()
		pose("akg_cruz", SOLTA + 0.3, SOLTA)
		firmar(SOLTA)
		corpo.sequencia([["maos_juntas", SOLTA - 0.05, 16.0], ["abre", 0.4, 50.0]])
		som("charge", Vector3.INF, 1.3)
		ocupado_ate = SOLTA + 0.1

	func _passo(dt: float) -> void:
		var raio := float(g.raio)
		var fim := SOLTA + float(g.dura)
		if t < SOLTA:
			levar(ao_lado(0.8, 0.3, 0.2), dir, dt)
			return
		if not _soltou:
			_soltou = true
			_soltar_placas()
			for i in IMAGENS:
				var c: Node3D = Corpo.criar(self, "silver_chariot")
				_copias.append(c)
			impacto("F")
			onda(pes(), raio, 0.4)
			tocar(SOM_ZA % "metal_armor_clank", peito(), 0.0)
		for p in _placas:
			p[1] += Vector3.DOWN * 12.0 * dt
			(p[0] as Node3D).global_position += p[1] * dt
			(p[0] as Node3D).rotate_x(9.0 * dt)
			(p[0] as Node3D).visible = t < SOLTA + 0.9
		var perto := em_volta(pes(), raio)
		var todos := _copias.duplicate()
		if com_stand():
			todos.append(corpo)
		for i in todos.size():          # cada imagem salta de alvo em alvo; sem alvo, corre em volta do dono
			var passo := int(t / 0.14) + i * 3
			var ang := float(hash(passo * 17 + i)) * 0.001
			var volta := Vector3(cos(ang), 0, sin(ang))
			var centro: Vector3 = pes() + volta * raio * 0.55
			var olha := -volta
			if not perto.is_empty():
				var a: Node3D = perto[passo % perto.size()]
				centro = AlvosDeGolpe.centro(a) * Vector3(1, 0, 1) + Vector3.UP * (AlvosDeGolpe.centro(a).y - 0.95) + volta * 1.7
			todos[i].visible = t < fim
			todos[i].colocar(centro, olha)
			todos[i].posar("estocada" if passo % 2 == 0 else "estocada_arma", 60.0)
		if t >= _prox and t < fim:
			_prox += TIQUE
			for a in perto:
				acertar(a, float(g.pulso), Vector3.ZERO)
				parar(a, 0.45)
				var c := AlvosDeGolpe.centro(a)
				Prontos.acerto(get_tree(), c, Vector3.UP, ACO, Prontos.Estilo.FAISCA, 1.2)
				for i in 2:
					var v := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.7, 0.7), rng.randf_range(-1, 1)).normalized()
					traco(c - v * 1.3, c + v * 1.3, ACO, 0.16, 0.05)
			tocar(SOM_ZA % "sword_slash", pes(), -8.0, rng.randf_range(1.2, 1.6))
		if t >= fim and not _fim:
			_fim = true
			corpo.visible = true
			for a in perto:
				acertar(a, float(g.dano), pes(), {"atirar": [5.0, 4.0], "de_atirar": pes()})
				var c := AlvosDeGolpe.centro(a)
				traco(c + Vector3(-1.8, 1.2, 0), c + Vector3(1.8, -1.2, 0), Color.WHITE, 0.3, 0.12)
				traco(c + Vector3(1.8, 1.2, 0), c + Vector3(-1.8, -1.2, 0), Color.WHITE, 0.3, 0.12)
			tocar(SOM_ZA % "sword_clash_1", pes(), 0.0, 0.8)
			impacto("F")
			encerrar(0.35)

	func _soltar_placas() -> void:
		var forma := BoxMesh.new()
		forma.size = Vector3(0.24, 0.30, 0.06)
		for i in 14:
			var a := TAU * i / 14.0
			var no := AkumaGolpe.malha(self, forma, AkumaGolpe.material_vivo(Color("b9c4d0"), 0.4))
			no.top_level = true
			no.global_position = corpo.global_position + Vector3(cos(a) * 0.3, 0.6 + 0.1 * i, sin(a) * 0.3)
			no.rotation = Vector3(a, a * 2.0, 0)
			_placas.append([no, Vector3(cos(a) * 6.0, rng.randf_range(2.0, 5.5), sin(a) * 6.0)])


class Passo extends Prata:
	var _dur := 0.0
	var _foi := false

	func mirar_assistido() -> void:
		var v: Vector3 = dono.velocity if dono is CharacterBody3D else Vector3.ZERO          # para onde o dono anda; parado, para a frente
		v.y = 0.0
		if v.length() > 1.0:
			dir = v.normalized()
		extra = {"longe": maxf(0.0, ate_a_parede(peito(), dir, float(g.alcance)) - 0.6)}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		_dur = float(extra.get("longe", 0.0)) / float(g.velocidade)
		tomar_stand()
		corpo.posar("estocada", 60.0)
		pose("akg_voo", _dur + 0.1, 0.05)
		som("dash", Vector3.INF, 1.4)
		ocupado_ate = _dur * 0.7

	func _passo(dt: float) -> void:
		levar(ao_lado(0.6, 0.6), dir, dt, 60.0)
		if not _foi:
			_foi = true
			mover(dir * float(g.velocidade), _dur)
		if t >= _dur:
			mover(Vector3.ZERO, 0.05)
			traco(origem + Vector3.UP * 0.9, pes() + Vector3.UP * 0.9, ACO, 0.25, 0.10)
			encerrar(0.3)
