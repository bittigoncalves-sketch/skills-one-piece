extends SceneTree
## O RICHIE (leão, quadrúpede) fora do molde humano de `test_modelos_de_chefes`: corpo, chão, juntas das patas, passo, golpes e piscada.
##   tools/dev_tests/testar.sh test_modelo_do_richie

const GolpesDeChefe := preload("res://src/historia/east_blue/golpes_de_chefe.gd")
const DT := 1.0 / 60.0
const PERNAS := ["fe", "fd", "te", "td"]
var oks := 0
var falhas := 0
var p: PersonagemMinePiece
var anim: AnimationPlayer


func ok(cond: bool, o_que: String) -> void:
	oks += int(cond)
	falhas += int(not cond)
	print(("  ok " if cond else "  FALHA ") + o_que)


func _init() -> void:
	_rodar.call_deferred()


func no(nome: String) -> Node3D:
	return p.get("_modelo").find_child(nome, true, false) as Node3D


func malhas() -> Array:
	return p.get("_modelo").find_children("*", "MeshInstance3D", true, false)


func alturas() -> Vector2:
	var r := Vector2(INF, -INF)
	for m: MeshInstance3D in malhas():
		for s in m.mesh.get_surface_count():
			for v: Vector3 in m.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				var y := (m.global_transform * v).y
				r = Vector2(minf(r.x, y), maxf(r.y, y))
	return r


func _rodar() -> void:
	var cena := Node3D.new()
	root.add_child(cena)
	current_scene = cena
	var ficha := DadosEastBlue.ficha_do_modelo("mp_richie").duplicate(true)
	ficha["nome"] = "Richie"
	ficha["faccao"] = "raid:teste"
	p = PersonagemMinePiece.new()
	p.montar(ficha, "mp_richie")
	cena.add_child(p)
	p.cerebro.set_physics_process(false)
	p.set_physics_process(false)
	await physics_frame
	anim = p.player_de_animacao()
	ok(p.modelo_visual_id == "pi_richie_ref" and anim != null, "nasce com o corpo próprio (%s)" % p.modelo_visual_id)
	if anim == null:
		quit(1)
		return
	anim.play(p._achar_clipe("idle"))
	anim.seek(0.0, true)
	var h := alturas()
	ok(absf(p.altura_base - 2.0) < 0.01 and absf(h.y - 2.0) < 0.12, "altura da cápsula %.2f m e visível %.2f m" % [p.altura_base, h.y])
	ok(absf(h.x) < 0.03, "patas no chão parado (%.3f m)" % h.x)
	ok(no("cabeca").global_position.z < no("cauda1").global_position.z, "a cabeça olha para a frente do jogo (−Z)")
	# andar e correr. O cérebro usa `walk` a 1,8 e a 3,6 m/s (0,4 e 0,8 da perseguição): o clipe fica no meio, 2,7; `sprint` é a 4,5.
	for ciclo: Array in [["walk", 2.7], ["sprint", 4.5]]:
		anim.play(p._achar_clipe(ciclo[0]), 0.0)
		var dura := anim.get_animation(p._achar_clipe(ciclo[0])).length
		var faixa := {}
		var baixo := INF
		var alto := -INF
		var andou := 0.0
		var antes := {}
		for i in 61:
			anim.seek(dura * i / 60.0 * 0.9999, true)
			var agora := {}
			for n: String in PERNAS:
				var g := rad_to_deg(no("canela_" + n).rotation.x)
				faixa[n] = Vector2(minf(faixa.get(n, Vector2(INF, 0)).x, g), maxf(faixa.get(n, Vector2(0, -INF)).y, g))
				agora[n] = no("pata_" + n).global_position
			if i % 4 == 0:
				var a := alturas()
				baixo = minf(baixo, a.x)
				alto = maxf(alto, a.x)
			if not antes.is_empty():
				var apoio: String = PERNAS.reduce(func(x: String, y: String) -> String: return x if agora[x].y <= agora[y].y else y)
				andou += absf(agora[apoio].z - antes[apoio].z)
			antes = agora
		ok(faixa.values().all(func(v: Vector2) -> bool: return v.y - v.x > 30.0), "%s: as quatro juntas dobram (%s)" % [ciclo[0], ", ".join(faixa.values().map(func(v: Vector2) -> String: return "%d°" % (v.y - v.x)))])
		ok(baixo > -0.06 and alto < 0.06, "%s: sola mais baixa entre %.3f e %.3f m do chão" % [ciclo[0], baixo, alto])
		ok(absf(andou / dura - ciclo[1]) < ciclo[1] * 0.35, "%s: a pata de apoio recua a %.1f m/s (corpo a %.1f)" % [ciclo[0], andou / dura, ciclo[1]])
		if ciclo[0] == "walk":                  # nas duas velocidades do jogo o ritmo acompanha: pata e corpo iguais
			for v: float in [1.8, 3.6]:
				p._tocar_ciclo(0.0)
				p._tocar_ciclo(v)
				p._tocar_ciclo(v)
				var pata := andou / dura * anim.get_playing_speed()
				ok(p._clipe_atual.begins_with("walk") and absf(pata - v) < v * 0.15, "andando a %.1f m/s a pata de apoio recua a %.2f" % [v, pata])
	for g: Dictionary in GolpesDeChefe.TABELA["richie"]:
		ok(anim.has_animation(str(g.get("prep", ""))), "%s arma o golpe antes (prep %s)" % [g.nome, g.get("prep", "-")])
	# golpes: o clipe pedido toca e a parte certa se mexe
	var alvo := CharacterBody3D.new()
	cena.add_child(alvo)
	var ex := p.get_node_or_null("GolpesDeChefe")
	ok(ex != null and ex.chave == "richie", "golpes da chave richie")
	var parte := {"Patada": "pata_fd", "Mordida": "mandibula", "Bote": "corpo"}
	for g: Dictionary in GolpesDeChefe.TABELA["richie"]:
		anim.stop()
		p.tocar_clipe("idle", 0.1)
		anim.seek(0.0, true)
		var peca := no(parte[g.nome])
		var de := peca.global_position
		var giro := peca.quaternion
		alvo.global_position = Vector3(0, 0, -(float(g.get("de", 0.0)) + float(g.ate)) * 0.5)
		ex.executar(g, alvo)
		var tocou := false
		var andou := 0.0
		var girou := 0.0
		var t := 0.0
		while ex.ocupado() and t < 6.0:
			ex._physics_process(DT)
			anim.advance(DT)
			tocou = tocou or anim.current_animation == g.clipe
			andou = maxf(andou, peca.global_position.distance_to(de) if g.nome == "Patada" else absf(peca.global_position.y - de.y))
			girou = maxf(girou, rad_to_deg(peca.quaternion.angle_to(giro)))
			t += DT
		ok(tocou and (girou > 30.0 if g.nome == "Mordida" else andou > 0.35), "%s: toca %s; %s anda %.2f m e gira %d°" % [g.nome, g.clipe, parte[g.nome], andou, girou])
	p.take_damage(1.0, Vector3(0, 1, -3))
	ok(malhas().all(func(m: MeshInstance3D) -> bool: return m.material_overlay != null), "piscada vermelha cobre as %d malhas" % malhas().size())
	anim.stop()
	anim.play("death")
	anim.seek(1.0, true)
	h = alturas()
	ok(h.x > -0.15 and h.x < 0.15 and h.y < 1.6, "morto fica deitado no chão (%.2f a %.2f m)" % [h.x, h.y])
	print("MODELO_DO_RICHIE %d/%d falhas=%d" % [oks, oks + falhas, falhas])
	quit(1 if falhas > 0 else 0)
