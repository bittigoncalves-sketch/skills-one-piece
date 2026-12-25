extends SceneTree
## Modo História: inimigo que tenta fugir, filho com IA, deformação e soltura.
var falhas := 0

class Cerebro extends Node:
	var passos := 0
	func _physics_process(_dt: float) -> void:
		passos += 1
		(get_parent() as CharacterBody3D).velocity = Vector3.RIGHT * 25.0

class Fugitivo extends CharacterBody3D:
	var health := 10000.0
	var golpes := 0
	var cerebro: Cerebro
	var visual: Node3D
	func _ready() -> void:
		add_to_group("enemy")
		collision_layer = 1
		collision_mask = 1
		var cs := CollisionShape3D.new()
		var forma := CapsuleShape3D.new()
		forma.radius = 0.35
		forma.height = 1.6
		cs.shape = forma
		add_child(cs)
		visual = Node3D.new()
		visual.name = "Visual"
		var mesh := MeshInstance3D.new()
		mesh.mesh = BoxMesh.new()
		visual.add_child(mesh)
		add_child(visual)
		cerebro = Cerebro.new()
		add_child(cerebro)
	func _physics_process(_dt: float) -> void:
		velocity.x = 25.0
		move_and_slide()
	func take_damage(valor: float, _origem := Vector3.ZERO, _rec := Vector3.ZERO, _stun := 0.0) -> void:
		health -= valor
		golpes += 1

class AlvoEstatico extends StaticBody3D:
	var health := 10000.0
	func _ready() -> void:
		add_to_group("enemy")
		var colisao := CollisionShape3D.new()
		var forma := BoxShape3D.new()
		forma.size = Vector3(0.8, 1.6, 0.8)
		colisao.shape = forma
		add_child(colisao)
	func _physics_process(dt: float) -> void:
		global_position.x += 12.0 * dt
	func take_damage(valor: float, _origem := Vector3.ZERO, _rec := Vector3.ZERO, _stun := 0.0) -> void:
		health -= valor

func _init() -> void:
	_rodar.call_deferred()

func ok(v: bool, msg: String) -> void:
	print(("PASS " if v else "FALHA ") + msg)
	if not v:
		falhas += 1

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://teste_yami_buraco_negro.json")
	root.get_node("GameFlow").start_story()
	for i in 1200:
		await physics_frame
		if current_scene != null and current_scene.has_method("jogador_local") and current_scene.jogador_local() != null:
			break
	var jogador = current_scene.jogador_local()
	if jogador == null:
		ok(false, "Player real disponível")
		quit(1)
		return
	jogador.global_position = Vector3(0, 2, -24)
	jogador.velocity = Vector3.ZERO
	await quadros(60)
	var origem: Vector3 = jogador.global_position
	var alvo := Fugitivo.new()
	current_scene.add_child(alvo)
	alvo.global_position = origem + Vector3(3, 0, -6.5)
	var bib := BibliotecaDeModelos.padrao()
	var animal = load("res://src/historia/animais/animal_da_ilha.gd").new()
	var ficha_animal := bib.ficha_de_animal("dawn_animal_urso")
	animal.montar(bib, "dawn_animal_urso", ficha_animal, {})
	current_scene.add_child(animal)
	animal.global_position = origem + Vector3(-4, 0, -6.5)
	animal.health = 10000.0
	animal.max_health = 10000.0
	var pirata = load("res://src/historia/east_blue/personagem_mine_piece.gd").new()
	var ficha_pirata := DadosEastBlue.ficha_do_modelo("mp_pirate_pirate4").duplicate(true)
	pirata.montar(ficha_pirata, "mp_pirate_pirate4")
	current_scene.add_child(pirata)
	pirata.global_position = origem + Vector3(0, 0, -10.0)
	pirata.health = 10000.0
	pirata.max_health = 10000.0
	var estatica := AlvoEstatico.new()
	current_scene.add_child(estatica)
	estatica.global_position = origem + Vector3(0, 0, -3.5)
	var base := alvo.visual.basis
	var corpo_base := alvo.basis
	var classe = load("res://src/combat/akumas/akuma_efeito.gd")
	var campo = classe.criar(jogador, "yami_yami", "C", true, Vector3.FORWARD, Vector3.ZERO, origem, 1401)
	await quadros(25)
	var d1: float = alvo.global_position.distance_to(campo._centro)
	var passos := alvo.cerebro.passos
	var molde := alvo.visual.basis
	await quadros(30)
	var d2: float = alvo.global_position.distance_to(campo._centro)
	ok(alvo.has_meta("captura_vento") and alvo.process_mode == Node.PROCESS_MODE_DISABLED, "captura suspende corpo e IA do inimigo")
	ok(animal.has_meta("captura_vento") and animal.process_mode == Node.PROCESS_MODE_DISABLED, "animal real da Dawn fica capturado")
	ok(pirata.has_meta("captura_vento") and pirata.process_mode == Node.PROCESS_MODE_DISABLED, "pirata Mine Piece real fica capturado")
	ok(estatica.has_meta("captura_vento") and estatica.process_mode == Node.PROCESS_MODE_DISABLED, "inimigo com corpo estático também fica capturado")
	ok(alvo.cerebro.passos == passos and d2 <= d1 + 0.15, "IA não anda nem vence a sucção (%.2f → %.2f)" % [d1, d2])
	ok(not molde.is_equal_approx(base) and alvo.basis.is_equal_approx(corpo_base), "espaguetificação muda visual e preserva corpo físico")
	ok(alvo.golpes > 0, "o dano do campo continua funcionando durante a captura")
	for i in 30:
		if float(campo._tique) > 0.0 and float(campo._tique) < 0.04:
			break
		await physics_frame
	var flash_terminou := true
	for mesh in animal._modelo.find_children("*", "GeometryInstance3D", true, false):
		var mat: Material = (mesh as GeometryInstance3D).material_overlay
		if mat is StandardMaterial3D and (mat as StandardMaterial3D).albedo_color.a > 0.12:
			flash_terminou = false
	ok(flash_terminou, "o flash do animal termina enquanto a IA continua presa")
	await quadros(210)
	ok(alvo.visual.basis.is_equal_approx(base), "explosão restaura a forma visual")
	ok(not alvo.has_meta("captura_vento") and (alvo.has_meta("arremesso_vento") or alvo.process_mode != Node.PROCESS_MODE_DISABLED), "explosão solta o inimigo")
	ok(not animal.has_meta("captura_vento") and not pirata.has_meta("captura_vento"), "explosão libera o animal e o pirata")
	ok(not estatica.has_meta("captura_vento"), "explosão libera o inimigo estático")
	await quadros(180)
	ok(alvo.process_mode != Node.PROCESS_MODE_DISABLED and not alvo.has_meta("arremesso_vento"), "inimigo recupera o processamento depois de cair")
	# Cancelar no meio e campos sobrepostos precisam liberar só o próprio controle.
	alvo.set_physics_process(false)
	alvo.global_position = origem + Vector3(2.5, 0, -6.5)
	alvo.set_physics_process(true)
	alvo.visible = false                 # invisibilidade não torna o inimigo imune à gravidade
	var c1 = classe.criar(jogador, "yami_yami", "C", true, Vector3.FORWARD, Vector3.ZERO, origem, 1402)
	var c2 = classe.criar(jogador, "yami_yami", "C", true, Vector3.FORWARD, Vector3.ZERO, origem, 1403)
	await quadros(20)
	ok(alvo.has_meta("captura_vento"), "inimigo invisível também é capturado")
	c1.queue_free()
	await quadros(5)
	ok(alvo.has_meta("captura_vento") and alvo.process_mode == Node.PROCESS_MODE_DISABLED, "cancelar um de dois campos não solta a captura restante")
	c2.queue_free()
	await quadros(100)
	ok(alvo.visual.basis.is_equal_approx(base) and not alvo.has_meta("captura_vento"), "cancelar todos restaura visual e libera a captura")
	alvo.visible = true
	# A arena usa outro controlador da Yami; ele deve cumprir o mesmo contrato.
	alvo.global_position = origem + Vector3(4, 0, -6.5)
	jogador.set_meta("yami_black_hole_active", true)
	var yami = load("res://src/effects/YamiFX.gd")
	var arena = yami.BlackHoleController.new(jogador, origem + Vector3(0, -0.8, -6.5), 10.0)
	current_scene.add_child(arena)
	var bloco = yami.YamiBlock.new(0.0, jogador)
	current_scene.add_child(bloco)
	bloco.global_position = arena.center + Vector3(2, -0.49, 0)
	bloco.landed = true
	await quadros(35)
	ok(alvo.has_meta("captura_vento") and alvo.process_mode == Node.PROCESS_MODE_DISABLED, "na arena, o mesmo inimigo fica imobilizado")
	ok(not alvo.visual.basis.is_equal_approx(base), "na arena, o alvo também é alongado")
	ok(arena.blocos_engolidos > 0, "na arena, registra o bloco sugado")
	jogador.set_meta("yami_black_hole_active", false)
	await quadros(8)
	ok(alvo.visual.basis.is_equal_approx(base) and not alvo.has_meta("captura_vento") and not bool(alvo.get_meta("in_black_hole", false)), "explosão da arena restaura e libera o inimigo")
	ok(not current_scene.find_children("FragmentoEjetado*", "MeshInstance3D", true, false).is_empty(), "explosão da arena ejeta o bloco sugado")
	# Uma entidade pode ser removida por morte ou troca de cena durante o efeito.
	var temporario := Fugitivo.new()
	current_scene.add_child(temporario)
	temporario.global_position = origem + Vector3(2, 0, -6.5)
	var c3 = classe.criar(jogador, "yami_yami", "C", true, Vector3.FORWARD, Vector3.ZERO, origem, 1404)
	await quadros(10)
	ok(temporario.has_meta("captura_vento"), "captura alvo que será removido")
	temporario.queue_free()
	await quadros(5)
	c3.queue_free()
	await quadros(3)
	var captura_yami = load("res://src/combat/akumas/yami_captura.gd")
	ok(captura_yami._por_alvo.is_empty(), "remoção durante a captura não deixa dono de movimento pendurado")
	print("YAMI_BURACO_NEGRO: %d falhas" % falhas)
	quit(1 if falhas else 0)
