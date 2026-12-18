extends SceneTree
## B14/B15 (05/12/2026, jogadores de teste: "espadas do Zoro bugando na personalização", "melhorar as caudas"). Fotos do personagem do Modo
## História com as espadas do Zoro e cada cauda, em 4 ângulos, PARADO e no MEIO DA PASSADA (coxas a ±30°). Só em tela oculta:
##   weston --backend=headless --socket=wl-captura & WAYLAND_DISPLAY=wl-captura Xwayland :98 &
##   DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json godot --display-driver x11 --path . -s tools/dev_tests/captura_espadas_caudas.gd -- <pasta>
const Corpo := preload("res://src/player/corpo_historia.gd")
const CASOS := {
	"zoro_m": ["masculino", {"cabelo": "curto", "acc_cintura": "espadas_zoro"}],
	"zoro_f": ["feminino", {"cabelo": "curto", "acc_cintura": "espadas_zoro"}],
	"cauda_raposa": ["masculino", {"cabelo": "curto", "acc_cauda": "cauda_raposa"}],
	"cauda_dragao": ["masculino", {"cabelo": "curto", "acc_cauda": "cauda_dragao_lagarto"}],
	"cauda_pompom": ["masculino", {"cabelo": "curto", "acc_cauda": "cauda_pompom"}],
	"cauda_lobo": ["masculino", {"cabelo": "curto", "acc_cauda": "cauda_lobo"}],
	"cauda_diabo": ["masculino", {"cabelo": "curto", "acc_cauda": "cauda_diabo"}],
}
var saida := "res://art_src/validation/bugs_05_12/"


func _init() -> void:
	executar.call_deferred()


func executar() -> void:
	for a in OS.get_cmdline_user_args():
		saida = a if a.ends_with("/") else a + "/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(saida))
	var so: String = OS.get_environment("SO_CASOS")
	for nome: String in CASOS:
		if not so.is_empty() and not nome in so.split(","):
			continue
		var vp := SubViewport.new()
		vp.size = Vector2i(420, 560)
		vp.own_world_3d = true
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(vp)
		var env := WorldEnvironment.new()
		env.environment = Environment.new()
		env.environment.background_mode = Environment.BG_COLOR
		env.environment.background_color = Color(0.82, 0.84, 0.88)
		env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.environment.ambient_light_color = Color(0.8, 0.8, 0.85)
		vp.add_child(env)
		var luz := DirectionalLight3D.new()
		luz.rotation_degrees = Vector3(-35, -30, 0)
		vp.add_child(luz)
		var corpo: Node3D = Corpo.construir(CASOS[nome][0], "medio", CASOS[nome][1])["node"]
		vp.add_child(corpo)
		var cam := Camera3D.new()
		vp.add_child(cam)
		cam.fov = 34
		cam.current = true
		for pose in ["parado", "passada"]:
			var ang := 30.0 if pose == "passada" else 0.0
			(corpo.find_child("Thigh_L", true, false) as Node3D).rotation_degrees.x = ang
			(corpo.find_child("Thigh_R", true, false) as Node3D).rotation_degrees.x = -ang
			for giro in [0, 90, 180, 270]:
				corpo.rotation_degrees.y = giro
				cam.position = Vector3(0, 0.95, -3.6)
				cam.look_at(Vector3(0, 0.85, 0))
				for i in 4:
					await process_frame
				vp.get_texture().get_image().save_png(ProjectSettings.globalize_path(saida) + "%s_%s_%03d.png" % [nome, pose, giro])
		vp.queue_free()
	quit()
