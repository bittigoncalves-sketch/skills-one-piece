extends SceneTree
## Pika, mira assistida (06/12/2026, dono: "demais precisam ser consertados na questão de acerto de inimigos"): com o inimigo FORA do centro do retículo
## (20° para o lado), o Yata no Kagami (C), a Aceleração (V) e o Yasakani (B) ainda o acertam. Save/mapa isolados.
const MAPA := "user://test_pika_mira_assistida_mapa.json"
const SAVE := "user://test_pika_mira_assistida_progresso.json"
const ID := "pika_pika_mine_piece"
const FLECHAS: int = preload("res://src/combat/frutas_mine_piece/pika.gd").YASAKANI_FLECHAS_POR_TICK
const ANTIGA := "pika_pika_no_mi_mine_piece"
const ESCALA := 4.0 / 10.0   # PerfilDeFrutas.escala_do_mod: número do mod (1/10) × ajuste de combate 4 (02/12/2026)
var falhas := 0
var passou := 0
var luzes_criadas := 0
var ondas_criadas := 0

class Alvo extends Node3D:
	var health := 1000.0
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
		caixa.size = Vector3(4, 2, 2)
		cs.shape = caixa
		hb.add_child(cs)
	func take_damage(dano: float, _origem := Vector3.ZERO, _empurrao := Vector3.ZERO, _stun := 0.0) -> void:
		health -= dano

func _init() -> void:
	PerfilDeFrutas.preco_de_teste = 0      # este teste confere os preços normais
	rodar.call_deferred()

func rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	var controle = load("res://src/combat/frutas_mine_piece/controlador.gd")
	var mapa := MapaArquivo.carregar("res://tools/dev_tests/fixtures/mapa_baseplate.json")
	MapaArquivo.salvar(MAPA, mapa.mapa)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	modo.set("mapa_forcado", MAPA)
	modo.set("progresso_forcado", SAVE)
	node_added.connect(func(n: Node) -> void:
		var sc: Script = n.get_script()
		if sc != null and sc.resource_path.ends_with("luz_pika.gd"):
			luzes_criadas += 1
		if sc != null and sc.resource_path.ends_with("onda_de_impacto_mine_piece.gd"):
			ondas_criadas += 1)
	root.get_node("GameFlow").start_story()
	await quadros(120)
	var p = get_first_node_in_group("player")
	process_frame.connect(func() -> void:
		if is_instance_valid(p) and p._camera != null: tremor_max = maxf(tremor_max, p._camera.trauma()))
	var prog: ProgressaoDoPersonagem = current_scene.progressao

	prog.ouro = PerfilDeFrutas.preco_na_loja(ID)
	var loja = load("res://src/historia/npcs/loja_de_frutas.gd").new()
	loja.executar(prog, null, "comprar", ID)
	prog.comer_fruta_comprada(ID)
	await quadros(15)
	var c = controle.de(p)
	conferir("controlador da Pika ativo", c != null and c.fruta_ativa())
	if c == null:
		finalizar(modo)
		return
	p.set_meta("damage_immune", true)
	var alvo := Alvo.new()
	current_scene.add_child(alvo)
	await a_postos(p, c, alvo)
	var graus := 20.0
	var posicao := Vector3(-sin(deg_to_rad(graus)) * 14.0, 1.2, -cos(deg_to_rad(graus)) * 14.0)

	# ---- C: Yata no Kagami
	await a_postos(p, c, alvo)
	alvo.global_position = posicao
	c.selecao = 24
	tecla_sel(c, true)
	await quadros(1)
	tecla_sel(c, false)
	await quadros(70)
	conferir("Yata no Kagami: com o alvo a 20° do retículo, chega nele (%.1f m)" % p.global_position.distance_to(alvo.global_position), p.global_position.distance_to(alvo.global_position) < 4.0)
	conferir("e o chute fere (%.2f)" % (1000.0 - alvo.health), 1000.0 - alvo.health > 0.0)

	# ---- V: Aceleração
	await a_postos(p, c, alvo)
	alvo.global_position = posicao
	c.selecao = 27
	tecla_sel(c, true)
	await quadros(1)
	tecla_sel(c, false)
	await quadros(80)
	conferir("Aceleração: mergulha no alvo a 20° do retículo e o fere (%.2f)" % (1000.0 - alvo.health), 1000.0 - alvo.health > 0.0)

	# ---- B: Yasakani
	await a_postos(p, c, alvo)
	alvo.global_position = posicao
	p._pitch = -0.8
	p._update_pivot()
	c.selecao = 29
	tecla_sel(c, true)
	await quadros(1)
	tecla_sel(c, false)
	await quadros(140)
	conferir("Yasakani: as flechas CURVAM até o alvo a 20° do retículo e o ferem (%.2f)" % (1000.0 - alvo.health), 1000.0 - alvo.health > 0.0)
	finalizar(modo)

func tecla_fisica(codigo: Key, apertou: bool) -> void:
	var evento := InputEventKey.new()
	evento.physical_keycode = codigo
	evento.keycode = codigo
	evento.pressed = apertou
	Input.parse_input_event(evento)

var tremor_max := 0.0
func a_postos(p, c, alvo) -> void:
	print("TREMOR|tecnica %d|%.2f" % [c.selecao, tremor_max])    # maior trauma da câmera na técnica anterior (só com tela)
	tremor_max = 0.0
	c.cancelar()
	c.recarga = 0.0
	c.imunidade.clear()
	if c.corpo != null:
		c.corpo.desfazer()
	p.global_position = Vector3(0, 1, 0)
	p.velocity = Vector3.ZERO
	p._yaw = 0.0
	p._pitch = 0.0
	p._update_pivot()
	p.energy = p.max_energy
	if alvo != null:
		alvo.global_position = Vector3(0, 1.2, -9)
		alvo.health = 1000.0
	await quadros(30)

## A tecla (Z X C V B N) da técnica em `c.selecao`.
func tecla_sel(c, apertou: bool) -> void:
	var mapa: Dictionary = c.mapa_de_teclas()
	for letra: String in mapa:
		if int(mapa[letra]) == c.selecao:
			tecla(OS.find_keycode_from_string(letra), apertou)
			return


func tecla(codigo: Key, apertou: bool, shift := false) -> void:
	var evento := InputEventKey.new()
	evento.keycode = codigo
	evento.physical_keycode = codigo
	evento.pressed = apertou
	evento.shift_pressed = shift
	Input.parse_input_event(evento)

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func conferir(nome: String, ok: bool) -> void:
	if ok: passou += 1
	else: falhas += 1
	print("%s %s" % ["OK" if ok else "FALHA", nome])

func capturar(nome: String) -> void:
	if DisplayServer.get_name() == "headless" or not "--capturar" in OS.get_cmdline_user_args():
		return
	await RenderingServer.frame_post_draw
	var pasta := "res://art_src/validation/frutas_mine_piece"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(pasta))
	var imagem := root.get_texture().get_image()
	conferir("captura " + nome, imagem.save_png(pasta.path_join(nome + ".png")) == OK)

func finalizar(modo) -> void:
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	print("PIKA_MINE_PIECE %d passaram / %d falhas" % [passou, falhas])
	quit(1 if falhas else 0)
