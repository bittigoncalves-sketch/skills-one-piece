extends SceneTree
## Entregar a "Pesca do cais" dá o bote (frota) e a ficha da missão aponta o NPC do cais; o Comando sabe lançar a partir de um NPC.
func _init() -> void:
	var f := 0
	var Mi := load("res://src/historia/missoes/missoes.gd")
	var d: Dictionary = Mi.dados("pesca_do_cais")
	if str(d.get("barco", "")) != "boat" or str(d.get("barco_npc", "")) != "npc_macaco_pescador": f += 1; print("FALHA: ficha sem barco/npc")
	var prog := ProgressaoDoPersonagem.new()
	prog.missoes["pesca_do_cais"] = {"estado": Mi.PRONTA, "abates": 3}
	if prog.barcos.has("boat"): f += 1; print("FALHA: já tinha o bote")
	if not prog.entregar_missao("pesca_do_cais"): f += 1; print("FALHA: não entregou")
	if not prog.barcos.has("boat"): f += 1; print("FALHA: bote não entrou na frota")
	# (o Comando depende de autoloads e não compila com `-s`; o lançamento a partir do NPC é coberto pelo teste visual/integrado)
	print("test_bote_do_pescador: %d falhas" % f)
	quit(f)
