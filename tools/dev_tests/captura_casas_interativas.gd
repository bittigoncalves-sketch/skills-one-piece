extends SceneTree
# Fotos REAIS (renderer de verdade) das casas interativas: porta fechada/aberta, sentado, deitado (27/11/2026).
#   DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json "$(./find_godot.sh)" --display-driver x11 --path . --script tools/dev_tests/captura_casas_interativas.gd
# (fica em tools/dev_tests/ porque o jogo só pula a escolha de corpo para scripts desse caminho) Display invisível: ver docs/VILA_INICIAL_REORGANIZADA.md (weston headless + Xwayland).
const SAIDA := "res://art_src/validation/vila_inicial/jogo_interativo"
var j: CharacterBody3D
var cam: Camera3D

func _initialize() -> void:
	_rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func foto(nome: String, de: Vector3, para: Vector3) -> void:
	cam.global_position = de
	cam.look_at(para)
	cam.make_current()
	for i in 12:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(SAIDA.path_join(nome + ".png")))
	print("foto ", nome)

## Ponto DENTRO do cômodo (do lado do centro da casa) a `dist` m do alvo e `alt` m acima dele, para a câmera não nascer na parede.
func _dentro(alvo: Vector3, dist: float, alt: float) -> Vector3:
	var centro_casa := Vector3(0, alvo.y, -40)
	var dir := (centro_casa - alvo)
	dir.y = 0
	dir = dir.normalized()
	return alvo + dir * dist + Vector3(0, alt, 0)

func apertar_e() -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_E
	e.physical_keycode = KEY_E
	e.pressed = true
	current_scene.get_node("HistoriaHud")._unhandled_input(e)

func _rodar() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAIDA))
	var MODO: GDScript = load("res://src/historia/ModoHistoria.gd")
	MODO.mapa_forcado = "res://tools/dev_tests/fixtures/mapa_baseplate.json"
	MODO.progresso_forcado = "user://captura_casas.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(MODO.progresso_forcado))
	root.size = Vector2i(1280, 720)
	root.get_node("GameFlow").start_story()
	for i in 4000:       # renderer por software: o nascimento do jogador demora
		await physics_frame
		if current_scene != null and current_scene.has_method("jogador_local") and current_scene.jogador_local() != null and current_scene.casas != null:
			break
	await quadros(60)
	j = current_scene.jogador_local()
	var casas: CasasInterativas = current_scene.casas
	var bib := MapaMontador.biblioteca_em_uso()
	var id := "vila_casa_media"
	var centro: Vector3 = bib.info(id)["centro"]
	var p := {"id": "casa_foto", "tipo": "modelo", "modelo": id, "posicao": Vector3(0, centro.y, -40), "tamanho": bib.tamanho_padrao(id),
		"rotacao_graus": Vector3.ZERO, "cor": Color.WHITE, "material": "liso", "colisao": true}
	var raiz: Node3D = current_scene._raiz_do_mapa
	MapaMontador.montar_peca(raiz, p)
	await quadros(4)
	casas.ligar_no_mapa(raiz, {"pecas": [p]}, bib)
	cam = Camera3D.new()
	cam.fov = 70.0
	cam.near = 0.05
	root.add_child(cam)
	var porta: Node3D = (casas.folhas.filter(func(f): return f["tipo"] == "porta")[0] as Dictionary)["no"]
	var pivo := porta.global_position
	# 1) longe: tudo fechado
	j.global_position = Vector3(0, 1.5, 0)
	await quadros(5)
	casas.assentar_agora()
	await foto("1_porta_fechada", Vector3(pivo.x + 3.0, 1.8, pivo.z + 9.0), Vector3(pivo.x - 1.0, 1.6, pivo.z))
	# 2) perto: porta e janelas abertas
	j.global_position = Vector3(pivo.x + 0.7, 0.3, pivo.z + 2.2)
	await quadros(30)
	casas.assentar_agora()
	await foto("2_porta_aberta", Vector3(pivo.x + 3.0, 1.8, pivo.z + 9.0), Vector3(pivo.x - 1.0, 1.6, pivo.z))
	# 3) sentado
	var cadeira := {}
	for m in casas.assentos.marcadores:
		if m["tipo"] == "cadeira":
			cadeira = m
			break
	var cno: Node3D = cadeira["no"]
	var f := -cno.global_basis.z
	f.y = 0
	f = f.normalized()
	var lado := Vector3.UP.cross(f).normalized()
	j.global_position = cno.global_position + lado * 0.9 + Vector3.UP
	await quadros(25)
	apertar_e()
	await quadros(15)
	var alvo := (casas.assentos.candidato() if not casas.assentos.ativo() else casas.assentos._marcador)["no"] as Node3D
	var hip := (j.get("_proc_anim")._n["Torso"] as Node3D).global_position
	await foto("3_sentado", _dentro(hip, 1.9, 1.0), hip + Vector3(0, 0.1, 0))
	apertar_e()
	await quadros(10)
	# 4) deitado
	var cama := {}
	for m in casas.assentos.marcadores:
		if m["tipo"] == "cama":
			cama = m
			break
	var bno: Node3D = cama["no"]
	var cab := -bno.global_basis.z
	cab.y = 0
	cab = cab.normalized()
	var lb := Vector3.UP.cross(cab).normalized()
	j.global_position = bno.global_position + lb * 1.4 + Vector3.UP
	await quadros(30)
	apertar_e()
	await quadros(15)
	hip = (j.get("_proc_anim")._n["Torso"] as Node3D).global_position
	await foto("4_deitado", _dentro(hip, 2.2, 1.6), hip)
	# 5) baú aberto
	apertar_e()
	await quadros(10)
	var ob: ObjetosDasCasas = casas.objetos
	var bau := {}
	for o in ob.objetos:
		if o["tipo"] == "Bau":
			bau = o
			break
	var bn: Node3D = bau["no"]
	ob.usar(bau)
	await create_timer(0.8).timeout
	await foto("5_bau_aberto", bn.global_position + Vector3(1.0, 1.1, 1.6), bn.global_position)
	# 6) janela de perto, as duas folhas abertas
	j.global_position = pivo + Vector3(2.2, 0.3, 2.0)
	await quadros(30)
	casas.assentar_agora()
	var jan: Dictionary = casas.folhas.filter(func(f): return f["tipo"] == "janela" and float(f["t"]) > 0.9)[0]
	var jp: Vector3 = (jan["no"] as Node3D).global_position
	await foto("6_janela_aberta", Vector3(jp.x + 0.6, jp.y + 0.2, jp.z + 2.2), Vector3(jp.x + 0.6, jp.y, jp.z))
	quit(0)
