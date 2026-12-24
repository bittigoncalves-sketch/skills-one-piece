class_name MenuDeComportamento
extends PanelContainer
## A aba COMPANHEIROS da central do M (era a tecla B): a central da tripulação. O nome da classe conserva referências/layouts antigos.
signal escolheu(pet: Node, modo: StringName)
const ID_DO_LAYOUT := "pets"
const P := preload("res://src/historia/tripulantes/provisoes.gd")
const Celula := preload("res://src/ui/celula_tripulacao.gd")
const Categorias := preload("res://src/historia/tripulantes/categorias.gd")
const C := preload("res://src/historia/tripulantes/companheiros.gd")
var pet: Node
var progressao: ProgressaoDoPersonagem
var sistema: Node
var _coluna: VBoxContainer
var _lista: GridContainer
var _convites: HFlowContainer
var _cartoes := {}                 # id → {"no", "status", "vida", "modos"}: os cards são reaproveitados, só o conteúdo muda
var _vagas: HBoxContainer
var _resumo: Label
var _deposito: SpinBox
var _selecionado := ""
var _tempo := 0.0
## Hospedado pela `CentralDeJanelas` (ver `embutir`).
var embutido := false
var _cabeca: Control

func _ready() -> void:
	add_theme_stylebox_override("panel", EstiloDaHistoria.painel())
	custom_minimum_size = Vector2(900, 0)
	_coluna = VBoxContainer.new()
	_coluna.add_theme_constant_override("separation", 10)
	add_child(_coluna)
	_cabeca = EstiloDaHistoria.cabeca("TRIPULAÇÃO", ["M", "ESC"] as Array[String])
	_coluna.add_child(_cabeca)
	_resumo = EstiloDaHistoria.rotulo("", EstiloDaHistoria.TEXTO, 16)
	_resumo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART      # textos longos quebram: a aba tem a largura das outras (17/12/2026)
	_coluna.add_child(_resumo)
	_vagas = HBoxContainer.new()
	_vagas.add_theme_constant_override("separation", 8)
	_coluna.add_child(_vagas)
	var dica := EstiloDaHistoria.rotulo("Arraste um membro para um cargo. Ou selecione na lista e clique no +. Clique em um cargo ocupado para recolher.", EstiloDaHistoria.TEXTO_2, 12)
	dica.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_coluna.add_child(dica)
	var suprimentos := HFlowContainer.new()
	_coluna.add_child(suprimentos)
	_deposito = SpinBox.new()
	_deposito.min_value = 1
	_deposito.max_value = 1000000
	_deposito.value = 20
	_deposito.custom_minimum_size.x = 100
	suprimentos.add_child(_deposito)
	suprimentos.add_child(EstiloDaHistoria.botao("Depositar", func(): P.depositar(progressao, int(_deposito.value))))
	var comandos := HBoxContainer.new()
	_coluna.add_child(comandos)
	comandos.add_child(EstiloDaHistoria.rotulo("Comandante", EstiloDaHistoria.TEXTO_2, 14))
	var alinhamento := OptionButton.new()
	for a in ["Amigável", "Neutro", "Maligno"]: alinhamento.add_item(a)
	alinhamento.select(1)
	alinhamento.item_selected.connect(func(i: int):
		P.estado(progressao).alinhamento = ["amigavel", "neutro", "maligno"][i]
		progressao.mudou.emit())
	alinhamento.name = "Alinhamento"
	comandos.add_child(alinhamento)
	var politica := OptionButton.new()
	for a in ["Roubar NPCs", "Matar NPCs", "Escravizar NPCs"]: politica.add_item(a)
	politica.item_selected.connect(func(i: int):
		P.estado(progressao).politica = ["roubar", "matar", "escravizar"][i]
		progressao.mudou.emit())
	politica.name = "Politica"
	comandos.add_child(politica)
	var legenda := EstiloDaHistoria.rotulo("Sem comandante: defender. Amigável: acompanhar. Neutro: combater inimigos.", EstiloDaHistoria.TEXTO_3, 12)
	legenda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legenda.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	comandos.add_child(legenda)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = 250
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_coluna.add_child(scroll)
	var rolagem := VBoxContainer.new()
	rolagem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.add_theme_constant_override("separation", 10)
	scroll.add_child(rolagem)
	_lista = GridContainer.new()
	_lista.columns = 4
	_lista.add_theme_constant_override("h_separation", 10)
	_lista.add_theme_constant_override("v_separation", 10)
	rolagem.add_child(_lista)
	rolagem.add_child(EstiloDaHistoria.rotulo("Disponíveis para entrar na tripulação", EstiloDaHistoria.DOURADO, 14))
	_convites = HFlowContainer.new()
	rolagem.add_child(_convites)

func ligar(prog: ProgressaoDoPersonagem, controle: Node) -> void:
	progressao = prog
	sistema = controle
	prog.mudou.connect(func(): atualizar.call_deferred())

func abrir_tripulacao() -> void:
	visible = true
	atualizar()
	if embutido:
		return
	reset_size()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	# Em janela pequena a UI inteira continua acessível, sem recortar as seis vagas.
	scale = Vector2.ONE * minf(1, (get_viewport_rect().size.x - 24) / 900)

## A central dá moldura, título (as abas), tamanho e posição; fica só a margem do conteúdo.
func embutir() -> void:
	embutido = true
	var st := StyleBoxEmpty.new()
	st.content_margin_left = 24
	st.content_margin_right = 24
	st.content_margin_top = 14
	st.content_margin_bottom = 20
	add_theme_stylebox_override("panel", st)
	custom_minimum_size = Vector2.ZERO
	_cabeca.visible = false


func abrir(alvo: Node) -> void:
	pet = alvo
	abrir_tripulacao()

func escolher(indice: int) -> void:
	if is_instance_valid(pet) and indice >= 0 and indice < ModoDoPet.ORDEM.size():
		pet.call("definir_modo", ModoDoPet.ORDEM[indice])
		escolheu.emit(pet, ModoDoPet.ORDEM[indice])

func _limpar(no: Node) -> void:
	for c in no.get_children():
		no.remove_child(c)
		c.queue_free()

func atualizar() -> void:
	if not visible or progressao == null or _lista == null: return
	var d := P.estado(progressao)
	_limpar(_vagas)
	_limpar(_convites)
	var alinhamento := find_child("Alinhamento", true, false) as OptionButton
	alinhamento.select(maxi(0, ["amigavel", "neutro", "maligno"].find(d.alinhamento)))
	var politica := find_child("Politica", true, false) as OptionButton
	politica.select(maxi(0, ["roubar", "matar", "escravizar"].find(d.get("politica", "roubar"))))
	for i in P.CARGOS.size():
		var coluna := VBoxContainer.new()
		coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_vagas.add_child(coluna)
		var cargo := EstiloDaHistoria.rotulo(P.CARGOS[i], EstiloDaHistoria.TEXTO, 13)
		cargo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cargo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		coluna.add_child(cargo)
		var b := Celula.new()
		b.aceita = true
		b.custom_minimum_size = Vector2(130, 88)
		b.membro_id = str(d.vagas[i])
		b.text = "+" if b.membro_id.is_empty() else _nome(b.membro_id)
		b.clip_text = true
		b.add_theme_font_size_override("font_size", 36 if b.membro_id.is_empty() else 16)
		for cor in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(cor, Color.BLACK)
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color(0.57, 0.59, 0.61)
		for estado in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(estado, estilo)
		coluna.add_child(b)
		b.recebeu.connect(func(id: String): P.atribuir(progressao, id, i))
		b.pressed.connect(func():
			if not _selecionado.is_empty():
				P.atribuir(progressao, _selecionado, i)
				_selecionado = ""
			else:
				d.vagas[i] = ""
				progressao.mudou.emit())
	for membro: String in _cartoes.keys():
		if not d.membros.has(membro):
			(_cartoes[membro].no as Node).queue_free()
			_lista.remove_child(_cartoes[membro].no)
			_cartoes.erase(membro)
	for id in d.membros:
		var membro := str(id)
		if not _cartoes.has(membro):
			_cartoes[membro] = _criar_cartao(membro)
		var modos: OptionButton = _cartoes[membro].modos
		if modos != null:
			modos.select(maxi(0, ModoDoPet.ORDEM.find(progressao.modo_do_pet(membro))))
			modos.disabled = P.tem_cargo(progressao, 4)
	for a in Tripulacao.disponiveis(progressao):
		if d.membros.has(a.id): continue
		var id := str(a.id)
		var b := EstiloDaHistoria.botao("+ " + str(a.nome), func(): P.adicionar(progressao, id))
		b.disabled = d.membros.size() >= P.MAX_MEMBROS
		_convites.add_child(b)
	_atualizar_status()


## Um card por companheiro: retrato de inicial, nome (arrastável para um cargo), situação, barra de vida, comportamento e remover.
func _criar_cartao(membro: String) -> Dictionary:
	var humano := Tripulacao.e_humano(membro)
	var cor := Color("#3b6ea8") if humano else Color("#4f8a4a")
	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(202, 0)
	var moldura := StyleBoxFlat.new()
	moldura.bg_color = Color(0.09, 0.11, 0.15, 0.92)
	moldura.border_color = cor
	moldura.set_border_width_all(2)
	moldura.set_corner_radius_all(6)
	moldura.set_content_margin_all(8)
	painel.add_theme_stylebox_override("panel", moldura)
	_lista.add_child(painel)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 5)
	painel.add_child(caixa)
	var quadro := PanelContainer.new()
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = cor.darkened(0.35)
	fundo.set_corner_radius_all(4)
	quadro.add_theme_stylebox_override("panel", fundo)
	quadro.add_child(_foto(membro))
	caixa.add_child(quadro)
	var nome := Celula.new()
	nome.membro_id = membro
	nome.text = _nome(membro)
	nome.clip_text = true
	nome.pressed.connect(func(): _selecionado = membro; _resumo.text = "Selecionado: %s. Clique no + do cargo." % _nome(membro))
	caixa.add_child(nome)
	var status := EstiloDaHistoria.rotulo("", EstiloDaHistoria.TEXTO_2, 12)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa.add_child(status)
	var vida := ProgressBar.new()
	vida.show_percentage = false
	vida.custom_minimum_size.y = 8
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = Color("#d24b45")
	vida.add_theme_stylebox_override("fill", cheio)
	caixa.add_child(vida)
	var ficha := EstiloDaHistoria.rotulo("", EstiloDaHistoria.TEXTO, 12)
	ficha.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ficha.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa.add_child(ficha)
	var seguir := EstiloDaHistoria.botao("Seguir", func():
		var porao := get_tree().get_first_node_in_group("porao_do_navio")
		if not bool(C.dados(progressao, membro).get("segue", false)) and porao != null and not porao.pode_chamar():
			_resumo.text = "Os que ficaram estão no navio: chame-os a bordo ou pelo porão."
			return
		var motivo := C.definir_segue(progressao, membro, not bool(C.dados(progressao, membro).get("segue", false)))
		if not motivo.is_empty(): _resumo.text = motivo)
	caixa.add_child(seguir)
	var dar := MenuButton.new()
	dar.text = "Dar item ▾"
	dar.flat = false
	dar.about_to_popup.connect(func(): _listar_itens(dar.get_popup(), membro))
	dar.get_popup().id_pressed.connect(func(i: int):
		var item := str(dar.get_popup().get_item_metadata(dar.get_popup().get_item_index(i)))
		if item.is_empty(): C.recolher_itens(progressao, membro)
		else: C.equipar(progressao, membro, item))
	caixa.add_child(dar)
	var modos: OptionButton = null
	if not humano:
		modos = OptionButton.new()
		for m in ModoDoPet.ORDEM: modos.add_item(ModoDoPet.nome(m))
		modos.item_selected.connect(func(i: int):
			progressao.definir_modo_do_pet(membro, ModoDoPet.ORDEM[i])
			var corpo: Node = sistema.corpos.get(membro) if is_instance_valid(sistema) else null
			if is_instance_valid(corpo): corpo.call("definir_modo", ModoDoPet.ORDEM[i]))
		caixa.add_child(modos)
	caixa.add_child(EstiloDaHistoria.botao("Remover", func():
		var d := P.estado(progressao)
		for v in d.vagas.size():
			if d.vagas[v] == membro: d.vagas[v] = ""
		d.historico_membros[membro] = d.membros[membro].duplicate(true)
		d.membros.erase(membro)
		progressao.mudou.emit()))
	return {"no": painel, "status": status, "vida": vida, "modos": modos, "ficha": ficha, "seguir": seguir}


const LADO_DA_FOTO := 112
const ALTURA_DO_HUMANO := 1.9


## O retrato do companheiro: o modelo dele parado, de frente (18/12/2026). Sem renderizador (testes) o quadro fica vazio.
func _foto(membro: String) -> Control:
	var alvo := Control.new()
	alvo.name = "Foto"
	alvo.custom_minimum_size = Vector2(LADO_DA_FOTO, LADO_DA_FOTO)
	alvo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var bib := MapaMontador.biblioteca_em_uso()
	var modelo: Node3D = null
	if Tripulacao.e_humano(membro):
		var tripulante := Tripulacao.tripulante_de(membro)
		var humano := TripulanteHumano.new()
		humano.montar(tripulante, bib, Tripulacao.ficha_recrutada(progressao, tripulante))
		humano.scale = Vector3.ONE / ALTURA_DO_HUMANO
		modelo = humano
	else:
		modelo = Tripulacao.modelo_de_vitrine(progressao.especie_do_pet(membro), bib)
	if modelo == null:
		return alvo
	for rotulo in modelo.find_children("*", "Label3D", true, false):
		(rotulo as Label3D).visible = false
	var vitrine := JanelaDaTripulacao.Vitrine.new()
	vitrine.montar_modelo(modelo, LADO_DA_FOTO)
	vitrine.set_anchors_preset(Control.PRESET_FULL_RECT)
	alvo.add_child(vitrine)
	return alvo


## O que o jogador tem na mochila e o companheiro pode vestir ou empunhar.
func _listar_itens(menu: PopupMenu, membro: String) -> void:
	menu.clear()
	var vistos := {}
	for i in range(InventarioMinecraft.MOCHILA_INI, InventarioMinecraft.TOTAL):
		var item := InventarioMinecraft.id_de(progressao.inventario.pilha(i))
		if item.is_empty() or vistos.has(item) or (RegrasDeItens.peca_de_armadura(item) < 0 and not C.e_arma(item)):
			continue
		vistos[item] = true
		menu.add_item(RegrasDeItens.nome(item), vistos.size())
		menu.set_item_metadata(menu.item_count - 1, item)
	menu.add_item("Pegar de volta o que ele usa", 0)
	menu.set_item_metadata(menu.item_count - 1, "")


func _process(delta: float) -> void:
	_tempo += delta
	if visible and _tempo >= 0.25:
		_tempo = 0
		_atualizar_status()

## "Pão 2 · Maçã 1 · Água potável 5": só o que há no estoque (a lista cresce com `Provisoes.ITENS`).
func _estoque_em_texto(d: Dictionary) -> String:
	var partes: PackedStringArray = []
	for id in P.ITENS:
		var n := int(d.estoque.get(id, 0))
		if n > 0: partes.append("%s %d" % [P.ITENS[id].nome, n])
	return " · ".join(partes) if not partes.is_empty() else "Sem provisões no estoque"

func _atualizar_status() -> void:
	if progressao == null: return
	var d := P.estado(progressao)
	var necessidade: Dictionary = sistema.necessidades() if is_instance_valid(sistema) else {"total": 0}
	_resumo.text = "%d/16 membros · Fome %d/200 · Sede %d/300 · %d moedas · Reserva %d · Necessidade %d\n%s" % [d.membros.size(), ceili(d.fome), ceili(d.sede), progressao.ouro, d.reserva, necessidade.total, _estoque_em_texto(d)]
	for id in _cartoes:
		if not d.membros.has(id): continue
		var m: Dictionary = d.membros[id]
		_cartoes[id].vida.max_value = maxf(1.0, float(m.vida_max))
		_cartoes[id].vida.value = float(m.vida)
		var c := C.dados(progressao, id)
		var golpes: PackedStringArray = []
		for g: Array in C.CLASSES[c.classe].golpes: golpes.append(str(g[0]))
		var usa: PackedStringArray = []
		if not str(c.arma).is_empty(): usa.append(RegrasDeItens.nome(c.arma))
		for peca in c.armadura.values(): usa.append(RegrasDeItens.nome(peca))
		if c.comida > 0: usa.append("%d refeição" % c.comida)
		_cartoes[id].ficha.text = "%s\nLealdade %d · %d moedas\n%s\n%s" % [C.CLASSES[c.classe].nome, int(c.lealdade), c.dinheiro, ", ".join(golpes), ", ".join(usa) if not usa.is_empty() else "sem equipamento"]
		_cartoes[id].ficha.text += "\n" + Categorias.resumo(progressao, MapaMontador.biblioteca_em_uso(), id)      # o que ele consegue fazer
		_cartoes[id].ficha.tooltip_text = str(C.CLASSES[c.classe].efeito)
		_cartoes[id].seguir.text = "Ficar no navio" if bool(c.segue) else "Seguir você"
		_cartoes[id].status.text = "Nível %d · %s · Vida %d/%d" % [C.nivel(progressao), "Morto" if bool(m.get("morto", false)) else ("Com você" if bool(m.get("segue", false)) else "No navio"), ceili(m.vida), ceili(m.vida_max)]

func _nome(id: String) -> String:
	return str(Tripulacao.aliado(progressao, null, id).get("nome", id))
