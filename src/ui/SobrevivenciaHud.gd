extends Control
# ============================================================================
#  FOME E SEDE NO CANTO SUPERIOR DIREITO (pedido do dono, 18/11/2026).
#
#  As mesmas barras da vida e da energia (`BarraHud`, 340 × 28, espaço de 10), no espelho delas: fome na linha da vida, sede na linha da
#  energia, margem de 20 px à direita e o mesmo `y` da `VidaEnergiaHud`. Antes eram `ProgressBar`s finas de 14 px com um texto em cima.
#  O ícone de fome do Minecraft some junto (`HudMinecraft` não desenha mais a fileira de comidas).
# ============================================================================
const P := preload("res://src/historia/tripulantes/provisoes.gd")
const LARGURA := VidaEnergiaHud.LARGURA
const MARGEM := VidaEnergiaHud.MARGEM
## 19/12/2026, mockup do dono: fome e sede foram para o painel do jogador; aqui, à direita e EMBAIXO DA BÚSSOLA, ficam os aliados (um cartão cada) e a armadura.
const TOPO := 136.0
const CARTAO := Vector2(108.0, 22.0)
const VAO_DOS_CARTOES := 3.0
## Nível de armadura (18/12/2026): capacete de ferro + os pontos do que está vestido.
const CAPACETE := "res://assets/minecraft_local/item/iron_helmet.png"        # textura local, fora do git
const ALTURA_DA_ARMADURA := 24.0
var progressao: ProgressaoDoPersonagem
var _equipe: Label
var _armadura: Label
var _icone_da_armadura: TextureRect
var _pontos := -1
var _tempo := 0.0
var _fome_texto := ""
var _sede_texto := ""
var _cartoes: Array[Dictionary] = []        # {nome, vida, maxima, nota}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -(LARGURA + MARGEM)
	offset_right = -MARGEM
	offset_top = TOPO
	offset_bottom = TOPO + ALTURA_DA_ARMADURA
	if ToqueHud.ativo():
		# Celular: os botões de golpe ocupam o canto direito; os cartões saem da frente deles.
		offset_left -= 170
		offset_right -= 170
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_equipe = EstiloDaHistoria.rotulo("", EstiloDaHistoria.TEXTO, 13)        # só os avisos de fome e sede
	_equipe.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_equipe.position = Vector2(0.0, ALTURA_DA_ARMADURA)
	_equipe.custom_minimum_size.x = LARGURA
	add_child(_equipe)
	_criar_armadura()
	_atualizar()


func _criar_armadura() -> void:
	if ResourceLoader.exists(CAPACETE):
		_icone_da_armadura = TextureRect.new()
		_icone_da_armadura.name = "CapaceteDeArmadura"
		_icone_da_armadura.texture = load(CAPACETE)
		_icone_da_armadura.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_icone_da_armadura.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_icone_da_armadura.size = Vector2.ONE * ALTURA_DA_ARMADURA
		_icone_da_armadura.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_icone_da_armadura)
	_armadura = Estilo.texto(14, Color(1, 1, 1))
	add_child(_armadura)


func texto_da_armadura() -> String:
	return _armadura.text


func _process(delta: float) -> void:
	visible = not get_parent().is_menu_open()
	_tempo += delta
	if _tempo >= 0.25:
		_tempo = 0
		_atualizar()


func _draw() -> void:
	var y := 0.0
	for c in _cartoes:
		var r := Rect2(Vector2(LARGURA - CARTAO.x, y), CARTAO)
		ArteDoHud.moldura(self, r)
		var face := r.position + Vector2(11.0, CARTAO.y * 0.5)
		draw_circle(face, 8.0, ArteDoHud.OURO)
		draw_circle(face, 7.0, Color(0.55, 0.38, 0.25))
		ArteDoHud.icone(self, "cara", face, 1.5, Color(0.16, 0.09, 0.05))
		ArteDoHud.texto(self, r.position + Vector2(22.0, 11.0), str(c.nome), 10, Color.WHITE, CARTAO.x - 26.0)
		var barra := Rect2(r.position + Vector2(22.0, 13.0), Vector2(CARTAO.x - 27.0, 6.0))
		draw_rect(barra, Color(0, 0, 0, 0.75))
		draw_rect(Rect2(barra.position, Vector2(barra.size.x * clampf(float(c.vida) / maxf(float(c.maxima), 1.0), 0.0, 1.0), barra.size.y)), ArteDoHud.VIDA)
		var escrito := str(c.nota) if not str(c.nota).is_empty() else "%d/%d" % [c.vida, c.maxima]
		ArteDoHud.texto(self, barra.position + Vector2(0.0, 6.0), escrito, 8, Color.WHITE, barra.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		y += CARTAO.y + VAO_DOS_CARTOES


func _atualizar() -> void:
	if progressao == null: return
	var d := P.estado(progressao)
	var pontos := progressao.pontos_de_armadura()
	if pontos != _pontos:
		_pontos = pontos
		_armadura.text = "ARMADURA  %d" % pontos
	var fome := ceili(d.fome)
	var sede := ceili(d.sede)
	_fome_texto = "FOME  %d / %d" % [fome, int(P.FOME_MAX)]
	_sede_texto = "SEDE  %d / %d" % [sede, int(P.SEDE_MAX)]
	var painel := get_parent().get_node_or_null("VidaEnergia") as VidaEnergiaHud
	if painel != null:
		painel.sobrevivencia(fome, int(P.FOME_MAX), sede, int(P.SEDE_MAX))
	var cartoes: Array[Dictionary] = []
	var sistema := get_tree().get_first_node_in_group("sobrevivencia_historia")
	var feitos := {}
	for id in d.vagas:
		if not d.membros.has(id): continue
		var m: Dictionary = d.membros[id]
		feitos[id] = true
		var nota := ""
		if sistema != null and sistema.caidos.has(id):
			nota = "volta em %d s" % ceili(sistema.caidos[id].resta)        # cronômetro de quem caiu (18/12/2026)
		elif bool(m.get("morto", false)) and m.has("volta_em"):
			nota = "volta em %d s" % ceili(m.volta_em)
		cartoes.append({"nome": "N%d %s" % [progressao.nivel, Tripulacao.aliado(progressao, null, id).get("nome", id)], "vida": 0 if not nota.is_empty() else ceili(m.vida), "maxima": ceili(m.vida_max), "nota": nota})
	for id in d.membros:                                               # quem morreu e saiu da vaga também mostra a volta
		if not feitos.has(id) and bool(d.membros[id].get("morto", false)) and d.membros[id].has("volta_em"):
			cartoes.append({"nome": "N%d %s" % [progressao.nivel, Tripulacao.aliado(progressao, null, id).get("nome", id)], "vida": 0, "maxima": 1, "nota": "volta em %d s" % ceili(d.membros[id].volta_em)})
	var aviso := ""
	if float(d.fome) <= 0: aviso = "Sem comida: regeneração interrompida\n"
	if float(d.sede) <= 75: aviso += "Beba água potável!"
	_equipe.text = aviso
	var y := cartoes.size() * (CARTAO.y + VAO_DOS_CARTOES)
	var x := LARGURA - _armadura.get_minimum_size().x - ALTURA_DA_ARMADURA - 4.0
	if _icone_da_armadura != null:
		_icone_da_armadura.position = Vector2(x - 6.0, y)
	_armadura.position = Vector2(x + ALTURA_DA_ARMADURA, y + 2.0)
	_equipe.position = Vector2(0.0, y + ALTURA_DA_ARMADURA + 2.0)
	offset_bottom = offset_top + y + ALTURA_DA_ARMADURA
	if cartoes != _cartoes:
		_cartoes = cartoes
		queue_redraw()


func texto_da_fome() -> String:
	return _fome_texto


func texto_da_sede() -> String:
	return _sede_texto
