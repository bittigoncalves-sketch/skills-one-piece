extends SceneTree
## Chefes que eram CAIXA BRANCA e ganharam corpo próprio (docs/MODELOS_DE_CHEFES.md): nasce com o corpo, altura, pés no chão, clipes, gesto de
## cada golpe, juntas, piscada no corpo inteiro e arma das costas para a mão. Chefe novo = uma linha em CHEFES.
##   tools/dev_tests/testar.sh test_modelos_de_chefes

const GolpesDeChefe := preload("res://src/historia/east_blue/golpes_de_chefe.gd")
const ArmaGuardada := preload("res://src/historia/east_blue/arma_guardada.gd")
const Marinheiro := "mp_marine"
const GIGANTE := 11.0 / 2.05      # Dorry e Brogy: a ficha manda 11 m
const MACACO := 1.5 / 2.05        # a ficha manda 1,5 m
## [modelo que o arco pede, nome com que nasce, corpo novo, porte, chave dos golpes, golpes com a arma guardada na mão, corpo pedido pelo arco (fora de SUBSTITUTOS)]
## Chave "" = sem golpes próprios: em vez de golpes, a sexta coluna traz os CLIPES em que a arma guardada vai para a mão.
const CHEFES := [
	["mp_smoker", "Smoker, o Caçador Branco", "pi_smoker_ref", 1.2, "smoker", ["Jutte de Kairōseki"]],
	["mp_crocodile", "Crocodile", "pi_crocodile_ref", 1.195, "crocodile", []],
	["mp_mr_1", "Mr. 1", "pi_mr_1_ref", 1.1, "mr_1", [], true],
	["mp_bon_clay", "Mr. 2 Bon Clay", "pi_bon_clay_ref", 1.12, "bon_clay", []],
	["mp_bellamy_grand_line", "Bellamy, o Hiena", "pi_bellamy_ref", 1.13, "bellamy", []],
	["mp_mr_5", "Mr. 5", "pi_mr_5_ref", 1.0, "mr_5", []],
	["mp_mr_9", "Mr. 9", "pi_mr_9_ref", 1.0, "mr_9", []],
	["mp_mr_1", "Mr. 3", "pi_mr_3_ref", 1.12, "mr_3", [], true],
	["mp_mr_1", "Wapol", "pi_wapol_ref", 1.1, "wapol", [], true],
	["mp_dorry", "Dorry", "pi_dorry_ref", GIGANTE, "dorry", []],
	["mp_brogy", "Brogy", "pi_brogy_ref", GIGANTE, "brogy", []],
	["mp_macaco_humanoide", "Macaco saqueador", "pi_macaco_saqueador_ref", MACACO, "", []],
	["mp_mihawk", "Mihawk", "pi_mihawk_ref", 1.16, "mihawk", ["Kokutō Issen", "Kokutō Arahoshi", "Kokutō Kogetsu"]],
	["mp_mihawk_cross_guild", "Mihawk", "pi_mihawk_ref", 1.16, "mihawk", ["Kokutō Issen", "Kokutō Arahoshi", "Kokutō Kogetsu"]],
	["mp_trafalgar_d_water_law_grand_line", "Law", "pi_trafalgar_law_ref", 1.07, "trafalgar_d_water_law_grand_line", ["Room: Amputate", "Shambles", "Injection Shot"]],
	["mp_trafalgar_d_water_law_seven_warlordsofthe_sea", "Law", "pi_trafalgar_law_ref", 1.07, "trafalgar_d_water_law_grand_line", ["Room: Amputate", "Shambles", "Injection Shot"]],
	["mp_trafalgar_d_water_law_wano_country", "Law", "pi_trafalgar_law_ref", 1.07, "trafalgar_d_water_law_grand_line", ["Room: Amputate", "Shambles", "Injection Shot"]],
	["mp_ace_1", "Ace", "pi_ace_ref", 1.06, "ace_1", []],
	["mp_franky", "Franky", "pi_franky_ref", 1.22, "bando_de_water7", []],
	["mp_brook", "Brook", "pi_brook_ref", 2.66 / 2.05, "brook", ["Gavotte Bond Avant", "Hanauta Sanchō: Yahazu Giri", "Aubade Coup Droit"]],
	["mp_luffy_east_blue", "Luffy", "pi_luffy_east_blue_ref", 1.0, "", []],
	["mp_yosaku", "Yosaku", "pi_yosaku_ref", 1.04, "", ["sword_overhead", "sword_to_right"]],
	["mp_jonny", "Johnny", "pi_johnny_ref", 1.04, "", ["sword_overhead", "sword_to_right"]],
	["mp_fullbody", "Fullbody", "pi_fullbody_ref", 1.03, "fullbody", []],
	["mp_girl_icecream", "Menina do sorvete", "pi_girl_icecream_ref", 1.2 / 2.05, "", []],
	["mp_macaco_humanoide", "Macaco saqueador", "pi_macaco_saqueador_b_ref", MACACO, "", [], true],
	["mp_macaco_humanoide", "Macaco saqueador", "pi_macaco_saqueador_c_ref", MACACO, "", [], true],
	["mp_shanks", "Shanks", "pi_shanks_ref", 1.06, "shanks", ["Kamusari", "Corte do Gryphon", "Investida do Ruivo"]],
	["mp_benn_beckman", "Benn Beckman", "pi_benn_beckman_ref", 1.1, "benn_beckman", ["Bala de Haki", "Coronhada"]],
	["mp_lucky_roux", "Lucky Roux", "pi_lucky_roux_ref", 1.1707, "lucky_roux", []],
	["mp_yasopp", "Yasopp", "pi_yasopp_ref", 1.0, "yasopp", ["Tiro Infalível", "Bala Explosiva"]],
	["mp_sabo", "Sabo", "pi_sabo_crianca_ref", 0.71, "", [], true],      # aos 10 anos, só na cena da Dawn; `mp_sabo` é a ficha do adulto
	["mp_lime_juice", "Lime Juice", "pi_lime_juice_ref", 1.06, "lime_juice", ["Bastão Elétrico", "Raio do Alto"]],
	["mp_hongo", "Hongo", "pi_hongo_ref", 1.02, "hongo", ["Sabre do Médico", "Incisão"]],
	["mp_gab", "Gab", "pi_gab_ref", 1.2, "gab", []],
	["mp_bonk_punch", "Bonk Punch", "pi_bonk_punch_ref", 1.22, "bonk_punch", []],
	["mp_monster_1", "Monster", "pi_monster_ref", 1.6 / 2.05, "monster_1", []],
	["mp_building_snake", "Building Snake", "pi_building_snake_ref", 1.09, "building_snake", ["Malabarismo de Duas Espadas"]],
	["mp_foxy", "Foxy", "pi_foxy_ref", 1.0, "foxy", []],
	["mp_perona", "Perona", "pi_perona_ref", 1.04, "perona", []],
	["mp_jinbe", "Jinbe", "pi_jinbe_ref", 2.2 / 2.05, "jinbe", []],
	["mp_ms_goldenweek", "Miss Goldenweek", "pi_ms_goldenweek_ref", 0.8, "ms_goldenweek", []],
	["mp_ms_valentine", "Miss Valentine", "pi_ms_valentine_ref", 1.0, "ms_valentine", ["Ichiman Kilo Press"]],
	["mp_mr_13", "Mr. 13", "pi_mr_13_ref", 1.4 / 2.05, "mr_13", []],
	["mp_killer", "Killer", "pi_killer_ref", 1.12, "killer", []],
	["mp_urouge_san", "Urouge", "pi_urouge_san_ref", 4.0 / 2.05, "urouge_san", ["Queda do Pilar", "Giro do Monge"]],
	["mp_kalgara", "Kalgara", "pi_kalgara_ref", 1.2, "kalgara", ["Lança de Shandora", "Varrida do Guerreiro"]],
	["mp_mont_blanc_noland", "Noland", "pi_mont_blanc_noland_ref", 1.2, "mont_blanc_noland", ["Corte da Serpente", "Avanço do Explorador"]],
	["mp_sentomaru", "Sentomaru", "pi_sentomaru_ref", 2.3 / 2.05, "sentomaru", ["Queda do Machado", "Ceifa do Machado"]],
	["mp_vergo", "Vergo", "pi_vergo_ref", 1.2, "vergo", ["Oni Take", "Soru"]],
	["mp_pacifista", "Pacifista", "pi_pacifista_ref", 6.9 / 2.05, "pacifista", []],
	["mp_kumacy", "Kumacy", "pi_kumacy_ref", 3.0 / 2.05, "kumacy", []],
	["mp_charlos", "Charlos", "pi_charlos_ref", 1.0, "charlos", []],
	["mp_aokiji", "Aokiji", "pi_aokiji_ref", 1.25, "aokiji", []],
	["mp_kuzan", "Kuzan", "pi_kuzan_ref", 1.25, "kuzan", []],
	["mp_boa_hancock", "Boa Hancock", "pi_boa_hancock_ref", 1.08, "boa_hancock", []],
	["mp_monkey_d_garp", "Garp", "pi_monkey_d_garp_ref", 1.25, "base_de_marineford", []],
	["mp_coby_2", "Coby", "pi_coby_2_ref", 1.03, "coby_2", []],
	["mp_sabo", "Sabo", "pi_sabo_ref", 1.1, "sabo", ["Cano de Ferro"]],
	["mp_sabo_flame_emperor", "Sabo", "pi_sabo_ref", 1.1, "sabo_flame_emperor", []],
	["mp_yamato", "Yamato", "pi_yamato_ref", 1.22, "yamato", ["Raimei Hakke", "Himorogiri", "Narikabura"]],
	["mp_tashigi_2_years", "Tashigi", "pi_tashigi_2_years_ref", 1.0, "tashigi_2_years", ["Kirishigure", "Soru", "Corte da Shigure"]],
	["mp_charlotte_linlin_wano_country", "Big Mom", "pi_charlotte_linlin_wano_country_ref", 6.9 / 2.05, "charlotte_linlin_wano_country", []],
	["mp_chinjao", "Chinjao", "pi_chinjao_ref", 4.0 / 2.05, "chinjao", []],
	["mp_elizabello_ii", "Elizabello II", "pi_elizabello_ii_ref", 3.5 / 2.05, "elizabello_ii", []],
	["mp_gunko", "Gunko", "pi_gunko_ref", 1.0, "gunko", []],
	["mp_kyros", "Kyros", "pi_kyros_ref", 2.7 / 2.05, "kyros", ["Trueno Bastard", "Corte do Gladiador", "Salto do Coliseu"]],
	["mp_queen", "Queen", "pi_queen_ref", 4.5 / 2.05, "queen", []],
	["mp_ryokugyu", "Ryokugyu", "pi_ryokugyu_ref", 3.0 / 2.05, "ryokugyu", []],
	["mp_shamrock", "Shamrock", "pi_shamrock_ref", 1.06, "shamrock", ["Cerberus", "Sabre do Cavaleiro", "Estocada do Comandante"]],
	["mp_shanks_knightsof_god", "Shanks", "pi_shanks_knightsof_god_ref", 1.0, "shanks", ["Kamusari", "Corte do Gryphon", "Investida do Ruivo"]],
	["mp_zephyr", "Z", "pi_zephyr_ref", 2.85 / 2.05, "zephyr", []],
]
## Shanks não tem o braço esquerdo (decisão do dono, 23/12/2026): a manga é vazia e o `punch_left` do arquivo dele é o soco DIREITO, então esse clipe se
## mede na mão direita. O nó do braço, a junta e o resto dos clipes continuam cobrados como nos outros.
const SEM_BRACO_ESQUERDO: Array[String] = ["pi_shanks_ref"]
## O Sabo da Mera Mera leva o cano nas costas, mas os quatro golpes dele são de mãos nuas.
const LEVA_E_NAO_USA: Array[String] = ["mp_sabo_flame_emperor"]
const CICLOS := ["idle", "walk", "sprint", "death", "punch_right", "punch_left", "kick_right", "kick_left", "guard"]
const DT := 1.0 / 60.0
var oks := 0
var falhas := 0


func ok(cond: bool, o_que: String) -> void:
	if cond:
		oks += 1
	else:
		falhas += 1
	print(("  ok " if cond else "  FALHA ") + o_que)


func _init() -> void:
	_rodar.call_deferred()


func q(n: int) -> void:
	for i in n:
		await physics_frame


func _nascer(modelo: String, nome: String, corpo := "", semente := 0) -> PersonagemMinePiece:
	var ficha := DadosEastBlue.ficha_do_modelo(modelo).duplicate(true)
	ficha["nome"] = nome
	ficha["chefe"] = true
	ficha["faccao"] = "raid:teste"
	var p := PersonagemMinePiece.new()
	p.set_meta("corpo", corpo)
	p.set_meta("semente_da_variante", semente)
	p.montar(ficha, modelo)
	current_scene.add_child(p)
	p.global_position = Vector3.ZERO
	p.cerebro.set_physics_process(false)
	p.set_physics_process(false)
	var ex := p.get_node_or_null("GolpesDeChefe")
	if ex != null:
		ex.set_physics_process(false)
	return p


func _malhas(p: Node) -> Array:
	return p.get("_modelo").find_children("*", "MeshInstance3D", true, false).filter(func(m: MeshInstance3D) -> bool: return m.mesh != null and m.is_visible_in_tree())


## Ponto mais baixo e mais alto das malhas visíveis, pelos vértices (a caixa de uma peça girada exagera).
func _alturas(p: Node) -> Vector2:
	var r := Vector2(INF, -INF)
	for m: MeshInstance3D in _malhas(p):
		for s in m.mesh.get_surface_count():
			for v: Vector3 in m.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				var y := (m.global_transform * v).y
				r = Vector2(minf(r.x, y), maxf(r.y, y))
	return r


func _mao(p: Node, esquerda := false) -> Vector3:
	return (p.get("_modelo").find_child("itemOffHand" if esquerda else "itemMainHand", true, false) as Node3D).global_position


## Os dois pés (0,9 m abaixo do quadril, no espaço da coxa): golpe de perna se mede por eles, não pela mão.
func _pes(p: Node) -> Array:
	return ["right_leg", "left_leg"].map(func(n: String) -> Vector3:
		var coxa := p.get("_modelo").find_child(n, true, false) as Node3D
		return coxa.global_position - coxa.global_basis.y.normalized() * 0.9 * maxf(1.0, p.get("altura_base") / 2.45))


func _rodar() -> void:
	var cena := Node3D.new()
	root.add_child(cena)
	current_scene = cena
	var chao := StaticBody3D.new()
	var col := CollisionShape3D.new()
	col.shape = BoxShape3D.new()
	(col.shape as BoxShape3D).size = Vector3(200, 1, 200)
	col.position.y = -0.5
	chao.add_child(col)
	cena.add_child(chao)
	for c: Array in CHEFES:
		await _chefe(c)
	_bando_de_macacos()
	print("MODELOS_DE_CHEFES %d/%d falhas=%d" % [oks, oks + falhas, falhas])
	quit(1 if falhas > 0 else 0)


func _chefe(c: Array) -> void:
	var id: String = c[2]
	print("-- " + id)
	if c.size() > 6:                      # Mr. 3 e Wapol nascem do mesmo modelo do Mr. 1 e não podem herdar o corpo dele
		var outro := _nascer(c[0], "Wapol")
		ok(outro.modelo_visual_id != id or id == VariantesDeHumanoide.substituto(c[0]), "%s sem corpo pedido não vira %s (%s)" % [c[0], id, outro.modelo_visual_id])
		outro.free()
	var p := _nascer(c[0], c[1], id if c.size() > 6 else "")
	await q(2)
	ok(p.modelo_visual_id == id and p.find_child("CaixaBranca", true, false) == null, "%s nasce com %s, não com a caixa branca (%s)" % [c[0], id, p.modelo_visual_id])
	var anim := p.player_de_animacao()
	if anim == null:
		ok(false, "tem AnimationPlayer")
		p.free()
		return
	var bytes := FileAccess.get_file_as_bytes("res://mapas/modelos/%s.glb" % id).size()
	ok(bytes > 0 and bytes <= 1572864, "arquivo de até 1,5 MB (%.2f)" % (bytes / 1048576.0))
	# altura e pés
	anim.play(p._achar_clipe("idle"))
	anim.seek(0.0, true)
	var h := _alturas(p)
	var quer: float = PersonagemMinePiece.altura_do_humanoide() * float(c[3])
	ok(absf(p.altura_base - quer) < 0.01, "altura do corpo e da cápsula %.2f m (pedido %.2f)" % [p.altura_base, quer])
	ok(absf(h.y - h.x - quer) < quer * 0.04, "altura visível %.2f m" % (h.y - h.x))
	ok(absf(h.x) < 0.03, "pés no chão parado (%.3f m)" % h.x)
	if c[3] == GIGANTE:
		_gigante(p, anim)
	var comum := _nascer(Marinheiro, "Marinheiro")
	ok(p.altura_base >= comum.altura_base * float(c[3]) * 0.99, "maior que o marinheiro comum (%.2f x %.2f m)" % [p.altura_base, comum.altura_base])
	comum.free()
	# clipes, juntas e pés andando
	var faltam := CICLOS.filter(func(n: String) -> bool: return p._achar_clipe(n) == "")
	ok(faltam.is_empty(), "clipes de andar, correr, soco, chute, guarda e morte (faltam %s)" % [faltam])
	var juntas := p.find_child("Articulacoes", true, false) as Articulacoes
	ok(juntas != null and juntas.juntas.size() == 4, "quatro juntas (cotovelos e joelhos)")
	for ciclo in ["walk", "sprint"]:
		anim.play(p._achar_clipe(ciclo), 0.0)
		var maior := {}
		var baixo := INF
		var alto := -INF
		var dura := anim.get_animation(p._achar_clipe(ciclo)).length
		for i in 80:
			anim.seek(fmod(i * DT, dura), true)
			juntas.avancar(DT)
			for k in juntas.flexoes():
				maior[k] = maxf(maior.get(k, 0.0), juntas.flexoes()[k])
			if i >= 40 and i % 4 == 0:
				var a := _alturas(p)
				baixo = minf(baixo, a.x)
				alto = maxf(alto, a.x)
		ok(maior.size() == 4 and maior.values().all(func(x: float) -> bool: return x > deg_to_rad(8.0)),
			"%s: as quatro juntas dobram (%s)" % [ciclo, ", ".join(maior.values().map(func(x: float) -> String: return "%d°" % rad_to_deg(x)))])
		print("     %s: sola mais baixa entre %.2f e %.2f m do chão" % [ciclo, baixo, alto])
		ok(absf(baixo) < 0.05 * float(c[3]), "%s: o pé de apoio chega ao chão (%.2f m)" % [ciclo, baixo])
	# piscada: corpo inteiro, com a arma guardada e na mão
	for clipe in ["idle", "sword_overhead"]:
		p.tocar_clipe(clipe, 1.0)
		await q(1)
		p.take_damage(1.0, Vector3(0, 1, -3))
		var sem := _malhas(p).filter(func(m: MeshInstance3D) -> bool: return m.material_overlay == null)
		ok(sem.is_empty(), "piscada vermelha cobre as %d malhas (%s)%s" % [_malhas(p).size(), clipe, "" if sem.is_empty() else " sem: %s" % [sem.map(func(m: Node) -> String: return str(m.name))]])
		await create_timer(0.9).timeout
	# golpes: o clipe toca e o corpo se mexe
	var alvo := CharacterBody3D.new()
	current_scene.add_child(alvo)
	var ex := p.get_node_or_null("GolpesDeChefe")
	if c[4] == "":
		ok(ex == null or ex.chave == GolpesDeChefe.chave(p.ficha), "golpes só os da tabela dele (%s)" % ("combate básico" if ex == null else str(ex.chave)))
	else:
		ok(ex != null and ex.chave == c[4], "golpes da chave " + str(c[4]))
	var arma := p.get("_modelo").find_child(ArmaGuardada.NO, true, false) as Node3D
	ok((arma != null) == (not (c[5] as Array).is_empty() or c[0] in LEVA_E_NAO_USA), "arma guardada no modelo")
	if c[4] == "":
		_combate_basico(p, anim, juntas, arma, c[5])
	if id in SEM_BRACO_ESQUERDO:          # o soco "esquerdo" do combo básico continua cobrado, além dos golpes próprios
		_combate_basico(p, anim, juntas, arma, ["sword_overhead", "sword_to_right"])
		_sem_braco_esquerdo(p)
	for g: Dictionary in GolpesDeChefe.TABELA.get(c[4], []):
		anim.stop()                       # sem a mistura com o golpe anterior: a mão tem de partir do repouso
		p.tocar_clipe("idle", 0.1)
		anim.seek(0.2, true)
		juntas.avancar(1.0)
		var esq := "left" in str(g.clipe) and not str(g.clipe).begins_with("sword")      # mão esquerda (o gancho do Crocodile); `sword_to_left` é da direita
		var perna := "kick" in str(g.clipe) or "leg" in str(g.clipe)
		var parado := _mao(p, esq)
		var pes := _pes(p)
		ok(arma == null or arma.get_parent().name == &"torso", "%s: antes dele a arma está nas costas" % g.nome)
		alvo.global_position = Vector3(0, 0, -(float(g.get("de", 0.0)) + float(g.ate)) * 0.5)
		ex.executar(g, alvo)
		var tocados: Array[String] = []
		var andou := 0.0
		var na_mao := false
		var t := 0.0
		while ex.ocupado() and t < 6.0:
			ex._physics_process(DT)
			anim.advance(DT)
			juntas.avancar(DT)
			if not tocados.has(anim.current_animation) and anim.current_animation != "":
				tocados.append(anim.current_animation)
			if perna:
				var agora := _pes(p)
				andou = maxf(andou, maxf(agora[0].distance_to(pes[0]), agora[1].distance_to(pes[1])))
			else:
				andou = maxf(andou, _mao(p, esq).distance_to(parado))
			na_mao = na_mao or (arma != null and arma.get_parent().name == &"itemMainHand")
			t += DT
		ok(tocados.has(p._achar_clipe(g.prep)) and tocados.has(p._achar_clipe(g.clipe)), "%s: toca %s" % [g.nome, tocados])
		ok(andou > 0.25, "%s: %s percorre %.2f m" % [g.nome, "o pé" if perna else ("a mão esquerda" if esq else "a mão direita"), andou])
		ok(na_mao == (c[5] as Array).has(g.nome), "%s: arma %s" % [g.nome, "na mão" if na_mao else "nas costas"])
	if c[3] == GIGANTE:                   # depois dos golpes e do dano o corpo continua do mesmo tamanho
		anim.play(p._achar_clipe("idle"))
		anim.seek(0.0, true)
		juntas.avancar(1.0)
		var fim := _alturas(p)
		ok(absf(fim.y - fim.x - quer) < quer * 0.04 and absf(fim.x) < 0.1, "depois dos golpes: %.2f m, pés a %.3f m" % [fim.y - fim.x, fim.x])
	p.free()
	alvo.free()


## Os saqueadores são 16 na tela: a semente reparte os três corpos e cada um custa pouco (cor no vértice, uma superfície por parte).
func _bando_de_macacos() -> void:
	print("-- bando de macacos")
	var vistos := {}
	for semente in 6:
		var p := _nascer("mp_macaco_humanoide", "Macaco", "", semente)
		var id := p.modelo_visual_id
		var tri := 0
		var superficies := 0
		var pintadas := 0
		for m: MeshInstance3D in _malhas(p):
			for s in m.mesh.get_surface_count():
				var idx: Variant = m.mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX]
				tri += ((idx as PackedInt32Array).size() if idx != null else (m.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
				superficies += 1
				var mat := m.get_active_material(s) as StandardMaterial3D
				pintadas += 1 if mat != null and mat.vertex_color_use_as_albedo and m.mesh.surface_get_arrays(s)[Mesh.ARRAY_COLOR] != null else 0
		ok(id == vistos.get(semente % 3, id), "a semente %d repete o corpo (%s)" % [semente, id])
		vistos[semente % 3] = id
		ok(tri <= 5000 and superficies <= 18, "%s: %d triângulos em %d superfícies" % [id, tri, superficies])
		ok(pintadas == superficies, "%s: a cor do vértice vale nas %d superfícies" % [id, superficies])
		for coxa in ["right_leg", "left_leg"]:
			var joelho := (p.find_child(coxa, true, false) as Node3D).get_node("JuntaJoelho") as Node3D
			ok(absf(joelho.position.z) < 0.2, "%s: o joelho dobra na perna, não na ponta do pé (%.2f)" % [id, joelho.position.z])
		var cauda := p.find_child("Cauda1", true, false) as Node3D
		ok(cauda != null and cauda.get_node_or_null("Cauda2") != null and p.find_child("Cauda", true, false) == null, "%s: cauda própria em duas partes, sem a antiga por cima" % id)
		var anim := p.player_de_animacao()
		var giros := []
		for t in [0.0, 0.5, 1.0, 1.5]:
			anim.play(p._achar_clipe("walk"))
			anim.seek(t, true)
			giros.append(cauda.rotation.y)
		ok(giros.max() - giros.min() > deg_to_rad(15.0), "%s: a cauda balança %d° andando" % [id, rad_to_deg(giros.max() - giros.min())])
		p.free()
	ok(vistos.values().size() == 3 and vistos[0] != vistos[1] and vistos[1] != vistos[2] and vistos[0] != vistos[2], "três corpos diferentes")


## Sem golpes próprios: cada soco e chute do básico move a mão ou o pé, e a arma guardada só sai das costas nos clipes dela.
func _combate_basico(p: PersonagemMinePiece, anim: AnimationPlayer, juntas: Articulacoes, arma: Node3D, clipes_de_arma: Array) -> void:
	for clipe: String in ["punch_right", "punch_left", "kick_right", "kick_left"] + clipes_de_arma:
		anim.stop()
		p.tocar_clipe("idle", 0.1)
		anim.seek(0.2, true)
		juntas.avancar(1.0)
		var esq := "left" in clipe and not (clipe == "punch_left" and p.modelo_visual_id in SEM_BRACO_ESQUERDO)
		var perna := "kick" in clipe
		var antes := [_pes(p)[1 if esq else 0] if perna else _mao(p, esq), arma == null or arma.get_parent().name == &"torso"]
		p.tocar_clipe(clipe, 0.5)
		var andou := 0.0
		var na_mao := false
		for i in 40:
			anim.advance(DT)
			juntas.avancar(DT)
			andou = maxf(andou, (_pes(p)[1 if esq else 0] if perna else _mao(p, esq)).distance_to(antes[0]))
			na_mao = na_mao or (arma != null and arma.get_parent().name == &"itemMainHand")
		ok(andou > 0.25, "%s: %s percorre %.2f m" % [clipe, "o pé" if perna else "a mão", andou])
		ok(antes[1] and na_mao == clipes_de_arma.has(clipe), "%s: arma %s" % [clipe, "na mão" if na_mao else "guardada"])


## Só a manga no lado esquerdo: nenhuma malha com cor de pele no braço, nada na mão, nem quando o jogo manda pôr.
func _sem_braco_esquerdo(p: PersonagemMinePiece) -> void:
	var modelo := p.get("_modelo") as Node3D
	var braco := modelo.find_child("left_arm", true, false)
	var malhas := braco.find_children("*", "MeshInstance3D", true, false).filter(func(m: MeshInstance3D) -> bool: return m.mesh != null)
	var pele := malhas.filter(func(m: MeshInstance3D) -> bool:
		return range(m.mesh.get_surface_count()).any(func(s: int) -> bool: return m.get_active_material(s) != null and str(m.get_active_material(s).resource_name).begins_with("Pele")))
	ok(not malhas.is_empty() and pele.is_empty(), "braço esquerdo é só a manga (%d malhas, %d de pele)" % [malhas.size(), pele.size()])
	p.equipar_na_mao(&"OFFHAND", &"wooden_sword")
	var mao := modelo.find_child("itemOffHand", true, false)
	ok(mao != null and mao.get_child_count() == 0, "nada na mão esquerda")


## O que a caixa branca já tinha e não pode mudar (cápsula, hurtbox e plaqueta da ficha), e o passo: no meio do apoio o pé recua tanto quanto o corpo avança.
func _gigante(p: PersonagemMinePiece, anim: AnimationPlayer) -> void:
	var forma: CapsuleShape3D = null
	for f in p.get_children():
		if f is CollisionShape3D and (f as CollisionShape3D).shape is CapsuleShape3D:
			forma = (f as CollisionShape3D).shape
	ok(forma != null and absf(forma.height - 11.0) < 0.01 and absf(forma.radius - 1.8) < 0.01, "cápsula de 11 m por 3,6 m, a da ficha")
	ok(absf(p.get("_rotulo").position.y - 11.45) < 0.01, "plaqueta a 11,45 m")
	p.set("_clipe_atual", "")
	p._tocar_ciclo(p.velocidade_de_andar())
	ok(anim.current_animation.begins_with("walk"), "a %.1f m/s anda, não corre (%s)" % [p.velocidade_de_andar(), anim.current_animation])
	anim.advance(0.3)                     # passa a mistura
	var andou := 0.0
	var antes := _pes(p)
	var n := int(roundf(2.0 / (anim.get_playing_speed() * DT)))      # dois ciclos do clipe
	for i in n:
		anim.advance(DT)
		var agora := _pes(p)
		var apoio: int = 0 if agora[0].y < agora[1].y else 1
		andou += absf(agora[apoio].z - antes[apoio].z)
		antes = agora
	var pe := andou / (n * DT)
	ok(absf(pe - p.velocidade_de_andar()) < p.velocidade_de_andar() * 0.25, "o pé de apoio recua a %.1f m/s e o corpo anda a %.1f (ritmo do clipe %.2f)" % [pe, p.velocidade_de_andar(), anim.get_playing_speed()])
	p.set("_clipe_atual", "")
