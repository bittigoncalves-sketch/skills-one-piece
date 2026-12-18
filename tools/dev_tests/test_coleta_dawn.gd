extends SceneTree
## COLETÁVEIS DA DAWN (04/12/2026, docs/DAWN_VEGETACAO_PLANO.md fase V1): regras puras + colheita no MAPA REAL (o relevo da Dawn).
##   godot --headless --path . --script tools/dev_tests/test_coleta_dawn.gd
const R := preload("res://src/historia/dawn/coleta/regras_da_coleta.gd")
const Provisoes := preload("res://src/historia/tripulantes/provisoes.gd")
var falhas := 0


func _init() -> void:
	rodar.call_deferred()


func ok(cond: bool, texto: String) -> void:
	print(("  ✅ " if cond else "  ❌ ") + texto)
	if not cond:
		falhas += 1


func quadros(n: int) -> void:
	for i in n:
		await physics_frame


func rodar() -> void:
	print("-- A. regras puras --")
	regras_puras()
	print("-- B. no mapa real --")
	await no_mapa()
	print("test_coleta_dawn: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)


func regras_puras() -> void:
	var a := R.pontos()
	var b := R.pontos()
	var soma := 0
	for id in R.PLANTAS:
		soma += R.total(id)
		ok(Provisoes.ITENS.has(R.PLANTAS[id]["item"]), "%s dá um item que existe nas Provisões (%s)" % [id, R.PLANTAS[id]["item"]])
	ok(a.size() == soma and soma >= 60, "%d plantas espalhadas pelas zonas" % soma)
	ok(a == b, "sorteio estável (mesmos lugares em toda sessão)")
	ok(a.all(func(p: Dictionary) -> bool: return absf(p["local"].x) < 236.0 and absf(p["local"].y) < 236.0), "todas dentro da placa da ilha")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	ok(R.modelo("trevo_4") == "dawn_planta_moita_trevo" and R.modelo("amoreira") == "dawn_planta_amoreira", "modelo de cada planta na loja")
	ok(R.colher("cogumelo_lume", false, rng).has("erro"), "cogumelo-lume não se colhe de dia")
	var r := R.colher("cogumelo_lume", true, rng)
	ok(r.get("item", "") == "cogumelo_lume", "à noite colhe o cogumelo-lume")
	var qtds := {}
	for i in 60:
		qtds[int(R.colher("amoreira", false, rng)["qtd"])] = true
	ok(qtds.keys().all(func(q: int) -> bool: return q >= 2 and q <= 3) and qtds.size() == 2, "amoreira dá 2–3 amoras (%s)" % str(qtds.keys()))
	ok(not R.visivel("cogumelo_lume", false) and R.visivel("cogumelo_lume", true) and R.visivel("amoreira", false), "lume só aparece à noite")
	# Provisões: comer, curar, vender.
	var prog := ProgressaoDoPersonagem.new()
	var est := Provisoes.estado(prog)
	est.fome = 100.0
	Provisoes.guardar(prog, "amora", 3)
	Provisoes.guardar(prog, "concha", 2)
	ok(Provisoes.consumir(prog, "amora"), "amora se come")
	ok(not Provisoes.consumir(prog, "concha"), "concha (material) não se come")
	ok(is_equal_approx(Provisoes.cura_de("mel"), 0.10) and Provisoes.cura_de("amora") == 0.0, "mel cura 10 %, amora não cura")
	var ouro := prog.ouro
	ok(Provisoes.vender(prog, "concha", 5) == 2 and prog.ouro == ouro + 2, "vender 5 conchas com 2 no estoque: vende 2 por 1 moeda cada")
	ok(Provisoes.vender(prog, "pao", 1) == 0, "pão (sem campo venda) não se vende no mercado")
	ok(Provisoes.proxima_comida(prog) == "amora", "a amora é a comida mais fraca da barra (come primeiro)")


func no_mapa() -> void:
	var modo: GDScript = load("res://src/historia/ModoHistoria.gd")
	modo.progresso_forcado = "user://test_coleta_dawn.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(modo.progresso_forcado))
	root.get_node("GameFlow").start_story()
	await quadros(240)
	var j: Node3D = current_scene.jogador_local()
	var col: ColetaDaDawn = current_scene.get("coleta_da_dawn")
	var prog: ProgressaoDoPersonagem = current_scene.get("progressao")
	if j == null or col == null:
		ok(false, "Modo História oferece jogador e ColetaDaDawn")
		return
	ok(not col.espalhadas, "fora da Dawn as plantas ainda não existem")
	col.noite_forcada = 0
	j.global_position = Vector3(col.centro.x, 40.0, col.centro.y - 60.0)
	for i in 1500:
		await physics_frame
		if col.espalhadas:
			break
	ok(col.espalhadas, "ao chegar na Dawn as plantas são espalhadas")
	var soma := 0
	for id in R.PLANTAS:
		soma += R.total(id)
	ok(col.plantas.size() >= int(soma * 0.9), "%d de %d plantas acharam chão" % [col.plantas.size(), soma])
	var baixas := col.plantas.filter(func(p: Dictionary) -> bool: return (p["no"] as Node3D).global_position.y < 0.0)
	ok(baixas.is_empty(), "nenhuma planta abaixo do nível do mar (%d)" % baixas.size())
	# Colher uma amora: o jogador ao lado da amoreira.
	var amoreira: Dictionary = col.plantas.filter(func(p: Dictionary) -> bool: return p["id"] == "amoreira")[0]
	var no: Node3D = amoreira["no"]
	j.global_position = no.global_position + Vector3(1.2, 0.2, 0)
	if j is CharacterBody3D:
		(j as CharacterBody3D).velocity = Vector3.ZERO
	await quadros(2)
	j.global_position = no.global_position + Vector3(1.2, 0.2, 0)
	ok(col.dica() == "E: colher Amoreira", "dica ao lado da amoreira (%s)" % col.dica())
	var antes := int(Provisoes.estado(prog).estoque.get("amora", 0))
	ok(col.interagir(), "E colhe")
	var depois := int(Provisoes.estado(prog).estoque.get("amora", 0))
	ok(depois - antes >= 2 and depois - antes <= 3, "amoras no estoque: %d → %d" % [antes, depois])
	ok(no.find_child("Coletavel", true, false) != null, "a amoreira é o modelo voxel do Codex (tem a parte \"Coletavel\")")
	ok(no.visible and not ColetaDaDawn._parte_colhida(no).visible and float(amoreira["pronta_em"]) > col.tempo,
		"colhida: só as amoras somem (o arbusto fica) e esperam rebrotar")
	ok(col.mais_perto().is_empty() or col.mais_perto()["no"] != no, "colhida não se colhe de novo")
	col.tempo = float(amoreira["pronta_em"]) + 0.1
	await quadros(2)
	ok(ColetaDaDawn._parte_colhida(no).visible and float(amoreira["pronta_em"]) == 0.0, "as amoras rebrotam no tempo da ficha")
	# Fogueira de cozinhar: posta no relevo; perto dela o E abre as receitas na janela de loja.
	ok(col.fogueiras.size() >= 2, "%d fogueiras de cozinhar no relevo" % col.fogueiras.size())
	if not col.fogueiras.is_empty():
		var f: FogueiraDaDawn = col.fogueiras[0]
		j.global_position = f.global_position + Vector3(1.5, 0.3, 0)
		await quadros(2)
		j.global_position = f.global_position + Vector3(1.5, 0.3, 0)
		ok(col.dica() == "E: cozinhar na fogueira", "dica perto da fogueira (%s)" % col.dica())
		ok(col.interagir(), "E perto da fogueira abre a janela")
		var janela = current_scene.get("_hud").get("_loja") if current_scene.get("_hud") != null else null
		ok(janela != null and janela.get("npc") == f, "a janela de loja abriu com a fogueira")
		if janela != null:
			janela.fechar()
	# Cogumelo-lume: escondido de dia, aparece à noite.
	var lume: Array = col.plantas.filter(func(p: Dictionary) -> bool: return p["id"] == "cogumelo_lume")
	ok(not lume.is_empty() and lume.all(func(p: Dictionary) -> bool: return not (p["no"] as Node3D).visible), "de dia o cogumelo-lume não aparece")
	col.noite_forcada = 1
	await quadros(2)
	ok(lume.all(func(p: Dictionary) -> bool: return (p["no"] as Node3D).visible), "à noite os %d cogumelos-lume acendem" % lume.size())
	modo.progresso_forcado = ""
