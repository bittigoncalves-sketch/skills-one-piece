extends SceneTree
## Captura renderizada das mecânicas únicas das logias (indicador de pilha, descarga do Goro com flash 2D, fumaça do Moku, marca da Pika).
## Display invisível + lavapipe (ver docs/frutas/MEDICAO_LOGIAS.md). Saída: /tmp/mecanica_<n>_<nome>.png (tela principal, com HUD e ScreenFX).
class Alvo extends Node3D:
	var health := 100000.0
	var combate_direcional = null
	func _ready() -> void:
		add_to_group("alvo_de_golpe")
		var hb := Area3D.new()
		hb.name = "Hurtbox"
		hb.collision_layer = 0
		hb.collision_mask = 0
		add_child(hb)
		var cs := CollisionShape3D.new()
		var caixa := BoxShape3D.new()
		caixa.size = Vector3(1.2, 2, 1.2)
		cs.shape = caixa
		hb.add_child(cs)
		var corpo := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.45
		cap.height = 1.9
		corpo.mesh = cap
		corpo.position.y = 0.0
		add_child(corpo)
	func take_damage(dano: float, _origem := Vector3.ZERO, _empurrao := Vector3.ZERO, _stun := 0.0) -> void:
		health -= dano
var jogador
var n := 0
func _init() -> void:
	rodar.call_deferred()
func quadros(k: int) -> void:
	for i in k:
		await physics_frame
		await process_frame
func foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	n += 1
	root.get_texture().get_image().save_png("/tmp/mecanica_%d_%s.png" % [n, nome])
	print("CAPTURA " + nome)
func rodar() -> void:
	Engine.max_physics_steps_per_frame = 1
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://mecanica_captura.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	jogador.global_position = Vector3(0, 1, 0)
	jogador.set("_yaw", 0.0)
	jogador.set("_pitch", 0.05)
	jogador.call("_update_pivot")
	jogador.set_meta("damage_immune", true)
	var M = load("res://src/combat/frutas_mine_piece/mecanica_logia.gd")
	var alvo := Alvo.new()
	current_scene.add_child(alvo)
	alvo.global_position = Vector3(0, 1, -5)
	var vizinho := Alvo.new()
	current_scene.add_child(vizinho)
	vizinho.global_position = Vector3(2.2, 1, -5.5)
	await quadros(20)
	# --- Goro: 3 cargas, depois a descarga (arco para o vizinho + flash)
	jogador.current_fruit_id = M.GORO
	for i in 3:
		M.ao_ferir(jogador, alvo, 10.0, alvo.global_position)
	await quadros(6)
	await foto("goro_3_cargas")
	M.ao_ferir(jogador, alvo, 10.0, alvo.global_position)
	await quadros(2)
	await foto("goro_descarga")
	await quadros(60)
	# --- Pika: marca
	jogador.current_fruit_id = M.PIKA
	M.ao_ferir(jogador, alvo, 10.0, alvo.global_position)
	await quadros(6)
	await foto("pika_marca")
	M.ao_ferir(jogador, alvo, 10.0, alvo.global_position)
	await quadros(2)
	await foto("pika_eco")
	await quadros(30)
	# --- Moku: 2 cargas e envolto
	jogador.current_fruit_id = M.MOKU
	for i in 2:
		M.ao_ferir(jogador, alvo, 10.0, alvo.global_position)
	await quadros(6)
	await foto("moku_2_cargas")
	M.ao_ferir(jogador, alvo, 10.0, alvo.global_position)
	await quadros(10)
	await foto("moku_envolto")
	# --- Moku: quem é envolto é o jogador (véu 2D branco): o vizinho vai para o lugar do jogador
	vizinho.global_position = jogador.global_position
	for i in 3:
		M.ao_ferir(jogador, vizinho, 10.0, vizinho.global_position)
	print("FLASH_APOS_FUMACA ", root.get_node("ScreenFX").get("_flash"))
	await foto("moku_veu_no_jogador")
	print("FIM")
	quit(0)
