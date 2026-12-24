class_name LugaresDeHistoria
extends Node3D
# ============================================================================
#  LUGARES DE HISTÓRIA DA DAWN (04/12/2026; docs/DAWN_O_QUE_FALTA.md, blocos 2 e 3).
#
#  Missões do tipo "vá até ali e aperte E": o lugar ganha MARCADOR enquanto a missão está aceita; perto dele a HUD mostra a dica; E conta o alvo
#  (`contar_abate`) e toca uma cena curta de câmera (`CenaCinematografica`) com as legendas do momento do mangá. A tabela `LUGARES` é o roteiro:
#    • o tesouro dos irmãos (cap. 583) — árvore oca na Floresta do Meio;
#    • os copos de sakê (cap. 585) — ao pé da casa na árvore;
#    • a bandeira do Sabo (cap. 588) — costa de Goa, atrás do muro;
#    • os piratas do Ruivo (cap. 1) — a mesa do canto do Partys Bar.
#  Uma decisão por custo: UM componente dirigido por dados no lugar de quatro cenas próprias (o roteiro de cada uma é uma função `_planos_*`).
#  Os objetos da cena (baú, copos, barco, o bando do Shanks) são postos só durante ela e somem no fim (nada vai para o mapa nem para o save).
#  GATILHO: 3ª missão do mesmo tipo em OUTRA ilha → tirar `LUGARES` daqui para dados por ilha.
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Marcador := preload("res://src/ui/marcador_de_missao.gd")
const BauTesouros := preload("res://src/inventario/bau_de_tesouros.gd")

const CENTRO := Vector2(2250, 0)          # centro da Dawn (gerar_ilha_dawn.gd)
const ALCANCE := 3.2
const BAR := "dawn_partys_bar"
const MESA_NO_BAR := Vector3(2.6, 0.3, 1.7)     # diante da mesa do canto, no modelo do bar (Godot: x, piso, z; frente = +Z)
## missao, alvo, local (no plano da Dawn; o chão é medido por raio) OU "bar", dica e o roteiro.
const LUGARES := [
	{"missao": "o_tesouro_dos_irmaos", "alvo": "tesouro_dos_irmaos", "local": Vector2(-55, -110), "dica": "E — enfiar a mão na árvore oca", "roteiro": "tesouro"},
	{"missao": "os_copos_de_sake", "alvo": "copos_de_sake", "local": Vector2(52, -66), "dica": "E — subir e brindar com os copos", "roteiro": "copos"},
	{"missao": "o_barco_do_sabo", "alvo": "barco_do_sabo", "local": Vector2(10, -242), "dica": "E — olhar o mar", "roteiro": "sabo"},
	{"missao": "os_piratas_do_ruivo", "alvo": "piratas_do_ruivo", "local": "bar", "dica": "E — sentar à mesa do canto", "roteiro": "ruivo"},
]

const SABO_CRIANCA := "pi_sabo_crianca_ref"
const BARQUINHO := 0.6          # o `boat` tem 9 m: inteiro, a borda escondia o menino até o peito

var progressao: ProgressaoDoPersonagem
var hud: Node
var jogador_de: Callable
var biblioteca: BibliotecaDeModelos

var cena: CenaCinematografica
## Um nó por lugar (o marcador e a posição): missão → Node3D. `chao_medido` em meta.
var pontos := {}
var _objetos: Array[Node3D] = []


func ligar_no_mapa(pecas: Array, bib: BibliotecaDeModelos) -> void:
	biblioteca = bib
	for l: Dictionary in LUGARES:
		var no := Node3D.new()
		no.name = "Lugar_" + str(l["missao"])
		add_child(no)
		if l["local"] is Vector2:
			var v: Vector2 = l["local"]
			no.position = Vector3(CENTRO.x + v.x, 40.0, CENTRO.y + v.y)
			no.set_meta("chao_medido", false)
		else:
			no.position = _ponto_no_bar(pecas, bib)
			no.set_meta("chao_medido", true)
		pontos[str(l["missao"])] = no


func _ponto_no_bar(pecas: Array, bib: BibliotecaDeModelos) -> Vector3:
	for p: Dictionary in pecas:
		if str(p.get("modelo", "")) != BAR:
			continue
		var giro := deg_to_rad(float((p["rotacao_graus"] as Vector3).y))
		return (p["posicao"] as Vector3) + (MESA_NO_BAR - (bib.info(BAR)["centro"] as Vector3)).rotated(Vector3.UP, giro)
	push_warning("LugaresDeHistoria: o Partys Bar não está no mapa")
	return Vector3(CENTRO.x, 0, 178)


func _ready() -> void:
	name = "LugaresDeHistoria"
	cena = CenaCinematografica.new()
	cena.name = "CenaDosLugares"
	add_child(cena)
	if hud != null:
		cena.hud = hud
		cena.caixa = hud.caixa_de_fala()


func _process(_delta: float) -> void:
	var j := _jogador()
	for l: Dictionary in LUGARES:
		var no: Node3D = pontos.get(str(l["missao"]))
		if no == null:
			continue
		var aceita := _aceita(str(l["missao"]))
		if aceita and not bool(no.get_meta("chao_medido")) and j != null and Vector2(j.global_position.x - no.global_position.x, j.global_position.z - no.global_position.z).length() < 80.0:
			_medir_chao(no)
		Marcador.marcar(no, str(l["missao"]), 0.6, aceita and not cena.rodando())


## O chão sob o lugar, por raio de cima (a ilha monta aos poucos: só mede perto do jogador, e só uma vez).
func _medir_chao(no: Node3D) -> void:
	var de := Vector3(no.global_position.x, 90.0, no.global_position.z)
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, de + Vector3.DOWN * 120.0, 1))
	if hit.is_empty():
		return
	no.global_position = hit["position"]
	no.set_meta("chao_medido", true)


func _aceita(missao: String) -> bool:
	return progressao != null and progressao.estado_da_missao(missao) == Missoes.ACEITA


## O lugar ao alcance do jogador com a missão aceita ({} = nenhum).
func ao_alcance() -> Dictionary:
	var j := _jogador()
	if j == null or cena.rodando():
		return {}
	for l: Dictionary in LUGARES:
		var no: Node3D = pontos.get(str(l["missao"]))
		if no != null and _aceita(str(l["missao"])) and bool(no.get_meta("chao_medido")) and no.global_position.distance_to(j.global_position) < ALCANCE:
			return l
	return {}


## Interagível da HUD (`HistoriaHud.ligar_interagivel`).
func dica() -> String:
	var l := ao_alcance()
	return "" if l.is_empty() else str(l["dica"])


func interagir() -> bool:
	var l := ao_alcance()
	if l.is_empty():
		return false
	return realizar(str(l["missao"]))


## Conta o alvo da missão e toca a cena do lugar (sem HUD, em teste, só conta). Devolve true se contou.
func realizar(missao: String) -> bool:
	var l: Dictionary = {}
	for x: Dictionary in LUGARES:
		if x["missao"] == missao:
			l = x
	if l.is_empty() or not _aceita(missao):
		return false
	progressao.contar_abate(str(l["alvo"]))
	var no: Node3D = pontos[missao]
	var planos: Array[Dictionary] = call("_planos_" + str(l["roteiro"]), no.global_position)
	if hud != null and CenaCinematografica.validos(planos):
		cena.tocar(planos, func(_pulou: bool) -> void: _limpar_objetos())
	else:
		_limpar_objetos()
	return true


# ------------------------------------------------------------------ roteiros (cada um devolve os planos e põe os objetos da cena)
func _legenda(falante: String, texto: String) -> Dictionary:
	return {"falante": falante, "texto": texto}


func _planos_tesouro(p: Vector3) -> Array[Dictionary]:
	_objeto(BauTesouros.modelo(), p + Vector3(0.6, 0.0, 0.0), 0.8)
	_luz(p + Vector3(0.6, 0.8, 0.0), Color(1.0, 0.8, 0.3))
	var lista: Array[Dictionary] = [
		{"dur": 3.2, "de": p + Vector3(4, 2.2, 4), "para": p + Vector3(0, 1, 0), "de_fim": p + Vector3(2.5, 1.6, 2.5), "fade_in": 0.5,
			"legenda": _legenda("", "Uma árvore oca, coberta de musgo. Lá dentro, algo brilha.")},
		{"dur": 3.6, "de": p + Vector3(1.6, 0.9, 1.4), "para": p + Vector3(0.6, 0.3, 0),
			"legenda": _legenda("", "Moedas, joias e um bilhete: \"Para o nosso navio. — A & S\".")},
		{"dur": 3.0, "de": p + Vector3(-3, 2.5, 3), "para": p + Vector3(0, 1, 0), "legenda": _legenda("", "O tesouro dos irmãos. Guardado para um sonho.")},
	]
	return lista


func _planos_copos(p: Vector3) -> Array[Dictionary]:
	var arvore := Vector3(CENTRO.x + 65, p.y, CENTRO.y - 75)
	var alto := arvore + Vector3(0, 5.2, 0)
	for k in 3:
		_copo(alto + Vector3(-0.35 + 0.35 * k, 0.0, 1.2))
	var lista: Array[Dictionary] = [
		{"dur": 3.4, "de": p + Vector3(0, 2, 6), "para": alto, "de_fim": p + Vector3(3, 4, 4), "fade_in": 0.5,
			"legenda": _legenda("", "A casa na árvore. Três garotos, uma promessa.")},
		{"dur": 4.2, "de": alto + Vector3(1.6, 0.6, 2.6), "para": alto + Vector3(0, 0, 1.2),
			"legenda": _legenda("", "\"Quando a gente divide o sakê, vira irmão de verdade.\"")},
		{"dur": 3.6, "de": alto + Vector3(-3, 2.5, 5), "para": alto + Vector3(0, 0, 1.2), "de_fim": alto + Vector3(-5, 5, 9),
			"legenda": _legenda("", "Seja qual for o mar, viveremos sem arrependimentos!")},
	]
	return lista


func _planos_sabo(p: Vector3) -> Array[Dictionary]:
	var mar := p + Vector3(0, -p.y + 0.2, -45)
	var inicio := mar + Vector3(-25, 0, 0)
	var destino := mar + Vector3(10, 0, 0)
	var barco := _objeto(_modelo("boat"), inicio, BARQUINHO)
	var sabo: Node3D = null
	if barco != null:
		# A proa do modelo é −Z: girada para +X, aponta na direção da viagem.
		barco.rotation.y = -PI * 0.5
		sabo = _personagem("sabo", SABO_CRIANCA)       # aos 10 anos; a ficha do Sabo no jogo é a do adulto
		if sabo != null:
			sabo.name = "Sabo"
			barco.add_child(sabo)
			sabo.position = Vector3(0, 0.46, 0)          # o piso do barco, no espaço dele
			sabo.scale = Vector3.ONE / BARQUINHO          # o barco encolhe, o menino não
			# O plano da fala está a bombordo; o rosto fica voltado para ele.
			sabo.rotation.y = -PI * 0.5
			# Luz suave acompanhando o barco: o sol pode ficar atrás do Sabo
			# neste plano, tornando o rosto uma silhueta mesmo com a câmera correta.
			var preenchimento := OmniLight3D.new()
			preenchimento.name = "LuzDoSabo"
			preenchimento.light_color = Color(1.0, 0.92, 0.78)
			preenchimento.light_energy = 2.0
			preenchimento.omni_range = 5.0
			barco.add_child(preenchimento)
			preenchimento.position = Vector3(-1.8, 2.5, 0.0)
	_bandeira(barco)
	# O tempo pertence à cena (inclusive avanço acelerado), não a um Tween à parte.
	var primeiro := {"dur": 3.6, "de": p + Vector3(0, 3, 6), "para": mar, "fade_in": 0.6,
		"legenda": _legenda("", "Daqui se vê o mar aberto. Um dia, um barquinho saiu deste porto.")}
	primeiro["atualizar"] = func(t: float, _dur: float) -> void:
		if is_instance_valid(barco):
			barco.global_position = inicio.lerp(destino, clampf(t / 7.5, 0.0, 1.0))
	var segundo := {"dur": 3.9, "de": mar + Vector3(0, 3.0, 6.0), "para": mar + Vector3(0, 1.8, 0),
		"legenda": _legenda("Sabo", "\"Vou ser livre! Vou ser um pirata!\"")}
	segundo["ao_entrar"] = func() -> void:
		if is_instance_valid(barco):
			barco.global_position = inicio.lerp(destino, 3.6 / 7.5)
			_enquadrar_sabo(cena._planos[1], barco, sabo)
	segundo["atualizar"] = func(t: float, _dur: float) -> void:
		if is_instance_valid(barco):
			barco.global_position = inicio.lerp(destino, clampf((3.6 + t) / 7.5, 0.0, 1.0))
			_enquadrar_sabo(cena._planos[1], barco, sabo)
	var lista: Array[Dictionary] = [
		primeiro,
		segundo,
		{"dur": 3.2, "de": p + Vector3(-4, 4, 4), "para": mar, "tremor": 0.04, "legenda": _legenda("", "Um tiro de canhão. E o mar ficou em silêncio."),
			"ao_entrar": func() -> void: _clarao(mar + Vector3(5, 1, 0))},
		{"dur": 3.0, "de": p + Vector3(0, 1.8, 2), "para": mar + Vector3(0, 6, 0), "legenda": _legenda("", "Adeus, Sabo.")},
	]
	return lista


## Plano acompanha o barco em vez de olhar um ponto fixo enquanto ele sai do quadro.
func _enquadrar_sabo(plano: Dictionary, barco: Node3D, sabo: Node3D) -> void:
	var centro := barco.global_position
	plano["de"] = centro + Vector3(0.8, 2.3, 3.4)
	plano["para"] = sabo.global_position + Vector3.UP * 0.85 if is_instance_valid(sabo) else centro + Vector3.UP * 1.5


func _planos_ruivo(p: Vector3) -> Array[Dictionary]:
	var bando := [["mp_shanks", Vector3(-0.8, 0, -0.6)], ["mp_benn_beckman", Vector3(0.8, 0, -0.7)], ["mp_lucky_roux", Vector3(0.9, 0, 0.6)],
		["mp_yasopp", Vector3(-0.9, 0, 0.7)]]
	for b: Array in bando:
		var o := _objeto(_personagem(str(b[0])), p + (b[1] as Vector3) + Vector3(0, 0, -1.0), 1.0)
		if o != null:
			o.look_at(p + Vector3(0, 0, -1.0), Vector3.UP)       # o rosto é −Z: o bando olha para o meio da roda
	var lista: Array[Dictionary] = [
		{"dur": 3.4, "de": p + Vector3(2.4, 1.8, 1.8), "para": p + Vector3(0, 1.0, -1.0), "fade_in": 0.6,
			"legenda": _legenda("Makino", "Era aqui que eles bebiam. O bar inteiro tremia de tanto rir.")},
		{"dur": 4.0, "de": p + Vector3(-1.6, 1.5, 0.8), "para": p + Vector3(-0.8, 1.4, -1.6),
			"legenda": _legenda("Shanks", "\"Este chapéu é muito importante para mim. Me devolva quando virar um grande pirata.\"")},
		{"dur": 3.4, "de": p + Vector3(0, 2.6, 2.6), "para": p + Vector3(0, 1.0, -1.0),
			"legenda": _legenda("Makino", "...E agora é a sua vez de partir.")},
	]
	return lista


# ------------------------------------------------------------------ objetos da cena
func _modelo(id: String) -> Node3D:
	return biblioteca.instanciar(id) if biblioteca != null and biblioteca.tem(id) else null


## Personagem de pé, parado no `idle` e na altura em que nasce no jogo: o corpo próprio dele (`VariantesDeHumanoide`) ou, sem ele, o modelo da biblioteca.
## `corpo` pedido pela cena vale antes da troca de sempre.
func _personagem(id: String, corpo := "") -> Node3D:
	if corpo == "":
		corpo = VariantesDeHumanoide.substituto(id)
	if corpo == "" or not ResourceLoader.exists("res://mapas/modelos/%s.glb" % corpo):
		return _modelo(id)
	var raiz := VariantesDeHumanoide.objeto_de_cena(corpo, true)
	var ficha := DadosEastBlue.ficha_do_modelo(id)
	(raiz.get_child(0) as Node3D).scale = Vector3.ONE * PersonagemMinePiece.escala_do_humanoide(ficha, corpo)
	return raiz


func _objeto(no: Node3D, onde: Vector3, escala: float) -> Node3D:
	if no == null:
		return null
	add_child(no)
	no.global_position = onde
	no.scale = Vector3.ONE * escala
	_objetos.append(no)
	return no


func _luz(onde: Vector3, cor: Color) -> void:
	var l := OmniLight3D.new()
	l.light_color = cor
	l.light_energy = 2.0
	l.omni_range = 4.0
	_objeto(l, onde, 1.0)


func _copo(onde: Vector3) -> void:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.09
	c.bottom_radius = 0.06
	c.height = 0.05
	m.mesh = c
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.62, 0.12, 0.1)
	m.material_override = mat
	_objeto(m, onde, 1.0)


func _bandeira(barco: Node3D) -> void:
	if barco == null:
		return
	var haste := MeshInstance3D.new()
	haste.name = "HasteDaBandeira"
	var madeira := BoxMesh.new()
	madeira.size = Vector3(0.08, 2.2, 0.08)
	haste.mesh = madeira
	var mat_haste := StandardMaterial3D.new()
	mat_haste.albedo_color = Color(0.32, 0.20, 0.12)
	haste.material_override = mat_haste
	barco.add_child(haste)
	haste.position = Vector3(0, 2.25, 1.4)
	var m := MeshInstance3D.new()
	m.name = "Bandeira"
	var q := BoxMesh.new()
	q.size = Vector3(0.05, 0.7, 1.0)
	m.mesh = q
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.06, 0.06, 0.07)
	m.material_override = mat
	barco.add_child(m)
	m.position = Vector3(0, 3.0, 1.9)


func _clarao(onde: Vector3) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.6, 0.25)
	l.light_energy = 8.0
	l.omni_range = 18.0
	_objeto(l, onde, 1.0)
	create_tween().tween_property(l, "light_energy", 0.0, 1.2)
	McVisual.particula(get_tree(), "minecraft:explosion", McVec3.de_godot(onde), 3, 1.0, 0.6, 1.0, 0.0)


func _limpar_objetos() -> void:
	for o in _objetos:
		if is_instance_valid(o):
			o.queue_free()
	_objetos.clear()


func _jogador() -> Node3D:
	return jogador_de.call() if jogador_de.is_valid() else null
