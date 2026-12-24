extends SceneTree
## CUSTO DE CPU de ReacaoDeGolpe + VidaDoNpc + Articulacoes com 80 NPCs a até 16 m da câmera, andando e apanhando (22/12/2026).
## Rodar com `--fixed-fps 60`: um passo de física por quadro e sem espera, então o tempo entre dois `process_frame` é a CPU do quadro inteiro.
## ANTES x DEPOIS sai de uma cópia (`copia_de_base.sh`) com os ganchos desligáveis por SOP_SEM: ver `medir_custo_npcs.sh`. GPU não é medida (headless).
const PESSOAS: Array[String] = ["mp_pirate_pirate1", "mp_pirate_pirate2", "mp_pirate_pirate3", "mp_marine", "mp_bandit", "mp_kuro", "mp_buggy", "mp_arlong",
	"mp_smoker", "mp_crocodile", "mp_bon_clay", "mp_bellamy_grand_line", "mp_mr_5", "mp_mr_9"]      # os chefes que saíram da caixa branca em 23/12
## SOP_LOTE=2: a raid 20 (bando do Ruivo), os raros e o macaco saqueador no lugar dos chefes de cima.
const LOTE_2: Array[String] = ["mp_pirate_pirate1", "mp_marine", "mp_shanks", "mp_benn_beckman", "mp_yasopp", "mp_lucky_roux", "mp_gab", "mp_bonk_punch", "mp_monster_1",
	"mp_building_snake", "mp_mihawk", "mp_ace_1", "mp_franky", "mp_macaco_humanoide"]
const BICHOS: Array[String] = ["dawn_animal_urso", "dawn_animal_javali", "dawn_animal_tigre", "dawn_animal_lobo", "fauna_macaco"]
const N := 80
const N_BICHOS := 20
const QUADROS := 480
var npcs: Array[Node3D] = []
var _rumo: Array[Vector3] = []


func _init() -> void:
	rodar.call_deferred()


func rodar() -> void:
	seed(12345)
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
	var cam := Camera3D.new()
	cam.position = Vector3(0, 2, 0)
	cena.add_child(cam)
	cam.current = true
	var bib := BibliotecaDeModelos.padrao()
	var especies := BICHOS.filter(func(e): return bib.tem(e) and not bib.ficha_de_animal(e).is_empty())
	for i in N:
		var a := TAU * i / N * 3.0
		var onde := Vector3(cos(a), 0, sin(a)) * lerpf(4.0, 15.0, float(i) / N) + Vector3(0, 0.05, 0)
		var no: Node3D
		if i % 4 == 3 and not especies.is_empty():
			var e: String = especies[(i / 4) % especies.size()]
			var b := AnimalDaIlha.new()
			b.montar(bib, e, bib.ficha_de_animal(e), {"centro": Vector3.ZERO, "meio": Vector3(15, 5, 15), "base": Basis.IDENTITY})
			b.ponto_de_origem = onde
			no = b
		else:
			var gente := LOTE_2 if OS.get_environment("SOP_LOTE") == "2" else PESSOAS
			var m := gente[i % gente.size()]
			var ficha: Dictionary = DadosEastBlue.ficha_do_modelo(m).duplicate(true)
			ficha["chefe"] = false
			var p := PersonagemMinePiece.new()
			p.set_meta("semente_da_variante", i * 7919)
			p.montar(ficha, m)
			p.ponto_de_origem = onde
			p.capanga = false
			no = p
		no.position = onde
		cena.add_child(no)
		if no is PersonagemMinePiece:
			no.cerebro.set_physics_process(false)          # quem manda andar é a sonda: igual em todas as variantes
		no.set("max_health", 1.0e6)
		no.set("health", 1.0e6)
		npcs.append(no)
		_rumo.append(Vector3(cos(a * 2.0), 0, sin(a * 2.0)))
	for i in 150:
		await process_frame
		_andar(i)
	print("CENA %d NPCs, bichos %s, nos=%d, VidaDoNpc=%d, Articulacoes=%d" % [N, especies, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		root.find_children("VidaDoNpc", "", true, false).size(), root.find_children("Articulacoes", "", true, false).size()])
	await fase("espalhado", 60)          # cada NPC apanha 1x por segundo, fora de fase
	await fase("so_andando", 0)
	await fase("todos_juntos", -1)       # os 80 no MESMO quadro, 1x por segundo (golpe de área)
	if OS.get_environment("SOP_SEM") == "":
		await pareado(true, true)
		await pareado(true, false)
		await pareado(false, true)
		funcoes()
	quit()


func _andar(i: int) -> void:
	for k in npcs.size():
		var no := npcs[k]
		if no is PersonagemMinePiece:
			var p := no.global_position
			if Vector2(p.x, p.z).length() > 15.0:
				_rumo[k] = -Vector3(p.x, 0, p.z).normalized()
			(no as PersonagemMinePiece).andar(_rumo[k] * 2.5)


func _bater(no: Node3D) -> void:
	no.set("health", 1.0e6)
	no.call("take_damage", 5.0, no.global_position + Vector3(0, 0, 2), Vector3(0, 0, -3), 0.2)


func fase(nome: String, periodo: int) -> void:
	var t: Array[float] = []
	await process_frame
	var antes := Time.get_ticks_usec()
	for i in QUADROS:
		_andar(i)
		if periodo > 0:
			for k in npcs.size():
				if (i + k * 7) % periodo == 0:
					_bater(npcs[k])
		elif periodo < 0 and i % 60 == 30:
			for no in npcs:
				_bater(no)
		await process_frame
		var agora := Time.get_ticks_usec()
		t.append((agora - antes) / 1000.0)
		antes = agora
	var o := t.duplicate()
	o.sort()
	var soma := 0.0
	for v in o:
		soma += v
	print("QUADRO %s mediana=%.3f media=%.3f p95=%.3f p99=%.3f pior=%.3f ms" % [nome, o[o.size() / 2], soma / o.size(), o[int(o.size() * 0.95)], o[int(o.size() * 0.99)], o[-1]])


## Mesma cena, mesmo processo: 24 blocos de 40 quadros com a camada de vida e as juntas ligadas e desligadas em alternância; cada par dá uma diferença.
## Não inclui o custo do golpe (piscada, tranco, paralisia): esse sai de `funcoes`.
func pareado(vida: bool, juntas: bool) -> void:
	var dif: Array[float] = []
	var com: Array[float] = []
	var anterior := 0.0
	for b in 24:
		var liga := (b % 2 == 0) == ((b / 2) % 2 == 0)          # liga/desliga, desliga/liga: a deriva da cena se cancela
		VidaDoNpc.ligado = liga or not vida
		Articulacoes.ligado = liga or not juntas
		for i in 4:
			_andar(i)
			await process_frame
		var t: Array[float] = []
		var antes := Time.get_ticks_usec()
		for i in 40:
			_andar(i)
			await process_frame
			var agora := Time.get_ticks_usec()
			t.append((agora - antes) / 1000.0)
			antes = agora
		t.sort()
		var m := t[20]
		if liga:
			com.append(m)
		if b % 2 == 1:
			dif.append((m - anterior) if liga else (anterior - m))
		anterior = m
	VidaDoNpc.ligado = true
	Articulacoes.ligado = true
	dif.sort()
	com.sort()
	print("FUNCAO pareado %s: mediana de 12 pares=%.3f ms (de %.3f a %.3f); quadro com tudo=%.3f ms" % ["vida+juntas" if vida and juntas else ("so vida" if vida else "so juntas"), (dif[5] + dif[6]) * 0.5, dif[0], dif[-1], com[6]])


## Custo direto de cada função (só no "depois"): 80 NPCs por volta, 60 voltas; mediana por volta.
func funcoes() -> void:
	var vidas := root.find_children("VidaDoNpc", "", true, false)
	var artes := root.find_children("Articulacoes", "", true, false)
	_cronometrar("VidaDoNpc.avancar x%d" % vidas.size(), func(): for v in vidas: v.avancar(1.0 / 60.0))
	_cronometrar("Articulacoes.avancar x%d" % artes.size(), func(): for a in artes: a.avancar(1.0 / 60.0))
	var pessoas := npcs.filter(func(n): return n is PersonagemMinePiece)
	_cronometrar("FxUtil.flash_dano x%d" % pessoas.size(), func(): for p in pessoas: FxUtil.flash_dano(p._modelo))
	_cronometrar("ReacaoDeGolpe.tranco x%d" % pessoas.size(), func(): for p in pessoas: ReacaoDeGolpe.tranco(p, p._modelo, Vector3.ZERO, Vector3(0, 0, -3), 0.2))
	_cronometrar("ReacaoDeGolpe.paralisar_por_dano x%d" % pessoas.size(), func(): for p in pessoas: ReacaoDeGolpe.paralisar_por_dano(p, Vector3(0, 0, -3), 0.2))
	_cronometrar("take_damage inteiro x%d" % npcs.size(), func(): for n in npcs: _bater(n))


func _cronometrar(nome: String, f: Callable) -> void:
	var t: Array[int] = []
	for i in 60:
		var a := Time.get_ticks_usec()
		f.call()
		t.append(Time.get_ticks_usec() - a)
	t.sort()
	print("FUNCAO %s mediana=%.3f pior=%.3f ms" % [nome, t[30] / 1000.0, t[-1] / 1000.0])
