extends SceneTree
## Abre o jogo (COM janela) no Modo História e leva o personagem à Dawn Island, na entrada sul da praça do moinho — para o dono
## verificar a ilha a pé (03/12/2026). Usa um save TEMPORÁRIO (`user://ver_dawn.json`): o save de verdade não é tocado.
##   "$(./find_godot.sh)" --path . --script tools/dev_tests/abrir_na_dawn.gd
## Opcional: `SOP_DAWN_ONDE=bar` põe o personagem diante da Makino; `SOP_DAWN_ONDE=chegada` deixa o personagem no ponto de chegada padrão da ilha (borda oeste) em vez da praça.

const ILHA := "ilha_vila_comercio"
const PRACA := Vector3(2250, 0, 200)        # 35 m ao sul do moinho, olhando para ele


func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://ver_dawn.json")
	modo.set("ilha_de_teste", ILHA)
	root.get_node("GameFlow").start_story()
	var p: Node3D = null
	for i in 3600:
		await physics_frame
		p = get_first_node_in_group("player")
		if p != null and current_scene != null and current_scene.has_method("ir_a_ilha"):
			break
	if p == null:
		push_error("o jogador não nasceu")
		return
	# espera a ilha montar e o jogador chegar (ilha_de_teste já o leva à borda oeste)
	for i in 1800:
		await physics_frame
		if p.global_position.x > 1900.0:
			break
	print("DAWN chegada: ", p.global_position)
	if OS.get_environment("SOP_DAWN_ONDE") == "chegada":
		return
	for i in 120:
		await physics_frame
	var q := PhysicsRayQueryParameters3D.create(PRACA + Vector3.UP * 80.0, PRACA + Vector3.DOWN * 20.0)
	var hit := root.get_world_3d().direct_space_state.intersect_ray(q)
	var y: float = float(hit["position"].y) + 1.2 if not hit.is_empty() else 4.0
	p.global_position = Vector3(PRACA.x, y, PRACA.z)
	p.set("velocity", Vector3.ZERO)
	_olhar(p, Vector3(2250, y, 150))
	print("DAWN praça: ", p.global_position)
	if OS.get_environment("SOP_DAWN_ONDE") == "bar":
		_no_bar(p)


## `SOP_DAWN_ONDE=bar`: na frente do balcão, olhando a Makino (missão do Higuma e bebidas). Espera o NPC nascer (streaming da ilha).
func _no_bar(p: Node3D) -> void:
	var makino: Node3D = null
	for i in 600:
		for n in current_scene.find_children("*", "NpcDaIlha", true, false):
			if str(n.get("tipo")) == "npc_makino":
				makino = n
		if makino != null:
			break
		await physics_frame
	if makino == null:
		push_warning("Makino não encontrada: o jogador fica na praça")
		return
	var frente := -makino.global_basis.z
	frente.y = 0.0
	var alvo := makino.global_position + frente.normalized() * 3.0
	p.global_position = Vector3(alvo.x, makino.global_position.y + 0.3, alvo.z)
	p.set("velocity", Vector3.ZERO)
	_olhar(p, makino.global_position)
	print("DAWN bar: ", p.global_position, " Makino em ", makino.global_position)


## Vira a VISTA do jogador para `alvo` sem girar o corpo. O CameraRig é filho do corpo e gira em espaço LOCAL, mas o movimento usa `_yaw` no
## espaço do MUNDO: um `look_at` no corpo somava o giro à câmera e o W andava de lado (bug relatado pelo dono, 03/12/2026).
func _olhar(p: Node3D, alvo: Vector3) -> void:
	p.rotation = Vector3.ZERO
	var d := alvo - p.global_position
	var yaw := atan2(-d.x, -d.z)
	p.set("_yaw", yaw)
	var modelo: Node3D = p.get("_char_model")
	if modelo != null:
		modelo.rotation.y = yaw
