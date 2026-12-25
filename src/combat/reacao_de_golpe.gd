class_name ReacaoDeGolpe
extends RefCounted
## RECEPÇÃO DE GOLPE DOS NPCs (22/12/2026, pedido do dono): o ponto de entrada único de "levou dano":
##   · PISCADA VERMELHA (`FxUtil.flash_dano`);
##   · TRANCO: o modelo tomba para longe do golpe, achata e volta com um rebote;
##   · PARALISIA: enquanto recebe o dano não anda, não ataca, não usa técnica nem item.
## A paralisia NÃO é o `PresoNoCombo`: aqui o empurrão, o puxão e o arremesso CONTINUAM movendo o alvo (regra do roteiro do
## OCEAN MAN: "a força do golpe continua podendo puxá-lo, carregá-lo ou lançá-lo"). O prazo é um meta em quadros de física no corpo.
##
## CHEFE e MINI-CHEFE: trava curta seguida de janela de imunidade, senão um combo de clique os prenderia para sempre e a luta
## acabava sem eles agirem. A paralisia pedida por HABILIDADE (`paralisar`) vale inteira também neles.

const META := "paralisado_por_dano_ate"
const META_IMUNE := "paralisia_imune_ate"
const NO_DO_TRANCO := "TrancoDeGolpe"
const DUR_MIN := 0.45
const DUR_MAX := 0.8
const DUR_TETO := 1.5
const DUR_CHEFE := 0.25
const IMUNIDADE_CHEFE := 1.75
## Empurrão (m/s) que já conta como golpe de força máxima.
const EMPURRAO_FORTE := 14.0


## `alvo` = o corpo do NPC; `modelo` = o nó do desenho (pisca e tomba). Sem `com_tranco` quem chama anima a dor por conta própria.
static func ao_ferir(alvo: Node3D, modelo: Node3D, de := Vector3.ZERO, knockback := Vector3.ZERO, hitstun := 0.0,
		com_paralisia := true, com_tranco := true) -> void:
	if alvo == null or not is_instance_valid(alvo):
		return
	FxUtil.flash_dano(modelo if modelo != null else alvo)
	if com_tranco and modelo != null:
		tranco(alvo, modelo, de, knockback, hitstun)
	if com_paralisia:
		paralisar_por_dano(alvo, knockback, hitstun)


static func paralisar_por_dano(alvo: Node, knockback := Vector3.ZERO, hitstun := 0.0) -> void:
	var tps := float(Engine.physics_ticks_per_second)
	if e_chefe(alvo):
		if Engine.get_physics_frames() < int(alvo.get_meta(META_IMUNE, 0)):
			return
		alvo.set_meta(META_IMUNE, Engine.get_physics_frames() + ceili((DUR_CHEFE + IMUNIDADE_CHEFE) * tps))
		paralisar(alvo, DUR_CHEFE)
		return
	var forca := clampf(knockback.length() / EMPURRAO_FORTE, 0.0, 1.0)
	paralisar(alvo, clampf(maxf(lerpf(DUR_MIN, DUR_MAX, forca), hitstun), DUR_MIN, DUR_TETO))


## Trava as ações por `segundos`. Um prazo novo nunca encurta o que já valia. O corpo que precisa cortar um golpe em preparo
## implementa `ao_paralisar(segundos)`.
static func paralisar(alvo: Node, segundos: float) -> void:
	if alvo == null or not is_instance_valid(alvo) or segundos <= 0.0:
		return
	var ate := Engine.get_physics_frames() + ceili(segundos * Engine.physics_ticks_per_second)
	alvo.set_meta(META, maxi(int(alvo.get_meta(META, 0)), ate))
	if alvo.has_method("ao_paralisar"):
		alvo.call("ao_paralisar", segundos)


static func paralisado(no: Node) -> bool:
	return no != null and Engine.get_physics_frames() < int(no.get_meta(META, 0))


## Morte, renascimento e reinício de luta: nada fica preso nem torto.
static func limpar(alvo: Node) -> void:
	if alvo == null or not is_instance_valid(alvo):
		return
	alvo.remove_meta(META)
	alvo.remove_meta(META_IMUNE)
	var t := alvo.get_node_or_null(NO_DO_TRANCO) as Tranco
	if t != null:
		t.parar()


static func e_chefe(alvo: Node) -> bool:
	if alvo == null:
		return false
	if alvo is BossActor or alvo.is_in_group(BarrasDeChefes.GRUPO):
		return true
	var ficha: Variant = alvo.get("ficha")
	if ficha is Dictionary and (bool(ficha.get("chefe", false)) or bool(ficha.get("mini_chefe", false))):
		return true
	return alvo.has_method("boss") and bool(alvo.call("boss"))


static func tranco(alvo: Node3D, modelo: Node3D, de := Vector3.ZERO, knockback := Vector3.ZERO, hitstun := 0.0) -> void:
	if not alvo.is_inside_tree() or not modelo.is_inside_tree():
		return
	var t := alvo.get_node_or_null(NO_DO_TRANCO) as Tranco
	if t == null:
		t = Tranco.new()
		t.name = NO_DO_TRANCO
		t.process_mode = Node.PROCESS_MODE_PAUSABLE            # corpo desligado (fantoche do co-op) também sente o golpe
		alvo.add_child(t)
	var rumo := Vector3(knockback.x, 0.0, knockback.z)
	if rumo.length() < 0.1 and de != Vector3.ZERO:
		rumo = alvo.global_position - de
		rumo.y = 0.0
	if rumo.length() < 0.01:
		rumo = alvo.global_transform.basis.z                    # sem rumo nenhum: cai para trás
	var pai := modelo.get_parent() as Node3D
	var base := pai.global_transform.basis if pai != null else Basis.IDENTITY
	var eixo := Vector3.UP.cross((base.inverse() * rumo).normalized()).normalized()
	t.iniciar(modelo, eixo if eixo.length_squared() > 0.01 else Vector3.RIGHT,
		clampf(knockback.length() / EMPURRAO_FORTE, 0.0, 1.0), hitstun)


## Inclinação atual causada pelo tranco, em rad (testes e depuração).
static func angulo(alvo: Node) -> float:
	var t := alvo.get_node_or_null(NO_DO_TRANCO) as Tranco
	return t.angulo() if t != null else 0.0


class Tranco extends Node:
	const DUR_MIN := 0.32
	const DUR_MAX := 0.6
	const ANGULO_MIN := 0.28        # rad (~16°)
	const ANGULO_MAX := 0.62        # rad (~35°)
	const SUBIDA := 0.22            # fração do tempo até o pico: entra seco, volta devagar

	var _modelo: Node3D = null
	var _giro_base := Quaternion.IDENTITY
	var _escala_base := Vector3.ONE
	var _eixo := Vector3.RIGHT
	var _amplitude := 0.0
	var _dur := 0.0
	var _t := 0.0
	var _ativo := false

	func _ready() -> void:
		set_physics_process(_ativo)

	func iniciar(modelo: Node3D, eixo: Vector3, forca: float, hitstun: float) -> void:
		if _ativo and _t < _dur * 0.5:
			return                                              # rajada: o tranco em curso ainda está alto
		if not _ativo or modelo != _modelo:
			parar()
			_modelo = modelo
			_giro_base = modelo.quaternion
			_escala_base = modelo.scale
		_eixo = eixo
		_amplitude = lerpf(ANGULO_MIN, ANGULO_MAX, forca)
		_dur = clampf(lerpf(DUR_MIN, DUR_MAX, forca), DUR_MIN, maxf(DUR_MAX, hitstun))
		_t = 0.0
		_ativo = true
		set_physics_process(true)

	func parar() -> void:
		if _ativo and is_instance_valid(_modelo):
			_modelo.quaternion = _giro_base
			_modelo.scale = _escala_base
		_ativo = false
		set_physics_process(false)

	func angulo() -> float:
		return _modelo.quaternion.angle_to(_giro_base) if _ativo and is_instance_valid(_modelo) else 0.0

	## Sobe rápido, volta passando um pouco para a frente (rebote) e assenta.
	static func curva(f: float) -> float:
		if f < SUBIDA:
			return sin(f / SUBIDA * PI * 0.5)
		var g := (f - SUBIDA) / (1.0 - SUBIDA)
		return (1.0 - g) * cos(g * PI * 1.35)

	func _physics_process(delta: float) -> void:
		if not is_instance_valid(_modelo):
			_ativo = false
			set_physics_process(false)
			return
		_t += delta
		if _t >= _dur:
			parar()
			return
		var c := curva(_t / _dur)
		_modelo.quaternion = Quaternion(_eixo, _amplitude * c) * _giro_base
		var achatar := maxf(c, 0.0) * (1.0 - _t / _dur)
		_modelo.scale = _escala_base * Vector3(1.0 + 0.07 * achatar, 1.0 - 0.09 * achatar, 1.0 + 0.07 * achatar)
