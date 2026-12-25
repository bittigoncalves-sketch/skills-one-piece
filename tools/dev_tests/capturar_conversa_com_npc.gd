extends SceneTree
# ============================================================================
#  CONVERSA COM NPC — fotos (04/12/2026) para o dono aprovar a câmera da conversa: frente livre, parede na frente e o Barba Negra.
#    DISPLAY=:1 "$(./find_godot.sh)" --path . --script tools/dev_tests/capturar_conversa_com_npc.gd -- <pasta>
#  ⚠️ Abre janela na tela (sem Xvfb): só com o dono avisado.
# ============================================================================

const MAPA := "user://capturar_conversa_mapa.json"
const PROGRESSO := "user://capturar_conversa.json"
var saida := ""
var p: Node3D
var hud


func _init() -> void:
	_executar.call_deferred()


func q(n: int) -> void:
	for i in n:
		await process_frame


func foto(nome: String) -> void:
	await q(4)
	await RenderingServer.frame_post_draw
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(saida.path_join(nome + ".png"))
	print("foto: ", saida.path_join(nome + ".png"))


func _executar() -> void:
	var args := OS.get_cmdline_user_args()
	saida = args[0] if args.size() > 0 else "user://capturas_conversa"
	DirAccess.make_dir_recursive_absolute(saida)
	root.size = Vector2i(1280, 720)
	var mapa: Dictionary = MapaArquivo.carregar("res://tools/dev_tests/fixtures/mapa_baseplate.json")["mapa"]
	var bib := BibliotecaDeModelos.padrao()
	var onde := {"npc_vendedor_frutas": Vector3(0, 0, -10), "npc_pescador": Vector3(12, 0, -10), "npc_barba_negra": Vector3(-12, 0, -10)}
	for tipo: String in onde:
		var id := ""
		for m in bib.ids():
			if bib.comportamento_do_modelo(m) == tipo:
				id = m
		var tam := bib.info(id)["tamanho"] as Vector3
		mapa["pecas"].append({"id": "peca_" + tipo, "tipo": "modelo", "modelo": id, "posicao": onde[tipo] + Vector3.UP * tam.y * 0.5,
			"rotacao_graus": Vector3.ZERO, "tamanho": tam, "cor": Color.WHITE, "material": "liso", "colisao": true})
	mapa["pecas"].append({"id": "parede", "tipo": "caixa", "posicao": Vector3(12, 1.5, -11.1), "rotacao_graus": Vector3.ZERO,
		"tamanho": Vector3(3.0, 3.0, 0.4), "cor": Color(0.55, 0.45, 0.35), "material": "liso", "colisao": true})
	MapaArquivo.salvar(MAPA, mapa)
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", MAPA)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	modo.set("progresso_forcado", PROGRESSO)
	root.get_node("GameFlow").start_story()
	await q(180)
	p = get_first_node_in_group("player")
	hud = current_scene.get("_hud")
	var npcs: NpcsDaIlha = current_scene.get("_npcs")
	var por_tipo := {}
	for n in npcs.npcs:
		por_tipo[n.tipo] = n
	var nomes := {"npc_vendedor_frutas": "1_frente_livre", "npc_pescador": "2_parede_na_frente", "npc_barba_negra": "3_barba_negra"}
	for tipo in nomes:
		var npc: Node3D = por_tipo[tipo]
		p.global_position = npc.global_position + Vector3(1.5, 1.0, 2.5)
		p.velocity = Vector3.ZERO
		await q(20)
		hud.call("_conversar_com", npc)
		await q(30)
		await foto(nomes[tipo])
		hud.fechar_loja()
		if hud.caixa_de_fala().ativa():
			hud.caixa_de_fala().pular()
		await q(20)
	quit(0)
