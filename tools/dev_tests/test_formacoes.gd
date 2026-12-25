extends SceneTree
## Formações, regiões e proteção de facção (19/12/2026). Cena mínima: chão plano, um alvo e personagens montados pela ficha.
##   godot --headless --path . --fixed-fps 60 --script res://tools/dev_tests/test_formacoes.gd
var _falhas := 0
func _init() -> void:
	call_deferred("_r")
func _ok(c: bool, m: String) -> void:
	print(("  ✅ " if c else "  ❌ ") + m)
	if not c: _falhas += 1
func _quadros(n: int) -> void:
	for i in n: await physics_frame


class Alvo extends CharacterBody3D:
	var health := 100000.0
	func take_damage(_a = 0, _b = null, _c = null, _d = null, _e = null) -> void:
		pass


func _novo(faccao: String, fogo: bool, onde: Vector3, alvo: Node3D) -> PersonagemMinePiece:
	var f := DadosEastBlue.ficha("pirate").duplicate(true)
	f["id"] = "teste_tiro" if fogo else "teste_lamina"      # id sem equipamento do mod: o sorteio não troca o papel
	f["faccao"] = faccao
	f["arma_de_fogo"] = fogo
	f["espada"] = not fogo
	f["alcance_de_perseguicao"] = 60.0
	var p := PersonagemMinePiece.new()
	p.montar(f, "pi_bandit_m3" if fogo else str(f.get("modelo", "")))
	root.add_child(p)
	p.global_position = onde
	p.ponto_de_origem = onde
	p.cerebro.alvo = alvo
	return p


func _r() -> void:
	await process_frame
	var chao := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(200, 2, 200)
	forma.shape = caixa
	chao.add_child(forma)
	chao.position.y = -1.0
	root.add_child(chao)
	var alvo := Alvo.new()
	alvo.add_to_group("player")
	root.add_child(alvo)
	alvo.global_position = Vector3(0, 0.2, 0)

	print("\n-- regiões --")
	var ilha := Rect2(-200, -200, 400, 400)
	var rumo := RegioesDeFaccao.rumo_da_marinha("x")
	var lado := Vector3(rumo.x, 0, rumo.y) * 100.0
	_ok(RegioesDeFaccao.pode_nascer("marinha", "x", ilha, lado) and not RegioesDeFaccao.pode_nascer("pirata:a", "x", ilha, lado), "lado da Marinha: só marinheiro")
	_ok(RegioesDeFaccao.pode_nascer("pirata:a", "x", ilha, -lado) and not RegioesDeFaccao.pode_nascer("marinha", "x", ilha, -lado), "lado pirata: só pirata")
	_ok(not RegioesDeFaccao.pode_nascer("marinha", "x", ilha, Vector3.ZERO) and not RegioesDeFaccao.pode_nascer("pirata:a", "x", ilha, Vector3.ZERO)
		and RegioesDeFaccao.pode_nascer("mod", "x", ilha, Vector3.ZERO), "faixa do meio: nem um nem outro")

	print("\n-- formação --")
	var frente: Array[PersonagemMinePiece] = []
	var tiro: Array[PersonagemMinePiece] = []
	for i in 2:
		frente.append(_novo("pirata:teste", false, Vector3(-4 + i * 8, 0.1, 22), alvo))
	for i in 4:
		tiro.append(_novo("pirata:teste", true, Vector3(-6 + i * 4, 0.1, 26), alvo))
	await process_frame
	_ok(Formacao.eh_atirador(tiro[0]) and not Formacao.eh_atirador(frente[0]) and tiro[0].get_node_or_null("AtiradorDeMosquete") != null, "papéis: 4 mosqueteiros, 2 de lâmina")
	_ok(Formacao.grupo(tiro[0], alvo).size() == 6, "um grupo de 6 (%d)" % Formacao.grupo(tiro[0], alvo).size())
	await _quadros(360)
	var perto_frente := frente.all(func(p): return p.global_position.distance_to(alvo.global_position) < 6.0)
	_ok(perto_frente, "lâminas chegaram na frente (%.1f e %.1f m)" % [frente[0].global_position.distance_to(alvo.global_position), frente[1].global_position.distance_to(alvo.global_position)])
	var distancias := tiro.map(func(p): return p.global_position.z)
	_ok(distancias.min() > 12.0 and distancias.max() < 21.0, "atiradores em fileira atrás (z = %s)" % str(distancias.map(func(d): return snappedf(d, 0.1))))
	var mosquetes := tiro.map(func(p): return p.get_node("AtiradorDeMosquete") as AtiradorDeMosquete)
	var misturado := 0
	var avancou := 0.0
	var antes := tiro[0].global_position.z
	for i in 900:
		await physics_frame
		var recarregando: int = mosquetes.filter(func(m): return m.estado == AtiradorDeMosquete.Estado.RECARREGANDO).size()
		misturado += 1 if recarregando > 0 and recarregando < mosquetes.size() else 0
		avancou = maxf(avancou, tiro[0].global_position.z) - 0.0
		antes = minf(antes, tiro[0].global_position.z)
	_ok(misturado > 200, "revezam: em %d de 900 quadros uns recarregam e outros não" % misturado)
	_ok(avancou - antes > 1.5, "vai à frente para atirar e recua para recarregar (entre z %.1f e %.1f)" % [antes, avancou])
	_ok(mosquetes.all(func(m): return m.disparos >= 1), "todos atiraram %s" % str(mosquetes.map(func(m): return m.disparos)))

	print("\n-- proteção de facção --")
	var colega := _novo("pirata:teste", false, Vector3(40, 0.1, 40), null)
	var outro := _novo("pirata:outro", false, Vector3(42, 0.1, 40), null)
	var vitima := _novo("pirata:teste", false, Vector3(44, 0.1, 40), null)
	await process_frame
	vitima._chamar_a_faccao(alvo)
	_ok(colega.cerebro._revide == alvo, "pirata do mesmo bando acode")
	_ok(outro.cerebro._revide == null, "o de outro bando não se mete")
	for p in [colega, outro, vitima]:
		p.queue_free()

	print("\n-- caiu a frente: os atiradores se espalham --")
	for p in frente:
		p.queue_free()
	await _quadros(420)
	var angulos := tiro.map(func(p): return rad_to_deg(atan2(p.global_position.x, p.global_position.z)))
	angulos.sort()
	_ok(angulos.max() - angulos.min() > 150.0, "espalhados em volta do alvo (%s graus)" % str(angulos.map(func(a): return roundi(a))))

	print("\n%s" % ("TUDO CERTO" if _falhas == 0 else "%d FALHA(S)" % _falhas))
	quit(1 if _falhas > 0 else 0)
