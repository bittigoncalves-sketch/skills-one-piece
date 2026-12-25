class_name EspelhoDeEntidades
extends Node
## ESPELHO DE ENTIDADES do co-op do Modo História (30/11/2026, docs/MODO_HISTORIA_COOP_PLANO.md, etapa 2a).
##
## O anfitrião roda inimigos e NPCs (IA, dano, morte). O convidado monta as MESMAS peças do mapa (cada uma é um nó com o `id` da peça como nome, sob a raiz do mapa) e
## este nó, que existe nos dois lados com o MESMO caminho, mantém os nós do convidado alinhados com os do servidor:
##   · a cada 0,1 s o servidor manda (caminho relativo à raiz, posição, giro) só de quem MUDOU, em pacote não confiável (perder um não importa);
##   · quando uma entidade some no servidor (morreu, foi liberada), manda a lista por canal confiável e o convidado apaga o nó dele.
## Quem não tem peça igual no convidado vai com a DESCRIÇÃO do corpo (`_descrever`; as classes fora de `PersonagemMinePiece` em `fantoches_do_coop.gd`).

const PERIODO := 0.1
var _remocoes_na_carga: Array = []
const PERIODO_CHEIO := 5.0                              # retrato COMPLETO a cada tanto: quem entra no meio e as entidades paradas (que nunca "mudam") ficam conhecidas
const LOTE := 8                                        # entidades por pacote: ~90 bytes cada (chave+pos+tipo+vida+espécie), < 1 MTU (~1,4 KB). Com 20 o pacote fragmentava e sob perda/jitter fragmentos se perdiam (medido: 141 de 220 após 60 s a 5 % de perda)
const BYTES_DO_LOTE := 1100
const Fantoches := preload("res://src/historia/fantoches_do_coop.gd")
const CRIAR_US := 4000                                 # convidado: tempo por quadro para montar corpos novos (um custa alguns ms; uma vila inteira num quadro só travava)
const CRIAR_LONGE := 220.0                             # m: além disto o convidado nem monta o corpo (navios e efeitos à parte)
const ANIMAR_LONGE := 90.0                             # m: além disto o corpo só salta para o lugar, sem animação
const LAPIDE_MS := 10000                               # convidado: quanto tempo um pacote atrasado ainda pode citar quem já saiu
const LIMIAR := 0.02                                   # m: menos que isso não vale um pacote
# 17/12/2026: os barcos da frota e os companheiros também são espelhados (o convidado vê o casco, a vida dele e quem segue o anfitrião).
const GRUPOS: Array[String] = ["enemy", "npc", "alvo_de_golpe", "barcos_historia", "pets_historia", "perigo_do_mar"]

## Servidor: convidados cuja cena já existe (`estou_ouvindo`). Antes disso um pacote só gera "Node not found" no outro lado.
var ouvintes: Array[int] = []

## A raiz do mapa deste lado (servidor: a da história; convidado: a da cena enxuta).
var raiz: Node3D

var _t := 0.0
var _t_cheio := 0.0
var _vistos := {}                                      # servidor: caminho → true
var _ultimo := {}                                      # servidor: caminho → [pos, yaw, vida, estado visual]
var _rodada := 0                                       # servidor: número do envio (posição e remoção vão por canais diferentes: é ele que diz qual é a mais nova)
var _sem_peca := {}                                    # servidor: caminhos que já saíram uma vez (o convidado apagou a peça: ao voltar, vai com a descrição)
var _removidos := {}                                   # convidado: caminho → [rodada da remoção, hora em ms]
var _t_hora := 0.0
var _alvos := {}                                       # convidado: caminho → [pos, yaw]
var _cache := {}                                       # convidado: caminho → nó
var _vidas_pendentes := {}                             # convidado: caminho → vida recebida antes de o nó existir
var _marcadores := {}                                  # convidado: caminho → marcador visual (entidade sem nó correspondente aqui)


func _ready() -> void:
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server():
		estou_ouvindo.rpc_id(1)


@rpc("any_peer", "call_remote", "reliable")
func estou_ouvindo() -> void:
	var peer := multiplayer.get_remote_sender_id()
	if not multiplayer.is_server() or peer <= 1 or peer in ouvintes:
		return
	ouvintes.append(peer)
	_ultimo.clear()                                        # o retrato completo vai na próxima rodada
	if not _sem_peca.is_empty():                           # o que já saiu do mapa antes de ele chegar
		_remover.rpc_id(peer, _rodada, PackedStringArray(_sem_peca.keys()))


func _difundir(metodo: StringName, args: Array) -> void:
	for id in ouvintes:
		if id in multiplayer.get_peers():
			callv(&"rpc_id", [id, metodo] + args)


func _physics_process(dt: float) -> void:
	if raiz == null or not multiplayer.has_multiplayer_peer():
		return
	if multiplayer.is_server():
		_servidor(dt)
	else:
		_convidado(dt)
		_avisos_locais_passo()


func _servidor(dt: float) -> void:
	_t_hora -= dt
	if _t_hora <= 0.0:      # o céu e o mar do convidado seguem a hora do anfitrião
		_t_hora = 2.0
		var ciclo := get_tree().get_first_node_in_group("ciclo_dia_noite") as CicloDiaNoite
		if ciclo != null:
			var clima := get_tree().get_first_node_in_group(VentoDoMar.GRUPO) as VentoDoMar
			_difundir(&"_hora_do_anfitriao", [ciclo.hora, Vector3(clima.rumo, clima.forca, clima.chuva) if clima != null else Vector3.ZERO])
	_t += dt
	if _t < PERIODO:
		return
	_t = 0.0
	if multiplayer.get_peers().is_empty():
		return
	_t_cheio += PERIODO
	if _t_cheio >= PERIODO_CHEIO:
		_t_cheio = 0.0
		_ultimo.clear()                                    # força o envio de TODAS nesta rodada
	var chaves := PackedStringArray()
	var pos := PackedVector3Array()
	var giro := PackedFloat32Array()
	var tipos := PackedByteArray()
	var visuais := PackedStringArray()
	var vidas := PackedFloat32Array()
	var agora := {}
	for g in GRUPOS:
		for no in get_tree().get_nodes_in_group(g):
			if not (no is Node3D) or no.is_in_group("player") or no.has_meta("do_convidado"):
				continue
			var cena := get_tree().current_scene
			var chave := ""
			if raiz.is_ancestor_of(no):
				chave = String(raiz.get_path_to(no))
			elif cena != null and cena.is_ancestor_of(no):
				chave = "~" + String(cena.get_path_to(no))          # criatura de tempo de jogo FORA da raiz do mapa (animais, bestas, spawn natural): "~" + caminho a partir da cena
			else:
				continue
			if agora.has(chave):
				continue
			agora[chave] = true
			var p: Vector3 = (no as Node3D).global_position
			var y := Fantoches.giro(no)
			var vida := -1.0                                       # -1 = sem vida conhecida
			var v: Variant = no.get("health")
			if v is float or v is int:
				vida = float(v)
			var estado := Fantoches.estado(no)
			var antes: Array = _ultimo.get(chave, [])
			if antes.is_empty() or (antes[0] as Vector3).distance_to(p) > LIMIAR or absf(angle_difference(float(antes[1]), y)) > 0.02 or not is_equal_approx(float(antes[2]), vida) or antes[3] != estado:
				chaves.append(chave)
				pos.append(p)
				giro.append(y)
				tipos.append(0 if no.is_in_group("enemy") else (1 if no.is_in_group("npc") else 2))      # 0 inimigo, 1 NPC, 2 outro: a cor do marcador
				vidas.append(vida)
				visuais.append(_descrever(no, _sem_peca.has(chave)))
				_ultimo[chave] = [p, y, vida, estado]
	var sumidos := PackedStringArray()
	for k in _vistos:
		if not agora.has(k):
			sumidos.append(k)
			if not String(k).begins_with("~"):                     # "~" nunca teve peça
				_sem_peca[k] = true
			_ultimo.erase(k)
	_vistos = agora
	_rodada += 1
	# Em LOTES pequenos: pacote não confiável maior que o MTU do ENet (~1,4 KB) SE PERDE (medido com o mapa real: 114 entidades num pacote só não chegavam).
	var i := 0
	while i < chaves.size():
		var fim := i
		var bytes := 0
		while fim < chaves.size() and fim - i < LOTE:                # a descrição de um corpo pode passar de 60 bytes: o teto é o do pacote, não só a conta
			bytes += 60 + chaves[fim].to_utf8_buffer().size() + visuais[fim].to_utf8_buffer().size()
			if fim > i and bytes > BYTES_DO_LOTE:
				break
			fim += 1
		_difundir(&"_receber", [_rodada, chaves.slice(i, fim), pos.slice(i, fim), giro.slice(i, fim), tipos.slice(i, fim), vidas.slice(i, fim), visuais.slice(i, fim)])
		i = fim
	if not sumidos.is_empty():
		_difundir(&"_remover", [_rodada, sumidos])


func _convidado(dt: float) -> void:
	while not _remocoes_na_carga.is_empty():
		var r: Array = _remocoes_na_carga.pop_front()
		_remover(r[0], r[1])
	var k := clampf(dt * 14.0, 0.0, 1.0)                  # suaviza entre pacotes de 10 Hz
	var inicio := Time.get_ticks_usec()
	var cam := get_viewport().get_camera_3d()
	var olho := cam.global_position if cam != null else Vector3.ZERO
	for chave in _alvos:
		var no := _achar(chave)
		if no == null:
			no = _vivo(_marcadores.get(chave))
		if no == null:
			if Time.get_ticks_usec() - inicio > CRIAR_US:
				continue                                       # os outros corpos nascem nos próximos quadros
			if cam != null and olho.distance_squared_to((_alvos[chave] as Array)[0]) > CRIAR_LONGE * CRIAR_LONGE and not _e_do_anfitriao(chave):
				continue                                       # outra ilha: o corpo nasce quando o convidado chegar perto
			no = _marcador(chave, int((_alvos[chave] as Array)[2]), (_alvos[chave] as Array)[0], String((_alvos[chave] as Array)[3]), float((_alvos[chave] as Array)[1]))      # sem peça aqui (NPC, besta, animal, spawn): um marcador visual no lugar
		if _vidas_pendentes.has(chave):
			_mostrar_vida(chave, float(_vidas_pendentes[chave]))
		if not no.has_meta("espelhado"):
			no.set_meta("espelhado", true)                      # é do anfitrião: aqui não se fere nem se conta dano
		var alvo: Array = _alvos[chave]
		var destino: Vector3 = alvo[0]
		var antes_de_andar := no.global_position
		var chegou := antes_de_andar.distance_squared_to(destino) < 0.0004
		# Longe da câmera (24/12/2026): são ~700 entidades; movê-las e animá-las todo tick custava 30 ms por quadro no convidado.
		var longe := cam != null and antes_de_andar.distance_squared_to(olho) > ANIMAR_LONGE * ANIMAR_LONGE \
			and destino.distance_squared_to(olho) > ANIMAR_LONGE * ANIMAR_LONGE
		if longe and no.get_meta("longe_coop", false):       # o 1º tick longe ainda passa abaixo, para desligar os clipes
			if not chegou:
				no.global_position = destino
				no.global_rotation.y = float(alvo[1])
			continue
		no.set_meta("longe_coop", longe)
		var falta := Vector2(antes_de_andar.x - destino.x, antes_de_andar.z - destino.z).length()
		if not chegou:
			no.global_position = antes_de_andar.lerp(destino, k)
		if no is AnimalDaIlha and no.has_meta("chave_coop"):
			_animar_fantoche(no, (no.global_position - antes_de_andar) / maxf(dt, 0.001), dt)
		elif no is PersonagemMinePiece and (no as PersonagemMinePiece).player_de_animacao() != null:
			(no as PersonagemMinePiece).animar_fantoche((no.global_position - antes_de_andar) / maxf(dt, 0.001), dt,
				cam == null or olho.distance_squared_to(no.global_position) < VidaDoNpc.LONGE * VidaDoNpc.LONGE)
		elif Fantoches.e_daqui(no):
			Fantoches.animar(no, (no.global_position - antes_de_andar) / maxf(dt, 0.001), dt, String(alvo[3]))
		elif falta > 0.12:                                      # sem clipes (marcador, aliado): um pulinho de passo enquanto anda para o ponto novo
			no.global_position.y += absf(sin(Time.get_ticks_msec() * 0.011 + float(chave.hash() % 7))) * 0.07
		var giro_atual := no.global_rotation.y
		if absf(angle_difference(giro_atual, float(alvo[1]))) > 0.005:
			no.global_rotation.y = lerp_angle(giro_atual, float(alvo[1]), k)


## O bicho do convidado não roda IA: o clipe (ou a passada procedural) sai do deslocamento que o espelho lhe dá.
func _animar_fantoche(bicho: AnimalDaIlha, vel: Vector3, dt: float) -> void:
	var cam := bicho.get_viewport().get_camera_3d() if bicho.is_inside_tree() else null
	bicho.animador.ligado = cam == null or cam.global_position.distance_squared_to(bicho.global_position) < VidaDoNpc.LONGE * VidaDoNpc.LONGE
	var visual := bicho.get_node_or_null("Visual") as Node3D
	vel = (bicho.get_meta("vel_coop", Vector3.ZERO) as Vector3).lerp(vel, clampf(dt * 5.0, 0.0, 1.0))      # posição a 10 Hz: amacia, senão walk/run alterna
	bicho.set_meta("vel_coop", vel)
	var passeio := float(bicho.ficha.get("passeio", 1.0))
	var plano := Vector2(vel.x, vel.z).length()
	var estado := "correndo" if plano > passeio * (1.25 if bicho.animador._atual == "correndo" else 1.6) else ("andando" if plano > 0.15 else "parado")
	bicho.animador.animar(dt, visual.global_basis.inverse() * vel if visual != null else vel, passeio,
		float(bicho.ficha.get("corrida", 4.0)), estado, 0.0)


## O que o convidado precisa para montar o MESMO corpo: espécie do animal, "navio|modelo|x,y,z|vida máx", "aliado|modelo|nome|vida máx", "pers|...",
## ou uma das descrições de `fantoches_do_coop.gd`. `sem_peca`: a peça do mapa já foi apagada lá (morreu, a ilha descarregou): ao voltar vai descrita.
static func _descrever(no: Node, sem_peca := false) -> String:
	if no.is_in_group("barcos_historia"):
		var t: Vector3 = no.get_meta("tamanho_pedido", Vector3.ZERO)
		return "navio|%s|%f,%f,%f|%d" % [no.get("modelo_id"), t.x, t.y, t.z, roundi(float(no.get("max_health")))]
	if no.has_meta("efeito_coop"):
		return "efeito|%s" % no.get_meta("efeito_coop")
	if no.has_meta("casco_pirata"):
		return "pirata|galeao_pirata|12,14,26|%d" % roundi(float(no.get("max_health")))
	if no.has_meta("visual_coop"):
		return "aliado|%s|%d" % [no.get_meta("visual_coop"), roundi(float(no.get("max_health")))]
	if no is PersonagemMinePiece and (sem_peca or not no.has_meta("peca_do_mapa")):      # nasceu em jogo (arco, raid, tropa, spawn natural): lá não existe peça igual
		var p := no as PersonagemMinePiece
		var marcas := ("c" if bool(p.ficha.get("chefe", false)) else "") + ("k" if p.has_meta("capitao") else "") \
			+ ("m" if p.has_node("AtiradorDeMosquete") else "")
		return "pers|%s|%s|%s|%s|%d" % [p.id_personagem, p.modelo_visual_id, str(p.ficha.get("nome", "")), marcas, roundi(p.max_health)]
	var esp: Variant = no.get("especie") if no.is_in_group("animais") or no.is_in_group("pets_historia") else null
	return String(esp) if esp is String else Fantoches.descrever(no)


## Convidado: as entidades que o servidor já mostrou (nós válidos), para o clique achar em quem bater.
func alvos_conhecidos() -> Array[Node3D]:
	var saida: Array[Node3D] = []
	for chave in _alvos.keys():
		if _e_do_anfitriao(chave):
			continue
		var no := _achar(chave)
		if no == null:
			no = _vivo(_marcadores.get(chave))
		if is_instance_valid(no):
			saida.append(no)
	return saida


## Navio e companheiros do anfitrião são para VER: o golpe do convidado não os escolhe.
func _e_do_anfitriao(chave: String) -> bool:
	var descricao := str((_alvos[chave] as Array)[3])
	return descricao.begins_with("navio|") or descricao.begins_with("aliado|") or descricao.begins_with("efeito|")


## Fantoches de inimigos e animais que podem receber VFX de combate no cliente.
## O servidor continua decidindo quem é atingido e aplicando qualquer dano.
func alvos_visuais_de_combate() -> Array[Node3D]:
	var saida: Array[Node3D] = []
	for chave in _alvos.keys():
		if int((_alvos[chave] as Array)[2]) == 1 or _e_do_anfitriao(chave):
			continue
		var no := _achar(chave)
		if no == null:
			no = _vivo(_marcadores.get(chave))
		if is_instance_valid(no):
			saida.append(no)
	return saida


## Convidado: quantos marcadores visuais existem (entidades sem peça aqui).
func quantos_marcadores() -> int:
	return _marcadores.size()


func chave_de(no: Node) -> String:
	if no.has_meta("chave_coop"):
		return String(no.get_meta("chave_coop"))
	return String(raiz.get_path_to(no)) if raiz != null and raiz.is_ancestor_of(no) else ""


## Um número flutuante sobre a entidade com a vida que o SERVIDOR informou (o convidado vê o efeito do golpe dele). Só quando o servidor conhece a vida.
func _mostrar_vida(chave: String, vida: float) -> void:
	if vida < 0.0:
		return
	var no := _achar(chave)
	if no == null:
		no = _vivo(_marcadores.get(chave))
	if no == null:
		_vidas_pendentes[chave] = vida                          # o marcador/peça ainda não existe: aplica quando aparecer
		return
	var rotulo := no.get_node_or_null("VidaCoop") as Label3D
	if rotulo == null:
		rotulo = Label3D.new()
		rotulo.name = "VidaCoop"
		rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		rotulo.no_depth_test = true
		rotulo.pixel_size = 0.008
		rotulo.font_size = 48
		rotulo.outline_size = 12
		rotulo.position = Vector3(0.0, 2.3, 0.0)
		no.add_child(rotulo)
	var maxima := 0
	var descricao := str((_alvos.get(chave, ["", "", "", ""]) as Array)[3]).split("|")
	if descricao.size() >= 3 and (descricao[0] in ["navio", "aliado", "pirata", "pers"] or descricao[0] in Fantoches.TIPOS):
		maxima = int(descricao[descricao.size() - 1])
		if descricao[0] == "pers":
			if no is PersonagemMinePiece:
				rotulo.position.y = (no as PersonagemMinePiece).altura_base + 0.8
		elif descricao[0] in Fantoches.TIPOS:
			rotulo.position.y = float(no.get_meta("altura_do_rotulo", 2.3))
		elif descricao[0] != "aliado":
			rotulo.position.y = float(no.get_meta("altura_do_rotulo", 14.0))
			rotulo.pixel_size = 0.03
			rotulo.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	# convidado: o número de dano sai da queda da vida que o servidor informa (navio e companheiros do anfitrião são aliados)
	var antes := float(no.get_meta("vida_coop", -1.0))
	if antes > vida and no.is_inside_tree() and not (descricao[0] in ["navio", "aliado"]):
		DanoFlutuante.mostrar(get_tree(), no.global_position + Vector3.UP * 1.8, antes - vida)
	if antes > vida and no.is_inside_tree() and descricao[0] != "navio":
		# O convidado não roda `take_damage`: a piscada e o tranco saem da mesma queda de vida (a paralisia é do anfitrião).
		var desenho := Fantoches.desenho(no)
		for nome in ["Modelo", "Corpo"]:
			if desenho == null:
				desenho = no.get_node_or_null(nome) as Node3D
		if desenho == null:
			desenho = _desenho(no)                             # marcador: o primeiro nó 3D que não é rótulo
		if no is AnimalDaIlha and no.has_meta("chave_coop"):
			(no as AnimalDaIlha).animador.tomar_dano()         # o tranco do bicho é o do animador dele
			FxUtil.flash_dano(desenho)
		else:
			ReacaoDeGolpe.ao_ferir(no, desenho, Vector3.ZERO, Vector3.ZERO, 0.0, false)
		no.set_meta("ferido_coop_ms", Time.get_ticks_msec())
	no.set_meta("vida_coop", vida)
	# A barra do chefe e o resto da HUD leem o corpo: sem isto mostravam a vida de fábrica do fantoche (24/12/2026).
	if no.get("health") != null:
		if maxima > 0 and no.get("max_health") != null:
			no.set("max_health", float(maxima))
		no.set("health", vida)
	rotulo.text = ("❤ %d / %d" % [int(ceil(vida)), maxima]) if maxima > 0 else "❤ %d" % int(ceil(vida))
	_vidas_pendentes.erase(chave)


static func _desenho(no: Node3D) -> Node3D:
	for filho in no.get_children():
		if filho is Node3D and not filho is Label3D:
			return filho
	return null


## Convidado: há um barco do anfitrião a até `alcance` metros?
func navio_perto(de: Vector3, alcance: float) -> bool:
	for chave in _alvos:
		if str((_alvos[chave] as Array)[3]).begins_with("navio|") and ((_alvos[chave] as Array)[0] as Vector3).distance_to(de) <= alcance:
			return true
	return false


## Convidado: o nó que representa a entidade `chave` (peça do mapa ou marcador), ou null.
func no_de(chave: String) -> Node3D:
	var no := _achar(chave)
	return no if no != null else _vivo(_marcadores.get(chave))


func vida_mostrada(chave: String) -> String:
	var no := _achar(chave)
	if no == null:
		no = _vivo(_marcadores.get(chave))
	var r := no.get_node_or_null("VidaCoop") as Label3D if no != null else null
	return r.text if r != null else ""


## Nó guardado ainda vivo, ou null. `x as Node3D` num objeto JÁ LIBERADO dá erro antes do `is_instance_valid` (04/12/2026: com a descarga de
## ilhas do convidado consertada, os nós da ilha que sai são liberados e o cache os guardava: 14 mil erros "cast a freed object" numa sonda).
static func _vivo(v: Variant) -> Node3D:
	return v as Node3D if is_instance_valid(v) else null


func _achar(chave: String) -> Node3D:
	if chave.begins_with("~"):
		return null                                             # só existe no servidor: aqui vira marcador
	var no := _vivo(_cache.get(chave))
	if is_instance_valid(no):
		return no
	no = raiz.get_node_or_null(NodePath(chave)) as Node3D if raiz != null else null
	if no != null:
		_cache[chave] = no
		var m := _vivo(_marcadores.get(chave))                 # a peça de verdade carregou: o marcador sai
		if is_instance_valid(m):
			m.queue_free()
		_marcadores.erase(chave)
	return no


## Fantoche: parado o corpo (sem IA nem física), os clipes, a camada de vida e as juntas seguem.
static func acordar_visual(corpo: Node) -> void:
	for no in corpo.find_children("*", "AnimationPlayer", true, false):
		no.process_mode = Node.PROCESS_MODE_PAUSABLE
	for filho in corpo.get_children():
		if filho is VidaDoNpc or filho is Articulacoes or filho is AtiradorDeMosquete:
			filho.process_mode = Node.PROCESS_MODE_PAUSABLE
		if filho is AtiradorDeMosquete:                             # só segura a arma e desenha o laser que o anfitrião manda
			(filho as AtiradorDeMosquete).so_visual = true


## Um bicho de verdade (modelo da biblioteca, animador) SEM processamento próprio: quem o move é o espelho. Null se a espécie não existe aqui.
func _fantoche_de_animal(especie: String) -> Node3D:
	var bib := MapaMontador.biblioteca_em_uso()
	if bib == null or not bib.tem(especie):
		return null
	var ficha: Dictionary = bib.ficha_de_animal(especie)
	if ficha.is_empty():
		return null
	var bicho := AnimalDaIlha.new()
	bicho.montar(bib, especie, ficha, {})
	bicho.collision_layer = 0
	bicho.collision_mask = 0
	bicho.process_mode = Node.PROCESS_MODE_DISABLED
	acordar_visual(bicho)
	bicho.remove_from_group(&"enemy")                           # é só imagem: nada no convidado deve tratá-lo como inimigo de verdade
	bicho.remove_from_group(&"animais")
	bicho.remove_from_group(AlvosDeGolpe.GRUPO)
	return bicho


## O MESMO corpo do inimigo que nasceu em jogo no anfitrião, parado (quem o move e anima é o espelho). Null se a ficha não existe aqui.
func _fantoche_de_personagem(descricao: String) -> Node3D:
	var c := descricao.split("|")
	if c.size() < 6:
		return null
	var ficha := DadosEastBlue.ficha(c[1]).duplicate(true)
	if ficha.is_empty():
		return null
	ficha["nome"] = c[3]
	ficha["chefe"] = "c" in c[4]
	var p := PersonagemMinePiece.new()
	p.set_meta("corpo", c[2])
	var semente := 0 if "m" in c[4] else 2                          # a semente decide quem leva o mosquete (ver `montar`)
	if "k" in c[4]:
		p.set_meta("capitao", true)
		semente = maxi(VariantesDeHumanoide.capitaes(c[1]).find(c[2]), 0)
	p.set_meta("semente_da_variante", semente)
	p.montar(ficha, c[2])
	p.collision_layer = 0
	p.collision_mask = 0
	p.process_mode = Node.PROCESS_MODE_DISABLED
	acordar_visual(p)
	p.add_to_group("fantoche_coop")
	for grupo in [&"enemy", &"npc", &"personagens_east_blue", StringName(BarrasDeChefes.GRUPO), StringName(AlvosDeGolpe.GRUPO)]:
		if p.is_in_group(grupo):                                    # é só imagem: o clique acha o alvo por `alvos_conhecidos`
			p.remove_from_group(grupo)
	return p


## As crises que o anfitrião perdeu (`consequencias/`): quem morreu some e o túmulo aparece, também para quem entra depois.
@rpc("authority", "call_remote", "reliable")
func crises_perdidas(ids: PackedStringArray) -> void:
	var cena := get_tree().current_scene
	if not multiplayer.is_server() and cena != null and cena.has_method("receber_crises"):
		cena.receber_crises(ids)


## O que o anfitrião leu sobre uma crise (começou, está acabando, perdeu): o convidado lê a mesma faixa.
@rpc("authority", "call_remote", "reliable")
func aviso_de_crise(texto: String) -> void:
	var cena := get_tree().current_scene
	if not multiplayer.is_server() and cena != null and cena.has_method("receber_crises"):
		preload("res://src/ui/aviso_de_crise.gd").mostrar(cena, texto)


@rpc("authority", "call_remote", "reliable")
func vila_destruida() -> void:
	var cena := get_tree().current_scene
	if not multiplayer.is_server() and cena != null and cena.has_method("destruir_vila"):
		cena.destruir_vila()


## Só o casco (sem física, sem leme): quem move é o espelho.
func _fantoche_de_navio(descricao: String) -> Node3D:
	var p := descricao.split("|")
	var no := Node3D.new()
	var medidas := p[2].split(",")
	var tamanho := Vector3(float(medidas[0]), float(medidas[1]), float(medidas[2]))
	var bib := MapaMontador.biblioteca_em_uso()
	if bib != null and bib.tem(p[1]):
		var modelo := bib.instanciar(p[1])
		var perfil: Dictionary = preload("res://src/historia/navios/perfil_barco.gd").criar(bib, p[1], tamanho)
		var orientacao := Node3D.new()
		orientacao.rotation.y = perfil["yaw_modelo"]
		no.add_child(orientacao)
		modelo.scale = perfil["escala"]
		modelo.position = -perfil["origem_arquivo"] * perfil["escala"]
		orientacao.add_child(modelo)
		var topo := float((perfil["tamanho_casco"] as Vector3).y)
		for m: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
			var caixa := m.get_aabb()
			var t := m.transform
			var pai := m.get_parent()
			while pai != no and pai is Node3D:
				t = (pai as Node3D).transform * t
				pai = pai.get_parent()
			topo = maxf(topo, (t * caixa).end.y)
		no.set_meta("altura_do_rotulo", topo + 2.5)
	return no


func _fantoche_de_aliado(descricao: String) -> Node3D:
	var p := descricao.split("|")
	var no := Node3D.new()
	var corpo: Node3D = VariantesDeHumanoide.objeto_de_cena(p[1], true) if p[1].begins_with("pi_") else null
	var bib := MapaMontador.biblioteca_em_uso()
	if corpo == null and bib != null and bib.tem(p[1]):
		corpo = preload("res://src/historia/navios/tripulacao.gd").ajustar_ao_chao(bib.instanciar(p[1]), EscalaDoJogador.ALTURA_NO_MODO_HISTORIA)
	if corpo == null:                                           # sem arte: cápsula, nunca invisível
		var mi := MeshInstance3D.new()
		mi.mesh = CapsuleMesh.new()
		mi.position.y = 0.9
		corpo = mi
	no.add_child(corpo)
	VidaDoNpc.instalar(no, corpo)
	var nome := Label3D.new()
	nome.name = "Nome"
	nome.text = p[2]
	nome.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nome.font_size = 40
	nome.outline_size = 10
	nome.pixel_size = 0.0035
	nome.position.y = 1.9
	no.add_child(nome)
	return no


## Marcador (cápsula colorida) para uma entidade do servidor sem nó correspondente aqui: vermelho = inimigo, verde = NPC, cinza = outro.
func _marcador(chave: String, tipo: int, onde: Vector3, visual := "", yaw := 0.0) -> Node3D:
	var m := _vivo(_marcadores.get(chave))
	if is_instance_valid(m):
		return m
	if visual.begins_with("navio|") or visual.begins_with("aliado|") or visual.begins_with("pirata|") or visual.begins_with("efeito|"):
		var copia: Node3D
		if visual.begins_with("efeito|"):
			copia = preload("res://src/historia/mar/perigos_do_mar.gd").so_o_visual(visual.get_slice("|", 1))
		else:
			copia = _fantoche_de_aliado(visual) if visual.begins_with("aliado|") else _fantoche_de_navio(visual)
		copia.name = "marcador_" + chave.replace("/", "_").replace("@", "_").replace("~", "t")
		copia.set_meta("chave_coop", chave)
		raiz.add_child(copia)
		copia.global_position = onde
		_marcadores[chave] = copia
		return copia
	if visual.get_slice("|", 0) in Fantoches.TIPOS:
		var corpo := Fantoches.montar(visual, raiz, onde, yaw, "marcador_" + chave.replace("/", "_").replace("@", "_").replace("~", "t"))
		if corpo != null:
			corpo.set_meta("chave_coop", chave)
			_marcadores[chave] = corpo
			return corpo
	elif visual != "":
		var bicho := _fantoche_de_personagem(visual) if visual.begins_with("pers|") else _fantoche_de_animal(visual)
		if bicho != null:
			bicho.name = "marcador_" + chave.replace("/", "_").replace("@", "_").replace("~", "t")
			bicho.set_meta("chave_coop", chave)
			raiz.add_child(bicho)
			bicho.global_position = onde
			_marcadores[chave] = bicho
			return bicho
	m = Node3D.new()
	m.name = "marcador_" + chave.replace("/", "_").replace("@", "_").replace("~", "t")
	m.set_meta("chave_coop", chave)
	var mi := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.35
	cap.height = 1.7
	mi.mesh = cap
	mi.position = Vector3(0.0, 0.85, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = [Color(0.85, 0.2, 0.15), Color(0.25, 0.7, 0.3), Color(0.6, 0.6, 0.65)][clampi(tipo, 0, 2)]
	mat.emission_enabled = true
	mat.emission = mat.albedo_color * 0.35
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(mi)
	raiz.add_child(m)
	m.global_position = onde
	VidaDoNpc.instalar(m, m)
	_marcadores[chave] = m
	return m


@rpc("authority", "call_remote", "unreliable")
func _receber(rodada: int, chaves: PackedStringArray, pos: PackedVector3Array, giro: PackedFloat32Array, tipos: PackedByteArray, vidas: PackedFloat32Array, visuais: PackedStringArray) -> void:
	if multiplayer.is_server() or raiz == null:
		return
	for i in chaves.size():
		if _removidos.has(chaves[i]):                          # saiu do jogo: um pacote de ANTES da remoção que chegue depois não a traz de volta
			if rodada <= int((_removidos[chaves[i]] as Array)[0]):
				continue
			_removidos.erase(chaves[i])
		_alvos[chaves[i]] = [pos[i], giro[i], tipos[i], visuais[i]]
		_mostrar_vida(chaves[i], vidas[i])
		var no := _achar(chaves[i])
		if no != null and no.global_position.distance_to(pos[i]) > 6.0:
			no.global_position = pos[i]                    # muito longe (primeiro pacote, teleporte): encaixa na hora


@rpc("authority", "call_remote", "unreliable")
func _hora_do_anfitriao(hora: float, vento: Vector3) -> void:
	var ciclo := get_tree().get_first_node_in_group("ciclo_dia_noite") as CicloDiaNoite
	if ciclo != null and not multiplayer.is_server():
		ciclo.definir_hora(hora)
	var clima := get_tree().get_first_node_in_group(VentoDoMar.GRUPO) as VentoDoMar
	if clima != null and not multiplayer.is_server():
		clima.rumo = vento.x
		clima.forca = vento.y
		clima.chuva = vento.z


@rpc("authority", "call_remote", "reliable")
func _remover(rodada: int, chaves: PackedStringArray) -> void:
	if multiplayer.is_server():
		return
	if raiz == null:                                              # convidado ainda carregando o mapa: aplica quando ele existir
		_remocoes_na_carga.append([rodada, chaves])
		return
	var agora := Time.get_ticks_msec()
	for k in _removidos.keys():
		if agora - int((_removidos[k] as Array)[1]) > LAPIDE_MS:
			_removidos.erase(k)
	for k in chaves:
		_removidos[k] = [rodada, agora]
		_vidas_pendentes.erase(k)
		var no := _achar(k)
		if no == null:
			no = _vivo(_marcadores.get(k))
		if is_instance_valid(no):
			# Sumiu logo depois de apanhar = morreu: cai em vez de sumir seco.
			if Time.get_ticks_msec() - int(no.get_meta("ferido_coop_ms", -100000)) < 4000 and not str((_alvos.get(k, ["", "", "", ""]) as Array)[3]).begins_with("navio|"):
				var desenho := Fantoches.desenho(no)
				if desenho == null:
					desenho = no.get_node_or_null("Modelo") as Node3D
				VidaDoNpc.queda(no, desenho if desenho != null else _desenho(no))
			no.queue_free()
		_marcadores.erase(k)
		_alvos.erase(k)
		_cache.erase(k)


# ------------------------------------------------------------------ aviso vermelho dos inimigos (12/12/2026)
## O host (único que roda a IA) manda UM evento por aviso; o convidado só DESENHA o disco/faixa e o enche pelo relógio local (duração + atraso vêm no evento). Confiável, sem
## retrato para quem entra no meio (o aviso dura ≤ 1,5 s). A área sai da geometria do início do aviso; se a mira segue o alvo, `acompanhar_aviso` corrige.
## Golpe de fera, canhão ou outro que desenha o próprio `AvisoVermelho` (23/12/2026): `difundir_desenho` ao mostrar e `acompanhar_aviso` enquanto segue; esconder ou
## soltar o desenho antes da hora já apaga o do convidado.
const AvisoVermelho := preload("res://src/historia/bosses/gorila_rei/aviso_vermelho.gd")
const GolpeDeChefeRemoto := preload("res://src/historia/east_blue/golpe_de_chefe_remoto.gd")
const FORMA_DISCO := 0
const FORMA_FAIXA := 2
const FORMA_ANEL := 1                                      # a = centro, b − a = raio interno em x, medida = raio
const FORMA_CONE := 3                                      # a = vértice, b = ponta no rumo, medida = meio ângulo (rad)
const FORMA_VENTO := 4                                     # preparo da Harpia: a = centro, b − a = rumo, medida = raio
const FORMA_XIS := 6                                       # a = centro, b = ponta no rumo (meio comprimento), medida = largura
const FORMA_MEIA_LUA := 7                                  # a = centro, b = ponta no rumo, medida = raio
const FORMA_HEXAGONO := 8                                  # a = centro, medida = do centro ao meio do lado
const FORMA_TORNADO := 5                                   # a = pé, medida = raio
const VentoDaHarpia := preload("res://src/historia/bosses/harpia/vento_harpia.gd")
const ESTILO_COMUM := 2                                    # `AvisoVermelho.Nivel.PESADO`, sem símbolo próprio
const SEGUE_MS := 100                                      # de quanto em quanto tempo a mira que segue o alvo é corrigida no convidado
var _aviso_n := 0                                          # servidor: número do último aviso mandado
var _avisos_locais: Array = []                             # convidado: [nó, início_ms, atraso_s, duração_s, parou_ms (0 = enchendo), geometria {forma, a, b, medida, fica, ir, travado, estourou}]
const PAUSA_MAXIMA_MS := 3000                              # convidado: a retomada não chegou (anfitrião caiu): o vermelho não fica preso


## Servidor: manda o aviso aos convidados. Sem sala (jogo solo) não faz nada.
## `desenho` = o aviso do anfitrião: se ele sair de cena antes da hora (golpe cancelado, dono sumiu), o do convidado sai junto.
## `fica` = s que ele continua cheio depois de encher (o salto, a corrida, a pedra no ar).
static func difundir_aviso(arvore: SceneTree, forma: int, a: Vector3, b: Vector3, medida: float, duracao: float, atraso: float, desenho: Node = null, fica := 0.0) -> void:
	if arvore == null or arvore.current_scene == null:
		return
	var espelho := arvore.current_scene.get_node_or_null("EspelhoDeEntidades") as EspelhoDeEntidades
	if espelho == null or not espelho.multiplayer.has_multiplayer_peer() or not espelho.multiplayer.is_server():
		return
	espelho._aviso_n += 1
	var n: int = espelho._aviso_n
	var estilo: Variant = desenho.get("estilo") if desenho != null else null          # cor do perigo e símbolo
	espelho._difundir(&"_aviso", [forma, a, b, medida, duracao, atraso, n, fica, int(estilo) if estilo != null else ESTILO_COMUM])
	if desenho != null:
		desenho.set_meta("aviso_n", n)
		desenho.set_meta("aviso_ate", Time.get_ticks_msec() + int((duracao + fica + atraso) * 1000.0) - 60)      # a pausa do chefe empurra este prazo
		desenho.remove_meta("aviso_parou")
		if not desenho.has_meta("aviso_ligado"):                    # o desenho reaproveitado liga uma vez só
			desenho.set_meta("aviso_ligado", true)
			desenho.tree_exiting.connect(espelho._apagar_no_convidado.bind(desenho))


## Servidor: o mesmo aviso, lido do próprio desenho (`AvisoVermelho` já formado; com `forma` e `medida`, qualquer Node3D: o vento da Harpia).
## Serve ao desenho que o dono reaproveita: escondê-lo antes da hora também apaga o do convidado.
static func difundir_desenho(desenho: Node3D, duracao: float, fica := 0.0, forma := -1, medida := 0.0) -> void:
	if _com_convidado(desenho) == null:
		return
	if forma < 0:
		forma = int(desenho.get("forma"))
		medida = float(desenho.get("largura" if forma in [FORMA_FAIXA, FORMA_XIS] else ("abertura" if forma == FORMA_CONE else "raio")))
	var g := _geometria(desenho)
	var novo := not desenho.has_meta("aviso_ligado")
	difundir_aviso(desenho.get_tree(), forma, g[0], g[1], medida, duracao, 0.0, desenho, fica)
	desenho.set_meta("aviso_segue_em", Time.get_ticks_msec() + SEGUE_MS)
	if novo:
		desenho.visibility_changed.connect(_com_convidado(desenho)._apagar_no_convidado.bind(desenho, true))


## Servidor: a mira ainda segue o alvo. Pode ser chamada a cada quadro: manda no máximo uma correção a cada `SEGUE_MS`, só se mudou de lugar.
## `travou` = a área não muda mais (este não pode se perder).
static func acompanhar_aviso(desenho: Node3D, travou := false) -> void:
	if not desenho.has_meta("aviso_n") or (not travou and Time.get_ticks_msec() < int(desenho.get_meta("aviso_segue_em", 0))):
		return
	var espelho := _com_convidado(desenho)
	if espelho == null:
		return
	desenho.set_meta("aviso_segue_em", Time.get_ticks_msec() + SEGUE_MS)
	var g := _geometria(desenho)
	if travou:
		espelho._difundir(&"_aviso_travou", [int(desenho.get_meta("aviso_n")), g[0], g[1]])
	elif g != desenho.get_meta("aviso_g", []):
		desenho.set_meta("aviso_g", g)
		espelho._difundir(&"_aviso_segue", [int(desenho.get_meta("aviso_n")), g[0], g[1]])


## [a, b] do desenho, no formato das FORMA_*.
static func _geometria(desenho: Node3D) -> Array:
	if not "raio_interno" in desenho:
		return [desenho.global_position, desenho.global_position - desenho.global_basis.z]
	match int(desenho.get("forma")):
		FORMA_FAIXA:
			return [desenho.get("inicio"), desenho.get("fim")]
		FORMA_ANEL:
			return [desenho.get("centro"), (desenho.get("centro") as Vector3) + Vector3(float(desenho.get("raio_interno")), 0, 0)]
		FORMA_CONE, FORMA_XIS, FORMA_MEIA_LUA:
			return [desenho.get("centro"), (desenho.get("centro") as Vector3) + (desenho.get("rumo") as Vector3) * float(desenho.get("raio"))]
	return [desenho.get("centro"), desenho.get("centro")]


## Servidor: o desenho daqui saiu (ou se escondeu). Antes da hora, o do convidado sai junto.
func _apagar_no_convidado(desenho: Node, so_escondeu := false) -> void:
	if not desenho.has_meta("aviso_n") or (so_escondeu and bool(desenho.get("visible"))):
		return
	var n := int(desenho.get_meta("aviso_n"))
	desenho.remove_meta("aviso_n")
	if (desenho.has_meta("aviso_parou") or Time.get_ticks_msec() < int(desenho.get_meta("aviso_ate"))) and is_inside_tree() \
			and multiplayer.has_multiplayer_peer() and not multiplayer.get_peers().is_empty():
		_difundir(&"_aviso_cancelado", [n])


@rpc("authority", "call_remote", "reliable")
func _aviso(forma: int, a: Vector3, b: Vector3, medida: float, duracao: float, atraso: float, n := 0, fica := 0.0, estilo := ESTILO_COMUM) -> void:
	if multiplayer.is_server() or raiz == null:
		return
	desenhar_aviso(forma, a, b, medida, duracao, atraso, fica, estilo).set_meta("aviso_n", n)


@rpc("authority", "call_remote", "unreliable_ordered")
func _aviso_segue(n: int, a: Vector3, b: Vector3) -> void:
	_mover_aviso(n, a, b, false)


@rpc("authority", "call_remote", "reliable")
func _aviso_travou(n: int, a: Vector3, b: Vector3) -> void:
	_mover_aviso(n, a, b, true)


func _mover_aviso(n: int, a: Vector3, b: Vector3, travou: bool) -> void:
	if multiplayer.is_server():
		return
	for p in _avisos_locais:
		if is_instance_valid(p[0]) and int((p[0] as Node).get_meta("aviso_n", 0)) == n and not p[5].travado:      # um "segue" atrasado não destrava
			p[5].ir = [a, b]
			p[5].travado = travou


## O golpe foi cortado no anfitrião (paralisia, captura, morte): o vermelho não pode continuar enchendo aqui.
@rpc("authority", "call_remote", "reliable")
func _aviso_cancelado(n: int) -> void:
	if multiplayer.is_server():
		return
	for p in _avisos_locais:
		if is_instance_valid(p[0]) and int((p[0] as Node).get_meta("aviso_n", 0)) == n:
			(p[0] as Node).queue_free()


## Servidor: o golpe do chefe pausou ou retomou (paralisia de 0,25 s): o vermelho, o projétil, a onda e o gesto param também no convidado.
## `desenho` = o aviso deste golpe (pode já ter saído).
static func difundir_pausa(quem: Node, desenho: Variant, sim: bool) -> void:
	var n := 0
	if is_instance_valid(desenho) and (desenho as Node).has_meta("aviso_n"):
		var d := desenho as Node
		n = int(d.get_meta("aviso_n"))
		if sim:
			d.set_meta("aviso_parou", Time.get_ticks_msec())
		elif d.has_meta("aviso_parou"):
			d.set_meta("aviso_ate", int(d.get_meta("aviso_ate")) + Time.get_ticks_msec() - int(d.get_meta("aviso_parou")))
			d.remove_meta("aviso_parou")
	var espelho := _com_convidado(quem)
	if espelho != null:
		espelho._difundir(&"_pausa", [espelho._chave_no_servidor(quem), n, sim])


@rpc("authority", "call_remote", "reliable")
func _pausa(chave: String, n: int, sim: bool) -> void:
	if multiplayer.is_server() or raiz == null:
		return
	for p in _avisos_locais:
		if n > 0 and is_instance_valid(p[0]) and int((p[0] as Node).get_meta("aviso_n", 0)) == n:
			if sim and int(p[4]) == 0:
				p[4] = Time.get_ticks_msec()
			elif not sim and int(p[4]) > 0:
				p[1] = int(p[1]) + Time.get_ticks_msec() - int(p[4])
				p[4] = 0
	var no := _entidade(chave)
	if no != null:
		GolpeDeChefeRemoto.pausar(no, sim)


## Servidor: o espelho desta cena se há convidado na sala e `quem` está nela; senão null (jogo solo não manda nada).
static func _com_convidado(quem: Node) -> EspelhoDeEntidades:
	if not is_instance_valid(quem) or not quem.is_inside_tree() or quem.get_tree().current_scene == null:
		return null
	var cena := quem.get_tree().current_scene
	var espelho := cena.get_node_or_null("EspelhoDeEntidades") as EspelhoDeEntidades
	if espelho == null or espelho.raiz == null or not espelho.multiplayer.has_multiplayer_peer() or not espelho.multiplayer.is_server() \
			or espelho.multiplayer.get_peers().is_empty() or not cena.is_ancestor_of(quem):
		return null
	return espelho


## Convidado: o nó desta entidade aqui (peça do mapa ou fantoche), ou null.
func _entidade(chave: String) -> Node3D:
	var no := _achar(chave)
	return no if no != null else _vivo(_marcadores.get(chave))


## Servidor: a onda da Tashigi saiu; o convidado desenha a mesma (só imagem).
static func difundir_onda(quem: Node3D, de: Vector3, ate: Vector3, graus: float, duracao: float) -> void:
	var espelho := _com_convidado(quem)
	if espelho != null:
		espelho._difundir(&"_onda", [espelho._chave_no_servidor(quem), de, ate, graus, duracao])


@rpc("authority", "call_remote", "reliable")
func _onda(chave: String, de: Vector3, ate: Vector3, graus: float, duracao: float) -> void:
	if multiplayer.is_server() or raiz == null:
		return
	var onda := OficialDaMarinha.desenhar_onda(raiz, de, ate, graus, clampf(duracao, 0.02, 5.0))
	var no := _entidade(chave)
	if no != null:
		GolpeDeChefeRemoto.guardar(no, onda)                     # a pausa do chefe para o voo


## Servidor: o mosquete mira (`AtiradorDeMosquete.Mira`). Começo, trava e fim não podem se perder; o ponto que segue o alvo pode.
static func difundir_mira(quem: Node3D, fase: int, ponto: Vector3) -> void:
	var espelho := _com_convidado(quem)
	if espelho == null:
		return
	if fase == AtiradorDeMosquete.Mira.SEGUE:
		espelho._difundir(&"_mira_segue", [espelho._chave_no_servidor(quem), ponto])
	else:
		espelho._difundir(&"_mira", [espelho._chave_no_servidor(quem), fase, ponto])


@rpc("authority", "call_remote", "unreliable")
func _mira_segue(chave: String, ponto: Vector3) -> void:
	_mira(chave, AtiradorDeMosquete.Mira.SEGUE, ponto)


@rpc("authority", "call_remote", "reliable")
func _mira(chave: String, fase: int, ponto: Vector3) -> void:
	if multiplayer.is_server() or raiz == null:
		return
	var no := _entidade(chave)
	var atirador := no.get_node_or_null("AtiradorDeMosquete") as AtiradorDeMosquete if no != null else null
	if atirador != null:
		atirador.ver_mira(fase, ponto)


## Servidor: o nome da entidade nos pacotes ("~" = fora da raiz do mapa).
func _chave_no_servidor(no: Node) -> String:
	return String(raiz.get_path_to(no)) if raiz.is_ancestor_of(no) else "~" + String(get_tree().current_scene.get_path_to(no))


## Servidor: o personagem do mapa tocou um clipe de golpe/técnica; o fantoche dele no convidado toca o mesmo. Sem sala não faz nada.
static func difundir_clipe(quem: Node, clipe: String, duracao: float) -> void:
	var espelho := _com_convidado(quem)
	if espelho == null:
		return
	espelho._difundir(&"_clipe", [espelho._chave_no_servidor(quem), clipe, duracao])


@rpc("authority", "call_remote", "reliable")
func _clipe(chave: String, clipe: String, duracao: float) -> void:
	if multiplayer.is_server() or raiz == null:
		return
	var achado := _entidade(chave)
	if achado != null and achado.has_meta("personagem_selvagem"):
		achado.call("tocar_clipe", clipe, duracao)
		return
	var no := achado as PersonagemMinePiece
	if no == null:
		return
	if clipe.is_empty():
		no.tocar_tecnica("")                                    # fim da pose sustentada: volta ao ciclo
	else:
		no.tocar_clipe(clipe, duracao)


## Servidor: o golpe próprio de um chefe mudou de etapa (nome, voo, contato, fim); o convidado mostra a mesma imagem. Vale também para quem aqui é "~" (chefe de arco).
static func difundir_golpe(quem: Node3D, etapa: int, chave_do_golpe: String, indice: int, area: Dictionary, de: Vector3, altura: float) -> void:
	var espelho := _com_convidado(quem)
	if espelho == null:
		return
	espelho._difundir(&"_golpe_de_chefe", [espelho._chave_no_servidor(quem), etapa, chave_do_golpe, indice, area.a, area.dir, float(area.comprimento), de, altura])


@rpc("authority", "call_remote", "reliable")
func _golpe_de_chefe(chave: String, etapa: int, chave_do_golpe: String, indice: int, a: Vector3, dir: Vector3, comprimento: float, de: Vector3, altura: float) -> void:
	if multiplayer.is_server() or raiz == null:
		return
	var no := _achar(chave)
	if no == null:
		no = _vivo(_marcadores.get(chave))
	if no != null:
		GolpeDeChefeRemoto.mostrar(no, etapa, chave_do_golpe, indice, a, dir, comprimento, de, altura)


## Desenha o aviso neste processo (o convidado chama pelo RPC; público para o teste).
func desenhar_aviso(forma: int, a: Vector3, b: Vector3, medida: float, duracao: float, atraso: float, fica := 0.0, estilo := ESTILO_COMUM) -> Node:
	var aviso: Node3D = VentoDaHarpia.new() if forma in [FORMA_VENTO, FORMA_TORNADO] else AvisoVermelho.new()
	aviso.name = "AvisoDoHost"
	raiz.add_child(aviso)
	if forma in [FORMA_VENTO, FORMA_TORNADO]:
		aviso.call("configurar", "tornado" if forma == FORMA_TORNADO else "preparacao", medida, 7.0 if forma == FORMA_TORNADO else medida + 1.0)
	else:
		aviso.call("vestir", estilo)
	_formar_aviso(aviso, forma, a, b, medida)
	aviso.visible = atraso <= 0.0
	_avisos_locais.append([aviso, Time.get_ticks_msec(), atraso, maxf(duracao, 0.05), 0,
		{"forma": forma, "a": a, "b": b, "medida": medida, "fica": fica, "ir": [], "travado": false, "estourou": false}])
	return aviso


static func _formar_aviso(aviso: Node3D, forma: int, a: Vector3, b: Vector3, medida: float) -> void:
	match forma:
		FORMA_FAIXA:
			aviso.call("faixa", a, b, maxf(medida, 1.0))
		FORMA_ANEL:
			aviso.call("anel", a, absf(b.x - a.x), medida)
		FORMA_CONE:
			aviso.call("cone", a, b - a, a.distance_to(b), medida)
		FORMA_XIS:
			aviso.call("xis", a, b - a, a.distance_to(b) * 2.0, medida)
		FORMA_MEIA_LUA:
			aviso.call("meia_lua", a, b - a, medida)
		FORMA_HEXAGONO:
			aviso.call("hexagono", a, medida)
		FORMA_VENTO, FORMA_TORNADO:
			aviso.global_position = a
			if forma == FORMA_VENTO and a.distance_squared_to(b) > 0.001:
				var rumo := (b - a).normalized()
				aviso.global_basis = Basis.looking_at(rumo, Vector3.UP if absf(rumo.y) < 0.99 else Vector3.RIGHT)
		_:
			aviso.call("disco", a, maxf(medida, 1.0))


## O vento da Harpia enche como no anfitrião (`combate_harpia._apresentar`, `tornado_vendaval`). `f` = fração da duração.
static func _encher_aviso(aviso: Node3D, forma: int, f: float, duracao: float) -> void:
	if forma == FORMA_VENTO:
		aviso.call("atualizar", f * duracao, lerpf(0.15, 0.95, smoothstep(0.0, 1.0, f)))
	elif forma == FORMA_TORNADO:
		aviso.call("atualizar", f * duracao, minf(f * duracao / 0.2, (1.0 - f) * duracao / 0.3))
	else:
		aviso.call("preencher", clampf(f, 0.0, 1.0))


func _avisos_locais_passo() -> void:
	var seguem: Array = []
	for p in _avisos_locais:
		if not is_instance_valid(p[0]):
			continue
		var parou := int(p[4])
		if parou > 0 and Time.get_ticks_msec() - parou > PAUSA_MAXIMA_MS:
			(p[0] as Node).queue_free()
			continue
		var passou := ((parou if parou > 0 else Time.get_ticks_msec()) - int(p[1])) / 1000.0
		var f := (passou - float(p[2])) / float(p[3])
		var aviso := p[0] as Node3D
		var g: Dictionary = p[5]
		if not (g.ir as Array).is_empty():                       # a mira segue o alvo: desliza até a última correção; travada, vai direto
			var k := 1.0 if g.travado else clampf(get_physics_process_delta_time() * 14.0, 0.0, 1.0)
			g.a = (g.a as Vector3).lerp(g.ir[0], k)
			g.b = (g.b as Vector3).lerp(g.ir[1], k)
			_formar_aviso(aviso, g.forma, g.a, g.b, g.medida)
			if g.travado:
				g.ir = []
		aviso.visible = f >= 0.0
		var depois := passou - float(p[2]) - float(p[3]) - float(g.fica)      # s desde o contato
		if depois >= (0.0 if int(g.forma) in [FORMA_VENTO, FORMA_TORNADO] else 0.3):
			aviso.queue_free()                                   # 0,3 s depois do golpe some (o host acende e apaga igual)
			continue
		if not g.estourou:
			_encher_aviso(aviso, g.forma, f, p[3])
			if depois >= 0.0:
				g.estourou = true
				aviso.call("estourar")
		seguem.append(p)
	_avisos_locais = seguem
