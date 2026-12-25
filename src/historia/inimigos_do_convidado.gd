extends Node
## INIMIGOS DE MISSÃO DO CONVIDADO no anfitrião (24/12/2026). As missões são do progresso do convidado e os inimigos delas nascem só na máquina
## dele. Ele manda o retrato deles (10 Hz), o anfitrião monta um corpo para ver e acertar, e o golpe volta para o original.
## O nó existe nos dois lados com o mesmo caminho (os RPCs dependem disso).

const CorpoDoConvidado := preload("res://src/historia/corpo_do_convidado.gd")
const META := "do_convidado"                 # a IA, a captura e o espelho do anfitrião não tocam neste corpo
const PERIODO := 0.1
const ALCANCE := 150.0                       # m ao redor do convidado
const LOTE := 6
const MAXIMO := 40
const SUMIU := 0.8                           # s sem retrato: morreu ou foi embora

var _t := 0.0
var _corpos := {}                            # anfitrião: "peer:id" → [corpo, idade, pos, giro]


func _physics_process(dt: float) -> void:
	if not multiplayer.has_multiplayer_peer():
		return
	if multiplayer.is_server():
		_acompanhar(dt)
		return
	_t += dt
	if _t < PERIODO or multiplayer.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	_t = 0.0
	_enviar()


## Os inimigos que são só DESTA máquina: nem fantoche do anfitrião nem parado.
func locais() -> Array:
	var eu := get_parent().jogador_local() as Node3D
	var saida: Array = []
	if eu == null:
		return saida
	for no in get_tree().get_nodes_in_group("enemy"):
		if no is PersonagemMinePiece and not no.is_in_group("fantoche_coop") and not no.has_meta("espelhado") and (no as PersonagemMinePiece).vivo() \
				and (no as PersonagemMinePiece).process_mode != Node.PROCESS_MODE_DISABLED and no.global_position.distance_to(eu.global_position) <= ALCANCE:
			saida.append(no)
			if saida.size() >= MAXIMO:
				break
	return saida


func _enviar() -> void:
	var ids := PackedInt64Array()
	var descricoes := PackedStringArray()
	var pos := PackedVector3Array()
	var giro := PackedFloat32Array()
	var vidas := PackedFloat32Array()
	for no: PersonagemMinePiece in locais():
		ids.append(no.get_instance_id())
		descricoes.append(EspelhoDeEntidades._descrever(no, true))
		pos.append(no.global_position)
		giro.append(no.rotation.y)
		vidas.append(no.health)
		if ids.size() >= LOTE:
			_retrato.rpc_id(1, ids, descricoes, pos, giro, vidas)
			ids = PackedInt64Array(); descricoes = PackedStringArray(); pos = PackedVector3Array(); giro = PackedFloat32Array(); vidas = PackedFloat32Array()
	if not ids.is_empty():
		_retrato.rpc_id(1, ids, descricoes, pos, giro, vidas)


@rpc("any_peer", "call_remote", "unreliable")
func _retrato(ids: PackedInt64Array, descricoes: PackedStringArray, pos: PackedVector3Array, giro: PackedFloat32Array, vidas: PackedFloat32Array) -> void:
	var peer := multiplayer.get_remote_sender_id()
	var n := ids.size()
	if not multiplayer.is_server() or n > LOTE or descricoes.size() != n or pos.size() != n or giro.size() != n or vidas.size() != n:
		return
	for i in n:
		if not pos[i].is_finite() or not is_finite(giro[i]) or not is_finite(vidas[i]):
			continue
		var chave := "%d:%d" % [peer, ids[i]]
		if not _corpos.has(chave):
			if _corpos.size() >= MAXIMO:
				continue
			var novo := _montar(descricoes[i])
			if novo == null:
				continue
			novo.position = pos[i]
			add_child(novo)
			novo.apanhou.connect(_repassar.bind(peer, ids[i]))
			_corpos[chave] = [novo, 0.0, pos[i], giro[i]]
		var c: Array = _corpos[chave]
		c[1] = 0.0
		c[2] = pos[i]
		c[3] = giro[i]
		(c[0] as PersonagemMinePiece).health = vidas[i]


func _montar(descricao: String) -> CharacterBody3D:
	var c := descricao.split("|")
	if c.size() < 6 or c[0] != "pers":
		return null
	var ficha := DadosEastBlue.ficha(c[1]).duplicate(true)
	if ficha.is_empty():
		return null
	ficha["nome"] = c[3]
	ficha["chefe"] = "c" in c[4]
	ficha["vida"] = maxf(float(c[5]), 1.0)
	var p := CorpoDoConvidado.new()
	p.set_meta("corpo", c[2])
	p.set_meta("semente_da_variante", 0 if "m" in c[4] else 2)
	p.set_meta(META, true)
	p.montar(ficha, c[2])
	p.max_health = maxf(float(c[5]), 1.0)
	p.disable_mode = CollisionObject3D.DISABLE_MODE_KEEP_ACTIVE          # parado, mas o golpe ainda o acha
	p.process_mode = Node.PROCESS_MODE_DISABLED
	EspelhoDeEntidades.acordar_visual(p)
	p.remove_from_group(&"personagens_east_blue")
	return p


func _acompanhar(dt: float) -> void:
	for chave: String in _corpos.keys():
		var c: Array = _corpos[chave]
		c[1] = float(c[1]) + dt
		var corpo: PersonagemMinePiece = c[0]
		if float(c[1]) > SUMIU:
			corpo.queue_free()
			_corpos.erase(chave)
			continue
		var peso := minf(1.0, dt * 14.0)
		corpo.global_position = corpo.global_position.lerp(c[2], peso) if corpo.global_position.distance_to(c[2]) < 6.0 else c[2]
		corpo.rotation.y = lerp_angle(corpo.rotation.y, c[3], peso)


func _repassar(dano: float, de: Vector3, peer: int, id: int) -> void:
	if peer in multiplayer.get_peers():
		_ferir.rpc_id(peer, id, dano, de)


## No convidado: o golpe do anfitrião no corpo de cá cai no original.
@rpc("authority", "call_remote", "reliable")
func _ferir(id: int, dano: float, de: Vector3) -> void:
	var no := instance_from_id(id) as PersonagemMinePiece
	if no != null and no in locais():                      # só inimigo local: o id veio da rede
		no.take_damage(dano, de)
