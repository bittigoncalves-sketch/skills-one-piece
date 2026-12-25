extends SceneTree
# ============================================================================
#  RASTREADOR NA ILHA DOS MACACOS, NO JOGO (04/12/2026, pedido do dono: "só deve aparecer uma missão por vez").
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_rastreador_macacos_no_jogo.gd
#  Jogo real: entra na ilha (O Rei da Selva começa sozinha), aceita 2 missões de NPC e lista TODO texto de missão visível na HUD,
#  com o lado da tela — para provar quantas missões aparecem e onde. Também confere que fora dos Macacos a lista continua inteira.
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
var _f := 0
var _o := 0


func _init() -> void:
	_executar.call_deferred()


func _ok(t: String, c: bool) -> void:
	print(("  ✅ " if c else "  ❌ ") + t)
	if c:
		_o += 1
	else:
		_f += 1


func q(n: int) -> void:
	for i in n:
		await physics_frame
	await process_frame


func _executar() -> void:
	var arquivo := "user://test_rastreador_macacos_no_jogo.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arquivo)
	var pe := ProgressaoDoPersonagem.carregar(arquivo)
	pe.corpo = "masculino"
	pe.salvar(arquivo)
	root.get_node("GameFlow").start_story()
	await q(300)
	var cena := current_scene
	var prog: ProgressaoDoPersonagem = cena.get("progressao")
	var hud: Node = cena.get("_hud")
	cena.call("ir_a_ilha", "ilha_dos_macacos")
	await q(400)
	prog.aceitar_missao("cesto_de_bananas")
	prog.aceitar_missao("os_quatro_totens")
	await q(10)
	var aceitas: Array[String] = []
	for id in Missoes.TABELA:
		if prog.estado_da_missao(id) in [Missoes.ACEITA, Missoes.PRONTA]:
			aceitas.append(id)
	print("ilha=%s, missões em andamento: %s" % [prog.ilha, aceitas])
	_ok("cenário: 3 missões em andamento nos Macacos (a principal + 2 de NPC)", prog.ilha == "ilha_dos_macacos" and aceitas.size() >= 3)
	var largura := float(root.get_visible_rect().size.x)
	var nomes: Array[String] = []
	for id in Missoes.TABELA:
		nomes.append(str(Missoes.dados(id)["nome"]))
	var linhas_de_missao := 0
	var direita := 0
	for c in hud.find_children("*", "Control", true, false):
		var ctl := c as Control
		if not ctl.is_visible_in_tree() or ctl.modulate.a < 0.05:
			continue
		var texto := str(ctl.get("text")) if "text" in ctl else ""
		if texto.is_empty():
			continue
		for linha in texto.split("\n"):
			var e_missao := nomes.any(func(n: String) -> bool: return linha.contains(n))
			if not e_missao:
				continue
			linhas_de_missao += 1
			var r := ctl.get_global_rect()
			var lado := "DIREITA" if r.get_center().x > largura * 0.5 else "esquerda"
			if lado == "DIREITA":
				direita += 1
			print("   [%s] %s (x %.0f–%.0f de %.0f): %s" % [lado, ctl.name, r.position.x, r.end.x, largura, linha])
	var icones := hud.find_child("Icones", true, false)
	var n_icones := icones.get_child_count() if icones != null else -1
	_ok("HUD real nos Macacos: UMA linha de missão visível (%d; %d na metade direita)" % [linhas_de_missao, direita], linhas_de_missao == 1)
	_ok("um ícone só (%d)" % n_icones, n_icones <= 1)
	# Marcadores desenhados (losangos; fora da tela ficam presos nas LATERAIS): só da missão mostrada.
	var marcador := hud.find_child("MarcadorDeMissao", true, false)
	marcador.set("_alvos", marcador.call("alvos"))
	var alvos: Array = marcador.get("_alvos")
	var mostrada := str((marcador.call("missoes_na_tela", prog) as Array)[0])
	var cozinheira: Node = null
	for n in get_nodes_in_group("npc"):
		if n is NpcDaIlha and (n as NpcDaIlha).tipo == "npc_macaco_cozinheira":
			cozinheira = n
	var de_outra := 0
	for a in alvos:
		var no: Node = a["no"]
		var da_mostrada: bool = no == cozinheira or str(no.get_meta("missao_marcada", no.get_meta(&"objetivo_missao", ""))) == mostrada or (no.is_in_group("objetivo_de_missao") and str(no.get_meta(_meta_missao(marcador), "")) == mostrada)
		if not da_mostrada:
			de_outra += 1
			print("   marcador de OUTRA missão: %s" % no.name)
	var proj: Array = marcador.call("projecoes")
	var dir_m := proj.filter(func(pp): return (pp["tela"] as Vector2).x > largura * 0.5 or (not pp["dentro"] and (pp["direcao"] as Vector2).x > 0.0)).size()
	print("   marcadores: %d alvos da missão \"%s\" (%d à direita / presos na lateral direita)" % [alvos.size(), mostrada, dir_m])
	_ok("marcadores na tela só da missão mostrada (%d de outra missão)" % de_outra, alvos.size() >= 1 and de_outra == 0)
	cena.call("ir_a_ilha", "ilha_inicial")
	await q(200)
	var rast := hud.find_child("RastreadorDeMissoes", true, false) as Label
	var n_fora := rast.text.split("\n", false).size() if rast != null else 0
	_ok("fora dos Macacos (%s) a lista volta inteira (%d linhas)" % [prog.ilha, n_fora], prog.ilha != "ilha_dos_macacos" and n_fora >= 2)
	print("RASTREADOR_MACACOS_JOGO %d conferem | %d divergem" % [_o, _f])
	quit(1 if _f > 0 else 0)


func _meta_missao(marcador: Node) -> StringName:
	var c: Variant = marcador.get_script().get_script_constant_map().get("META_MISSAO", "")
	return StringName(str(c))
