extends SceneTree
## SONDA DO CO-OP (02/12/2026) — CONVIDADO da MOKU nova: pede a técnica (SOP_TECLA) e confere que as cópias visuais (`MokuEfeito`)
## chegam, que no C o PRÓPRIO corpo some (meta `moku_c_fumaca`) e que o F liga a forma e esconde o modelo. Suba DEPOIS do host.
var falhas := 0

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1

func _init() -> void:
	rodar.call_deferred()

func efeitos_visuais() -> int:
	var total := 0
	for no in current_scene.get_children():
		if no.get_script() != null and no.get_script().get_global_name() == "MokuEfeito":
			total += 1
	return total

## Células vazias na camada y=0..1 em volta de `centro` (40×40), cada uma na grade que a contém (o mundo real tem várias).
func vazias(centro: Vector3i) -> int:
	var q := 0
	for x in range(centro.x - 20, centro.x + 21):
		for z in range(centro.z - 20, centro.z + 21):
			for y in range(centro.y - 3, centro.y + 2):
				var p := (Vector3(x, y, z) + Vector3.ONE * 0.5) * GradeVoxel.BLOCO
				var g := SunaAcerto.grade(current_scene.get_tree(), p)
				if g != null and g.obter(Vector3i(x, y, z)) == GradeVoxel.AR:
					q += 1
	return q

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://coop_cliente_moku.json")
	load("res://src/historia/ModoHistoriaConvidado.gd").set("fruta_forcada", "moku_moku")
	var porta := int(OS.get_environment("SOP_PORTA")) if OS.get_environment("SOP_PORTA") != "" else 24565
	ok(root.get_node("GameFlow").join_room("127.0.0.1", porta), "CONVIDADO: join_room aceitou o endereço")
	for i in 3000:
		await physics_frame
		if current_scene != null and current_scene.is_in_group("modo_historia_convidado") and current_scene.pronto:
			break
	var eu = null
	for i in 600:
		await physics_frame
		eu = current_scene.jogador_local()
		if eu != null and eu.perfil_de_frutas != null:
			break
	ok(eu != null and eu.perfil_de_frutas != null, "CONVIDADO: nasceu com a Moku equipada")
	for i in 300:
		await physics_frame
	var ctrl = eu.get_node_or_null("FrutaMinePiece")
	ok(ctrl != null and ctrl.get("moku") != null, "CONVIDADO: o controlador da fruta tem a Moku")
	var tecla := OS.get_environment("SOP_TECLA").to_upper() if OS.get_environment("SOP_TECLA") != "" else "C"
	var maximo := 0
	var sumiu := false
	var voltou := false
	if tecla == "CEGO":
		var forca := 0.0
		for i in 900:
			await physics_frame
			var veu := root.get_node_or_null("MokuVeu")
			if veu != null:
				forca = maxf(forca, float(veu.get("_forca")))
			if forca > 0.8:
				break
		for i in 30:
			await physics_frame
		var arq := OS.get_environment("SOP_FOTO")
		if arq != "" and DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(arq)
		print("CONVIDADO: CEGO — força do véu = %.2f" % forca)
		ok(forca >= 0.8, "CONVIDADO: dentro do V de OUTRO jogador a minha tela ficou quase branca (%.2f)" % forca)
	elif tecla == "F":
		ctrl._pedir("tecla_f", true)
		for i in 5:
			await physics_frame
		ctrl._pedir("tecla_f", false)
		for i in int((MokuRegras.F_DURACAO + 4.0) * 60.0):
			await physics_frame
			if not is_instance_valid(eu):
				break
			if eu.get_meta("moku_corpo_de_fumaca", false) and not eu._char_model.visible:
				sumiu = true
			elif sumiu and eu._char_model.visible:
				voltou = true
				break
		print("CONVIDADO: F — corpo virou fumaça = %s, voltou = %s" % [sumiu, voltou])
		ok(sumiu, "CONVIDADO: o F chegou de volta e o MEU modelo virou fumaça")
		ok(voltou, "CONVIDADO: o limite de tempo do servidor devolveu o corpo")
	else:
		ctrl._pedir("tecla_" + tecla.to_lower(), true)
		for i in 60:
			await physics_frame
		ctrl._pedir("tecla_" + tecla.to_lower(), false)
		for i in (900 if tecla == "V" else 400):
			await physics_frame
			if not is_instance_valid(eu) or current_scene == null:
				break
			maximo = maxi(maximo, efeitos_visuais())
			if eu.get_meta("moku_c_fumaca", false) and not eu._char_model.visible:
				sumiu = true
			elif sumiu and eu._char_model.visible:
				voltou = true
		print("CONVIDADO: tecla %s, cópias visuais da Moku (máx.) = %d, corpo some/volta no C = %s/%s" % [tecla, maximo, sumiu, voltou])
		ok(maximo > 0, "CONVIDADO: os efeitos visuais da Moku chegaram pela rede (%d)" % maximo)
		if tecla == "C":
			ok(sumiu and voltou, "CONVIDADO: no C o MEU corpo virou fumaça e voltou")
	print("net_historia_moku_client_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
