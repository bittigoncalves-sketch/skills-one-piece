extends SceneTree
# ============================================================================
#  FOTOS DO ARMEIRO, DOS BANCOS E DA PRAÇA, com GPU/renderer de verdade (26/11/2026).
#
#    DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json "$(./find_godot.sh)" --display-driver x11 --path . \
#        --script tools/mapa_ilha/capturar_armeiro_e_praca.gd -- [--saida res://art_src/validation/vila_inicial/jogo_interior]
#
#  Monta o mapa como o Modo História (MapaMontador + ambiente do jogo, com o sol e as sombras reais) e fotografa de dentro de cada casa,
#  com a câmera em coordenadas LOCAIS do modelo (x largura, y acima do chão externo, z frente = +Z). Para rodar sem abrir janela na tela
#  do usuário, ver docs/VILA_INICIAL_REORGANIZADA.md (weston headless + Xwayland).
# ============================================================================
## peça do mapa, nome da foto, câmera local, alvo local
const VISTAS := [
	["vila_banca_armeiro_1", "armeiro_banca", Vector3(1.5, 2.0, 6.5), Vector3(0.0, 1.2, 0.0)],
	["vila_banca_armeiro_1", "armeiro_de_perto", Vector3(0.4, 1.7, 3.6), Vector3(0.0, 1.3, -0.5)],
	["vila_npc_armeiro", "armeiro_npc", Vector3(0.8, 1.6, 3.2), Vector3(0.0, 1.0, 0.0)],
	["vila_banco_0", "banco_da_praca", Vector3(0.0, 2.2, 5.0), Vector3(0.0, 0.5, 0.0)],
	["town_center-cuqufjeifh_1", "praca_com_bancos", Vector3(0.0, 14.0, 24.0), Vector3(0.0, 0.0, 0.0)],
]

var saida := "res://art_src/validation/vila_inicial/jogo_armeiro"


func _initialize() -> void:
	_executar.call_deferred()


func _executar() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("A captura exige renderer real (não use --headless).")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if args.find("--saida") >= 0:
		saida = args[args.find("--saida") + 1]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(saida))
	root.size = Vector2i(1280, 720)
	var mundo := Node3D.new()
	root.add_child(mundo)
	WorldEnv.apply(mundo)
	var lido := MapaArquivo.carregar("res://mapas/historia/baseplate.json")
	if not lido["ok"]:
		push_error("mapa inválido")
		quit(1)
		return
	MapaMontador.montar(mundo, lido["mapa"])
	var bib := BibliotecaDeModelos.padrao()
	# Os volumes de área de animais só existem no editor (o jogo os esconde em `populacao_de_animais.gd`): fora das fotos.
	for pc: Dictionary in lido["mapa"]["pecas"]:
		if pc["tipo"] == "area_animais":
			var vol := mundo.find_child(String(pc["id"]), true, false)
			if vol != null:
				vol.hide()
	var camera := Camera3D.new()
	camera.near = 0.05
	camera.far = 600.0
	camera.fov = 75.0
	mundo.add_child(camera)
	camera.make_current()
	for i in 4:
		await physics_frame
	var pecas := {}
	for p: Dictionary in lido["mapa"]["pecas"]:
		pecas[p["id"]] = p
	var fotos := 0
	for v in VISTAS:
		var p: Dictionary = pecas[v[0]]
		var yaw := deg_to_rad((p["rotacao_graus"] as Vector3).y)
		var base := Basis(Vector3.UP, yaw)
		var centro: Vector3 = bib.info(p["modelo"])["centro"]
		var origem: Vector3 = (p["posicao"] as Vector3) - base * centro
		camera.global_position = origem + base * (v[2] as Vector3)
		camera.look_at(origem + base * (v[3] as Vector3))
		for i in 20:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(saida.path_join(v[1] + ".png")))
		fotos += 1
	print("CAPTURA_ARMEIRO fotos=%d" % fotos)
	quit()
