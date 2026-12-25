extends SceneTree
## FLECHA DO STAND (23/12/2026): a vendedora de frutas a vende por 1 moeda; cravada no peito (gesto de 2,4 s), dá o OCEAN MAN; cortada no meio, continua no inventário.
##   FORCAR=1 tools/dev_tests/testar.sh test_flecha_do_stand     (FLECHA_FOTOS=<pasta> tira fotos; só com renderizador de verdade)
const SAVE := "user://test_flecha.json"
const FLECHA := "akuma:ocean_man"
var falhas := 0
var total := 0
func _init() -> void: call_deferred("_r")
func ok(c: bool, m: String) -> void:
	total += 1
	if not c: falhas += 1
	print(("OK: " if c else "FALHA ") + m)
func quadros(n: int) -> void:
	for i in n: await physics_frame
func _r() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.mapa_forcado = "res://tools/dev_tests/fixtures/mapa_baseplate.json"
	modo.progresso_forcado = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	var pers = ProgressaoDoPersonagem.carregar(SAVE)
	pers.corpo = "masculino"
	pers.salvar(SAVE)
	root.get_node("GameFlow").start_story()
	await quadros(160)
	var j = current_scene.jogador_local()
	var prog: ProgressaoDoPersonagem = current_scene.progressao
	var ali = j.get_node("AlimentacaoVisual")
	j.set_meta("damage_immune", true)
	# a loja
	var loja = load("res://src/historia/npcs/loja_de_frutas.gd").new()
	prog.ouro = 5
	var item := {}
	for l: Dictionary in loja.linhas(prog, null):
		if str(l.values()).contains("Flecha do Stand"): item = l
	ok(not item.is_empty() and int(item.get("preco", 0)) == 1, "a vendedora vende a Flecha do Stand por 1 moeda")
	ok(ResourceLoader.exists(str(item.get("imagem", ""))) and str(item.get("imagem", "")).ends_with("flecha_do_stand.png"), "a flecha tem ícone próprio")
	var aviso: String = loja.executar(prog, null, "comprar", "ocean_man")
	ok(aviso.contains("Flecha") and prog.ouro == 4 and prog.quantas_akuma("ocean_man") == 1 and prog.fruta != "ocean_man", "comprar entrega o ITEM, não o poder (%s)" % aviso)
	ok(ItensDeFruta.nome(FLECHA) == "Flecha do Stand" and ItensDeFruta.icone(FLECHA) != null, "nome e ícone no inventário")
	# na mão
	for i in range(InventarioMinecraft.HOTBAR_INI, InventarioMinecraft.HOTBAR_FIM):
		if InventarioMinecraft.id_de(prog.inventario.pilha(i)) == FLECHA: prog.inventario.selecionado = i - InventarioMinecraft.HOTBAR_INI
	await quadros(10)
	ok(ali._tipo_visual == FLECHA and is_instance_valid(ali.visual), "a flecha aparece na mão")
	# cortada no meio
	var clique = j.clique_de_blocos
	clique._comer_akuma_da_mao()
	await quadros(30)
	ok(ali.comendo_akuma(), "o gesto começa")
	j.set_meta("custom_pose", "golpe")
	await quadros(4)
	j.remove_meta("custom_pose")
	ok(prog.fruta != "ocean_man" and prog.quantas_akuma("ocean_man") == 1, "gesto cortado: a flecha continua no inventário")
	await quadros(20)
	# cravada
	var pasta := OS.get_environment("FLECHA_FOTOS")
	var cam: Camera3D
	if pasta != "":
		cam = Camera3D.new()
		current_scene.add_child(cam)
		cam.fov = 42
		cam.current = true
		(current_scene.get("_hud") as CanvasLayer).visible = false
	clique._comer_akuma_da_mao()
	var perto := 9.0
	var longe := 0.0
	var virada := -1.0
	var pior := 0.0
	var fotos := [0.0, 0.5, 0.88, 1.03, 1.4, 1.95, 2.2]
	for i in 170:
		await process_frame
		await physics_frame
		if ali.tempo < 0.0: break
		var base: Basis = j._char_model.global_basis.orthonormalized()
		var dist: float = (ali.visual.global_position - ali._peito()).dot(-base.z)
		if ali.tempo > 0.75 and ali.tempo < 0.9: longe = maxf(longe, dist)
		if ali.tempo > 1.05 and ali.tempo < 1.6:
			perto = minf(perto, dist)
			virada = ali.visual.global_basis.y.normalized().dot(base.z)
			pior = maxf(pior, (ali.visual.global_position - (ali._peito() - base.z * 0.24)).length())
			ok_silencioso(prog.fruta != "ocean_man")
		if cam != null and not fotos.is_empty() and ali.tempo >= fotos[0]:
			fotos.pop_front()
			var foco: Vector3 = j.global_position + Vector3.UP * 0.25
			cam.global_position = foco - base.z * 2.3 + base.x * 2.0 + Vector3.UP * 0.3
			cam.look_at(foco)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/flecha_%d.png" % [pasta, 7 - fotos.size()])
	print("flecha: mão a ", snappedf(longe, 0.01), " m antes e ", snappedf(perto, 0.01), " m cravada; ponta para o peito ", snappedf(virada, 0.01), "; erro da mão ", snappedf(pior, 0.01))
	ok(longe > 0.42 and perto < 0.30 and virada > 0.98, "a ponta entra no peito: %.2f → %.2f m" % [longe, perto])
	ok(cedo == 0, "o poder só vale no fim do gesto")
	await quadros(30)
	ok(prog.fruta == "ocean_man" and prog.quantas_akuma("ocean_man") == 0, "cravada: o Stand é do jogador e a flecha some")
	ok(not root.find_children("StandOceanMan", "", true, false).is_empty(), "o Stand aparece ao lado")
	if cam != null:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(pasta + "/flecha_8.png")
	prog.ouro = 5
	loja.executar(prog, null, "comprar", "ocean_man")
	ok(ItensDeFruta.comer(prog, FLECHA, true).estado == "igual" and prog.quantas_akuma("ocean_man") == 1, "segunda flecha não é gasta por quem já tem o Stand")
	modo.mapa_forcado = ""; modo.progresso_forcado = ""
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("FLECHA %d/%d" % [total - falhas, total])
	quit(1 if falhas > 0 else 0)
var cedo := 0
func ok_silencioso(c: bool) -> void:
	cedo += int(not c)
