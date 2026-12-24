extends AnimalDaIlha
## Gorila-rei, chefe da Ilha dos Macacos (22/11/2026): `AnimalDaIlha` (território, perseguição, retorno ao covil, barra de chefe, baú, respawn) + o cérebro de golpes
## `CombateGorila` (avisos vermelhos). Sem skill builder. Plano e números: docs/ILHA_DOS_MACACOS_V2_PLANO.md, `config_gorila.gd`.
const ID_DA_ESPECIE := "gorila_rei"
@export var habilidades: Resource = preload("res://src/historia/bosses/gorila_rei/config_gorila.gd").new()
var combate: Node
## Chefe OPCIONAL (05/12/2026, pedido do dono): a missão "O Rei da Selva" só aparece quando o jogador chega a esta distância dele (uma vez por vida),
## via `PopulacaoDeAnimais.chefe_avistado`. Antes ela era aceita sozinha ao pisar na ilha e passava à frente das missões da vila.
const DISTANCIA_DO_ENCONTRO := 35.0
var _avistou := false
## CURA FORA DE COMBATE (05/12/2026, bug dos jogadores de teste: o jogador morria, renascia e voltava batendo num Gorila que nunca se
## recuperava). Sem lutar (largou o alvo, o jogador morreu ou fugiu da arena) por `CURA_ESPERA` s, a vida volta `CURA_POR_SEGUNDO` do
## máximo por segundo até encher. Qualquer dano recebido zera a espera.
const CURA_ESPERA := 3.0
const CURA_POR_SEGUNDO := 0.2
var _calmo_ha := 0.0


func _ready() -> void:
	combate = load("res://src/historia/bosses/gorila_rei/combate_gorila.gd").new()
	combate.name = "CombateDoGorilaRei"
	combate.corpo = self
	combate.config = habilidades.duplicate()
	add_child(combate)


func _physics_process(delta: float) -> void:
	if estado == Estado.MORTO:
		super._physics_process(delta)
		return
	_conferir_encontro()
	curar_fora_de_combate(delta)
	if PresoNoCombo.preso(self):          # preso por técnica (23/12/2026): o golpe anunciado se perde e ele não escolhe outro
		if is_instance_valid(combate) and combate.ativo():
			combate.cancelar()
		super._physics_process(delta)
		if is_instance_valid(combate):
			combate.locomocao()
		return
	if is_instance_valid(combate) and not ReacaoDeGolpe.paralisado(self) and combate.atualizar(delta):
		return
	super._physics_process(delta)
	if is_instance_valid(combate):
		combate.locomocao()


func _conferir_encontro() -> void:
	if _avistou or populacao == null or not is_instance_valid(alvo):
		return
	if alvo.global_position.distance_to(global_position) <= DISTANCIA_DO_ENCONTRO:
		_avistou = true
		populacao.chefe_avistado.emit(self)


func curar_fora_de_combate(delta: float) -> void:
	if not vivo() or health >= max_health:
		_calmo_ha = 0.0
		return
	var lutando: bool = (em_combate() and _vivo_no(oponente)) or (is_instance_valid(combate) and combate.ativo())
	_calmo_ha = 0.0 if lutando else _calmo_ha + delta
	if _calmo_ha >= CURA_ESPERA:
		health = minf(max_health, health + max_health * CURA_POR_SEGUNDO * delta)


func take_damage(amount: float, from_pos: Vector3 = Vector3.ZERO, knockback: Vector3 = Vector3.ZERO, hitstun: float = 0.0) -> void:
	_calmo_ha = 0.0
	# Chefe pesado: golpe NÃO o empurra durante o aviso/golpe nem o faz perder a mira.
	if is_instance_valid(combate) and combate.ativo():
		knockback = Vector3.ZERO
	super.take_damage(amount, from_pos, knockback, hitstun)
	if vivo() and is_instance_valid(combate):
		combate.reagir_ao_golpe()


func ao_paralisar(_segundos: float) -> void:
	if is_instance_valid(combate):
		combate.pausar()


func _tentar_atacar(quem: Node3D, distancia: float) -> void:
	# O kit substitui o golpe genérico do animal.
	if is_instance_valid(combate):
		combate.escolher(quem, distancia)


func _morrer() -> void:
	if is_instance_valid(combate):
		combate.morreu()
	super._morrer()


func reviver(posicao: Vector3) -> void:
	super.reviver(posicao)
	_avistou = false
	if is_instance_valid(combate):
		combate.reiniciar()


func manter_ativo_para_lod() -> bool:
	return is_instance_valid(combate) and (combate.ativo() or em_combate())
