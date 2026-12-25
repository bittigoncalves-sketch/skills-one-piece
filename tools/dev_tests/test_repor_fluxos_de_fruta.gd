extends SceneTree
## Os próprios caminhos de destruição das frutas registram os blocos para reposição.

var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(condicao: bool, descricao: String) -> void:
	print(("  ✅ " if condicao else "  ❌ ") + descricao)
	if not condicao:
		falhas += 1

func _rodar() -> void:
	await process_frame
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var jogador := Node3D.new()
	jogador.add_to_group("player")
	mundo.add_child(jogador)
	var grade := GradeVoxel.new()
	mundo.add_child(grade)
	grade.set_process(false)
	grade.preencher(Vector3i(-20, 0, -20), Vector3i(20, 0, 20), TiposDeBloco.PEDRA)
	var rng := RandomNumberGenerator.new()
	rng.seed = 834
	var arrancados := AkumaAcerto.arrancar_blocos(self, Vector3(0, 0.4, 0), 3.2, 5, rng)
	ok(arrancados > 0 and grade.blocos_de_fruta_pendentes() == arrancados, "Yami/Mori/Riki: blocos arrancados ficam registrados")
	ok(grade.repor_blocos_distantes() == 0, "blocos arrancados não retornam com jogador próximo")
	jogador.position = Vector3(200, 0, 200)
	ok(grade.repor_blocos_distantes() == arrancados, "blocos arrancados retornam ao afastar")
	jogador.position = Vector3.ZERO
	var lamina := SunaLamina.new()
	mundo.add_child(lamina)
	lamina.set_physics_process(false)
	lamina._base_y = 0.0
	lamina._cortar(Vector3(0.44, 0.0, 0.44))
	ok(lamina.cortados > 0 and grade.blocos_de_fruta_pendentes() == lamina.cortados, "Suna: lâmina registra blocos cortados")
	jogador.position = Vector3(200, 0, 200)
	ok(grade.repor_blocos_distantes() == lamina.cortados, "blocos cortados pela Suna retornam")
	jogador.position = Vector3.ZERO
	# Carregado após os autoloads; GuraEfeito usa Player/FruitNet.
	var gura = load("res://tools/dev_tests/fixtures/gura_repor_teste.gd").new()
	mundo.add_child(gura)
	gura.position = Vector3(0, 0.88, 0)
	for i in 12:
		gura._quebrar_blocos()
	ok(gura.blocos > 0 and grade.blocos_de_fruta_pendentes() == gura.blocos, "Gura: terremoto registra blocos quebrados")
	jogador.position = Vector3(200, 0, 200)
	ok(grade.repor_blocos_distantes() == gura.blocos, "blocos quebrados pela Gura retornam")
	print("REPOR_FLUXOS_DE_FRUTA: %d falhas" % falhas)
	quit(1 if falhas else 0)
