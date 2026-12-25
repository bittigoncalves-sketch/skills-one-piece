extends Node
## FAINA (17/12/2026, pedido do dono): a tripulação trabalha no convés depois de zarpar. Cada tarefa tem um posto; quem está livre vai até lá:
## carregar as caixas, abrir/recolher as velas, reparar o casco, servir comida e água e conferir o vento. [U] velas, [P] servir e reparar já.
## As caixas MOSTRAM o que já existe (estoque de comida/bebida e madeira): nada é duplicado nem se perde; só o que se consome sai de lá.
const P := preload("res://src/historia/tripulantes/provisoes.gd")
const FOME_PARA_SERVIR := 0.6
const CASCO_PARA_REPARAR := 0.9
const REPARO_POR_MADEIRA := 25.0
const VENTO_A_CADA := 25.0
const DESISTE_DE_ANDAR := 8.0      # s: mastro no caminho não trava a tarefa
const CAIXAS := [["comida", "Comida", Color("#a8743c")], ["bebida", "Água", Color("#4a78a8")], ["madeira", "Madeira", Color("#6e5030")]]
# posto de cada tarefa: fração (largura, comprimento) do casco; −z é a proa
const POSTOS := {"velas": Vector2(0.0, -0.05), "vento": Vector2(0.0, -0.3), "reparo": Vector2(0.22, 0.05), "servir": Vector2(-0.2, 0.2)}

var barco: CharacterBody3D
var progressao: ProgressaoDoPersonagem
var comando: Node
var humanos: Dictionary = {}       # id → TripulanteHumano (o mesmo dicionário do comando)
var alvo_das_velas := 1.0
var _caixas: Array[Node3D] = []
var _arrumadas := 0
var _ocupados := {}                # corpo → {"tarefa", "t", "andando", "fase"}
var _pedido := false
var _relogio_do_vento := 4.0
var _relogio_da_tela := 0.0
var _tela: Label


func _ready() -> void:
	barco.set("velas", 0.0)        # zarpa de velas recolhidas: a tripulação abre
	for i in CAIXAS.size():
		_caixas.append(_criar_caixa(i))
	var camada := CanvasLayer.new()
	camada.layer = 5
	_tela = Label.new()
	_tela.position = Vector2(14.0, 290.0)      # à esquerda: o centro é da faixa NAVEGANDO e dos avisos
	_tela.add_theme_constant_override("outline_size", 6)
	_tela.add_theme_color_override("font_outline_color", Color.BLACK)
	camada.add_child(_tela)
	add_child(camada)


func _exit_tree() -> void:
	for c in _caixas:
		if is_instance_valid(c):
			c.queue_free()
	for h in _ocupados:
		_liberar(h)
	if is_instance_valid(barco):
		barco.set("velas", 1.0)


func _unhandled_input(evento: InputEvent) -> void:
	if not (evento is InputEventKey and evento.pressed and not evento.echo):
		return
	if evento.physical_keycode == KEY_U:
		ordenar_velas(alvo_das_velas < 0.5)
	elif evento.physical_keycode == KEY_P:
		cuidar_agora()


func ordenar_velas(abrir: bool) -> void:
	alvo_das_velas = 1.0 if abrir else 0.0
	_avisar("Abrir as velas!" if abrir else "Recolher as velas!")


func cuidar_agora() -> void:
	_pedido = true
	_avisar("Tripulação: servindo e conferindo o casco")


func estoque(tipo: String) -> int:
	if tipo == "madeira":
		return progressao.madeira
	var total := 0
	var d := P.estado(progressao)
	for id: String in P.COMIDAS_NA_BARRA if tipo == "comida" else P.BEBIDAS_NA_BARRA:
		total += int(d.estoque.get(id, 0))
	return total


func _trabalhadores() -> Array:
	var saida := []
	for h in humanos.values():
		if is_instance_valid(h) and h.has_node("Passeio") and not h.get_node("Passeio").is_queued_for_deletion():
			saida.append(h)
	return saida


## Tarefas em aberto, da mais urgente para a menos.
func _pendentes() -> Array[String]:
	var saida: Array[String] = []
	if absf(float(barco.get("velas")) - alvo_das_velas) > 0.001:
		saida.append("velas")
	var limite := 1.0 if _pedido else CASCO_PARA_REPARAR
	if float(barco.get("health")) < float(barco.get("max_health")) * limite and progressao.madeira > 0:
		saida.append("reparo")
	if _arrumadas < _caixas.size():
		saida.append("carga")
	var d := P.estado(progressao)
	var nivel := 1.0 if _pedido else FOME_PARA_SERVIR
	if (float(d.fome) < P.FOME_MAX * nivel and estoque("comida") > 0) or (float(d.sede) < P.SEDE_MAX * nivel and estoque("bebida") > 0):
		saida.append("servir")
	if _relogio_do_vento <= 0.0:
		saida.append("vento")
	return saida


func _physics_process(delta: float) -> void:
	if not is_instance_valid(barco):
		return
	_relogio_do_vento -= delta
	var gente := _trabalhadores()
	for h in _ocupados.keys():
		if not is_instance_valid(h) or not gente.has(h):
			_ocupados.erase(h)
	var pendentes := _pendentes()
	_pedido = false if not pendentes.has("servir") and not pendentes.has("reparo") else _pedido
	for o in _ocupados.values():
		pendentes.erase(o.tarefa)
	for h in gente:
		if not _ocupados.has(h) and not pendentes.is_empty():
			_dar_tarefa(h, pendentes.pop_front())
	for h in _ocupados.keys():
		_trabalhar(h, _ocupados[h], delta)
	if gente.is_empty():          # só bichos a bordo: o próprio jogador puxa as velas, devagar
		barco.set("velas", move_toward(float(barco.get("velas")), alvo_das_velas, 0.08 * delta))
		_arrumadas = _caixas.size()
	_relogio_da_tela -= delta
	if _relogio_da_tela <= 0.0:
		_relogio_da_tela = 0.3
		_atualizar_tela()


func _dar_tarefa(h: Node3D, tarefa: String) -> void:
	_ocupados[h] = {"tarefa": tarefa, "t": 0.0, "andando": 0.0, "fase": 0}
	var destino := _posto_da_caixa(_arrumadas) if tarefa == "carga" else _no_convez(POSTOS[tarefa])
	if tarefa == "carga":
		destino = _caixas[_arrumadas].position
	h.get_node("Passeio").ordem = Vector3(destino.x, h.position.y, destino.z)


func _liberar(h: Variant) -> void:
	if is_instance_valid(h) and h.has_node("Passeio"):
		h.get_node("Passeio").ordem = Vector3.INF


func _trabalhar(h: Node3D, o: Dictionary, delta: float) -> void:
	var passeio := h.get_node("Passeio")
	var falta: Vector3 = passeio.ordem - h.position
	falta.y = 0.0
	o.andando += delta
	if o.tarefa == "carga" and o.fase == 1:
		_caixas[_arrumadas].position = h.position + Vector3.UP * 0.9      # carregada sobre a cabeça
	if falta.length() > 0.3 and o.andando < DESISTE_DE_ANDAR:
		return
	o.t += delta
	var feito := false
	match o.tarefa:
		"velas":
			barco.set("velas", move_toward(float(barco.get("velas")), alvo_das_velas, 0.25 * delta))
			feito = is_equal_approx(float(barco.get("velas")), alvo_das_velas)
		"carga":
			if o.t > 0.5 and o.fase == 0:
				var alvo := _posto_da_caixa(_arrumadas)
				passeio.ordem = Vector3(alvo.x, h.position.y, alvo.z)
				o.fase = 1
				o.t = 0.0
				o.andando = 0.0
			elif o.t > 0.5:
				_caixas[_arrumadas].position = _posto_da_caixa(_arrumadas)
				_arrumadas += 1
				feito = true
		"reparo":
			if o.t > 3.0:
				if progressao.madeira > 0 and float(barco.get("health")) < float(barco.get("max_health")):
					progressao.madeira -= 1
					barco.set("health", minf(float(barco.get("max_health")), float(barco.get("health")) + REPARO_POR_MADEIRA))
					progressao.mudou.emit()
					_avisar("Casco reparado (madeira: %d)" % progressao.madeira)
				feito = true
		"servir":
			if o.t > 2.0:
				_servir()
				_pedido = false
				feito = true
		"vento":
			if o.t > 1.5:
				var clima := get_tree().get_first_node_in_group(VentoDoMar.GRUPO) as VentoDoMar
				if clima != null:
					_avisar("Vigia: vento %s, %d nós%s" % [clima.como_chega(-barco.global_basis.z), clima.nos(), ", chovendo" if clima.chuva > 0.3 else ""])
				_relogio_do_vento = VENTO_A_CADA
				feito = true
	if o.t > 0.1 and o.tarefa != "carga" and h.has_method("golpear") and fmod(o.t, 1.0) < delta:
		h.golpear()           # o gesto de quem está puxando cabo, martelando, entregando
	if feito:
		passeio.ordem = Vector3.INF
		_ocupados.erase(h)


func _servir() -> void:
	var servidos: Array[String] = []
	for lista: Array in [P.COMIDAS_NA_BARRA, P.BEBIDAS_NA_BARRA]:
		for id: String in lista:
			if P.consumir(progressao, id):
				servidos.append(str(P.ITENS[id].nome))
				break
	if not servidos.is_empty():
		_avisar("A tripulação serviu: %s" % ", ".join(servidos))


## Ponto do convés (referencial do barco) na fração pedida do casco; sem chão ali, puxa para o meio.
func _no_convez(fracao: Vector2) -> Vector3:
	var tamanho: Vector3 = barco.get("tamanho_casco")
	var altura := float(barco.get("altura_conves"))
	for puxada: float in [1.0, 0.7, 0.4, 0.0]:
		var local := Vector3(fracao.x * tamanho.x * puxada, altura + 2.5, fracao.y * tamanho.z * puxada)
		var consulta := PhysicsRayQueryParameters3D.create(barco.to_global(local), barco.to_global(local + Vector3.DOWN * 5.0), 1)
		var h := barco.get_world_3d().direct_space_state.intersect_ray(consulta)
		if not h.is_empty():
			var y := barco.to_local(h["position"]).y
			if absf(y - altura) < 1.0:
				return Vector3(local.x, y, local.z)
	return Vector3(0.0, altura, 0.0)


func _posto_da_caixa(i: int) -> Vector3:
	return _no_convez(Vector2(-0.24 + 0.24 * i, 0.3)) + Vector3.UP * 0.25


func _criar_caixa(i: int) -> Node3D:
	var caixa := Node3D.new()      # baú: corpo, tampa e ferragem (17/12/2026, pedido do dono)
	caixa.name = "Caixa_" + str(CAIXAS[i][0])
	for parte: Array in [[Vector3(0.62, 0.34, 0.42), 0.0, CAIXAS[i][2]], [Vector3(0.66, 0.14, 0.46), 0.24, (CAIXAS[i][2] as Color).darkened(0.25)],
			[Vector3(0.1, 0.12, 0.48), 0.14, Color("#d9b34a")]]:
		var peca := MeshInstance3D.new()
		var malha := BoxMesh.new()
		malha.size = parte[0]
		var mat := StandardMaterial3D.new()
		mat.albedo_color = parte[2]
		malha.material = mat
		peca.mesh = malha
		peca.position.y = parte[1]
		caixa.add_child(peca)
	var rotulo := Label3D.new()
	rotulo.name = "Rotulo"
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.pixel_size = 0.004
	rotulo.font_size = 40
	rotulo.outline_size = 10
	rotulo.position.y = 0.45
	rotulo.visibility_range_end = 20.0
	caixa.add_child(rotulo)
	barco.add_child(caixa)
	caixa.position = _no_convez(Vector2(0.3, -0.1 + 0.1 * i)) + Vector3.UP * 0.25      # de onde vem: a borda de embarque
	return caixa


func _atualizar_tela() -> void:
	for i in _caixas.size():
		(_caixas[i].get_node("Rotulo") as Label3D).text = "%s %d" % [CAIXAS[i][1], estoque(CAIXAS[i][0])]
	var clima := get_tree().get_first_node_in_group(VentoDoMar.GRUPO) as VentoDoMar
	var texto := ""
	if clima != null:
		texto = "Vento %s · %d nós%s\n" % [clima.como_chega(-barco.global_basis.z), clima.nos(), " · chuva" if clima.chuva > 0.3 else ""]
	texto += "Velas %d%%  ·  Comida %d · Água %d · Madeira %d\n[U] %s velas   [P] servir e reparar" % [
		roundi(float(barco.get("velas")) * 100.0), estoque("comida"), estoque("bebida"), progressao.madeira, "recolher" if alvo_das_velas > 0.5 else "abrir"]
	_tela.text = texto


func _avisar(texto: String) -> void:
	if is_instance_valid(comando):
		comando.emit_signal("aviso", texto)
