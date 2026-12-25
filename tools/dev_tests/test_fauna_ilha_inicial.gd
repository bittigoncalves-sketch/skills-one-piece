extends SceneTree
## FAUNA DA 1ª ILHA refeita (04/12/2026, docs/FAUNA_ILHAS_1_E_2_PLANO.md fase H1): "forca" da área (formato do mapa + ficha) e a fonte
## aplicada ao mapa real (espécies voxel da Dawn na Ilha Inicial, domésticos fora).
##   godot --headless --path . --script tools/dev_tests/test_fauna_ilha_inicial.gd
var falhas := 0


func _init() -> void:
	rodar.call_deferred()


func ok(cond: bool, texto: String) -> void:
	print(("  ✅ " if cond else "  ❌ ") + texto)
	if not cond:
		falhas += 1


func rodar() -> void:
	var bib := BibliotecaDeModelos.padrao()
	# Ficha com força
	var urso := bib.ficha_de_animal("dawn_animal_urso")
	var fraco := PopulacaoDeAnimais.ficha_com_forca(urso, 0.6)
	ok(is_equal_approx(float(fraco["vida"]), float(urso["vida"]) * 0.6) and is_equal_approx(float(fraco["dano"]), float(urso["dano"]) * 0.6),
		"força 0,6: vida %.0f → %.0f, dano %.1f → %.1f" % [urso["vida"], fraco["vida"], urso["dano"], fraco["dano"]])
	ok(float(urso["vida"]) == float(bib.ficha_de_animal("dawn_animal_urso")["vida"]), "a ficha da loja não é alterada (cópia)")
	ok(PopulacaoDeAnimais.ficha_com_forca(urso, 1.0) == urso, "força 1 devolve a própria ficha")
	# Formato do mapa: ida e volta
	var lido := MapaArquivo.carregar("res://mapas/historia/baseplate.json")
	ok(lido["ok"], "o mapa com \"forca\" abre sem erro")
	var pecas: Array = lido["mapa"]["pecas"]
	var area_urso: Dictionary = pecas.filter(func(p: Dictionary) -> bool: return p["id"] == "animais_floresta_urso").front()
	ok(is_equal_approx(float(area_urso.get("forca", 1.0)), 0.6), "área do urso lida com força 0,6")
	var sem := pecas.filter(func(p: Dictionary) -> bool: return p["id"] == "animais_floresta_coelho").front() as Dictionary
	ok(not sem.has("forca"), "área sem força ajustada não ganha o campo (mapa antigo intacto)")
	# Espécies da ilha
	var esp := {}
	for p: Dictionary in pecas:
		if p["tipo"] == "area_animais" and String(p["id"]).begins_with("animais_"):
			esp[p["especie"]] = true
	for e in ["dawn_animal_coelho", "dawn_animal_cervo", "dawn_animal_urso", "dawn_animal_sapo", "dawn_animal_caranguejo",
			"dawn_animal_javali", "dawn_animal_corvo", "dawn_animal_lobo", "dawn_animal_rato", "dawn_animal_gaivota"]:
		ok(esp.has(e), "a Ilha Inicial tem %s" % e)
	ok(not esp.has("dawn_animal_serpente"), "sem cobras na Ilha Inicial (18/12/2026, pedido do dono; as do Colubo seguem na Dawn)")
	for e in ["rabbit", "deer", "bear", "frog", "caranguejo_grande", "pelican_-_animated_low_poly", "bufalo", "bizon", "deer-blt2gjhppt", "fox",
			"lizard", "monkey_-_animated_low_poly", "eagle_-_animated_low_poly", "gorilla_-_animated_low_poly", "harpia_-_animated_low_poly"]:
		ok(not esp.has(e), "o low poly %s saiu (trocado pelo voxel)" % e)
	ok(esp.keys().all(func(e: String) -> bool: return e.begins_with("dawn_animal_") or e.begins_with("fauna_")), "toda a fauna da ilha é voxel")
	for e in ["fauna_gorila_montanhas", "fauna_harpia"]:
		ok(bool(bib.ficha_de_animal(e).get("boss", false)), "%s continua chefe" % e)
	ok(not esp.keys().any(func(e: String) -> bool: return FaunaRemovida.removida(e)), "nenhum doméstico (decisão de 27/11)")
	print("test_fauna_ilha_inicial: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
