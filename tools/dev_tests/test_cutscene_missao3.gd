extends SceneTree
## Cutscene da missão 3 (27/11/2026): o player de vídeo (`CutsceneDeVideo`) e o gatilho no `ResgateDoBau`. Roda com --headless.
var falhas := 0
var total := 0
var pulos: Array[bool] = []


func _init() -> void:
	rodar.call_deferred()


func ok(c: bool, t: String) -> void:
	total += 1
	if not c:
		falhas += 1
	print(("  ✅ " if c else "  ❌ ") + t)


func quadros(n: int) -> void:
	for i in n:
		await process_frame


func rodar() -> void:
	# --- arquivos ---
	for a in ["res://assets/cutscenes/missao3_oferta.ogv", "res://assets/cutscenes/missao3_entrega.ogv"]:
		ok(FileAccess.file_exists(a) and FileAccess.get_file_as_bytes(a).size() > 500000, "vídeo existe e tem corpo: " + a.get_file())

	# --- player: arquivo ausente não prende ninguém ---
	ok(CutsceneDeVideo.tocar(root, "res://assets/cutscenes/nao_existe.ogv") == null, "arquivo ausente: não toca (devolve null)")
	ok(not paused, "e o jogo não fica pausado")

	# --- player: toca, pausa o jogo, pula, devolve ---
	var c := CutsceneDeVideo.tocar(root, "res://assets/cutscenes/missao3_oferta.ogv")
	ok(c != null, "cria o player para o vídeo da oferta")
	c.terminou.connect(func(p: bool): pulos.append(p))
	await quadros(3)
	ok(paused, "o jogo fica PAUSADO durante a cutscene")
	ok(c.tocando(), "o vídeo está tocando")
	c.pular()
	await quadros(2)
	ok(not paused and pulos == [true] and not is_instance_valid(c), "pular: devolve o jogo (despausa), avisa `terminou(true)` e some")
	# já estava pausado antes (menu): continua pausado depois
	paused = true
	var c2 := CutsceneDeVideo.tocar(root, "res://assets/cutscenes/missao3_entrega.ogv")
	await quadros(2)
	c2.pular()
	await quadros(2)
	ok(paused, "se o jogo JÁ estava pausado antes, continua pausado depois")
	paused = false
	# Esc depois da graça pula; antes dela não
	var c3 := CutsceneDeVideo.tocar(root, "res://assets/cutscenes/missao3_oferta.ogv")
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	c3._input(esc)
	ok(c3.tocando(), "Esc antes de 0,4 s não pula (a tecla que fechou o diálogo)")
	c3._tempo = 1.0
	c3._input(esc)
	await quadros(2)
	ok(not is_instance_valid(c3) and not paused, "Esc depois da graça pula")

	# --- gatilho no ResgateDoBau ---
	var prog := ProgressaoDoPersonagem.new()
	var gravado: Array[String] = []
	var no := ResgateDoBau.new()
	no.progressao = prog
	no.tocador = func(a: String) -> Variant:
		gravado.append(a.get_file())
		return null
	root.add_child(no)
	no._observar_cutscenes()
	ok(gravado.is_empty(), "primeira leitura só grava a linha de base: nada toca")
	prog.missoes["resgate_do_bau"] = {"estado": "aceita", "abates": 0}
	RegrasDoResgateDoBau.comecar(prog)
	no._observar_cutscenes()
	ok(gravado == ["missao3_oferta.ogv"], "missão começou ao vivo: toca a OFERTA (%s)" % str(gravado))
	no._observar_cutscenes()
	ok(gravado.size() == 1, "não repete a oferta")
	prog.missoes["resgate_do_bau"] = {"estado": "entregue", "abates": 1}
	no._observar_cutscenes()
	ok(gravado == ["missao3_oferta.ogv", "missao3_entrega.ogv"], "missão entregue ao vivo: toca a ENTREGA (%s)" % str(gravado))
	no._observar_cutscenes()
	ok(gravado.size() == 2, "não repete a entrega")
	# save que JÁ tem a missão entregue: carregar não toca nada
	var gravado2: Array[String] = []
	var no2 := ResgateDoBau.new()
	no2.progressao = prog
	no2.tocador = func(a: String) -> Variant:
		gravado2.append(a)
		return null
	root.add_child(no2)
	no2._observar_cutscenes()
	no2._observar_cutscenes()
	ok(gravado2.is_empty(), "carregar um save com a missão já entregue NÃO toca cutscene")
	# desligada
	var prog3 := ProgressaoDoPersonagem.new()
	var gravado3: Array[String] = []
	var no3 := ResgateDoBau.new()
	no3.progressao = prog3
	no3.cutscenes_ligadas = false
	no3.tocador = func(a: String) -> Variant:
		gravado3.append(a)
		return null
	root.add_child(no3)
	no3._observar_cutscenes()
	prog3.missoes["resgate_do_bau"] = {"estado": "entregue", "abates": 1}
	no3._observar_cutscenes()
	ok(gravado3.is_empty(), "com `cutscenes_ligadas = false` nada toca")
	# a recompensa continua vindo da tabela do jogo, intacta
	var d := preload("res://src/historia/missoes/missoes.gd").dados("resgate_do_bau")
	ok(int(d["xp"]) == 700 and int(d["ouro"]) == 20 and str(d["fruta"]) == "ushi_ushi_giraffe", "recompensa do jogo intacta: 700 XP, 20 moedas, Ushi Ushi (Girafa)")

	print("\n%d/%d" % [total - falhas, total])
	quit(1 if falhas > 0 else 0)
