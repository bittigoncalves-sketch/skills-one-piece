extends SceneTree
## VARIANTES DE PIRATA, MARINHEIRO E BANDIDO + TAMANHO + MOSQUETE (26/11/2026, pedido do dono).
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_variantes_humanoides.gd
var _ok_n := 0
var _falhas := 0


func _ok(c: bool, msg: String) -> void:
	if c:
		_ok_n += 1
	else:
		_falhas += 1
		print("  FALHOU: " + msg)


func _altura(n: Node) -> float:
	var lo := 1e9
	var hi := -1e9
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree() or str(mi.name).to_lower().begins_with("item"):
			continue
		var a: AABB = mi.global_transform * mi.mesh.get_aabb()
		lo = minf(lo, a.position.y)
		hi = maxf(hi, a.end.y)
	return hi - lo


func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	await process_frame
	var ref := NpcDaIlha.new()
	ref.tipo = "npc_comida"
	root.add_child(ref)
	await process_frame
	var h_ref := _altura(ref.get_node("Corpo"))
	# a referência É o jogador do Modo História (corpo de 1,5 m × `escala_para_altura_dos_inimigos`), não o corpo de 1,5 m antigo
	_ok(absf(h_ref - 1.512 * EscalaDoJogador.escala()) < 0.06, "referência = jogador do Modo História (%.2f m)" % h_ref)
	var chao := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(400, 1, 400)
	col.shape = caixa
	chao.add_child(col)
	chao.position.y = -0.5
	root.add_child(chao)
	# --- 15 corpos: existem, no tamanho do jogador, cápsula = altura visível; 3 M + 2 F por ficha
	var x := 0.0
	for ficha_id in VariantesDeHumanoide.FICHAS:
		var machos := 0
		var femeas := 0
		var vistos := {}
		for i in 5:
			var p := PersonagemMinePiece.new()
			p.set_meta("semente_da_variante", i)
			p.montar(DadosEastBlue.ficha(ficha_id), str(DadosEastBlue.ficha(ficha_id).get("modelo", "")))
			p.position = Vector3(x, 0, 30)
			x += 3.0
			root.add_child(p)
			await process_frame
			await process_frame
			var m := p.modelo_visual_id
			vistos[m] = true
			_ok(VariantesDeHumanoide.e_variante(m), "%s semente %d: corpo é variante (%s)" % [ficha_id, i, m])
			if VariantesDeHumanoide.e_feminina(m):
				femeas += 1
			else:
				machos += 1
			if p.player_de_animacao() != null:
				p.player_de_animacao().stop()                       # mede na pose de repouso (um clipe de golpe no meio mudaria a altura)
				p.player_de_animacao().advance(0.0)
			var h := _altura(p)
			_ok(h / h_ref >= 0.94 and h / h_ref <= 1.04, "%s: %.2f m = %.2f× o jogador" % [m, h, h / h_ref])
			var forma: CapsuleShape3D = null
			for f in p.get_children():
				if f is CollisionShape3D and (f as CollisionShape3D).shape is CapsuleShape3D:
					forma = (f as CollisionShape3D).shape
			_ok(forma != null and absf(forma.height - h) < 0.08, "%s: cápsula %.2f = altura visível %.2f" % [m, forma.height if forma else -1.0, h])
			var tem_atirador := p.get_node_or_null("AtiradorDeMosquete") != null
			# pirata/marinheiro do remaster (17/12/2026): quem não é lutador atira; o bandido segue pela variante
			var atira: bool = not p.lutador if m.ends_with("_ref") else VariantesDeHumanoide.e_atirador(m)
			_ok(tem_atirador == atira, "%s: mosquete só nos atiradores" % m)
		# pirata e marinheiro usam os corpos do REMASTER (1 masculino + 1 feminino, 16/12/2026); o bandido segue com 5 variantes
		var com_remaster := VariantesDeHumanoide.REFERENCIAS.has(ficha_id) and VariantesDeHumanoide.ids(ficha_id).size() >= 2
		_ok(machos >= 1 and femeas >= 1 and (com_remaster or (machos == 3 and femeas == 2)), "%s: masculinos e femininos (%d/%d)" % [ficha_id, machos, femeas])
		_ok(vistos.size() > 2 if com_remaster else vistos.size() == 5, "%s: %d corpos distintos" % [ficha_id, vistos.size()])
	_ok(VariantesDeHumanoide.escolher("pirate", "mp_pirate_pirate3", 7) == VariantesDeHumanoide.escolher("pirate", "mp_pirate", 7), "mesma semente, mesmo corpo")
	# --- sem arma do mod duplicada por cima da arma própria (sorteio do nascimento do mod)
	var d := PersonagemMinePiece.new()
	d.set_meta("semente_da_variante", 1)
	d.montar(DadosEastBlue.ficha("pirate"), "mp_pirate")
	root.add_child(d)
	for k in 90:
		await process_frame
	var item := d.find_child("itemMainHand", true, false)
	var armas_do_mod := 0
	for c in (item.get_children() if item != null else []):
		if c.name != "PirataRef_sabre" and c.name != "MosqueteDoRemaster":
			armas_do_mod += 1
	_ok(item != null and armas_do_mod == 0, "variante: nenhuma arma do mod por cima da própria")
	# --- o bandido do mapa deixou de ser o boneco vestido
	_ok(not NinhoDeInimigo.bandido_antigo_ativo, "bandido antigo (Base com roupa) desligado")
	# --- mosquete: ciclo mira → tiro → recarga com intervalo
	var s := GDScript.new()
	s.source_code = "extends CharacterBody3D\nvar recebido := 0.0\nfunc take_damage(a: float, _p := Vector3.ZERO, _k := Vector3.ZERO, _h := 0.0) -> void:\n\trecebido += a\n"
	s.reload()
	var alvo := CharacterBody3D.new()
	alvo.set_script(s)
	var ac := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.height = 1.6
	ac.shape = cap
	ac.position.y = 0.8
	alvo.add_child(ac)
	alvo.position = Vector3(0, 0, 0)
	alvo.add_to_group("player")
	root.add_child(alvo)
	for id in ["pi_bandit_m3", "pi_bandit_f2"]:
		var b := PersonagemMinePiece.new()
		b.set_meta("semente_da_variante", 2 if id.ends_with("m3") else 4)
		b.montar(DadosEastBlue.ficha("bandit"), "mp_bandit")
		b.position = Vector3(0, 0.1, -18)
		root.add_child(b)
		await process_frame
		_ok(b.modelo_visual_id == id, "%s: corpo certo (%s)" % [id, b.modelo_visual_id])
		var at := b.get_node("AtiradorDeMosquete") as AtiradorDeMosquete
		var anim := b.player_de_animacao()
		_ok(anim != null and anim.has_animation(AnimacaoDoMosquete.RECARREGAR), "%s: animação de recarregar instalada" % id)
		if anim != null and anim.has_animation(AnimacaoDoMosquete.RECARREGAR):
			_ok(is_equal_approx(anim.get_animation(AnimacaoDoMosquete.RECARREGAR).length, AtiradorDeMosquete.RECARGA_S), "%s: recarga dura %.1f s" % [id, AtiradorDeMosquete.RECARGA_S])
		var tempos: Array[float] = []
		var t := 0.0
		var vistos_recarga := false
		var antes := 0
		for q in 60 * 9:
			b.cerebro.alvo = alvo
			await physics_frame
			t += 1.0 / 60.0
			if at.disparos > antes:
				tempos.append(t)
				antes = at.disparos
			if at.estado == AtiradorDeMosquete.Estado.RECARREGANDO:
				vistos_recarga = true
				_ok(at.recarga_restante() > 0.0, "%s: recarga_restante > 0 durante a recarga" % id)
		_ok(tempos.size() >= 2 and tempos.size() <= 4, "%s: %d tiros em 9 s (recarga limita)" % [id, tempos.size()])
		for k in range(1, tempos.size()):
			_ok(tempos[k] - tempos[k - 1] >= AtiradorDeMosquete.INTERVALO - 0.1, "%s: tiros %d→%d com %.2f s (≥ %.1f)" % [id, k, k + 1, tempos[k] - tempos[k - 1], AtiradorDeMosquete.INTERVALO])
		_ok(vistos_recarga, "%s: passou pelo estado RECARREGANDO" % id)
		_ok(float(alvo.get("recebido")) > 0.0, "%s: a bala acerta o alvo (%.0f de dano)" % [id, float(alvo.get("recebido"))])
		alvo.set("recebido", 0.0)
		b.queue_free()
	# --- espadachim não tem mosquete
	var e := PersonagemMinePiece.new()
	e.set_meta("semente_da_variante", 0)
	e.montar(DadosEastBlue.ficha("bandit"), "mp_bandit")
	root.add_child(e)
	await process_frame
	_ok(e.get_node_or_null("AtiradorDeMosquete") == null, "bandit_m1: sem mosquete (usa o terçado)")
	print("RESULTADO: %d ok, %d falhas" % [_ok_n, _falhas])
	quit(1 if _falhas > 0 else 0)
