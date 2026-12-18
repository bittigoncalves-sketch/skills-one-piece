extends SceneTree
## As 5 missões de NPC da Ilha dos Macacos liberam a 3ª ilha (Dawn Island desde 03/12/2026); a do Gorila-rei não conta e não é exigida;
## o mapa tem a ilha (peças `dw_`), nenhum chefe `mp_` nela (o Buggy saiu) e a Foosha do Mine Piece não existe mais.
func _init() -> void:
	var f := 0
	var Mi := load("res://src/historia/missoes/missoes.gd")
	var Pr := load("res://src/historia/progressao.gd")
	var prog := ProgressaoDoPersonagem.new()
	if prog.desbloqueios.get("ilha_comercio", true): f += 1; print("FALHA: já nasce liberada")
	var lista: Array = Pr.MISSOES_DOS_MACACOS
	if "rei_da_selva" in lista or lista.size() != 5: f += 1; print("FALHA: lista errada ", lista)
	for i in lista.size():
		prog.missoes[lista[i]] = {"estado": Mi.PRONTA, "abates": 99}
		prog.entregar_missao(lista[i])
		var esperado := i == lista.size() - 1
		if bool(prog.desbloqueios["ilha_comercio"]) != esperado: f += 1; print("FALHA: liberação na missão ", i, " = ", prog.desbloqueios["ilha_comercio"])
	if prog.estado_da_missao("rei_da_selva") == Mi.ENTREGUE: f += 1; print("FALHA: rei_da_selva entregue sem querer")
	# mapa: peças da ilha e chefes
	var mapa := MapaArquivo.carregar("res://mapas/historia/baseplate.json")
	var vc := 0
	var chefes: Array = []
	var restos := 0
	for p: Dictionary in mapa["mapa"]["pecas"]:
		var id := str(p["id"])
		if id.begins_with("dw_"): vc += 1
		if id.begins_with("dw_personagem_") and str(p["modelo"]).begins_with("mp_"): chefes.append(p["modelo"])
		if id.begins_with("vc_") or id.begins_with("mpi_ilha_vila_foosha") or id.begins_with("deco_vila_foosha"): restos += 1
	if vc < 150: f += 1; print("FALHA: peças da ilha ", vc)
	if not chefes.is_empty(): f += 1; print("FALHA: personagens mp_ da ilha = ", chefes)
	if restos > 0: f += 1; print("FALHA: sobraram peças da Vila de Comércio/Foosha do Mine Piece: ", restos)
	print("test_liberacao_comercio: %d falhas" % f)
	quit(f)
