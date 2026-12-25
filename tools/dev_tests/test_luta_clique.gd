extends SceneTree
## Entrada real no Modo História: clique, Z e X, dano e cadência do soco.
var p: Node3D
var c: Node
var alvo: Node3D
var falhas := 0
var passou := 0

class Alvo extends StaticBody3D:
	var health := 50000.0
	var hits := 0
	func take_damage(d: float, _origem := Vector3.ZERO, _kb := Vector3.ZERO, _stun := 0.0) -> void:
		health -= d
		hits += 1

func _init() -> void:
	_rodar.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func ok(nome: String, cond: bool) -> void:
	print("%s %s" % ["OK" if cond else "FALHA", nome])
	if cond: passou += 1
	else: falhas += 1

func clique(apertou: bool) -> void:
	var evento := InputEventMouseButton.new()
	evento.button_index = MOUSE_BUTTON_LEFT
	evento.pressed = apertou
	Input.parse_input_event(evento)

func tecla(codigo: Key, apertou: bool) -> void:
	var evento := InputEventKey.new()
	evento.keycode = codigo
	evento.physical_keycode = codigo
	evento.pressed = apertou
	Input.parse_input_event(evento)

func limpar() -> void:
	await frames(5)
	c.recargas.clear()
	c.imunidade.clear()
	p.global_position = Vector3(0, 1, 0)
	p.velocity = Vector3.ZERO
	p.energy = p.max_energy
	p.health = p.max_health
	p._yaw = 0.0
	p._pitch = 0.0
	p._update_pivot()
	alvo.position = Vector3(0, 1, -1.6)
	alvo.hits = 0
	alvo.health = 50000.0
	await frames(5)

func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_luta_clique.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_luta_clique.json"))
	root.get_node("GameFlow").start_story()
	await frames(120)
	p = get_first_node_in_group("player")
	c = load("res://src/combat/frutas_mine_piece/controlador.gd").de(p)
	var a := Alvo.new()
	a.collision_layer = 1
	var col := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(1.2, 2.0, 1.2)
	col.shape = caixa
	a.add_child(col)
	current_scene.add_child(a)
	a.add_to_group("enemy")
	alvo = a
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# O driver headless não captura mouse; o toque usa os mesmos eventos.
	var toque = load("res://src/ui/ToqueHud.gd")
	toque.forcar = true
	await limpar()
	ok("Luta ativa", c != null and c.fruta_ativa())
	ok("clique, Z e X mapeados", c.mapa_de_teclas() == {"CLIQUE": 1, "Z": 2, "X": 3})
	var menu = current_scene.get_node("HistoriaHud").get("_tecnicas")
	await frames(5)
	ok("HUD mostra clique, Z e X", menu.get("_linhas")["Soco"].tecla.text == "M1" and menu.get("_linhas")["Soco pesado"].tecla.text == "Z" and menu.get("_linhas")["Sequência de socos"].tecla.text == "X")
	clique(true)
	await frames(1)
	ok("primeiro clique começa com a pose do punho direito", c.executor._soco_da_direita and c._clipe == "punch_right")
	clique(false)
	ok("clique inicia técnica 1", c.ativo and c.selecao == 1)
	await frames(22)
	ok("soco do clique acerta uma vez e termina em cerca de 0,3 s", alvo.hits == 1 and not c.ativo)
	clique(true)
	await frames(1)
	ok("segundo clique usa a pose do punho esquerdo", not c.executor._soco_da_direita and c._clipe == "punch_left")
	clique(false)
	await frames(20)
	ok("outro clique rápido acerta novamente", alvo.hits == 2)
	await limpar()
	clique(true)
	await frames(2)
	var primeira_mao: bool = c.executor._soco_da_direita
	await frames(22)
	ok("segurar alterna a mão na repetição", c.executor._soco_da_direita != primeira_mao)
	await frames(51)
	clique(false)
	await frames(25)
	var hits_ao_soltar: int = alvo.hits
	await frames(25)
	ok("segurar repete e soltar para", hits_ao_soltar >= 3 and alvo.hits == hits_ao_soltar and not c.ativo)
	await limpar()
	clique(true)
	await frames(5)
	var hud = current_scene.get_node("HistoriaHud")
	hud.abrir_mochila()
	await frames(30)
	var hits_no_menu: int = alvo.hits
	await frames(30)
	ok("abrir menu interrompe a repetição mesmo sem evento de soltar", hud.is_menu_open() and not c.segurando and alvo.hits == hits_no_menu)
	clique(false)
	hud.alternar_central()
	await frames(3)
	await limpar()
	tecla(KEY_Z, true)
	await frames(1)
	tecla(KEY_Z, false)
	ok("Z inicia soco pesado", c.ativo and c.selecao == 2)
	await frames(100)
	ok("soco pesado acerta", alvo.hits == 1)
	await limpar()
	tecla(KEY_X, true)
	await frames(1)
	tecla(KEY_X, false)
	ok("X inicia sequência", c.ativo and c.selecao == 3)
	await frames(180)
	ok("sequência acerta várias vezes", alvo.hits >= 7 and not c.ativo)
	await limpar()
	tecla(KEY_C, true)
	await frames(1)
	tecla(KEY_C, false)
	await frames(20)
	ok("C não dispara técnica da Luta", not c.ativo and alvo.hits == 0)
	print("LUTA_CLIQUE %d passaram / %d falhas" % [passou, falhas])
	quit(1 if falhas else 0)
