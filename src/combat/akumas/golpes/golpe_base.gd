class_name AkumaGolpe
extends Node3D
# ============================================================================
#  BASE DOS GOLPES PRÓPRIOS (13/12/2026). O remake de 12/12 usava 4 tipos fixos (investida/projétil/campo/pulsos) e todas as frutas jogavam igual; aqui cada golpe
#  é uma classe: o NOME do golpe decide o que o código faz. Um nó por uso, criado no servidor (`com_dano`) e nos outros peers (só desenho, mesma semente).
#  Quem herda escreve: `_montar()` (pose, visual, primeiro movimento), `_passo(dt)` e, se quiser, `soltar()` (tecla segurada) e `repetir()` (combo).
#  Dano SEMPRE por `acertar()`; movimento do usuário SEMPRE por `mover()`; fim SEMPRE por `encerrar()`.
# ============================================================================

const Apresentacao := preload("res://src/combat/apresentacao/apresentacao_de_golpe.gd")
const DANO_FORTE := 100.0                # antes do fator das frutas; abaixo disso é golpe de sequência
const Tela := preload("res://src/combat/apresentacao/efeitos_de_tela.gd")
const GRUPO := "golpe_de_akuma"

var dono: Node3D
var nativa: Node                      # AkumaNativa do dono (servidor e cliente); null em teste isolado
var fruta := ""
var tecla := ""
var g: Dictionary = {}
var com_dano := true
var dir := Vector3.FORWARD            # horizontal, normalizada
var mira := Vector3.FORWARD           # 3D (para golpes mirados para cima/baixo)
var ponto := Vector3.ZERO             # ponto mirado no mundo
var origem := Vector3.ZERO            # pés do dono no disparo
var semente := 1
var carga := 0.0                      # segundos segurados (golpes com `segurar`)
var extra := {}                       # dados próprios do golpe, decididos no servidor e replicados (`dados_extras`)
var ocupado_ate := 0.0                # até quando (em `t`) o corpo está preso ao golpe: nenhuma outra técnica começa

const IMUNE_APOS_CONTROLE := 2.0
const META_CONTROLE := "akuma_controle_ate"      # ms: fim do controle + imunidade, compartilhado entre golpes

var c1 := Color.WHITE
var c2 := Color.BLACK
var t := 0.0
var rng := RandomNumberGenerator.new()

# SEGURAR A TECLA = SEGURAR O GOLPE (Zoans, 13/12): o relógio do golpe para no preparo, a carga cresce, soltar dispara.
const RETENCAO_EM := 0.08             # toque curto solta antes disto: o golpe sai no mesmo tempo de sempre
const RETENCAO_LIMITE := 8.0          # rede perdida etc.: nada fica armado para sempre (o teto normal é o `carga_max`)
const CARGA_CHEIA := 1.2              # s segurados para a carga completa
const BONUS_DA_CARGA := 0.0           # o dono não pediu mais dano (e o plano do Codex recomenda não mudar): segurar arma e escolhe o momento
var retencao := false                 # a tecla está presa
var retido := false                   # o golpe está parado no preparo
var prende := true                    # segurar prende o corpo no lugar (as técnicas do mod não prendem)
var tempo_retido := 0.0
var reforco := 1.0
var _cheio := false

# CANAL (23/12/2026, pedido do dono): golpe de vários acertos segue enquanto a tecla estiver presa. `canal` = [volta para, ao chegar em] s:
# o relógio anda para trás nesse trecho e `_canal_voltou` rearma os disparos. Toque curto = o golpe de sempre. Tabela: `AkumaRegras.CANAL`.
var canal: Array = []
var canal_preso := false              # a tecla está presa e o trecho se repete
var voltas_do_canal := 0
var _pose_args: Array = []

var _marcas := {}                     # "chave:id" -> momento do último acerto
var _tiros: Array = []
var _fim_em := -1.0
var _empurroes: Array = []
var _presos: Array = []


func _ready() -> void:
	add_to_group(GRUPO)
	var cores := AkumaRegras.cores(fruta)
	c1 = cores[0]
	c2 = cores[1]
	rng.seed = semente
	origem = pes()                  # o chão sob o dono (a posição do jogador é o CENTRO da cápsula)
	global_position = origem
	_montar()


func _physics_process(dt: float) -> void:
	if not is_instance_valid(dono):
		queue_free()
		return
	if retencao and t + dt >= RETENCAO_EM and _fim_em < 0.0:
		_segurar_passo(dt)
		return
	t += dt
	if canal_preso and _fim_em < 0.0 and t >= float(canal[1]):
		_voltar_canal()
	_passo_dos_tiros(dt)
	_passo_dos_controles(dt)
	if _fim_em >= 0.0:
		if t >= _fim_em and _tiros.is_empty() and _empurroes.is_empty() and _presos.is_empty():
			queue_free()
		return
	_passo(dt)


func _voltar_canal() -> void:
	var seg := float(canal[1]) - float(canal[0])
	t -= seg
	voltas_do_canal += 1
	for k in _marcas:
		_marcas[k] = float(_marcas[k]) - seg
	if com_dano and nativa != null:
		nativa.canal_girou(self)                    # mira nova, igual em todos os peers
	if not _pose_args.is_empty():
		por_pose(dono, _pose_args[0], _pose_args[1], _pose_args[2])
	var anim: Variant = dono.get("_proc_anim")
	if anim != null and anim.get("_baked") != null:     # gesto em clipe: volta junto
		anim._baked_t = maxf(0.0, float(anim._baked_t) - seg * float(anim._baked_speed))
	_canal_voltou(seg)


## Quem tem canal rearma aqui os contadores do trecho repetido (`t` já voltou `_seg` s).
func _canal_voltou(_seg: float) -> void:
	pass


## De `de` até o ponto mirado (o que a mira da tela aponta); perto demais, vale a direção da câmera.
func rumo(de: Vector3) -> Vector3:
	if ponto != Vector3.ZERO and ponto.distance_to(de) > 2.5:
		return (ponto - de).normalized()
	return mira.normalized()


## Chaves a mais que o golpe quer nos dados replicados (depois de `mirar_assistido`).
func dados_extras() -> Dictionary:
	return {}


## Pergunta ANTES de cobrar energia e recarga (falta terreno, falta alvo obrigatório). Não mexe em nada: o nó ainda não está na cena.
func recusa() -> bool:
	return false


func ocupa() -> bool:
	return t < ocupado_ate


func _montar() -> void:
	pass


func _passo(_dt: float) -> void:
	encerrar()


## A tecla foi solta. Golpes com `segurar` próprio sobrescrevem; nos retidos (Zoans), o relógio volta a andar.
func soltar() -> void:
	if not retencao:
		return
	retencao = false
	if not retido:
		return
	retido = false
	reforco = 1.0 + BONUS_DA_CARGA * clampf(tempo_retido / CARGA_CHEIA, 0.0, 1.0)
	_largar_pose_retida()
	if not _pose_args.is_empty():
		pose(_pose_args[0], _pose_args[1], _pose_args[2])
	som("whoosh", pes(), 0.8)


func _segurar_passo(dt: float) -> void:
	# quem solta o golpe é o controlador; se ele sumiu (fruta reequipada na virada do dia, troca de fruta), ninguém mais soltaria
	if interrompido() or not is_instance_valid(nativa) or tempo_retido > RETENCAO_LIMITE:
		cancelar()
		return
	if not retido:
		retido = true
		if is_instance_valid(dono):
			dono.set_meta("akg_retido", true)
	tempo_retido += dt
	if prende:
		firmar(0.1)
	var q := clampf(tempo_retido / CARGA_CHEIA, 0.0, 1.0)
	# a carga se vê: anéis que sobem do chão e fecham no corpo, mais depressa e mais juntos até ficar pronta
	if int(tempo_retido * (6.0 + 8.0 * q)) != int((tempo_retido - dt) * (6.0 + 8.0 * q)):
		_anel_de_carga(q)
	if q >= 1.0 and not _cheio:
		_cheio = true
		estouro(peito(), 0.9, 30, 4.5)
		som("snap", peito(), 1.7)
		tremor(0.04, 0.12)
		Tela.brilho(dono, peito() + Vector3.UP * 0.9)


func _anel_de_carga(q: float) -> void:
	var anel := TorusMesh.new()
	anel.outer_radius = 1.05 - 0.25 * q
	anel.inner_radius = anel.outer_radius - 0.035 - 0.03 * q
	var no := Node3D.new()
	add_child(no)
	no.top_level = true
	no.global_position = pes() + Vector3.UP * 0.1
	malha(no, anel, material_vivo(c1.lerp(Color.WHITE, q * 0.6), 1.2, 0.75))
	var tw := no.create_tween().set_parallel()
	tw.tween_property(no, "position:y", no.position.y + 1.5, 0.4)
	tw.tween_property(no, "scale", Vector3(0.45, 1.0, 0.45), 0.4)
	tw.chain().tween_callback(no.queue_free)


func _largar_pose_retida() -> void:
	if is_instance_valid(dono) and dono.has_meta("akg_retido"):
		dono.remove_meta("akg_retido")


func _exit_tree() -> void:
	_largar_pose_retida()


## A mesma tecla foi apertada com o golpe ainda vivo (combo/segunda etapa). true = consumiu o aperto (não paga custo de novo).
func repetir() -> bool:
	return false


## Cancelamento (morte, troca de fruta, captura).
func cancelar() -> void:
	retencao = false
	retido = false
	_largar_pose_retida()
	_tiros.clear()
	_empurroes.clear()
	soltar_presos()
	queue_free()


## Nada novo acontece; os tiros no ar terminam o voo e o nó sai `espera` s depois (tempo das partículas).
func encerrar(espera := 0.6) -> void:
	if _fim_em >= 0.0:
		return
	_fim_em = t + espera
	for n in find_children("*", "CPUParticles3D", true, false):
		(n as CPUParticles3D).emitting = false


func encerrado() -> bool:
	return _fim_em >= 0.0


# ====================================================================================================== corpo do dono
## Pés do dono agora. Convidado visto pelo servidor: a cópia é arrastada pelo próprio `AkumaNativa` durante o movimento, então a posição vale.
func pes() -> Vector3:
	return nativa._pes() if nativa != null else dono.global_position


func peito() -> Vector3:
	return pes() + Vector3.UP * 1.05


## Move o usuário por `dur` s a `vel` (3D). `manda_y`: a velocidade vertical é a do golpe (salto, mergulho, voo); senão a gravidade segue valendo.
func mover(vel: Vector3, dur: float, manda_y := false) -> void:
	if not com_dano or nativa == null or dur <= 0.0:
		return
	nativa.mover_dono(vel, dur, manda_y)


## Teleporte curto (só o servidor decide; o dono convidado recebe o mesmo destino).
func teleportar(destino: Vector3) -> void:
	if com_dano and nativa != null:
		nativa.teleportar_dono(destino)


## Pose de `AkumaPoses` por `dur` s; `contato` = segundo em que o corpo chega à pose do acerto.
func pose(nome: String, dur: float, contato := 0.2) -> void:
	if not is_instance_valid(dono):
		return
	_pose_args = [nome, dur, contato]
	por_pose(dono, nome, dur, contato)


## A mesma pose sem um golpe (gesto reserva de `gesto_de_golpe.gd`).
static func por_pose(dono: Node3D, nome: String, dur: float, contato := 0.2) -> void:
	var vez: int = int(dono.get_meta("akg_pose_vez", 0)) + 1          # o relógio de uma pose antiga não tira a nova
	dono.set_meta("akg_pose_vez", vez)
	dono.set_meta("akg_pose_dur", dur)
	dono.set_meta("akg_pose_contato", contato)
	dono.set_meta("custom_pose", nome)
	Apresentacao.rastros(dono, dur)    # a fita acompanha o golpe inteiro, também depois de segurar
	dono.get_tree().create_timer(dur).timeout.connect(_tirar_pose.bind(dono, nome, vez))


static func _tirar_pose(quem: Variant, nome: String, vez: int) -> void:
	if is_instance_valid(quem) and quem.get_meta("custom_pose", "") == nome and not quem.has_meta("akg_retido") and int(quem.get_meta("akg_pose_vez", 0)) == vez:
		quem.remove_meta("custom_pose")


# ====================================================================================================== geometria (pura: testável sem cena)
## `p` está a até `raio` do segmento de→ate (cápsula)?
static func na_linha(p: Vector3, de: Vector3, ate: Vector3, raio: float) -> bool:
	return Geometry3D.get_closest_point_to_segment(p, de, ate).distance_to(p) <= raio


## Cone/leque: até `alcance` de `de`, dentro de `graus` (abertura TOTAL) em torno de `frente`, e até `altura` acima/abaixo.
static func no_cone(p: Vector3, de: Vector3, frente: Vector3, alcance: float, graus: float, altura := 2.4) -> bool:
	var rel := p - de
	if absf(rel.y) > altura:
		return false
	rel.y = 0.0
	var d := rel.length()
	if d > alcance:
		return false
	if d < 0.6:
		return true
	var f := Vector3(frente.x, 0.0, frente.z).normalized()
	return rad_to_deg(acos(clampf(rel.normalized().dot(f), -1.0, 1.0))) <= graus * 0.5


## Anel no chão entre `r0` e `r1` metros do centro.
static func no_anel(p: Vector3, centro: Vector3, r0: float, r1: float, altura := 2.4) -> bool:
	if absf(p.y - centro.y) > altura:
		return false
	var d := Vector2(p.x - centro.x, p.z - centro.z).length()
	return d >= r0 and d <= r1


# ====================================================================================================== alvos e dano (só o servidor)
func alvos() -> Array[Node3D]:
	return AkumaAcerto.alvos(get_tree(), dono) if com_dano else ([] as Array[Node3D])


func alvos_na_linha(de: Vector3, ate: Vector3, raio: float) -> Array[Node3D]:
	return alvos().filter(func(a: Node3D) -> bool: return na_linha(AlvosDeGolpe.centro(a), de, ate, raio))


func alvos_no_cone(de: Vector3, frente: Vector3, alcance: float, graus: float, altura := 2.4) -> Array[Node3D]:
	return alvos().filter(func(a: Node3D) -> bool: return no_cone(AlvosDeGolpe.centro(a), de, frente, alcance, graus, altura))


func alvos_perto(centro: Vector3, raio: float) -> Array[Node3D]:
	return AkumaAcerto.perto(get_tree(), dono, centro, raio) if com_dano else ([] as Array[Node3D])


func alvos_no_anel(centro: Vector3, r0: float, r1: float, altura := 2.4) -> Array[Node3D]:
	return alvos().filter(func(a: Node3D) -> bool: return no_anel(AlvosDeGolpe.centro(a), centro, r0, r1, altura))


## true se `alvo` ainda pode ser acertado pela `chave` (uma vez, ou de novo após `intervalo` s); marca o uso.
func primeira_vez(alvo: Node3D, chave := "", intervalo := -1.0) -> bool:
	var k := "%s:%d" % [chave, alvo.get_instance_id()]
	if _marcas.has(k) and (intervalo < 0.0 or t - float(_marcas[k]) < intervalo):
		return false
	_marcas[k] = t
	return true


## Um acerto. `de` = origem (o inimigo é empurrado para longe dela; ZERO = sem o empurrão do Minecraft).
## `extra`: empurrao (Vector3), atordoar (s), lento ([fator, s]), atirar ([força, subida]), de_atirar (Vector3).
func acertar(alvo: Node3D, dano: float, de := Vector3.ZERO, extra: Dictionary = {}) -> void:
	if not com_dano or not is_instance_valid(alvo):
		return
	# Sem a janela de clique rápido: cada golpe cuida da própria repetição (`primeira_vez`), senão o 2º acerto de um combo sumiria.
	if dano * reforco >= DANO_FORTE and nativa != null:          # todo kit ganha o quadro de impacto no acerto pesado, não só o que chama `impacto("F")`
		nativa.marcar_impacto()
	AkumaAcerto.ferir(dono, alvo, dano * reforco, de, extra.get("empurrao", Vector3.ZERO), float(extra.get("atordoar", 0.3)), false)
	if extra.has("lento"):
		AkumaAcerto.lentidao(alvo, float(extra.lento[0]), float(extra.lento[1]))
	if extra.has("atirar"):
		AkumaAcerto.atirar(alvo, extra.get("de_atirar", pes()), float(extra.atirar[0]), float(extra.atirar[1]))


# ====================================================================================================== controle do alvo
static func e_chefe(alvo: Node) -> bool:
	return alvo.is_in_group("chefes") or alvo.is_in_group("boss")


## Quem NÃO pode ser preso: só chefe de verdade. O MINI-chefe (Doll, capitães) está no grupo `chefes` por causa da barra de vida no topo,
## mas é preso como qualquer inimigo (19/12/2026, pedido do dono).
static func imune_a_prisao(alvo: Node) -> bool:
	if not e_chefe(alvo):
		return false
	var ficha: Variant = alvo.get("ficha")
	return not (ficha is Dictionary and bool((ficha as Dictionary).get("mini_chefe", false)) and not bool((ficha as Dictionary).get("chefe", false)))


## Desloca o alvo até `distancia` m na direção `rumo`, parando na parede (nunca teleporta através). Chefe não sai do lugar.
func empurrar(alvo: Node3D, rumo: Vector3, distancia: float, dur := 0.16) -> void:
	if not com_dano or not (alvo is CharacterBody3D) or e_chefe(alvo) or rumo.length_squared() < 0.0001:
		return
	_empurroes.append({"a": alvo, "v": rumo.normalized() * (distancia / dur), "resta": dur})


## Segura o alvo parado por `seg` (sono, agarrão, atordoamento). false = chefe ou ainda imune do controle anterior.
func prender(alvo: Node3D, seg: float) -> bool:
	if not com_dano or not (alvo is CharacterBody3D) or imune_a_prisao(alvo):
		return false
	var agora := Time.get_ticks_msec()
	if agora < int(alvo.get_meta(META_CONTROLE, 0)):
		return false
	alvo.set_meta(META_CONTROLE, agora + int((seg + IMUNE_APOS_CONTROLE) * 1000.0))
	_presos.append({"a": alvo, "resta": seg})
	PresoNoCombo.prender(alvo, seg)
	return true


## Solta antes da hora quem este golpe prendeu.
func soltar_presos() -> void:
	for p in _presos:
		if is_instance_valid(p.a):
			PresoNoCombo.liberar(p.a)
	_presos.clear()


func _passo_dos_controles(dt: float) -> void:
	for i in range(_empurroes.size() - 1, -1, -1):
		var e: Dictionary = _empurroes[i]
		e.resta -= dt
		if not is_instance_valid(e.a) or e.resta < -dt * 0.5:
			_empurroes.remove_at(i)
			continue
		(e.a as CharacterBody3D).move_and_collide((e.v as Vector3) * minf(dt, dt + float(e.resta)))
		if e.resta <= 0.0:
			_empurroes.remove_at(i)
	for i in range(_presos.size() - 1, -1, -1):
		var p: Dictionary = _presos[i]
		p.resta -= dt
		if not is_instance_valid(p.a) or p.resta <= 0.0:
			_presos.remove_at(i)
			continue
		AkumaAcerto.travar(p.a)


# ====================================================================================================== tiros
## Põe um projétil no ar. `o`: vel (Vector3), vida, raio, gravidade, perfura (bool), ricochetes (int), volta_em (s: inverte para o dono),
## guiado (rad/s), explosao (m; 0 = só quem tocou), dano, extra (ver `acertar`), visual (Node3D já criado), aponta (bool), ao_bater (Callable(pos, alvo)).
func atirar_projetil(de: Vector3, o: Dictionary) -> Dictionary:
	var no: Node3D = o.get("visual")
	if no == null:
		no = Node3D.new()
	add_child(no)
	no.top_level = true
	no.global_position = de
	if bool(o.get("trilha", true)):
		Apresentacao.trilha(no, fruta, c1, c2, float(o.get("raio", 0.5)))
	var p := {"pos": de, "vel": o.get("vel", dir * 30.0), "vida": float(o.get("vida", 1.5)), "raio": float(o.get("raio", 0.5)),
		"gravidade": float(o.get("gravidade", 0.0)), "perfura": bool(o.get("perfura", false)), "ricochetes": int(o.get("ricochetes", 0)),
		"volta_em": float(o.get("volta_em", -1.0)), "guiado": float(o.get("guiado", 0.0)), "explosao": float(o.get("explosao", 0.0)),
		"dano": float(o.get("dano", 0.0)), "extra": o.get("extra", {}), "no": no, "aponta": bool(o.get("aponta", true)),
		"ao_bater": o.get("ao_bater", Callable()), "idade": 0.0, "voltando": false, "chave": "tiro%d" % rng.randi()}
	_tiros.append(p)
	return p


func tiros_no_ar() -> int:
	return _tiros.size()


func _passo_dos_tiros(dt: float) -> void:
	for i in range(_tiros.size() - 1, -1, -1):
		if not _andar_tiro(_tiros[i], dt):
			var no: Node3D = _tiros[i].no
			if is_instance_valid(no):
				no.queue_free()
			_tiros.remove_at(i)


func _andar_tiro(p: Dictionary, dt: float) -> bool:
	p.vida -= dt
	p.idade += dt
	if p.volta_em >= 0.0 and p.idade >= p.volta_em:
		var rumo: Vector3 = peito() - p.pos
		if not p.voltando:
			p.voltando = true
			p.chave += "v"                                    # na volta o mesmo alvo pode ser acertado outra vez
		if rumo.length() < 1.2:
			return false
		p.vel = rumo.normalized() * (p.vel as Vector3).length()
	elif p.guiado > 0.0:
		var alvo := _mais_perto(p.pos, 14.0)
		if alvo != null:
			var v: Vector3 = p.vel
			var quer: Vector3 = (AlvosDeGolpe.centro(alvo) - (p.pos as Vector3)).normalized()
			var ang := v.normalized().angle_to(quer)
			if ang > 0.001:
				p.vel = v.normalized().slerp(quer, minf(1.0, float(p.guiado) * dt / ang)) * v.length()
	var de: Vector3 = p.pos
	p.vel.y -= p.gravidade * dt
	p.pos += p.vel * dt
	var parede := bate_parede(de, p.pos)
	# O alvo é resolvido pela linha percorrida (não atravessa em tiro rápido).
	if not parede.is_empty():
		p.pos = parede.position
		_mover_visual(p)
		if p.ricochetes > 0:
			p.ricochetes -= 1
			_tiro_bateu(p.pos, parede.normal, null)
			p.vel = (p.vel as Vector3).bounce(parede.normal)
			p.pos += parede.normal * 0.1
			return true
		_bater(p, p.pos, null)
		return false
	_mover_visual(p)
	for a in alvos_na_linha(de, p.pos, p.raio):
		if not primeira_vez(a, p.chave):
			continue
		_bater(p, AlvosDeGolpe.centro(a), a)
		if not p.perfura:
			return false
	if p.vida <= 0.0:
		if p.explosao > 0.0:
			_bater(p, p.pos, null)
		return false
	return true


func _mover_visual(p: Dictionary) -> void:
	var no: Node3D = p.no
	if not is_instance_valid(no):
		return
	no.global_position = p.pos
	var v: Vector3 = p.vel
	if p.aponta and v.length_squared() > 0.01 and absf(v.normalized().y) < 0.99:
		no.look_at(p.pos + v, Vector3.UP)


func _bater(p: Dictionary, onde: Vector3, alvo: Node3D) -> void:
	if p.explosao > 0.0:
		estouro(onde, p.explosao * 0.5)
		som("impact", onde)
		for a in alvos_perto(onde, p.explosao):
			acertar(a, p.dano, onde, p.extra)
	elif alvo != null:
		estouro(onde, 0.5)
		acertar(alvo, p.dano, p.pos - (p.vel as Vector3).normalized(), p.extra)
	var f: Callable = p.ao_bater
	if f.is_valid():
		f.call(onde, alvo)
	_tiro_bateu(onde, -(p.vel as Vector3).normalized(), alvo)


## Um projétil bateu em parede (`alvo` null) ou em alguém. Só desenho: cada kit põe o seu.
func _tiro_bateu(_onde: Vector3, _normal: Vector3, _alvo: Node3D) -> void:
	pass


func _mais_perto(de: Vector3, raio: float) -> Node3D:
	var melhor: Node3D
	var d := raio
	for a in AkumaAcerto.alvos(get_tree(), dono):             # guiagem vale também no desenho dos outros peers (só muda o visual)
		var x := AlvosDeGolpe.centro(a).distance_to(de)
		if x < d:
			d = x
			melhor = a
	return melhor


# ====================================================================================================== peças visuais
## Material emissivo simples (lê de longe, barato). `alfa` < 1 = translúcido (prévias, rastros).
static func material_vivo(cor: Color, energia := 1.0, alfa := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(cor.r * energia, cor.g * energia, cor.b * energia, alfa)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if alfa < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if alfa < 1.0 or energia > 1.0:                      # o que é ENERGIA (brilha ou é translúcido) tem veios que correm; peça sólida não muda
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture = _veios()
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3(0.45, 0.45, 0.45)
		m.set_meta("corre", true)
	return m


static var _tex_veios: ImageTexture


## Veios de energia: branco com o alfa em faixas irregulares (nunca abaixo de 0,45, para a forma continuar legível).
static func _veios() -> ImageTexture:
	if _tex_veios == null:
		var ruido := FastNoiseLite.new()
		ruido.seed = 13
		ruido.frequency = 0.06
		ruido.fractal_octaves = 3
		var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		for y in 64:
			for x in 64:
				var v := clampf(ruido.get_noise_2d(x * 1.0, y * 3.2) * 1.4 + 0.5, 0.0, 1.0)   # esticado: vira risco, não mancha
				img.set_pixel(x, y, Color(0.75 + 0.25 * v, 0.75 + 0.25 * v, 0.75 + 0.25 * v, 0.45 + 0.55 * smoothstep(0.25, 0.8, v)))
		img.generate_mipmaps()
		_tex_veios = ImageTexture.create_from_image(img)
	return _tex_veios


static func malha(pai: Node3D, forma: Mesh, mat: Material, pos := Vector3.ZERO, giro_graus := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = forma
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = giro_graus
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(mi)
	if mat != null and mat.has_meta("corre") and mi.is_inside_tree():
		mi.create_tween().set_loops().tween_property(mat, "uv1_offset", Vector3(1.0, 1.0, 1.0), 0.45).as_relative()
	return mi


## Barra de `de` até `ate` (coordenadas do mundo).
static func fita(pai: Node3D, de: Vector3, ate: Vector3, mat: Material, largura := 0.2, espessura := 0.05) -> MeshInstance3D:
	var d := ate - de
	var caixa := BoxMesh.new()
	caixa.size = Vector3(largura, espessura, maxf(d.length(), 0.01))
	var mi := malha(pai, caixa, mat)
	mi.top_level = true
	mi.global_position = de.lerp(ate, 0.5)
	if d.length_squared() > 0.0001 and absf(d.normalized().y) < 0.99:
		mi.look_at(ate, Vector3.UP)
	return mi


## Some com o nó depois de `seg` s (o nó pode já ter saído com o golpe).
func sumir_em(no: Node, seg: float) -> void:
	get_tree().create_timer(seg).timeout.connect(_sumir.bind(no.get_instance_id()))


static func _sumir(id: int) -> void:
	var no := instance_from_id(id) as Node
	if no != null:
		no.queue_free()


## O alvo (na lista) mais perto de `de`, ou null.
static func o_mais_perto(lista: Array[Node3D], de: Vector3) -> Node3D:
	var melhor: Node3D
	for a in lista:
		if melhor == null or AlvosDeGolpe.centro(a).distance_squared_to(de) < AlvosDeGolpe.centro(melhor).distance_squared_to(de):
			melhor = a
	return melhor


## Movimento contínuo (patinar, voar): quem decide a cada tick é o peer do dono; o servidor arrasta a cópia do convidado. Sem RPC por quadro.
func mover_continuo(vel: Vector3, manda_y := false) -> void:
	if nativa != null and (com_dano or e_dono_local()):
		nativa.iniciar_dash(vel, 0.05, manda_y, manda_y)


## A mira de agora (golpes que se guiam enquanto duram).
func mira_viva() -> Vector3:
	return nativa._mira() if nativa != null else mira


# ====================================================================================================== efeitos
## Peso do impacto (tabela do plano): "L" leve, "M" médio, "F" forte.
func impacto(nivel: String) -> void:
	var v: Array = {"L": [0.05, 0.10], "M": [0.14, 0.16], "F": [0.3, 0.22]}[nivel]
	tremor(v[0], v[1])
	if nivel == "F":
		Tela.impacto(dono)


## Este peer é o de quem usou o golpe? (prévias de mira só aparecem para ele)
func e_dono_local() -> bool:
	return is_instance_valid(dono) and dono.get("_is_authority") == true

func tremor(amp: float, seg: float) -> void:
	if is_instance_valid(dono):
		AkumaNativa.tremer_de(dono, amp, seg)


func som(nome: String, onde := Vector3.INF, tom := 1.0) -> void:
	AkumaVisual.som(get_tree(), nome, pes() if onde == Vector3.INF else onde, tom)


func estouro(onde: Vector3, raio := 1.0, quantidade := 36, vel := 6.0) -> void:
	AkumaVisual.estouro(get_tree(), onde, c1, c2, raio, quantidade, vel)


func onda(onde: Vector3, raio: float, dur := 0.5) -> void:
	AkumaVisual.onda(get_tree(), onde, raio, c1, c2, dur)


func chao(p: Vector3) -> Vector3:
	var hit := bate_parede(p + Vector3.UP * 4.0, p + Vector3.DOWN * 12.0)          # inimigo divide a camada 1 com o piso: não conta
	return hit.position if not hit.is_empty() else p


# ====================================================================================================== ajudas dos golpes
## Parede/chão do mundo entre `de` e `ate` (alvos não contam). {} = caminho livre.
func bate_parede(de: Vector3, ate: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(de, ate, 1)
	var fora: Array[RID] = []
	if dono is CollisionObject3D:
		fora.append(dono.get_rid())
	for i in 9:                                   # corpo de alvo no caminho não esconde a parede atrás dele
		q.exclude = fora
		var hit := mundo_fisico().intersect_ray(q)
		if hit.is_empty() or not (hit.collider as Node).is_in_group(AlvosDeGolpe.GRUPO):
			return hit
		fora.append(hit.rid)
	return {}


## Vale também em `recusa()`, quando o nó ainda não está na cena.
func mundo_fisico() -> PhysicsDirectSpaceState3D:
	return (get_world_3d() if is_inside_tree() else dono.get_world_3d()).direct_space_state


## Frente que viaja: quem ela varreu entre `antes` e `depois` metros de `inicio` (na altura dele), do mais perto ao mais longe.
## `recuo` > 0 faz um V (as pontas ficam para trás). A parede corta cada coluna da frente, não a frente toda.
func na_frente(inicio: Vector3, frente: Vector3, antes: float, depois: float, meia_largura: float, meia_altura: float, recuo := 0.0) -> Array[Node3D]:
	var lado := frente.cross(Vector3.UP).normalized()
	var saida: Array[Node3D] = []
	for a in alvos():
		var rel := AlvosDeGolpe.centro(a) - inicio
		var f := rel.dot(frente)
		var l := rel.dot(lado)
		if f < -0.2 or absf(l) > meia_largura or absf(rel.y) > meia_altura:
			continue
		var atraso := absf(l) * recuo
		if f < antes - atraso - 0.35 or f > depois - atraso + 0.35:
			continue
		if not visivel(inicio + lado * l, a):
			continue
		saida.append(a)
	saida.sort_custom(func(x: Node3D, y: Node3D) -> bool: return (AlvosDeGolpe.centro(x) - inicio).dot(frente) < (AlvosDeGolpe.centro(y) - inicio).dot(frente))
	return saida


## Alvos na esfera sem cobertura entre o centro e eles.
func na_esfera(centro: Vector3, raio: float) -> Array[Node3D]:
	var saida: Array[Node3D] = []
	for a in alvos():
		if AlvosDeGolpe.centro(a).distance_to(centro) <= raio + 0.35 and visivel(centro, a):
			saida.append(a)
	return saida


## Ponto de chão mirado, a no máximo `alcance` m (horizontal) do dono. ZERO = não há chão.
func chao_mirado(alcance: float) -> Vector3:
	var de := pes()
	var rel := (ponto - de) if ponto != Vector3.ZERO else dir * alcance
	rel.y = 0.0
	if rel.length() > alcance:
		rel = rel.normalized() * alcance
	var alto := de + rel + Vector3.UP * 3.0
	var hit := bate_parede(alto, alto + Vector3.DOWN * 9.0)
	return hit.get("position", Vector3.ZERO)


## O dono está no chão? A cópia do convidado no servidor só recebe posição (não faz física): ali quem responde é um raio nos pés.
func no_chao() -> bool:
	var corpo := dono as CharacterBody3D
	if corpo == null:
		return false
	if corpo.is_on_floor() or bool(corpo.get("_is_authority")):
		return corpo.is_on_floor()
	return not bate_parede(pes() + Vector3.UP * 0.5, pes() + Vector3.DOWN * 0.35).is_empty()


## Há `altura` m livres acima da cabeça?
func teto_livre(altura: float) -> bool:
	var de := pes() + Vector3.UP * 1.6
	return bate_parede(de, de + Vector3.UP * altura).is_empty()


## Alvos na linha sem parede entre `de` e eles (leques, discos e explosões não atravessam cobertura).
func visivel(de: Vector3, a: Node3D) -> bool:
	return bate_parede(de, AlvosDeGolpe.centro(a)).is_empty()


## Usuário parado (sem andar) por `dur` s; a gravidade continua valendo.
func firmar(dur: float) -> void:
	mover(Vector3.ZERO, dur)


## Levanta o alvo até `altura` m. Chefe não sai do chão.
func erguer(alvo: Node3D, altura: float) -> void:
	if com_dano and alvo is CharacterBody3D and not e_chefe(alvo):
		var b := alvo as CharacterBody3D
		b.velocity.y = maxf(b.velocity.y, sqrt(2.0 * 25.0 * altura))


## O usuário perdeu o corpo no meio do golpe (atordoado, derrubado, capturado)?
func interrompido() -> bool:
	return com_dano and is_instance_valid(dono) and dono.has_method("corpo_livre_para_golpe") and not dono.corpo_livre_para_golpe()


## TRANSFORMAÇÃO PARCIAL: as partes da forma Zoan (as mesmas do J) no corpo do usuário, com a parte humana substituída escondida.
## Dura `dur` s (0 = enquanto o golpe existir). Já transformado, devolve a forma inteira.
func transformar(partes: Array, dur := 0.0) -> FormaZoan:
	return FormaZoan.parcial(self, dono, fruta, partes, dur)


## Modelo do Blender solto no mundo, apontando para `rumo_` (no GLB a frente é -Z). Some em `dur` s (0 = fica com o golpe).
func peca(nome: String, pos: Vector3, rumo_: Vector3, dur := 0.0, escala := 1.0, tinta: Variant = null) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.top_level = true
	apontar(n, pos, rumo_)
	AkumaVisual.modelo(n, nome, escala, tinta)
	if dur > 0.0:
		sumir_em(n, dur)
	return n


static func apontar(n: Node3D, pos: Vector3, rumo_: Vector3) -> void:
	var f := rumo_.normalized() if rumo_.length_squared() > 0.0001 else Vector3.FORWARD
	var alto := Vector3.UP if absf(f.y) < 0.99 else Vector3.BACK
	n.global_transform = Transform3D(Basis.looking_at(f, alto), pos)


## Rastro em arco (graus em torno de `frente`), no plano horizontal de `centro`.
func arco(centro: Vector3, frente: Vector3, raio: float, graus: float, cor: Color, dur := 0.2, largura := 0.12) -> void:
	var mat := material_vivo(cor, 1.2)
	var antes := Vector3.ZERO
	for i in 9:
		var ang := deg_to_rad(-graus * 0.5 + graus * i / 8.0)
		var p := centro + Vector3(frente.x, 0.0, frente.z).normalized().rotated(Vector3.UP, ang) * raio
		if i > 0:
			sumir_em(fita(self, antes, p, mat, largura, 0.04), dur)
		antes = p


func risco(de: Vector3, ate: Vector3, cor: Color, dur := 0.15, largura := 0.03, energia := 1.2) -> void:
	sumir_em(fita(self, de, ate, material_vivo(cor, energia), largura, largura), dur)


## Arranca blocos do mundo em todos os peers (mesma semente).
func quebrar_blocos(centro: Vector3, raio: float, maximo: int) -> int:
	return AkumaAcerto.arrancar_blocos(get_tree(), centro, raio, maximo, rng)


# ====================================================================================================== ALCANCE MÍNIMO (13/12, docs/PLANO_ALCANCE_GOLPES_CODEX.md)
## Todo golpe que não lança projétil alcança ao menos o que o CLIQUE corpo a corpo alcança (3,4 m até o centro do inimigo) ou se aproxima até lá.
## `tools/dev_tests/test_alcance_golpes.gd` calcula o alcance do clique na tabela do Melee e reprova golpe abaixo dele.
const ALCANCE_MINIMO := 3.5
const COLADO := 1.8


## Assistência de mira no aperto/soltura: {alcance, graus (abertura total da busca), correcao (graus)}. Vazio = sem assistência.
func assistencia() -> Dictionary:
	return {}


## Alvo vivo e à vista mais alinhado com a mira, para os golpes curtos. Só o servidor enxerga alvos.
func alvo_assistido(alcance: float, graus: float, meia_altura := 1.5) -> Node3D:
	var de := pes() + Vector3.UP * 0.9
	var melhor: Node3D
	var menor := INF
	for a in AkumaAcerto.alvos(dono.get_tree(), dono):
		var rel := AlvosDeGolpe.centro(a) - de
		if absf(rel.y) > meia_altura:
			continue
		rel.y = 0.0
		if rel.length() > alcance + 0.1 or rel.length_squared() < 0.0001:
			continue
		var ang := dir.angle_to(rel.normalized())
		var teto := deg_to_rad(graus * 0.5)
		if rel.length() <= COLADO:                       # o clique pega quem está colado, mesmo torto: o golpe também
			teto = maxf(teto, deg_to_rad(45.0))
		if ang <= teto and ang < menor and bate_parede(de, AlvosDeGolpe.centro(a)).is_empty():
			menor = ang
			melhor = a
	return melhor


## Vira `dir`/`mira` para o alvo, até `correcao` graus. Chamado pelo servidor ANTES de avisar os outros peers (todos desenham o mesmo rumo).
func mirar_assistido() -> void:
	var cfg := assistencia()
	if cfg.is_empty():
		return
	var a := alvo_assistido(float(cfg.alcance), float(cfg.graus))
	if a == null:
		return
	var rel := AlvosDeGolpe.centro(a) - peito()
	var plano := Vector3(rel.x, 0.0, rel.z)
	if plano.length_squared() < 0.01:
		return
	var giro := dir.signed_angle_to(plano.normalized(), Vector3.UP)
	var limite := deg_to_rad(45.0 if plano.length() <= COLADO else float(cfg.correcao))
	dir = dir.rotated(Vector3.UP, clampf(giro, -limite, limite)).normalized()
	mira = (dir + Vector3.UP * clampf(rel.y / plano.length(), -0.6, 0.6)).normalized()
	ponto = Vector3.ZERO


## Quanto do comprimento sobra antes da primeira parede.
func ate_a_parede(de: Vector3, r: Vector3, comprimento: float) -> float:
	var hit := bate_parede(de, de + r * comprimento)
	return comprimento if hit.is_empty() else de.distance_to(hit.position)


## Alvos cujo CENTRO está no corredor (caixa) que sai de `de` rumo a `r`: é a mesma caixa que `volume_corredor` desenha.
func no_corredor(de: Vector3, r: Vector3, comprimento: float, largura: float, altura: float) -> Array[Node3D]:
	var inv := Basis.looking_at(r, Vector3.UP).inverse()
	var saida: Array[Node3D] = []
	for a in alvos():
		var rel := inv * (AlvosDeGolpe.centro(a) - de)
		if -rel.z >= 0.0 and -rel.z <= comprimento and absf(rel.x) <= largura * 0.5 and absf(rel.y) <= altura * 0.5 and visivel(de, a):
			saida.append(a)
	return saida


## Traço TRANSLÚCIDO: o contorno do jogo não o pinta de preto (um `risco` fino e opaco vira linha escura).
func traco(de: Vector3, ate: Vector3, cor: Color, dur := 0.16, largura := 0.05, alfa := 0.9) -> void:
	sumir_em(fita(self, de, ate, material_vivo(cor, 1.25, alfa), largura, largura), dur)


## A área do golpe marcada NO CHÃO: faixa fraca do tamanho exato do que fere, bordas e ponta acesas. Para na parede, como o dano.
func volume_corredor(de: Vector3, r: Vector3, comprimento: float, largura: float, _altura: float, cor: Color, dur := 0.16) -> void:
	var fim := ate_a_parede(de, r, comprimento)
	var plano := Vector3(r.x, 0.0, r.z).normalized()
	if fim < 0.05 or plano == Vector3.ZERO:
		return
	var pe := Vector3(de.x, pes().y + 0.04, de.z)
	var lado := plano.cross(Vector3.UP).normalized() * largura * 0.5
	sumir_em(fita(self, pe, pe + plano * fim, material_vivo(cor, 1.0, 0.22), largura, 0.01), dur + 0.08)
	for x: float in [-1.0, 1.0]:
		traco(pe + lado * x, pe + lado * x + plano * fim, cor, dur + 0.08, 0.05, 0.8)
	traco(pe + plano * fim - lado, pe + plano * fim + lado, cor, dur + 0.08, 0.07, 0.8)


## Anéis de pressão ao longo da estocada, do tamanho da largura que fere.
func aneis_de_pressao(de: Vector3, r: Vector3, comprimento: float, raio: float, cor: Color, dur := 0.16) -> void:
	var fim := ate_a_parede(de, r, comprimento)
	for i in 3:
		var u := 0.4 + 0.3 * i
		var anel := TorusMesh.new()
		anel.outer_radius = raio * (0.55 + 0.22 * i)
		anel.inner_radius = anel.outer_radius - 0.06
		var no := Node3D.new()
		add_child(no)
		no.top_level = true
		apontar(no, de + r * fim * u, r)
		malha(no, anel, material_vivo(cor, 1.2, 0.8 - 0.12 * i), Vector3.ZERO, Vector3(90, 0, 0))
		sumir_em(no, dur + 0.03 * i)


## Leque deitado na altura de `de`: bordas e dois arcos, do tamanho do cone que fere.
func volume_cone(de: Vector3, frente: Vector3, alcance: float, graus: float, cor: Color, dur := 0.16) -> void:
	var f := Vector3(frente.x, 0.0, frente.z).normalized()
	for lado: float in [-0.5, 0.5]:
		traco(de, de + f.rotated(Vector3.UP, deg_to_rad(graus * lado)) * alcance, cor, dur, 0.06, 0.8)
	arco(de, f, alcance, graus, cor, dur, 0.09)
	arco(de, f, alcance * 0.62, graus, cor, dur, 0.04)


## Três garras de animal rasgando o ar de `de` até `de + r * comprimento`: empilhadas em altura e lado, para se lerem de qualquer ângulo.
func garras(de: Vector3, r: Vector3, comprimento: float, separacao: float, borda: Color, dur := 0.16) -> void:
	var fim := ate_a_parede(de, r, comprimento)
	if fim <= 0.6:
		return
	var lado := r.cross(Vector3.UP).normalized()
	var mat_nucleo := material_vivo(Color(0.97, 0.98, 1.0), 1.4, 0.95)
	var mat_borda := material_vivo(borda, 1.3, 0.85)
	for i in range(-1, 2):
		var antes := Vector3.ZERO
		for k in 11:
			var u := k / 10.0
			var p := de + r * (0.55 + (fim - 0.55) * u) + lado * (i * separacao) + Vector3.UP * (i * 0.42 + 0.55 - 1.1 * u + 0.35 * sin(PI * u))
			if k > 0:
				var grosso := 0.03 + 0.13 * sin(PI * (k - 0.5) / 10.0)
				sumir_em(fita(self, antes, p, mat_nucleo, grosso * 0.6, grosso), dur)
				sumir_em(fita(self, antes + Vector3.DOWN * grosso * 0.8, p + Vector3.DOWN * grosso * 0.8, mat_borda, grosso * 0.4, grosso * 0.6), dur + 0.05)
			antes = p


## Avança até `parar_a` m do alvo (sem alvo, `maximo` m) em `dur` s. Parede e beira de queda encurtam o passo. Devolve o que andou.
func aproximar(alvo: Node3D, maximo: float, parar_a: float, dur: float, rumo_ := Vector3.ZERO) -> float:
	if not com_dano:
		return 0.0
	var r := dir if rumo_ == Vector3.ZERO else rumo_
	var quanto := maximo
	if is_instance_valid(alvo):
		var rel := AlvosDeGolpe.centro(alvo) - peito()
		rel.y = 0.0
		quanto = clampf(rel.length() - parar_a, 0.0, maximo)
	quanto = maxf(0.0, minf(quanto, ate_a_parede(peito(), r, quanto + 0.5) - 0.5))
	var passo := 0.4
	while passo <= quanto:
		var sobre := pes() + r * passo + Vector3.UP
		if bate_parede(sobre, sobre + Vector3.DOWN * 2.6).is_empty():
			quanto = passo - 0.4
			break
		passo += 0.4
	if quanto > 0.05:
		mover(r * (quanto / dur), dur)
	else:
		firmar(dur)
	return quanto
