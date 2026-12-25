extends SceneTree
## Medição por técnica das logias do Modo História (Moku, Pika, Goro): dano ao alvo, tempo até o 1º dano, custo de energia, recarga e
## CUSTO DE EXECUÇÃO (tempo de script/física por quadro, pico de nós, emissores de partícula, draw calls quando há renderização).
## Uso:  godot --headless --path . -s tools/dev_tests/medir_logias.gd            (dano, nós, script)  — linhas "MED|..."
##       (com display invisível + lavapipe, as colunas de draw calls/triângulos também saem; ver docs/frutas/MEDICAO_LOGIAS.md)
## Env: SOP_FRUTAS=moku,pika,goro filtra. Alvo: BonecoDeDuelo imóvel a 9 m, vida 100000 (não morre; mede o total).
const MAPA := "user://medir_logias_mapa.json"
const SAVE := "user://medir_logias_progresso.json"
var JANELA := int(OS.get_environment("SOP_JANELA")) if OS.get_environment("SOP_JANELA") != "" else 360   # quadros medidos por técnica (6 s); SOP_JANELA=150 para render por software (lento)
const DIST := 9.0
var AQUECER := int(OS.get_environment("SOP_AQUECER")) if OS.get_environment("SOP_AQUECER") != "" else 15   # quadros entre equipar e disparar (150 faz Moku/Pika NÃO dispararem: ver docs)
## SOP_ALVO=estatico troca o BonecoDeDuelo (esquiva; hurtbox pequena) por um bloco parado de hurtbox larga: mede o dano que o golpe CAUSARIA
## (White Launcher, Laser, Yasakani, Moku 25/30). SOP_GRUPO=N põe N-1 alvos extras num anel de 3 m: o dano medido é a SOMA (golpes em área).
class AlvoEstatico extends StaticBody3D:
	var health := 100000.0
	func parar() -> void:
		pass
	func take_damage(a: float, _o := Vector3.ZERO, _k := Vector3.ZERO, _h := 0.0) -> void:
		health -= a
var extras: Array = []
var p: Node3D
var alvo: Node3D
var modo
var G: GDScript
var linhas: Array[String] = []
var base_proc := 0.0
var base_fis := 0.0
var base_draw := 0
var base_tri := 0

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func tecla(codigo: Key, apertou: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = codigo
	e.physical_keycode = codigo
	e.pressed = apertou
	Input.parse_input_event(e)

func tecla_sel(c, apertou: bool) -> void:
	var mapa: Dictionary = c.mapa_de_teclas()
	for letra: String in mapa:
		if int(mapa[letra]) == c.selecao:
			tecla(OS.find_keycode_from_string(letra), apertou)
			return

func a_postos(c, goro) -> void:
	if c != null:
		c.cancelar()
		c.recarga = 0.0
		c.imunidade.clear()
	if goro != null:
		goro.encerrar()
		goro.recarga = 0.0
		goro.recargas.clear()
		goro.imunidade.clear()
	await quadros(40)
	p.global_position = Vector3(0, 1, 0)
	p.velocity = Vector3.ZERO
	p.set("_yaw", 0.0)
	p.set("_pitch", float(OS.get_environment("SOP_PITCH")) if OS.get_environment("SOP_PITCH") != "" else 0.0)      # SOP_PITCH: inclinação da mira (rad; negativo = para baixo) para técnicas de tiro
	p.call("_update_pivot")
	p.energy = p.max_energy
	alvo.call("parar")
	alvo.global_position = Vector3(0, 1, -DIST)
	alvo.set("health", 100000.0)
	for i in extras.size():
		var ang := TAU * float(i) / float(extras.size())
		extras[i].global_position = alvo.global_position + Vector3(cos(ang), 0.0, sin(ang)) * 3.0
		extras[i].set("health", 100000.0)
	await quadros(20)

## Equipa a fruta como a captura da Mera faz (com render, só `equipar_fruta` não basta: a progressão precisa da fruta ativa).
## Custo PARADO da fruta equipada (sem técnica): média de TIME_PROCESS/PHYSICS em 90 quadros menos a linha de base.
func medir_ocioso(nome: String) -> void:
	var sp := 0.0
	var sf := 0.0
	var pico := 0.0
	for i in 90:
		await physics_frame
		pico = maxf(pico, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		sp += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		sf += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	print("OCIOSO|%s|script_ms=%.3f|fisica_ms=%.3f|nos=%d|pico_script_ms=%.3f" % [nome, sp / 90.0 - base_proc, sf / 90.0 - base_fis, get_node_count(), pico])

func _novo_estatico(nome: String) -> Node3D:
	var d := AlvoEstatico.new()
	d.name = nome
	d.add_to_group("enemy")
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(1.6, 3.2, 1.6)
	forma.shape = caixa
	d.add_child(forma)
	current_scene.add_child(d)
	return d

func vida_total() -> float:
	var v := float(alvo.get("health"))
	for e in extras:
		v += float(e.get("health"))
	return v

func equipar(id: String) -> void:
	var prog = current_scene.get("progressao")
	if id != "" and prog != null:
		prog.fruta = id
		prog.fruta_ativa = true
		prog.skills["fruta"] = 1
		prog.item_ativo = "fruta"          # NENHUM_ITEM deixava item_em_uso() = "" → can_use_fruit falso no 1º recálculo (Mamaragan media 0)
	var t0 := Time.get_ticks_usec()
	modo.equipar_fruta(p, id)
	var ms := float(Time.get_ticks_usec() - t0) / 1000.0
	if id != "":
		print("EQUIPAR_MS|%s|%.1f" % [id, ms])

func emissores() -> int:
	var n := 0
	var pilha: Array[Node] = [current_scene]
	while not pilha.is_empty():
		var no: Node = pilha.pop_back()
		if (no is CPUParticles3D and (no as CPUParticles3D).emitting) or (no is GPUParticles3D and (no as GPUParticles3D).emitting):
			n += 1
		pilha.append_array(no.get_children())
	return n

## Mede uma técnica: `inicia`/`solta` são chamáveis; `energia` lê p.energy.
func medir(fruta: String, numero: int, nome: String, inicia: Callable, solta: Callable, segura_s: float, no_quadro_30 := Callable()) -> void:
	var vida0 := vida_total()
	var nos0 := get_node_count()
	var emis0 := emissores()
	var e0: float = p.energy
	inicia.call()
	var primeiro := -1
	var pico_nos := nos0
	var pico_emis := emis0
	var soma_proc := 0.0
	var pico_proc := 0.0
	var soma_fis := 0.0
	var pico_fis := 0.0
	var pico_draw := 0
	var pico_tri := 0
	var gasto := 0.0
	var amostras := 0
	var solto := false
	for f in JANELA:
		await physics_frame
		if f == 30 and no_quadro_30.is_valid():
			no_quadro_30.call()
		if f == 2:
			gasto = e0 - float(p.energy)
		if not solto and float(f) / 60.0 >= segura_s:
			solta.call()
			solto = true
		if primeiro < 0 and vida_total() < vida0 - 0.01:
			primeiro = f
		pico_nos = maxi(pico_nos, get_node_count())
		if f % 6 == 0:
			pico_emis = maxi(pico_emis, emissores())
		var tp := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		var tf := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		soma_proc += tp
		soma_fis += tf
		pico_proc = maxf(pico_proc, tp)
		pico_fis = maxf(pico_fis, tf)
		amostras += 1
		pico_draw = maxi(pico_draw, int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)))
		pico_tri = maxi(pico_tri, int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)))
	var dano := vida0 - vida_total()
	var linha := "MED|%s|%d|%s|gasto=%.0f|dano=%.1f|primeiro_s=%s|dps6s=%.1f|nos_pico=%d|emissores_pico=%d|extra_script_ms=%.3f|pico_script_ms=%.3f|extra_fisica_ms=%.3f|pico_fisica_ms=%.3f|draw_extra=%d|tri_extra=%d" % [
		fruta, numero, nome, gasto, dano, ("%.2f" % (primeiro / 60.0)) if primeiro >= 0 else "-", dano / 6.0,
		pico_nos - nos0, pico_emis, soma_proc / maxi(amostras, 1) - base_proc, pico_proc, soma_fis / maxi(amostras, 1) - base_fis, pico_fis, maxi(pico_draw - base_draw, 0), maxi(pico_tri - base_tri, 0)]
	linhas.append(linha)
	print(linha)

func rodar() -> void:
	await process_frame
	if DisplayServer.get_name() != "headless":
		Engine.max_physics_steps_per_frame = 1      # render por software é lento: 1 quadro desenhado = 1 tick (como captura_mera_nova.gd)
	modo = load("res://src/historia/ModoHistoria.gd")
	var mapa := MapaArquivo.carregar("res://tools/dev_tests/fixtures/mapa_baseplate.json")
	MapaArquivo.salvar(MAPA, mapa.mapa)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	modo.set("mapa_forcado", MAPA)
	modo.set("progresso_forcado", SAVE)
	root.get_node("GameFlow").start_story()
	await quadros(200 if DisplayServer.get_name() != "headless" else 120)
	p = get_first_node_in_group("player")
	var prog: ProgressaoDoPersonagem = current_scene.progressao
	prog.nivel = maxi(prog.nivel, 20)
	prog.mudou.emit()
	if OS.get_environment("SOP_ALVO") == "estatico" or OS.get_environment("SOP_GRUPO") != "":
		alvo = _novo_estatico("AlvoMedicao")
		for i in maxi(int(OS.get_environment("SOP_GRUPO")) - 1, 0):
			extras.append(_novo_estatico("AlvoExtra%d" % i))
	else:
		alvo = BonecoDeDuelo.new()
		alvo.name = "AlvoMedicao"
		current_scene.add_child(alvo)
	await quadros(10)
	if DisplayServer.get_name() != "headless":
		# Câmera FIXA (02/12/2026): sem ela o corpo que salta/sobe muda o que aparece na tela e o delta de draw/tri mistura efeito com mapa.
		var cam := Camera3D.new()
		cam.name = "CameraFixaMedicao"
		cam.fov = 75.0
		current_scene.add_child(cam)
		var meio: Vector3 = (p.global_position + alvo.global_position) * 0.5
		cam.global_position = meio + Vector3(0.0, 9.0, 16.0)
		cam.look_at(meio + Vector3(0.0, 2.0, 0.0), Vector3.UP)
		cam.make_current()
		await quadros(5)
	# Linha de base: o jogo parado (mapa, jogador, alvo) — o custo da técnica é o que passa disso.
	var sp := 0.0
	var sf := 0.0
	for i in 120:
		await physics_frame
		sp += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		sf += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	base_draw = int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	base_tri = int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	base_proc = sp / 120.0
	base_fis = sf / 120.0
	print("MED_BASE|script_ms=%.3f|fisica_ms=%.3f|nos=%d|draw=%d|tri=%d" % [base_proc, base_fis, get_node_count(), base_draw, base_tri])
	var filtro := OS.get_environment("SOP_FRUTAS")
	var quer := func(k: String) -> bool: return filtro == "" or filtro.contains(k)
	var controle = load("res://src/combat/frutas_mine_piece/controlador.gd")
	# ---- Moku e Pika: controlador genérico das frutas Mine Piece
	# 02/12/2026: a Moku antiga (moku_moku_mine_piece) saiu do jogo; a Moku nova (MokuMoku, teclas Z/X/C/V) é medida no fim.
	for def in [["pika", "pika_pika_mine_piece", [[21, "Laser", 0.5], [22, "Amano-Iwato", 0.3], [24, "Yata no Kagami", 0.3], [27, "Aceleração", 0.3], [29, "Yasakani no Magatama", 1.0]]]]:
		if not quer.call(def[0]):
			continue
		var antes_nos := {}
		for n in current_scene.find_children("*", "", true, false):
			antes_nos[n.get_instance_id()] = true
		for n in p.find_children("*", "", true, false):
			antes_nos[n.get_instance_id()] = true
		equipar(def[1])
		var curva := PackedStringArray()
		for i in 150:
			await physics_frame
			curva.append("%.0f" % (Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0))
		print("CURVA_APOS_EQUIPAR|%s|%s" % [def[0], ",".join(curva)])
		var novos_nos: Array = []
		for n in current_scene.find_children("*", "", true, false) + p.find_children("*", "", true, false):
			if not antes_nos.has(n.get_instance_id()):
				novos_nos.append("%s(%s)" % [n.name, n.get_class()])
		print("NOVOS_NOS|%s|%s" % [def[0], str(novos_nos).left(900)])
		await medir_ocioso(def[0])
		var c = controle.de(p)
		if c == null:
			print("MED|%s|sem controlador (fruta_id=%s, p=%s, atual=%s)" % [def[0], str(p.get("current_fruit_id")), str(p), str(current_scene.get("progressao").fruta if current_scene.get("progressao") != null else "?")])
			continue
		for t in def[2]:
			if OS.get_environment("SOP_TECNICAS") != "" and not (","+OS.get_environment("SOP_TECNICAS")+",").contains(","+str(t[0])+","):
				continue
			equipar("")      # estado limpo entre técnicas (uma técnica deixa invisibilidade/recarga/teclas presas na seguinte)
			await quadros(10)
			equipar(def[1])
			await quadros(AQUECER)      # aquecimento: nos ~100 quadros depois de equipar o custo é +30 ms de transitório (medido 02/12/2026), não da técnica
			c = controle.de(p)
			if c == null:
				print("MED|%s|%d|controlador sumiu" % [def[0], int(t[0])])
				continue
			await a_postos(c, null)
			c = controle.de(p)
			c.selecao = int(t[0])
			print("DEBUG pre %d: recarga=%s ativo=%s energia=%.0f/%.0f sel=%d teclas=%s" % [int(t[0]), str(c.recarga), str(c.ativo), float(p.energy), float(p.max_energy), c.selecao, str(c.mapa_de_teclas())])
			await medir(def[0], int(t[0]), str(t[1]), func() -> void: tecla_sel(controle.de(p), true), func() -> void: tecla_sel(controle.de(p), false), float(t[2]),
				(func() -> void: alvo.global_position = p.global_position + Vector3(0, 0, -DIST)) if int(t[0]) == 29 and def[0] == "pika" else Callable())
	# ---- Goro: controlador próprio
	if quer.call("goro"):
		G = load("res://src/combat/goro_mine_piece/goro_goro_mine_piece.gd")
		equipar(G.ID)
		await quadros(20)
		await medir_ocioso("goro")
		var goro = G.de(p)
		if goro != null:
			for t in [[21, "Vari", 0.1], [22, "El Thor", 0.2], [23, "Sango", 0.2], [25, "Mamaragan", 0.3], [29, "Raigo", 0.3]]:
				equipar("")
				await quadros(10)
				equipar(G.ID)
				await quadros(150)      # aquecimento (ver a nota acima)
				goro = G.de(p)
				if OS.get_environment("SOP_TECNICAS") != "" and not (","+OS.get_environment("SOP_TECNICAS")+",").contains(","+str(t[0])+","):
					continue
				await a_postos(null, goro)
				if int(t[0]) == 29:      # o Raigo só existe com o buff da Mamaragan (60 s de tempestade)
					goro.selecao = 25
					goro.usar(true)
					await physics_frame
					goro.usar(false)
					await quadros(60)
					await a_postos(null, goro)
				goro.selecao = int(t[0])
				print("DEBUG goro %d: ativa=%s livre=%s sessao=%s recarga=%s validos=%s energia=%.0f/%.0f custo=%.0f tempestade=%s" % [int(t[0]), str(goro.fruta_ativa()), str(p.corpo_livre_para_golpe()), str(goro.sessao_de(int(t[0]))), str(goro.recargas.get(int(t[0]), 0.0)), str(goro.numeros_validos()), float(p.energy), float(p.max_energy), goro.energia_de(int(t[0])), str(goro.get("tempestade"))])
				await medir("goro", int(t[0]), str(t[1]), func() -> void: goro.usar(true), func() -> void: goro.usar(false), float(t[2]))
	# ---- Moku nova (MokuMoku no controlador das frutas): segura além do PREPARO e solta, como o jogador
	if quer.call("moku"):
		var ordem: Array = ["Z", "X", "C", "V"] if OS.get_environment("SOP_REPETIR") == "" else OS.get_environment("SOP_REPETIR").split(",")   # SOP_REPETIR=Z,Z: 1º uso x repetição
		for t: String in ordem:
			if OS.get_environment("SOP_TECNICAS") != "" and not (","+OS.get_environment("SOP_TECNICAS")+",").contains(","+t+","):
				continue
			equipar("")
			await quadros(10)
			equipar("moku_moku")
			await quadros(150)
			if t == ordem[0]:
				await medir_ocioso("moku")         # referência: o pico do quadro SEM golpe, no mesmo modo (com/sem tela)
			var ctl = p.get_node_or_null("FrutaMinePiece")
			if ctl == null or ctl.get("moku") == null:
				print("MED|moku|%s|sem MokuMoku" % t)
				continue
			await a_postos(null, null)
			ctl = p.get_node_or_null("FrutaMinePiece")
			await medir("moku", int(MokuRegras.NUMERO[t]), str(t), func() -> void: ctl.usar_tecla(t, true), func() -> void: ctl.usar_tecla(t, false), float(MokuRegras.PREPARO[t]) + 0.1)
	print("MEDICAO_FIM %d técnicas" % linhas.size())
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	quit(0)
