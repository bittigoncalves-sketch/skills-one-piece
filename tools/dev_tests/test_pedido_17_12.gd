extends SceneTree
# Pedido do dono (17/12/2026): ouro da Ilha Inicial, energia do ar, tiro por nível e quem vende o quê.
const M := preload("res://src/historia/missoes/missoes.gd")
const S := preload("res://src/historia/status_do_jogador.gd")
var _f := 0

func ok(m: String, c: bool) -> void:
	print(("  ok  " if c else "  FALHA  ") + m)
	if not c:
		_f += 1

func _init() -> void:
	var soma := 0
	for id in ["treino", "desafio_dos_copos", "resgate_do_bau", "defender_a_vila", "alvida_no_navio"]:
		soma += int(M.dados(id).get("ouro", 0))
	ok("as cinco missões da Ilha Inicial somam %d (bote 3000 + pulo e dash + ferro)" % soma, soma == 4000)
	ok("100 de energia: 10 pulos no ar", 100.0 / ProgressaoDoPersonagem.CUSTO_PULO_NO_AR >= 10.0)
	ok("100 de energia: 12 dashes no ar", 100.0 / ProgressaoDoPersonagem.CUSTO_DASH_NO_AR >= 12.0)
	ok("tiro no nível 1 = 35%", is_equal_approx(S.fator_de_tiro(1), 0.35))
	ok("tiro no nível 60+ = cheio", is_equal_approx(S.fator_de_tiro(60), 1.0) and is_equal_approx(S.fator_de_tiro(500), 1.0))
	ok("tiro cresce com o nível", S.fator_de_tiro(10) < S.fator_de_tiro(30))
	var fichas: Dictionary = load("res://src/historia/npcs/npc_da_ilha.gd").FICHAS
	ok("Chef vende provisões com o corpo do padeiro", fichas["npc_comida"].nome == "Chef" and fichas["npc_comida"].remaster == "pi_loja_padeiro_ref")
	ok("vendedora de frutas", fichas["npc_vendedor_frutas"].remaster == "pi_loja_alimentos_ref")
	ok("Barba Negra intocado", not fichas["npc_barba_negra"].has("remaster"))
	print("TUDO OK" if _f == 0 else "%d FALHA(S)" % _f)
	quit(0 if _f == 0 else 1)
