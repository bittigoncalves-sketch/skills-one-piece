extends SceneTree
# (o treino por ÚLTIMO: entregue, ele dispara o evento do Buggy, que ocupa a tela)
# Joga as cutscenes GENÉRICAS de missão (03/12/2026) no Modo História real e fotografa: a OFERTA do treino (ao chegar perto do instrutor) e a
# ENTREGA dele, a OFERTA do cesto de bananas (uma macaca cozinheira posta no mapa: testa o modelo de macaco), a ENTREGA
# da Alvida (vendedor de navios: XP + 1000 moedas) e uma ENTREGA SOLO (Rei da Selva: o Mestre Geppo está em outra ilha).
#   DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json "$(./find_godot.sh)" --display-driver x11 --path . --script tools/dev_tests/captura_cenas_de_missao.gd
# (display invisível: ver docs/VILA_INICIAL_REORGANIZADA.md). O relógio PARA em cada foto (renderizador por software é lento).
const SAIDA := "res://art_src/validation/cenas_de_missao"
## Por ilha (CAPTURA_ILHA= "" Ilha Inicial · ilha_dos_macacos · ilha_vila_comercio). Passo: [missão, estado a pôr ("" = só chegar perto), NPC
## ("" = entrega SOLO; "+tipo" = NPC posto no mapa), fotos [[s do ato, nome]]]. O treino por ÚLTIMO na Inicial (entregue, ele chama o Buggy).
## As duas missões do Buggy são SOLO de propósito: o Buggy é um modelo do evento (`mp_buggy`), não um NPC do mapa; a cena do evento já o mostra.
const ROTEIROS := {
	"": [
		["cesto_de_bananas", "aceita", "+npc_macaco_cozinheira", [[1.6, "bananas_o1_titulo"], [5.0, "bananas_o2_oferta"], [8.2, "bananas_o3_aceno"], [11.6, "bananas_o4_objetivo"]]],
		["alvida_no_navio", "entregue", "npc_vendedor_barcos", [[2.0, "alvida_e1_pronta"], [6.6, "alvida_e2_cumprida"], [9.4, "alvida_e3_final"]]],
		["rei_da_selva", "entregue", "", [[3.0, "solo_e1_cumprida"], [5.4, "solo_e2_close"]]],
		["desafio_dos_copos", "entregue", "", [[3.0, "copos_s1_cumprida"]]],
		["defender_a_vila", "entregue", "", [[3.0, "defender_s1_cumprida"]]],
		["treino", "", "npc_treinador", [[1.6, "treino_o1_titulo"], [5.0, "treino_o2_oferta"], [8.2, "treino_o3_aceno"], [11.6, "treino_o4_objetivo"]]],
		["treino", "entregue", "npc_treinador", [[2.0, "treino_e1_pronta"], [6.6, "treino_e2_cumprida"], [9.4, "treino_e3_final"]]],
	],
	"ilha_dos_macacos": [
		["cesto_de_bananas", "aceita", "npc_macaco_cozinheira", [[1.6, "mac_bananas_o1_titulo"], [11.6, "mac_bananas_o4_objetivo"]]],
		["cesto_de_bananas", "entregue", "npc_macaco_cozinheira", [[2.0, "mac_bananas_e1_pronta"], [6.6, "mac_bananas_e2_cumprida"]]],
		["pesca_do_cais", "aceita", "npc_macaco_pescador", [[1.6, "mac_pesca_o1_titulo"], [11.6, "mac_pesca_o4_objetivo"]]],
		["pesca_do_cais", "entregue", "npc_macaco_pescador", [[2.0, "mac_pesca_e1_pronta"], [6.6, "mac_pesca_e2_cumprida"]]],
		["os_saqueadores", "aceita", "npc_macaco_vigia", [[1.6, "mac_saqueadores_o1_titulo"], [11.6, "mac_saqueadores_o4_objetivo"]]],
		["os_saqueadores", "entregue", "npc_macaco_vigia", [[2.0, "mac_saqueadores_e1_pronta"], [6.6, "mac_saqueadores_e2_cumprida"]]],
		["fruto_dourado", "aceita", "npc_macaco_vigia", [[1.6, "mac_fruto_o1_titulo"], [11.6, "mac_fruto_o4_objetivo"]]],
		["fruto_dourado", "entregue", "npc_macaco_vigia", [[2.0, "mac_fruto_e1_pronta"], [6.6, "mac_fruto_e2_cumprida"]]],
		["os_quatro_totens", "aceita", "npc_macaco_curandeiro", [[1.6, "mac_totens_o1_titulo"], [11.6, "mac_totens_o4_objetivo"]]],
		["os_quatro_totens", "entregue", "npc_macaco_curandeiro", [[2.0, "mac_totens_e1_pronta"], [6.6, "mac_totens_e2_cumprida"]]],
		["rei_da_selva", "entregue", "npc_macaco_vigia", [[2.0, "mac_rei_e1_pronta"], [6.6, "mac_rei_e2_cumprida"]]],
	],
	"ilha_vila_comercio": [
		["o_bandido_higuma", "aceita", "npc_makino", [[1.6, "dawn_higuma_o1_titulo"], [11.6, "dawn_higuma_o4_objetivo"]]],
		["o_bandido_higuma", "entregue", "npc_makino", [[2.0, "dawn_higuma_e1_pronta"], [6.6, "dawn_higuma_e2_cumprida"]]],
	],
}


func _initialize() -> void:
	_rodar.call_deferred()


func foto(nome: String) -> void:
	Engine.time_scale = 0.0
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(SAIDA.path_join(nome + ".png")))
	print("foto ", nome)
	Engine.time_scale = 1.0


func segundos(s: float) -> void:
	await create_timer(s, true, false, true).timeout


func _rodar() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAIDA))
	var MODO: GDScript = load("res://src/historia/ModoHistoria.gd")
	MODO.progresso_forcado = "user://captura_cenas_de_missao_%s.json" % OS.get_environment("CAPTURA_ILHA")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(MODO.progresso_forcado))
	root.size = Vector2i(1280, 720)
	root.get_node("GameFlow").start_story()
	for i in 6000:
		await physics_frame
		if current_scene != null and current_scene.has_method("jogador_local") and current_scene.jogador_local() != null and current_scene.cenas_de_missao != null:
			break
	await segundos(2.0)
	var j: Node3D = current_scene.jogador_local()
	var cdm = current_scene.cenas_de_missao
	var cena = cdm.cena
	var prog = current_scene.progressao
	var ilha := OS.get_environment("CAPTURA_ILHA")
	if not ilha.is_empty():
		current_scene.call("ir_a_ilha", ilha)
		for i in 400:
			await physics_frame
		await segundos(2.0)
		j = current_scene.jogador_local()
	j.set_meta("damage_immune", true)                    # ilhas com inimigos: a captura não morre no meio
	var so := OS.get_environment("CAPTURA_SO")              # ex.: CAPTURA_SO=alvida_no_navio fotografa só essa
	for passo in ROTEIROS.get(ilha, []):
		var id: String = passo[0]
		if not so.is_empty() and id != so:
			continue
		var tipo := str(passo[2])
		if tipo.begins_with("+"):
			# NPC de outra ilha posto aqui, num campo aberto 7 m à frente do jogador (a biblioteca vem de um NPC do mapa)
			tipo = tipo.substr(1)
			var molde: Node = get_nodes_in_group("npc")[0] if get_node_count_in_group("npc") > 0 else null
			var novo := NpcDaIlha.new()
			novo.tipo = tipo
			novo.biblioteca = molde.get("biblioteca") if molde != null else null
			novo.position = j.global_position + Vector3(7, 0, 0)
			current_scene.add_child(novo)
			await segundos(1.0)
		if not tipo.is_empty():
			cena._j = j
			var npc: Node3D = cena.npc_do_tipo(tipo)
			if npc == null:
				print("ERRO: sem ", passo[2], " no mapa")
				continue
			j.global_position = npc.global_position - npc.global_basis.z * 2.6 + Vector3.UP * 0.5
		await segundos(1.5)
		if not str(passo[1]).is_empty() and str(prog.estado_da_missao(id)) == str(passo[1]):
			prog.missoes[id] = {"estado": "disponivel", "abates": 0}      # já estava (a ilha aceitou sozinha): volta um passo para a transição acontecer
			prog.mudou.emit()
			await segundos(1.0)
		if not str(passo[1]).is_empty():                    # "" = só chegar perto (a oferta do treino toca ao chegar no instrutor)
			prog.missoes[id] = {"estado": passo[1], "abates": 1}
			prog.mudou.emit()
		for i in 600:
			await process_frame
			if cena.rodando():
				break
		print(id, " rodando: ", cena.rodando(), " solo=", cena.solo)
		for par in passo[3]:
			while cena.rodando() and cena._t < float(par[0]):
				await process_frame
			if not cena.rodando():
				print("a cena acabou antes de ", par[1])
				break
			await foto(str(par[1]))
		while cena.rodando():
			await process_frame
		var c = cena.cena.caixa
		for i in 600:
			if c == null or not c.ativa():
				break
			await process_frame
	await foto("fim_de_volta_ao_jogo")
	print("fim: jogador travado=", j.get_meta("is_frozen", false))
	quit(0)
