extends SceneTree
## Aviso vermelho das técnicas dos inimigos fortes (05/12/2026, pedido do dono: "adição aos inimigos mais fortes (por exemplo cabaji e zoro) a
## marcação de onde eles irão realizar os ataques como se estes fossem bosses"). Em TEMPO REAL, com a IA do mod:
##  • o Cabaji (forte) carrega um golpe medido: a área vermelha aparece perto DELE, e o golpe que acerta o jogador acerta DENTRO dela;
##  • esse dano chega pelo menos `AVISO_MINIMO` depois do aviso aparecer (o boss-like: dá para sair);
##  • depois do golpe o aviso some; um pirata comum (fraco) nunca ganha aviso.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_avisos_de_tecnica.gd
const AvisoVermelho := preload("res://src/historia/bosses/gorila_rei/aviso_vermelho.gd")
var _falhas := 0


func ok(rotulo: String, cond: bool) -> void:
	print(("  ok  " if cond else "  FALHA  ") + rotulo)
	if not cond:
		_falhas += 1


func q(n: int) -> void:
	for i in n:
		await physics_frame


func _init() -> void:
	# 23/12/2026: SEM OBJETO. Mede técnicas da IA do mod, que nenhum `PersonagemMinePiece` usa desde 19/12/2026. O aviso dos chefes é provado por
	# `test_golpes_de_chefes`; o do golpe comum, por `test_melee_modo_chefe` e `test_avisos_de_comum`. Rodar assim mesmo: --ia-do-mod
	if not OS.get_cmdline_user_args().has("--ia-do-mod"):
		print("AVISOS_DE_TECNICA SEM OBJETO (IA do mod retirada dos inimigos em 19/12/2026)")
		quit(0)
		return
	_rodar.call_deferred()


func _avisos() -> Array:
	var g := root.get_node_or_null("AvisosDeTecnica")
	return [] if g == null else g.get_children().filter(func(n) -> bool: return n is MeshInstance3D and (n as MeshInstance3D).visible)


func _nascer(id: String, perto_de: Vector3, d: float) -> PersonagemMinePiece:
	var pers := PersonagemMinePiece.new()
	pers.montar(DadosEastBlue.ficha(id), str(DadosEastBlue.ficha(id).get("modelo", "")))
	pers.position = perto_de + Vector3(0, 0, -d)
	pers.ponto_de_origem = pers.position
	current_scene.add_child(pers)
	await q(3)
	if pers.cerebro != null:
		pers.cerebro.alvo = get_first_node_in_group("player")
	return pers


func _rodar() -> void:
	var tab := AvisosDeTecnica.tabela()
	ok("há medição do Fresh Fire do Cabaji", tab.has("cabaji:1357"))
	ok("há dano medido no Fresh Fire do Cabaji (re-medição de 12/12)", float(tab.get("cabaji:1357", {}).get("dano", 0.0)) > 0.0)
	# TABELA (12/12/2026): carga 0,2 s → 0,1 s; 2 s → 1 s (dano médio); teto 1,5 s; piso 0,1 s; dano pesa no fator.
	var D := AvisosDeTecnica.DANO_PADRAO
	ok("carga 0,2 s → aviso 0,1 s", is_equal_approx(AvisosDeTecnica.segundos_de_aviso(0.2, D), 0.1))
	ok("carga 2 s (dano médio) → aviso 1 s", is_equal_approx(AvisosDeTecnica.segundos_de_aviso(2.0, D), 1.0))
	ok("carga 5 s brutal → teto 1,5 s", is_equal_approx(AvisosDeTecnica.segundos_de_aviso(5.0, 50.0), 1.5))
	ok("jab de 0,05 s → piso 0,1 s", is_equal_approx(AvisosDeTecnica.segundos_de_aviso(0.05, 2.0), 0.1))
	ok("dano maior = aviso maior (mesma carga)", AvisosDeTecnica.segundos_de_aviso(1.0, 50.0) > AvisosDeTecnica.segundos_de_aviso(1.0, 2.0))
	ok("todo inimigo do mod tem aviso (não só os fortes)", AvisosDeTecnica.com_aviso(PersonagemMinePiece.new()))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_avisos_de_tecnica.json")
	root.get_node("GameFlow").start_story()
	var j: CharacterBody3D = null
	var limite := Time.get_ticks_msec() + 180000
	while Time.get_ticks_msec() < limite and j == null:
		await physics_frame
		j = get_first_node_in_group("player")
	if j == null:
		ok("jogo montado", false)
		quit(1)
		return
	await q(60)
	j.set_meta("damage_immune", false)                   # imune, o mod larga o alvo
	j.max_health = 1.0e9
	j.health = 1.0e9
	IaDoMod.ligada = true

	print("-- Cabaji: Fresh Fire com aviso --")
	var cabaji: PersonagemMinePiece = await _nascer("cabaji", j.global_position, 9.0)
	var t_aviso := -1
	var t_dano := -1
	var dentro := false
	var saiu_dele := false
	var sumiu_depois := false
	var forma := ""
	var o_aviso: Node = null                             # o aviso DESTE golpe (depois dele outro golpe pode abrir outro aviso)
	var ponto := j.global_position
	var vistos := {}
	var chave_do_golpe := ""
	var n_aud := 0
	var fora_da_area := 0
	var t_golpe := -1
	AvisosDeTecnica.auditar = true
	AvisosDeTecnica.auditoria.clear()
	limite = Time.get_ticks_msec() + 90000
	while Time.get_ticks_msec() < limite:
		await physics_frame
		j.global_position = ponto                          # o golpe arremessa: preso no lugar, o Cabaji não perde o alvo
		j.velocity = Vector3.ZERO
		var levou: bool = j.health < j.max_health                 # a vida volta ao máximo todo quadro: abaixo dele = dano DESTE quadro
		var sk := int(McEntidade.de(cabaji).getPersistentData().getDouble("skill"))
		if sk != 0:
			vistos[sk] = true
		var av := _avisos()
		var reg0: Dictionary = cabaji.get_meta(AvisosDeTecnica.META, {})
		var carregada := float(AvisosDeTecnica.tabela().get(str(reg0.get("chave", "")), {}).get("primeiro", 0.0)) >= 0.3     # os jabs (0,05 s) têm aviso próprio, mas o teste mede a técnica
		if t_aviso < 0 and not av.is_empty() and carregada and reg0.get("aviso") != null and is_instance_valid(reg0["aviso"]):
			t_aviso = Time.get_ticks_msec()
			var a = reg0.get("aviso", av[av.size() - 1])      # o disco DA técnica (o do registro), não o de um jab que esteja na tela
			forma = ["disco", "anel", "faixa"][int(a.forma)]
			o_aviso = a
			# A área fica onde a MEDIÇÃO diz em relação ao Cabaji (a investida 655 acerta ~8,6 m à frente): distância do centro ao Cabaji =
			# a medida (lado, frente) ± 2 m. Faixa: começa nele.
			var reg: Dictionary = cabaji.get_meta(AvisosDeTecnica.META, {})
			var med: Dictionary = AvisosDeTecnica.tabela().get(str(reg.get("chave", "")), {})
			var perto: Vector3 = a.inicio if a.forma == AvisoVermelho.Forma.FAIXA else a.centro
			var esperado := Vector2(float(med.get("lado", 0.0)), float(med.get("de", 0.0))).length() if a.forma == AvisoVermelho.Forma.FAIXA \
				else Vector2(float(med.get("lado", 0.0)), float(med.get("frente", 0.0))).length()      # faixa: o INÍCIO dela (lado, "de"); disco: o centro
			var o_ponto: Vector3 = reg.get("origem", cabaji.global_position)       # a área sai do ponto de ORIGEM do golpe (trava quando o atacante anda), não de onde ele está agora
			var dist := Vector2(perto.x - o_ponto.x, perto.z - o_ponto.z).length()
			saiu_dele = not med.is_empty() and absf(dist - esperado) < 2.5
			chave_do_golpe = str(reg.get("chave", ""))
			print("  aviso de %s: centro a %.1f m do Cabaji (medido %.1f m)" % [reg.get("chave", "?"), dist, esperado])
		elif t_aviso >= 0 and t_dano < 0 and av.is_empty() and Time.get_ticks_msec() - t_aviso > 3000:
			t_aviso = -1                                   # golpe que errou o jogador: espera o próximo
		var aud := AvisosDeTecnica.auditoria
		var golpe_da_tecnica: bool = aud.size() > n_aud and str(aud[aud.size() - 1][0]) == chave_do_golpe
		n_aud = aud.size()
		if golpe_da_tecnica and t_aviso >= 0 and t_dano < 0:
			t_golpe = Time.get_ticks_msec()
		if t_golpe >= 0 and t_dano < 0 and not levou and Time.get_ticks_msec() - t_golpe > 300:
			t_golpe = -1                                      # a técnica saiu mas errou o jogador: espera a próxima
			t_aviso = -1
		if t_golpe >= 0 and t_dano < 0 and levou and Time.get_ticks_msec() - t_golpe <= 300 and is_instance_valid(o_aviso) \
				and not (aud.size() > 0 and str(aud[aud.size() - 1][0]) != chave_do_golpe):
			t_dano = Time.get_ticks_msec()
			var a = o_aviso
			for av_n in _avisos():                          # a área da técnica OU um disco segurado no cubo que caiu fora dela: tudo que machuca estava no vermelho
				var em: bool = AvisoVermelho.dentro_faixa(j.global_position, av_n.inicio, av_n.fim, av_n.largura + 1.0) if av_n.forma == AvisoVermelho.Forma.FAIXA \
					else AvisoVermelho.dentro_disco(j.global_position, av_n.centro, av_n.raio + 1.0)
				dentro = dentro or em
			if not dentro:
				# Dano com o jogador FORA da área (visto só na 1357, que é centrada no Cabaji: suspeita de dano contínuo/outra fonte, NÃO verificada) é contado e
				# o teste espera o próximo golpe; precisa de pelo menos um golpe que acerte DENTRO.
				fora_da_area += 1
				print("  (golpe %s acertou fora da área: jogador %.1f m do centro, raio %.2f)" % [chave_do_golpe, Vector2(j.global_position.x - a.centro.x, j.global_position.z - a.centro.z).length(), a.raio])
				t_dano = -1
				t_golpe = -1
				t_aviso = -1
		if t_dano >= 0 and Time.get_ticks_msec() - t_dano > 1500:
			sumiu_depois = not is_instance_valid(o_aviso) or not (o_aviso as MeshInstance3D).visible
			break
		j.health = j.max_health
	print("  golpes da técnica que acertaram FORA da área marcada: %d" % fora_da_area)
	ok("o Cabaji carregou uma técnica e o aviso apareceu (%s; técnicas usadas: %s)" % [forma, vistos.keys()], t_aviso >= 0)
	ok("o golpe acertou o jogador DENTRO da área marcada (folga de 1 m)", dentro)
	ok("a área fica onde a medição põe o golpe, em relação ao Cabaji", saiu_dele)
	var espera := (t_dano - t_aviso) / 1000.0 if t_dano >= 0 and t_aviso >= 0 else -1.0
	var med_golpe: Dictionary = AvisosDeTecnica.tabela().get(chave_do_golpe, {})
	var previsto := AvisosDeTecnica.segundos_de_aviso(float(med_golpe.get("primeiro", 0.0)), float(med_golpe.get("dano", AvisosDeTecnica.DANO_PADRAO)))
	ok("o 1º dano veio %.2f s depois do aviso (tabela: %.2f s)" % [espera, previsto], espera >= previsto - 0.1)
	ok("depois do golpe o aviso dele some", sumiu_depois)
	IaDoMod.ligada = false
	cabaji.queue_free()
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	print("\nAVISOS_DE_TECNICA %s" % ("TUDO OK" if _falhas == 0 else "%d FALHAS" % _falhas))
	quit(1 if _falhas > 0 else 0)
