extends Node
## Orquestra tempo, corpos e cargos; dados ficam no progresso, jamais no menu.
signal aviso(texto: String)
const P := preload("res://src/historia/tripulantes/provisoes.gd")
const Aliado := preload("res://src/historia/tripulantes/aliado_da_tripulacao.gd")
const C := preload("res://src/historia/tripulantes/companheiros.gd")
var caidos := {}                  # id → {"resta": s, "ajuda": s}
var vigias := {}                  # id → visual no convés de quem ficou guardando o navio
var _ouro_visto := -1
var caminho_progresso := ""
var progressao: ProgressaoDoPersonagem
var jogador_de: Callable
var companhia: Node
var navegacao: Node
var biblioteca: BibliotecaDeModelos
var corpos := {}
var _segundos := 0.0
var _servico := 0.0
var _sincronizando := false
var _sede_alertada := false

func _ready() -> void:
	add_to_group("sobrevivencia_historia")
	_ouro_visto = progressao.ouro
	progressao.mudou.connect(_ao_mudar_o_ouro)      # ouro que entrou vira fatia dos seguidores, venha de onde vier
	progressao.mudou.connect(_sincronizar)
	_sincronizar.call_deferred()

func _sincronizar() -> void:
	if _sincronizando: return
	_sincronizando = true
	var d := P.estado(progressao)
	for id in d.membros.keys():
		if Tripulacao.aliado(progressao, biblioteca, id).is_empty():
			d.membros.erase(id)
			for i in d.vagas.size():
				if d.vagas[i] == id: d.vagas[i] = ""
	for id in corpos.keys():
		if not is_instance_valid(corpos[id]):
			corpos.erase(id)
	var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	for id in d.membros: C.dados(progressao, str(id))
	var grupo: Array[String] = C.seguindo(progressao)
	for id in corpos.keys():
		if not grupo.has(id): _guardar_corpo(id)
	_vigiar_o_navio(d, grupo)
	if j != null:
		j.set_meta("fome", float(d.fome))
		for vaga in grupo.size():
			var id := grupo[vaga]
			if corpos.has(id): continue
			var c: Node3D
			# Bordo e terra compartilham a mesma identidade. Não criar uma segunda Nami.
			var embarcados: Dictionary = navegacao.get("_humanos") if is_instance_valid(navegacao) else {}
			if is_instance_valid(embarcados.get(id)):
				c = embarcados[id]
			elif Tripulacao.e_humano(id) and is_instance_valid(navegacao) and is_instance_valid(navegacao.get("_barco_da_viagem")):
				navegacao.call("_embarcar_humano", id, Tripulacao.tripulante_de(id), vaga)
				c = navegacao.get("_humanos").get(id)
			elif Tripulacao.e_humano(id):
				c = Aliado.new()
				c.set("sistema", self)
				c.set("id", id)
				get_parent().add_child(c)
				c.global_position = j.global_position + Vector3(2 + vaga % 3, 1, 2 + vaga / 3)
				c.call("montar", Tripulacao.tripulante_de(id), biblioteca)
			elif companhia != null and companhia.chamar(id):
				c = companhia.pet_fora(id)
			if c == null: continue
			corpos[id] = c
			c.set_meta("membro_tripulacao", id)
			if c.has_method("ligar_sobrevivencia"): c.call("ligar_sobrevivencia", self, id)
			_por_nome(c, id)
			if c.get("max_health") != null:
				var maximo := float(c.get("max_health"))
				# A fração salva migra para a vida da espécie, sem curar ao recolher.
				var anterior := maxf(1, float(d.membros[id].get("vida_max", 100)))
				c.set("health", maximo * float(d.membros[id].get("vida", anterior)) / anterior)
				d.membros[id].vida_max = maximo
	if P.tem_cargo(progressao, 4):
		var modo: StringName = ModoDoPet.SEGUIR if d.alinhamento == "amigavel" else (ModoDoPet.AGRESSIVO if d.alinhamento == "maligno" else ModoDoPet.GUARDA)
		for c in corpos.values():
			if is_instance_valid(c) and c.has_method("definir_modo") and c.get("modo") != modo: c.call("definir_modo", modo)
	mostrar_niveis()
	_sincronizando = false


## NÍVEL DOS ALIADOS (23/12/2026, pedido do dono: "o nível dos aliados não vem mudando"): o dano deles já seguia o nível do jogador
## (`Companheiros.fator_de_dano`), mas nenhum corpo levava o número e a barra dizia sempre "N1". A vida NÃO sobe com o nível, de propósito: o dono
## reclama que os aliados resistem demais aos chefes.
func mostrar_niveis() -> void:
	for lista: Dictionary in [corpos, vigias]:
		for id in lista:
			var c = lista[id]
			if not is_instance_valid(c): continue
			c.set_meta("nivel", C.nivel(progressao))
			var texto := (c as Node).get_node_or_null("Etiqueta") as Label3D
			if texto != null and not caidos.has(id): texto.text = _etiqueta(str(id))


func _etiqueta(id: String) -> String:
	return "N%d · %s · %s" % [C.nivel(progressao), Tripulacao.aliado(progressao, biblioteca, id).get("nome", id), C.CLASSES[C.dados(progressao, id).classe].nome]

func _ao_mudar_o_ouro() -> void:
	var ganho := progressao.ouro - _ouro_visto
	_ouro_visto = progressao.ouro
	if ganho > 0: C.repartir(progressao, ganho)


## Nome e classe sobre a cabeça.
func _por_nome(corpo: Node3D, id: String) -> void:
	if corpo.has_node("Etiqueta"): return
	var l := Label3D.new()
	l.name = "Etiqueta"
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 40
	l.outline_size = 10
	l.pixel_size = 0.0045
	l.position.y = 2.35
	l.visibility_range_end = 30.0
	l.text = _etiqueta(id)
	corpo.add_child(l)


## Quem não segue fica no convés do seu navio; cada vigia tira 5 % do dano no casco (navegador vale dois; no máximo 40 %).
func _vigiar_o_navio(d: Dictionary, grupo: Array[String]) -> void:
	var barco: Node3D = null
	if is_instance_valid(navegacao):
		for b in navegacao.get("barcos"):
			if is_instance_valid(b) and not bool(b.get("afundando")):
				barco = b
				break
	for id in vigias.keys():
		var v = vigias[id]
		if not is_instance_valid(v) or barco == null or v.get_parent() != barco or grupo.has(id) or not d.membros.has(id) or (navegacao.get("_humanos") as Dictionary).has(id):
			if is_instance_valid(v): v.queue_free()
			vigias.erase(id)
	if barco == null: return
	var protecao := 0.0
	var lugar := 6
	for id: String in d.membros:
		if grupo.has(id) or bool(d.membros[id].get("morto", false)) or (navegacao.get("_humanos") as Dictionary).has(id): continue
		protecao += 0.10 if str(d.membros[id].get("classe", "")) in ["navegador", "nami"] else 0.05
		if vigias.has(id): continue
		var v: Node3D = null
		if Tripulacao.e_humano(id):
			v = TripulanteHumano.new()
			barco.add_child(v)
			v.call("montar", Tripulacao.tripulante_de(id), biblioteca, Tripulacao.ficha_recrutada(progressao, Tripulacao.tripulante_de(id)))
		else:
			v = Tripulacao.modelo_de_vitrine(progressao.especie_do_pet(id), biblioteca)
			if v == null: continue
			barco.add_child(v)
		v.position = navegacao.call("posicao_no_convez", barco, lugar)
		lugar += 1
		_por_nome(v, id)
		vigias[id] = v
	barco.set_meta("protecao_dos_vigias", minf(protecao, 0.4))


## Caídos: o jogador (ou o médico) perto por `REANIMAR_S` levanta; sem socorro em `QUEDA_S`, ressuscita com a vida cheia ao lado do jogador.
func _process(delta: float) -> void:
	_contar_mortos(delta)
	if caidos.is_empty(): return
	var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	for id in caidos.keys():
		var c = corpos.get(id)
		if not is_instance_valid(c):
			caidos.erase(id)
			continue
		var q: Dictionary = caidos[id]
		q.resta -= delta
		var socorro: bool = is_instance_valid(j) and j.global_position.distance_to(c.global_position) <= C.REANIMAR_RAIO
		for outro in corpos:
			var o = corpos[outro]
			if outro != id and not caidos.has(outro) and is_instance_valid(o) and str(C.dados(progressao, outro).get("classe", "")) == "medico" and o.global_position.distance_to(c.global_position) <= C.REANIMAR_RAIO + 1.0:
				socorro = true
		q.ajuda = q.ajuda + delta if socorro else 0.0
		var texto := c.get_node_or_null("Etiqueta") as Label3D
		if texto != null:
			texto.modulate = Color(1, 0.35, 0.3)
			texto.text = "CAÍDO · %s" % ("reanimando %d%%" % int(q.ajuda / C.REANIMAR_S * 100.0) if socorro else "volta em %d s" % ceili(q.resta))
		if q.ajuda >= C.REANIMAR_S:
			levantar(id)
		elif q.resta <= 0.0:
			_ressuscitar_caido(id, j)


## Fim do cronômetro: levanta com a vida cheia ao lado do jogador, ainda no grupo.
func _ressuscitar_caido(id: String, j: Node3D) -> void:
	var c = corpos.get(id)
	levantar(id)
	var m := C.dados(progressao, id)
	m.vida = float(m.vida_max)
	if is_instance_valid(c):
		c.set("health", float(m.vida_max))
		if is_instance_valid(j):
			(c as Node3D).global_position = j.global_position + Vector3(1.8, 0.5, 1.2)
	aviso.emit("%s voltou para o seu lado." % Tripulacao.aliado(progressao, biblioteca, id).get("nome", id))
	progressao.mudou.emit()


## Quem morreu de vez (corpo sumiu) também volta: o tempo que falta fica no próprio membro (`volta_em`), e atravessa o save.
func _contar_mortos(delta: float) -> void:
	var d := P.estado(progressao)
	for id in d.membros:
		var m: Dictionary = d.membros[id]
		if not bool(m.get("morto", false)) or not m.has("volta_em"): continue
		m.volta_em = float(m.volta_em) - delta
		if m.volta_em > 0.0: continue
		m.erase("volta_em")
		m.morto = false
		m.vida = float(m.vida_max)
		var livre: int = d.vagas.find("")
		if livre >= 0 and not d.vagas.has(id): d.vagas[livre] = id
		d.historico_membros.erase(id)
		aviso.emit("%s voltou para o seu lado." % Tripulacao.aliado(progressao, biblioteca, id).get("nome", id))
		progressao.mudou.emit()


func _derrubar(corpo: Node, id: String) -> void:
	caidos[id] = {"resta": C.QUEDA_S, "ajuda": 0.0}
	corpo.set("health", 1.0)
	P.estado(progressao).membros[id].vida = 1.0
	corpo.set_physics_process(false)
	(corpo as Node3D).rotation.z = PI * 0.47
	aviso.emit("%s caiu! Volta em %d s, ou antes se você reanimar de perto." % [Tripulacao.aliado(progressao, biblioteca, id).get("nome", id), int(C.QUEDA_S)])


func levantar(id: String) -> void:
	caidos.erase(id)
	var c = corpos.get(id)
	if not is_instance_valid(c): return
	var m := C.dados(progressao, id)
	(c as Node3D).rotation.z = 0.0
	c.set_physics_process(true)
	c.set("health", float(m.vida_max) * 0.4)
	m.vida = float(m.vida_max) * 0.4
	var texto := c.get_node_or_null("Etiqueta") as Label3D
	if texto != null:
		texto.modulate = Color.WHITE
		texto.text = _etiqueta(id)
	C.mudar_lealdade(progressao, id, 5.0)
	progressao.mudou.emit()


func _guardar_corpo(id: String) -> void:
	var c = corpos.get(id)
	caidos.erase(id)
	if is_instance_valid(c):
		if c.has_node("Etiqueta"): c.get_node("Etiqueta").free()
		(c as Node3D).rotation.z = 0.0
		c.set_physics_process(true)
		if c.get("health") != null and P.estado(progressao).membros.has(id):
			P.estado(progressao).membros[id].vida = float(c.get("health"))
		if Tripulacao.e_humano(id):
			if is_instance_valid(navegacao):
				var humanos: Dictionary = navegacao.get("_humanos")
				if humanos.get(id) == c:
					humanos.erase(id)
					navegacao.get("tripulacao").erase(id)
			c.queue_free()
		elif companhia != null: companhia.recolher(id)
	corpos.erase(id)

func avancar(dias: float) -> void:
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server(): return
	var j: Node = jogador_de.call() if jogador_de.is_valid() else null
	if not is_instance_valid(j): return
	if bool(j.get_meta("em_cena", false)): return        # cena/duelo em curso (ex.: Alvida): fome e sede pausam — sede crítica não pode matar no meio
	var morreu := P.avancar(progressao, dias)
	var d := P.estado(progressao)
	j.set_meta("fome", float(d.fome))
	if float(d.sede) <= 75 and not _sede_alertada:
		aviso.emit("Sede crítica: beba água potável (M › Pets). Sem água, você morrerá.")
		_sede_alertada = true
	if float(d.sede) > 75: _sede_alertada = false
	if morreu:
		aviso.emit("Você morreu de sede. Beba água potável durante a próxima viagem.")
		# Nova vida restaura necessidades; salvar zero faria um ciclo infinito de mortes.
		d.sede = P.SEDE_MAX
		d.fome = P.FOME_MAX
		j.set_meta("fome", P.FOME_MAX)
		j.call("die_and_respawn")
		progressao.mudou.emit()
	var segundos := dias * CicloDiaNoite.DURACAO_DO_DIA
	_atualizar_cativos(segundos)
	_segundos += segundos
	_servico += segundos
	# Médico ou cozinheira no grupo: os feridos recuperam 1,5 % da vida por segundo.
	var grupo := C.seguindo(progressao)
	if grupo.any(func(i): return str(C.dados(progressao, i).get("classe", "")) in ["rika", "medico"]):
		for i in grupo:
			var alguem = corpos.get(i)
			if is_instance_valid(alguem) and not caidos.has(i) and alguem.get("max_health") != null:
				alguem.set("health", minf(float(alguem.get("max_health")), float(alguem.get("health")) + float(alguem.get("max_health")) * 0.015 * segundos))
	for id in d.membros:
		var m: Dictionary = d.membros[id]
		var c = corpos.get(id)
		if is_instance_valid(c) and c.get("health") != null:
			m.vida = float(c.get("health"))
		if not bool(m.get("morto", false)) and float(m.vida) < float(m.vida_max):
			m.vida = minf(float(m.vida_max), float(m.vida) + float(m.vida_max) * 0.005 * segundos)
			if is_instance_valid(c) and c.get("health") != null: c.set("health", m.vida)
	if _servico >= 5:
		_servico = 0
		servir_cargos()
		_sincronizar()
	if _segundos >= 15:
		_segundos = 0
		progressao.mudou.emit()

func necessidades() -> Dictionary:
	var d := P.estado(progressao)
	var feridos := 0
	for m: Dictionary in d.membros.values():
		if bool(m.get("morto", false)): continue
		feridos += ceili(maxf(0, float(m.vida_max) * 0.5 - float(m.vida)) / 25.0)
	var paes := 0 # Companheiros não geram despesas de alimentação.
	var madeira := 0
	if is_instance_valid(navegacao):
		for b in navegacao.get("barcos"):
			if is_instance_valid(b) and not bool(b.get("afundando")):
				madeira += ceili(maxf(0, float(b.get("max_health")) - float(b.get("health"))) / 25.0)
	return {"comida": paes, "saude": feridos, "madeira": maxi(0, madeira - progressao.madeira), "total": paes + feridos + maxi(0, madeira - progressao.madeira)}

func servir_cargos() -> void:
	var d := P.estado(progressao)
	var n := necessidades()
	var ouro_antes := progressao.ouro
	var mudou := false
	if P.tem_cargo(progressao, 3) and int(d.pedido_dia) != int(d.dias):
		d.pedido_dia = int(d.dias)
		var falta := maxi(0, int(n.total) - int(d.reserva))
		if falta > 0: aviso.emit("Estoquista: preciso de %d moedas hoje (comida %d, saúde %d, madeira %d). Deposite no B." % [falta, n.comida, n.saude, n.madeira])
		mudou = true
	# Cargos mantidos; só tratamento e reparos podem gastar a reserva.
	if P.tem_cargo(progressao, 2):
		for id in d.membros:
			var m: Dictionary = d.membros[id]
			if not bool(m.get("morto", false)) and float(m.vida) < float(m.vida_max) * 0.5 and P.pagar(progressao, 1):
				m.vida = minf(float(m.vida_max), float(m.vida) + 25)
				if is_instance_valid(corpos.get(id)): corpos[id].set("health", m.vida)
				mudou = true
	if P.tem_cargo(progressao, 1) and is_instance_valid(navegacao):
		for b in navegacao.get("barcos"):
			if not is_instance_valid(b) or bool(b.get("afundando")): continue
			while float(b.get("health")) < float(b.get("max_health")):
				if progressao.madeira <= 0:
					if not P.pagar(progressao, 1): break
					progressao.madeira += 1
				progressao.madeira -= 1
				b.set("health", minf(float(b.get("max_health")), float(b.get("health")) + 25))
				mudou = true
	if progressao.ouro < ouro_antes:
		aviso.emit("Tripulação: %d moedas em provisões/reparos. Limite diário sem estoquista: %d." % [ouro_antes - progressao.ouro, P.GASTO_DIRETO_MAX_DIA])
	if mudou: progressao.mudou.emit()

## Funil de todo dano em aliado (humano ou pet): devolve true quando o golpe NÃO deve seguir. Ninguém morre: cai e pode ser reanimado.
func proteger(corpo: Node, dano: float) -> bool:
	var id := str(corpo.get_meta("membro_tripulacao", ""))
	var d := P.estado(progressao)
	if not d.membros.has(id): return false
	if caidos.has(id): return true
	var m := C.dados(progressao, id)
	var passa := dano * C.fator_de_dano_recebido(m)
	# Come o que comprou quando fica abaixo de 40 % (não precisa de ordem).
	if m.comida > 0 and float(corpo.get("health")) - passa < float(m.vida_max) * 0.4:
		m.comida -= 1
		corpo.set("health", minf(float(m.vida_max), float(corpo.get("health")) + float(m.vida_max) * 0.35))
	if passa >= float(corpo.get("health")):
		_derrubar(corpo, id)
		return true
	if passa < dano:      # armadura: devolve em vida a parte absorvida antes de o corpo descontar o golpe inteiro
		corpo.set("health", float(corpo.get("health")) + (dano - passa))
	return false

func registrar_morte(id: String) -> void:
	var d := P.estado(progressao)
	if not d.membros.has(id): return
	d.membros[id].vida = 0.0
	d.membros[id].morto = true
	d.membros[id].volta_em = C.QUEDA_S
	d.historico_membros[id] = d.membros[id].duplicate(true)
	for i in d.vagas.size():
		if d.vagas[i] == id: d.vagas[i] = ""
	progressao.mudou.emit()

func _exit_tree() -> void:
	# O salvamento periódico e os eventos usam o caminho de teste quando houver.
	if progressao != null and not caminho_progresso.is_empty() and not bool(get_parent().get("_reiniciando_campanha")):
		progressao.salvar(caminho_progresso)

func preparar_embarque(ids: Array[String]) -> Array[String]:
	_sincronizando = true
	var d := P.estado(progressao)
	var aceitos: Array[String] = []
	for id in ids:
		if not d.membros.has(id): P.adicionar(progressao, id)
		if d.membros.has(id) and not bool(d.membros[id].morto): aceitos.append(id)
	for id in corpos.keys(): _guardar_corpo(id)
	for id in aceitos: C.dados(progressao, id).segue = true
	for i in d.vagas.size():
		if not aceitos.has(str(d.vagas[i])): d.vagas[i] = ""
	for id in aceitos:
		if not d.vagas.has(id):
			var livre: int = d.vagas.find("")
			if livre >= 0: d.vagas[livre] = id
	return aceitos

func concluir_embarque() -> void:
	_sincronizando = false
	progressao.mudou.emit()

func _atualizar_cativos(delta: float) -> void:
	var dono: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	if dono == null: return
	var vaga := 0
	for npc in get_tree().get_nodes_in_group("npc"):
		if not npc is Node3D or not bool(npc.get_meta("escravizado", false)): continue
		var destino: Vector3 = dono.global_position + Vector3((vaga % 3 - 1) * 1.5, 0, 5 + vaga / 3 * 2)
		vaga += 1
		var dir: Vector3 = destino - npc.global_position
		dir.y = 0
		if dir.length() < 2: continue
		var passo: Vector3 = npc.global_position + dir.normalized() * minf(dir.length(), 3 * delta)
		var consulta := PhysicsRayQueryParameters3D.create(npc.global_position + Vector3.UP, passo + Vector3.UP, 1)
		consulta.exclude = [npc.get_rid()]
		if not npc.get_world_3d().direct_space_state.intersect_ray(consulta).is_empty(): continue
		consulta.from = passo + Vector3.UP * 2
		consulta.to = passo + Vector3.DOWN * 3
		var chao: Dictionary = npc.get_world_3d().direct_space_state.intersect_ray(consulta)
		if chao.is_empty(): continue
		npc.global_position = chao.position
		npc.rotation.y = atan2(-dir.x, -dir.z)
