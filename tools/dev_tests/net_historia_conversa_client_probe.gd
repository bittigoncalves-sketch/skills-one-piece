extends SceneTree
## Convidado no mapa real: aceita e ENTREGA uma missão conversando (tecla E e os botões da janela) e pesca um peixe até o fim.
var falhas := 0

func _init() -> void:
	rodar.call_deferred()

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c: falhas += 1

func quadros(n: int) -> void:
	for i in n: await physics_frame

func tecla(codigo: int) -> void:
	for p in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.pressed = p
		Input.parse_input_event(e)
		await quadros(3)

func botao(no: Node, texto: String) -> Button:
	if no is Button and (no as Button).is_visible_in_tree() and not (no as Button).disabled and (no as Button).text == texto:
		return no
	for f in no.get_children():
		var b := botao(f, texto)
		if b != null: return b
	return null

## Espera o corpo ficar livre de cena por 5 s seguidos.
func livre(eu: Node) -> void:
	var n := 0
	for i in 9000:
		n = 0 if eu.get_meta("is_frozen", false) or eu.get_meta("em_cena", false) else n + 1
		if n >= 300: return
		await physics_frame

func conversar(c: Node, npc: Node3D) -> bool:
	var eu: Node3D = c.jogador_local()
	for tentativa in 40:
		if c._hud.loja_aberta(): return true
		if tentativa % 8 == 0:
			eu.global_position = npc.global_position + npc.global_basis.z * -1.6 + Vector3.UP * 0.3
			await quadros(20)
		await tecla(KEY_E)
		await quadros(30)
	return c._hud.loja_aberta()

func rodar() -> void:
	DirAccess.remove_absolute("user://coop_cliente_conversa.json")
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://coop_cliente_conversa.json")
	var prog = load("res://src/historia/progressao.gd").carregar("user://coop_cliente_conversa.json")
	prog.corpo = "masculino"
	prog.salvar("user://coop_cliente_conversa.json")
	root.get_node("GameFlow").join_room("127.0.0.1", int(OS.get_environment("SOP_PORTA")))
	for i in 36000:
		await physics_frame
		if current_scene != null and current_scene.get("pronto") == true and current_scene.jogador_local() != null: break
	var c = current_scene
	await quadros(300)
	var p = c.progressao
	var eu = c.jogador_local()
	var casa: Vector3 = eu.global_position
	await livre(eu)
	# MISSÃO: o primeiro NPC que oferece "Aceitar"
	var npc: Node3D = null
	var id := ""
	for n in c._npcs.npcs:
		var loja = n.loja()
		if loja == null or not loja.has_method("atual"): continue
		loja.set("progressao", p)
		var m: String = loja.atual(p)
		if not m.is_empty() and p.estado_da_missao(m) == "disponivel":
			if not await conversar(c, n): continue
			await quadros(30)
			var b := botao(c._hud, "Aceitar")
			if b != null:
				npc = n
				id = m
				b.pressed.emit()
				break
			c._hud.fechar_loja()
	await quadros(60)
	ok(npc != null and p.estado_da_missao(id) != "disponivel", "CONVIDADO: aceitou a missão \"%s\" conversando" % id)
	if npc != null:
		c._hud.fechar_loja()
		await livre(eu)
		var d: Dictionary = load("res://src/historia/missoes/missoes.gd").dados(id)
		for i in int(d.meta):
			p.contar_abate(str(d.alvo))
		var ouro: int = p.ouro
		var voltou := await conversar(c, npc)
		await quadros(30)
		var e := botao(c._hud, "Entregar")
		var tinha := e != null
		if tinha: e.pressed.emit()
		await quadros(60)
		ok(voltou and tinha and p.estado_da_missao(id) == "entregue" and p.ouro >= ouro + int(d.get("ouro", 0)), "CONVIDADO: entregou conversando e recebeu %d moedas" % (p.ouro - ouro))
		c._hud.fechar_loja()
		await livre(eu)
	# PESCA até o peixe sair da água
	eu.global_position = casa
	p.ganhar_equipamento("vara_de_pesca")
	p.equipar_vara(true)
	await quadros(60)
	var arremessou := false
	# A água mais perto (rio ou mar): para na margem, virado para ela.
	var agua := load("res://src/historia/agua/agua_do_mundo.gd") as GDScript
	var espaco: PhysicsDirectSpaceState3D = eu.get_world_3d().direct_space_state
	var tentativas := 0
	for raio_de_busca in range(8, 700, 4):
		if arremessou or tentativas > 40: break
		for k in 32:
			var dir := Vector3(cos(TAU * k / 32.0), 0, sin(TAU * k / 32.0))
			var q: Vector3 = casa + dir * raio_de_busca
			var nivel: float = agua.nivel_em(q.x, q.z)
			if is_nan(nivel): continue
			var margem: Vector3 = q - dir * 5.0
			var raio := PhysicsRayQueryParameters3D.create(Vector3(margem.x, nivel + 12.0, margem.z), Vector3(margem.x, nivel - 1.0, margem.z))
			var bate: Dictionary = espaco.intersect_ray(raio)
			if bate.is_empty() or (bate.position as Vector3).y < nivel - 0.1: continue
			tentativas += 1
			eu.global_position = (bate.position as Vector3) + Vector3.UP * 0.3
			await quadros(60)
			for y in 16:
				eu.set("_yaw", TAU * y / 16.0)
				await quadros(2)
				if not is_nan(c._pesca.ponto_de_arremesso(eu).x) and c._pesca.arremessar():
					arremessou = true
					break
			if arremessou or tentativas > 40: break
	ok(arremessou, "CONVIDADO: arremessou a linha")
	var antes := 0
	for k in p.pesca: antes += int(p.pesca[k])
	var pegou := false
	for tentativa in 6:
		if not arremessou: break
		c._pesca.botao_forcado = 0
		for i in 3600:
			await physics_frame
			var est: int = c._pesca.estado
			if est == 3:                                        # mordeu: um toque
				c._pesca.botao_forcado = 1
			elif est == 4:                                      # briga: recolhe abaixo do topo da zona e solta na corrida
				var t = c._pesca.tensao
				c._pesca.botao_forcado = 1 if t.tensao < 0.55 and not t.avisando and not t.correndo else 0
			else:
				c._pesca.botao_forcado = 0
				if est == 0 and i > 30: break
		var agora := 0
		for k in p.pesca: agora += int(p.pesca[k])
		if agora > antes:
			pegou = true
			break
		c._pesca.botao_forcado = 0
		await quadros(30)
		c._pesca.arremessar()
	ok(pegou, "CONVIDADO: puxou o peixe até o fim e ele está no inventário %s" % str(p.pesca))
	print("net_historia_conversa_client_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
