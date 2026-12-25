extends SceneTree
## Descarte geral (16/12/2026): tudo menos combate básico, água e comida; a posse dos itens do jogo acompanha.
var ok := 0
var falhas := 0
func _init() -> void:
	rodar.call_deferred()
func confere(c: bool, m: String) -> void:
	if c: ok += 1
	else:
		falhas += 1
		print("FALHOU: ", m)
func rodar() -> void:
	var p := ProgressaoDoPersonagem.new()
	p.skills["combate"] = 1
	p.equipamentos["espada"] = true
	p.espada_equipada = true
	p.equipamentos["vara_de_pesca"] = true
	p.vara_equipada = true
	p.fruta = "mera_mera"
	p.skills["fruta"] = 1
	p.sincronizar_itens_do_jogo()
	confere(p.inventario.contar("jogo:espada") == 1 and p.inventario.contar("jogo:vara") == 1 and p.inventario.contar("jogo:fruta") == 1, "itens do jogo na mochila/barra")
	for id in ["espada", "vara", "fruta", "bandeira", "pokebola", "localizador"]:
		var t: String = "jogo:" + id
		p.sincronizar_itens_do_jogo()
		confere(p.inventario.contar(t) == 1, id + " existe antes")
		for i in InventarioMinecraft.TOTAL:
			if InventarioMinecraft.id_de(p.inventario.slots[i]) == t:
				p.inventario.cursor = p.inventario.slots[i]
				p.inventario.slots[i] = InventarioMinecraft.vazia()
				break
		confere(p.inventario.descartar_cursor() == 1, id + " descartado")
		p.sincronizar_itens_do_jogo()
		confere(p.inventario.contar(t) == 0, id + " NÃO volta pela sincronização")
	confere(not p.espada_equipada and not p.vara_equipada and p.fruta == "", "a posse caiu (espada, vara, fruta comida)")
	for id in ["luta", "agua", "comida"]:
		p.sincronizar_itens_do_jogo()
		var t: String = "jogo:" + id
		for i in InventarioMinecraft.TOTAL:
			if InventarioMinecraft.id_de(p.inventario.slots[i]) == t:
				p.inventario.cursor = p.inventario.slots[i]
				p.inventario.slots[i] = InventarioMinecraft.vazia()
				break
		confere(p.inventario.descartar_cursor() == 0 and InventarioMinecraft.id_de(p.inventario.cursor) == t, id + " é permanente")
		p.inventario.inserir(p.inventario.cursor)
		p.inventario.cursor = InventarioMinecraft.vazia()
	# fruta Akuma como item e bloco
	p.inventario.cursor = InventarioMinecraft.nova(ItensDeFruta.tag_akuma("mera_mera"), 1)
	confere(p.inventario.descartar_cursor() == 1, "item de fruta é descartável")
	print("DESCARTE_GERAL ok=%d falhas=%d" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
