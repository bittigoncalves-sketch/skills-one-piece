extends SceneTree
## 23/12/2026 (dono): "passar para as frutas que não tem um clique próprio o clique do combate corpo a corpo do jogador".
##   tools/dev_tests/testar.sh test_clique_das_frutas
const PROGRESSO := "user://test_clique_das_frutas.json"
var falhas := 0
var j
var boneco


func _init() -> void:
	_rodar.call_deferred()


func ok(m: String, c: bool) -> void:
	print("  ", "ok    " if c else "FALHA ", m)
	falhas += int(not c)


func quadros(n: int) -> void:
	for i in n:
		await physics_frame


func _clique(apertado: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = apertado
	j._soco_da_luta_com_fruta(e)      # o headless não captura o mouse, e o `_unhandled_input` descarta o clique sem captura


func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", PROGRESSO)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	var per := ProgressaoDoPersonagem.carregar(PROGRESSO)
	per.corpo = "masculino"
	per.salvar(PROGRESSO)
	root.get_node("GameFlow").start_story()
	await quadros(120)
	j = get_first_node_in_group("player")
	boneco = load("res://src/combat/direcional/boneco_de_duelo.gd").new()
	boneco.vida_maxima = 100000.0
	boneco.position = Vector3(0, 0.8, -3)
	current_scene.add_child(boneco)
	await quadros(30)
	var prog: ProgressaoDoPersonagem = current_scene.get("progressao")
	prog.skills["combate"] = maxi(int(prog.skills["combate"]), 1)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var com_clique := ["atsu_atsu", "bara_bara", "mochi_mochi", "ocean_man"]
	for id: String in ["yami_yami", "mera_mera", "magu_magu", "hie_hie", "moku_moku", "gura_gura", "susu_susu", "mero_mero", "kira_kira", "ushi_ushi_giraffe", "imu"] + com_clique:
		prog.fruta = id
		prog.fruta_ativa = true
		prog.skills["fruta"] = 1
		prog.item_ativo = "fruta"
		prog.mudou.emit()
		modo.equipar_fruta(j, id)
		await quadros(40)
		var soco = j.get_node_or_null("CliqueDaLuta")
		if id in com_clique:
			ok("%s tem clique próprio: sem o soco da Luta" % id, soco == null)
			continue
		ok("%s recebe o soco da Luta" % id, soco != null and soco.fruta_ativa())
		if soco == null:
			continue
		j.global_position = Vector3(0, j.global_position.y, 0)
		j.velocity = Vector3.ZERO
		j.set("_yaw", 0.0)
		j.set("_pitch", 0.0)
		j._update_pivot()
		boneco.combate_direcional.cancelar(&"teste")
		boneco.global_position = Vector3(0, j.global_position.y, -1.8)
		boneco.set("velocity", Vector3.ZERO)
		j.energy = j.max_energy
		await quadros(10)
		var antes: float = boneco.health
		_clique(true)
		await quadros(50)
		var golpes: int = soco.acao
		_clique(false)
		await quadros(30)
		ok("%s: segurar o clique fere (%.0f) e solta ao soltar" % [id, antes - boneco.health], boneco.health < antes and golpes > 0 and not soco.ativo)
	print("CLIQUE_DAS_FRUTAS falhas ", falhas)
	quit(falhas)
