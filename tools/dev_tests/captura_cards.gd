extends SceneTree
## Fotografa alguns cards (boneco cinza vestindo a peça) e grava PNG em user://. Precisa de renderizador real.
func _init() -> void:
	_rodar.call_deferred()
func _rodar() -> void:
	var c := CardsDeAparencia.new()
	root.add_child(c)
	var itens := [["masculino","sapatos","tenis"],["feminino","sapatos","mocassim"],["masculino","acc_pes","botas_borracha"],["masculino","roupa","armadura"],["feminino","calca","escura"],["masculino","cabelo","longo"]]
	for it in itens:
		c.pedir(it[0], it[1], it[2])
	var t0 := Time.get_ticks_msec()
	while c.pendentes() > 0 or c._em_andamento:
		await process_frame
		if Time.get_ticks_msec() - t0 > 60000: break
	var dir := OS.get_environment("SAIDA")
	for it in itens:
		var tex := c.textura(it[0], it[1], it[2])
		print(it, " -> ", tex)
		if tex != null:
			tex.get_image().save_png("%s/%s_%s_%s.png" % [dir, it[0], it[1], it[2]])
	quit()
