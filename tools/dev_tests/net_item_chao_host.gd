extends SceneTree
## SONDA DE ITENS NO CHÃO NO CO-OP — LADO HOST (16/12/2026). Suba ESTE primeiro (porta 24565), depois net_item_chao_client.gd.
## O host larga um item ANTES do convidado entrar (o convidado recebe pelo `pedir_tudo`) e outro depois (criação ao vivo). O convidado pega o primeiro.
var falhas := 0
func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c: falhas += 1
func q(n: int) -> void:
	for i in n: await physics_frame
func largar(modo, id: String, n: int) -> void:
	modo.progressao.inventario.cursor = InventarioMinecraft.nova(id, n)
	modo.progressao.inventario.descartar_cursor()
func _init() -> void:
	rodar.call_deferred()
func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://coop_host_item.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://coop_host_item.json"))
	root.get_node("GameFlow").create_room_historia()
	var jogadores: Node = null
	for i in 1800:
		await physics_frame
		jogadores = current_scene.get_node_or_null("Players") if current_scene != null else null
		if jogadores != null and jogadores.get_node_or_null("1") != null and current_scene.get("itens_no_chao") != null: break
	var cena = current_scene
	var itens: ItensNoChao = cena.itens_no_chao
	await q(120)
	largar(cena, "minecraft:stone", 3)                           # A: antes do convidado
	ok(itens.itens.size() == 1, "HOST: o item A está no chão")
	var uid_a: int = itens.itens.keys()[0]
	print("HOST: esperando o convidado...")
	var convidado := ""
	for i in 36000:
		await physics_frame
		if jogadores.get_child_count() >= 2:
			for n in jogadores.get_children():
				if n.name != &"1": convidado = str(n.name)
			break
	ok(convidado != "", "HOST: o convidado entrou (id %s)" % convidado)
	await q(300)                                                 # o convidado monta a cena e pede o que existe
	largar(cena, "minecraft:coal", 2)                            # B: com o convidado já dentro
	ok(itens.itens.size() == 2, "HOST: o item B está no chão (%d no total)" % itens.itens.size())
	var tirou := false
	for i in 4500:                                               # o convidado vai até os itens e pede; o servidor confere e entrega
		await physics_frame
		if itens.itens.is_empty():
			tirou = true
			break
	ok(tirou, "HOST: o convidado pegou os dois itens (o chão do servidor esvaziou)")
	await q(300)
	print("ITEM_CHAO_HOST falhas=%d" % falhas)
	quit(1 if falhas > 0 else 0)
