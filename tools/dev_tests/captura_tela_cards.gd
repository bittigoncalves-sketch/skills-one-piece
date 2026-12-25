extends SceneTree
func _init() -> void:
	_rodar.call_deferred()
func _rodar() -> void:
	var tela: Node = preload("res://src/ui/escolha_corpo_historia.gd").new()
	root.add_child(tela)
	var abas: TabContainer = tela.find_child("*", true, false) if false else null
	for n in tela.find_children("*", "TabContainer", true, false):
		abas = n
	abas.current_tab = 4
	var t0 := Time.get_ticks_msec()
	while tela._cards.pendentes() > 0 or tela._cards._em_andamento:
		await process_frame
		if Time.get_ticks_msec() - t0 > 90000: break
	for i in 10: await process_frame
	root.get_viewport().get_texture().get_image().save_png(OS.get_environment("SAIDA") + "/tela_roupas.png")
	quit()
