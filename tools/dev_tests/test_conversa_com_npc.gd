extends SceneTree
# ============================================================================
#  CONVERSA COM NPC (04/12/2026, pedido do dono): toda conversa enquadrada — jogador teleportado à frente do NPC, câmera da conversa com
#  inclinação limitada, NPC no chão, jogador imortal enquanto conversa; e o rastreador da Ilha dos Macacos com UMA missão por vez.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_conversa_com_npc.gd
#
#  A. puro: enquadramento (inclinação, os dois no quadro, horizonte nivelado) e a escolha do rastreador.
#  B. jogo (mapa de TESTE: baseplate + um NPC de cada ficha com modelo na loja + parede na frente de um deles):
#     pés de todos os NPCs no chão; NPC afundado/flutuando volta ao chão; E → jogador à frente, os dois se olhando, câmera da conversa,
#     imortal; fala → loja → fechar devolve câmera, giro do NPC e o dano; parede na frente → outro lado, câmera sem parede no caminho.
# ============================================================================

const MAPA := "user://test_conversa_com_npc_mapa.json"
const PROGRESSO := "user://test_conversa_com_npc.json"
const Rastreador := preload("res://src/ui/rastreador_de_missoes.gd")
const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")

var _ok_n := 0
var _falhas := 0
var p: Node3D
var hud
var npcs: NpcsDaIlha


func _init() -> void:
	_executar.call_deferred()


func _ok(texto: String, cond: bool) -> void:
	print(("  ✅ " if cond else "  ❌ ") + texto)
	if cond:
		_ok_n += 1
	else:
		_falhas += 1


func _executar() -> void:
	await process_frame
	print("\n===== A. puro =====")
	_puro()
	print("\n===== B. jogo =====")
	await _jogo()
	print("\nCONVERSA_COM_NPC %d conferem | %d divergem" % [_ok_n, _falhas])
	quit(1 if _falhas > 0 else 0)


func _puro() -> void:
	for caso in [[1.8, 1.75], [2.25, 1.75], [1.8, 1.2], [1.4, 1.9], [2.6, 1.0]]:
		var npc_pos := Vector3(3, 0.5, -2)
		var jog_pos := npc_pos + Vector3(0.7, 0, 1.45)
		var pl := ConversaComNpc.plano(npc_pos, caso[0], jog_pos, caso[1])
		var incl := ConversaComNpc.inclinacao(pl["de"], pl["para"])
		_ok("NPC %.2f m × jogador %.2f m: inclinação %.1f° dentro de [%.0f°, %.0f°]" % [caso[0], caso[1], incl, ConversaComNpc.INCLINACAO_MIN, ConversaComNpc.INCLINACAO_MAX],
			incl >= ConversaComNpc.INCLINACAO_MIN - 0.01 and incl <= ConversaComNpc.INCLINACAO_MAX + 0.01)
		# os dois no quadro: câmera atrás do jogador (mais longe do NPC que ele) e olhando para o lado do NPC
		var de: Vector3 = pl["de"]
		var olhar := (pl["para"] as Vector3) - de
		var ao_npc := npc_pos - de
		_ok("  câmera atrás do jogador e virada para o NPC", Vector2(de.x - npc_pos.x, de.z - npc_pos.z).length() > Vector2(jog_pos.x - npc_pos.x, jog_pos.z - npc_pos.z).length()
			and Vector2(olhar.x, olhar.z).normalized().dot(Vector2(ao_npc.x, ao_npc.z).normalized()) > 0.9)
	# rastreador
	var e: Array[Dictionary] = [
		{"id": "rei_da_selva", "prioridade": 1, "texto": "a"}, {"id": "cesto_de_bananas", "prioridade": 0, "texto": "b"},
		{"id": "pesca_do_cais", "prioridade": 2, "texto": "c"}, {"id": "os_quatro_totens", "prioridade": 2, "texto": "d"}]
	var m := Rastreador.escolher(e, Ilhas.MACACOS)
	_ok("Macacos: uma missão só, a de NPC em andamento (%s)" % str(m.map(func(x): return x["id"])), m.size() == 1 and m[0]["id"] == "cesto_de_bananas")
	var sem_npc: Array[Dictionary] = [e[0], e[2], e[3]]
	m = Rastreador.escolher(sem_npc, Ilhas.MACACOS)
	_ok("Macacos sem missão de NPC: a principal (O Rei da Selva)", m.size() == 1 and m[0]["id"] == "rei_da_selva")
	var so_proximas: Array[Dictionary] = [e[2], e[3]]
	m = Rastreador.escolher(so_proximas, Ilhas.MACACOS)
	_ok("Macacos só com próximas: a primeira", m.size() == 1 and m[0]["id"] == "pesca_do_cais")
	_ok("outra ilha continua com a lista inteira", Rastreador.escolher(e, "ilha_inicial").size() == 4)
	# com progresso de verdade na ilha: várias linhas possíveis, uma na tela
	var prog := ProgressaoDoPersonagem.new()
	prog.ilha = Ilhas.MACACOS
	prog.missoes["rei_da_selva"] = {"estado": Missoes.ACEITA, "abates": 0}
	prog.missoes["cesto_de_bananas"] = {"estado": Missoes.ACEITA, "abates": 0}
	var todas := Rastreador.entradas_de(prog)
	var na_tela := Rastreador.escolher(todas, prog.ilha)
	_ok("progresso real nos Macacos: %d linha(s) possível(is) → %d na tela (%s)" % [todas.size(), na_tela.size(), str(na_tela.map(func(x): return x["id"]))],
		na_tela.size() == 1 and (todas.size() <= 1 or na_tela[0]["prioridade"] == 0))


func _jogo() -> void:
	var lido := MapaArquivo.carregar("res://tools/dev_tests/fixtures/mapa_baseplate.json")
	var mapa: Dictionary = lido["mapa"]
	var bib := BibliotecaDeModelos.padrao()
	var tipos: Array[String] = []
	for tipo: String in NpcDaIlha.FICHAS:
		var achou := ""
		for id in bib.ids():
			if bib.comportamento_do_modelo(id) == tipo:
				achou = id
		if achou.is_empty():
			continue
		var i := tipos.size()
		var onde := Vector3(-30 + (i % 6) * 12, 0, -24 + (i / 6) * 12)
		var tam := bib.info(achou)["tamanho"] as Vector3
		mapa["pecas"].append({"id": "peca_" + tipo, "tipo": "modelo", "modelo": achou,
			"posicao": onde + Vector3.UP * tam.y * 0.5, "rotacao_graus": Vector3(0, 0, 0), "tamanho": tam,
			"cor": Color.WHITE, "material": "liso", "colisao": true})
		tipos.append(tipo)
	# parede logo à frente (−Z) do primeiro NPC: a conversa tem de pôr o jogador em outro ângulo
	var primeiro := Vector3(-30, 0, -24)
	mapa["pecas"].append({"id": "parede_teste", "tipo": "caixa", "posicao": primeiro + Vector3(0, 1.5, -1.1), "rotacao_graus": Vector3.ZERO,
		"tamanho": Vector3(3.0, 3.0, 0.4), "cor": Color.GRAY, "material": "liso", "colisao": true})
	_ok("mapa de teste gravado (%d NPCs)" % tipos.size(), MapaArquivo.salvar(MAPA, mapa) == OK and tipos.size() >= 4)
	get_root().size = Vector2i(1280, 720)          # sem janela o Godot usa 64×64: quadrada, e o enquadramento é de 16:9
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", MAPA)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	modo.set("progresso_forcado", PROGRESSO)
	get_root().get_node("GameFlow").start_story()
	for i in 120:
		await physics_frame
	p = get_first_node_in_group("player")
	var cena := current_scene
	npcs = cena.get("_npcs")
	hud = cena.get("_hud")
	_ok("NPCs vivos no mapa (%d)" % (npcs.npcs.size() if npcs != null else -1), npcs != null and npcs.npcs.size() >= tipos.size())
	if npcs == null or p == null:
		return
	# ---- pés no chão (baseplate: chão em y = 0)
	for npc in npcs.npcs:
		var rig = npc.get("_rig")
		var modelo: Node = rig.modelo() if rig != null else npc.get("_corpo")      # Dadan e Rika (remaster) não têm o boneco de caixas
		var y := _mais_baixo(modelo) if modelo != null else INF
		_ok("%s: pés no chão (sola %.3f m, origem %.3f m)" % [npc.nome(), y, npc.global_position.y], absf(y) < 0.08 and absf(npc.global_position.y) < 0.03)
	# afundado e flutuando: `assentar_no_chao` corrige
	var alvo: NpcDaIlha = _npc_longe_da_parede()
	alvo.global_position.y = -0.35
	var c1: float = alvo.assentar_no_chao()
	_ok("NPC afundado 35 cm volta ao chão (correção %.2f)" % c1, absf(alvo.global_position.y) < 0.03)
	alvo.global_position.y = 0.4
	alvo.assentar_no_chao()
	_ok("NPC flutuando 40 cm desce ao chão", absf(alvo.global_position.y) < 0.03)
	alvo.global_position.y = 3.0
	alvo.assentar_no_chao()
	_ok("NPC a 3 m (píer sem colisão) NÃO despenca", absf(alvo.global_position.y - 3.0) < 0.01)
	alvo.global_position.y = 0.0

	# ---- conversa: chega por TRÁS do NPC, E
	var camera_do_jogador := get_root().get_viewport().get_camera_3d()
	var giro0 := alvo.global_rotation.y
	p.global_position = alvo.global_position + alvo.global_basis.z * 2.2 + Vector3.UP * 0.5      # atrás (a frente é −Z)
	p.velocity = Vector3.ZERO
	for i in 15:
		await physics_frame
	# (09/12/2026) o morador que vaga PARA e vira o rosto para o jogador que chega (`VagarDoNpc`): a frente conta a partir do giro de AGORA
	var giro_ao_apertar := alvo.global_rotation.y
	await _tecla(KEY_E)
	await _quadros(3)
	var conv: ConversaComNpc = hud.conversa()
	var frente := -Vector3(sin(giro_ao_apertar), 0, cos(giro_ao_apertar))
	var esperado := alvo.global_position + frente * ConversaComNpc.DISTANCIA
	_ok("E: conversa ativa com %s" % alvo.nome(), conv.ativa() and conv.npc() == alvo)
	_ok("jogador teleportado à FRENTE do NPC (erro %.2f m, pés %.3f, NPC %.3f)" % [Vector2(p.global_position.x - esperado.x, p.global_position.z - esperado.z).length(), ConversaComNpc._pes(p).y, alvo.global_position.y],
		Vector2(p.global_position.x - esperado.x, p.global_position.z - esperado.z).length() < 0.15 and absf(ConversaComNpc._pes(p).y - alvo.global_position.y) < 0.1)
	var modelo_j: Node3D = p.get("_char_model")
	var para_npc := alvo.global_position - p.global_position
	var frente_j := -Vector3(sin(modelo_j.global_rotation.y), 0, cos(modelo_j.global_rotation.y))
	_ok("jogador olha para o NPC", frente_j.dot(Vector3(para_npc.x, 0, para_npc.z).normalized()) > 0.95)
	var frente_n := -alvo.global_basis.z
	_ok("NPC olha para o jogador", Vector3(frente_n.x, 0, frente_n.z).normalized().dot(-Vector3(para_npc.x, 0, para_npc.z).normalized()) > 0.95)
	var cam := get_root().get_viewport().get_camera_3d()
	_ok("câmera da conversa assumiu", cam == conv.camera() and cam != camera_do_jogador)
	if cam != null:
		var pitch := rad_to_deg(cam.global_rotation.x)
		_ok("câmera: inclinação %.1f° e horizonte nivelado (rolagem %.2f°)" % [pitch, rad_to_deg(cam.global_rotation.z)],
			pitch >= ConversaComNpc.INCLINACAO_MIN - 0.5 and pitch <= ConversaComNpc.INCLINACAO_MAX + 0.5 and absf(rad_to_deg(cam.global_rotation.z)) < 0.5)
		# com a loja aberta a câmera gira de propósito (o NPC sai de trás da janela) e o jogador pode sair do quadro
		_ok("câmera vê o NPC e, sem loja aberta, o jogador", cam.is_position_in_frustum(alvo.global_position + Vector3.UP * 1.5)
			and (hud.loja_aberta() or cam.is_position_in_frustum(p.global_position + Vector3.UP * 1.2)))
	# imortal
	var vida0: float = p.get("health")
	p.take_damage(30.0, alvo.global_position, Vector3(5, 2, 0), 0.3)
	await _quadros(2)
	_ok("imortal conversando (vida %.1f → %.1f)" % [vida0, float(p.get("health"))], is_equal_approx(float(p.get("health")), vida0))
	# avança a fala até a loja (ou o fim) e fecha
	for i in 40:
		if hud.loja_aberta() or not hud.conversa_aberta():
			break
		hud.caixa_de_fala().avancar()
		await _quadros(1)
	_ok("da fala para a loja a conversa continua", not hud.loja_aberta() or conv.ativa())
	p.take_damage(30.0, alvo.global_position, Vector3.ZERO, 0.3)
	_ok("imortal também com a loja aberta", is_equal_approx(float(p.get("health")), vida0))
	if hud.loja_aberta():
		await _quadros(60)
		var jan: Control = hud.janela_de_loja()
		var r: Rect2 = jan.get_global_transform() * Rect2(Vector2.ZERO, jan.size)
		var cab := conv.camera().unproject_position(alvo.global_position + Vector3.UP * alvo.altura_da_cabeca() * 0.75)
		var tela := get_root().get_visible_rect().size
		_ok("loja aberta: o NPC sai de trás da janela (cabeça em x %.0f; janela %.0f–%.0f; tela %.0f)" % [cab.x, r.position.x, r.end.x, tela.x],
			(cab.x < r.position.x or cab.x > r.end.x) and cab.x > 0.0 and cab.x < tela.x and not conv.camera().is_position_behind(alvo.global_position))
	hud.fechar_loja()
	if hud.caixa_de_fala().ativa():
		hud.caixa_de_fala().pular()
	await _quadros(6)
	_ok("ao fechar: conversa acabou", not conv.ativa())
	_ok("ao fechar: câmera do jogador de volta", get_root().get_viewport().get_camera_3d() == camera_do_jogador)
	_ok("ao fechar: NPC volta ao giro de antes da conversa (o morador que vaga já tinha virado o rosto)", absf(wrapf(alvo.global_rotation.y - giro_ao_apertar, -PI, PI)) < 0.01)
	if p.has_meta("knockback_ultimo_ms"):
		p.remove_meta("knockback_ultimo_ms")
	await _quadros(40)
	p.take_damage(10.0, alvo.global_position, Vector3.ZERO, 0.1)
	_ok("fora da conversa o dano volta (vida %.1f → %.1f)" % [vida0, float(p.get("health"))], float(p.get("health")) < vida0)

	# ---- parede na frente do NPC
	var murado: NpcDaIlha = _npc_mais_perto_de(primeiro)
	p.global_position = murado.global_position + Vector3(2.0, 0.5, 0.5)
	p.velocity = Vector3.ZERO
	for i in 15:
		await physics_frame
	await _tecla(KEY_E)
	await _quadros(3)
	_ok("parede à frente: conversa ativa com %s" % murado.nome(), conv.ativa() and conv.npc() == murado)
	_ok("parede à frente: jogador NÃO atravessou para trás da parede (z %.2f > parede %.2f)" % [p.global_position.z, primeiro.z - 0.9], p.global_position.z > primeiro.z - 0.9)
	_ok("parede à frente: jogador perto do NPC (%.2f m)" % Vector2(p.global_position.x - murado.global_position.x, p.global_position.z - murado.global_position.z).length(),
		absf(Vector2(p.global_position.x - murado.global_position.x, p.global_position.z - murado.global_position.z).length() - ConversaComNpc.DISTANCIA) < 0.15)
	var cam2: Camera3D = conv.camera()
	if cam2 != null:
		var q := PhysicsRayQueryParameters3D.create(murado.global_position + Vector3.UP * 1.6, cam2.global_position)
		q.exclude = ConversaComNpc._rids(murado) + ConversaComNpc._rids(p)
		var r := p.get_world_3d().direct_space_state.intersect_ray(q)
		_ok("câmera sem parede entre ela e o NPC (cam %s, batida %s %s)" % [cam2.global_position, r.get("position", "-"), r.get("collider", "-")], r.is_empty())
	hud.fechar_loja()
	if hud.caixa_de_fala().ativa():
		hud.caixa_de_fala().pular()
	await _quadros(6)
	_ok("parede: conversa encerrada e câmera devolvida", not conv.ativa() and get_root().get_viewport().get_camera_3d() == camera_do_jogador)

	# ---- cutscene no meio da conversa (aceitar missão toca `CenaDeMissao`): a câmera só é solta depois que a cena acaba
	p.global_position = alvo.global_position + Vector3(0, 0.9, 2.0)
	p.velocity = Vector3.ZERO
	for i in 10:
		await physics_frame
	await _tecla(KEY_E)
	await _quadros(3)
	var cena_teste := CenaCinematografica.new()
	cena_teste.hud = hud
	cena_teste.caixa = hud.caixa_de_fala()
	get_root().add_child(cena_teste)
	var plano_c: Array[Dictionary] = [{"dur": 0.4, "de": alvo.global_position + Vector3(0, 2, 4), "para": alvo.global_position}]
	if hud.caixa_de_fala().ativa() and not hud.caixa_de_fala().em_cena():
		hud.caixa_de_fala().pular()
	hud.fechar_loja()
	_ok("cutscene começa no meio da conversa", cena_teste.tocar(plano_c))
	await _quadros(4)
	_ok("durante a cutscene a conversa segue (imortal)", conv.ativa() and ConversaComNpc.protegido(p))
	for i in 60:
		if not cena_teste.rodando():
			break
		await _quadros(1)
	await _quadros(6)
	_ok("cutscene acabou e nada mais aberto: conversa encerrada e câmera do JOGADOR de volta",
		not conv.ativa() and get_root().get_viewport().get_camera_3d() == camera_do_jogador)
	cena_teste.queue_free()

	# ---- co-op: o servidor só protege convidado com NPC perto
	ConversaComNpc.soltar(p)
	p.global_position = alvo.global_position + Vector3(0, 0.9, 2.0)
	_ok("servidor: convidado perto de NPC fica imortal", ConversaComNpc.pedido_do_convidado(p, true) and ConversaComNpc.protegido(p))
	_ok("servidor: convidado avisa o fim → perde a imunidade", ConversaComNpc.pedido_do_convidado(p, false) and not ConversaComNpc.protegido(p))
	p.global_position = Vector3(200, 0.9, 200)
	_ok("servidor: longe de NPC o pedido é recusado", not ConversaComNpc.pedido_do_convidado(p, true) and not ConversaComNpc.protegido(p))
	ConversaComNpc.proteger(p, 5000)
	p.global_position += Vector3(3, 0, 0)
	_ok("imunidade some se o jogador sai do lugar da conversa", not ConversaComNpc.protegido(p))


func _npc_longe_da_parede() -> NpcDaIlha:
	var melhor: NpcDaIlha = null
	for n in npcs.npcs:
		if n.global_position.distance_to(Vector3(-30, 0, -24)) > 8.0 and (melhor == null or n.global_position.x > melhor.global_position.x):
			melhor = n
	return melhor


func _npc_mais_perto_de(ponto: Vector3) -> NpcDaIlha:
	var melhor: NpcDaIlha = null
	for n in npcs.npcs:
		if melhor == null or n.global_position.distance_to(ponto) < melhor.global_position.distance_to(ponto):
			melhor = n
	return melhor


func _quadros(n: int) -> void:
	for i in n:
		await physics_frame
	await process_frame


func _tecla(codigo: Key) -> void:
	for pressionada in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = codigo
		ev.keycode = codigo
		ev.pressed = pressionada
		Input.parse_input_event(ev)
		await physics_frame
	await process_frame


func _mais_baixo(raiz: Node) -> float:
	var y := INF
	if raiz is MeshInstance3D and (raiz as MeshInstance3D).is_visible_in_tree():
		var mi := raiz as MeshInstance3D
		y = (mi.global_transform * mi.get_aabb()).position.y
	for f in raiz.get_children():
		y = minf(y, _mais_baixo(f))
	return y
