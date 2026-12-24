extends SceneTree
## (Bara, Susu e Atsu saíram daqui em 19/12: kits próprios, `test_bara_fruta.gd`, `test_susu_fruta.gd` e `test_mero_atsu.gd`.)
## Frutas do Codex: cada técnica Z/X/C fere o alvo à frente, o corpo toca o clipe, o efeito nasce e o F liga e desfaz a forma. Save isolado.
const PROGRESSO := "user://test_frutas_codex.json"
const FRUTAS := ["gasu_gasu", "yuki_yuki",
	"batto_batto", "noro_noro", "numa_numa", "ori_ori", "oto_oto", "shiro_shiro"]
const DISTANCIA := {"Z": 3.0, "X": 3.0, "C": 3.0}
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
	var so := OS.get_environment("SOFRUTA")            # depurar uma ou mais frutas: SOFRUTA=mochi_mochi,batto_batto
	for fruta: String in (FRUTAS if so.is_empty() else Array(so.split(","))):
		ok(perfil.frutas_a_venda().has(fruta), fruta + " à venda")
		ok(perfil.preco_na_loja(fruta) == 1, fruta + " a 1 moeda de teste")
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
		var teclas: Array = regras.GOLPES[fruta].keys()
		ok(nativa != null and nativa.estados().size() == teclas.size(), "%s: HUD com %s" % [fruta, " ".join(teclas)])
		for tecla: String in teclas.filter(func(k: String) -> bool: return k != "F"):
			j.max_energy = 500.0
			j.energy = 500.0
			boneco.combate_direcional.cancelar(&"teste")
			# gasu X explode em 4,1 m; o C de gasu/susu e o X da yuki caem à frente
			var codex: Dictionary = regras.golpe(fruta, tecla).codex
			var dist: float = float(codex.avanco[2]) if codex.get("forma") == "area" and codex.has("avanco") else float(codex.get("centro", 3.0))
			j.global_position = Vector3(0, j.global_position.y, 0)
			j.set("_yaw", 0.0)
			boneco.global_position = Vector3(0, j.global_position.y, -maxf(dist, 2.0))
			await quadros(5)
			var antes: float = boneco.health
			if not so.is_empty():
				print("  antes de ", tecla, ": boneco=", boneco.global_position.snapped(Vector3.ONE * 0.1), " jogador=", j.global_position.snapped(Vector3.ONE * 0.1))
			var comecou: bool = nativa.iniciar(tecla)
			nativa.soltar(tecla)                    # toque curto: preso, o golpe de vários acertos repete
			await quadros(5)
			var vis = current_scene.find_children("CodexVisual", "", true, false)
			var nasceu: bool = vis.size() > 0
			var clipe: bool = j.get("_rig").procedural().is_playing_baked()
			if not comecou:
				print("  motivo: livre=", j.corpo_livre_para_golpe(), " ativa=", c.fruta_ativa(), " energia=", j.energy, " pose=", j.get_meta("custom_pose", ""), " vida=", j.health, " fruta=", c.fruta_id, " nativa=", nativa.fruta_id, " morrendo=", j.morrendo, " atual=", j.current_fruit_id, " pode=", j.capacidades.can_use_fruit, " prog=", prog.fruta, "/", prog.fruta_ativa, "/", prog.item_ativo)
			await quadros(300)
			var dano := antes - float(boneco.health)
			print("%s %s: comecou=%s dano=%.0f visual=%d clipe=%s" % [fruta, tecla, comecou, dano, int(nasceu), clipe])
			ok(comecou and dano > 0.0, "%s %s fere" % [fruta, tecla])
			var numeros: Dictionary = regras.golpe(fruta, tecla).codex
			if numeros.has("tique"):
				ok(dano > float(numeros.dano), "%s %s repete o dano enquanto o alvo está na área" % [fruta, tecla])
			ok(nasceu and clipe, "%s %s: efeito e animação" % [fruta, tecla])
			ok(current_scene.find_children("CodexVisual", "", true, false).is_empty(), "%s %s: efeito sai" % [fruta, tecla])
			c._recargas.clear()
		if not teclas.has("F"):
			continue
		j.energy = 500.0
		c._recargas.clear()
		if fruta in ["batto_batto", "shiro_shiro"]:
			c._executar("transformar", false)
			ok(nativa._golpe_vivo("F") != null and j.get_node_or_null("FormaZoan") == null, fruta + " J liga a forma própria do F, não a do mod")
		else:
			ok(nativa.iniciar("F"), fruta + " F começa")
		await quadros(90)
		var pecas := 0
		for g in get_nodes_in_group("golpe_de_akuma"):
			pecas = maxi(pecas, g.get("_pecas").size() if g.get("_pecas") != null else 0)
		print("%s F: andar=%.2f defesa=%.2f pecas=%d" % [fruta, float(j.get_meta("akg_fator_andar", 1.0)), float(j.get_meta("codex_defesa", 1.0)), pecas])
		ok(float(j.get_meta("codex_defesa", 1.0)) < 1.0 and pecas >= 8, fruta + " F: forma ligada no corpo")
		if regras.golpe(fruta, "F").codex.has("estagio2"):
			var antes_defesa := float(j.get_meta("codex_defesa", 1.0))
			ok(nativa.iniciar("F"), fruta + " F de novo cresce")
			await quadros(90)
			ok(float(j.get_meta("codex_defesa", 1.0)) < antes_defesa, fruta + " F: segundo estágio (defesa %.2f)" % float(j.get_meta("codex_defesa", 1.0)))
		ok(nativa.iniciar("F"), fruta + " F de novo desfaz")
		await quadros(60)
		ok(not j.has_meta("codex_defesa") and not j.has_meta("akg_fator_andar"), fruta + " F: bônus saem")
	# a tecla F de verdade (HUD da história -> controlador), não só a chamada direta
	var ultimo = j.get_node("FrutaMinePiece")
	ultimo._recargas.clear()
	j.energy = 500.0
	var f := InputEventKey.new()
	f.keycode = KEY_F
	f.physical_keycode = KEY_F
	f.pressed = true
	root.push_input(f)
	await quadros(90)
	ok(float(j.get_meta("codex_defesa", 1.0)) < 1.0, "apertar F liga a forma")
	print("=== frutas codex: %d/%d ===" % [total - falhas, total])
	quit(1 if falhas else 0)
