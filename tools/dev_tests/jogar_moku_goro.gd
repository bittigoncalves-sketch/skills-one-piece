extends SceneTree
## Sessão JOGÁVEL para o dono ver a Moku nova e a Goro V (02/12/2026). Save temporário, energia infinita, bonecos.
## F10 cicla Moku → Goro → Pika; F9 repõe os bonecos (o F é o Corpo de Fumaça da Moku).
## godot --path . -s tools/dev_tests/jogar_moku_goro.gd  (abre janela: só quando o dono pede)
var jogador
var falhas := 0
var total := 0

class Alvo extends CharacterBody3D:
	var health := 1000.0
	var hits := 0
	var recebido := 0.0
	func _ready() -> void:
		add_to_group(AlvosDeGolpe.GRUPO)
		var hb := Node3D.new()
		hb.name = "Hurtbox"
		add_child(hb)
		var c := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.4
		cap.height = 1.7
		c.shape = cap
		hb.add_child(c)
		var corpo := MeshInstance3D.new()
		var cm := CapsuleMesh.new()
		cm.radius = 0.4
		cm.height = 1.7
		corpo.mesh = cm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.85, 0.35, 0.25)
		corpo.material_override = mat
		corpo.position.y = 0.85
		add_child(corpo)
	func take_damage(valor: float, _origem: Vector3, _empurrao: Vector3, _stun: float) -> void:
		hits += 1
		recebido += valor
		health -= valor

func _init() -> void:
	rodar.call_deferred()

func conferir(condicao: bool, mensagem: String) -> void:
	total += 1
	if not condicao:
		falhas += 1
	print(("PASS " if condicao else "FALHA ") + mensagem)

func quadros(n: int) -> void:
	for i in n:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true
			jogador.max_energy = 4000.0
			jogador.energy = maxf(jogador.energy, 2000.0)
		await physics_frame
		await process_frame

func criar_alvo(p: Vector3) -> Alvo:
	var a := Alvo.new()
	current_scene.add_child(a)
	a.global_position = p
	return a

var modo
var prog
const FRUTAS := ["moku_moku", "goro_goro_mine_piece", "pika_pika_mine_piece"]   # F10 cicla as três logias refeitas
var fruta_i := 0
var bonecos: Array = []

func repor_bonecos() -> void:
	for b in bonecos:
		if is_instance_valid(b): b.queue_free()
	bonecos.clear()
	var frente: Vector3 = -jogador.global_transform.basis.z
	frente.y = 0.0
	frente = frente.normalized() if frente.length() > 0.1 else Vector3.FORWARD
	var lado: Vector3 = frente.cross(Vector3.UP)
	for k in 5:
		bonecos.append(criar_alvo(jogador.global_position + frente * (6.0 + 3.0 * k) + lado * (2.0 * (k - 2))))

func equipar() -> void:
	var id: String = FRUTAS[fruta_i]
	prog.fruta = id
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = "fruta"          # NENHUM_ITEM desligava can_use_fruit no 1º recálculo da progressão (achado no ciclo 25)
	modo.equipar_fruta(jogador, id)
	print("[jogar] equipada: ", id)

func _input_global() -> void:
	pass

func rodar() -> void:
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://jogar_moku_goro.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	if not is_instance_valid(jogador):
		printerr("Jogador não carregou")
		return
	prog = current_scene.get("progressao")
	equipar()
	await quadros(20)
	repor_bonecos()
	physics_frame.connect(func() -> void:
		if not is_instance_valid(jogador): return
		jogador.capacidades.can_use_fruit = true
		jogador.energy = jogador.max_energy
		if Input.is_key_pressed(KEY_F10) and not get_meta("f10", false):
			fruta_i = (fruta_i + 1) % FRUTAS.size()
			equipar()
		set_meta("f10", Input.is_key_pressed(KEY_F10))
		if Input.is_key_pressed(KEY_F9) and not get_meta("f9", false):
			repor_bonecos()
		set_meta("f9", Input.is_key_pressed(KEY_F9)))
	if OS.get_environment("SOP_CICLAR") != "":           # verificação automática do F10 (sem teclado): cicla e confere o controlador
		for k in FRUTAS.size():
			fruta_i = k
			equipar()
			await quadros(30)
			var ctl = jogador.get_node_or_null("FrutaMinePiece")
			if ctl == null:
				ctl = jogador.get_node_or_null("FrutaDoMod")
			print("[jogar] CICLO %s fruta_id=%s ctl=%s can_use_fruit=%s" % [FRUTAS[k], str(jogador.current_fruit_id), str(ctl != null or load("res://src/combat/goro_mine_piece/goro_goro_mine_piece.gd").de(jogador) != null), str(jogador.capacidades.can_use_fruit)])
		quit(0)
		return
	print("[jogar] pronto: Z/X/C/V segurar e soltar · F10 troca Moku → Goro → Pika · F = Corpo de Fumaça · F9 repõe bonecos")
