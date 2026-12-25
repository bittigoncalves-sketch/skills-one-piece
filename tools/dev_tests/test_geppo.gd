extends SceneTree
# ============================================================================
#  GEPPO (23/12/2026): o Mestre do Geppo saiu do jogo (pulo no ar de graça deixava lutar do céu). Só existe o do Barba Negra, que gasta energia.
#    tools/dev_tests/testar.sh test_geppo
# ============================================================================
var _falhas := 0
var _ok_n := 0


func _ok(rotulo: String, cond: bool) -> void:
	_ok_n += int(cond)
	_falhas += int(not cond)
	print("   %s %s" % ["✓" if cond else "❌", rotulo])


func _init() -> void:
	_executar.call_deferred()


func _executar() -> void:
	await process_frame
	_ok("o NPC e a loja dele não existem mais", not NpcDaIlha.FICHAS.has("npc_mestre_geppo") and not ResourceLoader.exists("res://src/historia/npcs/loja_do_mestre_geppo.gd"))
	var mapa := MapaArquivo.carregar("res://mapas/historia/baseplate.json")
	_ok("o mapa abre", mapa["ok"])
	_ok("nem no mapa", not (mapa["mapa"]["pecas"] as Array).any(func(p: Dictionary) -> bool: return str(p.get("modelo", "")) == "npc_mestre_geppo"))
	var p := ProgressaoDoPersonagem.new()
	_ok("personagem novo não pula no ar", not p.capacidades().can_double_jump)
	p.ouro = 100000
	_ok("o Barba Negra vende o pulo no ar", p.comprar_habilidade("pulo_duplo", 1))
	_ok("e ele custa energia por pulo (%.0f)" % p.capacidades().custo_pulo_no_ar, p.capacidades().custo_pulo_no_ar > 0.0 and p.capacidades().can_double_jump)
	# save de quem tinha o Geppo grátis
	var caminho := "user://test_geppo.json"
	var velho := ProgressaoDoPersonagem.new()
	velho.corpo = "masculino"
	var d := velho.para_dict()
	d["desbloqueios"]["geppo"] = true
	var f := FileAccess.open(caminho, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var c := ProgressaoDoPersonagem.carregar(caminho).capacidades()
	_ok("save antigo: fica com o pulo no ar e o dash, agora pagos", c.can_double_jump and c.can_dash and c.custo_pulo_no_ar > 0.0 and c.custo_dash_no_ar > 0.0)
	# toda missão aponta para um NPC que existe
	var orfas := []
	for id: String in ProgressaoDoPersonagem.Missoes.TABELA:
		var n := str(ProgressaoDoPersonagem.Missoes.dados(id).get("npc", ""))
		if n == "npc_mestre_geppo":
			orfas.append(id)
	_ok("nenhuma missão depende dele %s" % [orfas], orfas.is_empty())
	print("\nGEPPO %d conferem | %d divergem" % [_ok_n, _falhas])
	quit(1 if _falhas > 0 else 0)
