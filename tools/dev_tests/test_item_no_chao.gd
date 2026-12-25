extends SceneTree
## Descarte de verdade (16/12/2026): o item largado cai no chão, quem passa perto pega, o resto fica. Roda no jogo (mapa baseplate), sem janela.
var ok := 0
var falhas := 0
func _init() -> void:
	rodar.call_deferred()
func confere(c: bool, m: String) -> void:
	if c: ok += 1
	else:
		falhas += 1
		print("FALHOU: ", m)
func q(n: int) -> void:
	for i in n: await physics_frame
func rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_item_no_chao.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_item_no_chao.json"))
	root.get_node("GameFlow").start_story()
	for i in 3000:
		await physics_frame
		if get_first_node_in_group("player") != null and i > 150: break
	await q(60)
	var m = current_scene
	var prog: ProgressaoDoPersonagem = m.get("progressao")
	var itens: ItensNoChao = m.get("itens_no_chao")
	var p: Node3D = get_first_node_in_group("player")
	confere(itens != null and p != null, "gerenciador e jogador existem")
	var inv := prog.inventario
	# 1) pilha comum: descartar CRIA o item no chão, com a quantidade e o dano
	var antes := inv.contar("minecraft:stone")
	inv.cursor = InventarioMinecraft.nova("minecraft:stone", 7)
	inv.cursor.dano = 0
	confere(inv.descartar_cursor(3) == 3 and InventarioMinecraft.id_de(inv.cursor) == "minecraft:stone" and inv.cursor.quantidade == 4, "descarte parcial tira 3 do cursor")
	confere(itens.itens.size() == 1, "1 item no chão (%d)" % itens.itens.size())
	var it: ItemNoChao = itens.itens.values()[0]
	confere(it.id == "minecraft:stone" and it.quantidade == 3, "o item no chão é 3 × pedra")
	await q(120)
	confere(it.pousou, "o item pousou")
	var chao: Vector3 = it.global_position
	confere(chao.distance_to(p.global_position) < 8.0, "caiu perto do jogador (%.1f m)" % chao.distance_to(p.global_position))
	# 2) quem largou espera 1,5 s: um item solto aos pés dele não volta na hora; depois pega
	p.global_position = Vector3(chao.x, p.global_position.y, chao.z)
	await q(120)                                          # o arremesso já gastou a espera: o item foi pego ao chegar
	confere(inv.contar("minecraft:stone") == antes + 3 and itens.itens.is_empty(), "quem passa depois pega (%d na mochila, %d no chão)" % [inv.contar("minecraft:stone"), itens.itens.size()])
	var aos_pes := itens._criar("minecraft:stone", 2, 0, {}, p.global_position + Vector3(0, 0.3, 0), Vector3.ZERO, 1)
	await q(30)
	confere(itens.itens.has(aos_pes.uid) and inv.contar("minecraft:stone") == antes + 3, "item largado aos pés NÃO volta na hora")
	await q(100)
	confere(inv.contar("minecraft:stone") == antes + 5 and itens.itens.is_empty(), "passada a espera, pega")
	# 3) item do jogo: a fruta volta com o MESMO id e a posse
	prog.fruta = "mera_mera"
	prog.skills["fruta"] = 1
	prog.sincronizar_itens_do_jogo()
	for i in InventarioMinecraft.TOTAL:
		if InventarioMinecraft.id_de(inv.slots[i]) == "jogo:fruta":
			inv.cursor = inv.slots[i]
			inv.slots[i] = InventarioMinecraft.vazia()
			break
	confere(inv.descartar_cursor() == 1 and prog.fruta == "", "largar a fruta tira a posse")
	confere(itens.itens.size() == 1 and (itens.itens.values()[0] as ItemNoChao).extra.get("fruta", "") == "mera_mera", "o item no chão sabe qual fruta é")
	await q(120)
	var da_fruta: ItemNoChao = itens.itens.values()[0]
	p.global_position = Vector3(da_fruta.global_position.x, p.global_position.y, da_fruta.global_position.z)
	await q(60)
	confere(prog.fruta == "mera_mera", "pegar de volta devolve a MESMA fruta (%s)" % prog.fruta)
	confere(itens.itens.is_empty(), "o item sumiu do chão")
	# 4) quem já tem fruta NÃO pega outra: ela fica no chão
	prog.sincronizar_itens_do_jogo()
	var extra := {"fruta": "gomu_gomu", "espada_da_fruta": ""}
	itens._criar("jogo:fruta", 1, 0, extra, p.global_position + Vector3(0, 0.5, 0), Vector3.ZERO, 999)
	await q(60)
	confere(itens.itens.size() == 1 and prog.fruta == "mera_mera", "com fruta na mão, a do chão fica lá")
	# 5) mochila cheia: o que não couber fica
	for i in range(InventarioMinecraft.MOCHILA_INI, InventarioMinecraft.HOTBAR_FIM):
		if inv.slots[i].isEmpty():
			inv.slots[i] = InventarioMinecraft.nova("minecraft:dirt", 1)
	var it2 := itens._criar("minecraft:coal", 5, 0, {}, p.global_position + Vector3(0, 0.5, 0), Vector3.ZERO, 999)
	await q(60)
	confere(itens.itens.has(it2.uid) and it2.quantidade == 5, "mochila cheia: o carvão continua no chão")
	# 6) o limite de itens no mundo
	for i in ItensNoChao.MAXIMO + 5:
		itens._criar("minecraft:coal", 1, 0, {}, p.global_position + Vector3(40, 3, 40), Vector3.ZERO, 999)
	confere(itens.itens.size() <= ItensNoChao.MAXIMO, "limite de %d itens (%d)" % [ItensNoChao.MAXIMO, itens.itens.size()])
	print("ITEM_NO_CHAO ok=%d falhas=%d" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
