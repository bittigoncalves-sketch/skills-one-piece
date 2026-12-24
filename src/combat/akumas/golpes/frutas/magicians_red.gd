extends RefCounted
## MAGICIAN'S RED (Stand, lista 5 de 24/12/2026, pedido do dono: "Manipulação de fogo"). Clique Garra em Chamas; Z Crossfire Hurricane; X Red Bind;
## C Crossfire Hurricane Special; V Inferno do Mago; F Detector de Vida. Números em `AkumaRegras.GOLPES.magicians_red` (PROVISÓRIOS até o playtest).

const FOGO := "res://src/combat/akumas/stands/fogo_de_stand.gd"
static var _mats := {}


static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"M1": return Garra.new()
		"Z": return Ankh.new()
		"X": return Amarra.new()
		"C": return Especial.new()
		"V": return Inferno.new()
		"F": return Detector.new()
	return null


static func brasa(clara := false) -> StandardMaterial3D:
	if not _mats.has(clara):
		_mats[clara] = AkumaGolpe.material_vivo(Color("ffd35a") if clara else Color("ff6a14"), 1.8)
	return _mats[clara]


## Labareda: cone aberto com fogo em blocos subindo. Origem na base.
static func labareda(raio := 0.5, alto := 1.6, fase := 0.0) -> MeshInstance3D:
	var forma := CylinderMesh.new()
	forma.top_radius = raio * 0.45
	forma.bottom_radius = raio
	forma.height = alto
	forma.radial_segments = 10
	forma.rings = 1
	forma.cap_top = false
	forma.cap_bottom = false
	var mat := ShaderMaterial.new()
	mat.shader = load("res://src/combat/akumas/stands/chama_de_stand.gdshader")
	mat.set_shader_parameter("fase", fase)
	var mi := MeshInstance3D.new()
	mi.mesh = forma
	mi.material_override = mat
	mi.position.y = alto * 0.5
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## A cruz ansata de fogo, em pé e de frente para o voo (-Z).
static func ankh(tamanho := 1.0) -> Node3D:
	var no := Node3D.new()
	var alca := TorusMesh.new()
	alca.inner_radius = 0.17
	alca.outer_radius = 0.33
	alca.rings = 10
	alca.ring_segments = 6
	var haste := BoxMesh.new()
	haste.size = Vector3(0.18, 0.78, 0.16)
	var braco := BoxMesh.new()
	braco.size = Vector3(0.80, 0.18, 0.16)
	AkumaGolpe.malha(no, alca, brasa(true), Vector3(0, 0.42, 0), Vector3(90, 0, 0))
	AkumaGolpe.malha(no, haste, brasa(), Vector3(0, -0.30, 0))
	AkumaGolpe.malha(no, braco, brasa(), Vector3(0, 0.08, 0))
	load(FOGO).acender(no, Vector3(0, -0.35, 0.1), "pequena", 1.1)
	no.scale = Vector3.ONE * tamanho
	return no


class Fogo extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	const KIT := "res://src/combat/akumas/golpes/frutas/magicians_red.gd"

	const Labareda := preload("res://src/combat/akumas/stands/fogo_de_stand.gd")
	const SOM_FOGO := "res://assets/audio/terceiros/soundza/%s.wav"

	func chama_em(onde: Vector3, tipo: String, escala: float, dura: float) -> void:
		Labareda.acender(self, onde, tipo, escala, dura)


class Garra extends Fogo:
	var _bateu := false

	func mirar_assistido() -> void:
		travar(float(g.alcance) + 1.0, 70.0)

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		pose("akg_vetor", 0.32, 0.1)
		corpo.sequencia([["arma_d", 0.05, 42.0], ["soco_" + ("d" if semente % 2 == 0 else "e"), 0.3, 40.0]])
		som("whoosh", Vector3.INF, 0.9)
		ocupado_ate = 0.24

	func _passo(dt: float) -> void:
		levar(ao_lado(1.5, 0.3), dir, dt, 34.0)
		if t >= 0.12 and not _bateu:
			_bateu = true
			for a in alvos_no_cone(pes(), dir, float(g.alcance), 85.0):
				acertar(a, float(g.dano), pes(), {"empurrao": dir * float(g.empurra)})
			chama_em(pes() + dir * 2.4 + Vector3.UP * 0.6, "media", 0.8, 0.3)
			batida(peito() + dir * 2.4)
			tocar(SOM_FOGO % "fire_magic_fireball", peito() + dir * 2.2, -8.0, 1.5)
		if t >= 0.35:
			encerrar(0.8)


## Um ankh de fogo que persegue de leve e estoura.
class Ankh extends Fogo:
	const SOLTA := 0.3
	var _foi := false
	var _na_mao: Node3D

	func mirar_assistido() -> void:
		extra = {"travou": travar(float(g.alcance), 40.0)}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		pose("akg_cruz", 0.7, SOLTA)
		firmar(0.35)
		corpo.sequencia([["bracos_cruzados", SOLTA, 26.0], ["splash", 0.5, 42.0]])
		_na_mao = load(KIT).ankh(0.1)
		add_child(_na_mao)
		_na_mao.top_level = true
		ocupado_ate = 0.5

	func _passo(dt: float) -> void:
		levar(ao_lado(0.8, 0.4, 0.2), dir, dt)
		var de := peito() + dir * 1.7 + Vector3.UP * 0.2
		if not _foi:
			AkumaGolpe.apontar(_na_mao, de, dir)
			_na_mao.scale = Vector3.ONE * (0.1 + 1.1 * minf(t / SOLTA, 1.0))
		if t >= SOLTA and not _foi:
			_foi = true
			_na_mao.visible = false
			var para := (ponto - de).normalized() if bool(extra.get("travou", false)) and ponto.distance_to(de) > 0.4 else rumo(de)
			atirar_projetil(de, {"vel": para * float(g.velocidade), "vida": float(g.alcance) / float(g.velocidade), "raio": float(g.raio), "guiado": 1.6,
				"explosao": float(g.explosao), "dano": float(g.dano), "visual": load(KIT).ankh(1.3), "extra": {"empurrao": dir * 4.0}, "ao_bater": _estourou})
			tocar(SOM_FOGO % "fire_magic_fireball", de, -2.0)
			impacto("M")
		if t >= 0.6 and tiros_no_ar() == 0:
			encerrar(1.3)

	func _estourou(onde: Vector3, _a: Node3D) -> void:
		var piso := chao(onde)
		for i in 5:
			chama_em(piso + Vector3(cos(TAU * i / 5.0), 0, sin(TAU * i / 5.0)) * float(g.explosao) * 0.5, "media" if i > 0 else "grande", 1.0, 0.6)
		tocar(SOM_FOGO % "fireball_spell_burst", onde, 0.0)
		onda(onde, float(g.explosao), 0.35)
		Prontos.fogo(get_tree(), onde, float(g.explosao) * 0.5)
		impacto("F")


## Cordas de fogo: prendem e queimam.
class Amarra extends Fogo:
	const CHEGA := 0.22
	var _aneis: Array[MeshInstance3D] = []
	var _preso: Node3D
	var _pegou := false
	var _prox := CHEGA + 0.4

	func mirar_assistido() -> void:
		if not travar(float(g.alcance), 45.0):
			var de := peito()
			ponto = de + rumo(de) * ate_a_parede(de, rumo(de), float(g.alcance))

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		pose("akg_vetor", 0.8, CHEGA)
		firmar(0.4)
		corpo.posar("laco", 34.0)
		som("whoosh", Vector3.INF, 0.7)
		ocupado_ate = 0.5

	func _passo(dt: float) -> void:
		if t < 0.7:
			levar(ao_lado(0.8, 0.45), dir, dt)
		if t < CHEGA:
			traco(corpo.mao(true), corpo.mao(true).lerp(ponto, t / CHEGA), Color("ff7a1c"), 0.12, 0.10)
		elif not _pegou:
			_pegou = true
			_preso = o_mais_perto(em_volta(ponto, 2.5), ponto)
			if _preso == null:
				estouro(ponto, 0.6, 14)
				encerrar(0.3)
				return
			parar(_preso, float(g.prende))
			acertar(_preso, float(g.dano), Vector3.ZERO)
			var forma := TorusMesh.new()
			forma.inner_radius = 0.62
			forma.outer_radius = 0.76
			forma.rings = 14
			forma.ring_segments = 5
			for i in 3:
				var anel := AkumaGolpe.malha(self, forma, load(KIT).brasa(i == 1))
				anel.top_level = true
				_aneis.append(anel)
			som("impact", ponto, 1.2)
			impacto("M")
		if _preso == null:
			return
		var fim := CHEGA + float(g.prende)
		if is_instance_valid(_preso):
			var c := AlvosDeGolpe.centro(_preso)
			var aperto := 1.0 + 1.6 * maxf(0.0, 1.0 - (t - CHEGA) / 0.18)
			for i in _aneis.size():
				_aneis[i].global_transform = Transform3D(Basis.from_euler(Vector3(0.35 * (i - 1), t * 5.0 + i * 2.0, 0.3 * (i - 1))).scaled(Vector3.ONE * aperto), c + Vector3.UP * (i - 1) * 0.42)
			if t >= _prox and t < fim:
				_prox += 0.4
				acertar(_preso, float(g.pulso), Vector3.ZERO)
				chama_em(c + Vector3.DOWN * 0.8, "media", 0.8, 0.35)
		if t >= fim or not is_instance_valid(_preso):
			for a in _aneis:
				a.visible = false
			encerrar(1.0)


## Seis ankhs abrem em leque, contornam e fecham no alvo.
class Especial extends Fogo:
	const QUANTOS := 6
	const SOLTA := 0.45
	var _foram := 0

	func mirar_assistido() -> void:
		extra = {"travou": travar(float(g.alcance), 50.0)}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		pose("akg_asa", 1.1, SOLTA)
		firmar(0.7)
		corpo.sequencia([["maos_juntas", 0.3, 18.0], ["abre", 0.9, 34.0]])
		chama_em(pes() + dir * 0.8, "grande", 0.9, 0.7)
		ocupado_ate = 0.85

	func _passo(dt: float) -> void:
		levar(ao_lado(0.8, 0.3, 0.4), dir, dt)
		while _foram < QUANTOS and t >= SOLTA + _foram * 0.07:
			var ang := (float(_foram) / (QUANTOS - 1) - 0.5) * deg_to_rad(150.0)
			_foram += 1
			var de := peito() + dir * 1.2 + Vector3.UP * 0.5
			var v := (dir.rotated(Vector3.UP, ang) + Vector3.UP * 0.25 * cos(ang)).normalized()
			var p := atirar_projetil(de, {"vel": v * float(g.velocidade), "vida": 2.6, "raio": float(g.raio), "explosao": float(g.explosao), "dano": float(g.dano),
				"visual": load(KIT).ankh(0.85), "ao_bater": _estourou})
			p["meta"] = ponto if bool(extra.get("travou", false)) else peito() + rumo(peito()) * float(g.alcance) * 0.7
			tocar(SOM_FOGO % "fire_magic_fireball", de, -7.0, 1.3)
		for p in _tiros:          # primeiro abrem, depois fecham no ponto travado
			if float(p.idade) > 0.18:
				var quer := (p.meta as Vector3) - (p.pos as Vector3)
				var alvo_vivo := _mais_perto(p.meta, 4.0)
				if alvo_vivo != null:
					quer = AlvosDeGolpe.centro(alvo_vivo) - (p.pos as Vector3)
				if quer.length() < 0.8 and alvo_vivo == null:
					p.vida = 0.0
				elif quer.length() > 0.05:
					p.vel = (p.vel as Vector3).normalized().slerp(quer.normalized(), minf(1.0, 9.0 * dt)).normalized() * float(g.velocidade)
		if t >= 1.1:
			devolver_stand()
		if _foram >= QUANTOS and tiros_no_ar() == 0 and t >= 1.1:
			encerrar(1.2)

	func _estourou(onde: Vector3, _a: Node3D) -> void:
		chama_em(onde + Vector3.DOWN * 0.6, "media", 1.0, 0.4)
		tocar(SOM_FOGO % "fireball_spell_burst", onde, -6.0, 1.2)
		impacto("L")


## Anéis de labaredas que crescem até o raio e queimam quem fica dentro.
class Inferno extends Fogo:
	const SOBE := 0.6
	const ANEIS := 4
	var _centro := Vector3.ZERO
	var _aneis := 0
	var _prox := SOBE

	func _montar() -> void:
		_centro = pes()
		tomar_stand()
		pose("akg_asa", SOBE + 0.5, SOBE)
		firmar(SOBE)
		corpo.sequencia([["bracos_cruzados", 0.35, 18.0], ["braco_erguido", 0.6, 30.0], ["abre", 2.0, 14.0]])
		onda(_centro, float(g.raio), SOBE)
		som("charge", Vector3.INF, 0.8)
		ocupado_ate = SOBE + 0.2

	func _passo(dt: float) -> void:
		var raio := float(g.raio)
		var fim := SOBE + float(g.dura)
		levar(ao_lado(0.2, 0.8, 0.6), dir, dt, 12.0)
		while _aneis < ANEIS and t >= SOBE + _aneis * 0.12:
			_aneis += 1
			var r := raio * _aneis / ANEIS * 0.94
			var n := 1 + _aneis * 2          # chão em chamas com vãos: o dono precisa enxergar a luta
			for i in n:
				var a := TAU * i / n + _aneis * 0.7
				var onde := chao(_centro + Vector3(cos(a), 0, sin(a)) * r + Vector3.UP * 0.3)
				chama_em(onde, "grande" if _aneis == ANEIS else ("media" if i % 2 == 0 else "chao"), 1.3, fim - t)
			tremor(0.2, 0.2)
		if t >= _prox and t < fim:
			var primeira := _prox <= SOBE
			_prox += 0.5
			for a in em_volta(_centro, raio):
				acertar(a, float(g.dano) if primeira_vez(a, "inferno") else float(g.pulso), Vector3.ZERO, {"lento": [0.55, 0.7]})
			if primeira:
				impacto("F")
				Prontos.poeira(get_tree(), _centro, raio * 1.3)
				estouro(_centro + Vector3.UP, raio * 0.5, 30, 12.0)
				tocar(SOM_FOGO % "fireball_spell_burst", _centro, 3.0, 0.7)
				tocar("res://assets/audio/terceiros/vefects_fogo/SFX_FireMedium_L.wav", _centro, 2.0)
		if t >= fim + 0.2:
			encerrar(0.8)


## Seis chamas apontam os vivos em volta, mesmo atrás de parede. Só o dono vê.
class Detector extends Fogo:
	var _marcas_de_vida := {}          # alvo -> Sprite3D
	var _prox := 0.0

	func _montar() -> void:
		tomar_stand()
		pose("akg_cruz", 0.5, 0.2)
		corpo.sequencia([["maos_juntas", 0.3, 24.0], ["abre", 0.4, 24.0]])
		for i in 6:
			var a := TAU * i / 6.0
			chama_em(pes() + Vector3(cos(a), 0.2, sin(a)) * 1.3, "pequena", 0.7, 0.7)
		som("charge", Vector3.INF, 1.5)
		ocupado_ate = 0.3

	func _passo(dt: float) -> void:
		if t < 0.7:
			levar(ao_lado(0.5, 0.6), dir, dt)
		else:
			devolver_stand()
		if t >= _prox and e_dono_local():
			_prox = t + 0.25
			var vistos := em_volta(pes(), float(g.raio))
			for a in vistos:
				if not _marcas_de_vida.has(a):
					_marcas_de_vida[a] = _marca()
			for a in _marcas_de_vida.keys():
				if not is_instance_valid(a) or not (a in vistos):
					(_marcas_de_vida[a] as Node3D).queue_free()
					_marcas_de_vida.erase(a)
		for a in _marcas_de_vida:
			if is_instance_valid(a):
				(_marcas_de_vida[a] as Node3D).global_position = AlvosDeGolpe.centro(a) + Vector3.UP * (1.7 + 0.12 * sin(t * 6.0))
		if t >= float(g.dura):
			encerrar(0.0)

	func _marca() -> MeshInstance3D:
		var forma := SphereMesh.new()          # losango: gota de chama
		forma.radius = 0.24
		forma.height = 0.85
		forma.radial_segments = 4
		forma.rings = 1
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color("ff8a2a")
		mat.no_depth_test = true
		mat.render_priority = 20
		var m := AkumaGolpe.malha(self, forma, mat)
		m.top_level = true
		return m
