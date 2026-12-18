extends SceneTree
## NPCs QUE ANDAM (09/12/2026: "permitir que os NPCs também se movimentem, incluindo os de missões"). No MAPA REAL:
## (1) um morador elegível, com o jogador longe (mas ativo), SAI do lugar, volta a parar, nunca passa de RAIO do lar e nunca afunda;
## (2) com o jogador a ≤ PARA_PERTO ele PARA; (3) `em_conversa`/`em_cena`/fixo (guarda, pescador) ficam exatamente onde estão;
## (4) o sorteio é determinístico (dois sorteadores com o mesmo nome escolhem os mesmos pontos); (5) a chave `VagarDoNpc.ligado=false` congela todos.
var _ok_n := 0
var _falhas := 0

func _ok(c: bool, msg: String) -> void:
	if c:
		_ok_n += 1
		print("PASS ", msg)
	else:
		_falhas += 1
		print("FAIL ", msg)

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func _init() -> void:
	rodar.call_deferred()

## Roda `segundos` de relógio do NPC em passos de 0,1 s e devolve [distância máx. ao lar, y mínimo, distância total andada, vezes que parou depois de andar].
func simular(npc: Node3D, lar: Vector3, segundos: float) -> Array:
	var maxd := 0.0
	var miny := 1e9
	var andou := 0.0
	var anterior := npc.global_position
	var parou := 0
	var andando_antes := false
	for i in int(segundos / 0.1):
		npc.call("_process_corpo", 0.1)
		var p: Vector3 = npc.global_position
		var d := Vector2(p.x - anterior.x, p.z - anterior.z).length()
		andou += d
		var andando := d > 0.01
		if andando_antes and not andando:
			parou += 1
		andando_antes = andando
		maxd = maxf(maxd, Vector2(p.x - lar.x, p.z - lar.z).length())
		miny = minf(miny, p.y)
		anterior = p
	return [maxd, miny, andou, parou]

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://test_npcs_vagando.json")
	get_root().get_node("GameFlow").start_story()
	await quadros(450)
	var j = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	var elegiveis: Array[Node3D] = []
	var fixos: Array[Node3D] = []
	for n in get_nodes_in_group("npc"):
		var f: Dictionary = n.call("ficha_propria") if n.has_method("ficha_propria") else {}
		if f.is_empty():
			continue
		if bool(f.get("fixo", false)) or not str(f.get("item", "")).is_empty() or f.has("vestir"):
			fixos.append(n)
		elif float(n.get("piso_minimo")) < -1.0e8:
			elegiveis.append(n)
	print("INFO NPCs: %d elegíveis, %d fixos" % [elegiveis.size(), fixos.size()])
	_ok(elegiveis.size() > 0, "há NPC elegível no mapa")
	# o mais perto do jogador que tenha chão firme à volta (o teste escolhe pelo próprio vagar: tenta até achar quem ande)
	elegiveis.sort_custom(func(a, b): return a.global_position.distance_squared_to(j.global_position) < b.global_position.distance_squared_to(j.global_position))
	var amostra: Node3D = null
	var res: Array = []
	var lar_do_amostra := Vector3.ZERO
	for npc in elegiveis.slice(0, 12):
		npc.set("_assentado", true)
		var lar: Vector3 = npc.global_position
		j.global_position = lar + Vector3(25.0, 0.0, 0.0)               # longe (>4 m) e ativo (<60 m)
		j.velocity = Vector3.ZERO
		await quadros(5)
		var r := simular(npc, lar, 120.0)
		if float(r[2]) > 2.0:
			amostra = npc
			res = r
			lar_do_amostra = lar
			break
		npc.global_position = lar
	_ok(amostra != null, "algum NPC elegível se mexe em 120 s de jogo")
	if amostra != null:
		print("INFO %s: máx %.1f m do lar, y mín %.2f (lar y %.2f), andou %.1f m, parou %d vezes" % [amostra.name, res[0], res[1], lar_do_amostra.y, res[2], res[3]])
		_ok(float(res[0]) <= VagarDoNpc.RAIO + 0.6, "nunca passa do raio do lar (%.1f ≤ %.1f)" % [res[0], VagarDoNpc.RAIO + 0.6])
		_ok(float(res[1]) >= lar_do_amostra.y - 1.6, "nunca afunda nem cai (y mín %.2f; lar %.2f)" % [res[1], lar_do_amostra.y])
		_ok(int(res[3]) >= 1, "para depois de andar (alterna andar/parar: %d)" % int(res[3]))
		# (2) jogador perto: para
		amostra.global_position = lar_do_amostra
		j.global_position = amostra.global_position + Vector3(2.0, 0.0, 0.0)
		await quadros(5)
		var antes: Vector3 = amostra.global_position
		var rp := simular(amostra, lar_do_amostra, 20.0)
		_ok(float(rp[2]) < 0.05, "com o jogador a 2 m o NPC não anda (andou %.2f m)" % float(rp[2]))
		# (3) em conversa e em cena
		j.global_position = lar_do_amostra + Vector3(25.0, 0.0, 0.0)
		await quadros(3)
		for meta in ["em_conversa", "em_cena"]:
			amostra.set_meta(meta, true)
			var p0: Vector3 = amostra.global_position
			var rm := simular(amostra, lar_do_amostra, 30.0)
			_ok(float(rm[2]) < 0.05, "com `%s` o NPC fica no lugar (andou %.2f m)" % [meta, float(rm[2])])
			amostra.set_meta(meta, false)
		# (5) chave geral
		VagarDoNpc.ligado = false
		var rd := simular(amostra, lar_do_amostra, 30.0)
		_ok(float(rd[2]) < 0.05, "com a chave desligada ninguém anda (andou %.2f m)" % float(rd[2]))
		VagarDoNpc.ligado = true
	# (3b) fixos
	var moveu_fixo := 0
	for n in fixos.slice(0, 6):
		n.set("_assentado", true)
		var lar_f: Vector3 = n.global_position
		j.global_position = lar_f + Vector3(25.0, 0.0, 0.0)
		await quadros(3)
		var rf := simular(n, lar_f, 60.0)
		if float(rf[2]) > 0.05:
			moveu_fixo += 1
	_ok(moveu_fixo == 0, "guarda/pescador/instrutor (fixos) não vagam (moveram %d de %d)" % [moveu_fixo, mini(fixos.size(), 6)])
	# (4) determinismo do sorteio
	var a := VagarDoNpc._hash("npc_teste", 3)
	var b := VagarDoNpc._hash("npc_teste", 3)
	var c := VagarDoNpc._hash("npc_teste", 4)
	_ok(a == b and a != c, "o sorteio é determinístico por (nome, contador)")
	print("NPCS_VAGANDO %d conferem | %d divergem" % [_ok_n, _falhas])
	quit(1 if _falhas else 0)
