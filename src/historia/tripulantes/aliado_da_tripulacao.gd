extends CharacterBody3D
## Corpo de campo dos humanos; o visual é o mesmo dos tripulantes de bordo.
const P := preload("res://src/historia/tripulantes/provisoes.gd")
const Combate := preload("res://src/historia/tripulantes/combate_do_aliado.gd")
const C := preload("res://src/historia/tripulantes/companheiros.gd")
var _recargas := {}              # nome do golpe → s que faltam
var _golpe: Array = []           # golpe em curso (`Companheiros.CLASSES[...].golpes`)
var alvo_de: Callable
var sistema: Node
var id := ""
var health := 100.0
var max_health := 100.0
var visual: TripulanteHumano
var _ataque := 0.0
var perfil: Dictionary = Combate.PADRAO       # combate básico: dano, alcance, recarga… por tipo (`combate_do_aliado.gd`)
var _alvo: Node3D
var _golpe_em := 0.0
var _golpe_alvo: Node3D
var _andando := false
const ZONA_PARADA := 0.9        # m até o ponto: dentro disso o aliado fica parado
const GANHO_DE_SEGUIR := 4.0    # (m/s) por metro de distância além da zona
const ACELERACAO := 18.0        # m/s²: suaviza partida e parada

func montar(personagem: String, bib: BibliotecaDeModelos) -> void:
	alvo_de = sistema.jogador_de
	add_to_group("pets_historia")
	add_to_group("alvo_de_besta")
	collision_layer = 0
	collision_mask = 1
	var col := CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.height = 1.8
	capsula.radius = 0.35
	col.shape = capsula
	col.position.y = 0.9
	add_child(col)
	visual = TripulanteHumano.new()
	add_child(visual)
	var recrutado := Tripulacao.ficha_recrutada(sistema.progressao, personagem)
	visual.montar(personagem, bib, recrutado)
	var modelo_coop := str(recrutado.get("modelo", "")) if not recrutado.is_empty() else CatalogoDeTripulantes.modelo_da_biblioteca(personagem)
	set_meta("visual_coop", "%s|%s" % [modelo_coop, str(recrutado.get("nome", CatalogoDeTripulantes.nome(personagem)))])
	if not recrutado.is_empty():
		# perfil próprio gravado no recruta (o Zoro) vence o deduzido do modelo
		perfil = Combate.perfil_de_ficha(str(recrutado["perfil"])) if recrutado.has("perfil") else Combate.perfil_do_modelo(str(recrutado["modelo"]))
		max_health = maxf(1, float(recrutado.get("vida", 100)))
		health = max_health
	HurtboxDeCombate.instalar(self, Vector3(0.7, 1.8, 0.7))
	HurtboxDeCombate.redimensionar(self, Vector3(0.7, 1.8, 0.7), 0.9)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(sistema) or health <= 0: return
	var dono: Node3D = sistema.jogador_de.call()
	if dono == null: return
	var d := P.estado(sistema.progressao)
	if _golpe_em > 0:
		_golpe_em -= delta
		if _golpe_em <= 0 and is_instance_valid(_golpe_alvo):
			if _golpe_alvo.is_in_group("npc"):
				if global_position.distance_to(_golpe_alvo.global_position) < 2.6:
					_crime(_golpe_alvo, d)
			else:
				Combate.acertar(self, _golpe_alvo, _perfil_do_golpe())
				if not _golpe.is_empty() and str(_golpe[0]) == "Tiro de mosquete":
					_mostrar_tiro(_golpe_alvo)
	_ataque = maxf(0, _ataque - delta)
	var hostil: bool = P.tem_cargo(sistema.progressao, 4) and d.alinhamento == "maligno"
	var defender: bool = not P.tem_cargo(sistema.progressao, 4) or d.alinhamento != "amigavel"
	if (C.CLASSES.get(str(C.dados(sistema.progressao, id).get("classe", "")), {}).get("golpes", [0]) as Array).is_empty():
		defender = false          # quem não luta (Rika) não persegue ninguém
	_alvo = Combate.escolher_alvo(get_tree(), dono.global_position, _alvo if is_instance_valid(_alvo) else null, perfil) if defender else null
	# Com a bola de captura na mão, o grupo poupa quem já está fraco: a captura é sua.
	if _alvo != null and sistema.progressao.item_em_uso() == "pokebola" and _alvo.get("max_health") != null \
			and float(_alvo.get("health")) <= float(_alvo.get("max_health")) * 0.35:
		_alvo = null
	if hostil and _alvo == null:
		for n in get_tree().get_nodes_in_group("npc"):
			if n is Node3D and not bool(n.get_meta("capturado", false)) and not bool(n.get_meta("morto", false)) and global_position.distance_to(n.global_position) < 10:
				_alvo = n
				break
	var m := C.dados(sistema.progressao, id)
	var classe := str(m.get("classe", "guerreiro"))
	for k in _recargas: _recargas[k] = maxf(0.0, float(_recargas[k]) - delta)
	# Acompanha de longe, cada um no seu canto do leque atrás do jogador (não gruda nos calcanhares).
	var grupo := C.seguindo(sistema.progressao)
	var vaga := maxi(0, grupo.find(id))
	var raio := float(C.CLASSES[classe].distancia)
	var angulo := dono.global_rotation.y + (float(vaga) - (grupo.size() - 1) * 0.5) * 0.55
	var destino := dono.global_position + Vector3(sin(angulo), 0, cos(angulo)) * raio
	var arma := str(m.get("arma", ""))
	if visual != null:
		visual.mostrar_arma(arma)
	var alcance := C.alcance_de_briga(classe, arma)
	if is_instance_valid(_alvo):
		var para := global_position - _alvo.global_position
		para.y = 0
		destino = _alvo.global_position + para.limit_length(alcance * 0.8)
	var dir := destino - global_position
	dir.y = 0
	var distancia := dir.length()
	if distancia > 45 and _alvo == null: global_position = destino + Vector3.UP
	# Seguir o dono: velocidade PROPORCIONAL à distância do ponto (nunca liga/desliga a 5,5 m/s, que fazia o aliado alcançar,
	# parar, ficar para trás e arrancar de novo a cada passo do jogador andando, alternando descanso/caminhada). Com alvo
	# de combate mantém o avanço direto.
	var vmax := 5.5
	if _alvo == null:
		var v_dono := Vector2(dono.velocity.x, dono.velocity.z).length() if "velocity" in dono else 0.0
		vmax = maxf(5.5, v_dono * 1.15)
	var desejada := vmax if _alvo != null and distancia > 0.6 else 0.0
	if _alvo == null:
		# folga larga: só sai do lugar quando o jogador se afasta de verdade
		desejada = clampf((distancia - (ZONA_PARADA if _andando else 2.5)) * GANHO_DE_SEGUIR, 0.0, vmax)
	var d_n := dir.normalized()
	var atual := Vector2(velocity.x, velocity.z)
	atual = atual.move_toward(Vector2(d_n.x, d_n.z) * desejada, ACELERACAO * delta)
	velocity.x = atual.x
	velocity.z = atual.y
	if not is_on_floor(): velocity.y -= 24 * delta
	else: velocity.y = 0
	EscaladaDeMob.ajudar(self, delta)
	move_and_slide()
	if visual != null:
		# Histerese na animação: só volta ao descanso abaixo de 0,3 m/s e só caminha acima de 0,6 (evita tremer na fronteira).
		var vel := Vector2(velocity.x, velocity.z).length()
		_andando = vel > (0.3 if _andando else 0.6)
		visual.definir_velocidade(vel if _andando else 0.0)
		visual.virar_para(dir, minf(1, delta * 8))
	if _alvo != null and _ataque <= 0.0:
		var g := C.escolher_golpe(classe, global_position.distance_to(_alvo.global_position), _recargas, arma)
		if not g.is_empty():
			_golpe = g
			_recargas[g[0]] = float(g[3])
			_ataque = float(g[4]) + 0.5
			_golpe_em = float(g[4])
			_golpe_alvo = _alvo
			if visual != null:
				visual.golpear(str(g[5]))
				visual.virar_para(_alvo.global_position - global_position, 1.0)


## Rastro e clarão do tiro (o dano já foi aplicado: é só o que se vê e ouve).
func _mostrar_tiro(alvo: Node3D) -> void:
	var de := global_position + Vector3.UP * 1.3
	var ate := alvo.global_position + Vector3.UP
	var comprimento := de.distance_to(ate)
	if comprimento < 0.5:
		return
	var m := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(0.05, 0.05, comprimento)
	m.mesh = caixa
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.8, 0.4)
	m.material_override = mat
	get_parent().add_child(m)
	m.look_at_from_position((de + ate) * 0.5, ate, Vector3.UP)
	get_tree().create_timer(0.08).timeout.connect(m.queue_free)
	var som := get_node_or_null("/root/AudioFX")
	if som != null and som.has_method("pistol"):
		som.call("pistol", get_parent(), de, 1.0)


## O perfil do golpe em curso: dano = base do tipo × golpe × (lealdade, arma, apoio do grupo); alcance do golpe.
func _perfil_do_golpe() -> Dictionary:
	if _golpe.is_empty(): return perfil
	var p := perfil.duplicate()
	p["dano"] = float(perfil["dano"]) * float(_golpe[1]) * C.fator_de_dano(sistema.progressao, id)
	p["alcance"] = float(_golpe[2])
	return p

func _crime(npc: Node3D, d: Dictionary) -> void:
	if not d.get("vitimas") is Dictionary: d["vitimas"] = {}
	var chave := str(npc.name)
	if d.vitimas.has(chave): return
	# Política explícita selecionável no B: roubar, matar ou escravizar NPCs.
	var politica := str(d.get("politica", "roubar"))
	d.vitimas[chave] = politica
	if politica == "roubar":
		sistema.progressao.ouro += 5
		npc.set_meta("capturado", true) # impede repetir a mesma vítima na sessão
	elif politica == "matar":
		npc.set_meta("morto", true)
		npc.hide()
		npc.collision_layer = 0
	else:
		npc.set_meta("capturado", true)
		npc.set_meta("escravizado", true)
		npc.set("_fala_ate", 0)
		npc.call("falar", "Capturado pela tripulação")
	sistema.aviso.emit("Comandante maligno: %s — %s." % [politica, npc.call("nome")])
	# O crime da tripulação é do capitão (04/12/2026): a recompensa sobe como se fosse o jogador.
	Reputacao.registrar(sistema.progressao, "matar_morador" if politica == "matar" else ("roubar_morador" if politica == "roubar" else "capturar_morador"))
	sistema.progressao.mudou.emit()

func take_damage(amount: float, _from := Vector3.ZERO, _kb := Vector3.ZERO, _hitstun := 0.0) -> void:
	if bool(get_meta("dano_do_jogador", false)): return
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server(): return
	if amount <= 0 or health <= 0: return
	if sistema.proteger(self, amount): return
	health = maxf(0, health - amount)
	ReacaoDeGolpe.ao_ferir(self, visual.corpo() if visual != null else null, _from, _kb, _hitstun, false)
	P.estado(sistema.progressao).membros[id].vida = health
	if health <= 0:
		sistema.registrar_morte(id)
		ReacaoDeGolpe.limpar(self)
		VidaDoNpc.queda(self, visual.corpo() if visual != null else null, _from)
		queue_free()
