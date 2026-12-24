extends SceneTree
## CUSTO DE CPU NO CONVIDADO do co-op: 80 fantoches (60 personagens + 20 bichos, corpo DISABLED) movidos pelo `EspelhoDeEntidades._convidado` real,
## alvos a 10 Hz como na rede, a até 15 m da câmera, e a vida caindo 1x por segundo em cada um. Rodar com `--fixed-fps 60` (ver medir_custo_npcs.gd).
## SOP_CENA=misto (23/12/2026): 80 entidades que chegam só com a DESCRIÇÃO, como na rede (24 moradores, 20 NPCs, 6 selvagens, 1 besta, 29 inimigos, 8 com
## mosquete); quem monta é o próprio espelho. Antes de `fantoches_do_coop.gd` as 51 primeiras eram cápsulas. "NASCENDO" = os quadros da montagem.
## ANTES x DEPOIS: a mesma sonda em duas cópias do projeto (antes e depois de `acordar_visual`/`animar_fantoche`), alternadas. GPU não é medida.
const Npcs := preload("res://tools/dev_tests/medir_custo_npcs.gd")
const N := 80
const QUADROS := 480
var nos: Array[Node3D] = []
var alvo: Array[Vector3] = []
var rumo: Array[Vector3] = []
var espelho: EspelhoDeEntidades
var vida := 1.0e6


func _init() -> void:
	rodar.call_deferred()


func rodar() -> void:
	seed(12345)
	var cena := Node3D.new()
	root.add_child(cena)
	current_scene = cena
	var cam := Camera3D.new()
	cam.position = Vector3(0, 2, 0)
	cena.add_child(cam)
	cam.current = true
	espelho = EspelhoDeEntidades.new()
	espelho.name = "EspelhoDeEntidades"
	cena.add_child(espelho)
	espelho.raiz = cena
	espelho.set_physics_process(false)          # sem rede aqui: a sonda chama `_convidado` uma vez por quadro
	if OS.get_environment("SOP_CENA") == "misto":
		await _misto()
		await _medir()
		return
	var bib := BibliotecaDeModelos.padrao()
	var especies := Npcs.BICHOS.filter(func(e): return bib.tem(e) and not bib.ficha_de_animal(e).is_empty())
	for i in N:
		var a := TAU * i / N * 3.0
		var onde := Vector3(cos(a), 0, sin(a)) * lerpf(4.0, 14.0, float(i) / N)
		var chave := "f%d" % i
		var no: Node3D
		var tipo := 0
		var visual := ""
		if i % 4 == 3 and not especies.is_empty():
			var b := AnimalDaIlha.new()
			var e: String = especies[(i / 4) % especies.size()]
			b.montar(bib, e, bib.ficha_de_animal(e), {})
			b.set_meta("chave_coop", chave)
			visual = e
			no = b
		else:
			var m: String = Npcs.PESSOAS[i % Npcs.PESSOAS.size()]
			var ficha: Dictionary = DadosEastBlue.ficha_do_modelo(m).duplicate(true)
			ficha["chefe"] = false
			var p := PersonagemMinePiece.new()
			p.set_meta("semente_da_variante", i * 7919)
			p.montar(ficha, m)
			p.add_to_group("fantoche_coop")
			no = p
		no.name = chave
		no.position = onde
		cena.add_child(no)
		no.process_mode = Node.PROCESS_MODE_DISABLED
		if espelho.has_method("acordar_visual"):
			espelho.call("acordar_visual", no)
		nos.append(no)
		alvo.append(onde)
		rumo.append(Vector3(cos(a * 2.0), 0, sin(a * 2.0)))
		espelho._cache[chave] = no
		espelho._alvos[chave] = [onde, 0.0, tipo, visual]
	for i in 150:
		_passo(i, true)
		await process_frame
	var vivos := nos.filter(func(n: Node) -> bool: return n.find_children("*", "AnimationPlayer", true, false).any(func(ap: Node) -> bool: return ap.can_process())).size()
	print("CENA convidado %d fantoches; AnimationPlayer ligado em %d; corpos processando %d" % [N, vivos, nos.filter(func(n): return n.can_process()).size()])
	await _medir()


func _misto() -> void:
	MapaMontador.biblioteca_em_uso()
	var visuais: Array[String] = []
	for i in 24:
		visuais.append("morador|%d|40" % (4000 + i * 37))
	var npcs := ["npc_ferreiro", "npc_pescador", "npc_dadan", "npc_makino", "npc_comida", "npc_vendedor_frutas", "npc_woop_slap", "npc_recrutador", "npc_genzo", "npc_armeiro"]
	for i in 20:
		visuais.append("npc|%s|" % npcs[i % npcs.size()])
	for id in ["zoro", "nami", "helmeppo", "dadan", "rika", "robin"]:
		visuais.append("selv|%s|200" % id)
	visuais.append("besta|besta_mar_bovina|6.00,14.00,16.00|idle|500")
	for i in 29:
		var p := PersonagemMinePiece.new()
		var ficha: Dictionary = DadosEastBlue.ficha("pirate")
		p.set_meta("semente_da_variante", 6 if i < 8 else 9 + i * 7919)
		p.montar(ficha, str(ficha.modelo))
		visuais.append(EspelhoDeEntidades._descrever(p))
		p.free()
	assert(visuais.size() == N)
	for i in N:
		var a := TAU * i / N * 3.0
		alvo.append(Vector3(cos(a), 0, sin(a)) * lerpf(4.0, 14.0, float(i) / N))
		rumo.append(Vector3(cos(a * 2.0), 0, sin(a * 2.0)))
		espelho._alvos["f%d" % i] = [alvo[i], 0.0, 0, visuais[i]]
	await process_frame
	var pior := 0.0
	var quadros := 0
	var total := Time.get_ticks_usec()
	while espelho._marcadores.size() < N and quadros < 600:
		var t := Time.get_ticks_usec()
		espelho._convidado(1.0 / 60.0)
		pior = maxf(pior, (Time.get_ticks_usec() - t) / 1000.0)
		quadros += 1
		await process_frame
	print("QUADRO NASCENDO %d corpos em %d quadros, pior chamada %.1f ms, total %.0f ms" % [N, quadros, pior, (Time.get_ticks_usec() - total) / 1000.0])
	for i in N:
		nos.append(espelho._marcadores["f%d" % i])
	for i in 150:
		_passo(i, true)
		await process_frame
	print("CENA misto %d entidades; capsulas %d; malhas %d" % [N, nos.filter(func(n): return n.get_script() == null).size(),
		current_scene.find_children("*", "MeshInstance3D", true, false).size()])


func _medir() -> void:
	await fase("convidado_parado", false, 0)
	await fase("convidado_andando", true, 0)
	await fase("convidado_apanhando", true, 60)
	var t: Array[int] = []
	for i in 300:
		_passo(i, true, false)
		var a := Time.get_ticks_usec()
		espelho._convidado(1.0 / 60.0)
		t.append(Time.get_ticks_usec() - a)
	t.sort()
	print("FUNCAO EspelhoDeEntidades._convidado x%d mediana=%.3f pior=%.3f ms" % [N, t[150] / 1000.0, t[-1] / 1000.0])
	quit()


func _passo(i: int, anda: bool, move := true) -> void:
	if i % 6 == 0:                              # pacote de 10 Hz
		for k in N:
			if anda:
				if Vector2(alvo[k].x, alvo[k].z).length() > 15.0:
					rumo[k] = -Vector3(alvo[k].x, 0, alvo[k].z).normalized()
				alvo[k] += rumo[k] * 0.25
			espelho._alvos["f%d" % k][0] = alvo[k]
	if move:
		espelho._convidado(1.0 / 60.0)


func fase(nome: String, anda: bool, periodo: int) -> void:
	var t: Array[float] = []
	await process_frame
	var antes := Time.get_ticks_usec()
	for i in QUADROS:
		_passo(i, anda)
		if periodo > 0:
			for k in N:
				if (i + k * 7) % periodo == 0:
					vida -= 5.0
					espelho._mostrar_vida("f%d" % k, vida)
		await process_frame
		var agora := Time.get_ticks_usec()
		t.append((agora - antes) / 1000.0)
		antes = agora
	t.sort()
	var soma := 0.0
	for v in t:
		soma += v
	print("QUADRO %s mediana=%.3f media=%.3f p95=%.3f p99=%.3f pior=%.3f ms" % [nome, t[t.size() / 2], soma / t.size(), t[int(t.size() * 0.95)], t[int(t.size() * 0.99)], t[-1]])
