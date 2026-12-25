extends SceneTree
## Regressão no Partys Bar real: conversa, oferta e entrega não deslocam o jogador.

var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func conferir(ok: bool, descricao: String) -> void:
	print(("OK: " if ok else "FALHA: ") + descricao)
	if not ok:
		falhas += 1

func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://teste_makino_posicao.json")
	modo.set("ilha_de_teste", "ilha_vila_comercio")
	root.get_node("GameFlow").start_story()
	var jogador: Node3D = null
	var makino: NpcDaIlha = null
	for i in 3600:
		await physics_frame
		jogador = get_first_node_in_group("player") as Node3D
		for n in get_nodes_in_group("npc"):
			if n is NpcDaIlha and n.tipo == "npc_makino":
				makino = n
		if jogador != null and makino != null:
			break
	conferir(jogador != null and makino != null, "jogador e Makino do mapa carregados")
	if jogador == null or makino == null:
		quit(1)
		return
	var frente := -makino.global_basis.z
	frente.y = 0.0
	frente = frente.normalized()
	var lado := frente.cross(Vector3.UP).normalized()
	var conversa := ConversaComNpc.new()
	current_scene.add_child(conversa)
	var cena := CenaDeMissao.new()
	current_scene.add_child(cena)
	cena.jogador_de = func() -> Node3D: return jogador
	for deslocamento: Vector3 in [Vector3.ZERO, lado * 0.5]:
		var origem: Vector3 = makino.global_position + frente * 2.8 + deslocamento + Vector3.UP * ConversaComNpc._meia_altura(jogador)
		jogador.global_position = origem
		conversa.comecar(jogador, makino)
		conferir(jogador.global_position.distance_to(origem) < 0.001, "conversa preserva posição diante do balcão")
		conversa.terminar()
		for ato in [CenaDeMissao.OFERTA, CenaDeMissao.ENTREGA]:
			jogador.global_position = origem
			var tocou := cena.tocar_missao("o_bandido_higuma", ato)
			conferir(tocou and jogador.global_position.distance_to(origem) < 0.001, "%s preserva posição diante do balcão" % ato)
			if tocou:
				var cameras_livres := true
				for plano: Dictionary in cena.cena._planos:
					for campo in ["de", "de_fim"]:
						if plano.has(campo) and cena._bate(plano["para"], plano[campo]):
							cameras_livres = false
				conferir(cameras_livres, "%s: extremos de câmera não atravessam paredes" % ato)
				cena.pular()
			await process_frame
	print("MAKINO_POSICAO: %d falhas" % falhas)
	quit(1 if falhas else 0)
