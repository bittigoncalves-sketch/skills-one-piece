extends SceneTree
# Moradores da vila no corpo em caixas, do tamanho do jogador (21/11/2026). Rodar:
#   godot --headless --path . --script tools/dev_tests/test_moradores_quadrados.gd
var _f := 0
func ok(m: String, c: bool) -> void:
	print(("  ok  " if c else "  FALHA  ") + m)
	if not c: _f += 1

func _altura(n: Node) -> Array:
	var lo := 1e9; var hi := -1e9
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree() or str(mi.name) == "Nome": continue
		var a: AABB = mi.global_transform * mi.mesh.get_aabb()
		lo = min(lo, a.position.y); hi = max(hi, a.end.y)
	return [lo, hi]

func _init() -> void:
	await process_frame
	print("\n===== MORADORES QUADRADOS =====")
	# jogador de referência: o corpo da campanha montado como o NPC (sem ficha), altura do rig de 1,5 m
	var x := 0.0
	for tipo in VisualDeMorador.APARENCIAS:
		var n := NpcDaIlha.new(); n.tipo = tipo; n.position = Vector3(x, 0, 0); x += 3.0
		root.add_child(n)
		await process_frame
		var corpo := n.get_node("Corpo")
		var h := _altura(corpo)
		var esc := (corpo as Node3D).scale.x
		var f := NpcDaIlha.ficha(tipo)
		if f.has("remaster") and ResourceLoader.exists("res://mapas/modelos/%s.glb" % str(f["remaster"])):
			# Dadan e Rika (16/12/2026): corpo do REMASTER feito pelo Codex, não o de caixas (`test_trio_remaster` mede a altura)
			ok("%s: corpo do remaster (sem o boneco de caixas)" % tipo, not corpo.has_meta("corpo_historia") and n.get("_anim_remaster") != null)
			continue
		var instrutor := f.has("tamanho")
		print("  %s: h=%.2f sola=%.3f escala=%.2f" % [tipo, h[1] - h[0], h[0], esc])
		ok("%s: corpo em caixas" % tipo, corpo.has_meta("corpo_historia"))
		# Desde 02/12/2026 o morador segue a escala do jogador (`EscalaDoJogador.escala()`, 1,37): a faixa de 1,5–1,9 m vale antes dela.
		var k := EscalaDoJogador.escala()
		ok("%s: tamanho do jogador (corpo 1,5–1,9 m × a escala do jogador %.2f)" % [tipo, k], is_equal_approx(esc, k)
			and (h[1] - h[0]) / k > 1.45 and (h[1] - h[0]) / k < 1.95)
		ok("%s: pés no chão (±4 cm)" % tipo, absf(h[0]) < 0.04)
		# a capa da ficha pintou o peito
		var peito := n.find_child("Peito", true, false) as MeshInstance3D
		if peito != null and f.has("capa"):
			# o material que de fato é desenhado: `material_override` vence o da superfície (04/12/2026, erros.md)
			var m := (peito.material_override if peito.material_override != null else peito.get_surface_override_material(0)) as StandardMaterial3D
			var com_roupa := str(VisualDeMorador.aparencia(tipo).get("roupa", "original")) != "original"
			if com_roupa:
				# roupa do catálogo (sobretudo do Higuma, sailor do Coby, vestido da Rika): a cor lisa NÃO cobre a roupa (05/12/2026)
				ok("%s: roupa do catálogo sem a capa lisa por cima" % tipo, m == null or not m.albedo_color.is_equal_approx(f["capa"]))
			else:
				ok("%s: peito na cor da capa" % tipo, m != null and m.albedo_color.is_equal_approx(f["capa"]))
	var barba := NpcDaIlha.new(); barba.tipo = "npc_barba_negra"; root.add_child(barba); await process_frame
	ok("Barba Negra continua com o rig dele (sem corpo quadrado)", not barba.get_node("Corpo").has_meta("corpo_historia"))
	print("\n" + ("TUDO OK" if _f == 0 else "%d FALHA(S)" % _f))
	quit(1 if _f > 0 else 0)
