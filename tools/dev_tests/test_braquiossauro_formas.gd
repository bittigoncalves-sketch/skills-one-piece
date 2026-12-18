extends SceneTree
## Braquiossauro: J percorre humano → híbrida → completa → humano (e Shift o inverso), o corpo humano some, os clipes dos golpes
## tocam e os efeitos de demonstração do GLB ficam escondidos. Também a frente do Buggy novo no cais.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_braquiossauro_formas.gd

var total := 0
var falhas := 0


func _init() -> void:
	rodar.call_deferred()


func ok(cond: bool, msg: String) -> void:
	total += 1
	falhas += 0 if cond else 1
	print(("  ✅ " if cond else "  ❌ ") + msg)


func quadros(n: int) -> void:
	for i in n:
		await physics_frame


func rodar() -> void:
	var buggy := VariantesDeHumanoide.objeto_de_cena("pi_buggy_ref", true)
	ok(is_zero_approx((buggy.get_child(0) as Node3D).rotation.y), "Buggy do cais olha para −Z, como o modelo antigo")
	buggy.free()
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_braquio.json")
	root.get_node("GameFlow").start_story()
	await quadros(120)
	var jogador = get_first_node_in_group("player")
	jogador.set_meta("damage_immune", true)
	var id := FormaBraquiossauro.FRUTA
	var prog = ItensDoMod.progressao(self)
	prog.comer_fruta(id)
	prog.fruta_ativa = true
	prog.item_ativo = "fruta"
	modo.equipar_fruta(jogador, id)
	await quadros(20)
	var c = jogador.get_node_or_null("FrutaMinePiece")
	ok(c != null and c.pode_transformar(), "a fruta aceita transformar")
	ok(FormaBraquiossauro.disponivel(), "os dois modelos importados")
	await passo(c, false)
	var f := FormaBraquiossauro.de(jogador)
	ok(f != null and not f.completa, "J → híbrida")
	ok(jogador.get_meta(FormaZoan.META_ATIVA, false), "o corpo humano some")
	if f != null:
		conferir_modelo(f)
		await conferir_locomocao(f, jogador, "híbrida")
		for tecla in ["Z", "X", "C", "V"]:
			FormaBraquiossauro.tocar(jogador, tecla)
			ok(f._anim.current_animation == FormaBraquiossauro.CLIPES[tecla], "híbrida: clipe de " + tecla)
	await passo(c, false)
	f = FormaBraquiossauro.de(jogador)
	ok(f != null and f.completa, "J → completa")
	if f != null:
		conferir_modelo(f)
		await conferir_locomocao(f, jogador, "completa")
		for tecla in ["Z", "X", "C", "V"]:
			FormaBraquiossauro.tocar(jogador, tecla)
			ok(f._anim.current_animation == FormaBraquiossauro.CLIPES[tecla], "completa: clipe de " + tecla)
	await passo(c, false)
	ok(FormaBraquiossauro.de(jogador) == null and c.forma_atual() == 0, "J → humano")
	await passo(c, true)
	f = FormaBraquiossauro.de(jogador)
	ok(f != null and f.completa, "Shift+J → completa")
	await passo(c, true)
	f = FormaBraquiossauro.de(jogador)
	ok(f != null and not f.completa, "Shift+J → híbrida")
	await passo(c, true)
	ok(FormaBraquiossauro.de(jogador) == null, "Shift+J → humano")
	print("BRAQUIO ok=%d falhas=%d" % [total - falhas, falhas])
	quit(1 if falhas > 0 else 0)


func passo(c, para_tras: bool) -> void:
	c.transformar(para_tras)
	await quadros(200)                 # o mod demora ~2 s a mudar o atributo de forma


func conferir_modelo(f: FormaBraquiossauro) -> void:
	var efeitos := f.find_children("Efeito*", "MeshInstance3D", true, false)
	ok(not efeitos.is_empty() and efeitos.all(func(m): return not m.visible), "efeitos de demonstração escondidos")
	ok(f._cabeca != null, "osso da cabeça encontrado")
	var frente: Vector3 = f.global_basis.x.normalized()                 # o arquivo olha para +X
	var jogador := get_first_node_in_group("player")
	var rumo: Vector3 = -(jogador.get("_char_model") as Node3D).global_basis.z.normalized()
	ok(frente.dot(rumo) > 0.99, "o modelo olha para onde o jogador olha")


## Anda: o clipe entra e o osso da perna sai do repouso; todos os sons existem.
func conferir_locomocao(f: FormaBraquiossauro, jogador, forma: String) -> void:
	for nome in ["andar", "correr", "salto"]:
		ok(f._anim.has_animation("loco/" + nome) and f._anim.get_animation("loco/" + nome).get_track_count() >= 10, forma + ": clipe " + nome)
	var esq: Skeleton3D = f.find_children("*", "Skeleton3D", true, false)[0]
	var perna := esq.find_bone("Coxa.L") if esq.find_bone("Coxa.L") >= 0 else esq.find_bone("Braco.Tras.L")
	f._golpe_ate = 0.0
	f._anim.play("loco/andar")
	f._anim.seek(0.0, true)
	var a := esq.get_bone_pose_rotation(perna)
	f._anim.seek(0.3, true)
	ok(a.angle_to(esq.get_bone_pose_rotation(perna)) > 0.1, forma + ": a perna se move ao andar")
	for n in ["rugido", "passo", "z_salto", "z_impacto", "x_carga", "x_raio", "c_missil", "v_laser"]:
		ok(ResourceLoader.exists(FormaBraquiossauro.SONS % n), forma + ": som " + n)
