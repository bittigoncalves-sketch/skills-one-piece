class_name EspelhoDeEntidades
extends Node
## ESPELHO DE ENTIDADES do co-op do Modo História (30/11/2026, docs/MODO_HISTORIA_COOP_PLANO.md, etapa 2a).
##
## O anfitrião roda inimigos e NPCs (IA, dano, morte). O convidado monta as MESMAS peças do mapa (cada uma é um nó com o `id` da peça como nome, sob a raiz do mapa) e
## este nó, que existe nos dois lados com o MESMO caminho, mantém os nós do convidado alinhados com os do servidor:
##   · a cada 0,1 s o servidor manda (caminho relativo à raiz, posição, giro) só de quem MUDOU, em pacote não confiável (perder um não importa);
##   · quando uma entidade some no servidor (morreu, foi liberada), manda a lista por canal confiável e o convidado apaga o nó dele.
## Só vê: o convidado ainda não luta contra essas entidades (etapa 2b) e criaturas que nascem em tempo de jogo (sem nó fixo no mapa) ainda não são espelhadas (etapa 3).

const PERIODO := 0.1
const PERIODO_CHEIO := 5.0                              # retrato COMPLETO a cada tanto: quem entra no meio e as entidades paradas (que nunca "mudam") ficam conhecidas
const LOTE := 8                                        # entidades por pacote: ~90 bytes cada (chave+pos+tipo+vida+espécie), < 1 MTU (~1,4 KB). Com 20 o pacote fragmentava e sob perda/jitter fragmentos se perdiam (medido: 141 de 220 após 60 s a 5 % de perda)
const LIMIAR := 0.02                                   # m: menos que isso não vale um pacote
# 17/12/2026: os barcos da frota e os companheiros também são espelhados (o convidado vê o casco, a vida dele e quem segue o anfitrião).
const GRUPOS: Array[String] = ["enemy", "npc", "alvo_de_golpe", "barcos_historia", "pets_historia", "perigo_do_mar"]

## A raiz do mapa deste lado (servidor: a da história; convidado: a da cena enxuta).
var raiz: Node3D

var _t := 0.0
var _t_cheio := 0.0
var _vistos := {}                                      # servidor: caminho → true
var _ultimo := {}                                      # servidor: caminho → [pos, yaw]
var _t_hora := 0.0
var _alvos := {}                                       # convidado: caminho → [pos, yaw]
var _cache := {}                                       # convidado: caminho → nó
var _vidas_pendentes := {}                             # convidado: caminho → vida recebida antes de o nó existir
var _marcadores := {}                                  # convidado: caminho → marcador visual (entidade sem nó correspondente aqui)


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
			_hora_do_anfitriao.rpc(ciclo.hora, Vector3(clima.rumo, clima.forca, clima.chuva) if clima != null else Vector3.ZERO)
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
			if not (no is Node3D) or no.is_in_group("player"):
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
			var y: float = (no as Node3D).global_rotation.y
			var vida := -1.0                                       # -1 = sem vida conhecida
			var v: Variant = no.get("health")
			if v is float or v is int:
				vida = float(v)
			var antes: Array = _ultimo.get(chave, [])
			if antes.is_empty() or (antes[0] as Vector3).distance_to(p) > LIMIAR or absf(angle_difference(float(antes[1]), y)) > 0.02 or not is_equal_approx(float(antes[2]), vida):
				chaves.append(chave)
				pos.append(p)
				giro.append(y)
				tipos.append(0 if no.is_in_group("enemy") else (1 if no.is_in_group("npc") else 2))      # 0 inimigo, 1 NPC, 2 outro: a cor do marcador
				vidas.append(vida)
				visuais.append(_descrever(no))
				_ultimo[chave] = [p, y, vida]
	var sumidos := PackedStringArray()
	for k in _vistos:
		if not agora.has(k):
			sumidos.append(k)
			_ultimo.erase(k)
	_vistos = agora
	# Em LOTES pequenos: pacote não confiável maior que o MTU do ENet (~1,4 KB) SE PERDE (medido com o mapa real: 114 entidades num pacote só não chegavam).
	var i := 0
	while i < chaves.size():
		var fim := mini(i + LOTE, chaves.size())
		_receber.rpc(chaves.slice(i, fim), pos.slice(i, fim), giro.slice(i, fim), tipos.slice(i, fim), vidas.slice(i, fim), visuais.slice(i, fim))
		i = fim
	if not sumidos.is_empty():
		_remover.rpc(sumidos)


func _convidado(dt: float) -> void:
	var k := clampf(dt * 14.0, 0.0, 1.0)                  # suaviza entre pacotes de 10 Hz
	for chave in _alvos.keys():
		var no := _achar(chave)
		if no == null:
			no = _marcador(chave, int((_alvos[chave] as Array)[2]), (_alvos[chave] as Array)[0], String((_alvos[chave] as Array)[3]))      # sem peça aqui (NPC, besta, animal, spawn): um marcador visual no lugar
		if _vidas_pendentes.has(chave):
			_mostrar_vida(chave, float(_vidas_pendentes[chave]))
		var alvo: Array = _alvos[chave]
		var falta := Vector2(no.global_position.x - (alvo[0] as Vector3).x, no.global_position.z - (alvo[0] as Vector3).z).length()
		no.global_position = no.global_position.lerp(alvo[0], k)
		if falta > 0.12:                                      # ainda andando para o ponto novo: um pulinho de passo (os fantoches não têm animação própria)
			no.global_position.y += absf(sin(Time.get_ticks_msec() * 0.011 + float(chave.hash() % 7))) * 0.07
		no.global_rotation.y = lerp_angle(no.global_rotation.y, float(alvo[1]), k)


## O que o convidado precisa para montar o MESMO corpo: espécie do animal, "navio|modelo|x,y,z|vida máx" ou "aliado|modelo|nome|vida máx".
static func _descrever(no: Node) -> String:
	if no.is_in_group("barcos_historia"):
		var t: Vector3 = no.get_meta("tamanho_pedido", Vector3.ZERO)
		return "navio|%s|%f,%f,%f|%d" % [no.get("modelo_id"), t.x, t.y, t.z, roundi(float(no.get("max_health")))]
	if no.has_meta("efeito_coop"):
		return "efeito|%s" % no.get_meta("efeito_coop")
	if no.has_meta("casco_pirata"):
		return "pirata|galeao_pirata|12,14,26|%d" % roundi(float(no.get("max_health")))
	if no.has_meta("visual_coop"):
		return "aliado|%s|%d" % [no.get_meta("visual_coop"), roundi(float(no.get("max_health")))]
	var esp: Variant = no.get("especie") if no.is_in_group("animais") or no.is_in_group("pets_historia") else null
	return String(esp) if esp is String else ""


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
	if descricao.size() >= 3 and descricao[0] in ["navio", "aliado", "pirata"]:
		maxima = int(descricao[descricao.size() - 1])
		if descricao[0] != "aliado":
			rotulo.position.y = float(no.get_meta("altura_do_rotulo", 14.0))
			rotulo.pixel_size = 0.03
			rotulo.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	# convidado: o número de dano sai da queda da vida que o servidor informa (navio e companheiros do anfitrião são aliados)
	var antes := float(no.get_meta("vida_coop", -1.0))
	if antes > vida and no.is_inside_tree() and not (descricao[0] in ["navio", "aliado"]):
		DanoFlutuante.mostrar(get_tree(), no.global_position + Vector3.UP * 1.8, antes - vida)
	no.set_meta("vida_coop", vida)
	rotulo.text = ("❤ %d / %d" % [int(ceil(vida)), maxima]) if maxima > 0 else "❤ %d" % int(ceil(vida))
	_vidas_pendentes.erase(chave)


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
	bicho.remove_from_group(&"enemy")                           # é só imagem: nada no convidado deve tratá-lo como inimigo de verdade
	bicho.remove_from_group(&"animais")
	bicho.remove_from_group(AlvosDeGolpe.GRUPO)
	return bicho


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
func _marcador(chave: String, tipo: int, onde: Vector3, visual := "") -> Node3D:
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
	if visual != "":
		var bicho := _fantoche_de_animal(visual)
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
	_marcadores[chave] = m
	return m


@rpc("authority", "call_remote", "unreliable")
func _receber(chaves: PackedStringArray, pos: PackedVector3Array, giro: PackedFloat32Array, tipos: PackedByteArray, vidas: PackedFloat32Array, visuais: PackedStringArray) -> void:
	if multiplayer.is_server() or raiz == null:
		return
	for i in chaves.size():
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
func _remover(chaves: PackedStringArray) -> void:
	if multiplayer.is_server() or raiz == null:
		return
	for k in chaves:
		var no := _achar(k)
		if no == null:
			no = _vivo(_marcadores.get(k))
		if is_instance_valid(no):
			no.queue_free()
		_marcadores.erase(k)
		_alvos.erase(k)
		_cache.erase(k)


# ------------------------------------------------------------------ aviso vermelho dos inimigos (12/12/2026)
## O host (único que roda a IA) manda UM evento por aviso; o convidado só DESENHA o disco/faixa e o enche pelo relógio local (duração + atraso vêm no evento). Confiável, sem
## retrato para quem entra no meio (o aviso dura ≤ 1,5 s). A área sai da geometria do início do aviso: se o atacante andar enquanto carrega, o convidado vê a do início.
const AvisoVermelho := preload("res://src/historia/bosses/gorila_rei/aviso_vermelho.gd")
const FORMA_DISCO := 0
const FORMA_FAIXA := 2
var _avisos_locais: Array = []                             # convidado: [nó, início_ms, atraso_s, duração_s]


## Servidor: manda o aviso aos convidados. Sem sala (jogo solo) não faz nada.
static func difundir_aviso(arvore: SceneTree, forma: int, a: Vector3, b: Vector3, medida: float, duracao: float, atraso: float) -> void:
	if arvore == null or arvore.current_scene == null:
		return
	var espelho := arvore.current_scene.get_node_or_null("EspelhoDeEntidades") as EspelhoDeEntidades
	if espelho == null or not espelho.multiplayer.has_multiplayer_peer() or not espelho.multiplayer.is_server():
		return
	espelho._aviso.rpc(forma, a, b, medida, duracao, atraso)


@rpc("authority", "call_remote", "reliable")
func _aviso(forma: int, a: Vector3, b: Vector3, medida: float, duracao: float, atraso: float) -> void:
	if multiplayer.is_server() or raiz == null:
		return
	desenhar_aviso(forma, a, b, medida, duracao, atraso)


## Desenha o aviso neste processo (o convidado chama pelo RPC; público para o teste).
func desenhar_aviso(forma: int, a: Vector3, b: Vector3, medida: float, duracao: float, atraso: float) -> Node:
	var aviso: MeshInstance3D = AvisoVermelho.new()
	aviso.name = "AvisoDoHost"
	raiz.add_child(aviso)
	if forma == FORMA_FAIXA:
		aviso.call("faixa", a, b, maxf(medida, 1.0))
	else:
		aviso.call("disco", a, maxf(medida, 1.0))
	aviso.visible = atraso <= 0.0
	_avisos_locais.append([aviso, Time.get_ticks_msec(), atraso, maxf(duracao, 0.05)])
	return aviso


func _avisos_locais_passo() -> void:
	var seguem: Array = []
	for p in _avisos_locais:
		if not is_instance_valid(p[0]):
			continue
		var passou := (Time.get_ticks_msec() - int(p[1])) / 1000.0
		var f := (passou - float(p[2])) / float(p[3])
		(p[0] as MeshInstance3D).visible = f >= 0.0
		(p[0] as Node).call("preencher", clampf(f, 0.0, 1.0))
		if f >= 1.0:
			if float(f) >= 1.0 + 0.3 / float(p[3]):
				(p[0] as Node).queue_free()                  # 0,3 s depois do golpe some (o host acende e apaga igual)
				continue
			(p[0] as Node).call("estourar")
		seguem.append(p)
	_avisos_locais = seguem
