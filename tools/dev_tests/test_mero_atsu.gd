extends SceneTree
## Mero Mero e Atsu Atsu (kits do Codex de 19/12): cada técnica fere o alvo à frente, o corpo toca o clipe, o efeito nasce e sai;
## a Mero petrifica e o cinza sai depois; o Net Tire desloca o jogador e devolve o corpo. Save isolado.
const PROGRESSO := "user://test_mero_atsu.json"
const DISTANCIA := {"atsu_atsu": {"M1": 2.2, "Z": 8.0, "X": 7.0}, "mero_mero": {"Z": 14.0, "X": 60.0, "C": 12.0, "V": 15.0}}
var falhas := 0
var total := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(c: bool, m: String) -> void:
	total += 1
	if not c:
		falhas += 1
		print("  FALHA ", m)

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func _de_pedra(m: GeometryInstance3D) -> bool:
	return m.material_override != null and m.material_override.resource_name == "pedra"

func _rodar() -> void:
	await process_frame
	var perfil = load("res://src/historia/frutas/perfil_de_frutas.gd")
	var regras = load("res://src/combat/akumas/akuma_regras.gd")
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", PROGRESSO)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	var per = load("res://src/historia/progressao.gd").carregar(PROGRESSO)
	per.corpo = "masculino"
	per.salvar(PROGRESSO)
	root.get_node("GameFlow").start_story()
	await quadros(120)
	var j: Node3D = get_first_node_in_group("player")
	var boneco = load("res://src/combat/direcional/boneco_de_duelo.gd").new()
	boneco.vida_maxima = 100000.0
	boneco.position = Vector3(0, 0.8, -3)
	current_scene.add_child(boneco)
	await quadros(30)
	for fruta: String in DISTANCIA:
		ok(perfil.frutas_a_venda().has(fruta) and perfil.preco_na_loja(fruta) == 1, fruta + " à venda por 1 moeda")
		var prog = current_scene.get("progressao")
		prog.fruta = fruta
		prog.fruta_ativa = true
		prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
		prog.item_ativo = "fruta"
		prog.mudou.emit()
		modo.equipar_fruta(j, fruta)
		await quadros(20)
		var c = j.get_node("FrutaMinePiece")
		var nativa: Node = c.akuma
		ok(nativa != null and regras.GOLPES[fruta].keys() == DISTANCIA[fruta].keys(), "%s: kit %s" % [fruta, " ".join(regras.GOLPES[fruta].keys())])
		for tecla: String in DISTANCIA[fruta]:
			j.max_energy = 500.0
			j.energy = 500.0
			c._recargas.clear()
			boneco.combate_direcional.cancelar(&"teste")
			boneco.remove_meta("pedra_ate")
			boneco.remove_meta("akuma_controle_ate")
			PresoNoCombo.liberar(boneco)
			j.global_position = Vector3(0, j.global_position.y, 0)
			j.set("_yaw", 0.0)
			j.set("_pitch", 0.0)          # câmera nivelada: os tiros vão onde a cruz aponta
			var longe := fruta == "mero_mero" and tecla == "X"
			if longe:
				j.set("_pitch", -0.02)          # a 60 m a cruz tem de estar EM CIMA do alvo
			j.call("_update_pivot")
			boneco.global_position = Vector3(2.2 if fruta == "mero_mero" and tecla == "C" else 1.0 if longe else 0.0, j.global_position.y, -float(DISTANCIA[fruta][tecla]))
			await quadros(20)
			var antes: float = boneco.health
			var z0: float = j.global_position.z
			var comecou: bool = nativa.iniciar(tecla)
			await quadros(5)
			if nativa.segurando == tecla:          # um toque é apertar E soltar (tecla presa continua o golpe desde 23/12/2026)
				nativa.soltar(tecla)
			var nasceu: bool = not current_scene.find_children("CodexVisual", "", true, false).is_empty()
			var clipe: bool = j.get("_rig").procedural().is_playing_baked()
			var cinza := false
			var mais_longe := 0.0
			var imune := false
			for i in 260:
				await quadros(1)
				mais_longe = maxf(mais_longe, z0 - j.global_position.z)
				if fruta == "mero_mero" and tecla == "Z" and i == 30:
					var vida: float = j.health
					j.take_damage(20.0, boneco.global_position)
					imune = j.health == vida
				if not cinza:
					cinza = boneco.find_children("*", "GeometryInstance3D", true, false).any(_de_pedra)
			var dano := antes - float(boneco.health)
			if fruta == "mero_mero" and tecla == "X":
				cinza = cinza and boneco.find_children("*", "GeometryInstance3D", true, false).any(_de_pedra) == (Time.get_ticks_msec() < int(boneco.get_meta("pedra_ate", 0)))
			var andou: float = z0 - j.global_position.z
			print("%s %s: comecou=%s dano=%.0f visual=%d clipe=%s pedra=%s andou=%.1f" % [fruta, tecla, comecou, dano, int(nasceu), clipe, cinza, andou])
			ok(comecou and dano > 0.0, "%s %s fere" % [fruta, tecla])
			ok(nasceu and clipe, "%s %s: efeito e animação" % [fruta, tecla])
			await quadros(120)
			if fruta == "mero_mero" and tecla == "Z":
				ok(mais_longe > 10.0 and Vector2(j.global_position.x, j.global_position.z).length() < 0.6, "Z vai até o alvo (%.1f m) e volta" % mais_longe)
				var vida2: float = j.health
				j.take_damage(5.0, boneco.global_position)
				ok(imune and j.health < vida2, "intangível só durante o golpe")
				ok(j.call("modelo_visual").find_children("*", "GeometryInstance3D", true, false).all(func(m): return m.transparency == 0.0), "Z: corpo volta opaco")
				c._recargas.clear()
				j.energy = 500.0
				boneco.global_position = Vector3(0, j.global_position.y, 20)      # atrás: fora da mira
				await quadros(10)
				ok(not nativa.iniciar("Z") and j.energy == 500.0, "Z sem alvo na mira não gasta nada")
				await quadros(90)          # passa a pose de quem apanhou
			ok(current_scene.find_children("CodexVisual", "", true, false).is_empty(), "%s %s: efeito sai" % [fruta, tecla])
			if fruta == "mero_mero":
				ok(cinza, "mero %s petrifica" % tecla)
				await quadros(200)
				ok(not boneco.find_children("*", "GeometryInstance3D", true, false).any(_de_pedra), "mero %s: a pedra sai" % tecla)
			if tecla == "X" and fruta == "atsu_atsu":
				ok(andou > 3.0 and j.call("modelo_visual").visible, "Net Tire desloca e devolve o corpo")
			ok(str(j.get_meta("custom_pose", "")).is_empty(), "%s %s: pose solta" % [fruta, tecla])
	print("=== mero e atsu: %d/%d ===" % [total - falhas, total])
	quit(1 if falhas else 0)
