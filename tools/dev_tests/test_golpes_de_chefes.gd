extends SceneTree
## Golpes dos chefes (`GolpesDeChefe` + executor): cada chefe da tabela usa cada golpe, fere quem está dentro do vermelho e não fere fora,
## pausa com paralisia, limpa ao morrer; o cérebro mantém o combo básico. O relógio é passado à mão (sem esperar os segundos reais).
##   tools/dev_tests/godot_seguro.sh -s res://tools/dev_tests/test_golpes_de_chefes.gd
const DT := 1.0 / 60.0
const GolpesDeChefe := preload("res://src/historia/east_blue/golpes_de_chefe.gd")
const Aviso := preload("res://src/historia/bosses/gorila_rei/aviso_vermelho.gd")
const Remoto := preload("res://src/historia/east_blue/golpe_de_chefe_remoto.gd")
const SETE_ARCOS := [["guarda_do_ceu", "Capitão da Guarda", "skypiea"], ["bando_de_water7", "Chefe do Bando", "water7"],
	["ponte_de_enies_lobby", "Capitão da Ponte", "enies_lobby"], ["cemiterio_de_thriller_bark", "Capitão do Cemitério", "thriller_bark"],
	["cacadores_de_sabaody", "Capitão dos Caçadores", "sabaody"], ["guardas_de_amazon_lily", "Capitã das Guardas", "amazon_lily"],
	["base_de_marineford", "Capitão da Base", "marineford"]]
## Quem traz a arma no nó `ArmaGuardada` (raid 20 e raros): golpes em que ela NÃO vai à mão. Todos os outros golpes da pessoa são de arma.
const ARMADOS := {"shanks": ["Haki do Rei"], "benn_beckman": [], "yasopp": [], "lime_juice": [], "hongo": [], "mihawk": ["Kogatana Hitotsuki"],
	"trafalgar_d_water_law_grand_line": ["Counter Shock"], "brook": [], "building_snake": ["Pisão Acrobático"],
	"ms_valentine": ["Ichiman Kilo Press", "Ichiman Kilo Guillotine", "Queda de Peso"], "urouge_san": ["Inga Zarashi"], "kalgara": ["Bola de Ferro"], "mont_blanc_noland": [],
	"sentomaru": ["Ashigara Dokkoi"], "vergo": ["Shigan"], "sabo": ["Ryū no Kagizume", "Ryūsōken: Ryū no Ibuki"],
	"sabo_flame_emperor": ["Hiken", "Moeru Ryūsōken: Kaen Ryūō", "Ryū no Kagizume", "Ryūsōken: Ryū no Ibuki"], "yamato": ["Namuji Hyōga"],
	"tashigi_2_years": [], "kyros": [], "shamrock": []}
## Os 33 que ganharam corpo em 23/12/2026 (34 fichas: o Sabo adulto tem duas) → quantos golpes. Charlos e Miss Goldenweek não lutam na obra: um só.
const RAROS := {"foxy": 3, "perona": 3, "jinbe": 4, "ms_goldenweek": 1, "ms_valentine": 2, "mr_13": 2, "killer": 3, "urouge_san": 3, "kalgara": 3,
	"mont_blanc_noland": 2, "sentomaru": 3, "vergo": 3, "pacifista": 3, "kumacy": 2, "charlos": 1, "aokiji": 4, "kuzan": 4, "boa_hancock": 4,
	"monkey_d_garp": 3, "coby_2": 2, "sabo": 3, "sabo_flame_emperor": 4, "yamato": 4, "tashigi_2_years": 3, "charlotte_linlin_wano_country": 4,
	"chinjao": 4, "elizabello_ii": 2, "gunko": 4, "kyros": 3, "queen": 4, "ryokugyu": 3, "shamrock": 3, "shanks_knightsof_god": 4, "zephyr": 4}
## Shanks não tem o braço esquerdo (decisão do dono, 23/12/2026): os únicos gestos dele nos golpes próprios.
const SO_O_DIREITO: Array[String] = ["sword_to_right", "sword_to_left", "sword_overhead", "right_arm_front", "right_arm_up"]
var _falhas := 0
var _ok := 0


class Boneco extends CharacterBody3D:
	var health := 1000.0
	var recebido := 0.0
	var golpes := 0
	var recusa := false
	func take_damage(q: float, _de := Vector3.ZERO, _kb := Vector3.ZERO, _h := 0.0) -> void:
		if recusa:
			return
		health -= q
		recebido += q
		golpes += 1


func ok(rotulo: String, cond: bool) -> void:
	if cond:
		_ok += 1
	else:
		_falhas += 1
		print("  FALHA  " + rotulo)


func _init() -> void:
	_rodar.call_deferred()


func q(n: int) -> void:
	for i in n:
		await physics_frame


## chave → [modelo, nome com que nasce, corpo]
func _elenco() -> Dictionary:
	var e := {}
	for k: String in GolpesDeChefe.TABELA:
		e[k] = ["mp_" + k, k, ""]
	e["alvida_bela"] = ["mp_alvida_2", "Alvida, a Bela", ""]
	e["bellamy"] = ["mp_bellamy_grand_line", "Bellamy, o Hiena", ""]
	e["mohji"] = ["mp_pirate_pirate4", "Mohji, o domador", "pi_mohji_ref"]
	e["pearl"] = ["mp_pirate_pirate5", "Pearl, a Muralha de Ferro", "pi_pearl_ref"]
	e["mr_3"] = ["mp_mr_1", "Mr. 3", ""]
	e["wapol"] = ["mp_mr_1", "Wapol", ""]
	# Skypiea a Marineford: o mesmo corpo de pirata nos sete arcos; a chave sai do nome com que o arco faz nascer.
	for arco in SETE_ARCOS:
		e[arco[0]] = ["mp_pirate_pirate2", arco[1], ""]
	return e


func _chefe(dados: Array, chefe := true) -> PersonagemMinePiece:
	var ficha := DadosEastBlue.ficha_do_modelo(dados[0]).duplicate(true)
	if ficha.is_empty():
		return null
	ficha["faccao"] = "pirata:teste"
	ficha["nome"] = dados[1]
	ficha["chefe"] = chefe
	var p := PersonagemMinePiece.new()
	p.set_meta("corpo", dados[2])
	p.montar(ficha, dados[0])
	current_scene.add_child(p)
	p.global_position = Vector3(0, 0.05, 0)
	p.ponto_de_origem = p.global_position
	p.cerebro.set_physics_process(false)
	p.set_physics_process(false)
	var ex := p.get_node_or_null("GolpesDeChefe")
	if ex != null:
		ex.set_physics_process(false)
	return p


func _rodar_golpe(ex: Node, limite := 8.0) -> void:
	var t := 0.0
	while ex.ocupado() and t < limite:
		ex._physics_process(DT)
		t += DT


## Pontos dentro e logo fora da área desenhada.
func _amostras(a: Dictionary) -> Array:
	var c: Vector3 = a.a
	var d: Vector3 = a.dir
	var l := d.cross(Vector3.UP)
	match str(a.forma):
		"disco":
			return [[c, c + d * (a.raio - 0.15), c - d * (a.raio - 0.15)], [c + d * (a.raio + 0.25), c - l * (a.raio + 0.25)]]
		"anel":
			return [[c + d * (a.interno + 0.2), c - d * (a.raio - 0.15)], [c, c + d * (a.interno - 0.25), c + d * (a.raio + 0.25)]]
		"cone":
			var perto: float = a.raio * 0.8
			return [[c + d * (a.raio - 0.15), c + d.rotated(Vector3.UP, a.meio - 0.04) * perto, c + d.rotated(Vector3.UP, -a.meio + 0.04) * perto],
				[c + d * (a.raio + 0.25), c - d * 0.8, c + d.rotated(Vector3.UP, a.meio + 0.08) * perto, c + d.rotated(Vector3.UP, -a.meio - 0.08) * perto]]
	var meia: float = a.largura * 0.5
	var fim: float = a.comprimento
	return [[c + d * 0.2, c + d * (fim - 0.15) + l * (meia - 0.1), c + d * (fim * 0.5) - l * (meia - 0.1)],
		[c + d * (fim + 0.25), c - d * 0.25, c + d * (fim * 0.5) + l * (meia + 0.25), c + d * (fim * 0.5) - l * (meia + 0.25)]]


func _rodar() -> void:
	var cena := Node3D.new()
	root.add_child(cena)
	current_scene = cena
	var chao := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(400, 1, 400)
	col.shape = caixa
	col.position.y = -0.5
	chao.add_child(col)
	cena.add_child(chao)
	var j := Boneco.new()
	j.add_to_group("player")
	cena.add_child(j)
	await q(3)

	for id: String in GolpesDeChefe.APELIDOS:      # outra versão do mesmo personagem: ficha existe e usa os golpes dele
		ok("%s usa os golpes de %s" % [id, GolpesDeChefe.APELIDOS[id]], not DadosEastBlue.ficha(id).is_empty() and GolpesDeChefe.chave(DadosEastBlue.ficha(id)) == GolpesDeChefe.APELIDOS[id])
	var elenco := _elenco()
	var total := 0
	for k: String in elenco:
		var p := _chefe(elenco[k])
		ok(k + ": ficha existe", p != null)
		if p == null:
			continue
		var ex := p.get_node_or_null("GolpesDeChefe")
		ok(k + ": executor com a chave certa (%s)" % (ex.chave if ex != null else "sem"), ex != null and ex.chave == k)
		if ex == null:
			p.free()
			continue
		ok(k + ": sem mosquete por cima dos golpes", p.get_node_or_null("AtiradorDeMosquete") == null)
		for g: Dictionary in GolpesDeChefe.golpes(k):
			total += 1
			var r := "%s / %s" % [k, g.nome]
			var dist := clampf((float(g.get("de", 0.0)) + float(g.ate)) * 0.5, 1.5, 20.0)
			var contatos: Array = g.get("contatos", [0.0])
			ok(r + ": dano de chefe 25–35", g.dano >= 25.0 and g.dano <= 35.0)
			ok(r + ": aviso ≥ 0,6 s", float(g.aviso) >= 0.6)
			for clipe in [str(g.get("prep", "")), str(g.get("clipe", ""))]:
				if p.player_de_animacao() != null and clipe != "":
					ok("%s: o corpo tem o clipe %s" % [r, clipe], p._achar_clipe(clipe) != "")
			for i in range(1, contatos.size()):
				ok(r + ": contatos a ≥ 0,55 s", contatos[i] - contatos[i - 1] >= 0.549)
			# escolha normal: a decisão alcança este golpe à distância dele
			ex._golpe = {}
			ex._recargas = {}
			for outro: Dictionary in GolpesDeChefe.golpes(k):
				if outro.nome != g.nome:
					ex._recargas[outro.nome] = 1.0e9
			ex._livre_em = 0.0
			p.global_position = Vector3(0, 0.05, 0)
			j.global_position = Vector3(0, 0.05, -dist)
			await q(1)
			ok(r + ": o cérebro consegue escolher a %.1f m" % dist, ex.decidir(j) and ex.golpe_atual().nome == g.nome)
			ex.cancelar()
			var a_dentro := 0
			var a_fora := 0
			var n_dentro: int = 0
			var n_fora: int = 0
			var indice := 0
			var lado := 0
			while true:
				p.global_position = Vector3(0, 0.05, 0)
				j.global_position = Vector3(0, 0.05, -dist)
				await q(1)
				ex.executar(g, j)
				var am := _amostras(ex.area)
				n_dentro = am[0].size()
				n_fora = am[1].size()
				if indice >= am[lado].size():
					ex.cancelar()
					if lado == 1:
						break
					lado = 1
					indice = 0
					continue
				var av: Node = ex._aviso
				if indice == 0 and lado == 0:
					ok(r + ": vermelho na tela com a forma e o tamanho do dano", av != null and av.visible and _igual(av, ex.area))
					ok(r + ": o convidado do co-op refaz a mesma área", _mesma_area(Remoto._area(g, ex.area.a, ex.area.dir, ex.area.comprimento), ex.area))
					ex._physics_process(DT)
				j.global_position = am[lado][indice]
				j.recebido = 0.0
				var ultimo := 0.0
				var t := DT if indice == 0 and lado == 0 else 0.0
				var cedo := false
				while ex.ocupado() and t < 8.0:
					ex._physics_process(DT)
					t += DT
					if j.recebido > ultimo:
						cedo = cedo or t < 0.59
						ultimo = j.recebido
				ok(r + ": nada antes do aviso", not cedo)
				if lado == 0:
					if absf(j.recebido * StatusDoJogador.ESCALA_DA_VIDA - float(g.dano)) < 0.01:
						a_dentro += 1
				elif j.recebido == 0.0:
					a_fora += 1
				indice += 1
			ok(r + ": fere dentro, com o dano da tabela (%d/%d)" % [a_dentro, n_dentro], a_dentro == n_dentro)
			ok(r + ": não fere fora (%d/%d)" % [a_fora, n_fora], a_fora == n_fora)
		await q(30)                    # o vermelho do contato fica 0,25 s na tela
		ok(k + ": nenhum vermelho sobrando", _avisos() == 0)
		p.free()

	var sumido := _chefe(elenco["krieg"])
	j.global_position = Vector3(0, 0.05, -5)
	await q(1)
	sumido.get_node("GolpesDeChefe").executar(GolpesDeChefe.TABELA["krieg"][0], j)
	sumido.free()
	await q(2)
	ok("chefe recolhido no meio do golpe: nenhum vermelho fica", _avisos() == 0)
	for arco in SETE_ARCOS:
		var fonte := FileAccess.get_file_as_string("res://src/historia/%s/arco_de_%s.gd" % [arco[2], arco[2]])
		ok("%s: o arco faz nascer \"%s\" com golpes" % [arco[2], arco[1]], fonte.contains('nascer("mp_pirate_pirate2", "%s"' % arco[1]))
	await _arma_na_mao(j, elenco)
	_quem_usa()
	await _remoto(j)
	await _prende(j, elenco)
	await _paralisia_e_limpeza(j, elenco)
	await _cerebro(j, elenco)
	print("golpes na tabela: %d em %d chefes; %d verificações ok" % [total, elenco.size(), _ok])
	print("GOLPES_DE_CHEFES %s" % ("TUDO OK" if _falhas == 0 else "%d FALHAS" % _falhas))
	quit(0 if _falhas == 0 else 1)


## A arma guardada está na mão em cada contato dos golpes de arma, fica nas costas nos outros, e volta às costas quando o golpe acaba.
func _arma_na_mao(j: Boneco, elenco: Dictionary) -> void:
	for k: String in ARMADOS:
		var p := _chefe(elenco[k])
		var ex := p.get_node("GolpesDeChefe")
		var arma := p.find_child("ArmaGuardada", true, false) as Node3D
		ok(k + ": o corpo traz a arma guardada", arma != null)
		if arma == null:
			p.free()
			continue
		ok(k + ": começa com a arma nas costas", arma.get_parent().name != "itemMainHand")
		for g: Dictionary in GolpesDeChefe.golpes(k):
			p.global_position = Vector3(0, 0.05, 0)
			j.global_position = Vector3(0, 0.05, -clampf((float(g.get("de", 0.0)) + float(g.ate)) * 0.5, 1.5, 20.0))
			await q(1)
			ex.executar(g, j)
			var certos := 0
			var feitos := 0
			var t := 0.0
			var de_arma: bool = not ARMADOS[k].has(g.nome)
			while ex.ocupado() and t < 8.0:
				ex._physics_process(DT)
				p.player_de_animacao().advance(DT)
				t += DT
				if ex._feitos > feitos:
					feitos = ex._feitos
					certos += int((arma.get_parent().name == "itemMainHand") == de_arma)
			ok("%s / %s: arma %s nos %d contatos" % [k, g.nome, "na mão" if de_arma else "nas costas", feitos], feitos > 0 and certos == feitos)
			p._tocar_base("idle")
			p.player_de_animacao().advance(DT)
			ok("%s / %s: a arma volta às costas" % [k, g.nome], arma.get_parent().name != "itemMainHand")
			await q(1)
		p.free()
	for g: Dictionary in GolpesDeChefe.TABELA["shanks"]:
		ok("Shanks / %s: só o braço direito" % g.nome, str(g.prep) in SO_O_DIREITO and str(g.clipe) in SO_O_DIREITO)
	for k: String in GolpesDeChefe.TABELA:
		for g: Dictionary in GolpesDeChefe.golpes(k):
			ok("%s / %s: sem `speed_attack_sword`" % [k, g.nome], not "speed_attack_sword" in [str(g.get("prep", "")), str(g.get("clipe", ""))])


## A raid 20 troca a facção "aliado" por "raid:east_blue": lá os dez têm golpes; no mapa, como aliados, só o combo básico.
func _quem_usa() -> void:
	var chefes: Array = load("res://src/historia/raid/raid.gd").ESTAGIOS["east_blue"][20]["chefes"]
	ok("raid 20 tem dez chefes", chefes.size() == 10)
	for modelo: String in chefes:
		var f := DadosEastBlue.ficha_do_modelo(modelo).duplicate(true)
		ok(modelo + ": aliado no mapa, sem golpes", str(f.get("faccao", "")) == "aliado" and GolpesDeChefe.chave(f) == "")
		f["faccao"] = "raid:east_blue"
		ok(modelo + ": com golpes na raid", GolpesDeChefe.chave(f) == str(f.id))
	for id in ["mihawk", "trafalgar_d_water_law_grand_line", "ace_1", "brook", "fullbody"]:
		ok(id + ": solto no mapa já nasce com golpes", GolpesDeChefe.chave(DadosEastBlue.ficha(id)) == id)
	var sem_area: Array[String] = []           # 23/12/2026: todo chefe tem golpe em volta de si
	for k: String in GolpesDeChefe.TABELA:
		if not GolpesDeChefe.golpes(k).any(func(g: Dictionary) -> bool: return str(g.forma) == "anel" or (str(g.forma) == "disco" and float(g.raio) >= 3.0)):
			sem_area.append(k)
	ok("todos os %d chefes têm golpe em área (sem: %s)" % [GolpesDeChefe.TABELA.size(), sem_area], sem_area.is_empty())
	ok("chefe sem ficha na tabela ganha a pancada em área", GolpesDeChefe.golpes(GolpesDeChefe.chave({"id": "ninguem", "nome": "X", "chefe": true})).size() == 1
		and GolpesDeChefe.chave({"id": "ninguem", "nome": "X"}) == "")
	for id: String in RAROS:
		var golpes: Array = GolpesDeChefe.TABELA.get(GolpesDeChefe.chave(DadosEastBlue.ficha(id)), [])
		ok("%s: solto no mapa nasce com %d golpes próprios (%d)" % [id, RAROS[id], golpes.size()], golpes.size() == RAROS[id])
		var respostas := {}                        # nenhum golpe repete forma, centro e deslocamento de outro da mesma pessoa
		for g: Dictionary in golpes:
			respostas["%s/%s/%s/%s/%s" % [g.forma, g.get("onde", "si"), g.has("investe"), g.has("atras"), g.has("prende")]] = true
		ok("%s: cada golpe pede uma resposta diferente (%d de %d)" % [id, respostas.size(), golpes.size()], respostas.size() == golpes.size())


func _igual(av: Node, a: Dictionary) -> bool:
	match str(a.forma):
		"disco": return av.forma == Aviso.Forma.DISCO and av.raio == a.raio and av.centro == a.a
		"anel": return av.forma == Aviso.Forma.ANEL and av.raio == a.raio and av.raio_interno == a.interno
		"cone": return av.forma == Aviso.Forma.CONE and av.raio == a.raio and av.abertura == a.meio and av.rumo.is_equal_approx(a.dir)
	return av.forma == Aviso.Forma.FAIXA and av.inicio == a.a and av.fim == a.b and av.largura == a.largura


func _mesma_area(x: Dictionary, y: Dictionary) -> bool:
	for k: String in y:
		if x.get(k) is Vector3:
			if not (x[k] as Vector3).is_equal_approx(y[k]):
				return false
		elif x.get(k) is float:
			if not is_equal_approx(x[k], y[k]):
				return false
		elif x.get(k) != y[k]:
			return false
	return true


func _soltos(nome: String) -> int:
	return root.find_children(nome + "*", "", true, false).filter(func(n) -> bool: return not n.is_queued_for_deletion()).size()


## O que o convidado mostra (nome, projétil, cubos) sobre um corpo qualquer: some no FIM e não fere.
func _remoto(j: Boneco) -> void:
	var dono := Node3D.new()
	current_scene.add_child(dono)
	await q(60)                                    # os cubos dos golpes anteriores acabam
	j.recebido = 0.0
	j.global_position = Vector3(0, 0.05, -5)
	var golpes: Array = GolpesDeChefe.TABELA["bando_de_water7"]
	var de := Vector3(0, 1.2, 0)
	for etapa in [Remoto.Etapa.NOME, Remoto.Etapa.VOO, Remoto.Etapa.IMPACTO]:
		Remoto.mostrar(dono, etapa, "bando_de_water7", 0, Vector3.ZERO, Vector3.FORWARD, 12.0, de, 1.8)
	await q(2)
	var rotulo := dono.get_node_or_null("NomeDoGolpe") as Label3D
	ok("remoto: nome, projétil e cubos aparecem", rotulo != null and rotulo.text == str(golpes[0].nome) + "!" and _soltos("ProjetilDeChefe") == 1 and get_nodes_in_group("cubo_de_golpe").size() >= 20)
	Remoto.mostrar(dono, Remoto.Etapa.FIM, "bando_de_water7", 0, Vector3.ZERO, Vector3.FORWARD, 12.0, de, 1.8)
	ok("remoto: o fim leva o nome e o projétil", _soltos("NomeDoGolpe") == 0 and _soltos("ProjetilDeChefe") == 0)
	Remoto.mostrar(dono, Remoto.Etapa.NOME, "nao_existe", 9, Vector3.ZERO, Vector3.FORWARD, 1.0, de, 1.8)
	ok("remoto: golpe desconhecido não mostra nada", _soltos("NomeDoGolpe") == 0)
	await q(60)
	ok("remoto: nada fere", j.recebido == 0.0)
	ok("remoto: os cubos somem", get_nodes_in_group("cubo_de_golpe").is_empty())
	dono.free()


func _avisos() -> int:
	var g := root.get_node_or_null("AvisosDeTecnica")
	return 0 if g == null else g.get_children().filter(func(n) -> bool: return n is MeshInstance3D and not n.is_queued_for_deletion()).size()


## Hipnose (Jango) e cera (Mr. 3): prende quem foi atingido, solta sozinho, não prende de novo em seguida; fora da área ou dano recusado não prende.
func _prende(j: Boneco, elenco: Dictionary) -> void:
	for par in [["jango", "Um, Dois, Jango!"], ["mr_3", "Candle Lock"], ["foxy", "Noro Noro Beam"], ["perona", "Negative Hollow"],
			["ms_goldenweek", "Colors Trap: Nagomi no Midori"], ["aokiji", "Ice Time"], ["kuzan", "Ice Time Capsule"], ["boa_hancock", "Mero Mero Mellow"],
			["gunko", "Aro Aro: Amarras"], ["zephyr", "Garra de Kairōseki"]]:
		var p := _chefe(elenco[par[0]])
		var ex := p.get_node("GolpesDeChefe")
		var g: Dictionary = GolpesDeChefe.TABELA[par[0]].filter(func(x) -> bool: return x.nome == par[1])[0]
		var r: String = par[1]
		for caso in ["fora", "recusado", "dentro", "de novo"]:
			if caso != "de novo":
				j.remove_meta(ex.LIVRE_PARA_PRENDER)
			j.remove_meta("is_frozen")
			RecepcaoDeDano.limpar(j)
			j.recusa = caso == "recusado"
			j.global_position = Vector3(0, 0.05, -4)
			await q(1)
			ex.executar(g, j)
			if caso == "fora":
				j.global_position = Vector3(0, 0.05, 40)
			_rodar_golpe(ex)
			var preso: bool = j.get_meta("is_frozen", false)
			ok("%s / %s: preso=%s" % [r, caso, preso], preso == (caso == "dentro"))
			if caso == "dentro":
				ok(r + ": o soco espera o jogador se soltar", p.cerebro._melee_espera >= p.cerebro._tempo + float(g.prende))
				var t := 0.0
				while j.get_meta("is_frozen", false) and t < 3.0:
					RecepcaoDeDano.tick(j, DT)
					t += DT
				ok("%s: solta sozinho em %.2f s" % [r, t], absf(t - float(g.prende)) < 0.05)
		j.recusa = false
		RecepcaoDeDano.limpar(j)
		await q(30)
		p.free()


func _paralisia_e_limpeza(j: Boneco, elenco: Dictionary) -> void:
	for chefe in [true, false]:
		var p := _chefe(elenco["kuro"], chefe)
		var ex := p.get_node("GolpesDeChefe")
		j.global_position = Vector3(0, 0.05, -2)
		await q(1)
		var g: Dictionary = GolpesDeChefe.TABELA["kuro"][0]
		ex.executar(g, j)
		j.global_position = ex.area.a + ex.area.dir * 2.0
		j.recebido = 0.0
		ex._physics_process(0.3)
		ReacaoDeGolpe.paralisar(p, 0.25)
		for i in 120:
			ex._physics_process(DT)
		if chefe:
			ok("chefe paralisado: golpe pausado, relógio parado", ex.ocupado() and absf(ex._t - 0.3) < 0.001 and j.recebido == 0.0)
			await q(20)
			_rodar_golpe(ex)
			ok("chefe solto: o golpe retoma e acerta (%.0f)" % (j.recebido * 5.0), j.recebido > 0.0)
		else:
			ok("sem chefia: paralisia cancela o golpe e apaga o vermelho", not ex.ocupado() and j.recebido == 0.0)
			await q(20)
			ex.executar(g, j)
			ok("sem chefia: dano na faixa comum 8–12 (%.1f)" % ex.dano_total(), ex.dano_total() >= 8.0 and ex.dano_total() <= 12.0)
			ex.cancelar()
		await q(2)
		p.free()
	for causa in ["morte", "preso", "interromper do cérebro", "congelado"]:
		var p := _chefe(elenco["arlong"])
		var ex := p.get_node("GolpesDeChefe")
		j.global_position = Vector3(0, 0.05, -6)
		await q(1)
		ex.executar(GolpesDeChefe.TABELA["arlong"][0], j)
		j.recebido = 0.0
		match causa:
			"morte": p._morrer()                     # (um golpe só não mata chefe: vida em barras)
			"preso": PresoNoCombo.prender(p, 1.0)
			"interromper do cérebro": p.cerebro.interromper()
			"congelado": p.set_meta("is_frozen", true)
		ex._physics_process(DT)
		for i in 180:
			ex._physics_process(DT)
		await q(30)
		ok("%s: golpe some, sem vermelho e sem dano" % causa, not ex.ocupado() and _avisos() == 0 and j.recebido == 0.0)
		if ex.ocupado() or _avisos() != 0 or j.recebido != 0.0:
			print("  FALHA DIAG ocupado=%s avisos=%s dano=%s" % [ex.ocupado(), root.get_node("AvisosDeTecnica").get_children().map(func(n) -> String: return n.name), j.recebido])
		p.free()


func _cerebro(j: Boneco, elenco: Dictionary) -> void:
	var p := _chefe(elenco["morgan"])
	var ex := p.get_node("GolpesDeChefe")
	j.global_position = Vector3(0, 0.05, -1.0)
	await q(1)
	ex._livre_em = 0.0
	p.cerebro.alvo = j
	p.cerebro._decidir()
	ok("cérebro: começa com golpe próprio", ex.ocupado() and p.cerebro._melee_acerta_em == INF)
	_rodar_golpe(ex)
	p.cerebro._decidir()
	ok("cérebro: no respiro entre golpes usa o combo básico", not ex.ocupado() and p.cerebro._melee_acerta_em < INF)
	ex._livre_em = 0.0
	p.cerebro._decidir()
	ok("cérebro: não sobrepõe golpe ao soco já anunciado", not ex.ocupado())
	p.cerebro.interromper()
	p.free()
	var comum := _chefe(["mp_marine", "Marinheiro", ""], false)
	ok("marinheiro comum não ganha golpes", comum.get_node_or_null("GolpesDeChefe") == null)
	comum.free()
