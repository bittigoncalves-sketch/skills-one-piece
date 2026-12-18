extends SceneTree
## Navegação com tripulação (17/12/2026): ao zarpar o aliado carrega as caixas, abre as velas, repara e serve; o vento muda a velocidade.
var falhas := 0

func ok(c: bool, m: String) -> void:
	print(("  ✅ " if c else "  ❌ ") + m)
	if not c: falhas += 1

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n: await physics_frame

func rodar() -> void:
	var v := Vector3(0, 0, -1)
	ok(VentoDoMar.fator(v, v, 1.0, 1.0) > 1.39 and VentoDoMar.fator(v, -v, 1.0, 1.0) < 0.71, "de popa +40 %, de proa −30 %")
	ok(is_equal_approx(VentoDoMar.fator(v, v, 1.0, 0.0), 0.4), "velas recolhidas: 40 %, nunca parado")
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_faina.json")
	DirAccess.remove_absolute("user://test_faina.json")
	root.get_node("GameFlow").start_story()
	await quadros(120)
	var j: CharacterBody3D = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	var nav = current_scene.get("_navegacao")
	var hud = current_scene.get("_hud")
	var prog = current_scene.get("progressao")
	var bib := MapaMontador.biblioteca_em_uso()
	var barco = load("res://src/historia/navios/barco.gd").new()
	barco.configurar(bib, "small_ship", bib.tamanho_padrao("small_ship"))
	barco.position = Vector3(300, AguaDoMundo.superficie_em(300, 0) + 0.6, 0)
	current_scene.add_child(barco)
	nav.barcos.append(barco)
	prog.recrutados = {"nami": true}
	var clima: VentoDoMar = get_first_node_in_group(VentoDoMar.GRUPO)
	ok(clima != null, "o modo história tem vento e chuva")
	clima.automatico = false
	clima.chuva = 1.0
	clima.forca = 0.8
	var P: GDScript = load("res://src/historia/tripulantes/provisoes.gd")
	P.guardar(prog, "pao", 3)
	P.guardar(prog, "agua_potavel", 2)
	prog.madeira = 4
	P.estado(prog).fome = 50.0
	P.estado(prog).sede = 50.0
	barco.health = barco.max_health * 0.5
	await quadros(30)
	j.global_position = barco.leme.global_position + Vector3.UP * 0.9
	await quadros(20)
	nav.interagir()
	var jan = hud.janela_da_tripulacao()
	jan.responder_sim()
	jan.colocar(0, "humano_nami")
	jan.zarpar()
	await quadros(5)
	var faina = nav.faina
	ok(faina != null and barco.velas < 0.1, "zarpa de velas recolhidas com a faina armada")
	var vida: float = barco.health
	var avisos := []
	nav.aviso.connect(func(t): avisos.append(t))
	await quadros(60 * 75)
	ok(barco.velas > 0.99, "a tripulante abriu as velas (%.2f)" % barco.velas)
	ok(faina._arrumadas == 3, "as três caixas foram carregadas e arrumadas (%d)" % faina._arrumadas)
	ok(barco.health > vida and prog.madeira < 4, "casco reparado com madeira (%.0f → %.0f, madeira %d)" % [vida, barco.health, prog.madeira])
	ok(P.estado(prog).fome > 50.0 and P.estado(prog).sede > 50.0 and faina.estoque("comida") < 3, "serviu comida e água")
	ok(avisos.any(func(t): return str(t).begins_with("Vigia:")), "o vigia informa o vento: %s" % str(avisos.filter(func(t): return str(t).begins_with("Vigia:")).slice(0, 1)))
	ok("Velas" in faina._tela.text and "Comida" in faina._tela.text, "painel na tela")
	faina.ordenar_velas(false)
	await quadros(60 * 12)
	ok(barco.velas < 0.01, "ordem de recolher cumprida (%.2f)" % barco.velas)
	nav.dispensar_tripulacao()
	await quadros(3)
	ok(barco.velas == 1.0 and barco.find_children("Caixa_*", "", true, false).is_empty(), "ao dispensar, o navio volta ao normal")
	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)
