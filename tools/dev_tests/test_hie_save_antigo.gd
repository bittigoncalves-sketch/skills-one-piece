extends SceneTree
## Save com a Hie ANTIGA (ids que saíram em 27/11/2026) vira a Hie nova: fruta, comprada, pomar, inventário e comer.
##   godot --headless --path . --script tools/dev_tests/test_hie_save_antigo.gd
var total := 0
var falhas := 0
func _init() -> void:
	rodar.call_deferred()
func ok(v: bool, t: String) -> void:
	total += 1
	if not v: falhas += 1
	print(("PASS " if v else "FALHA ") + t)
func rodar() -> void:
	var Ser = load("res://src/historia/serializacao_do_progresso.gd")
	var base := ProgressaoDoPersonagem.new()
	var d: Dictionary = base.para_dict()
	d["fruta"] = "hie_hie_mine_piece"
	d["frutas_compradas"] = {"hie_hie_no_mi_mine_piece": 2}
	d["frutas_do_pomar"] = {"hie_hie_mine_piece": 1}
	var p = Ser.de_dict(d)
	ok(p.fruta == "hie_hie", "fruta equipada do save antigo vira hie_hie (%s)" % p.fruta)
	ok(not p.frutas_compradas.has("hie_hie_no_mi_mine_piece") and not p.frutas_do_pomar.has("hie_hie_mine_piece"), "ids antigos não ficam nas listas")
	# inventário com o item antigo
	var inv := InventarioMinecraft.new()
	inv.inserir(InventarioMinecraft.nova(ItensDeFruta.tag_akuma("hie_hie_mine_piece"), 1))
	d["inventario"] = inv.para_dict()
	d["fruta"] = ""
	var q = Ser.de_dict(d)
	ok(q.inventario.contar(ItensDeFruta.tag_akuma("hie_hie_mine_piece")) == 0, "o item antigo saiu do inventário")
	ok(q.inventario.contar(ItensDeFruta.tag_akuma("hie_hie")) >= 1, "e virou a fruta nova (%d)" % q.inventario.contar(ItensDeFruta.tag_akuma("hie_hie")))
	var r := ProgressaoDoPersonagem.new()
	ok(r.comer_fruta("hie_hie_mine_piece") and r.fruta == "hie_hie", "comer a antiga equipa a nova")
	print("test_hie_save_antigo: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)
