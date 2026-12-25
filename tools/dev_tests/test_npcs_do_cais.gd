extends SceneTree
# Trio do cais (16/12/2026): Barba Negra, vendedor de barcos e recrutador em TODO cais de TODA ilha. Dados puros do mapa real (sem subir o jogo). Rodar:
#   godot --headless --path . --script res://tools/dev_tests/test_npcs_do_cais.gd
var _f := 0
func ok(m: String, c: bool) -> void:
	print(("  ok  " if c else "  FALHA  ") + m)
	if not c: _f += 1

func _init() -> void: _rodar.call_deferred()

## Todas as peças do mapa montado (principal + anexos), como o jogo lê.
func _mapa() -> Dictionary:
	var r := MapaArquivo.carregar("res://mapas/historia/baseplate.json")
	if not bool(r["ok"]):
		print("  FALHA  mapa inválido: ", r["erros"])
		quit(1)
	return r["mapa"]

func _rodar() -> void:
	await process_frame
	print("\n===== TRIO DO CAIS =====")
	var mapa := _mapa()
	var pecas: Array = mapa["pecas"]
	ok("mapa real carregado (%d peças)" % pecas.size(), pecas.size() > 5000)
	var piers: Array = pecas.filter(func(p): return str(p["id"]).ends_with("_pier"))
	var manuais := NpcsDoCais.CAIS_MANUAIS.keys().filter(func(id): return pecas.any(func(p): return p["id"] == id))
	ok("30 píeres gerados + os %d cais manuais existem no mapa" % NpcsDoCais.CAIS_MANUAIS.size(), piers.size() == 30 and manuais.size() == NpcsDoCais.CAIS_MANUAIS.size())
	# Por ilha: o `sub_mapa` do jogo separa as ilhas; aqui o recorte é por prefixo do píer.
	var total := 0
	for pier in piers:
		var prefixo := str(pier["id"]).trim_suffix("pier")
		var da_ilha: Array = pecas.filter(func(p): return str(p["id"]).begins_with(prefixo))
		var pts := NpcsDoCais.pontos(da_ilha)
		var tipos := pts.map(func(d): return d["tipo"])
		ok("%s: todos os tipos do cais, um de cada (%s)" % [prefixo, ",".join(tipos)], pts.size() == NpcsDoCais.TIPOS.size() and NpcsDoCais.TIPOS.all(func(t): return tipos.has(t)))
		total += pts.size()
		# Terra adentro: a fileira fica do lado das outras peças, não do mar.
		var po: Vector3 = pier["posicao"]
		var cx := 0.0; var cz := 0.0; var n := 0
		for q in da_ilha:
			if q["id"] != pier["id"] and q["tipo"] == "modelo":
				cx += q["posicao"].x; cz += q["posicao"].z; n += 1
		var centro := Vector2(cx / n, cz / n)
		var d0: Vector3 = pts[0]["pos"]
		ok("%s: a fileira está mais perto do centro da ilha que o píer" % prefixo, Vector2(d0.x, d0.z).distance_to(centro) < Vector2(po.x, po.z).distance_to(centro))
		# Sem colisão com construção nem com NPC já posto na ilha.
		var livre := true
		for d in pts:
			for q in da_ilha:
				if q["tipo"] != "modelo" or not bool(q.get("colisao", false)) or str(q["id"]).ends_with("pier") or NpcsDoCais.CHAO_CAMINHAVEL.has(str(q["id"])):
					continue
				if _dentro(q, d["pos"], 1.2): livre = false; print("    bate em ", q["id"], " (", d["tipo"], ")")
		ok("%s: nenhum dos 3 nasce dentro de uma construção" % prefixo, livre)
	# Quem já está perto não é duplicado (vendedor do Dawn).
	var dw: Array = pecas.filter(func(p): return str(p["id"]).begins_with("dw_"))
	var dw_exist := [{"tipo": "npc_vendedor_barcos", "pos": Vector3(2213.5, 3.05, 229.0)}]
	var dw_pts := NpcsDoCais.pontos(dw, dw_exist)
	ok("Dawn: o vendedor que já existe no cais não é copiado (sobram %d)" % dw_pts.size(), dw_pts.size() == NpcsDoCais.TIPOS.size() - 1 and not dw_pts.any(func(d): return d["tipo"] == "npc_vendedor_barcos"))
	# Cais manuais: Macacos e cidade inicial.
	for id in NpcsDoCais.CAIS_MANUAIS:
		var peca: Array = pecas.filter(func(p): return p["id"] == id)
		var pts := NpcsDoCais.pontos(peca)
		ok("cais manual %s: um de cada" % id, pts.size() == NpcsDoCais.TIPOS.size())
	ok("recrutador custa 40", load("res://src/historia/npcs/loja_do_recrutador.gd").PRECO_DO_RECRUTA == 40)
	print("\n===== %s =====" % ("TUDO OK" if _f == 0 else "%d FALHA(S)" % _f))
	quit(1 if _f > 0 else 0)

## O ponto (x, z) cai na pegada (girada) da peça, com folga `m`?
func _dentro(q: Dictionary, pos: Vector3, m: float) -> bool:
	var c: Vector3 = q["posicao"]
	var t: Vector3 = q["tamanho"]
	var g := deg_to_rad(float((q["rotacao_graus"] as Vector3).y))
	var d := Vector2(pos.x - c.x, pos.z - c.z).rotated(g)      # para o espaço local da peça
	return absf(d.x) < t.x * 0.5 + m and absf(d.y) < t.z * 0.5 + m
