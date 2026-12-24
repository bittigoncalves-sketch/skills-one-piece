class_name CenaDeMissao
extends Node
# ============================================================================
#  CUTSCENE DE MISSÃO (03/12/2026) — o estilo da cutscene da Missão 3 (o Baú) levado a TODAS as missões (pedido do dono, 03/12: "aplicar este mesmo estilo a
#  todas as missões"). No motor, com o NPC DE VERDADE do mapa e o corpo do jogador; câmera em planos, faixa de título, cartões, efeitos sonoros e gestos.
#  SEM MÚSICA (pedido do dono, 03/12/2026: "tira a musiquinha") — só os efeitos (moedas, baú, fruta).
#    OFERTA  (13,2 s) — "MISSÃO N · NOME" · close do NPC com a oferta · o jogador acena · os dois de lado, cartão do OBJETIVO e a fala de andamento.
#    ENTREGA (11,0 s) — close do NPC ("pronta") · "MISSÃO CUMPRIDA", chuva de moedas, cartões das recompensas, o jogador comemora · fala final.
#    ENTREGA SOLO (7,2 s) — sem o NPC por perto (missões de evento terminam numa luta, num duelo…): só o jogador comemorando, título e cartões.
#  Textos e recompensas vêm da tabela `Missoes` (a cena NÃO paga nada: a tabela paga antes; os cartões só mostram). Uma missão com cena PRÓPRIA (o Baú,
#  `CenaDoResgateDoBau`) herda daqui e troca só os planos/objetos: geometria, trava do jogador, poses, painel, moedas, som e limpeza são estes.
#  Poses = funções do tempo do plano (pular no meio não deixa nada pela metade: `_limpar` devolve tudo num ponto só).
#  Decisão (benefício / custo / risco): UMA cena genérica dirigida pela tabela cobre as 11 missões e as futuras sem código novo; cena própria só quando a
#  missão tem um objeto-símbolo (o baú). Risco: NPC sem os ossos do rig (macacos?) fica sem gesto — a câmera e o resto seguem.
#  GATILHO: 2ª missão com cena própria → os gestos (poses) viram um recurso de dados compartilhado.
# ============================================================================
signal acabou(missao: String, ato: String, pulou: bool)

const OFERTA := "oferta"
const ENTREGA := "entrega"
const PASTA_SOM := "res://assets/audio/missoes/"
const DUR_OFERTA_GENERICA := [3.0, 4.2, 2.2, 3.8]
const DUR_ENTREGA_GENERICA := [3.4, 4.2, 3.4]
const DUR_ENTREGA_SOLO := [4.2, 3.0]
const DISTANCIA := 3.0                 # m entre o jogador e o NPC durante a cena
const RAIO_DO_NPC := 14.0              # mais longe que isto o NPC não entra na cena (entrega SOLO; oferta não toca)
const MOEDAS := 14
const GRAVIDADE := 9.8
## Ordem da campanha da Ilha Inicial ("MISSÃO 1…5" no título). Fora daqui (ilhas): "MISSÃO · NOME DA ILHA".
const ORDEM_PRINCIPAL := ["treino", "desafio_dos_copos", "resgate_do_bau", "defender_a_vila", "alvida_no_navio"]
const ROTULOS_DO_NPC := ["Nome", "MarcaDeMissao", "Fala"]
const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")

var hud: Node = null                   # HistoriaHud (caixa de fala + modo cinema)
var jogador_de: Callable = Callable()
var progressao: Object = null          # para as falas de depois de uma crise perdida (`consequencias/`); null = as da tabela
const Consequencias := preload("res://src/historia/consequencias/regras.gd")

var cena: CenaCinematografica
var missao := ""
var ato := ""
var solo := false                      # sem NPC na cena (entrega solo)
var rosto_padrao_npc := 1.6            # m: altura do rosto do NPC quando o modelo não tem cabeça (testes headless)
var painel: PainelDeMissao
var moedas: Array[Node3D] = []

var _npc: Node3D
var _j: Node3D
var _g := {}
var _t := 0.0                          # s desde o começo do ato (relógio próprio: moedas, giros)
var _feito := {}                       # eventos de uma vez só (sons, cartões) por ato
var _caps_antes := {}
var _imune_antes := false
var _rotulos_antes := {}               # Label3D do NPC (nome, "?" de missão, balão) → visible antes da cena
var _moedas_vel: Array[Vector3] = []
var _moedas_desde := -1.0
var _moedas_base := Vector3.ZERO
var _moedas_chao := 0.0


func _ready() -> void:
	if name.is_empty() or name.begins_with("@"):
		name = "CenaDeMissao"
	cena = CenaCinematografica.new()
	cena.name = "CenaCinematografica"
	add_child(cena)
	if hud != null:
		cena.hud = hud
		if hud.has_method("caixa_de_fala"):
			cena.caixa = hud.call("caixa_de_fala")


func rodando() -> bool:
	return cena != null and cena.rodando()


func pular() -> void:
	if rodando():
		cena.pular()


## O NPC `tipo` mais perto do jogador (até `raio`; INF = qualquer distância) ou null.
func npc_do_tipo(tipo: String, raio := INF) -> Node3D:
	var melhor: Node3D = null
	var d_melhor := raio
	var perto: Vector3 = _j.global_position if is_instance_valid(_j) else Vector3.ZERO
	for n in get_tree().get_nodes_in_group("npc"):
		if str(n.get("tipo")) != tipo or not is_instance_valid(n) or n.is_queued_for_deletion() or not (n is Node3D):
			continue
		var d := (n as Node3D).global_position.distance_to(perto) if is_instance_valid(_j) else 0.0
		if d <= d_melhor:
			d_melhor = d
			melhor = n as Node3D
	return melhor


## Toca um ato da missão `id`. false (e nada muda) se já há cena, a missão não existe, falta o jogador, ou é OFERTA sem o NPC por perto.
func tocar_missao(id: String, qual: String) -> bool:
	if rodando() or not (qual in [OFERTA, ENTREGA]) or not Missoes.existe(id):
		return false
	_j = jogador_de.call() as Node3D if jogador_de.is_valid() else null
	if _j == null:
		return false
	missao = id
	_npc = _achar_npc()
	if _npc == null and (qual == OFERTA or _exige_npc()):
		return false
	solo = _npc == null
	ato = qual
	_t = 0.0
	_feito.clear()
	_g = geometria()
	_preparar()
	var planos := _planos(qual)
	if _manter_posicao_na_makino():
		_ajustar_cameras_no_bar(planos)
	# O painel existe ANTES de `tocar` (o 1º plano já escreve o título); `tocar` esconde as CanvasLayers que encontra, então ele é reacendido logo depois.
	painel = PainelDeMissao.new()
	painel.layer = (hud as CanvasLayer).layer + 1 if hud is CanvasLayer else 110
	add_child(painel)
	if not cena.tocar(planos, _ao_fim):
		_limpar()
		return false
	if painel != null:
		painel.visible = true
	return true


# ------------------------------------------------------------------ pontos de extensão (a cena própria de uma missão troca estes)
func _achar_npc() -> Node3D:
	return npc_do_tipo(str(Missoes.dados(missao).get("npc", "")), RAIO_DO_NPC)


func _exige_npc() -> bool:
	return false


func _planos(qual: String) -> Array[Dictionary]:
	if solo:
		return _planos_entrega_solo()
	return _planos_oferta_generica() if qual == OFERTA else _planos_entrega_generica()


func _montar_objetos() -> void:
	pass


func _limpar_objetos() -> void:
	pass


func _animar(_delta: float) -> void:
	pass


# ------------------------------------------------------------------ geometria
## Tudo em volta dos DOIS: `f` vai do NPC ao jogador, `l` é o lado; rostos pela altura medida dos modelos.
## SOLO: um "NPC" imaginário 3 m à frente do jogador (as câmeras ficam do lado de onde ele olha) e o jogador NÃO sai do lugar.
func geometria() -> Dictionary:
	var f: Vector3
	var npc_p: Vector3
	var j_p: Vector3
	if solo:
		var frente := _frente_do_jogador()
		j_p = _j.global_position
		frente = _direcao_livre(j_p, frente)          # a câmera fica à frente do jogador: que haja espaço ali
		npc_p = j_p + frente * DISTANCIA
		f = -frente
	else:
		npc_p = _npc.global_position
		f = _j.global_position - npc_p
		f.y = 0.0
		if f.length() < 0.3:
			f = -_npc.global_basis.z
			f.y = 0.0
		if _manter_posicao_na_makino():
			# O jogador já está do lado acessível do balcão. O raio desde cima
			# pode atingir o telhado; não procurar chão nem atravessar o balcão.
			f = f.normalized()
			j_p = ConversaComNpc._pes(_j)
		else:
			f = _direcao_livre(npc_p, f.normalized())
			j_p = _chao(npc_p + f * DISTANCIA, npc_p.y)
	var l := f.cross(Vector3.UP).normalized()
	if not _lado_livre(j_p.lerp(npc_p, 0.5), l):
		l = -l                                     # as câmeras de lado ficam do lado SEM parede
	var face_npc := _altura_do_rosto(_npc, rosto_padrao_npc) if not solo else rosto_padrao_npc
	var face_j := _altura_do_rosto(_j, 1.0)
	return {"npc": npc_p, "j": j_p, "f": f, "l": l, "meio": (npc_p + j_p) * 0.5,
		"h_npc": face_npc / 0.9, "h_j": face_j / 0.9, "rosto_npc": npc_p + Vector3.UP * face_npc, "rosto_j": j_p + Vector3.UP * face_j}


func _manter_posicao_na_makino() -> bool:
	return not solo and _npc != null and str(_npc.get("tipo")) == "npc_makino"


## O NPC está num lugar qualquer do mapa (encostado numa casa, num balcão…): o jogador vai para a 1ª direção, a partir da dele, onde a 3 m há chão
## na altura do NPC, nada no meio do caminho e espaço para o corpo. Sem nenhuma livre: a original (melhor uma câmera apertada que nenhuma cena).
const GIROS_DE_BUSCA := [0.0, 30.0, -30.0, 60.0, -60.0, 90.0, -90.0, 135.0, -135.0, 180.0]
func _direcao_livre(npc_p: Vector3, f: Vector3) -> Vector3:
	if not is_inside_tree():
		return f
	for g: float in GIROS_DE_BUSCA:
		var d := f.rotated(Vector3.UP, deg_to_rad(g))
		var alvo := npc_p + d * DISTANCIA
		var piso := _chao(alvo, INF)
		if is_inf(piso.y) or absf(piso.y - npc_p.y) > 0.6:
			continue                               # sem chão ou em cima de algo (telhado, varanda, balcão)
		if _bate(npc_p + Vector3.UP * 1.0, piso + Vector3.UP * 1.0) or _bate(piso + Vector3.UP * 0.3, piso + Vector3.UP * 2.0):
			continue                               # parede no meio ou sem espaço para o corpo
		return d
	return f


## Do ponto `de` até 4 m para o lado `l` (e um pouco acima) não há parede?
func _lado_livre(de: Vector3, l: Vector3) -> bool:
	if not is_inside_tree():
		return true
	return not _bate(de + Vector3.UP * 1.2, de + l * 4.2 + Vector3.UP * 1.6)


func _bate(a: Vector3, b: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a, b)
	var fora: Array[RID] = []
	for n in [_npc, _j]:
		if n is CollisionObject3D:
			fora.append((n as CollisionObject3D).get_rid())
	q.exclude = fora
	return not get_viewport().world_3d.direct_space_state.intersect_ray(q).is_empty()


## Os planos genéricos podem ficar do outro lado das paredes do bar. Aproxima
## cada extremidade do movimento até o lado visível, sem mover o jogador.
func _ajustar_cameras_no_bar(planos: Array[Dictionary]) -> void:
	var f: Vector3 = _g["f"]
	var l: Vector3 = _g["l"]
	var rn: Vector3 = _g["rosto_npc"]
	# A altura medida do Player é relativa à origem da cápsula, não aos pés.
	var rj: Vector3 = (_g["rosto_j"] as Vector3) + Vector3.UP * ConversaComNpc._meia_altura(_j)
	# O balcão é mais alto que o ponto médio dos pés usado no plano geral.
	# Na abertura e nos planos de conjunto, mirar nos rostos evita filmar a madeira.
	if ato == OFERTA and planos.size() >= 4:
		planos[0]["de"] = rn + f * 2.1 + l * 0.75 + Vector3.UP * 0.1
		planos[0]["de_fim"] = rn + f * 1.7 + l * 0.55 + Vector3.UP * 0.1
		planos[0]["para"] = rn - Vector3.UP * 0.12
		planos[2]["de"] = rj - f * 1.5 + l * 0.6 + Vector3.UP * 0.2
		planos[2]["de_fim"] = rj - f * 1.3 + l * 0.5 + Vector3.UP * 0.15
		planos[2]["para"] = rj - Vector3.UP * 0.05
		planos[3]["de"] = rn + f * 2.7 + l * 0.8 + Vector3.UP * 0.2
		planos[3]["de_fim"] = rn + f * 2.3 + l * 0.6 + Vector3.UP * 0.15
		planos[3]["para"] = rn.lerp(rj, 0.25)
	elif ato == ENTREGA and planos.size() >= 3:
		planos[1]["de"] = rn + f * 2.7 + l * 0.8 + Vector3.UP * 0.2
		planos[1]["de_fim"] = rn + f * 2.3 + l * 0.6 + Vector3.UP * 0.15
		planos[1]["para"] = rn.lerp(rj, 0.25)
	var fora: Array[RID] = []
	for n in [_npc, _j]:
		if n is CollisionObject3D:
			fora.append((n as CollisionObject3D).get_rid())
	var espaco := get_viewport().world_3d.direct_space_state
	for plano in planos:
		var alvo: Vector3 = plano["para"]
		for campo in ["de", "de_fim"]:
			if not plano.has(campo):
				continue
			var consulta := PhysicsRayQueryParameters3D.create(alvo, plano[campo])
			consulta.exclude = fora
			var hit := espaco.intersect_ray(consulta)
			if not hit.is_empty():
				plano[campo] = (hit["position"] as Vector3) + (hit["normal"] as Vector3) * 0.3


func _frente_do_jogador() -> Vector3:
	var modelo: Variant = _j.get("_char_model")
	var b: Basis = (modelo as Node3D).global_basis if modelo is Node3D else _j.global_basis
	var fr := -b.z
	fr.y = 0.0
	return fr.normalized() if fr.length() > 0.01 else Vector3.FORWARD


## Altura do ROSTO acima do pé. Vem da cabeça (nó ou osso "Head": o pivô fica no pescoço) e, se a malha der um topo plausível, do meio entre
## pescoço e topo. Malha SKINNADA (o Barba Negra) mente a caixa (mediu 0,41 m num boneco de ~2,1 m, 03/12/2026): aí vale pescoço + 0,25 m.
## Sem cabeça nenhuma (testes headless sem modelo): `padrao`.
static func _altura_do_rosto(n: Node3D, padrao: float) -> float:
	if n == null:
		return padrao
	var pescoco := -1.0
	for c in n.find_children("Head", "Node3D", true, false):
		pescoco = maxf(pescoco, (c as Node3D).global_position.y - n.global_position.y)
	if pescoco < 0.0:
		for sk in n.find_children("*", "Skeleton3D", true, false):
			var k := sk as Skeleton3D
			var b := k.find_bone("Head")
			if b >= 0:
				pescoco = maxf(pescoco, (k.global_transform * k.get_bone_global_pose(b)).origin.y - n.global_position.y)
	if pescoco <= 0.05:
		return padrao
	var topo := -INF
	for gi in n.find_children("*", "GeometryInstance3D", true, false):
		var g := gi as GeometryInstance3D
		if not g.is_visible_in_tree() or g is Label3D or g is Sprite3D:
			continue
		topo = maxf(topo, (g.global_transform * g.get_aabb()).end.y - n.global_position.y)
	if topo > pescoco + 0.2 and topo < pescoco * 2.0:
		return (pescoco + topo) * 0.5
	return pescoco + 0.25


func _chao(p: Vector3, padrao: float) -> Vector3:
	if not is_inside_tree():
		return Vector3(p.x, padrao, p.z)
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 3.0, p + Vector3.DOWN * 6.0)
	var fora: Array[RID] = []
	for n in [_npc, _j]:
		if n is CollisionObject3D:
			fora.append((n as CollisionObject3D).get_rid())
	q.exclude = fora
	var r := get_viewport().world_3d.direct_space_state.intersect_ray(q)
	return Vector3(p.x, float((r["position"] as Vector3).y) if not r.is_empty() else padrao, p.z)


func _raiz_do_mundo() -> Node:
	var raiz := get_parent() if get_parent() is Node3D else get_tree().current_scene
	return raiz if raiz != null else self


# ------------------------------------------------------------------ preparo e volta
func _preparar() -> void:
	if not solo:
		# `_g["j"]` é o PÉ (chão); a origem do jogador é o CENTRO da cápsula. Sem a meia altura o corpo nascia meio enterrado e, com teclas
		# apertadas no começo da cena, ficava preso dentro do solo (05/12/2026, bug dos jogadores de teste) — o mesmo defeito já corrigido na ConversaComNpc.
		if not _manter_posicao_na_makino():
			_j.global_position = (_g["j"] as Vector3) + Vector3.UP * (ConversaComNpc._meia_altura(_j) + 0.05)
		_virar_jogador(-(_g["f"] as Vector3))
	if _j is CharacterBody3D:
		(_j as CharacterBody3D).velocity = Vector3.ZERO
	_imune_antes = bool(_j.get_meta("damage_immune", false))
	var c: Variant = _j.get("capacidades")
	if c != null:
		_caps_antes = {"can_attack": c.can_attack, "can_use_skills": c.can_use_skills, "can_use_fruit": c.can_use_fruit}
	_travar()
	_rotulos_antes.clear()
	if not solo:
		for nome in ROTULOS_DO_NPC:
			var r := _npc.get_node_or_null(nome) as Node3D
			if r != null:
				_rotulos_antes[r] = r.visible
		_npc.global_rotation.y = _yaw_para(_g["f"])
		_npc.set_meta("em_cena", true)                # o NPC não sobrescreve o gesto da cena (o instrutor tem pose animada própria)
	_montar_objetos()


## Reaplicada todo quadro: `ModoHistoria.aplicar_progressao` troca as capacidades a cada `progressao.mudou` (a entrega muda XP e moedas).
func _travar() -> void:
	_j.set_meta("em_cena", true)
	_j.set_meta("is_frozen", true)
	_j.set_meta("damage_immune", true)
	var c: Variant = _j.get("capacidades")
	if c != null:
		c.can_attack = false
		c.can_use_skills = false
		c.can_use_fruit = false


func _ao_fim(pulou: bool) -> void:
	var m := missao
	var qual := ato
	_limpar()
	acabou.emit(m, qual, pulou)


## Devolve TUDO (jogador, NPC, poses, objetos da cena, painel). Idempotente.
func _limpar() -> void:
	_limpar_objetos()
	for n in [painel] + moedas:
		if n != null and is_instance_valid(n):
			n.queue_free()
	painel = null
	moedas.clear()
	_moedas_vel.clear()
	_moedas_desde = -1.0
	for r in _rotulos_antes.keys():
		if is_instance_valid(r):
			(r as Node3D).visible = bool(_rotulos_antes[r]) and (r as Node3D).name != "Fala"
	_rotulos_antes.clear()
	if is_instance_valid(_npc):
		if _npc.has_meta("em_cena"):
			_npc.remove_meta("em_cena")
		var corpo: Variant = _npc.get("_corpo")
		if corpo is Node3D and (corpo as Node3D).has_meta("pose_de_skill"):
			(corpo as Node3D).remove_meta("pose_de_skill")
		if not _g.is_empty():
			_npc.global_rotation.y = _yaw_para(_g["f"])      # termina de frente para o jogador
	if is_instance_valid(_j):
		_j.set_meta("em_cena", false)
		_j.set_meta("is_frozen", false)
		if _j.has_meta("pose_de_skill"):
			_j.remove_meta("pose_de_skill")
		if _imune_antes:
			_j.set_meta("damage_immune", true)
		elif _j.has_meta("damage_immune"):
			_j.remove_meta("damage_immune")
		var c: Variant = _j.get("capacidades")
		if c != null and not _caps_antes.is_empty():
			c.can_attack = bool(_caps_antes.get("can_attack", true))
			c.can_use_skills = bool(_caps_antes.get("can_use_skills", true))
			c.can_use_fruit = bool(_caps_antes.get("can_use_fruit", true))
	_caps_antes = {}
	_imune_antes = false
	_npc = null
	ato = ""
	solo = false


func _process(delta: float) -> void:
	if not rodando():
		return
	if not is_instance_valid(_j) or (not solo and not is_instance_valid(_npc)):
		pular()
		return
	_t += delta
	_travar()
	for r in _rotulos_antes.keys():
		if is_instance_valid(r):
			(r as Node3D).visible = false
	_animar_moedas()
	_animar(delta)


# ------------------------------------------------------------------ textos e títulos
func _dados() -> Dictionary:
	return Consequencias.com_textos(missao, Missoes.dados(missao), progressao)


## Fala do NPC para o estado (`oferta`, `andamento`, `pronta`, `concluida`) direto da tabela. {} sem texto ou sem NPC.
func _linha(estado: String, _i := 0) -> Dictionary:
	var texto := str(_dados().get(estado, ""))
	if texto.is_empty() or solo:
		return {}
	return DialogosDeNpc.linha(nome_do_npc(), texto)


func nome_do_npc() -> String:
	if is_instance_valid(_npc) and _npc.has_method("nome"):
		return str(_npc.call("nome"))
	return ""


## "MISSÃO 3" na campanha da Ilha Inicial; "MISSÃO · ILHA DOS MACACOS" nas ilhas; "MISSÃO" no resto.
static func titulo_da_missao(id: String) -> String:
	var i := ORDEM_PRINCIPAL.find(id)
	if i >= 0:
		return "MISSÃO %d" % (i + 1)
	var ilha := str(Missoes.dados(id).get("ilha", ""))
	if Ilhas.TABELA.has(ilha):
		return "MISSÃO · " + str(Ilhas.TABELA[ilha].get("nome", "")).to_upper()
	return "MISSÃO"


## Os cartões da entrega, na ordem: [arte do ícone (nome em assets/ui/missoes ou Texture2D), texto, cor]. Só o que a tabela paga.
static func recompensas(id: String, prog: Object = null) -> Array:
	var d := Consequencias.com_textos(id, Missoes.dados(id), prog)
	var r := []
	if int(d.get("xp", 0)) > 0:
		r.append(["icone_xp", "+%d XP" % int(d.xp), Color(0.55, 0.95, 0.45)])
	if int(d.get("ouro", 0)) > 0:
		r.append(["icone_moedas", "+%d moedas" % int(d.ouro), EstiloDaHistoria.DOURADO])
	if d.has("fruta"):
		r.append([icone_da_fruta(str(d.fruta)), PerfilDeFrutas.nome_da_fruta(str(d.fruta)), Color(1.0, 0.82, 0.45)])
	if d.has("barco"):
		r.append(["icone_barco", "Um barco novo!", Color(0.6, 0.85, 1.0)])
	if int(d.get("alimentos", 0)) > 0:
		r.append(["icone_pao", "+%d pães" % int(d.alimentos), Color(1.0, 0.85, 0.6)])
	if d.has("equipamento"):
		r.append(["icone_item", str(d.equipamento).capitalize(), Color(0.96, 0.93, 0.86)])
	return r


static func icone_da_fruta(fruta: String) -> Texture2D:
	if ConteudoDoMod.fruta_em_branco(fruta):
		return load(PerfilDeFrutas.imagem_na_loja(fruta)) as Texture2D
	for c in ["res://assets/ui/frutas/akuma/%s.png" % fruta, "res://assets/mine_piece/frutas/icones/%s.png" % fruta]:
		if ResourceLoader.exists(c):
			return load(c) as Texture2D
	return null


func painel_titulo(grande: String, pequeno: String) -> void:
	if painel != null:
		painel.titulo(grande, pequeno)


func painel_cartao(arte: Variant, texto: String, cor: Color) -> void:
	if painel != null:
		painel.cartao(arte as Texture2D if arte is Texture2D else PainelDeMissao.textura(str(arte)), texto, cor)


func _tirar_titulo() -> void:
	if painel != null:
		painel.esconder_titulo(0.5)


func _tirar_cartoes() -> void:
	if painel != null:
		painel.esconder_cartoes(0.8)


func _titulo_da_oferta() -> void:
	painel_titulo(titulo_da_missao(missao), str(Missoes.dados(missao).get("nome", "")).to_upper())


func _titulo_cumprida() -> void:
	painel_titulo("MISSÃO CUMPRIDA", str(Missoes.dados(missao).get("nome", "")))


## Os cartões entram um a um a partir de `t0`, a cada `passo` s.
func _cartoes_em(t: float, t0: float, passo: float) -> void:
	var lista := recompensas(missao, progressao)
	for k in lista.size():
		if t >= t0 + passo * k:
			var c: Array = lista[k]
			_uma_vez("cartao_%d" % k, painel_cartao.bind(c[0], str(c[1]), c[2] as Color))


# ------------------------------------------------------------------ OFERTA genérica (13,2 s)
func _planos_oferta_generica() -> Array[Dictionary]:
	var f: Vector3 = _g["f"]
	var l: Vector3 = _g["l"]
	var rn: Vector3 = _g["rosto_npc"]
	var rj: Vector3 = _g["rosto_j"]
	var jp: Vector3 = _g["j"]
	var meio: Vector3 = _g["meio"]
	var U := Vector3.UP
	var d := DUR_OFERTA_GENERICA
	return [
		# 1 · ampla, por trás e acima do jogador: o título entra; o NPC acena.
		{"dur": d[0], "fade_in": 0.8, "fov": 50.0, "de": jp + f * 4.2 + l * 2.8 + U * 2.4, "de_fim": jp + f * 3.4 + l * 2.3 + U * 2.0,
			"para": meio + U * 1.0, "ao_entrar": _titulo_da_oferta, "atualizar": _go1},
		# 2 · close no NPC: a oferta.
		{"dur": d[1], "fov": 45.0, "tremor": 0.01, "de": rn + f * 2.1 + l * 0.75, "de_fim": rn + f * 1.6 + l * 0.55, "para": rn - U * 0.12,
			"legenda": _linha("oferta"), "ao_entrar": _tirar_titulo, "atualizar": _go2},
		# 3 · sobre o ombro do NPC: o jogador acena com a cabeça.
		{"dur": d[2], "fov": 46.0, "de": rn - f * 1.6 + l * 1.25 + U * 0.3, "de_fim": rn - f * 1.35 + l * 1.15 + U * 0.25, "para": rj - U * 0.05,
			"atualizar": _go3},
		# 4 · os dois de lado: o cartão do OBJETIVO entra e o NPC explica (andamento).
		{"dur": d[3], "fov": 50.0, "de": meio + l * 3.8 + U * 1.5, "de_fim": meio + l * 3.3 + f * 0.4 + U * 1.3, "para": meio + U * 1.0,
			"legenda": _linha("andamento"), "atualizar": _go4},
	]


func _go1(t: float, _d: float) -> void:
	_pose_npc(_acena_mao(t))
	_pose_j(_parado(t))


func _go2(t: float, _d: float) -> void:
	_pose_npc(_misturar(_acena_mao(t + 3.0), _fala(t), smoothstep(0.0, 0.6, t)))
	_pose_j(_parado(t))


func _go3(t: float, _d: float) -> void:
	_pose_j(_aceno(t))
	_pose_npc(_fala(t * 0.3))


func _go4(t: float, _d: float) -> void:
	_pose_npc(_fala(t + 1.0))
	_pose_j(_parado(t))
	if t >= 0.4:
		_uma_vez("objetivo", painel_cartao.bind("icone_objetivo", str(_dados().get("tarefa", "")), Color(0.96, 0.93, 0.86)))


# ------------------------------------------------------------------ ENTREGA genérica (11,0 s)
func _planos_entrega_generica() -> Array[Dictionary]:
	var f: Vector3 = _g["f"]
	var l: Vector3 = _g["l"]
	var rn: Vector3 = _g["rosto_npc"]
	var jp: Vector3 = _g["j"]
	var meio: Vector3 = _g["meio"]
	var U := Vector3.UP
	var d := DUR_ENTREGA_GENERICA
	return [
		# 1 · close no NPC: "pronta" (é isso mesmo!).
		{"dur": d[0], "fade_in": 0.7, "fov": 45.0, "tremor": 0.01, "de": rn + f * 2.0 + l * 0.7, "de_fim": rn + f * 1.6 + l * 0.5, "para": rn - U * 0.12,
			"legenda": _linha("pronta"), "atualizar": _ge1},
		# 2 · os dois de lado, a câmera sobe: "MISSÃO CUMPRIDA", moedas chovem sobre o jogador, os cartões entram; o jogador comemora.
		# A faixa do título cobre ~31% do alto da tela: a câmera mira a 1,9 m e fica a ~6 m, então quem ergue os braços (~2,6 m) cabe ABAIXO dela
		# (a 3,6 m mirando 0,9 m a faixa cortava a cabeça — capturas de 03/12/2026).
		{"dur": d[1], "fov": 50.0, "de": meio + l * 6.2 + f * 0.5 + U * 1.9, "de_fim": meio + l * 5.8 + f * 1.0 + U * 2.3, "para": meio + U * 1.9,
			"para_fim": meio + f * 0.4 + U * 1.9, "ao_entrar": _titulo_cumprida, "atualizar": _ge2},
		# 3 · plano médio do NPC por cima do ombro do jogador: a fala final. Sem fade no último plano (a cena corta para o jogo).
		{"dur": d[2], "fov": 47.0, "de": jp - f * 0.2 + l * 0.9 + U * 1.75, "de_fim": jp + f * 0.1 + l * 0.8 + U * 1.7, "para": rn - U * 0.25,
			"legenda": _linha("concluida"), "ao_entrar": _ge3_entrar, "atualizar": _ge3},
	]


func _ge1(t: float, _d: float) -> void:
	_pose_npc(_misturar(_riso(t), _fala(t), smoothstep(1.2, 2.0, t)))
	_pose_j(_parado(t))


func _ge2(t: float, _d: float) -> void:
	_pose_j(_misturar(_parado(t), _celebra(t), smoothstep(0.1, 0.6, t)))
	_pose_npc(_palmas(t))
	if t >= 0.3:
		_uma_vez("moedas", _chuva_de_moedas)
	_cartoes_em(t, 0.8, 0.55)


func _ge3_entrar() -> void:
	_tirar_titulo()
	_tirar_cartoes()


func _ge3(t: float, _d: float) -> void:
	_pose_npc(_fala(t))
	_pose_j(_misturar(_celebra(t), _parado(t), smoothstep(0.0, 0.6, t)))


# ------------------------------------------------------------------ ENTREGA solo (7,2 s)
func _planos_entrega_solo() -> Array[Dictionary]:
	var f: Vector3 = _g["f"]          # aqui: das costas do jogador para a frente dele invertida (a câmera fica À FRENTE dele)
	var l: Vector3 = _g["l"]
	var jp: Vector3 = _g["j"]
	var rj: Vector3 = _g["rosto_j"]
	var hj: float = _g["h_j"]
	var U := Vector3.UP
	var d := DUR_ENTREGA_SOLO
	return [
		# 1 · a câmera gira à frente do jogador e sobe: título, moedas, cartões; ele comemora.
		{"dur": d[0], "fade_in": 0.6, "fov": 52.0, "de": jp - f * 3.2 + l * 1.6 + U * 1.4, "de_fim": jp - f * 2.7 - l * 1.3 + U * 1.9,
			"para": jp + U * hj * 0.6, "ao_entrar": _titulo_cumprida, "atualizar": _gs1},
		# 2 · close no rosto: os cartões saem; ele respira.
		{"dur": d[1], "fov": 46.0, "de": rj - f * 1.7 + l * 0.5, "de_fim": rj - f * 1.4 + l * 0.35, "para": rj - U * 0.1, "atualizar": _gs2},
	]


func _gs1(t: float, _d: float) -> void:
	_pose_j(_misturar(_parado(t), _celebra(t), smoothstep(0.1, 0.6, t)))
	if t >= 0.4:
		_uma_vez("moedas", _chuva_de_moedas)
	_cartoes_em(t, 1.0, 0.55)


func _gs2(t: float, _d: float) -> void:
	_pose_j(_misturar(_celebra(t + 4.2), _parado(t), smoothstep(0.3, 1.2, t)))
	if t >= 1.4:
		_uma_vez("tira", _ge3_entrar)


# ------------------------------------------------------------------ moedas (balística própria, sem física)
## Moedas caem do alto sobre o jogador (só se a missão paga moedas).
func _chuva_de_moedas() -> void:
	if int(Missoes.dados(missao).get("ouro", 0)) <= 0:
		return
	var jp: Vector3 = _g["j"]
	_soltar_moedas(jp + Vector3.UP * (float(_g["h_j"]) + 0.6) - (_g["f"] as Vector3) * 0.1, jp.y + 0.01, 1.2, 0.3)


## Solta MOEDAS de `de` (velocidade sorteada com semente fixa: determinística) que deitam no chão `chao_y`.
func _soltar_moedas(de: Vector3, chao_y: float, sobe := 3.2, abre := 1.15) -> void:
	_som("moedas", -2.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3122026
	var raiz := _raiz_do_mundo()
	var ouro := StandardMaterial3D.new()
	ouro.albedo_color = Color(1.0, 0.8, 0.22)
	ouro.metallic = 0.8
	ouro.roughness = 0.3
	ouro.emission_enabled = true
	ouro.emission = Color(0.6, 0.42, 0.08)
	ouro.emission_energy_multiplier = 0.4
	var malha := CylinderMesh.new()
	malha.top_radius = 0.055
	malha.bottom_radius = 0.055
	malha.height = 0.018
	malha.radial_segments = 10
	_moedas_base = de
	_moedas_chao = chao_y
	for i in MOEDAS:
		var mo := MeshInstance3D.new()
		mo.name = "MoedaDaCena"
		mo.mesh = malha
		mo.material_override = ouro
		raiz.add_child(mo)
		mo.global_position = de
		moedas.append(mo)
		var ang := TAU * float(i) / MOEDAS + rng.randf_range(-0.3, 0.3)
		var horiz := rng.randf_range(0.6, 1.4) * abre
		_moedas_vel.append(Vector3(cos(ang) * horiz, rng.randf_range(sobe * 0.8, sobe * 1.2), sin(ang) * horiz))
	_moedas_desde = _t


## Sobe, cai, deita no chão. Determinística e barata (14 malhas, sem colisão).
func _animar_moedas() -> void:
	if _moedas_desde < 0.0:
		return
	var s := _t - _moedas_desde
	for i in moedas.size():
		var mo := moedas[i]
		if not is_instance_valid(mo):
			continue
		var v := _moedas_vel[i]
		var p := _moedas_base + v * s + Vector3.DOWN * 0.5 * GRAVIDADE * s * s
		if p.y <= _moedas_chao:
			var a := 0.5 * GRAVIDADE
			var tp := (v.y + sqrt(maxf(v.y * v.y + 4.0 * a * (_moedas_base.y - _moedas_chao), 0.0))) / (2.0 * a)      # tempo do pouso
			p = _moedas_base + Vector3(v.x, 0.0, v.z) * tp
			p.y = _moedas_chao
			mo.rotation = Vector3(0.0, float(i), 0.0)
		else:
			mo.rotation = Vector3(s * 9.0 + i, s * 4.0, s * 6.0)
		mo.global_position = p


# ------------------------------------------------------------------ som e utilidades
func _som(nome: String, db: float) -> void:
	var c := PASTA_SOM + nome + ".ogg"
	if not ResourceLoader.exists(c):
		return
	var p := AudioStreamPlayer.new()
	p.stream = load(c) as AudioStream
	p.volume_db = db
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func _uma_vez(chave: String, f: Callable) -> void:
	if _feito.has(chave):
		return
	_feito[chave] = true
	f.call()


static func _yaw_para(direcao: Vector3) -> float:
	return atan2(-direcao.x, -direcao.z)                   # a frente dos personagens é −Z


func _virar_jogador(direcao: Vector3) -> void:
	direcao.y = 0.0
	if direcao.length() < 0.01:
		return
	var yaw := _yaw_para(direcao)
	if _j.get("_yaw") != null:
		_j.set("_yaw", yaw)
		if _j.has_method("_update_pivot"):
			_j.call("_update_pivot")
	var modelo: Variant = _j.get("_char_model")
	if modelo is Node3D:
		(modelo as Node3D).rotation.y = yaw


# ------------------------------------------------------------------ poses (graus; X+ = braço para a frente/cima, Torso/Head X− = para trás)
func _pose_npc(graus: Dictionary) -> void:
	var corpo: Variant = _npc.get("_corpo") if is_instance_valid(_npc) else null
	if corpo is Node3D:
		(corpo as Node3D).set_meta("pose_de_skill", _radianos(graus))


func _pose_j(graus: Dictionary) -> void:
	if is_instance_valid(_j):
		_j.set_meta("pose_de_skill", _radianos(graus))


static func _radianos(graus: Dictionary) -> Dictionary:
	var r := {}
	for osso: String in graus:
		r[osso] = (graus[osso] as Vector3) * (PI / 180.0)
	return r


static func _misturar(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var r := {}
	for osso: String in a:
		r[osso] = (a[osso] as Vector3).lerp(b.get(osso, Vector3.ZERO), k)
	for osso: String in b:
		if not r.has(osso):
			r[osso] = Vector3.ZERO.lerp(b[osso], k)
	return r


## Gargalhada: tronco e cabeça para trás sacudindo, braços abertos, mãos na barriga.
static func _riso(s: float) -> Dictionary:
	var sac := absf(sin(s * 13.0))
	return {"Torso": Vector3(-10.0 - 5.0 * sac, 0, 0), "Head": Vector3(-18.0 - 7.0 * sac, 0, 0),
		"UpperArm_R": Vector3(22, 0, 30), "UpperArm_L": Vector3(22, 0, -30), "ForeArm_R": Vector3(60, 0, 0), "ForeArm_L": Vector3(60, 0, 0)}


## Falando: a mão direita marca as frases, a cabeça acompanha.
static func _fala(s: float) -> Dictionary:
	return {"UpperArm_R": Vector3(38.0 + 14.0 * sin(s * 2.3), 0, 14), "ForeArm_R": Vector3(48.0 + 10.0 * sin(s * 2.3 + 0.6), 0, 0),
		"UpperArm_L": Vector3(8, 0, -10), "Head": Vector3(3.0 * sin(s * 1.7), 7.0 * sin(s * 1.1), 0), "Torso": Vector3(0, 4.0 * sin(s * 0.9), 0)}


## Apontando o horizonte: braço direito esticado à frente, um tique de ênfase.
static func _aponta(s: float) -> Dictionary:
	return {"UpperArm_R": Vector3(92.0 + 3.0 * sin(s * 5.0), 0, 4), "ForeArm_R": Vector3(2, 0, 0), "UpperArm_L": Vector3(12, 0, -14),
		"Head": Vector3(-4, 0, 0), "Torso": Vector3(-3, 0, 0)}


## Comemorando: os dois braços ao alto, balançando.
static func _celebra(s: float) -> Dictionary:
	var b := 8.0 * sin(s * 7.0)
	return {"UpperArm_R": Vector3(155.0 + b, 0, 24), "UpperArm_L": Vector3(155.0 - b, 0, -24), "ForeArm_R": Vector3(18, 0, 0), "ForeArm_L": Vector3(18, 0, 0),
		"Torso": Vector3(-8, 0, 0), "Head": Vector3(-14, 0, 0)}


## Acenando com a mão erguida (cumprimento): o braço balança de lado.
static func _acena_mao(s: float) -> Dictionary:
	return {"UpperArm_R": Vector3(150, 0, 22.0 + 16.0 * sin(s * 8.0)), "ForeArm_R": Vector3(20, 0, 0), "UpperArm_L": Vector3(6, 0, -8),
		"Head": Vector3(-4, 0, 0)}


## Batendo palmas à frente do peito.
static func _palmas(s: float) -> Dictionary:
	var a := 14.0 * absf(sin(s * 8.5))
	return {"UpperArm_R": Vector3(62, 0, -4.0 + a), "UpperArm_L": Vector3(62, 0, 4.0 - a), "ForeArm_R": Vector3(38, 0, 0), "ForeArm_L": Vector3(38, 0, 0),
		"Head": Vector3(-6, 0, 0)}


## Parado na cena: respiração mínima (o animador de idle não roda com `is_frozen`).
static func _parado(s: float) -> Dictionary:
	return {"Torso": Vector3(1.5 * sin(s * 1.6), 0, 0), "Head": Vector3(2.0 * sin(s * 1.6 + 0.5), 0, 0)}


## Dois acenos de cabeça em 1,6 s.
static func _aceno(s: float) -> Dictionary:
	var a := 16.0 * maxf(sin(s * 7.5), 0.0) if s < 1.7 else 0.0
	return {"Head": Vector3(a, 0, 0), "Torso": Vector3(2, 0, 0)}
