extends "res://tools/dev_tests/test_golpes_proprios.gd"
## ALCANCE MÍNIMO (13/12/2026): todo golpe curto alcança pelo menos o que o CLIQUE corpo a corpo alcança (ou se aproxima até lá).
##   godot --headless --path . --script tools/dev_tests/test_alcance_golpes.gd      (SOP_MEDIR=1 só mede o maior alcance de cada um)
## [fruta, tecla, segundos segurando (-1 = não se segura)]
const CURTOS := [["neko_neko_leopard", "Z", -1.0], ["neko_neko_leopard", "V", 0.05], ["neko_neko_leopard", "B", -1.0],
	["neko_neko_sabertiger", "Z", -1.0], ["neko_neko_sabertiger", "X", 0.05], ["batto_batto", "Z", -1.0], ["batto_batto", "B", -1.0],
	["ryu_ryu_pachycephalosaurus", "Z", -1.0], ["ryu_ryu_pachycephalosaurus", "X", 0.05], ["ryu_ryu_pachycephalosaurus", "C", -1.0]]


## Do centro do jogador ao centro do alvo: a borda da esfera do clique mais o raio do corpo.
func alcance_do_clique() -> float:
	var passo: Dictionary = (load("res://src/combat/Melee.gd").get("COMBO_RAPIDO") as Array)[0]
	return float(passo.alcance) + float(passo.raio) + 0.4


func acerta(caso: Array, distancia: float, muro := 0.0) -> bool:
	await preparar()                                   # a mira só vale depois de o jogador voltar ao lugar
	var v := [alvo(distancia, mira_ao_lado(distancia))]
	await quadros(2)
	if muro > 0.0:
		parede(muro)
		await quadros(2)
	if not usar(caso[1]):
		return false                                   # recusou (golpe que exige alvo)
	if float(caso[2]) >= 0.0:
		await esperar(float(caso[2]))
		s.soltar(caso[1])
	await esperar(2.2)
	return v[0].hits > 0


func rodar() -> void:
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://alcance_golpes.json")
	root.get_node("GameFlow").start_story()
	Golpes = load("res://src/combat/akumas/golpes/registro.gd")
	Base = load("res://src/combat/akumas/golpes/golpe_base.gd")
	await quadros(200)
	jogador = get_first_node_in_group("player")
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true)
	var avancos = McEntidade.de(jogador).conquistas_do_jogador()
	for def in McConquistas.definicoes().values():
		if def != null:
			for criterio in def.criterios:
				avancos.award(def, criterio)
	jogador.set_meta("damage_immune", true)
	DanoDaHistoria.ligar_para(true)
	var minimo := alcance_do_clique()
	var medir := OS.get_environment("SOP_MEDIR") == "1"
	var equipada := ""
	var casos := CURTOS
	if OS.get_environment("SOP_TODOS") == "1":           # auditoria: toda tecla de toda fruta nativa (menos a Yami, que o dono mandou não mexer)
		casos = []
		for f: String in AkumaRegras.GOLPES:
			if f != "yami_yami":
				for t: String in AkumaRegras.GOLPES[f]:
					casos.append([f, t, 0.8 if AkumaRegras.GOLPES[f][t].get("segurar", false) else -1.0])
	for caso: Array in casos:
		if caso[0] != equipada:
			equipada = caso[0]
			await equipar(equipada)
			if base == Vector3.ZERO:
				jogador.global_position = Vector3(0.0, 1.6, -24.0)
				for i in 240:
					if jogador.is_on_floor():
						break
					await quadros(1)
				await quadros(10)
				base = jogador.global_position
				solo = c.pe()
			d = s._horizontal()
			lado = Vector3(-d.z, 0.0, d.x)
		if OS.get_environment("SOP_TODOS") == "1":
			var pega := []
			for dist: float in [minimo, 2.0, 6.0]:
				if await acerta(caso, dist):
					pega.append(dist)
					break
			print("AUDIT %s %s %s: %s" % [caso[0], caso[1], AkumaRegras.golpe(caso[0], caso[1]).get("nome", ""), "alcança %.1f" % pega[0] if not pega.is_empty() else "NÃO ACERTOU"])
			continue
		if medir:
			var maior := 0.0
			for dist: float in [1.4, 2.0, 2.6, 3.0, 3.4, 4.0, 5.0, 6.0, 7.0]:
				if await acerta(caso, dist):
					maior = dist
			print("ALCANCE %s %s: %.1f m (clique %.1f)" % [caso[0], caso[1], maior, minimo])
			continue
		for dist: float in [1.2, minimo]:                  # colado continua acertando; o piso é o do clique
			ok(await acerta(caso, dist), "%s %s acerta a %.1f m" % [caso[0], caso[1], dist])
		ok(not await acerta(caso, 7.5), "%s %s não acerta a 7,5 m" % [caso[0], caso[1]])
		ok(not await acerta(caso, 3.0, 2.2), "%s %s não atravessa parede" % [caso[0], caso[1]])
	print("test_alcance_golpes: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)
