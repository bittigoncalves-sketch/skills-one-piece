extends SceneTree
## Mosquete do jogador: clique com ele na barra atira, gasta pólvora e bala, fere o alvo à frente, recarrega e não soca.
const PROGRESSO := "user://test_mosquete.json"
var falhas := 0
var total := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(c: bool, m: String) -> void:
	total += 1
	print(("  ok " if c else "  FALHA ") + m)
	falhas += 0 if c else 1

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

# sem tela o mouse não fica capturado e o Player só recaptura no clique: o teste entrega o evento direto ao mosquete
func clique() -> void:
	get_first_node_in_group("player").get_node("MosqueteDoJogador").tratar(_ev())
	await quadros(2)

func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", PROGRESSO)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	var per = load("res://src/historia/progressao.gd").carregar(PROGRESSO)
	per.corpo = "masculino"
	per.salvar(PROGRESSO)
	root.get_node("GameFlow").start_story()
	await quadros(120)
	var j: Node3D = get_first_node_in_group("player")
	var prog = current_scene.get("progressao")
	var inv = prog.inventario
	var arma := j.get_node("MosqueteDoJogador")
	var Pilhas = load("res://src/inventario/inventario_minecraft.gd")
	var sel: int = inv.indice_na_mao() if inv.has_method("indice_na_mao") else Pilhas.HOTBAR_INI + inv.selecionado
	inv.slots[sel] = Pilhas.nova("arsenal:mosquete", 1)
	ok(arma.na_mao(), "mosquete selecionado na barra")
	var fonte := GDScript.new()
	fonte.source_code = "extends StaticBody3D\nvar health := 100000.0\nfunc take_damage(a, _o = Vector3.ZERO, _k = Vector3.ZERO, _h = 0.0):\n\thealth -= a\n"
	fonte.reload()
	var boneco := StaticBody3D.new()
	boneco.set_script(fonte)
	boneco.add_to_group("enemy")
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(2.0, 3.0, 0.6)
	forma.shape = caixa
	boneco.add_child(forma)
	current_scene.add_child(boneco)
	j.set("_yaw", 0.0)
	j.set("_pitch", 0.0)
	await quadros(30)
	await clique()
	ok(arma.disparos == 0, "sem munição não atira")
	inv.inserir(Pilhas.nova("arsenal:polvora", 3))
	inv.inserir(Pilhas.nova("arsenal:bala", 3))
	var mira: Vector3 = j._aim_target_point()          # o alvo vai para a linha da mira, 6 m à frente
	var plano := mira - j.global_position
	plano.y = 0.0
	boneco.global_position = j.global_position + plano.normalized() * 6.0 + Vector3(0, 1.2, 0)
	await quadros(5)
	var antes: float = boneco.health
	await clique()
	ok(arma.disparos == 1, "clicou e atirou")
	ok(inv.contar("arsenal:polvora") == 2 and inv.contar("arsenal:bala") == 2, "gastou 1 pólvora e 1 bala")
	await quadros(40)
	ok(antes - float(boneco.health) > 0.0, "a bala feriu o alvo a 6 m (%.0f)" % (antes - float(boneco.health)))
	await clique()
	ok(arma.disparos == 1, "recarregando não atira de novo")
	await quadros(170)
	await clique()
	ok(arma.disparos == 2, "depois da recarga atira")
	print("=== mosquete: %d/%d ===" % [total - falhas, total])
	quit(1 if falhas else 0)

func _ev() -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	return e
