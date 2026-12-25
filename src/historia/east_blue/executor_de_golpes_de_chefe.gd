extends Node
## EXECUTOR DOS GOLPES DE CHEFE (tabela em `GolpesDeChefe`). Filho do `PersonagemMinePiece`. O `CerebroMinePiece` continua escolhendo o alvo e
## andando; na hora de atacar chama `decidir` (false = nenhum golpe serve agora → combo básico). A área vermelha é a MESMA conta do dano.
## RELÓGIO PRÓPRIO: não anda enquanto o chefe está paralisado (`ReacaoDeGolpe`), então o golpe anunciado PAUSA e retoma; quem não é chefe
## perde o golpe. Preso, congelado, interrompido, caído ou morto: cancela e apaga o vermelho.

const GolpesDeChefe := preload("res://src/historia/east_blue/golpes_de_chefe.gd")
const Aviso := preload("res://src/historia/bosses/gorila_rei/aviso_vermelho.gd")
const Efeito := preload("res://src/historia/east_blue/efeito_de_golpe.gd")
const Remoto := preload("res://src/historia/east_blue/golpe_de_chefe_remoto.gd")
const AVISO_MINIMO := 0.6
## Respiro entre dois golpes próprios (s): é quando o combo básico aparece.
const PAUSA := Vector2(2.0, 3.6)
const ANTES_DO_CLIPE := 0.25
const ALTURA_DE_DANO := 3.0
const ATRAS := 1.3
## Hipnose do Jango, cera do Mr. 3: depois de preso, o mesmo jogador fica este tempo sem poder ser preso de novo (vale entre chefes).
const IMUNE_A_PRENDER := 8.0
const LIVRE_PARA_PRENDER := "golpe_de_chefe_prende_livre_em"      # meta no jogador, em quadros de física
const FOLGA_APOS_PRENDER := 0.6         # s entre o jogador se soltar e o chefe poder voltar a anunciar um soco
## Sem a marca de chefe (mesmo personagem solto ou na raid sem chefia) o golpe fica na faixa do comum.
const FAIXA_COMUM := Vector2(8.0, 12.0)

var chave := ""
var corpo: PersonagemMinePiece
var area: Dictionary = {}                # forma, a (centro/início), b (fim), dir, raio, interno, meio (rad), comprimento, largura
var usados := {}                         # nome → vezes (testes)
var _golpe: Dictionary = {}
var _alvo: Node3D = null
var _t := 0.0                            # relógio do golpe
var _relogio := 0.0                      # relógio das recargas (também para na paralisia)
var _livre_em := 0.8
var _recargas := {}
var _aviso_s := 0.0
var _feitos := 0
var _tocou := false
var _aviso: Node = null
var _projetil: Node3D = null
var _rotulo: Label3D = null
var _velocidade_anim := 1.0
var _pausado := false
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	corpo = get_parent() as PersonagemMinePiece
	_rng.randomize()


## Chefe recolhido no meio do golpe (o jogador foi embora): o vermelho e o projétil não ficam para trás.
func _exit_tree() -> void:
	if is_instance_valid(_aviso):
		_aviso.queue_free()
	if is_instance_valid(_projetil):
		_projetil.queue_free()
	_golpe = {}


static func golpes_de(k: String) -> Array:
	return GolpesDeChefe.golpes(k)


func ocupado() -> bool:
	return not _golpe.is_empty()


func golpe_atual() -> Dictionary:
	return _golpe


## Chamado pelo cérebro (a cada meio segundo) com um alvo vivo. true = começou um golpe.
func decidir(alvo: Node3D) -> bool:
	if ocupado() or _relogio < _livre_em or not corpo.vivo() or corpo.esta_caido():
		return false
	var d := Vector2(alvo.global_position.x - corpo.global_position.x, alvo.global_position.z - corpo.global_position.z).length()
	var possiveis: Array = golpes_de(chave).filter(func(g: Dictionary) -> bool:
		return d >= float(g.get("de", 0.0)) and d <= float(g.ate) and _relogio >= float(_recargas.get(g.nome, 0.0)))
	if possiveis.is_empty():
		return false
	# o que está há mais tempo sem sair tem a vez (com sorteio entre os nunca usados): o kit inteiro aparece na luta
	possiveis.shuffle()
	possiveis.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(usados.get(a.nome, 0)) < int(usados.get(b.nome, 0)))
	executar(possiveis[0], alvo)
	return true


func executar(golpe: Dictionary, alvo: Node3D) -> void:
	cancelar()
	_golpe = golpe
	_alvo = alvo
	_t = 0.0
	_feitos = 0
	_tocou = false
	usados[golpe.nome] = int(usados.get(golpe.nome, 0)) + 1
	_recargas[golpe.nome] = _relogio + float(golpe.get("recarga", 4.0))
	_aviso_s = maxf(AVISO_MINIMO, float(golpe.get("aviso", AVISO_MINIMO)))
	if golpe.get("atras", false):
		_surgir_atras(alvo)
	corpo.encarar(alvo.global_position)
	corpo.andar(Vector3.ZERO)
	_montar_area(alvo)
	_abrir_aviso()
	_mostrar_nome(str(golpe.nome))
	_difundir(Remoto.Etapa.NOME)
	_clipe(str(golpe.get("prep", "")), _aviso_s)


func cancelar() -> void:
	if not ocupado():
		return
	_difundir(Remoto.Etapa.FIM)
	_golpe = {}
	_apagar_aviso(false)
	_retomar()
	if is_instance_valid(_projetil):
		_projetil.queue_free()
	_projetil = null
	if is_instance_valid(_rotulo):
		_rotulo.visible = false
	if is_instance_valid(corpo):
		corpo.definir_movimento_de_skill(Vector3.ZERO, false, true)
		corpo.soltar_olhar()
		corpo._clipe_trava = 0.0
		corpo._clipe_atual = ""


func _physics_process(delta: float) -> void:
	if not is_instance_valid(corpo):
		return
	if not corpo.vivo() or corpo.esta_caido() or corpo.interrompido() or PresoNoCombo.preso(corpo) or bool(corpo.get_meta("is_frozen", false)):
		cancelar()
		return
	if ReacaoDeGolpe.paralisado(corpo):
		if not ReacaoDeGolpe.e_chefe(corpo):
			cancelar()
		elif ocupado():
			_pausar()
		return
	_retomar()
	var passo := delta * Lentidao.fator(corpo)
	_relogio += passo
	if not ocupado():
		return
	_t += passo
	corpo.andar(Vector3.ZERO)
	var contatos: Array = _golpe.get("contatos", [0.0])
	var primeiro := _aviso_s + float(contatos[0])
	if is_instance_valid(_aviso):
		_aviso.call("preencher", clampf(_t / primeiro, 0.0, 1.0))
	if not _tocou and _t >= primeiro - ANTES_DO_CLIPE - (float(contatos[0]) if _golpe.get("investe", false) else 0.0):
		_tocou = true
		_clipe(str(_golpe.get("clipe", "")), 1.2)
	_mover_do_golpe(primeiro)
	_voar(primeiro)
	while _feitos < contatos.size() and _t >= _aviso_s + float(contatos[_feitos]):
		_feitos += 1
		_acertar(1.0 / contatos.size())
		Efeito.impacto(corpo, _golpe, area)
		_difundir(Remoto.Etapa.IMPACTO)
		if _golpe.is_empty():
			return                        # o dano reagiu de volta e cancelou (reflexo)
	if _feitos >= contatos.size() and _t >= _aviso_s + float(contatos[-1]) + 0.45:
		cancelar()
		_livre_em = maxf(_livre_em, _relogio + _rng.randf_range(PAUSA.x, PAUSA.y))


# ------------------------------------------------------------------ área

func _montar_area(alvo: Node3D) -> void:
	var eu := corpo.global_position
	var rumo := alvo.global_position - eu
	rumo.y = 0.0
	var dir := rumo.normalized() if rumo.length() > 0.05 else -corpo.global_basis.z
	var forma := str(_golpe.forma)
	area = {"forma": forma, "dir": dir, "raio": float(_golpe.get("raio", 0.0)), "interno": float(_golpe.get("interno", 0.0)),
		"meio": deg_to_rad(float(_golpe.get("angulo", 0.0)) * 0.5), "comprimento": float(_golpe.get("comprimento", 0.0)),
		"largura": float(_golpe.get("largura", 0.0))}
	var a := eu
	if forma == "disco" and str(_golpe.get("onde", "si")) == "alvo":
		a = alvo.global_position
	a.y = _chao_de(a)
	area["a"] = a
	if forma == "linha":
		# a investida para na parede: o vermelho também
		if _golpe.get("investe", false):
			var q := PhysicsRayQueryParameters3D.create(eu + Vector3.UP * 0.9, eu + Vector3.UP * 0.9 + dir * float(area.comprimento), 1,
				[corpo.get_rid()] + ([(alvo as CollisionObject3D).get_rid()] if alvo is CollisionObject3D else []))
			var h := corpo.get_world_3d().direct_space_state.intersect_ray(q)
			if not h.is_empty():
				area["comprimento"] = maxf(1.5, (h.position as Vector3).distance_to(q.from))
		area["b"] = a + dir * float(area.comprimento)
	else:
		area["b"] = a + dir * float(area.raio)


## `p` está dentro do que foi desenhado?
func dentro(p: Vector3) -> bool:
	var a: Vector3 = area.a
	if absf(p.y - a.y) > ALTURA_DE_DANO:
		return false
	match str(area.forma):
		"disco": return Aviso.dentro_disco(p, a, area.raio)
		"anel": return Aviso.dentro_anel(p, a, area.interno, area.raio)
		"cone": return Aviso.dentro_cone(p, a, area.dir, area.raio, area.meio)
		"linha": return Aviso.dentro_faixa(p, a, area.b, area.largura)
	return false


func _abrir_aviso() -> void:
	var arvore := corpo.get_tree()
	var aviso: MeshInstance3D = Aviso.new()
	aviso.name = "AvisoDeGolpe"
	AvisosDeTecnica._gerente(arvore).add_child(aviso)
	aviso.call("vestir", Aviso.estilo_de(Aviso.nivel_do_dano(float(_golpe.dano), _golpe.has("prende")),
		Aviso.Simbolo.ALVO if str(_golpe.get("onde", "")) == "alvo" else Aviso.Simbolo.NENHUM))
	var a: Vector3 = area.a
	var b: Vector3 = area.b
	var forma := EspelhoDeEntidades.FORMA_DISCO
	var medida: float = area.raio
	match str(area.forma):
		"disco":
			aviso.call("disco", a, area.raio)
		"anel":
			aviso.call("anel", a, area.interno, area.raio)
			forma = EspelhoDeEntidades.FORMA_ANEL
			b = a + Vector3(area.interno, 0, 0)
		"cone":
			aviso.call("cone", a, area.dir, area.raio, area.meio)
			forma = EspelhoDeEntidades.FORMA_CONE
			medida = area.meio
		"linha":
			aviso.call("faixa", a, b, area.largura)
			forma = EspelhoDeEntidades.FORMA_FAIXA
			medida = area.largura
	_aviso = aviso
	var contatos: Array = _golpe.get("contatos", [0.0])
	EspelhoDeEntidades.difundir_aviso(arvore, forma, a, b, medida, _aviso_s + float(contatos[0]), 0.0, aviso)


func _apagar_aviso(acertou: bool) -> void:
	if is_instance_valid(_aviso):
		if acertou:
			_aviso.call("estourar")
		AvisosDeTecnica.apagar_depois(_aviso, 0.25 if acertou else 0.0)
	_aviso = null


# ------------------------------------------------------------------ dano

## Dano em vida do jogador (base 100) do golpe inteiro, pela chefia de quem usa.
func dano_total() -> float:
	var d := float(_golpe.dano)
	if bool(corpo.ficha.get("chefe", false)):
		return d
	return clampf(d * 0.35, FAIXA_COMUM.x, FAIXA_COMUM.y)


func _acertar(parte: float) -> void:
	var contatos: Array = _golpe.get("contatos", [0.0])
	var alvos: Array = corpo.get_tree().get_nodes_in_group("player")
	if is_instance_valid(_alvo) and not alvos.has(_alvo):
		alvos.append(_alvo)
	var unidades := dano_total() * parte / StatusDoJogador.ESCALA_DA_VIDA
	var de := corpo.global_position
	if _feitos >= contatos.size():
		_apagar_aviso(true)
	for n in alvos:
		if not (n is Node3D) or not is_instance_valid(n) or not dentro((n as Node3D).global_position):
			continue
		if n.is_in_group("player"):
			n.set_meta("autor_do_dano", corpo.get_instance_id())
			var empurrao := (n as Node3D).global_position - de
			empurrao.y = 0.0
			var vida: Variant = n.get("health")
			corpo.set_meta(JogadorDoMod.META_NA_FAIXA, true)
			n.call("take_damage", unidades, de, empurrao.normalized() * 4.0, 0.2)
			if is_instance_valid(corpo):
				corpo.remove_meta(JogadorDoMod.META_NA_FAIXA)
			n.remove_meta("autor_do_dano")
			if _golpe.has("prende") and vida != null and float(n.get("health")) < float(vida):      # golpe recusado não prende
				_prender(n as Node3D, float(_golpe.prende))
		elif corpo.cerebro != null:
			var antes := corpo.cerebro.alvo
			corpo.cerebro.alvo = n
			corpo.cerebro._melee_acertar(unidades)
			corpo.cerebro.alvo = antes


## Usa a paralisia que o jogador já tem (`RecepcaoDeDano.paralisar_com_animacao`: trava, pose e estado; o próprio corpo solta no prazo).
## Sem trava em sequência: nem renovando outro congelamento, nem antes de `IMUNE_A_PRENDER`; e o chefe não soca quem está preso.
## Co-op: o convidado também fica preso (RPC `net_paralisar` do corpo dele, desde 23/12; `run_net_coop_reacao.sh chefe`).
func _prender(alvo: Node3D, segundos: float) -> bool:
	var quadro := Engine.get_physics_frames()
	if alvo.get_meta("is_frozen", false) or quadro < int(alvo.get_meta(LIVRE_PARA_PRENDER, 0)):
		return false
	alvo.set_meta(LIVRE_PARA_PRENDER, quadro + ceili((segundos + IMUNE_A_PRENDER) * Engine.physics_ticks_per_second))
	if alvo.has_method("net_paralisar") and alvo.multiplayer.has_multiplayer_peer():
		alvo.rpc("net_paralisar", segundos)
	else:
		RecepcaoDeDano.paralisar_com_animacao(alvo, segundos)
	if corpo.cerebro != null:
		corpo.cerebro._melee_espera = maxf(corpo.cerebro._melee_espera, corpo.cerebro._tempo + segundos + FOLGA_APOS_PRENDER)
	_livre_em = maxf(_livre_em, _relogio + segundos + FOLGA_APOS_PRENDER)
	return true


# ------------------------------------------------------------------ corpo, gesto e efeito

## Investida (percorre a linha), salto até o centro e o zigue-zague do Shakushi.
func _mover_do_golpe(primeiro: float) -> void:
	var contatos: Array = _golpe.get("contatos", [0.0])
	if _golpe.get("investe", false):
		var dura := maxf(float(contatos[0]), 0.2)
		if _t >= _aviso_s and _t < primeiro:
			corpo.definir_movimento_de_skill((area.dir as Vector3) * (float(area.comprimento) / dura), false)
	elif _golpe.get("vai", false):
		if _t >= primeiro - 0.3 and _t < primeiro:
			var para: Vector3 = (area.a as Vector3) - corpo.global_position
			para.y = 0.0
			if para.length() > 0.9:
				corpo.definir_movimento_de_skill(para / maxf(primeiro - _t, 0.05), false)
	elif _golpe.get("zigzag", false) and _t >= _aviso_s and _t < _aviso_s + float(contatos[-1]):
		var fase := int(_t / 0.2)
		var ponto: Vector3 = (area.a as Vector3) + Vector3(cos(fase * 2.4), 0, sin(fase * 2.4)) * float(area.raio) * 0.75
		var v := ponto - corpo.global_position
		v.y = 0.0
		corpo.definir_movimento_de_skill(v.limit_length(1.0) * 18.0, false)
		corpo.encarar(ponto)


## O projétil sai do corpo e chega no contato (o relógio é o do golpe: pausa junto).
func _voar(primeiro: float) -> void:
	if not _golpe.has("voo") or _feitos > 0:
		return
	var voo := float(_golpe.voo)
	if _t < primeiro - voo:
		return
	if _projetil == null:
		_projetil = Efeito.projetil(corpo, _golpe)
		_difundir(Remoto.Etapa.VOO)
	var de := corpo.global_position + Vector3.UP * _altura() * 0.65
	var f := clampf((_t - (primeiro - voo)) / voo, 0.0, 1.0)
	_projetil.global_position = Efeito.ponto_do_voo(de, area, f)
	_projetil.rotation.y += 0.4
	if f >= 1.0:
		_projetil.queue_free()
		_projetil = null


## Co-op: o convidado vê o nome, o projétil e os cubos deste golpe (só a imagem; o dano é do servidor). Sem sala não faz nada.
func _difundir(etapa: int) -> void:
	if not is_instance_valid(corpo) or not corpo.is_inside_tree() or not multiplayer.has_multiplayer_peer():
		return
	var indice := golpes_de(chave).find(_golpe)
	if indice >= 0:
		EspelhoDeEntidades.difundir_golpe(corpo, etapa, chave, indice, area, corpo.global_position + Vector3.UP * _altura() * 0.65, _altura())


func _altura() -> float:
	return corpo.altura_base


func _clipe(nome: String, duracao: float) -> void:
	if nome != "":
		corpo.tocar_clipe(nome, duracao)


func _pausar() -> void:
	var anim := corpo.player_de_animacao()
	if _pausado or anim == null:
		return
	_pausado = true
	_velocidade_anim = anim.speed_scale
	anim.speed_scale = 0.0
	EspelhoDeEntidades.difundir_pausa(corpo, _aviso, true)


func _retomar() -> void:
	if not _pausado or not is_instance_valid(corpo):
		return
	_pausado = false
	var anim := corpo.player_de_animacao()
	if anim != null:
		anim.speed_scale = _velocidade_anim
	EspelhoDeEntidades.difundir_pausa(corpo, _aviso, false)


func _mostrar_nome(nome: String) -> void:
	if _rotulo == null:
		_rotulo = Efeito.rotulo(corpo, _altura())
	_rotulo.position.y = _altura() + 0.85
	_rotulo.text = nome + "!"
	_rotulo.visible = true


## Surge nas costas do alvo (passo silencioso do Kuro). Sem espaço, ataca de onde está.
func _surgir_atras(alvo: Node3D) -> void:
	var yaw: float = float(alvo.get("_yaw")) if alvo.get("_yaw") != null else alvo.global_rotation.y
	var costas := Vector3(sin(yaw), 0.0, cos(yaw))
	var espaco := corpo.get_world_3d().direct_space_state
	var fora: Array[RID] = [corpo.get_rid()]
	if alvo is CollisionObject3D:
		fora.append((alvo as CollisionObject3D).get_rid())
	for giro: float in [0.0, 0.9, -0.9, PI * 0.5, -PI * 0.5]:
		var onde := alvo.global_position + costas.rotated(Vector3.UP, giro) * ATRAS
		var parede := PhysicsRayQueryParameters3D.create(alvo.global_position + Vector3.UP * 0.6, onde + Vector3.UP * 0.6, 1, fora)
		if not espaco.intersect_ray(parede).is_empty():
			continue
		var chao := PhysicsRayQueryParameters3D.create(onde + Vector3.UP * 1.5, onde + Vector3.DOWN * 6.0, 1, fora)
		var h := espaco.intersect_ray(chao)
		if h.is_empty():
			continue
		var de := corpo.global_position
		corpo.global_position = h.position + Vector3.UP * 0.05
		corpo.velocity = Vector3.ZERO
		SoruEfeito.tocar(corpo, [], de + Vector3.UP * 0.9, corpo.global_position + Vector3.UP * 0.9)
		return


func _chao_de(p: Vector3) -> float:
	var fora: Array[RID] = [corpo.get_rid()]
	if _alvo is CollisionObject3D:
		fora.append((_alvo as CollisionObject3D).get_rid())
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.5, p + Vector3.DOWN * 8.0, 1, fora)
	var h := corpo.get_world_3d().direct_space_state.intersect_ray(q)
	return p.y if h.is_empty() else (h.position as Vector3).y + 0.05
