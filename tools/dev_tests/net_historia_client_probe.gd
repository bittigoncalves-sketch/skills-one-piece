extends SceneTree
## SONDA DO CO-OP DO MODO HISTÓRIA — LADO CONVIDADO (30/11/2026). Suba DEPOIS do host (net_historia_host_probe.gd).
var falhas := 0

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1

func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	DirAccess.remove_absolute("user://coop_soco_conferido")
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://coop_cliente.json")
	load("res://src/historia/ModoHistoriaConvidado.gd").set("fruta_forcada", "suna_suna")      # o convidado leva uma fruta (normalmente vem do save dele)
	var porta := int(OS.get_environment("SOP_PORTA")) if OS.get_environment("SOP_PORTA") != "" else 24565      # SOP_PORTA: conecta pelo proxy de rede simulada (tools/rede)
	ok(root.get_node("GameFlow").join_room("127.0.0.1", porta), "CONVIDADO: join_room aceitou o endereço")
	var cena_certa := false
	for i in 1800:                                               # espera a pergunta ao servidor e a troca de cena
		await physics_frame
		if current_scene != null and current_scene.is_in_group("modo_historia_convidado"):
			cena_certa = true
			break
	ok(cena_certa, "CONVIDADO: o servidor disse 'história' e a cena do convidado abriu")
	ok(root.get_node("GameFlow").modo_da_sala == "historia", "CONVIDADO: sabe que a sala é do modo história")
	var jogadores: Node = current_scene.get_node_or_null("Players") if current_scene != null else null
	var eu := str(get_multiplayer().get_unique_id())
	var achou_eu := false
	var achou_host := false
	for i in 1800:
		await physics_frame
		if jogadores != null:
			achou_eu = jogadores.get_node_or_null(eu) != null
			achou_host = jogadores.get_node_or_null("1") != null
			if achou_eu and achou_host:
				break
	ok(achou_eu, "CONVIDADO: o próprio jogador nasceu (id %s)" % eu)
	ok(achou_host, "CONVIDADO: vê o jogador do anfitrião replicado")
	var eu_no = current_scene.jogador_local()
	for i in 120:
		if eu_no != null and eu_no.perfil_de_frutas != null:
			break
		await physics_frame
	ok(eu_no != null and eu_no.perfil_de_frutas != null and eu_no.capacidades.can_use_fruit, "CONVIDADO: o próprio jogador tem a fruta equipada e pode usá-la")
	for i in 120:
		await physics_frame
	# 24/12/2026: o convidado joga com a ficha dele (não com os números da arena), com as peças do corpo, a água e o dash da história.
	var ficha: ProgressaoDoPersonagem = current_scene.progressao
	ok(int(eu_no.max_health) == ficha.hp_maximo() and int(eu_no.max_energy) == ficha.energia_maxima(), "CONVIDADO: vida e energia são as da ficha (%d/%d)" % [eu_no.max_health, eu_no.max_energy])
	ok(eu_no.capacidades.recarga_dash_no_ar == ficha.capacidades().recarga_dash_no_ar, "CONVIDADO: recarga do dash no ar é a da história (%.1f s)" % eu_no.capacidades.recarga_dash_no_ar)
	ok(eu_no.has_node("AlimentacaoVisual") and jogadores.get_node("1").has_node("AlimentacaoVisual"), "CONVIDADO: os dois jogadores têm as peças que o anfitrião chama por rede")
	ok(current_scene.has_node("JogadorNaAgua") and eu_no.get("controle_da_agua") != null, "CONVIDADO: a água reage ao corpo dele")
	var energia_antes: float = eu_no.energy
	eu_no._request_cast("Z")                                      # a técnica Z da fruta: o cliente PEDE, o servidor valida e executa
	for i in 60:
		await physics_frame
	print("CONVIDADO: pediu a técnica Z (energia %.1f→%.1f, recarga Z=%s, combat_mode=%s, fruta=%s, filhos da caixa de skills=%d)" % [energia_antes, eu_no.energy, str(eu_no._skill_cooldowns.get("Z", 0.0)), str(eu_no.combat_mode), str(eu_no.current_fruit_id), eu_no._get_skills_container().get_child_count()])
	# COMBATE (etapa 2b): o inimigo "fantoche_golpe" do servidor (nó de mesmo nome aqui) é conhecido pelo espelho e o clique bate nele.
	var raiz_c: Node3D = current_scene.raiz_do_mapa
	var alvo_c := StaticBody3D.new()
	alvo_c.name = "fantoche_golpe"
	raiz_c.add_child(alvo_c)
	var mandou := false
	for i in 1500:
		await physics_frame
		if i % 30 == 0 and current_scene.golpear_mais_proximo():
			mandou = true
			break
	ok(mandou, "CONVIDADO: o clique achou o inimigo do espelho e mandou o golpe ao servidor")
	var xp_visto := 0
	for i in 300:                                                 # o XP decidido pelo servidor chega e é gravado
		await physics_frame
		xp_visto = current_scene.xp
		if xp_visto >= 2:
			break
	ok(xp_visto >= 2, "CONVIDADO: recebeu XP do servidor pelo golpe (%d)" % xp_visto)
	ok(current_scene.golpes_dados >= 1 and FileAccess.file_exists("user://coop_convidado.json"), "CONVIDADO: o golpe entrou no contador e foi gravado no PC local (%d)" % current_scene.golpes_dados)
	var espelho_c: EspelhoDeEntidades = current_scene.get_node_or_null("EspelhoDeEntidades")
	var vida_vista := ""
	for i in 600:                                                 # a vida do servidor (100 - 12 = 88) chega e aparece sobre o inimigo
		await physics_frame
		vida_vista = espelho_c.vida_mostrada("fantoche_golpe")
		if vida_vista.contains("88"):
			break
	ok(vida_vista.contains("88"), "CONVIDADO: vê a vida do inimigo cair no servidor depois do golpe dele (%s)" % vida_vista)
	# ESPELHO: o "inimigo" de teste (mesmo nome na raiz do mapa do convidado) tem de acompanhar o do servidor e sumir quando ele some.
	var raiz: Node3D = current_scene.raiz_do_mapa
	var fant := StaticBody3D.new()
	fant.name = "fantoche_teste"
	raiz.add_child(fant)
	fant.global_position = Vector3(0.0, 1.0, -5.0)
	var andou := false
	for i in 1500:
		await physics_frame
		if is_instance_valid(fant) and fant.global_position.x > 6.0:
			andou = true
			break
	ok(andou, "CONVIDADO: viu o inimigo do anfitrião ANDAR (espelho de entidades, x=%.1f)" % (fant.global_position.x if is_instance_valid(fant) else -99.0))
	var sumiu := false
	for i in 1500:
		await physics_frame
		if not is_instance_valid(fant) or fant.is_queued_for_deletion():
			sumiu = true
			break
	ok(sumiu, "CONVIDADO: viu o inimigo SUMIR quando o anfitrião o liberou")
	# TUDO DA HISTÓRIA no convidado (24/12/2026): a cena herda o Modo História com o progresso dele.
	var c = current_scene
	ok(c.get("_hud") != null and c.get("_npcs") != null and c.get("_companhia") != null and c.get("_pesca") != null and c.get("_navegacao") != null, "CONVIDADO: tem HUD, NPCs, pets, pesca e navegação")
	ok(c.get("arco_do_morgan") != null and c.get("missao_da_alvida") != null and c.get("baus_de_chefe") != null and c.get("desafio_buggy") != null, "CONVIDADO: tem as missões, os arcos e os baús")
	var ouro_antes: int = c.progressao.ouro
	c.premio_de_abate(5, 0)
	ok(c.progressao.ouro > ouro_antes, "CONVIDADO: abate do anfitrião vale ouro na ficha dele (+%d)" % (c.progressao.ouro - ouro_antes))
	c.gravar_local()
	ok(FileAccess.file_exists("user://coop_cliente.json"), "CONVIDADO: o progresso dele foi gravado no PC dele")
	var meu_inimigo := Node3D.new()                       # o que a missão dele cria não é do anfitrião
	c.add_child(meu_inimigo)
	var executor = c.jogador_local().combate_direcional
	ok(executor != null and not executor._so_o_anfitriao_fere(meu_inimigo), "CONVIDADO: inimigo da missão dele leva dano aqui")
	meu_inimigo.add_to_group("fantoche_coop")
	ok(executor != null and executor._so_o_anfitriao_fere(meu_inimigo), "CONVIDADO: inimigo do anfitrião só leva dano no anfitrião")
	meu_inimigo.queue_free()
	var eu2 = current_scene.jogador_local()
	ok(eu2 != null and eu2.combate_direcional != null and eu2.entrada_combate_direcional != null and eu2.has_node("EspadaDaHistoria"), "CONVIDADO: tem o soco direcional e o encaixe da espada")
	eu2.capacidades.can_attack = true
	var golpes := [0]
	if eu2 != null and eu2.combate_direcional != null:
		eu2.combate_direcional.golpe_iniciado.connect(func(_g, _i) -> void: golpes[0] += 1)
		for i in 3600:                                   # golpeia até o anfitrião conferir (os dois contam o tempo separados)
			if i % 45 == 0:
				eu2.combate_direcional.pedir_ataque(0)
			await physics_frame
			if i >= 300 and FileAccess.file_exists("user://coop_soco_conferido"):
				break
	ok(golpes[0] > 0, "CONVIDADO: deu %d golpe(s) direcionais" % golpes[0])
	print("net_historia_client_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
