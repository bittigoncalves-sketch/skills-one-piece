extends SceneTree
## Animais quadrados da Dawn Island (03/12/2026): GLB com esqueleto e clipes, o `AnimadorDeAnimal` acha um clipe para cada intenção, fichas
## (feras do Colubo hostis; fazenda e vila mansas; gaivota voa) e as áreas no mapa da ilha.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_animais_dawn.gd
## Não cobre: o bicho andando no jogo de verdade e a leitura visual (captura/playtest).
## 04/12/2026: + espécies novas por zona e os dois chefes de evento (docs/DAWN_FAUNA_E_EVENTOS_PLANO.md).
const ESPECIES := ["urso", "tigre", "javali", "crocodilo", "vaca", "ovelha", "porco", "galinha", "cachorro", "gato", "gaivota",
	"caranguejo", "cabra", "coelho", "cervo", "lobo", "serpente", "sapo", "rato", "corvo", "javali_rei", "lobo_alfa"]
const HOSTIS := ["urso", "tigre", "javali", "crocodilo", "caranguejo", "lobo", "serpente", "javali_rei", "lobo_alfa"]
const VOADORES := ["gaivota", "corvo"]
## Chefes de evento: ficha `boss`, sem área no mapa (quem cria é o evento).
const CHEFES_DE_EVENTO := ["javali_rei", "lobo_alfa"]
const INTENCOES := ["parado", "andando", "correndo", "atacando", "dano", "morto"]
var falhas := 0


func ok(valor: bool, texto: String) -> void:
	print(("  ✅ " if valor else "  ❌ ") + texto)
	if not valor:
		falhas += 1


func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var bib := BibliotecaDeModelos.padrao()
	for esp: String in ESPECIES:
		var id := "dawn_animal_" + esp
		var ficha := bib.ficha_de_animal(id)
		ok(bib.tem(id) and not ficha.is_empty(), "%s na loja com ficha de animal" % id)
		var hostil := str(ficha.get("comportamento")) in ["predador", "territorial"]
		ok(hostil == (esp in HOSTIS), "%s: %s (%s)" % [esp, "hostil" if hostil else "manso", ficha.get("comportamento")])
		var cena := BibliotecaDeModelos.carregar_glb("res://mapas/modelos/%s.glb" % id)
		if cena == null:
			ok(false, "%s carrega" % id)
			continue
		root.add_child(cena)
		var esqueleto := cena.find_children("*", "Skeleton3D", true, false)
		var ap := cena.find_children("*", "AnimationPlayer", true, false)
		ok(not esqueleto.is_empty() and not ap.is_empty(), "%s tem esqueleto e AnimationPlayer" % esp)
		var anim := AnimadorDeAnimal.new()
		var caixa: AABB = BibliotecaDeModelos.medir(cena)["aabb"]
		anim.montar(cena, str(ficha.get("corpo", "quadrupede")), caixa.size.y, caixa.size.z)
		var clipes: Dictionary = anim.get("_clipes")
		var pedidas := INTENCOES + (["voando", "planando"] if esp in VOADORES else [])
		var faltam := pedidas.filter(func(i: String) -> bool: return not clipes.has(i))
		ok(faltam.is_empty(), "%s: o animador acha clipe para %s%s" % [esp, ", ".join(pedidas), ("" if faltam.is_empty() else "  FALTAM %s" % str(faltam))])
		if esp in HOSTIS:
			ok(float(ficha.get("dano", 0)) > 0.0 and float(ficha.get("golpe_em", 0)) > 0.0, "%s morde: dano %s no quadro do golpe (%.2f s)" % [esp, ficha.get("dano"), float(ficha.get("golpe_em", 0))])
		cena.queue_free()
	for esp: String in VOADORES:
		ok(FichaDeAnimal.voa(bib.ficha_de_animal("dawn_animal_" + esp)), "%s voa" % esp)
	for esp: String in CHEFES_DE_EVENTO:
		ok(bool(bib.ficha_de_animal("dawn_animal_" + esp).get("boss", false)), "%s é chefe (não nasce pelas áreas)" % esp)
	# áreas no mapa da ilha
	var mapa: Dictionary = MapaArquivo.carregar("res://mapas/historia/baseplate.json")["mapa"]
	var por_especie := {}
	for p: Dictionary in mapa["pecas"]:
		if p.get("tipo") == "area_animais" and String(p["id"]).begins_with("dw_animais_"):
			por_especie[str(p["especie"])] = int(por_especie.get(str(p["especie"]), 0)) + int(p["quantidade"])
	for esp: String in ESPECIES:
		var tem := por_especie.has("dawn_animal_" + esp)
		if esp in CHEFES_DE_EVENTO:
			ok(not tem, "%s NÃO tem área (só o evento o cria)" % esp)
		else:
			ok(tem, "%s tem área na Dawn Island (%d)" % [esp, int(por_especie.get("dawn_animal_" + esp, 0))])
	print("test_animais_dawn: %d falhas" % falhas)
	quit(falhas)
