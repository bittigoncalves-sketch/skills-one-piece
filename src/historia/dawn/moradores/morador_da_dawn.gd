class_name MoradorDaDawn
extends CharacterBody3D
# ============================================================================
#  MORADOR DA DAWN (04/12/2026, pedido do dono: "npcs na terceira ilha, passeiam pelo mapa, podem interagir com o jogador e ser capturados").
#  Um civil da Vila Foosha no MESMO corpo em caixas do jogador e dos NPCs da vila (`PlayerRig` + `VisualDeMorador.vestir`), com aparência
#  sorteada pela semente (corpo, tom, cabelo, cor do cabelo, roupa) — 25 rostos diferentes sem arte nova.
#    • PASSEIA: anda até um ponto da vila (`MoradoresDaDawn.PONTOS`), espera 3–9 s, escolhe outro. Parado se conversa.
#    • CONVERSA (E): fala pela caixa de fala da HUD, no enquadramento das conversas (`ConversaComNpc`, grupo "npc").
#    • ROUBO (E durante a conversa): ouro na hora, a recompensa sobe (`Reputacao`), o morador foge. Uma vez a cada `ROUBO_DE_NOVO` s.
#    • DANO: foge de quem bateu; morto pelo jogador → crime "matar_morador". Capturado pela pokébola → crime "capturar_morador" e entra
#      na tripulação (o recruta usa o modelo da biblioteca `modelo_recrutavel`: o corpo do civil não está no catálogo — limitação declarada).
#  O que é crime e quanto vale mora em `Reputacao`; aqui só há o EVENTO (sinais).
# ============================================================================

signal morreu(morador: MoradorDaDawn, pelo_jogador: bool)
signal capturado(morador: MoradorDaDawn)

const VIDA := 40.0
const VELOCIDADE := 1.6
const VELOCIDADE_FUGA := 4.6
const FUGA_DURA := 6.0
const ROUBO_DE_NOVO := 180.0
const ESPERA := Vector2(3.0, 9.0)
const GRAVIDADE := 18.0
const ALTURA := NpcDaIlha.ALTURA
const ALCANCE_DO_JOGADOR := 8.0      # golpe de até 8 m de distância do jogador = do jogador (a IA do mod não ataca civis)

const CORPOS := ["masculino", "feminino"]
const TONS := ["claro", "medio", "moreno", "escuro"]
const CABELOS := {
	"masculino": ["curto", "careca", "espetado", "cabelo_spiky_curto", "cabelo_crespo_curto", "cabelo_curto_volumoso", "cabelo_undercut_topete", "moicano"],
	"feminino": ["cabelo_rabo_cavalo_laco", "cabelo_menta_rabo_baixo", "longo", "cabelo_pixie", "cabelo_tranca_lateral", "cabelo_bob_chanel_franja",
		"cabelo_cacheado_lenco", "cabelo_duas_trancas_curtas"],
}
const CORES_CABELO := ["preto", "castanho", "loiro", "ruivo", "branco"]
const ROUPAS := [Color(0.72, 0.32, 0.28), Color(0.3, 0.48, 0.66), Color(0.4, 0.58, 0.36), Color(0.82, 0.7, 0.46), Color(0.56, 0.42, 0.62),
	Color(0.9, 0.86, 0.78), Color(0.35, 0.33, 0.38), Color(0.86, 0.56, 0.3)]
const CALCAS := [Color(0.22, 0.18, 0.14), Color(0.16, 0.2, 0.3), Color(0.32, 0.28, 0.22), Color(0.12, 0.12, 0.14)]
const NOMES := {
	"masculino": ["Taro", "Genzo", "Kumo", "Heiji", "Daisuke", "Sanpei", "Goro", "Ippei", "Juzo", "Kenta", "Mokichi", "Riku", "Tobei"],
	"feminino": ["Aiko", "Chiyo", "Fumi", "Hana", "Kayo", "Midori", "Natsu", "Oyuki", "Sachi", "Tama", "Ume", "Yoshi"],
}
const OFICIOS := ["Moradora", "Lavrador", "Pescador", "Carpinteiro", "Lavadeira", "Pastor", "Padeiro", "Tecelã", "Lenhador", "Aprendiz"]
## Modelo da BIBLIOTECA que o recruta usa na tripulação (o mais parecido pelo corpo).
const MODELO_RECRUTAVEL := {"masculino": ["npc_comida", "npc_pescador", "npc_domador", "npc_corrida", "npc_ferreiro"],
	"feminino": ["npc_vendedor_frutas", "npc_makino"]}
const FALAS := [
	"Bom dia! O moinho está girando bem hoje.", "Dizem que o Monte Colubo esconde bandidos… cuidado por lá.",
	"A Makino serve o melhor suco do East Blue.", "O prefeito Woop Slap reclama de piratas o dia inteiro.",
	"Vi um javali do tamanho de um barco ontem!", "O mercado abre cedo. Os peixes do cais acabam rápido.",
	"Ouvi falar de cartazes de procurado espalhados pela vila…", "Edge Town fica atrás do muro. Gente rica não desce aqui.",
	"Os marinheiros passam pelo cais de vez em quando.", "Hoje o vento está bom para velejar.",
]
const FALAS_DO_PIRATA := ["E-eu não tenho nada de valor! Por favor…", "Um pirata! Fique longe da minha família!",
	"Vou avisar a Marinha sobre você…"]
const FALAS_DA_MARINHA := ["Obrigado por proteger a vila, senhor da Marinha!", "Com a Marinha por perto eu durmo tranquilo."]

var semente := 0
var biblioteca: BibliotecaDeModelos
var dono: MoradoresDaDawn
var health := VIDA
var max_health := VIDA
var nome_curto := ""
var oficio := ""
var corpo := "masculino"
var _visual := {}                  # corpo/tom/aparência/roupa sorteados: o recruta capturado mantém o mesmo rosto (`visual_de_recruta`)
var _rig: PlayerRig
var _corpo: Node3D
var _colisor: CollisionShape3D
var _destino := Vector3.INF
var _espera := 0.0
var _fuga := 0.0
var _fugir_de := Vector3.ZERO
var _conversando := false
var _olhar := Vector3.INF
var roubado_em := -INF
var _tempo := 0.0
var _rng := RandomNumberGenerator.new()
var _empurrao := Vector3.ZERO
var _travado := 0.0
var _ultima_pos := Vector3.ZERO
var _assentado := false            # o relevo da ilha nasce em seções DEPOIS do morador: na 1ª ativação ele desce/sobe até o chão real
var tipo := "morador_dawn"          # `ConversaComNpc`/`CenasDeMissao` leem `tipo` dos NPCs


func _ready() -> void:
	_rng.seed = semente
	add_to_group("npc")
	add_to_group("moradores")
	add_to_group(AlvosDeGolpe.GRUPO)
	collision_layer = 1
	collision_mask = 1
	corpo = CORPOS[_rng.randi() % CORPOS.size()]
	var nomes: Array = NOMES[corpo]
	nome_curto = str(nomes[_rng.randi() % nomes.size()])
	oficio = str(OFICIOS[_rng.randi() % OFICIOS.size()])
	var modelos: Array = MODELO_RECRUTAVEL[corpo]
	set_meta("modelo_recrutavel", str(modelos[_rng.randi() % modelos.size()]))
	_colisor = CollisionShape3D.new()
	var forma := CapsuleShape3D.new()
	forma.radius = NpcDaIlha.RAIO
	forma.height = ALTURA
	_colisor.shape = forma
	_colisor.position = Vector3.UP * ALTURA * 0.5
	add_child(_colisor)
	var k := EscalaDoJogador.escala()
	_corpo = Node3D.new()
	_corpo.name = "Corpo"
	_corpo.position = Vector3.UP * NpcDaIlha.CENTRO_DO_CORPO * k
	_corpo.scale = Vector3.ONE * k
	add_child(_corpo)
	var cabelos: Array = CABELOS[corpo]
	_visual = {"corpo": corpo, "tom": str(TONS[_rng.randi() % TONS.size()]),
		"aparencia": {"cabelo": str(cabelos[_rng.randi() % cabelos.size()]), "cor_cabelo": str(CORES_CABELO[_rng.randi() % CORES_CABELO.size()])},
		"capa": (ROUPAS[_rng.randi() % ROUPAS.size()] as Color).to_html(false), "calca": (CALCAS[_rng.randi() % CALCAS.size()] as Color).to_html(false)}
	_rig = vestir_corpo(_corpo, _visual)
	_rig.dessincronizar()
	HurtboxDeCombate.instalar(self, Vector3(0.7, ALTURA, 0.7))
	HurtboxDeCombate.redimensionar(self, Vector3(0.7, ALTURA, 0.7), ALTURA * 0.5)
	var rotulo := Label3D.new()
	rotulo.name = "Nome"
	rotulo.text = nome()
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.font_size = 32
	rotulo.pixel_size = 0.0035
	rotulo.outline_size = 8
	rotulo.position = Vector3.UP * (ALTURA + 0.3)
	rotulo.visibility_range_end = 25.0
	add_child(rotulo)
	_espera = _rng.randf_range(0.0, ESPERA.y)
	_ultima_pos = global_position


## Monta o corpo em caixas de um civil em `corpo_no` (nó "Corpo" já posicionado) a partir de `visual` (o de `visual_de_recruta`). Usado aqui e
## pelo tripulante a bordo/em terra (`TripulanteHumano`), para o capturado continuar com o mesmo rosto e roupa.
static func vestir_corpo(corpo_no: Node3D, visual: Dictionary) -> PlayerRig:
	corpo_no.set_meta("corpo_historia", str(visual.get("corpo", "masculino")))
	corpo_no.set_meta("tom_de_pele", str(visual.get("tom", "claro")))
	var A := load("res://src/player/aparencia_historia.gd")
	corpo_no.set_meta("aparencia_historia", A.normalizar_com_exclusivas(visual.get("aparencia", {})))
	var rig := PlayerRig.new()
	rig.name = "Rig"
	corpo_no.add_child(rig)
	rig.montar_em(corpo_no)
	rig.montar("base")
	var cores := {"capa": Color(str(visual.get("capa", "b05a48"))), "calca": Color(str(visual.get("calca", "2a2420")))}
	if visual.has("barriga"):
		cores["barriga"] = Color(str(visual["barriga"]))
	VisualDeMorador.vestir(rig.modelo(), cores, visual.get("aparencia", {}))
	return rig


## O visual sorteado (JSON-seguro: cores em hex), gravado com o recruta.
func visual_de_recruta() -> Dictionary:
	return _visual.duplicate(true)


func nome() -> String:
	return "%s · %s" % [nome_curto, oficio]


func nome_de_exibicao() -> String:
	return nome_curto


func vivo() -> bool:
	return health > 0.0 and not is_queued_for_deletion()


func altura_da_cabeca() -> float:
	return ALTURA


func pode_ser_roubado() -> bool:
	return vivo() and _tempo - roubado_em >= ROUBO_DE_NOVO


# ------------------------------------------------------------------ conversa
## Linhas para a caixa de fala, conforme o lado do jogador (o civil teme o pirata e agradece à Marinha).
func dialogo(lado: String) -> Array[Dictionary]:
	var lista: Array = FALAS
	if lado == Reputacao.PIRATA and _rng.randf() < 0.7:
		lista = FALAS_DO_PIRATA
	elif lado == Reputacao.MARINHA and _rng.randf() < 0.5:
		lista = FALAS_DA_MARINHA
	var linhas: Array[Dictionary] = [{"falante": nome_curto, "texto": str(lista[_rng.randi() % lista.size()])}]
	return linhas


func comecar_conversa(jogador: Node3D) -> void:
	_conversando = true
	_olhar = jogador.global_position if jogador != null else Vector3.INF


func terminar_conversa() -> void:
	_conversando = false
	_olhar = Vector3.INF


func conversando() -> bool:
	return _conversando


## Foi roubado: marca a hora e foge do jogador.
func sofrer_roubo(de: Vector3) -> void:
	roubado_em = _tempo
	terminar_conversa()
	fugir(de)


func fugir(de: Vector3) -> void:
	_fuga = FUGA_DURA
	_fugir_de = de
	_destino = Vector3.INF


func fugindo() -> bool:
	return _fuga > 0.0


# ------------------------------------------------------------------ dano
func take_damage(amount: float, from_pos: Vector3 = Vector3.ZERO, knockback: Vector3 = Vector3.ZERO, _hitstun: float = 0.0) -> void:
	if amount <= 0.0 or not vivo():
		return
	health = maxf(health - amount, 0.0)
	ReacaoDeGolpe.ao_ferir(self, _rig.modelo() if _rig != null else null, from_pos, knockback, _hitstun, false)
	_empurrao += knockback * 0.6
	terminar_conversa()
	if health <= 0.0:
		_morrer(from_pos)
		return
	fugir(from_pos if from_pos != Vector3.ZERO else global_position - global_basis.z)


func _morrer(from_pos: Vector3) -> void:
	collision_layer = 0
	remove_from_group("npc")
	remove_from_group(AlvosDeGolpe.GRUPO)
	if bool(get_meta("capturado", false)):
		capturado.emit(self)
	else:
		morreu.emit(self, _do_jogador(from_pos))
		ReacaoDeGolpe.limpar(self)
		VidaDoNpc.queda(self, _rig.modelo() if _rig != null else null, from_pos)
	queue_free()


## O golpe veio do jogador? (meta `dano_do_jogador` ou jogador a até `ALCANCE_DO_JOGADOR` do ponto do golpe — projéteis e fruta contam.)
func _do_jogador(from_pos: Vector3) -> bool:
	if bool(get_meta("dano_do_jogador", false)):
		return true
	var j := dono.jogador() if dono != null else null
	if j == null:
		return true
	var ref := from_pos if from_pos != Vector3.ZERO else global_position
	return j.global_position.distance_to(ref) <= ALCANCE_DO_JOGADOR or j.global_position.distance_to(global_position) <= ALCANCE_DO_JOGADOR * 3.0


# ------------------------------------------------------------------ passeio
func _physics_process(delta: float) -> void:
	_tempo += delta
	if not vivo():
		return
	var ativo := dono == null or dono.ativo_para(self)
	if not ativo:
		return                         # longe do jogador / fora da ilha: parado (economia)
	if not _assentado and dono != null:
		_assentado = true
		var chao := dono.ponto(Vector2(global_position.x - dono.centro.x, global_position.z - dono.centro.y))
		global_position = chao + Vector3.UP * 0.05
		velocity = Vector3.ZERO
	var vel := Vector3.ZERO
	if _fuga > 0.0:
		_fuga -= delta
		var dir := global_position - _fugir_de
		dir.y = 0.0
		vel = (dir.normalized() if dir.length() > 0.01 else -global_basis.z) * VELOCIDADE_FUGA
	elif _conversando:
		if _olhar != Vector3.INF:
			_virar_para(_olhar, delta * 8.0)
	elif _espera > 0.0:
		_espera -= delta
	else:
		if _destino == Vector3.INF:
			_destino = dono.proximo_destino(self, _rng) if dono != null else global_position
		var falta := _destino - global_position
		falta.y = 0.0
		if falta.length() < 0.8:
			_destino = Vector3.INF
			_espera = _rng.randf_range(ESPERA.x, ESPERA.y)
		else:
			vel = falta.normalized() * VELOCIDADE
	if vel.length() > 0.01:
		_virar_para(global_position + vel, delta * 6.0)
	velocity.x = vel.x + _empurrao.x
	velocity.z = vel.z + _empurrao.z
	_empurrao = _empurrao.move_toward(Vector3.ZERO, delta * 12.0)
	velocity.y = 0.0 if is_on_floor() else velocity.y - GRAVIDADE * delta
	EscaladaDeMob.ajudar(self, delta)
	move_and_slide()
	if global_position.y < -20.0 and dono != null:
		global_position = dono.ponto_seguro(_rng)       # caiu do mapa (relevo ainda nascendo): volta para a vila
		velocity = Vector3.ZERO
	# Preso numa parede/cerca: desiste do destino.
	if vel.length() > 0.01:
		var andou := Vector2(global_position.x - _ultima_pos.x, global_position.z - _ultima_pos.z).length()
		_travado = _travado + delta if andou < vel.length() * delta * 0.25 else 0.0
		if _travado > 1.5:
			_travado = 0.0
			_destino = Vector3.INF
			_espera = 0.5
	_ultima_pos = global_position
	var animador := _rig.procedural() if _rig != null else null
	if animador != null and (dono == null or dono.animar(self)):
		animador.update(Vector3(vel.x, 0.0, vel.z), true, false, delta, 0.0)


func _virar_para(ponto: Vector3, passo: float) -> void:
	var d := ponto - global_position
	d.y = 0.0
	if d.length() < 0.05:
		return
	var alvo := atan2(-d.x, -d.z)
	rotation.y = lerp_angle(rotation.y, alvo, clampf(passo, 0.0, 1.0))
