extends SceneTree
## A carga adiada termina e entrega o MESMO chão e fundo da carga inteira.
##   godot --headless --path . -s tools/dev_tests/test_carga_adiada.gd
var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(c: bool, m: String) -> void:
	print(("  ✅ " if c else "  ❌ ") + m)
	falhas += 0 if c else 1

func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://test_carga_adiada.json")
	modo.set("carregar_tudo_forcado", 0)          # sem janela o jogo carrega tudo; aqui vale o modo real
	var per = load("res://src/historia/progressao.gd").carregar(modo.progresso_forcado)
	per.corpo = "masculino"
	per.local_salvo = {}
	per.salvar(modo.progresso_forcado)
	root.get_node("GameFlow").start_story()
	var t0 := Time.get_ticks_msec()
	while (MonitorDeCarga.ativo or get_first_node_in_group("player") == null) and Time.get_ticks_msec() - t0 < 180000:
		await process_frame
	print("  carga: %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	var raiz: Node = current_scene.get("_raiz_do_mapa")
	var adiada := raiz.get_node(CargaAdiada.NOME) as CargaAdiada
	var streaming = current_scene.get("_streaming")
	ok(adiada.pendentes() > 0, "ao nascer ainda há trabalho adiado (%d)" % adiada.pendentes())
	var longe := raiz.get_node("RelevoEmBlocos_ilha_marineford")
	ok(longe.get_node("Grade").tiles_colisao.is_empty(), "ilha distante nasce sem colisão")
	await streaming.garantir("ilha_marineford")
	var n: int = longe.get_node("Grade").tiles_colisao.size()
	ok(n > 0, "ir até lá monta a colisão na hora (%d faixas)" % n)
	t0 = Time.get_ticks_msec()
	while adiada.pendentes() > 0 and Time.get_ticks_msec() - t0 < 120000:
		await process_frame
	ok(adiada.pendentes() == 0, "o resto termina sozinho (%.1f s)" % ((Time.get_ticks_msec() - t0) / 1000.0))
	var sem := get_nodes_in_group(RelevoEmBlocos.GRUPO).filter(func(c): return c.get_node("Grade").tiles_colisao.is_empty())
	ok(sem.is_empty(), "toda ilha tem colisão no fim %s" % str(sem.map(func(c): return c.name)))
	var repetidas := longe.get_children().filter(func(c): return String(c.name).begins_with("Faixa_")).size()
	ok(repetidas == n, "a ilha pedida na hora não foi montada duas vezes")
	print("\n%s" % ("TUDO CERTO" if falhas == 0 else "%d FALHA(S)" % falhas))
	quit(1 if falhas else 0)
