class_name CerebroMinePiece
extends Node
# ============================================================================
#  CÉREBRO DOS PERSONAGENS DO EAST BLUE — a IA do Mine Piece portada (17/10/2026).
#
#  PERSEGUIÇÃO e ALVO. Quem escolhe e executa as técnicas é a IA do mod (`IaDoMod`: a procedure do
#  `baseTick` → `minepiece:skill`); o plano B antigo, com skills do Skill Builder (`mpeb_*`) e números portados
#  à mão, SAIU em 27/10/2026 (AUDITORIA_FIDELIDADE_MINE_PIECE, A8). Sem IA do mod só resta o `MeleeAttackGoal`
#  vanilla (`_melee_vanilla`).
#    • decide a cada 10 tiques = `PERIODO` (0,5 s);
#    • alvo: o jogador dentro do alcance de perseguição (ficha) e da `ZONA` em volta de casa; quem bateu nele
#      (revide, como o HurtByTargetGoal) por `REVIDE_POR` s.
#
#  Facções (`LogicAttackTargetStart` do mod): "aliado" (tag group_1: Luffy, Zoro, Sanji,
#  Yosaku, Johnny, o bando do Shanks) NUNCA começa briga com o jogador, só revida; todos os
#  outros atacam o jogador (ele conta como pirata de bando próprio — decisão declarada).
#  Brigas ENTRE personagens por facção (marinha × piratas, bandos rivais) existem no mod,
#  mas ficam desligadas (`BRIGAS_ENTRE_FACCOES`) para as zonas não se esvaziarem sozinhas;
#  o revide entre eles continua. Gatilho para ligar: o dono pedir as brigas.
# ============================================================================

const AvisoVermelho := preload("res://src/historia/bosses/gorila_rei/aviso_vermelho.gd")
const PERIODO := 0.5
## Raio em volta de casa: além disto não persegue (as zonas da ilha não se misturam).
const ZONA := 28.0
## Detecção mínima (o atributo de perseguição do mod é 16).
const DETECCAO_MINIMA := 16.0
## Camuflagem Transparente: o inimigo só sente o jogador camuflado muito perto (ouve/esbarra); além disto o perde de vista.
const PERCEPCAO_DO_CAMUFLADO := 4.0
const REVIDE_POR := 20.0
const BRIGAS_ENTRE_FACCOES := false
## PERSEGUIÇÃO DO CHEFE (08/11/2026, pedido do dono: "os chefes não param de perseguir"). O chefe NUNCA desiste do jogador enquanto há uma
## missão de combate em andamento; sem missão, depois que ELE LEVOU DANO persegue até a METADE DA ILHA (em vez dos `ZONA` m de casa).
## Mobs comuns seguem como antes.
const META_ILHA_PADRAO := 120.0
## REVIDE LONGO + CURA AO DESISTIR (05/12/2026, bug dos jogadores de teste: "jogadores abusando do fato de não serem perseguidos a longas
## distâncias"). Quem LEVOU dano persegue o agressor até `ZONA_DO_REVIDE` m de casa (não só os `ZONA` m); se o agressor ainda assim escapar
## (tiro de longe, fuga), o inimigo volta e se CURA por completo — atacar de fora do alcance não rende mais dano "de graça".
## Quem só viu o jogador continua na zona de casa (as zonas da ilha não se misturam).
const ZONA_DO_REVIDE := 70.0
const VISAO_CEGA := 3.0          # m que um corpo cego ainda percebe

var _sofreu_dano := false
var corpo: PersonagemMinePiece = null
var alvo: Node3D = null
var _relogio := 0.0
var _revide: Node3D = null
var _revide_ate := -INF
var _tempo := 0.0
var _passeio := Vector3.INF
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	corpo = get_parent() as PersonagemMinePiece
	_rng.randomize()
	_relogio = _rng.randf_range(0.0, PERIODO)   # personagens da mesma zona não decidem juntos


func reiniciar() -> void:
	_sofreu_dano = false
	alvo = null
	_revide = null
	cancelar()


## Doll e Tashigi: os golpes são delas (`OficialDaMarinha`).
func _oficial() -> OficialDaMarinha:
	return corpo.get_node_or_null("Oficial") as OficialDaMarinha


## Chefes com golpes próprios (`GolpesDeChefe`).
func _golpes() -> Node:
	return corpo.get_node_or_null("GolpesDeChefe")


func cancelar() -> void:
	if corpo != null and _golpes() != null:
		_golpes().cancelar()
	if corpo != null and _oficial() != null:
		_oficial().cancelar()
	if corpo != null:
		corpo.definir_movimento_de_skill(Vector3.ZERO, false, true)
		corpo.definir_flutuar(false)
		corpo.ocultar_corpo_por_skill(false)


## Capturado ou descarregado com a ilha no meio do golpe: sem isto o disco vermelho ficava no chão para sempre.
func _exit_tree() -> void:
	if is_instance_valid(_melee_aviso):
		_melee_aviso.queue_free()
	_melee_aviso = null
	_melee_acerta_em = INF


## Levou uma lâmina: o golpe em preparação se perde (o aviso vermelho some) e a próxima tentativa espera.
func interromper() -> void:
	cancelar()
	if is_instance_valid(_melee_aviso):
		AvisosDeTecnica.apagar_depois(_melee_aviso, 0.0)
	_melee_aviso = null
	_melee_acerta_em = INF
	_melee_espera = _tempo + PersonagemMinePiece.TEMPO_INTERROMPIDO


func foi_atacado(quem: Node3D) -> void:
	if quem == null or quem == corpo:
		return
	_revide = quem
	_revide_ate = _tempo + REVIDE_POR
	_sofreu_dano = true


## Co-op: o disco do soco pausado aqui também para de encher no convidado.
var _aviso_pausado := false

func _pausar_aviso(sim: bool) -> void:
	if sim == _aviso_pausado or (sim and not is_instance_valid(_melee_aviso)):
		return
	_aviso_pausado = sim
	EspelhoDeEntidades.difundir_pausa(corpo, _melee_aviso, sim)


func _physics_process(delta: float) -> void:
	var t := Cronometro.ini()
	_physics_process_corpo(delta)
	Cronometro.fim(&"CerebroMinePiece.fisica", t)


func _physics_process_corpo(delta: float) -> void:
	if corpo == null or not corpo.vivo():
		return
	# `NoAI` do Minecraft (`data merge entity @s {NoAI:1b}`, camada Minecraft): metas e movimento
	# param; o tick do mod continua.
	if corpo.get_meta("mc_sem_ia", false):
		corpo.andar(Vector3.ZERO)
		return
	# CHEFE paralisado PAUSA (decisão com o Codex, 22/12/2026): o relógio não anda, então o golpe anunciado e o enchimento
	# vermelho param e retomam de onde estavam. Cancelar deixaria o jogador anular o golpe perigoso só clicando.
	if ReacaoDeGolpe.paralisado(corpo) and ReacaoDeGolpe.e_chefe(corpo):
		_pausar_aviso(true)
		return
	_pausar_aviso(false)
	_tempo += delta
	# Preso ou congelado (gelo, fumaça, raiz, sono...): não decide nem fere (19/12/2026).
	if PresoNoCombo.preso(corpo) or bool(corpo.get_meta("is_frozen", false)):
		interromper()
		return
	if corpo.interrompido() or ReacaoDeGolpe.paralisado(corpo):
		return
	var lento := Lentidao.fator(corpo)
	_relogio -= delta * lento
	_mover()
	_melee_resolver()
	if _relogio > 0.0:
		return
	_relogio = PERIODO
	_atualizar_alvo()
	# A IA do mod só sabe andar e atacar atrás do jogador: contra um companheiro ela pausa e o cérebro faz as duas coisas (18/12/2026).
	if corpo.ia_do_mod != null:
		corpo.ia_do_mod.set_physics_process(not _alvo_e_de_fora())
	if alvo != null:
		_decidir()


# ------------------------------------------------------------------ alvo

func _e_chefe() -> bool:
	return corpo != null and bool(corpo.ficha.get("chefe", false))


## Raio em volta de casa em que este personagem ainda persegue. INF = nunca desiste.
func zona_de_perseguicao() -> float:
	if not _e_chefe():
		return ZONA_DO_REVIDE if _sofreu_dano else ZONA
	var cena := get_tree().current_scene if is_inside_tree() else null
	var prog: Variant = cena.get("progressao") if cena != null else null
	if prog != null and prog.has_method("tem_missao_de_combate") and prog.tem_missao_de_combate():
		return INF
	if _sofreu_dano:
		return maxf(ZONA_DO_REVIDE, _meia_ilha())
	return ZONA


## Metade da ilha de casa (a maior dimensão da placa da ilha ÷ 2); sem ilha achada, `META_ILHA_PADRAO`.
func _meia_ilha() -> float:
	var cena := get_tree().current_scene if is_inside_tree() else null
	var ilhas: Variant = cena.get("_ilhas") if cena != null else null
	if ilhas == null or not ("caixas" in ilhas):
		return META_ILHA_PADRAO
	var caixas: Dictionary = ilhas.caixas
	var id := preload("res://src/historia/ilhas/ilhas.gd").ilha_em(caixas, corpo.ponto_de_origem)
	if id.is_empty():
		return META_ILHA_PADRAO
	var r: Rect2 = caixas[id]
	return maxf(r.size.x, r.size.y) * 0.5


func _atualizar_alvo() -> void:
	if not is_instance_valid(alvo):          # alvo liberado passa no teste `!= null` e quebrava a tática a cada quadro (log de 19/12)
		alvo = null
	# Visão tapada por fuligem (Susu Susu): só enxerga o que está colado.
	if int(corpo.get_meta("cego_ate", 0)) > Time.get_ticks_msec() and (alvo == null or not is_instance_valid(alvo)
			or corpo.global_position.distance_to(alvo.global_position) > VISAO_CEGA):
		alvo = null
		_revide = null
		return
	var casa := corpo.ponto_de_origem
	var zona := zona_de_perseguicao()
	if alvo != null and (not is_instance_valid(alvo) or not _vivo(alvo) or _plano(alvo.global_position, casa) > zona + 6.0 or _oculto(alvo)):
		if _sofreu_dano and is_instance_valid(alvo) and _vivo(alvo) and _plano(alvo.global_position, casa) > zona + 6.0:
			desistiu_e_curou()                        # o agressor escapou além da perseguição: volta inteiro
		alvo = null
	if _revide != null and (_tempo > _revide_ate or not is_instance_valid(_revide) or not _vivo(_revide)):
		_revide = null
	if _revide != null and _plano(_revide.global_position, casa) <= zona + 6.0:
		alvo = _revide
		return
	if _revide != null and _sofreu_dano and alvo == null:
		desistiu_e_curou()                            # quem bateu está fora do alcance desde o começo (tiro de longe)
		_revide = null
	if alvo != null:
		return
	var deteccao := maxf(DETECCAO_MINIMA, float(corpo.ficha.get("alcance_de_perseguicao", 16.0)))
	var melhor: Node3D = null
	var menor := deteccao
	for n in _candidatos():
		if not _hostil_a(n) or _oculto(n):
			continue
		var d := corpo.global_position.distance_to((n as Node3D).global_position)
		if d < menor and _plano((n as Node3D).global_position, casa) <= zona:
			menor = d
			melhor = n
	alvo = melhor


## O jogador camuflado (Suke Suke Z) fora do alcance de percepção: invisível para este corpo.
func _oculto(n: Node) -> bool:
	if is_instance_valid(n) and n.has_meta("sumido"):          # corpo desfeito em corvos (Susu C)
		return true
	if not is_instance_valid(n) or not n.has_method("esta_camuflado") or not bool(n.call("esta_camuflado")):
		return false
	return corpo.global_position.distance_to((n as Node3D).global_position) > PERCEPCAO_DO_CAMUFLADO


func _candidatos() -> Array:
	var saida: Array = []
	for j in get_tree().get_nodes_in_group("player"):
		if j is Node3D and is_instance_valid(j) and _vivo(j):
			saida.append(j)
	# Companheiros da tripulação são do lado do jogador (18/12/2026: ninguém os atacava — só o jogador e os invocados eram candidatos).
	for c in get_tree().get_nodes_in_group("pets_historia"):
		if c is Node3D and c.has_meta("membro_tripulacao") and _vivo(c):
			saida.append(c)
	# Criaturas invocadas pelo jogador são alvo de quem é hostil ao jogador; e a invocada olha todos os corpos (o `LogicAttack` do mod decide).
	for a in get_tree().get_nodes_in_group(McAliadoDoMod.GRUPO_DO_JOGADOR):
		if a != corpo and is_instance_valid(a) and _vivo(a):
			saida.append(a)
	if bool(corpo.ficha.get("invocado", false)):
		# Aliado invocado: ataca tudo que é inimigo do jogo (bonecos de duelo, bandidos do mapa, bestas, animais hostis, chefes), não só personagens do East Blue.
		for e in get_tree().get_nodes_in_group("enemy"):
			if e != corpo and e is Node3D and is_instance_valid(e) and _vivo(e) and not saida.has(e):
				saida.append(e)
	var todos := BRIGAS_ENTRE_FACCOES or bool(corpo.ficha.get("invocado", false))
	for p in get_tree().get_nodes_in_group("personagens_east_blue"):
		if p != corpo and p is PersonagemMinePiece and (p as PersonagemMinePiece).vivo() and (todos or _e_rival(p)) and not saida.has(p):
			saida.append(p)
	return saida


## Brigas entre NPCs que o dono pediu (18/12/2026): marinha × pirata, e chefes/mini-chefes de facções diferentes. `BRIGAS_ENTRE_FACCOES` (todos contra
## todos) segue desligada; o dano entre NPCs não mata (`PersonagemMinePiece.PISO_DE_BRIGA`).
static func rivais(a: Dictionary, b: Dictionary) -> bool:
	var fa := str(a.get("faccao", "nenhuma"))
	var fb := str(b.get("faccao", "nenhuma"))
	if fa == fb or fa == "aliado" or fb == "aliado" or bool(a.get("invocado", false)) or bool(b.get("invocado", false)):
		return false
	if (fa == "marinha" and (fb.begins_with("pirata:") or fb.begins_with("raid:"))) or (fb == "marinha" and (fa.begins_with("pirata:") or fa.begins_with("raid:"))):
		return true
	return (bool(a.get("chefe", false)) or bool(a.get("mini_chefe", false))) and (bool(b.get("chefe", false)) or bool(b.get("mini_chefe", false)))


func _e_rival(n: Variant) -> bool:
	return is_instance_valid(n) and n is PersonagemMinePiece and rivais(corpo.ficha, (n as PersonagemMinePiece).ficha)


## O alvo é alguém que a IA do mod não sabe atacar (ela só mira o jogador): companheiro ou NPC rival.
func _alvo_e_de_fora() -> bool:
	return alvo != null and is_instance_valid(alvo) and (alvo.has_meta("membro_tripulacao") or _e_rival(alvo))


## A regra de facção do mod (sem o revide, que vale sempre).
func _hostil_a(n: Node) -> bool:
	var minha := str(corpo.ficha.get("faccao", "nenhuma"))
	if _e_rival(n):
		return true
	if minha == "mod":
		# Fichas importadas direto do mod: quem pode atacar quem é a conta DELE (tags, dono, bando), não a nossa.
		if bool(corpo.ficha.get("invocado", false)) and n.is_in_group("enemy") and not n.is_in_group(McAliadoDoMod.GRUPO_DO_JOGADOR):
			return true            # inimigo do jogo: o aliado do jogador o ataca sem passar pela conta de bando do mod
		var eu := McEntidade.de(corpo)
		return Mc.proc(&"LogicAttackProcedure").execute(eu.level(), eu, McEntidade.de(n)) == true
	# O jogador da MARINHA (honra > recompensa, `Reputacao`, 04/12/2026) é "marinha": marinheiros não o atacam, piratas sim. Pirata e civil: como antes.
	var do_jogador := "marinha" if Reputacao.lado_do_jogador == Reputacao.MARINHA else "pirata:jogador"
	var dele := do_jogador if n.is_in_group("player") or n.is_in_group(McAliadoDoMod.GRUPO_DO_JOGADOR) or n.has_meta("membro_tripulacao") else str((n as PersonagemMinePiece).ficha.get("faccao", "nenhuma")) if n is PersonagemMinePiece else "nenhuma"
	if minha == "aliado":
		return false
	if n is PersonagemMinePiece and (n as PersonagemMinePiece).id_personagem == corpo.id_personagem:
		return false
	if dele == "aliado":
		dele = "pirata:aliados"       # os aliados são piratas (chapéu de palha, ruivo)
	if minha.begins_with("raid:"):
		return n.is_in_group("player") or not dele.begins_with("raid:")
	if minha == "marinha":
		return dele.begins_with("pirata:") or dele.begins_with("raid:")
	if minha.begins_with("pirata:"):
		return dele != minha and dele != "nenhuma"
	return true                       # "nenhuma": bandidos atacam todos


static func _vivo(n: Node) -> bool:
	if n.has_method("vivo"):
		return bool(n.call("vivo"))
	return not ("health" in n) or float(n.get("health")) > 0.0


static func _plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


# ------------------------------------------------------------------ decisão

## Decisão do dono (24/10/2026): TODA habilidade de inimigo vem do mod, fiel a ele. Com a IA do mod ligada e
## achada para este personagem, ela escolhe e executa as técnicas (`minepiece:skill`); este cérebro só persegue.
## Sem IA do mod (ficha sem procedure) ou com a chave desligada, só o `MeleeAttackGoal` vanilla (A8, 27/10/2026).
func _ia_do_mod_dirige() -> bool:
	return IaDoMod.ligada and corpo.ia_do_mod != null and corpo.ia_do_mod.tem_ia()


func _decidir() -> void:
	var oficial := _oficial()
	if oficial != null:
		if corpo.ia_do_mod != null:
			corpo.ia_do_mod.set_physics_process(false)      # só os golpes novos
		oficial.decidir(alvo)
		return
	var golpes := _golpes()
	if golpes != null:
		if corpo.ia_do_mod != null:
			corpo.ia_do_mod.set_physics_process(false)
		# nunca por cima de um soco já anunciado; sem golpe pronto, segue o combo básico
		if not golpes.ocupado() and (_melee_acerta_em < INF or not golpes.decidir(alvo)):
			_melee_vanilla()
		return
	if _ia_do_mod_dirige() and not _alvo_e_de_fora():
		return
	_melee_vanilla()


# ------------------------------------------------------------------ andar

func _mover() -> void:
	if not is_instance_valid(alvo):          # o alvo pode sumir entre duas atualizações: os `dirige(alvo)` abaixo são tipados
		alvo = null
	var dono: Variant = corpo.get_meta("dono_no") if corpo.has_meta("dono_no") else null      # (get_meta com padrão null ainda loga erro por quadro)
	if is_instance_valid(dono) and dono is Node3D:          # `is` num nó já liberado é erro de script: validar antes (05/12/2026)
		corpo.ponto_de_origem = (dono as Node3D).global_position       # a criatura invocada tem o dono como "casa": segue e defende
	var casa := corpo.ponto_de_origem
	if _oficial() != null and _oficial().ocupado():
		return                    # no meio de um golpe quem move é ele
	if _golpes() != null and _golpes().ocupado():
		return
	if Formacao.dirige(corpo, alvo):
		return                    # bando em formação: a frente abre caminho, os atiradores em fileira (19/12/2026)
	var atirador := corpo.get_node_or_null("AtiradorDeMosquete") as AtiradorDeMosquete
	if atirador != null and atirador.dirige(alvo):
		return                    # bandido atirador: mantém distância e mira (o tiro é do `AtiradorDeMosquete`)
	var tatica := corpo.get_node_or_null("TaticaDeMissao") as TaticaDeMissao
	if tatica != null and tatica.dirige(alvo):
		return                    # em missão: a tática de posicionamento (atirador no alto, espadachim cercando) anda por ele
	if alvo != null and is_instance_valid(alvo):
		var d := _plano(corpo.global_position, alvo.global_position)
		# nunca parar além do próprio alcance (18/12/2026: parava a 1,78 m e só golpeava até 1,66 m)
		var perto := minf(1.6 * clampf(float(corpo.ficha.get("altura", 1.8)) / 1.8, 0.8, 2.0), alcance_de_golpe() * 0.9)
		if d > perto:
			var dir := alvo.global_position - corpo.global_position
			dir.y = 0.0
			corpo.andar(dir.normalized() * corpo.velocidade_de_andar())
		else:
			corpo.andar(Vector3.ZERO)
		corpo.encarar(alvo.global_position)
		return
	corpo.soltar_olhar()
	var longe := _plano(corpo.global_position, casa)
	var aliado := str(corpo.ficha.get("faccao", "")) == "aliado" or corpo.has_meta("dono_no")
	if longe > (8.0 if aliado else 2.0):
		var dir := casa - corpo.global_position
		dir.y = 0.0
		corpo.andar(dir.normalized() * corpo.velocidade_de_andar() * 0.8)
		_passeio = Vector3.INF
		return
	# Em casa: os aliados passeiam um pouco (RandomStrollGoal); os outros esperam virados.
	if aliado:
		if not _passeio.is_finite() and _rng.randf() < 0.004:
			var a := _rng.randf() * TAU
			_passeio = casa + Vector3(cos(a), 0, sin(a)) * _rng.randf_range(2.0, 6.0)
		if _passeio.is_finite():
			var dir := _passeio - corpo.global_position
			dir.y = 0.0
			if dir.length() < 0.5:
				_passeio = Vector3.INF
				corpo.andar(Vector3.ZERO)
			else:
				corpo.andar(dir.normalized() * corpo.velocidade_de_andar() * 0.4)
			return
	corpo.andar(Vector3.ZERO)
	if longe <= 2.0 and alvo == null and _revide == null:
		_sofreu_dano = false          # chegou em casa SEM ninguém a revidar: a perseguição alargada acabou (antes zerava no próprio quadro do
		                              # golpe, com o inimigo ainda em casa — e a perseguição longa nunca valia, 05/12/2026)
	if longe <= 2.0 and not _passeio.is_finite():
		corpo.rotation.y = lerp_angle(corpo.rotation.y, corpo.yaw_de_origem, 0.05)


## Desistiu do agressor que escapou: vida cheia (evitar o "kite" de longe). Contada em `curas_ao_desistir` (testes).
var curas_ao_desistir := 0


func desistiu_e_curou() -> void:
	if corpo == null or not corpo.vivo():
		return
	corpo.health = corpo.max_health
	curas_ao_desistir += 1


## `MeleeAttackGoal` do Minecraft para quem, no mod, não tem procedure no `baseTick`: alcance = (2 × largura)² + largura
## do alvo (em blocos², no jogo em metros), uma tentativa por segundo, dano = o atributo de ataque da ficha.
var _melee_espera := 0.0
## Preparação do golpe (12/12/2026, "modo chefe"): o `MeleeAttackGoal` não acerta mais na hora — marca um disco vermelho de `alcance` em volta do corpo
## (parado onde começou), espera o aviso da tabela (`AvisosDeTecnica.segundos_de_aviso`, carga `MELEE_CARGA` s) e só então acerta quem AINDA está
## dentro do disco. O disco é o mesmo teste do dano (`AvisoVermelho.dentro_disco`). Contra quem não é jogador (aliado × inimigo) segue instantâneo.
## 23/12/2026, pedido do dono: "ataques rápidos como socos chutes não irão mais precisar de avisos". O disco vermelho saiu do soco/chute; fica o preparo
## curto do gesto (`PREPARO_RAPIDO`), e continua só acertando quem AINDA está ao alcance. Golpes fortes e em área (`GolpesDeChefe`) seguem com aviso.
const PREPARO_RAPIDO := 0.35
var _melee_aviso: Node = null
var _melee_acerta_em := INF
var _melee_centro := Vector3.ZERO
var _melee_raio := 0.0
var _melee_dano := 0.0
var _melee_dura := 0.1
## Combo do LUTADOR (17/12/2026): direita, esquerda, chute. Cada golpe tem o aviso dele; os dois primeiros são mais fracos e emendam rápido.
const COMBO := [{"clipe": "punch_right", "dano": 0.6, "pausa": 0.25}, {"clipe": "punch_left", "dano": 0.6, "pausa": 0.25},
	{"clipe": "kick_right", "dano": 1.0, "pausa": 1.2}]
const ANTECEDENCIA_DO_CLIPE := 0.2          # o clipe começa este tanto antes do contato
var _combo := 0
var _clipe_do_golpe := ""


## Muitas fichas têm `dano_corpo` 1 porque o dano de verdade vinha das técnicas do mod, que saíram (19/12/2026). Piso em unidades da ficha
## (× `ESCALA_DA_VIDA` = 5): comum 9, capitão 18, chefe 30 dos 100 de vida — as faixas aprovadas em 18/12.
const PISO_COMUM := 1.8
const PISO_CAPITAO := 3.6
const PISO_CHEFE := 6.0

func piso_de_dano() -> float:
	if _e_chefe():
		return PISO_CHEFE
	return PISO_CAPITAO if bool(corpo.ficha.get("mini_chefe", false)) else PISO_COMUM


## Teto da mesma faixa (22/12/2026): 15 fichas do mod têm `dano_corpo` 4–20, ou seja 20–100 dos 100 de vida num golpe só (Arlong: combo de 110).
## Comum 12, capitão 22, chefe 35. O aumento por nível vem depois, em `StatusDoJogador.fator_de_inimigo`.
const TETO_COMUM := 2.4
const TETO_CAPITAO := 4.4
const TETO_CHEFE := 7.0

func teto_de_dano() -> float:
	if _e_chefe():
		return TETO_CHEFE
	return TETO_CAPITAO if bool(corpo.ficha.get("mini_chefe", false)) else TETO_COMUM


func alcance_de_golpe() -> float:
	var largura := float(corpo.ficha.get("largura", 0.6))
	return sqrt(pow(largura * 2.0, 2.0) + 0.6) * MundoMinePiece.METROS_POR_BLOCO + 0.4


func _melee_vanilla() -> void:
	if _melee_acerta_em < INF:
		return                                            # golpe em preparação (resolvido por quadro em `_melee_resolver`)
	var alcance := alcance_de_golpe()
	if corpo.global_position.distance_to(alvo.global_position) > alcance or _tempo < _melee_espera:
		return
	_melee_espera = _tempo + 1.0
	var dano := float(corpo.ficha.get("dano_corpo", 1.0))
	if alvo.is_in_group("player"):
		dano = clampf(dano, piso_de_dano(), teto_de_dano())
	var sequencia: Array = COMBO
	if corpo.lutador:
		if _tempo > _melee_espera + 2.0:
			_combo = 0
		var passo: Dictionary = sequencia[_combo % sequencia.size()]
		_combo = (_combo + 1) % sequencia.size()
		dano *= float(passo.dano)
		_melee_espera = _tempo + float(passo.pausa)
		_clipe_do_golpe = String(passo.clipe)
	if not alvo.is_in_group("player"):
		_tocar_golpe()
		_melee_acertar(dano)
		return
	_melee_dura = PREPARO_RAPIDO
	_melee_acerta_em = _tempo + _melee_dura
	if corpo.lutador:
		_melee_espera = _melee_acerta_em + float(sequencia[(_combo + sequencia.size() - 1) % sequencia.size()].pausa)    # a pausa conta do contato
	_melee_centro = corpo.global_position
	_melee_raio = alcance
	_melee_dano = dano


## A cada quadro: enche o disco e, no fim do aviso, acerta só quem está dentro dele.
func _melee_resolver() -> void:
	if _melee_acerta_em == INF:
		return
	var falta := _melee_acerta_em - _tempo
	if is_instance_valid(_melee_aviso):
		_melee_aviso.call("preencher", clampf(1.0 - falta / _melee_dura, 0.0, 1.0))
	if falta <= ANTECEDENCIA_DO_CLIPE and corpo.vivo():
		_tocar_golpe()
	if falta > 0.0 and corpo.vivo():
		return
	var dentro := alvo != null and is_instance_valid(alvo) and corpo.vivo() \
		and AvisoVermelho.dentro_disco(alvo.global_position, _melee_centro, _melee_raio)
	if is_instance_valid(_melee_aviso):
		if dentro:
			_melee_aviso.call("estourar")
		AvisosDeTecnica.apagar_depois(_melee_aviso, 0.3 if dentro else 0.0)
	_melee_aviso = null
	_melee_acerta_em = INF
	if dentro:
		_melee_acertar(_melee_dano)


func _tocar_golpe() -> void:
	if _clipe_do_golpe.is_empty():
		return
	corpo.tocar_clipe(_clipe_do_golpe, 0.45)
	_clipe_do_golpe = ""


## Piso do golpe num companheiro: várias fichas têm `dano_corpo` 1 (o dano de verdade vinha das técnicas, que só miram o jogador).
const DANO_MINIMO_EM_COMPANHEIRO := 8.0
const DANO_MINIMO_DE_BRIGA := 4.0

func _melee_acertar(dano: float) -> void:
	if alvo.has_meta("membro_tripulacao"):
		# Direto: o `hurt` do mod deixaria o companheiro invulnerável para sempre (ninguém desconta o tempo dele).
		var nivel := preload("res://src/ui/barras_de_criaturas.gd").nivel_de(corpo)
		alvo.call("take_damage", maxf(dano * StatusDoJogador.ESCALA_DA_VIDA, DANO_MINIMO_EM_COMPANHEIRO) * StatusDoJogador.fator_de_inimigo(nivel), corpo.global_position)
		return
	if _e_rival(alvo):
		# Direto e assinado: sem a assinatura o ferido revidaria "o mais perto", e o `hurt` do mod o deixaria invulnerável (IA pausada não desconta).
		alvo.set_meta("autor_do_dano", corpo.get_instance_id())
		alvo.call("take_damage", maxf(dano, DANO_MINIMO_DE_BRIGA), corpo.global_position)
		if is_instance_valid(alvo):
			alvo.remove_meta("autor_do_dano")
		return
	var eu := McEntidade.de(corpo)
	corpo.set_meta(JogadorDoMod.META_NA_FAIXA, true)
	McEntidade.de(alvo).hurt(McFonteDeDano.de(&"minecraft:mob_attack", eu), dano)
	corpo.remove_meta(JogadorDoMod.META_NA_FAIXA)
	# `Mob.doHurtTarget`: além do 0,4 do `hurt`, o ATTACK_KNOCKBACK do mob × 0,5 na direção em que ele olha.
	var extra := eu.getAttributeValue(Mc.atributo(&"minecraft:generic.attack_knockback")) * 0.5
	if extra > 0.0:
		var yaw := corpo.rotation.y
		McEntidade.de(alvo).knockback(extra, sin(yaw), cos(yaw))      # (sin yRot, −cos yRot) do Java, com yRot = 180° − rotação
