extends RefCounted
## STAR PLATINUM (Stand, lista 5 de 24/12/2026, pedido do dono: "Força e velocidade"). Clique Ora!; Z Star Finger; X ORA ORA ORA; C Inalação e Soco Meteoro;
## V Star Platinum: O Mundo; F Salto Estrelar. Rajada e tempo parado são os do THE WORLD com números próprios (PROVISÓRIOS até o playtest).

static func novo(tecla: String) -> AkumaGolpe:
	match tecla:
		"M1": return Ora.new()
		"Z": return Dedo.new()
		"X": return OraOra.new()
		"C": return Inalar.new()
		"V": return Mundo.new()
		"F": return Salto.new()
	return null


class Ora extends "res://src/combat/akumas/golpes/frutas/the_world.gd".Muda:
	pass


class OraOra extends "res://src/combat/akumas/golpes/frutas/the_world.gd".Metralhadora:
	const VIOLETA := Color("b79cff")

	func som_da_batida(onde: Vector3) -> void:
		tocar(SOM_ARMA % "soco", onde, -9.0, rng.randf_range(1.05, 1.3))
		rasto(peito() + dir * 0.7, onde + dir * 0.5, 0.5, VIOLETA, 0.18)

	func som_final(onde: Vector3) -> void:
		tocar(SOM_ARMA % "soco_final", onde, 2.0)
		rasto(peito(), onde + dir * 2.0, 1.3, VIOLETA, 0.35)


## Dois dedos que se esticam num piscar e furam a linha.
class Dedo extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	const SAI := 0.22
	const ESTICA := 0.07
	var _dedos: Array[MeshInstance3D] = []
	var _longe := 0.0
	var _bateu := false

	func mirar_assistido() -> void:
		var tem := travar(float(g.alcance), 35.0)
		var de := peito()
		var para := (ponto - de).normalized() if tem and ponto.distance_to(de) > 0.4 else rumo(de)
		extra = {"para": para, "longe": ate_a_parede(de, para, float(g.alcance))}

	func dados_extras() -> Dictionary:
		return extra

	func _montar() -> void:
		_longe = float(extra.get("longe", g.alcance))
		tomar_stand()
		virar_dono(dir)
		pose("akg_vetor", 0.6, SAI)
		firmar(0.35)
		corpo.sequencia([["arma_d", SAI - 0.04, 30.0], ["laco", 0.6, 60.0]])
		var forma := BoxMesh.new()
		forma.size = Vector3(0.17, 0.17, 1.0)
		for i in 2:
			var m := AkumaGolpe.malha(self, forma, AkumaGolpe.material_vivo(Color("b9a2f5") if i == 0 else Color("9d84de"), 1.2))
			m.top_level = true
			m.visible = false
			_dedos.append(m)
		ocupado_ate = 0.42

	func _passo(dt: float) -> void:
		levar(ao_lado(0.9, 0.3), dir, dt, 34.0)
		if t < SAI:
			return
		var para: Vector3 = extra.get("para", dir)
		var ate := peito() + para * _longe
		var q := clampf((t - SAI) / ESTICA, 0.0, 1.0) * clampf((SAI + 0.42 - t) / 0.12, 0.0, 1.0)
		var mao: Vector3 = corpo.mao(true)
		for i in 2:
			var ponta := mao.lerp(ate, q)
			_dedos[i].visible = mao.distance_to(ponta) > 0.1
			if _dedos[i].visible:
				AkumaGolpe.apontar(_dedos[i], (mao + ponta) * 0.5 + Vector3.UP * (i - 0.5) * 0.19, (ponta - mao).normalized())
				_dedos[i].scale.z = mao.distance_to(ponta)
		if t >= SAI + ESTICA and not _bateu:
			_bateu = true
			for a in alvos_na_linha(peito(), ate, float(g.raio)):
				parar(a, 0.6)
				acertar(a, float(g.dano), pes(), {"empurrao": dir * float(g.empurra)})
			if not com_dano:
				for a in na_linha_de_todos(peito(), ate):
					Aviso.mostrar(a, 0.6)
			batida(ate, true)
			rasto(peito(), ate, 0.6, Color("b79cff"), 0.3)
			tocar(SOM_PUNHO % "punho_pesado", ate, 0.0, 1.35)
			impacto("F")
		if t >= SAI + 0.45:
			encerrar(0.05)


## Puxa o ar (e quem está na frente) com o peito e devolve um soco só.
class Inalar extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	const PUXA := 0.2
	var _prox := PUXA
	var _bateu := false

	func _montar() -> void:
		tomar_stand()
		virar_dono(dir)
		pose("akg_asa", PUXA + float(g.dura), PUXA)
		firmar(PUXA + float(g.dura) + 0.2)
		corpo.posar("inala", 14.0)
		tocar(SOM_PUNHO % "succao", peito(), 2.0, 0.8)
		ocupado_ate = PUXA + float(g.dura) + 0.35

	func _passo(dt: float) -> void:
		var solta := PUXA + float(g.dura)
		levar(ao_lado(1.0, 0.3), dir, dt)
		if t >= _prox and t < solta - 0.05:
			_prox += 0.1
			for a in alvos_no_cone(pes(), dir, float(g.alcance), float(g.cone), 4.0):
				var v := (pes() + dir * 2.4 - a.global_position) * Vector3(1, 0, 1)
				if v.length() > 0.4:
					empurrar(a, v.normalized(), minf(v.length(), float(g.puxa) * 0.1), 0.1)
				if primeira_vez(a, "ar", 0.4):
					parar(a, 0.6)
			for i in 3:          # riscos de ar entrando
				var ang := deg_to_rad(rng.randf_range(-0.5, 0.5) * float(g.cone))
				var longe := peito() + dir.rotated(Vector3.UP, ang) * rng.randf_range(5.0, float(g.alcance)) + Vector3.UP * rng.randf_range(-0.8, 1.6)
				traco(longe, longe.lerp(peito() + dir, 0.4), Color("e8e2ff"), 0.14, 0.05)
		if t >= solta - 0.12 and not _bateu and _prox < 90.0:
			_prox = 99.0
			corpo.sequencia([["arma_d", 0.08, 40.0], ["soco_d", 0.5, 60.0]])
		if t >= solta + 0.06 and not _bateu:
			_bateu = true
			var onde := peito() + dir * 2.6
			for a in alvos_no_cone(pes(), dir, float(g.soco), 110.0, 3.0):
				acertar(a, float(g.dano), pes(), {"atirar": [float(g.empurra), 5.0], "de_atirar": pes()})
			batida(onde, true)
			onda(pes() + dir * 2.4, 4.5, 0.4)
			tremor(0.45, 0.3)
			tocar(SOM_PUNHO % "punho_gigante", onde, 3.0)
			tocar(SOM_ARMA % "soco_final", onde, 0.0, 0.8)
			impacto("F")
		if t >= solta + 0.4:
			encerrar(0.05)


## O tempo para por menos tempo que o do DIO, e o Stand passa esse tempo socando.
class Mundo extends "res://src/combat/akumas/golpes/frutas/the_world.gd".TempoParado:
	var _soco := 0.0

	func _cercar(a: Node3D) -> void:
		_paradas.append([null, a, Vector3.ZERO])          # sem facas: os socos guardados caem quando o tempo volta

	func _passo(dt: float) -> void:
		super(dt)
		if t < GRITO + 0.25 or t >= GRITO + float(g.dura) or _paradas.is_empty() or not com_stand():
			if corpo._rajada > 0.0 and com_stand():
				corpo.rajada(0.0)
			return
		var vivos := _paradas.filter(func(p: Array) -> bool: return is_instance_valid(p[1]))
		if vivos.is_empty():
			return
		var a: Node3D = vivos[int((t - GRITO) / 0.45) % vivos.size()][1]
		var c := AlvosDeGolpe.centro(a)
		var v := (c - pes()) * Vector3(1, 0, 1)
		var para := v.normalized() if v.length() > 0.1 else dir
		if corpo._rajada <= 0.0:
			corpo.rajada(1.6)
		corpo.colocar(Vector3(c.x, c.y - 0.95, c.z) - para * 1.9, para)
		_soco -= dt
		if _soco <= 0.0:
			_soco = 0.12
			batida(c + Vector3(rng.randf_range(-0.4, 0.4), rng.randf_range(-0.4, 0.5), rng.randf_range(-0.4, 0.4)))
			tocar(SOM_PUNHO % ("tp_soco_%d" % rng.randi_range(1, 3)), c, -6.0, rng.randf_range(0.8, 0.95))


class Salto extends "res://src/combat/akumas/stands/tecnica_de_stand.gd":
	var _foi := false
	var _caiu := false

	func _montar() -> void:
		tomar_stand()
		pose("akg_voo", 0.7, 0.1)
		corpo.posar("esmaga", 40.0)
		ocupado_ate = 0.3

	func _passo(dt: float) -> void:
		levar(ao_lado(0.1, 0.6, 0.1), dir, dt, 40.0)
		if t >= 0.08 and not _foi:
			_foi = true
			onda(pes(), 2.4, 0.3)
			estouro(pes(), 0.8, 20)
			tocar(SOM_PUNHO % "expulsao", pes(), -2.0, 1.2)
			mover(dir * float(g.velocidade) + Vector3.UP * float(g.sobe), float(g.dura), true)
		if t > float(g.dura) + 0.1 and not _caiu and (no_chao() or t > 3.0):
			_caiu = true
			if t <= 3.0:
				corpo.posar("esmaga", 60.0)
				for a in em_volta(pes(), float(g.raio)):
					acertar(a, float(g.dano), pes(), {"atirar": [3.0, 4.0], "de_atirar": pes()})
				onda(pes(), float(g.raio), 0.35)
				estouro(pes(), 1.2, 26, 8.0)
				tocar(SOM_PUNHO % "punho_pesado", pes(), 0.0, 0.9)
				impacto("M")
			encerrar(0.25)
