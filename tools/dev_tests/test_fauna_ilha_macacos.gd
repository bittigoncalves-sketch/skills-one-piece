extends SceneTree
## FAUNA DA 2ª ILHA (04/12/2026, docs/FAUNA_ILHAS_1_E_2_PLANO.md fase H2): as áreas novas do gerador estão no mapa vivo, longe da vila,
## com a força do plano; os 4 bandos de macacos e o Gorila-rei continuam.
##   godot --headless --path . --script tools/dev_tests/test_fauna_ilha_macacos.gd
const Gerador := preload("res://tools/mapa_ilha/gerar_ilha_dos_macacos.gd")
const Layout := preload("res://tools/mapa_ilha/layout_macacos.gd")
var falhas := 0


func _init() -> void:
	rodar.call_deferred()


func ok(cond: bool, texto: String) -> void:
	print(("  ✅ " if cond else "  ❌ ") + texto)
	if not cond:
		falhas += 1


func rodar() -> void:
	var lido := MapaArquivo.carregar("res://mapas/historia/baseplate.json")
	ok(lido["ok"], "o mapa abre")
	var areas := {}
	for p: Dictionary in lido["mapa"]["pecas"]:
		if p["tipo"] == "area_animais" and String(p["id"]).begins_with("macacos_animais_"):
			areas[String(p["id"]).trim_prefix("macacos_animais_")] = p
	var bib := BibliotecaDeModelos.padrao()
	for b: Dictionary in Gerador.BANDOS:
		var a: Dictionary = areas.get(b["id"], {})
		ok(not a.is_empty(), "área %s do gerador está no mapa vivo" % b["id"])
		if a.is_empty():
			continue
		ok(a["especie"] == str(b.get("especie", Gerador.ESPECIE)) and int(a["quantidade"]) == int(b["quantidade"]),
			"%s: %s ×%d" % [b["id"], a["especie"], a["quantidade"]])
		ok(is_equal_approx(float(a.get("forca", 1.0)), float(b.get("forca", 1.0))), "%s: força %.2f" % [b["id"], float(a.get("forca", 1.0))])
		ok(not bib.ficha_de_animal(str(a["especie"])).is_empty(), "%s: espécie com ficha na loja" % b["id"])
		var c := Vector2(a["posicao"].x, a["posicao"].z) - Gerador.CENTRO
		if b.has("especie"):
			ok(c.distance_to(Layout.VILA) > Layout.VILA_RAIO_LIVRE, "%s longe da vila (%.0f m)" % [b["id"], c.distance_to(Layout.VILA)])
	ok(areas.size() == Gerador.BANDOS.size(), "%d áreas de animais na ilha (gerador: %d)" % [areas.size(), Gerador.BANDOS.size()])
	print("test_fauna_ilha_macacos: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
