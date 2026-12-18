extends SceneTree
## Trio do remaster (16/12/2026): Helmeppo (PersonagemMinePiece), Dadan e Rika (NpcDaIlha) com o modelo novo, na altura certa, no chão, com clipes.
var ok := 0
var falhas := 0
func _init() -> void:
	rodar.call_deferred()
func confere(c: bool, m: String) -> void:
	if c: ok += 1
	else:
		falhas += 1
		print("FALHOU: ", m)
func q(n: int) -> void:
	for i in n: await physics_frame
func altura_visivel(no: Node3D) -> Array:
	var lo := INF
	var hi := -INF
	for m in no.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree() or str(mi.name).to_lower().begins_with("item"):
			continue
		var aabb := mi.global_transform * mi.get_aabb()
		lo = minf(lo, aabb.position.y)
		hi = maxf(hi, aabb.end.y)
	return [lo, hi]
func rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_trio.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_trio.json"))
	root.get_node("GameFlow").start_story()
	for i in 3000:
		await physics_frame
		if get_first_node_in_group("player") != null and i > 150: break
	await q(60)
	var m = current_scene
	var p: Node3D = get_first_node_in_group("player")
	# Helmeppo: o modelo do mod é trocado pelo do remaster, na altura do jogador
	for id in ["pi_helmeppo_ref", "pi_dadan_ref", "pi_rika_ref"]:
		confere(ResourceLoader.exists("res://mapas/modelos/%s.glb" % id), id + ".glb existe")
	confere(VariantesDeHumanoide.substituto("mp_helmeppo") == "pi_helmeppo_ref" and VariantesDeHumanoide.substituto("mp_marine") == "", "só o Helmeppo é trocado (marinheiro comum não)")
	var ficha := DadosEastBlue.ficha_do_modelo("mp_helmeppo").duplicate(true)
	var h := PersonagemMinePiece.new()
	h.montar(ficha, "mp_helmeppo")
	h.position = p.global_position + Vector3(6, 0, 0)
	m.add_child(h)
	await q(30)
	confere(h.modelo_visual_id == "pi_helmeppo_ref", "o Helmeppo usa o corpo do remaster (%s)" % h.modelo_visual_id)
	var ah := altura_visivel(h)
	var alt_h: float = ah[1] - ah[0]
	confere(absf(alt_h - 2.05) < 0.12, "Helmeppo com ~2,05 m (%.2f)" % alt_h)
	confere(absf(ah[0] - h.global_position.y) < 0.1, "pés do Helmeppo no chão (%.2f)" % (ah[0] - h.global_position.y))
	# Dadan e Rika como NPCs
	var npcs := {}
	for tipo in ["npc_dadan", "npc_rika"]:
		var n := NpcDaIlha.new()
		n.tipo = tipo
		n.biblioteca = MapaMontador.biblioteca_em_uso()
		n.position = p.global_position + Vector3(-5 if tipo == "npc_dadan" else -8, 0, 4)
		m.add_child(n)
		npcs[tipo] = n
	await q(90)
	var dadan: NpcDaIlha = npcs["npc_dadan"]
	var rika: NpcDaIlha = npcs["npc_rika"]
	confere(dadan._anim_remaster != null and rika._anim_remaster != null, "Dadan e Rika têm o corpo do remaster com clipes")
	confere(dadan._rig == null and rika._rig == null, "sem o boneco de caixas")
	var ad := altura_visivel(dadan)
	var ar := altura_visivel(rika)
	var alt_d: float = ad[1] - ad[0]
	var alt_r: float = ar[1] - ar[0]
	confere(absf(alt_d - 2.04) < 0.12, "Dadan com ~2,04 m (%.2f)" % alt_d)
	confere(absf(alt_r - 1.42) < 0.12, "Rika com ~1,42 m (%.2f)" % alt_r)
	confere(alt_r / alt_d > 0.64 and alt_r / alt_d < 0.74, "Rika é ~0,69 da Dadan (%.2f), como na imagem do Codex" % (alt_r / alt_d))
	confere(absf(ad[0] - dadan.global_position.y) < 0.12 and absf(ar[0] - rika.global_position.y) < 0.12, "os pés dos dois no chão (%.2f / %.2f)" % [ad[0] - dadan.global_position.y, ar[0] - rika.global_position.y])
	confere(dadan._anim_remaster.current_animation in ["idle", "walk"], "tocando idle/andar (%s)" % dadan._anim_remaster.current_animation)
	# a ficha continua inteira: missão e loja
	confere(NpcDaIlha.ficha("npc_dadan").get("missao", "") == "trabalho_da_dadan" and NpcDaIlha.ficha("npc_rika").get("missao", "") == "os_bolinhos_da_rika", "missões da Dadan e da Rika intactas")
	# a cena do arco usa o corpo novo como objeto estático
	var arco := ArcoDeIlha.new()
	arco.biblioteca = MapaMontador.biblioteca_em_uso()
	m.add_child(arco)
	var obj := arco._modelo("mp_helmeppo")
	confere(obj != null and obj.name == "pi_helmeppo_ref", "objeto de cena do Helmeppo é o do remaster")
	print("TRIO_REMASTER ok=%d falhas=%d" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
