extends "res://tools/dev_tests/captura_golpes_proprios.gd"
## VÍDEO dos golpes pela câmera do jogo (o movimento que a foto parada não mostra): toque e tecla segurada, com o nome na tela.
##   SOP_FILME=/tmp/skills.avi SOP_SCRIPT=filme_das_skills.gd SOP_LIMITE=900 bash tools/dev_tests/run_captura_golpes.sh
## SOP_TUDO=1: TODAS as teclas de todas as frutas (menos a Yami, a pedido do dono), só no toque.
const ROTEIRO := [["neko_neko_leopard", "Z"], ["neko_neko_leopard", "X"], ["neko_neko_sabertiger", "X"], ["uo_uo_seiryu", "V"], ["uo_uo_seiryu", "N"],
	["mera_mera", "Z"], ["mera_mera", "C"], ["bisu_bisu", "X"], ["bisu_bisu", "B"], ["soru_soru", "X"]]


func rodar() -> void:
	root.size = Vector2i(1280, 720)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://filme_das_skills.json"))
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://filme_das_skills.json")
	root.get_node("GameFlow").start_story()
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
	for n in root.find_children("*", "", true, false):
		if n.get_script() != null and str(n.get_script().resource_path).ends_with("ciclo_dia_noite.gd"):
			n.set_process(false)
	var tela := CanvasLayer.new()
	tela.layer = 100
	root.add_child(tela)
	var nome := Label.new()
	nome.position = Vector2(32, 24)
	nome.add_theme_font_size_override("font_size", 34)
	nome.add_theme_color_override("font_outline_color", Color.BLACK)
	nome.add_theme_constant_override("outline_size", 8)
	tela.add_child(nome)
	jogador.global_position = Vector3(0.0, 1.6, -24.0)
	await quadros(60)
	var inicio: Vector3 = jogador.global_position
	var base_da_cena := current_scene.get_children()
	print("INICIO_DO_FILME ", Engine.get_frames_drawn())
	var tudo := OS.get_environment("SOP_TUDO") == "1"
	var roteiro: Array = ROTEIRO
	if tudo:
		roteiro = await _todas_as_teclas()
	var lugar := -1
	var fruta_anterior := ""
	for item: Array in roteiro:
		var f: String = item[0]
		var t: String = item[1]
		if tudo and f != fruta_anterior:                    # chão limpo por fruta: os golpes mexem no terreno (gelo, neve, blocos)
			fruta_anterior = f
			lugar += 1
			inicio = Vector3((lugar % 7 - 3) * 40.0, inicio.y, (lugar / 7 - 3) * 40.0)
		for segurar: float in ([0.05] if tudo else [0.05, 0.9]):
			modo.equipar_fruta(jogador, "rocket")
			await quadros(4 if tudo else 8)
			jogador.global_position = inicio
			jogador.velocity = Vector3.ZERO
			modo.equipar_fruta(jogador, f)
			await quadros(16 if tudo else 30)
			var hud := current_scene.get("_hud") as CanvasLayer
			if hud != null:
				hud.visible = false
			var ctrl: Node = jogador.get_node_or_null("FrutaMinePiece")
			jogador.energy = 3000.0
			var frente := Vector3.FORWARD.rotated(Vector3.UP, float(jogador.get("_yaw")))
			base = jogador.global_position                      # o alvo nasce relativo a estes
			solo = (jogador.get("_char_model") as Node3D).global_position
			self.d = frente
			lado = Vector3(-frente.z, 0.0, frente.x)
			boneco(5.0, 0.0)
			nome.text = "%s  [%s]  %s" % [f, t, "toque" if segurar < 0.5 else "segurando"]
			await quadros(3 if tudo else 10)
			(jogador.get("_cam") as Camera3D).current = true
			ctrl.usar_tecla(t, true)
			await esperar(segurar)
			if is_instance_valid(ctrl):
				ctrl.usar_tecla(t, false)
			await esperar(1.5 if tudo else 1.8)
			for n in current_scene.get_children():
				if not base_da_cena.has(n) and n != jogador:
					n.queue_free()
			print("CENA ", f, " ", t, " ", segurar)
	print("CAPTURA_GOLPES OK")
	quit(0)


## Cada [fruta, tecla] que existe: as de golpes próprios pelo roteiro de captura, as demais pelo mapa de teclas do controlador.
func _todas_as_teclas() -> Array:
	var lista: Array = []
	var catalogo: GDScript = load("res://src/combat/frutas_mine_piece/catalogo.gd")
	var frutas: Array = []
	for grupo: Array in [(load("res://src/combat/frutas_do_mod/frutas_do_mod.gd") as GDScript).get_script_constant_map().FRUTAS, catalogo.call("ids"), MOMENTOS.keys()]:
		for f: String in grupo:
			if not frutas.has(f) and f != "yami_yami":
				frutas.append(f)
	frutas.sort()
	for f: String in frutas:
		modo.equipar_fruta(jogador, f)
		await quadros(12)
		var ctrl: Node = jogador.get_node_or_null("FrutaMinePiece")
		var teclas: Array = MOMENTOS[f].keys() if MOMENTOS.has(f) else (ctrl.mapa_de_teclas().keys() if ctrl != null and ctrl.has_method("mapa_de_teclas") else [])
		for t: String in teclas:
			lista.append([f, t])
	print("ROTEIRO ", lista.size(), " teclas de ", frutas.size(), " frutas")
	return lista
