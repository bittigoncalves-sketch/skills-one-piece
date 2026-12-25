extends SceneTree
# Save/load da vitória e da derrota (22/11/2026). Rodar: godot --headless --path . --script tools/dev_tests/test_alvida_fuzz_e_save.gd
var f := 0
func ok(m: String, c: bool) -> void:
	print(("  ok  " if c else "  FALHA  ") + m)
	if not c: f += 1
func _init() -> void:
	await process_frame
	# 05/12/2026: a luta da Alvida virou combate normal de chefe (anotação dos jogadores de teste); o fuzz do duelo por teclas saiu daqui
	# (as regras de teclas seguem testadas na luta do Buggy). Fica o save/load da vitória e da derrota.
	# save/load
	var p := ProgressaoDoPersonagem.new()
	p.missoes["treino"] = {"estado": "entregue", "abates": 1}
	p.missoes["desafio_dos_copos"] = {"estado": "entregue", "abates": 1}
	p.sistemas["desafio_buggy"] = {"fase": "copos_certo"}
	p.missoes["resgate_do_bau"] = {"estado": "entregue", "abates": 1}
	p.aceitar_missao("alvida_no_navio")
	RegrasDaAlvida.registrar_vitoria(p)
	var cam := "user://fuzz_alvida.json"
	p.salvar(cam)
	var q = ProgressaoDoPersonagem.carregar(cam)
	ok("save/load: missão entregue, vitória e prêmio persistem", q != null and q.estado_da_missao("alvida_no_navio") == "entregue" and RegrasDaAlvida.vitorias(q) == 1 and q.ouro == 2000 and RegrasDaAlvida.situacao(q) == RegrasDaAlvida.JA_VENCEU)
	var p2 := ProgressaoDoPersonagem.new()
	p2.missoes["treino"] = {"estado": "entregue", "abates": 1}
	p2.missoes["desafio_dos_copos"] = {"estado": "entregue", "abates": 1}
	p2.sistemas["desafio_buggy"] = {"fase": "copos_certo"}
	p2.missoes["resgate_do_bau"] = {"estado": "entregue", "abates": 1}
	p2.aceitar_missao("alvida_no_navio")
	p2.inventario.inserir(InventarioMinecraft.nova("minecraft:cobblestone", 9))
	RegrasDaAlvida.registrar_derrota(p2, "t1")
	p2.salvar(cam)
	var q2 = ProgressaoDoPersonagem.carregar(cam)
	ok("save/load da derrota: itens continuam perdidos, 1 derrota, id da tentativa guardado, repetir não apaga", q2 != null and q2.inventario.contar("minecraft:cobblestone") == 0 and RegrasDaAlvida.derrotas(q2) == 1 and not RegrasDaAlvida.registrar_derrota(q2, "t1")["ok"])
	print("\n" + ("TUDO OK" if f == 0 else "%d FALHA(S)" % f))
	quit(1 if f > 0 else 0)
