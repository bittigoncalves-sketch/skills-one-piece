extends SceneTree
## Construções próprias da Vila Foosha (Dawn Island, 03/12/2026): cada GLB `dawn_*` está na loja, tem colisão própria e peças
## interativas que `CasasInterativas` reconhece; o moinho tem a `Helice`, que gira; o mapa da ilha usa os modelos próprios.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_construcoes_dawn.gd
const ESPERADO := {  # id → mínimo de peças interativas (portas + janelas + assentos + objetos + hélice)
	"dawn_moinho": 3, "dawn_partys_bar": 10, "dawn_casa_prefeito": 6, "dawn_banca_gyoru": 0,
	"dawn_casa_dadan": 8, "dawn_casa_arvore": 3}
var falhas := 0


func ok(valor: bool, texto: String) -> void:
	print(("  ✅ " if valor else "  ❌ ") + texto)
	if not valor:
		falhas += 1


func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var bib := BibliotecaDeModelos.padrao()
	var casas := CasasInterativas.new()
	root.add_child(casas)
	for id: String in ESPERADO:
		ok(bib.tem(id), "%s está na loja" % id)
		var cena := BibliotecaDeModelos.carregar_glb("res://mapas/modelos/%s.glb" % id)
		ok(cena != null, "%s carrega" % id)
		if cena == null:
			continue
		root.add_child(cena)
		var medida := BibliotecaDeModelos.medir(cena)
		ok((medida["faces_colisao"] as PackedVector3Array).size() > 0, "%s tem colisão própria (%d tri)" % [id, (medida["faces_colisao"] as PackedVector3Array).size() / 3])
		var n := casas.registrar_modelo(cena)
		ok(n >= int(ESPERADO[id]), "%s: %d peças interativas (mín. %d)" % [id, n, ESPERADO[id]])
	ok(casas.helices.size() == 1, "uma hélice registrada (moinho): %d" % casas.helices.size())
	if casas.helices.size() == 1:
		var h := casas.helices[0]
		var antes := h.basis
		casas._process(1.0)
		ok(not h.basis.is_equal_approx(antes), "a hélice gira em _process")
		var eixo := (h.basis * antes.inverse()).get_rotation_quaternion().get_axis()
		ok(absf(absf(eixo.z) - 1.0) < 0.01, "gira em torno do eixo Z (frente do moinho): eixo %s" % str(eixo))
		ok(bib.tamanho_padrao("dawn_moinho").x < 14.0, "a loja mede o moinho sem a caixa inflada das pás: %.1f m" % bib.tamanho_padrao("dawn_moinho").x)
	# o mapa usa os modelos próprios na praça e no cais
	var mapa := MapaArquivo.carregar("res://mapas/historia/baseplate.json")
	var usados := {}
	for p: Dictionary in mapa["mapa"]["pecas"]:
		if String(p["id"]).begins_with("dw_construcao_") and str(p["modelo"]).begins_with("dawn_"):
			usados[str(p["modelo"])] = true
	for id: String in ESPERADO:
		ok(usados.has(id), "%s está no mapa da Dawn Island" % id)
	print("test_construcoes_dawn: %d falhas" % falhas)
	quit(falhas)
