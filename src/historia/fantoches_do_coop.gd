extends RefCounted
## CORPOS DO CONVIDADO (co-op, 23/12/2026): quem não é `PersonagemMinePiece`, animal, navio nem companheiro. O anfitrião descreve a entidade em
## poucas letras (`descrever`), o convidado monta a MESMA classe parada (`montar`) e o `EspelhoDeEntidades` a move e anima (`animar`).
## Só imagem: nada aqui decide, colide, fere ou entra em grupo de alvo. Classe nova no mapa: uma linha em cada função abaixo.

const SELVAGEM := "res://src/historia/captura/personagem_selvagem.gd"      # por caminho: estes scripts chamam o espelho (carga em círculo)
const BESTA := "res://src/historia/bestas_mar/besta_do_mar.gd"
const PERFIS_DE_BESTA := preload("res://src/historia/bestas_mar/perfis.json")
const TIPOS: Array[String] = ["selv", "morador", "npc", "boneco", "besta"]
## O boneco em caixas (`PlayerRig`) custa bem mais por quadro que um clipe: perto, até RIGS_POR_QUADRO; acima disso eles se revezam.
const RIGS_POR_QUADRO := 8
const PASSO_MAXIMO := 4
const LONGE_DA_BESTA := 160.0

static var _quadro := -1
static var _rigs := 0
static var _rigs_antes := 0


## "tipo|...|vida máxima" (o NPC não tem vida: termina no giro da barraca). "" = não é daqui.
static func descrever(no: Node) -> String:
	if no is NpcDaIlha:
		var barraca := no.get_node_or_null("Barraca") as Node3D
		return "npc|%s|%s" % [(no as NpcDaIlha).tipo, "%.3f" % (barraca.global_rotation.y - PI) if barraca != null else ""]
	if no is MoradorDaDawn:
		return "morador|%d|%d" % [(no as MoradorDaDawn).semente, roundi((no as MoradorDaDawn).max_health)]
	if no.has_meta("personagem_selvagem"):
		return "selv|%s|%d" % [no.get_meta("personagem_selvagem"), roundi(float(no.get("max_health")))]
	if no is BonecoDeDuelo:
		return "boneco|%d" % roundi((no as BonecoDeDuelo).max_health)
	if no.is_in_group("bestas_do_mar"):
		var t: Vector3 = no.get_meta("tamanho_pedido", Vector3.ZERO)
		return "besta|%s|%.2f,%.2f,%.2f|%s|%d" % [no.get("especie"), t.x, t.y, t.z, estado(no), roundi(float(no.get("max_health")))]
	return ""


## O que muda na imagem sem o corpo sair do lugar (o espelho só manda quem mudou): o clipe da besta (dormindo, boiando...).
static func estado(no: Node) -> String:
	return str(no.get("animador").atual) if no.is_in_group("bestas_do_mar") else ""


## Para onde o corpo olha: o selvagem e o boneco viram o desenho, não o nó.
static func giro(no: Node3D) -> float:
	if no.has_meta("personagem_selvagem") or no is BonecoDeDuelo:
		var d := desenho(no)
		if d != null:
			return d.global_rotation.y
	return no.global_rotation.y


## O nó que pisca e tomba, o mesmo que a classe usa no `take_damage`.
static func desenho(no: Node3D) -> Node3D:
	if no.has_meta("personagem_selvagem"):
		return no.get("_corpo")
	if no is BonecoDeDuelo:
		return (no as BonecoDeDuelo).modelo_visual()
	if no is MoradorDaDawn:
		var rig: PlayerRig = no.get("_rig")
		return rig.modelo() if rig != null else null
	if no.has_meta("besta_coop"):
		return no.get("modelo")
	return null


## Monta e põe em `raiz`, já no lugar (a barraca do vendedor fica onde o NPC nasce). Null = descrição que não é daqui ou sem arte nesta cópia.
static func montar(descricao: String, raiz: Node3D, onde: Vector3, yaw: float, nome: String) -> Node3D:
	var c := descricao.split("|")
	var no: Node3D
	var depois := Callable()                                     # o que só se monta já dentro da cena
	var altura := 0.0                                            # do coração da vida (o NPC não tem)
	match c[0]:
		"npc":
			if c.size() < 3 or not NpcDaIlha.FICHAS.has(c[1]):
				return null
			var npc := NpcDaIlha.new()
			npc.tipo = c[1]
			npc.biblioteca = MapaMontador.biblioteca_em_uso()
			npc.sem_missao = true                                # a missão é do anfitrião: sem "?" que aqui não abre nada
			no = npc
			if c[2] != "":
				yaw = float(c[2])                                # a barraca nasce no giro dela; o corpo vira para o dele no quadro seguinte
		"morador":
			var m := MoradorDaDawn.new()
			m.semente = int(c[1])                                # rosto, roupa, nome e ofício saem todos da semente
			no = m
			altura = MoradorDaDawn.ALTURA + 0.7
		"selv":
			no = load(SELVAGEM).new()
			if not load(SELVAGEM).DADOS.has(c[1]) or not no.call("montar", c[1]):
				no.free()
				return null
			altura = 2.75
		"boneco":
			no = BonecoDeDuelo.new()
			altura = 1.6
		"besta":
			var bib := MapaMontador.biblioteca_em_uso()
			if c.size() < 5 or bib == null or not bib.tem(c[1]) or not PERFIS_DE_BESTA.data.has(c[1]):
				return null
			var t := c[2].split_floats(",")
			no = load(BESTA).new()
			no.set_meta("besta_coop", true)
			depois = func() -> void: no.call("montar", bib, c[1], {"tamanho": Vector3(t[0], t[1], t[2]), "rotacao_graus": Vector3(0.0, rad_to_deg(no.rotation.y), 0.0)})
			altura = t[1] + 1.0
		_:
			return null
	no.name = nome
	no.position = raiz.global_transform.affine_inverse() * onde
	no.rotation.y = yaw - raiz.global_rotation.y
	no.set_meta("altura_do_rotulo", altura)
	raiz.add_child(no)
	if depois.is_valid():
		depois.call()
	so_imagem(no)
	return no


## Tira do corpo tudo o que não é imagem.
static func so_imagem(no: Node3D) -> void:
	if no is CollisionObject3D:
		(no as CollisionObject3D).collision_layer = 0
		(no as CollisionObject3D).collision_mask = 0
	no.process_mode = Node.PROCESS_MODE_DISABLED
	EspelhoDeEntidades.acordar_visual(no)
	no.add_to_group("fantoche_coop")
	for grupo in ["enemy", "npc", "moradores", "bestas_do_mar", AlvosDeGolpe.GRUPO, BarrasDeChefes.GRUPO]:
		if no.is_in_group(grupo):
			no.remove_from_group(grupo)


## Peças do mapa que no anfitrião viram NPC ou besta: aqui viram o mesmo corpo, com o mesmo nome (a regra do `PersonagensEastBlue.ligar_no_mapa`).
static func ligar_pecas(raiz: Node3D, sub: Dictionary, bib: BibliotecaDeModelos, com_npcs := true) -> void:
	if bib == null:
		return
	for p: Dictionary in sub["pecas"]:
		var modelo := str(p.get("modelo", ""))
		if p["tipo"] != "modelo" or not bib.tem(modelo):
			continue
		var tipo := bib.comportamento_do_modelo(modelo)
		var descricao := ""
		var nome := str(p["id"])
		var yaw := deg_to_rad((p["rotacao_graus"] as Vector3).y)
		if com_npcs and NpcDaIlha.FICHAS.has(tipo):
			descricao = "npc|%s|" % tipo
			nome = "Npc_" + nome
		elif PERFIS_DE_BESTA.data.has(modelo):
			var t: Vector3 = p["tamanho"]
			descricao = "besta|%s|%f,%f,%f|idle|0" % [modelo, t.x, t.y, t.z]
		if descricao == "":
			continue
		var peca := raiz.get_node_or_null(NodePath(str(p["id"])))
		if peca != null:
			raiz.remove_child(peca)
			peca.queue_free()
		montar(descricao, raiz, raiz.global_transform * NinhoDeInimigo.pe_da_peca(p), raiz.global_rotation.y + yaw, nome)


static func e_daqui(no: Node3D) -> bool:
	return no is NpcDaIlha or no is MoradorDaDawn or no is BonecoDeDuelo or no.has_meta("personagem_selvagem") or no.has_meta("besta_coop")


## Um quadro do corpo parado/andando. `vel` sai do deslocamento que o espelho deu (posições a 10 Hz): amaciada aqui para o clipe não alternar.
static func animar(no: Node3D, vel: Vector3, dt: float, descricao: String) -> void:
	vel = (no.get_meta("vel_coop", Vector3.ZERO) as Vector3).lerp(vel, clampf(dt * 5.0, 0.0, 1.0))
	no.set_meta("vel_coop", vel)
	var cam := no.get_viewport().get_camera_3d()
	var d2 := cam.global_position.distance_squared_to(no.global_position) if cam != null else 0.0
	var plano := Vector3(vel.x, 0.0, vel.z)
	if plano.length() < 0.1:
		plano = Vector3.ZERO
	if no.has_meta("besta_coop"):
		if d2 < LONGE_DA_BESTA * LONGE_DA_BESTA:
			var animador: Variant = no.get("animador")
			var c := descricao.split("|")
			if c.size() >= 5 and animador.player != null and animador.player.has_animation(c[3]):
				animador.mudar(c[3])
			animador.avancar(dt)
		return
	var perto := d2 < VidaDoNpc.LONGE * VidaDoNpc.LONGE
	if no.has_meta("personagem_selvagem"):
		var ap: AnimationPlayer = no.get("_anim")
		if ap != null:
			ap.active = perto
			if perto:
				no.call("tocar_ciclo", plano.length())
		return
	if not perto or (cam != null and d2 > 36.0 and not _na_tela(cam, no.global_position)):
		return
	var npc := no as NpcDaIlha
	if npc != null:
		npc.set("_relogio", float(npc.get("_relogio")) + dt)      # os gestos próprios (instrutor) andam por ele
		npc.acertar_barraca()
		if npc.usa_clipes():
			npc.animar_corpo(plano, dt)
			return
	# boneco em caixas: reveza
	var q := Engine.get_physics_frames()
	if q != _quadro:
		_quadro = q
		_rigs_antes = _rigs
		_rigs = 0
	_rigs += 1
	var acumulado := float(no.get_meta("dt_coop", 0.0)) + dt
	var cada := clampi(ceili(float(_rigs_antes) / RIGS_POR_QUADRO), 1, PASSO_MAXIMO)
	if (q + no.get_instance_id()) % cada != 0:
		no.set_meta("dt_coop", acumulado)
		return
	no.set_meta("dt_coop", 0.0)
	acumulado = minf(acumulado, 0.1)
	if npc != null:
		npc.animar_corpo(plano, acumulado)
		return
	var rig: PlayerRig = no.get("_rig")
	if rig != null and rig.procedural() != null:
		rig.procedural().update(plano, true, false, acumulado, 0.0)


static func _na_tela(cam: Camera3D, pes: Vector3) -> bool:
	var lado := cam.global_basis.x
	for p: Vector3 in [pes + Vector3.UP, pes + Vector3.UP * 2.0, pes, pes + Vector3.UP + lado, pes + Vector3.UP - lado]:
		if cam.is_position_in_frustum(p):
			return true
	return false
