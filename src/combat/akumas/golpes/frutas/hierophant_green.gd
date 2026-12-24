extends RefCounted
## HIEROPHANT GREEN (Stand, 23/12/2026, pedido do dono: "Esmeraldas e tentáculos"). Clique Chicote; Z Emerald Splash; X Laço; C Nó de Tentáculos;
## V Barreira de 20 Metros; F Cipó Esmeralda. Números em `AkumaRegras.GOLPES.hierophant_green` (PROVISÓRIOS até o playtest).

static var _gema: SphereMesh
static var _mat: StandardMaterial3D


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"M1": return Chicote.new()
		"Z": return Splash.new()
		"X": return Laco.new()
		"C": return No.new()
		"V": return Barreira.new()
		"F": return Cipo.new()
	return null


## Esmeralda lapidada, comprida no sentido do voo (-Z).
static func esmeralda(tamanho := 1.0) -> Node3D:
	if _gema == null:
		_gema = SphereMesh.new()
		_gema.radius = 0.11
		_gema.height = 0.44
		_gema.radial_segments = 6
		_gema.rings = 1
		_mat = StandardMaterial3D.new()
		_mat.albedo_color = Color("22d877")
		_mat.roughness = 0.08
		_mat.metallic_specular = 0.9
		_mat.emission_enabled = true
		_mat.emission = Color("19c465")
		_mat.emission_energy_multiplier = 1.4
	var no := Node3D.new()
	AkumaGolpe.malha(no, _gema, _mat, Vector3.ZERO, Vector3(90, 0, 0))
	no.scale = Vector3.ONE * tamanho
	return no


class Verde extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	const Tentaculo := preload("res://src/combat/akumas/stands/tentaculo.gd")
	const KIT := "res://src/combat/akumas/golpes/frutas/hierophant_green.gd"

	## Em qualquer peer: o alvo que está onde o servidor mirou.
	func alvo_no_ponto(raio := 2.5) -> Node3D:
		return o_mais_perto(em_volta(ponto, raio), ponto) if ponto != Vector3.ZERO else null


class Chicote extends Verde:
	var _fio: MeshInstance3D
	var _bateu := false

	func mirar_assistido() -> void:
		travar(float(g.alcance), 70.0)

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		pose("akg_vetor", 0.32, 0.1)
		corpo.posar("laco", 40.0)
		_fio = Tentaculo.criar(self, 0.075, 0.35)
		_fio.arco = Vector3.UP.cross(dir) * (0.9 if semente % 2 == 0 else -0.9) + Vector3.UP * 0.3
		som("whoosh", Vector3.INF, 1.25)
		ocupado_ate = 0.24

	func _passo(dt: float) -> void:
		levar(ao_lado(0.7, 0.5), dir, dt, 30.0)
		var de := peito()
		var ate := de + rumo(de) * float(g.alcance)
		_fio.ligar(corpo.mao(true), ate)
		_fio.esticar(t / 0.11 if t < 0.16 else 1.0 - (t - 0.16) / 0.16)
		if t >= 0.1 and not _bateu:
			_bateu = true
			for a in alvos_na_linha(de, ate, float(g.raio)):
				acertar(a, float(g.dano), pes(), {"empurrao": dir * float(g.empurra)})
			batida(ate)
			som("snap", ate, 1.2)
		if t >= 0.33:
			encerrar(0.02)


class Splash extends Verde:
	const QUANTAS := 14
	const JUNTA := 0.38
	var _gemas: Array[Node3D] = []
	var _foi := false

	func mirar_assistido() -> void:
		extra = {"travou": travar(float(g.alcance), 45.0)}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		pose("akg_cruz", 0.8, JUNTA)
		firmar(0.45)
		corpo.sequencia([["maos_juntas", JUNTA, 18.0], ["splash", 0.5, 40.0]])
		for i in 6:          # as gemas nascem entre as mãos
			var e: Node3D = load(KIT).esmeralda(0.01)
			add_child(e)
			e.top_level = true
			_gemas.append(e)
		tocar(SOM_PUNHO % "succao", peito(), -6.0, 1.3)
		ocupado_ate = 0.6

	func _passo(dt: float) -> void:
		levar(ao_lado(0.7, 0.35, 0.25), dir, dt)
		var meio: Vector3 = (corpo.mao(true) + corpo.mao(false)) * 0.5 + dir * 0.2
		for i in _gemas.size():
			_gemas[i].visible = not _foi
			_gemas[i].scale = Vector3.ONE * maxf(0.01, t / JUNTA)
			_gemas[i].global_position = meio + Vector3(cos(t * 14.0 + i), sin(t * 14.0 + i), sin(i * 2.0)) * 0.32
		if t >= JUNTA and not _foi:
			_foi = true
			# de perto (menos de 2,5 m das mãos) `rumo` ignora o ponto e as gemas passavam ao lado do alvo travado
			var para := (ponto - meio).normalized() if bool(extra.get("travou", false)) and ponto.distance_to(meio) > 0.4 else rumo(meio)
			var lado := para.cross(Vector3.UP).normalized()
			var cima := lado.cross(para)
			var abre := tan(deg_to_rad(float(g.leque) * 0.5))
			for i in QUANTAS:
				var r := sqrt(float(i) / QUANTAS) * abre
				var ang := i * 2.39996          # espiral áurea: cone cheio, sem buraco nem amontoado
				var v := (para + lado * cos(ang) * r + cima * sin(ang) * r * 0.6).normalized()
				atirar_projetil(meio, {"vel": v * float(g.velocidade) * rng.randf_range(0.9, 1.1), "vida": float(g.alcance) / float(g.velocidade), "raio": float(g.raio),
					"dano": float(g.dano), "visual": load(KIT).esmeralda(rng.randf_range(0.9, 1.5))})
			estouro(meio, 0.8, 30, 9.0)
			tocar(SOM_PUNHO % "expulsao", meio, 0.0, 1.3)
			som("snap", meio, 1.5)
			impacto("M")
		if t >= JUNTA + 0.4:
			encerrar(0.05)

	func _canal_voltou(_seg: float) -> void:
		_foi = false
		corpo.sequencia([["maos_juntas", 0.2, 30.0], ["splash", 0.4, 40.0]])


class Laco extends Verde:
	const CHEGA := 0.22
	var _fios: Array[MeshInstance3D] = []
	var _preso: Node3D
	var _pegou := false

	func mirar_assistido() -> void:
		if not travar(float(g.alcance), 45.0):
			var de := peito()
			ponto = de + rumo(de) * ate_a_parede(de, rumo(de), float(g.alcance))

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		pose("akg_vetor", 1.0, CHEGA)
		firmar(0.7)
		corpo.posar("laco", 34.0)
		for i in 3:
			var f := Tentaculo.criar(self, 0.085, 0.3)
			f.arco = Vector3.UP.rotated(dir, TAU * i / 3.0) * 1.1
			_fios.append(f)
		tocar(SOM_TENTACULO % "Out", peito(), -2.0)
		ocupado_ate = 0.8

	func _passo(dt: float) -> void:
		levar(ao_lado(0.7, 0.45), dir, dt)
		if t >= CHEGA and not _pegou:
			_pegou = true
			_preso = alvo_no_ponto()
			if _preso != null:
				parar(_preso, float(g.prende))
				acertar(_preso, float(g.dano), Vector3.ZERO)
				var volta := (pes() - _preso.global_position) * Vector3(1, 0, 1)
				empurrar(_preso, volta, maxf(0.0, volta.length() - 2.5), 0.4)
				batida(ponto, true)
				tocar(SOM_PUNHO % "captura", ponto, 0.0)
				impacto("M")
		var ate := AlvosDeGolpe.centro(_preso) if is_instance_valid(_preso) else ponto
		var recolhe := CHEGA + (float(g.prende) * 0.7 if _preso != null else 0.1)
		for i in _fios.size():
			_fios[i].ligar(corpo.mao(i % 2 == 0), ate + Vector3.UP * (i - 1) * 0.3)
			_fios[i].esticar(t / CHEGA if t < recolhe else 1.0 - (t - recolhe) / 0.2)
		if t >= recolhe + 0.22:
			encerrar(0.05)


class No extends Verde:
	const NASCE := 0.3
	const BRACOS := 7
	var _chao := Vector3.ZERO
	var _bracos: Array[MeshInstance3D] = []
	var _voltas: Array = []          # [tentáculo, alvo, giro]
	var _prox := NASCE

	func mirar_assistido() -> void:
		var tem := travar(float(g.alcance), 45.0)
		var onde := chao(ponto) if tem else chao_mirado(float(g.alcance))
		extra = {"onde": onde if onde != Vector3.ZERO else chao(pes() + dir * 5.0)}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		_chao = extra.get("onde", pes() + dir * 5.0)
		tomar_stand()
		virar_dono(dir)
		pose("akg_punhos", 0.8, NASCE)
		firmar(0.5)
		corpo.sequencia([["braco_erguido", 0.18, 30.0], ["esmaga", 0.8, 30.0]])
		var raio := float(g.raio)
		for i in BRACOS:
			var a := TAU * i / BRACOS + rng.randf() * 0.4
			var onde := chao(_chao + Vector3(cos(a), 0.3, sin(a)) * raio * rng.randf_range(0.55, 0.9))
			var alto := rng.randf_range(2.6, 3.8)
			var b := Tentaculo.braco_do_pacote(self, onde, alto, -a)
			if b == null:
				b = Tentaculo.criar(self, 0.16, 0.35)
				b.arco = Vector3(cos(a), 0.4, sin(a))
				b.ligar(onde, onde + Vector3(-cos(a) * 1.2, alto, -sin(a) * 1.2))
			_bracos.append(b)
		onda(_chao, raio, NASCE)
		tocar(SOM_TENTACULO % "Activation", _chao, 0.0)
		ocupado_ate = 0.6

	func _passo(dt: float) -> void:
		var fim := NASCE + float(g.prende)
		if t < 1.0:
			levar(ao_lado(0.6), dir, dt)
		var q := clampf((t - NASCE * 0.5) / 0.35, 0.0, 1.0) * clampf((fim + 0.3 - t) / 0.3, 0.0, 1.0)
		for b in _bracos:
			if b.has_method("esticar"):
				b.call("esticar", q)
			else:
				(b.material_override as ShaderMaterial).set_shader_parameter("wpo_collapse_lerp", q)
				b.visible = q > 0.01
		if t >= _prox and t < fim:
			var primeira := _prox <= NASCE
			_prox += 0.5
			for a in em_volta(_chao, float(g.raio)):
				if primeira_vez(a, "no"):
					parar(a, fim - t)
					acertar(a, float(g.dano), Vector3.ZERO)
					_enrolar(a)
				else:
					acertar(a, float(g.pulso), Vector3.ZERO)
			if primeira:
				impacto("F")
				Prontos.poeira(get_tree(), _chao, float(g.raio) * 1.2)
				estouro(_chao, float(g.raio) * 0.5, 24)
				tocar(SOM_TENTACULO % "Explode", _chao, 0.0)
		for v in _voltas:
			if not is_instance_valid(v[1]):
				(v[0] as MeshInstance3D).visible = false
				continue
			var c := AlvosDeGolpe.centro(v[1])
			var ang: float = v[2]
			v[0].arco = Vector3(cos(ang), 0.2, sin(ang)) * 1.5
			v[0].ligar(c + Vector3(cos(ang + 1.6), -0.9, sin(ang + 1.6)) * 0.9, c + Vector3(-cos(ang), 0.45, -sin(ang)) * 0.55)
			v[0].esticar(q)
		if t >= fim + 0.3:
			encerrar(0.05)

	func _enrolar(a: Node3D) -> void:
		if _voltas.size() >= 18:
			return
		for i in 3:
			_voltas.append([Tentaculo.criar(self, 0.1, 0.12), a, TAU * i / 3.0 + rng.randf()])


## A teia: fios finos por toda a cúpula; quem está dentro é preso ao tocar neles e leva esmeraldas de todos os lados.
class Barreira extends Verde:
	const TECE := 0.6
	const FIOS := 18
	const RAJADA := 0.5
	var _centro := Vector3.ZERO
	var _fios: Array[MeshInstance3D] = []
	var _prox := TECE

	func _montar() -> void:
		_centro = pes()
		tomar_stand()
		pose("akg_asa", TECE + 0.4, TECE)
		firmar(TECE)
		corpo.sequencia([["maos_juntas", 0.25, 18.0], ["abre", 1.0, 30.0], ["guarda", 1.0, 8.0]])
		var raio := float(g.raio)
		for i in FIOS:
			var f := Tentaculo.criar(self, 0.075, 0.04)
			f.arco = Vector3.UP * rng.randf_range(0.0, 0.5)
			f.ligar(_na_cupula(raio), _na_cupula(raio))
			_fios.append(f)
		onda(_centro, raio, TECE)
		tocar(SOM_TENTACULO % "Activation", peito(), 1.0, 0.85)
		ocupado_ate = TECE + 0.1

	func _na_cupula(raio: float) -> Vector3:
		var a := rng.randf() * TAU
		var alto := rng.randf_range(0.02, 0.75)
		return _centro + Vector3(cos(a) * sqrt(1.0 - alto * alto), alto * 0.7, sin(a) * sqrt(1.0 - alto * alto)) * raio

	func _passo(dt: float) -> void:
		var raio := float(g.raio)
		var fim := TECE + float(g.dura)
		levar(ao_lado(0.2, 0.8, 0.5), dir, dt, 12.0)
		for i in _fios.size():
			_fios[i].esticar(clampf((t - 0.3 * i / FIOS) / 0.3, 0.0, 1.0) * clampf((fim + 0.3 - t) / 0.3, 0.0, 1.0))
		if t >= _prox and t < fim:
			_prox += RAJADA
			var n := 0
			for a in em_volta(_centro, raio):
				if primeira_vez(a, "fio"):
					parar(a, minf(float(g.prende), 1.2) if e_chefe(a) else float(g.prende))
				acertar(a, float(g.dano), Vector3.ZERO)
				n += 1
				if n <= 6:
					_chover(a, raio)
			if n > 0:
				tocar(SOM_PUNHO % "quebra", _centro + Vector3.UP * 2.0, -6.0, rng.randf_range(1.3, 1.6))
				impacto("L")
		if t >= fim + 0.3:
			encerrar(0.1)

	## Quatro esmeraldas da cúpula até o alvo (só desenho; o dano é o da rajada).
	func _chover(a: Node3D, raio: float) -> void:
		var c := AlvosDeGolpe.centro(a)
		for i in 4:
			var e: Node3D = load(KIT).esmeralda(1.2)
			add_child(e)
			e.top_level = true
			e.global_position = _na_cupula(raio * 0.8) + Vector3.UP * 0.8
			if absf((c - e.global_position).normalized().y) < 0.99:
				e.look_at(c, Vector3.UP)
			var tw := e.create_tween()
			tw.tween_property(e, "global_position", c, 0.16 + 0.03 * i)
			tw.tween_callback(e.queue_free)
		estouro(c, 0.5, 10)


class Cipo extends Verde:
	const LANCA := 0.14
	var _fio: MeshInstance3D
	var _dur := 0.0
	var _puxou := false

	func mirar_assistido() -> void:
		var de := peito()
		var para := rumo(de)
		var livre := ate_a_parede(de, para, float(g.alcance))
		ponto = de + para * livre
		extra = {"longe": maxf(0.0, livre - 0.9)}
		dir = (para * Vector3(1, 0, 1)).normalized() if absf(para.y) < 0.98 else dir

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		_dur = float(extra.get("longe", 0.0)) / float(g.velocidade)
		pose("akg_voo", LANCA + _dur + 0.1, LANCA)
		corpo.posar("laco", 40.0)
		_fio = Tentaculo.criar(self, 0.08, 0.15)
		_fio.arco = Vector3.UP * 0.5
		tocar(SOM_TENTACULO % "Out", peito(), -3.0, 1.2)
		ocupado_ate = LANCA + _dur * 0.6

	func _passo(dt: float) -> void:
		levar(ao_lado(0.3, 0.7, 0.4), dir, dt, 40.0)
		_fio.ligar(peito() + dir * 0.3, ponto)
		_fio.esticar(t / LANCA if t < LANCA + _dur else 1.0 - (t - LANCA - _dur) / 0.12)
		if t >= LANCA and not _puxou:
			_puxou = true
			mover((ponto - peito()).normalized() * float(g.velocidade), _dur, true)
			som("dash")
		if t >= LANCA + _dur + 0.12:
			encerrar(0.05)
