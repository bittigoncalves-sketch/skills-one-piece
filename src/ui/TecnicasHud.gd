class_name TecnicasHud
extends Control
# ============================================================================
#  AS TÉCNICAS DO ITEM ATIVO NA TELA — Modo História (22/09/2026).
#
#  Uma linha por tecla da FICHA do modo (`PerfilDeFrutas`), com nome, recarga e
#  custo de energia. A espada usa a mesma janela, com Z e o estado do giro.
#
#  03/10/2026 (pedido do dono): é o MENU da fruta — só aparece com a fruta ATIVA na
#  barra de itens e mostra, de cada técnica, o tempo que ela leva para recarregar se
#  for usada ("recarga 6 s"); usada, a contagem regressiva; sem energia, o custo.
#
#  Por que não a `SkillBar` da arena: ela desenha os quatro slots fixos Z/X/C/V a
#  partir do `SkillSystem`, e o kit da história vem do perfil (hoje Z, X, C e F —
#  sem V). Adaptá-la mexeria no HUD da arena para ganhar nada. GATILHO: se a
#  história ganhar barra de técnicas igual à da arena, juntar as duas.
#
#  Lê o corpo a cada quadro, como as barras de vida/energia: recarga e energia
#  mudam por caminhos demais para valer um sinal de cada.
#
#  ⚠️ Não cita `Player`: quem entrega o corpo é a `HistoriaHud` (um script de teste
#  que cite o Player antes dos autoloads o envenena no cache).
# ============================================================================

## HUD compacto (18/12/2026, mockup do dono): faixas em bico, sem painel de fundo. A largura
## acompanha o maior nome, entre os dois limites (antes: caixa fixa de 440 px acima da barra de itens).
const LARGURA_MINIMA := 200.0
const LARGURA_MAXIMA := 280.0
const ALTURA_DA_LINHA := LinhaDeTecnica.ALTURA
const VAO := 4.0
const ALTURA_DO_TITULO := 24.0
const LARGURA_DO_SELO := 46.0   # reserva do "2,4 s"; textos maiores encolhem o nome
const MARGEM := 16.0
const TAMANHO_DO_NOME := 15
## Editor de janelas (05/10/2026): o id desta janela no layout salvo.
const ID_DO_LAYOUT := "tecnicas"

var _titulo: Label
var _linhas := {}   # slot → {faixa, nome, estado, selo, tecla, cadeado}
var _largura := LARGURA_MINIMA
var _largura_do_titulo := 0.0
var _icone: Texture2D = null
var _fruta := ""
var _ultimo := {}   # slot → último estado desenhado: `add_theme_color_override` a cada quadro refaz o tema do Label (medido 02/12/2026: ~2 ms por linha na GPU real)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	visible = false


## Mostra as técnicas de `jogador` (nulo, sem fruta ou sem perfil = escondido).
## `fruta_ativa` = a fruta é o item ativo da barra (sem ela, o menu some).
func atualizar(jogador: Node, fruta_ativa := true) -> void:
	var perfil: PerfilDeFrutas = jogador.perfil_de_frutas if jogador != null and is_instance_valid(jogador) else null
	visible = fruta_ativa and perfil != null and not perfil.slots().is_empty()
	if not visible:
		return
	if perfil.fruta != _fruta:
		_montar(perfil)
	for slot in _linhas:
		_bloquear_linha(slot, false)
		if slot == "F" and perfil.fruta == "hie_hie":
			var estado_bici: Label = _linhas[slot]["estado"]
			var montado: bool = jogador.get_meta("bicicleta_gelo", false)
			estado_bici.text = "F para desmontar" if montado else "F para montar"
			_situacao("F", "ativa" if montado else "")
			continue
		if perfil.fruta == "tori_tori_phoenix" and slot in ["Z", "F"]:
			var fenix: Node = jogador.get_node_or_null("Phoenix")
			var situacao: Label = _linhas[slot]["estado"]
			if fenix != null and slot == "F":
				situacao.text = "F: pousar · %.0fs" % fenix.voo if fenix.voo > 0 else ("F: decolar" if fenix.transformado else "use Z primeiro")
				_situacao("F", "%.0f s" % fenix.voo if fenix.voo > 0 else "", not fenix.transformado)
				continue
			if fenix != null and fenix.transformado:
				situacao.text = "Z: reverter"
				_situacao("Z", "ativa")
				continue
		var t := perfil.tecnica(slot)
		var recarga := float(jogador.get("_fruit_cooldowns").get(slot, 0.0)) if jogador.get("_fruit_cooldowns") != null else 0.0
		# O custo vem do corpo (`custo_de_energia_do_cast`, a fonte única): no Kit do Builder
		# a ficha guarda uma FRAÇÃO, e o número de verdade depende da energia máxima.
		var custo: float = jogador.custo_de_energia_do_cast(slot) if jogador.has_method("custo_de_energia_do_cast") else (t.custo_de_energia if t != null else 0.0)
		# Tecla sem ficha (o F do Builder): a recarga é a do corpo.
		var recarga_total: float = t.recarga if t != null else (jogador.recarga_do_cast(slot) if jogador.has_method("recarga_do_cast") else 0.0)
		_estado_da_linha(slot, {"recarga": recarga, "recarga_total": recarga_total, "custo": custo,
			"sem_energia": float(jogador.energy) + 0.001 < custo,
			"bloqueada": custo > float(jogador.max_energy) + 0.001}, "recarga %s s" % _segundos(recarga_total))


func atualizar_espada(girando: bool, jogador: Node = null) -> void:
	visible = true
	if _fruta != "espada":
		_montar_linhas("espada", "Espada", {"Z": "Giro cortante"})
	var estado: Label = _linhas["Z"]["estado"]
	estado.text = "imune · Z cancela" if girando else "Z para girar"
	estado.add_theme_color_override("font_color", Estilo.AVISO if girando else Estilo.LIGADO)
	var custo: float = preload("res://src/historia/equipamentos/giro_da_espada.gd").CUSTO
	var bloqueada := jogador != null and not girando and float(jogador.get("max_energy")) < custo
	_bloquear_linha("Z", bloqueada)
	var sem_energia := jogador != null and not girando and float(jogador.get("energy")) < custo
	if bloqueada: estado.text = "requer %s ⚡" % _segundos(custo)
	elif sem_energia: estado.text = "sem energia (%s ⚡)" % _segundos(custo)
	_situacao("Z", "%s ⚡" % _segundos(custo) if bloqueada or sem_energia else ("ativo" if girando else ""), bloqueada or sem_energia)


## Machado na mão (17/10/2026): Z (arremesso) e X (corte), com recarga e energia como nas frutas.
func atualizar_machado(habilidades: HabilidadesDoMachado) -> void:
	visible = true
	if _fruta != "machado":
		_montar_linhas("machado", "Machado", HabilidadesDoMachado.NOMES)
	for slot in _linhas:
		var e: Dictionary = habilidades.estado_da_tecla(slot)
		_estado_da_linha(slot, e, "recarga %s s" % _segundos(float(e["recarga_total"])))


## Lâminas EF de madeira (21/11/2026): Z Corte, X Meia-lua. Mesma leitura do machado.
func atualizar_lamina(habilidades, chave := "lamina", titulo := "Lâmina de madeira", nomes: Dictionary = HabilidadesDaLamina.NOMES) -> void:
	visible = true
	if _fruta != chave:
		_montar_linhas(chave, titulo, nomes)
	for slot in _linhas:
		var e: Dictionary = habilidades.estado_da_tecla(slot)
		_estado_da_linha(slot, e, "recarga %s s" % _segundos(float(e["recarga_total"])))


## Goro Goro (Mine Piece), 18/10/2026: uma linha por técnica do ciclo do R; a selecionada
## leva [Z]. A recarga do mod é GLOBAL — usada uma, todas esperam.
func atualizar_goro_mine_piece(goro: GoroGoroMinePiece) -> void:
	atualizar_mine_piece(goro, GoroGoroMinePiece.ID, GoroGoroMinePiece.NOME)


func atualizar_mine_piece(goro: Node, fruta_id: String, nome_fruta: String) -> void:
	visible = true
	var estados: Array = goro.estado_das_tecnicas()
	# Duas técnicas com o MESMO nome (a Pika tem dois "Yasakani Sacred Jewel", 24 e 29) colapsavam numa linha só: a chave leva a tecla.
	var repetidos := {}
	for e in estados:
		repetidos[e.nome] = int(repetidos.get(e.nome, 0)) + 1
	var chaves: Array = []
	var nomes := {}
	for e in estados:
		var chave: String = str(e.nome) if int(repetidos[e.nome]) == 1 else "%s (%s)" % [e.nome, str(e.get("tecla", ""))]
		chaves.append(chave)
		nomes[chave] = chave
	# Bicicleta de gelo (F) é da Hie Hie na história (27/11/2026: a Hie nova mora no fluxo do mod, que lista só as 4 técnicas).
	var com_bicicleta := fruta_id == "hie_hie"
	if com_bicicleta:
		nomes["F"] = "Bicicleta de gelo"
	var direta: bool = goro.has_method("tem_teclas_diretas") and goro.tem_teclas_diretas()
	var sufixo := "" if direta else "  ·  R troca"
	if _fruta != fruta_id or nomes.keys() != _linhas.keys():
		_montar_linhas(fruta_id, nome_fruta + sufixo, nomes)
	var avisos: String = goro.avisos()
	_escrever_titulo("%s%s%s" % [nome_fruta, sufixo, ("  ·  " + avisos) if not avisos.is_empty() else ""])
	for indice in estados.size():
		var e: Dictionary = estados[indice]
		var linha: Dictionary = _linhas[chaves[indice]]
		var tecla := str(e.get("tecla", ""))
		if tecla == "CLIQUE":
			tecla = "M1"
		elif tecla.is_empty():
			tecla = "Z" if e.selecionada else "·"
		if linha.tecla.text != tecla:
			linha.tecla.text = tecla
		_estado_da_linha(chaves[indice], e, "%s ⚡ · recarga %s s" % [_segundos(float(e.custo)), _segundos(float(e.recarga_total))],
			bool(e.selecionada), str(e.get("requisito", "")))
	if com_bicicleta and _linhas.has("F"):
		var linha_f: Dictionary = _linhas["F"]
		var dono: Node = goro.get("ator")
		var montado: bool = dono != null and dono.get_meta("bicicleta_gelo", false)
		_bloquear_linha("F", false)
		linha_f.tecla.text = "F"
		linha_f.estado.text = "F para desmontar" if montado else "F para montar"
		_situacao("F", "ativa" if montado else "")


func texto_da_linha(slot: String) -> String:
	if not _linhas.has(slot):
		return ""
	return "%s %s" % [(_linhas[slot]["nome"] as Label).text, (_linhas[slot]["estado"] as Label).text]


func slots_na_tela() -> Array:
	return _linhas.keys()


## "6" para 6,0 e "7,5" para 7,5 (vírgula, como o resto da HUD).
static func _segundos(v: float) -> String:
	if absf(v - roundf(v)) < 0.05:
		return str(roundi(v))
	return ("%.1f" % v).replace(".", ",")


func _montar(perfil: PerfilDeFrutas) -> void:
	var nomes := {}
	for slot in perfil.slots():
		nomes[slot] = perfil.tecnica(slot).nome
	# Tecla F do Builder (o voo da Pika refeita, 07/10/2026): não está na ficha. Só se a
	# fruta TEM skill no F (17/10/2026: fruta do Builder sem F mostrava a linha "[F] F").
	if not nomes.has("F") and KitDoBuilder.pelo_builder(perfil.fruta, "F") and KitDoBuilder.tem("F", perfil.fruta):
		nomes["F"] = KitDoBuilder.nome_da_tecla("F", perfil.fruta)
	if perfil.fruta == "hie_hie": nomes["F"] = "Bicicleta de gelo"
	_montar_linhas(perfil.fruta, PerfilDeFrutas.nome_da_fruta(perfil.fruta), nomes)


func _montar_linhas(id: String, titulo_texto: String, nomes: Dictionary) -> void:
	_ultimo.clear()
	for filho in get_children():
		remove_child(filho)
		filho.queue_free()
	_linhas.clear()
	_fruta = id
	var luta := id == CatalogoFrutasMinePiece.LUTA
	var fonte := ThemeDB.fallback_font   # nomes em fonte lisa, como no mockup; o título segue a fonte do tema
	var exibidos := {}
	var maior := 0.0
	for slot in nomes:
		exibidos[slot] = "Sequência" if luta and str(nomes[slot]) == "Sequência de socos" else str(nomes[slot])
		maior = maxf(maior, fonte.get_string_size(exibidos[slot], HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANHO_DO_NOME).x)
	_largura = clampf(ceilf(LinhaDeTecnica.X_DO_NOME + maior + LARGURA_DO_SELO + LinhaDeTecnica.BICO + 4.0), LARGURA_MINIMA, LARGURA_MAXIMA)
	var altura := ALTURA_DO_TITULO + (ALTURA_DA_LINHA + VAO) * nomes.size()
	# Âncora no canto inferior esquerdo e OFFSETS a partir dela. `position` aqui é no
	# espaço do pai (a CanvasLayer): y negativo punha o painel ACIMA do topo da tela —
	# a HUD de técnicas ficou invisível de 22/09 a 03/10/2026 (docs/erros.md).
	set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	offset_left = MARGEM
	offset_right = MARGEM + _largura
	# Vai até o rodapé: estreito o bastante para ficar à esquerda da barra de itens (base 1280 px).
	offset_top = -altura - MARGEM
	offset_bottom = -MARGEM
	var titulo := _rotulo("", 14, Estilo.AVISO)
	titulo.name = "Titulo"
	_titulo = titulo
	titulo.position = Vector2(24.0, 0.0)
	add_child(titulo)
	_escrever_titulo(titulo_texto)
	var y := ALTURA_DO_TITULO
	var indice := 0
	for slot in nomes:
		var faixa := LinhaDeTecnica.new()
		faixa.position = Vector2(0, y)
		faixa.size = Vector2(_largura, ALTURA_DA_LINHA)
		faixa.icone = _icone
		if luta and indice < 3:
			faixa.glifo = ["soco", "soco_pesado", "sequencia"][indice]
		add_child(faixa)
		# Chave longa (nome do golpe) não entra: o Label cresceria e não voltaria a encolher.
		var tecla := _rotulo(str(slot) if str(slot).length() <= 2 else "", 14, Color(1, 1, 1))
		tecla.position = Vector2(LinhaDeTecnica.X_DA_TECLA, y)
		tecla.size = Vector2(LinhaDeTecnica.LADO_DA_TECLA, ALTURA_DA_LINHA)
		tecla.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tecla.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tecla.add_theme_font_override("font", fonte)
		add_child(tecla)
		var nome := _rotulo(exibidos[slot], TAMANHO_DO_NOME, Color(1, 1, 1))
		nome.position = Vector2(LinhaDeTecnica.X_DO_NOME, y)
		nome.size = Vector2(_largura - LinhaDeTecnica.X_DO_NOME - LinhaDeTecnica.BICO, ALTURA_DA_LINHA)
		nome.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nome.add_theme_font_override("font", fonte)
		nome.clip_text = true
		nome.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS   # nome longo vira "Ice Block: Pheas…", não é cortado seco
		add_child(nome)
		var estado := _rotulo("", 13, Estilo.LIGADO)   # texto completo, fora da tela (lido por `texto_da_linha`)
		estado.visible = false
		add_child(estado)
		var selo := _rotulo("", 13, Color(1, 1, 1))   # o pouco que aparece à direita
		selo.position = Vector2(_largura - LinhaDeTecnica.BICO - LARGURA_DO_SELO - 2.0, y)
		selo.size = Vector2(LARGURA_DO_SELO, ALTURA_DA_LINHA)
		selo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		selo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		selo.add_theme_font_override("font", fonte)
		add_child(selo)
		var cadeado := TextureRect.new()
		cadeado.texture = load("res://assets/ui/barra/cadeado.svg")
		cadeado.position = Vector2(LinhaDeTecnica.X_DA_TECLA + 4.0, y + 6.0)
		cadeado.size = Vector2(18, 18)
		cadeado.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cadeado.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cadeado.visible = false
		add_child(cadeado)
		_linhas[slot] = {"faixa": faixa, "nome": nome, "estado": estado, "selo": selo, "tecla": tecla, "cadeado": cadeado}
		y += ALTURA_DA_LINHA + VAO
		indice += 1
	queue_redraw()
	LayoutDeJanelas.aplicar(ID_DO_LAYOUT, self)


## O ícone que a barra de itens mostra para o item na mão (a `HistoriaHud` entrega).
func definir_icone(novo: Texture2D) -> void:
	if _icone == novo:
		return
	_icone = novo
	for slot in _linhas:
		(_linhas[slot]["faixa"] as LinhaDeTecnica).definir_icone(novo)


func _escrever_titulo(texto: String) -> void:
	if not is_instance_valid(_titulo):
		return
	var novo := texto.replace("Estilo de Combate Base", "Combate Base").to_upper()
	if _titulo.text == novo:
		return
	_titulo.text = novo
	_largura_do_titulo = _titulo.get_theme_font("font").get_string_size(novo, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	queue_redraw()


## Os três chevrons dourados de cada lado do título.
func _draw() -> void:
	if _linhas.is_empty():
		return
	for lado in [-1.0, 1.0]:
		var x0 := 18.0 if lado < 0 else 36.0 + _largura_do_titulo
		for i in 3:
			var x: float = x0 + lado * i * 4.0
			var h := 6.0 - i * 1.5
			draw_polyline(PackedVector2Array([Vector2(x - lado * 4.0, 10.0 - h), Vector2(x, 10.0),
				Vector2(x - lado * 4.0, 10.0 + h)]), LinhaDeTecnica.OURO, 1.5, true)


## A cascata comum das técnicas: bloqueada → requisito → recarregando → sem energia → pronta.
## `e` tem recarga, recarga_total, custo, sem_energia e bloqueada.
func _estado_da_linha(slot: String, e: Dictionary, texto_pronta: String, destacada := false, requisito := "") -> void:
	var recarga := float(e["recarga"])
	var custo := float(e.get("custo", 0.0))
	var bloqueada := bool(e.get("bloqueada", false))
	var sem_energia := bool(e.get("sem_energia", false))
	var texto := texto_pronta
	var cor := Estilo.LIGADO
	if bloqueada:
		texto = "requer %s ⚡" % _segundos(custo)
		cor = Estilo.APAGADO
	elif not requisito.is_empty():
		texto = requisito
		cor = Estilo.APAGADO
	elif recarga > 0.05:
		texto = "faltam %s s" % _segundos(recarga)
		cor = Estilo.APAGADO
	elif sem_energia:
		texto = "sem energia (%s ⚡)" % _segundos(custo)
		cor = Estilo.AVISO
	var apagada := bloqueada or not requisito.is_empty() or recarga > 0.05 or sem_energia
	var total := float(e.get("recarga_total", 0.0))
	var linha: Dictionary = _linhas[slot]
	(linha.faixa as LinhaDeTecnica).mostrar(apagada, destacada, 1.0 - recarga / total if recarga > 0.05 and total > 0.0 else 1.0)
	# Só toca nos controles quando algo MUDOU (o texto igual o Label já ignora; a cor não).
	var chave := [texto, cor, apagada, destacada, bloqueada]
	if _ultimo.get(slot) == chave:
		return
	_ultimo[slot] = chave
	_bloquear_linha(slot, bloqueada)
	linha.estado.text = texto
	linha.estado.add_theme_color_override("font_color", cor)
	linha.nome.add_theme_color_override("font_color",
		Estilo.AVISO if destacada else (Color(0.66, 0.66, 0.66) if apagada else Color(1, 1, 1)))
	_escrever_selo(slot, _selo(recarga, custo, sem_energia or bloqueada, requisito))


# TODO(dono): o que aparece à direita da faixa. Versão inicial = mockup (só o tempo que
# falta) + o custo quando a energia não dá. Para mostrar o custo sempre, mude a última linha.
static func _selo(recarga: float, custo: float, falta_energia: bool, requisito: String) -> String:
	if not requisito.is_empty():
		return requisito
	if recarga > 0.05 and not falta_energia:
		return "%s s" % _segundos(recarga)
	return "%s ⚡" % _segundos(custo) if falta_energia else ""


## Linhas que não são de recarga (bicicleta, fênix, giro da espada).
func _situacao(slot: String, selo: String, apagada := false) -> void:
	var linha: Dictionary = _linhas[slot]
	(linha.faixa as LinhaDeTecnica).mostrar(apagada, false, 1.0)
	linha.nome.add_theme_color_override("font_color", Color(0.66, 0.66, 0.66) if apagada else Color(1, 1, 1))
	_escrever_selo(slot, selo)


## O nome cede espaço só quando há selo, e o selo nunca passa de metade da faixa.
func _escrever_selo(slot: String, texto: String) -> void:
	var linha: Dictionary = _linhas[slot]
	var selo: Label = linha.selo
	if selo.text == texto:
		return
	selo.text = texto
	var largura := 0.0
	if not texto.is_empty():
		largura = minf(ThemeDB.fallback_font.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 6.0, _largura * 0.5)
	selo.clip_text = true
	selo.position.x = _largura - LinhaDeTecnica.BICO - largura - 2.0
	selo.size.x = largura
	linha.nome.size.x = _largura - LinhaDeTecnica.X_DO_NOME - LinhaDeTecnica.BICO - largura


func _bloquear_linha(slot: String, bloqueada: bool) -> void:
	_linhas[slot].cadeado.visible = bloqueada
	_linhas[slot].tecla.visible = not bloqueada


func _rotulo(texto: String, tamanho: int, cor: Color) -> Label:
	var l := Estilo.texto(tamanho, cor)
	l.text = texto
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
