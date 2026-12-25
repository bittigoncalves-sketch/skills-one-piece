class_name JogadorDoMod
extends Node
## O JOGADOR visto pelo mod (filho do `Player`): liga as CONQUISTAS do Mine Piece ao jogo.
##   • o estado das conquistas é o `conquistas_mod` da progressão (salvo junto, mesma referência);
##   • as conquistas por `tick` (raízes) são concedidas ao ligar;
##   • a RECOMPENSA do jogo (`recompensa_total`) vira o `PlayerBounty` do mod e, quando muda, roda o `UpdateBountyProcedure`
##     do mod — é ele quem concede as GRADES (30 mil, 100 mil … 3 milhões), e as grades concedem as habilidades.
## `PlayerLevel` é posto no valor que o próprio `UpdateBounty` vai calcular (cópia da conta, abaixo) para a procedure NÃO
## achar que o nível mudou e rodar `WhenRespawn` (cura e reescreve os atributos que o jogo já controla).
## Mensagens "ganhou/perdeu recompensa" do mod saem pelo HUD (`displayClientMessage`).

const INTERVALO := 0.25

var prog: ProgressaoDoPersonagem
var _ent: McEntidade
var _v
var _acumulado := 0.0
var _primeira := true


## Põe (ou religa) o nó no jogador com a progressão `p`.
static func ligar(jogador: Node, p: ProgressaoDoPersonagem) -> JogadorDoMod:
	var n := jogador.get_node_or_null("JogadorDoMod") as JogadorDoMod
	if n == null:
		n = JogadorDoMod.new()
		n.name = "JogadorDoMod"
		jogador.add_child(n)
	n.religar(p)
	return n


## Inventário → camada Minecraft: o que está na hotbar selecionada, na mão secundária e nos slots de armadura passa a ser o equipamento (`setItemSlot`)
## que as procedures do mod leem (`getMainHandItem`, armadura…). Só EMPURRA mudanças: slot vazio que nós nunca preenchemos não apaga o que o mod pôs
## (ex.: o conjunto da Uta Uta). 10/11/2026.
const ESPACOS_DO_INVENTARIO := [[&"MAINHAND", -1], [&"OFFHAND", InventarioMinecraft.MAO_SECUNDARIA], [&"HEAD", InventarioMinecraft.ARMADURA_INI],
	[&"CHEST", InventarioMinecraft.ARMADURA_INI + 1], [&"LEGS", InventarioMinecraft.ARMADURA_INI + 2], [&"FEET", InventarioMinecraft.ARMADURA_INI + 3]]
var _empurrado := {}


func sincronizar_equipamento() -> void:
	if prog == null:
		return
	get_parent().set_meta("armadura_veste", prog.pontos_de_armadura())      # trocar uma peça na mochila muda a defesa na hora
	if _ent == null or not _ent.valida():
		return
	var inv := prog.inventario
	for par in ESPACOS_DO_INVENTARIO:
		var espaco: StringName = par[0]
		var i: int = InventarioMinecraft.HOTBAR_INI + inv.selecionado if int(par[1]) < 0 else int(par[1])
		var p: McItem.Pilha = inv.pilha(i)
		var id := InventarioMinecraft.id_de(p)
		if id == str(_empurrado.get(espaco, "")):
			continue
		if id != "" or str(_empurrado.get(espaco, "")) != "":
			_ent.setItemSlot(espaco, p.copy() if id != "" else McItem.pilha(null, 0))
		_empurrado[espaco] = id


func religar(p: ProgressaoDoPersonagem) -> void:
	if prog != null and prog.inventario.mudou.is_connected(sincronizar_equipamento):
		prog.inventario.mudou.disconnect(sincronizar_equipamento)
	if prog != null and prog.vestes_mudaram.is_connected(_ao_mudar_vestes):
		prog.vestes_mudaram.disconnect(_ao_mudar_vestes)
	prog = p
	prog.inventario.mudou.connect(sincronizar_equipamento)
	prog.vestes_mudaram.connect(_ao_mudar_vestes)
	var jogador := get_parent()
	jogador.set_meta("armadura_veste", prog.pontos_de_armadura())
	jogador.set_meta("conquistas_do_mod", p.conquistas_mod)
	_ent = McEntidade.de(jogador)
	_ent.religar_conquistas()
	_v = _ent.getCapability(Mc.campo(&"MinepieceModVariables", &"PLAYER_VARIABLES_CAPABILITY"), null).orElse(null)
	_v.PlayerBountyOld = -1.0                       # 1ª passada: concede as grades que a recompensa já merece, sem mensagem
	_primeira = true
	_ent.conquistas_do_jogador().conceder_as_de_tick()


## Roupa-armadura tirada/vestida (`Vestes`): a defesa de couro acompanha e, se a roupa mudou, o corpo é remontado com a aparência nova.
func _ao_mudar_vestes(visual: bool) -> void:
	var jogador := get_parent()
	if jogador == null or prog == null:
		return
	jogador.set_meta("armadura_veste", prog.pontos_de_armadura())
	if visual and jogador.has_method("refazer_visual_historia"):
		jogador.refazer_visual_historia(prog.aparencia)


func _physics_process(delta: float) -> void:
	_acumulado += delta
	if _acumulado < INTERVALO or prog == null or _v == null or not _ent.valida():
		return
	_acumulado = 0.0
	var recompensa := float(prog.recompensa_total())
	_v.PlayerBounty = recompensa
	_v.PlayerLevel = nivel_do_mod(recompensa)
	if recompensa != float(_v.PlayerBountyOld):
		Mc.proc(&"UpdateBountyProcedure").execute(_ent.level(), _ent)
	_primeira = false


## DANO RECEBIDO PELO JOGADOR (09/11/2026, item 4 da auditoria): antes só os personagens do mod (`IaDoMod`) passavam pelos eventos do Forge; o jogador
## apanhava "cru" e a guarda, a resistência e o Haki de Armamento do mod (handlers `WhenEntityTakesDamage`, `RatioDamage`…) nunca o protegiam. Mesma ordem do
## Minecraft: LivingAttack (cancelável) e LivingHurt ANTES; devolve o dano (< 0 = cancelado). `dano_final` dispara o LivingDamage DEPOIS.
## Reentrada: os handlers ferem de dentro do evento (`hurt` → `take_damage` → eventos…); a chamada aninhada passa direto, como a guarda `forge:combat` do mod.
var _em_evento := false
var _fonte_do_golpe: McFonteDeDano


## O golpe que chega agora é uma REAPLICAÇÃO feita por um handler do mod? Então já passou pelas escalas do jogo (`Player.take_damage`).
func reaplicando() -> bool:
	return _em_evento


func ao_receber_dano(quantidade: float, de_quem: Node3D) -> float:
	if _em_evento or _ent == null or not _ent.valida():
		return quantidade
	_em_evento = true
	_fonte_do_golpe = _fonte(de_quem)
	var q := quantidade
	for tipo in [&"LivingAttackEvent", &"LivingHurtEvent"]:
		var e := McEvento.disparar(tipo, _ent, _fonte_do_golpe, q)
		if e.cancelado:
			_em_evento = false
			return -1.0
		q = e.quantidade
	_em_evento = false
	return q


## ×3 dos golpes de criaturas REMOVIDO (18/12/2026, aprovado pelo dono): era da vida antiga e, somado ao ×5 de `ESCALA_DA_VIDA`, matava num golpe.


## Chefes do mod batem ×1,5 (18/12/2026): sem isto o golpe forte da Alvida tirava ~20 de 100; o alvo aprovado para chefe é 25–35.
const ESCALA_DO_GOLPE_DE_CHEFE := 1.5
## Golpe que já nasce na faixa aprovada (combo básico com piso/teto e `GolpesDeChefe`, 22/12/2026): só desfaz a resistência base do jogador
## (×0,793 em `DadosEastBlue.dano_recebido`), para 30–35 declarados tirarem 30–35 dos 100. Com o ×1,5 tiravam 36–42, antes do nível.
const META_NA_FAIXA := "golpe_na_faixa"
const ESCALA_DO_GOLPE_NA_FAIXA := 1.26


func dano_final(quantidade: float) -> float:
	if _ent == null or not _ent.valida():
		return quantidade
	var q := quantidade
	# Chamada ANINHADA (`_em_evento`): é a reaplicação de dano que o handler do mod faz DENTRO do evento do golpe original — o dano que de fato
	# chega à vida. Só a chamada de fora dispara o LivingDamageEvent; as duas escalam (a de dentro é a que importa).
	if not _em_evento:
		_em_evento = true
		var e := McEvento.disparar(&"LivingDamageEvent", _ent, _fonte_do_golpe, quantidade)
		_em_evento = false
		if e.cancelado:
			return 0.0
		q = e.quantidade
	# Golpe de uma criatura do mod: o pipeline do mod reaplica ~0,4–3 de dano (medido contra 32 de vida: ~4 % por golpe), pequeno demais para
	# a luta da história. Queda, fome, afogamento etc. (sem atacante) NÃO escalam.
	var atq = _fonte_do_golpe.atacante if _fonte_do_golpe != null else null
	if atq != null and atq.valida() and not atq.no.is_in_group("player"):
		# A fauna nova da Dawn já calcula o dano e o fator de nível no próprio
		# AnimalDaIlha (inclusive os golpes do Javali-Rei). Aplicar aqui a escala
		# de mobs do mod triplicava esse valor e aplicava o nível pela segunda vez.
		if atq.no is AnimalDaIlha and (atq.no as AnimalDaIlha).especie.begins_with("dawn_animal_"):
			return q
		# O Senhor dos Mares usa o corpo de uma besta marinha antiga, mas sua
		# missão da Dawn tem dano calibrado próprio (inclusive o compressor).
		if bool(atq.no.get_meta("dano_dawn_calibrado", false)):
			return q * float(atq.no.get_meta("fator_dano_nivel", 1.0))
		if NivelDosInimigos.e_chefe(atq.no):
			q *= ESCALA_DO_GOLPE_NA_FAIXA if atq.no.has_meta(META_NA_FAIXA) else ESCALA_DO_GOLPE_DE_CHEFE
		if atq.no is PersonagemMinePiece:
			q *= float((atq.no as PersonagemMinePiece).ficha.get("escala_do_golpe", 1.0))     # a Doll (mini-chefe) usa golpes mais fortes que o posto dela
		# Bichos e chefes-animais (`AnimalDaIlha`) já multiplicam o fator de nível no próprio golpe.
		if atq.no.has_meta("fator_dano_nivel") and not (atq.no is AnimalDaIlha):
			q *= float(atq.no.get_meta("fator_dano_nivel"))          # `NivelDosInimigos`: inimigo de nível alto bate mais forte
		if atq.no is PersonagemMinePiece and not atq.no.has_node("AtiradorDeMosquete") and ArmaUnica.armas_nas_maos(atq.no).values().has("fogo"):      # o mosquete já reduz na bala
			q *= preload("res://src/historia/status_do_jogador.gd").fator_de_tiro(preload("res://src/ui/barras_de_criaturas.gd").nivel_de(atq.no))
	return q


func _fonte(de_quem: Node3D) -> McFonteDeDano:
	var jogador := get_parent()
	var verdadeira: Variant = jogador.get_meta("fonte_mc") if jogador.has_meta("fonte_mc") else null
	if verdadeira is McFonteDeDano:
		return verdadeira
	var atacante := McEntidade.de(de_quem) if de_quem != null and is_instance_valid(de_quem) else null
	return McFonteDeDano.de(&"minecraft:mob_attack" if atacante != null else &"minecraft:generic", atacante)


## O nível que o `UpdateBountyProcedure` calcula a partir da recompensa (cópia da conta, para pré-igualar `PlayerLevel`).
static func nivel_do_mod(b: float) -> float:
	if b >= 1000000.0:
		return roundf(20.0 + (b - 1000000.0) / 400000.0)
	if b >= 100000.0:
		return roundf(10.0 + (b - 100000.0) / 90000.0)
	if b >= 10000.0:
		return roundf(5.0 + (b - 10000.0) / 18000.0)
	return roundf(5.0 * (b / 10000.0))
