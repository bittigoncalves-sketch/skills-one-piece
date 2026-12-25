extends SceneTree
# ============================================================================
#  MEDE ONDE CAI CADA TÉCNICA DOS INIMIGOS FORTES (05/12/2026) e grava `AvisosDeTecnica.ARQUIVO` (o aviso vermelho no jogo lê dali).
#  Para cada personagem forte do spawn natural (`AvisosDeTecnica.forte`): a IA do mod de verdade, com o jogador como alvo a 4, 10 e 16 m, por
#  `--ticks` ticks em cada distância. Os invólucros de StartTechnique/RangeAttack anotam o início da técnica e cada cubo de dano no referencial do
#  atacante; `AvisosDeTecnica.resumir` vira faixa ou disco + a carga típica até o 1º dano. Técnica que nunca acertou não entra (sem área inventada).
#    "$(./find_godot.sh)" --headless --fixed-fps 60 --path . --script tools/dev_tests/medir_avisos_de_tecnica.gd [-- --ticks=400 --so=cabaji]
#  Rodar de novo ao regerar as procedures do mod ou ao mudar as fichas (o JSON diz quando e com quantos ticks foi medido).
# ============================================================================
var ticks := 800
var so := ""
var refazer := false
const DISTANCIAS := [4.0, 10.0, 16.0]


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ticks="):
			ticks = int(a.trim_prefix("--ticks="))
		elif a.begins_with("--so="):
			so = a.trim_prefix("--so=")
		elif a == "--refazer":
			refazer = true
	rodar.call_deferred()


func quadros(n: int) -> void:
	for i in n:
		await physics_frame


func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	var arquivo := "user://medir_avisos_de_tecnica.json"
	var pe := ProgressaoDoPersonagem.carregar(arquivo)
	pe.corpo = "masculino"                            # sem corpo o Modo História para na criação de personagem
	pe.salvar(arquivo)
	modo.set("progresso_forcado", arquivo)
	root.get_node("GameFlow").start_story()
	var jogador: CharacterBody3D = null
	var limite := Time.get_ticks_msec() + 180000      # a carga corre em tempo REAL (threads); com --fixed-fps os quadros passam bem mais rápido
	while Time.get_ticks_msec() < limite:
		await physics_frame
		jogador = get_first_node_in_group("player")
		if jogador != null:
			break
	if jogador == null:
		print("AVISOS sem jogador")
		quit(1)
		return
	await quadros(60)
	jogador.set_meta("damage_immune", false)          # invulnerável, o mod larga o alvo e nenhuma técnica sai
	jogador.max_health = 1.0e9
	jogador.health = 1.0e9
	var ids: Array = []
	var depois: Array = []                            # East Blue primeiro (é onde o jogador está); o resto depois
	for e in SpawnNaturalMinePiece.entradas_que_nascem():
		var f := DadosEastBlue.ficha(str(e["id"]))
		if true:                                      # 12/12/2026: TODO inimigo tem aviso (antes só os fortes)
			(ids if str(e.get("regra", "")) == "east_blue" else depois).append(str(e["id"]))
	ids.append_array(depois)
	if not so.is_empty():
		ids = Array(so.split(","))
	var arquivo_atual: Variant = JSON.parse_string(FileAccess.get_file_as_string(AvisosDeTecnica.ARQUIVO)) if FileAccess.file_exists(AvisosDeTecnica.ARQUIVO) else null
	var ja_medidos: Array = arquivo_atual.get("personagens", []) if arquivo_atual is Dictionary else []
	if not refazer and so.is_empty():
		ids = ids.filter(func(i) -> bool: return not (i in ja_medidos))     # retoma de onde parou (a medição inteira passa de 1 h)
	print("AVISOS a medir: %d personagens (%d já medidos)" % [ids.size(), ja_medidos.size()])
	AvisosDeTecnica.gravando = true
	AvisosDeTecnica.amostras.clear()
	AvisosDeTecnica.iniciadas.clear()
	AvisosDeTecnica.amostras_dano.clear()
	AvisosDeTecnica.amostras_voo.clear()
	var por_personagem := {}
	for id in ids:
		var antes := AvisosDeTecnica.amostras.size()
		for d in DISTANCIAS:
			var pers := PersonagemMinePiece.new()
			pers.montar(DadosEastBlue.ficha(id), str(DadosEastBlue.ficha(id).get("modelo", "")))
			pers.position = jogador.global_position + Vector3(0, 0, -d)
			pers.ponto_de_origem = pers.position
			current_scene.add_child(pers)
			await quadros(3)
			if pers.cerebro != null:
				pers.cerebro.alvo = jogador
			if pers.ia_do_mod == null or not pers.ia_do_mod.tem_ia():
				pers.queue_free()
				break
			var mundo: McMundo = McEntidade.de(pers).level()
			IaDoMod.ligada = true
			var ponto := jogador.global_position
			for t in ticks:
				jogador.health = jogador.max_health
				jogador.global_position = ponto            # o golpe arremessa o jogador: o inimigo perdia o alvo e parava de usar técnicas
				jogador.velocity = Vector3.ZERO
				if not pers.vivo():
					break
				if pers.cerebro != null and pers.cerebro.alvo == null:
					pers.cerebro.foi_atacado(jogador)      # neutro (o Zoro East Blue só revida): mede como se o jogador o tivesse provocado
				pers.ia_do_mod.um_tick()
				mundo.tick()
				if OS.get_environment("AVISOS_DEBUG") != "" and t % 20 == 0:     # diagnóstico: estado da IA do mod a cada 1 s
					var pd = McEntidade.de(pers).getPersistentData()
					print("AVISOS_DBG t=%d skill=%s cnt_x=%s alvo=%s cool=%s espadas=%s" % [t, pd.getDouble("skill"), pd.getDouble("cnt_x"), McEntidade.de(pers).getTarget() != null,
						Mc.proc(&"LogicCooldownCombatProcedure").execute(McEntidade.de(pers)), Mc.proc(&"GetSwordNumProcedure").execute(McEntidade.de(pers))])
				await quadros(3)                       # 1 tick do mod = 3 quadros de física a 60 Hz (projéteis andam no tempo certo)
			IaDoMod.ligada = false
			var alvo_mod := McEntidade.de(pers).getTarget() if is_instance_valid(pers) else null
			print("AVISOS   %s a %.0f m: alvo do mod no fim = %s, vivo = %s" % [id, d, "jogador" if alvo_mod != null and alvo_mod.no == jogador else str(alvo_mod), pers.vivo()])
			pers.queue_free()
			await quadros(2)
		por_personagem[id] = AvisosDeTecnica.amostras.size() - antes
		_gravar([id])                                  # grava a cada personagem: uma interrupção não perde o que já foi medido
		var dele := AvisosDeTecnica.iniciadas.keys().filter(func(k: String) -> bool: return k.begins_with(id + ":"))
		print("AVISOS %-22s iniciou %s | com dano por área: %s" % [id, dele.map(func(k): return "%s×%d" % [k.get_slice(":", 1), AvisosDeTecnica.iniciadas[k]]),
			dele.filter(func(k): return AvisosDeTecnica.amostras.has(k)).map(func(k): return k.get_slice(":", 1))])
	AvisosDeTecnica.gravando = false
	print("AVISOS_GRAVADO em %s" % AvisosDeTecnica.ARQUIVO)
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	quit()


## Junta as amostras desta rodada no arquivo (mantém as técnicas e personagens já medidos antes).
func _gravar(novos: Array) -> void:
	var anterior: Variant = JSON.parse_string(FileAccess.get_file_as_string(AvisosDeTecnica.ARQUIVO)) if FileAccess.file_exists(AvisosDeTecnica.ARQUIVO) else null
	var tecnicas: Dictionary = anterior.get("tecnicas", {}) if anterior is Dictionary else {}
	var personagens: Array = anterior.get("personagens", []) if anterior is Dictionary else []
	for k in AvisosDeTecnica.amostras:
		var a: Dictionary = AvisosDeTecnica.amostras[k]
		var danos: Array = AvisosDeTecnica.amostras_dano.filter(func(x: Array) -> bool: return x[0] == k).map(func(x: Array) -> float: return x[1])
		var voos: Array = AvisosDeTecnica.amostras_voo.filter(func(x: Array) -> bool: return x[0] == k).map(func(x: Array) -> float: return x[1])
		var velho: Dictionary = tecnicas.get(k, {}) if tecnicas.get(k) is Dictionary else {}
		tecnicas[k] = AvisosDeTecnica.resumir(a["cubos"], a["primeiro"], danos, voos)
		if (tecnicas[k] as Dictionary).get("voo", {}).is_empty() and not (velho.get("voo", {}) as Dictionary).is_empty():
			tecnicas[k]["voo"] = velho["voo"]          # o voo é raro e depende da distância do robô: uma rodada sem ele NÃO apaga o já medido
		if OS.get_environment("AVISOS_CUBOS") != "":
			print("CUBOS %s %s" % [k, JSON.stringify((a["cubos"] as Array).map(func(c: Array) -> Array: return [snappedf(c[0], 0.1), snappedf(c[1], 0.1), snappedf(c[2], 0.1)]))])
	for id in novos:
		if not (id in personagens):
			personagens.append(id)
	var chaves := tecnicas.keys()
	chaves.sort()
	var ordenadas := {}
	for k in chaves:
		ordenadas[k] = tecnicas[k]
	var saida := {"medido_em": Time.get_date_string_from_system(), "ticks_por_distancia": ticks, "distancias_m": DISTANCIAS,
		"fonte": "tools/dev_tests/medir_avisos_de_tecnica.gd", "personagens": personagens, "tecnicas": ordenadas}
	var f := FileAccess.open(AvisosDeTecnica.ARQUIVO, FileAccess.WRITE)
	f.store_string(JSON.stringify(saida, "\t", false))
	f.close()
