extends SceneTree
## LAG DO BOSS SMOKER (relatório de teste, 09/12/2026: "boss smoker responsável por lag altíssimo quando dispara skills"). No MAPA REAL nasce o Smoker (IA do mod
## `AISmokerProcedure`) a ~7 m do jogador (imune, alvo forçado) e, para CADA golpe de GOLPES, FORÇA o golpe pelo `StartTechniqueEntityProcedure` (o sorteio da IA é aleatório e
## deixava a medição sem golpe) e mede ~5 s por RELÓGIO DE PAREDE entre quadros (os monitores TIME_PROCESS ficam parados em headless).
##   systemd-run --user --scope -p MemoryMax=6G godot --headless --path . --script tools/dev_tests/medir_smoker.gd [-- ficha_id [golpes,separados,por,virgula]]
## Saída: `SMK golpe N: medio= p95= pior= ms nos_max= | top rótulos do pior quadro`.
const QUADROS := 300
var GOLPES: Array = [21, 23, 25, 30]


func quadros(n: int) -> void:
	for i in n:
		await physics_frame


func _init() -> void:
	rodar.call_deferred()


func rodar() -> void:
	var ficha_id := "smoker"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		ficha_id = args[0]
	if args.size() > 1:
		GOLPES = Array(args[1].split(",")).map(func(x): return int(x))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://medir_smoker.json")
	root.get_node("GameFlow").start_story()
	await quadros(450)
	var j = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	j.max_health = 100000.0
	j.health = 100000.0
	await quadros(10)
	var boss := PersonagemMinePiece.new()
	boss.montar(DadosEastBlue.ficha(ficha_id), "mp_" + ficha_id)
	var frente: Vector3 = -j.global_basis.z
	boss.position = j.global_position + frente * 7.0 + Vector3.UP * 0.5
	boss.ponto_de_origem = boss.position
	current_scene.add_child(boss)
	await quadros(30)
	if boss.cerebro != null:
		boss.cerebro.alvo = j
	await quadros(10)
	var ent: McEntidade = boss.ia_do_mod._ent if boss.ia_do_mod != null else null
	if ent == null:
		print("SMK ia_do_mod sem entidade")
		quit(1)
		return
	var mundo = Mc.argumentos_de(ent).get("world")
	for golpe in GOLPES:
		ent.getPersistentData().putDouble("skill", 0.0)
		await quadros(40)                                       # deixa o golpe anterior acabar
		Cronometro.ligado = true
		var nos0 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		Mc.proc(&"StartTechniqueEntityProcedure").execute(mundo, ent, 0.0, float(golpe), 60.0)
		var tempos: Array[float] = []
		var pior := 0.0
		var rotulos_pior := ""
		var nos_max := nos0
		var t_ant := Time.get_ticks_usec()
		for i in QUADROS:
			await physics_frame
			var t_ago := Time.get_ticks_usec()
			var ms := float(t_ago - t_ant) / 1000.0
			t_ant = t_ago
			tempos.append(ms)
			nos_max = maxi(nos_max, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
			var q := Cronometro.fechar_quadro()
			if ms > pior:
				pior = ms
				var ks := q.keys()
				ks.sort_custom(func(x, y): return q[x][0] > q[y][0])
				var txt := []
				for k in ks.slice(0, int(OS.get_environment("SMK_TOP") if OS.get_environment("SMK_TOP") != "" else "5")):
					txt.append("%s=%.0fms(%d)" % [k, q[k][0] / 1000.0, q[k][1]])
				rotulos_pior = " | ".join(txt)
		var ord := tempos.duplicate()
		ord.sort()
		var soma := 0.0
		for t in tempos:
			soma += t
		print("SMK golpe %d: medio=%.1f p95=%.1f pior=%.1f ms | nos %d→%d | %s" % [golpe, soma / tempos.size(), ord[int(ord.size() * 0.95)], pior, nos0, nos_max, rotulos_pior])
	quit(0)
