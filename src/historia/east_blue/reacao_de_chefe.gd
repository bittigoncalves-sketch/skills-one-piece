class_name ReacaoDeChefe
extends Node
## O CHEFE REAGE À LUTA (23/12/2026, pedido do dono). Filho do chefe (`PersonagemMinePiece` com `ficha.chefe`), só em quem decide (anfitrião).
##  1. PORRADÃO: quem fere o chefe DE LONGE ou DO AR recebe o chefe ao lado, com um soco SEM aviso e de dano BAIXO; do ar, ele derruba.
##  2. TROPA: no primeiro golpe do jogador, o chefe chama tantos aliados quantos seguem o jogador, no MESMO nível deles. Sem aliados, luta sozinho.
##     Eles têm a facção do chefe: a `Formacao` os organiza sozinha. Somem quando o chefe cai, desiste ou sai de cena.
## Fora: raid (já é um bando) e as feras gigantes (não são `PersonagemMinePiece`).
## GATILHO: chefe que precise de tropa própria (ex.: homens-peixe do Arlong) ganha uma tabela chave → ficha aqui.
const Companheiros := preload("res://src/historia/tripulantes/companheiros.gd")

const LONGE := 8.0                 # m no plano: daqui para fora é "de longe"
const NO_AR := 2.5                 # m acima do chefe
const ALCANCE_MAXIMO := 60.0
const RECARGA := 7.0
const DANO := 8.0                  # de 100 de vida; os golpes anunciados do chefe tiram 25–35
const ATRAS := 1.3
const ALCANCE_DO_SOCO := 3.0
const CONTATO_S := 0.18
const RAIO_DA_TROPA := 3.4
const META_TROPA := "tropa_do_chefe"
const META_NIVEL_FIXO := "nivel_fixo"

var corpo: PersonagemMinePiece
var recarga := 1.5
var porradoes := 0
var tropa: Array = []
var chamou := false
var _vida := 0.0
var _alvo: Node3D = null
var _pendente := 0.0
var _contato := -1.0


func _ready() -> void:
	corpo = get_parent() as PersonagemMinePiece
	_vida = corpo.health
	corpo.derrotado.connect(func(_p: PersonagemMinePiece) -> void: dispensar())


func _exit_tree() -> void:
	dispensar()


func _physics_process(delta: float) -> void:
	if corpo == null or not corpo.vivo():
		return
	var antes := _vida
	_vida = corpo.health
	if chamou and _vida >= corpo.max_health and (corpo.cerebro == null or corpo.cerebro.alvo == null):
		dispensar()                                # o jogador foi embora e o chefe se curou
	# ANTES do teste de paralisia: o próprio golpe paralisa o chefe, e o dano se perdia.
	if _vida < antes - 0.01:
		var quem := corpo.ultimo_agressor as Node3D if is_instance_valid(corpo.ultimo_agressor) else null
		if quem != null and quem.is_in_group("player"):
			chamar_tropa()
			if de_longe(quem):
				_alvo = quem
				_pendente = 3.0
	if _parado():
		return
	recarga = maxf(recarga - delta, 0.0)
	if _contato >= 0.0:
		_contato -= delta
		if _contato < 0.0:
			_socar()
		return
	_pendente -= delta
	if _pendente <= 0.0 or recarga > 0.0 or not is_instance_valid(_alvo) or not de_longe(_alvo) or float(_alvo.get("health")) <= 0.0:
		return
	var golpes := corpo.get_node_or_null("GolpesDeChefe")
	if golpes != null and golpes.ocupado():
		return                                     # não larga um golpe já anunciado
	if _surgir(_alvo):
		_pendente = 0.0
		recarga = RECARGA
		_contato = CONTATO_S
		corpo.tocar_clipe("punch_overhead", 0.4)


func _parado() -> bool:
	return corpo.esta_caido() or ReacaoDeGolpe.paralisado(corpo) or PresoNoCombo.preso(corpo) or bool(corpo.get_meta("is_frozen", false))


func de_longe(quem: Node3D) -> bool:
	var d := quem.global_position - corpo.global_position
	var plano := Vector2(d.x, d.z).length()
	return plano <= ALCANCE_MAXIMO and (plano > LONGE or d.y > NO_AR)


## Ao lado do jogador, livre de parede: no chão se há chão perto dos pés dele; senão no ar, na altura dele (e a gravidade o traz de volta).
func _surgir(quem: Node3D) -> bool:
	var yaw: float = float(quem.get("_yaw")) if quem.get("_yaw") != null else quem.global_rotation.y
	var costas := Vector3(sin(yaw), 0.0, cos(yaw))
	var espaco := corpo.get_world_3d().direct_space_state
	var fora: Array[RID] = [corpo.get_rid()]
	if quem is CollisionObject3D:
		fora.append((quem as CollisionObject3D).get_rid())
	for giro: float in [0.0, 0.9, -0.9, PI * 0.5, -PI * 0.5]:
		var onde := quem.global_position + costas.rotated(Vector3.UP, giro) * ATRAS
		if not espaco.intersect_ray(PhysicsRayQueryParameters3D.create(quem.global_position + Vector3.UP * 0.6, onde + Vector3.UP * 0.6, 1, fora)).is_empty():
			continue
		var h := espaco.intersect_ray(PhysicsRayQueryParameters3D.create(onde + Vector3.UP * 1.2, onde + Vector3.DOWN * 2.0, 1, fora))
		var de := corpo.global_position
		corpo.global_position = onde if h.is_empty() else (h.position as Vector3) + Vector3.UP * 0.05
		corpo.velocity = Vector3.ZERO
		corpo.encarar(quem.global_position)
		SoruEfeito.tocar(corpo, [], de + Vector3.UP * 0.9, corpo.global_position + Vector3.UP * 0.9)
		return true
	return false


func _socar() -> void:
	if not is_instance_valid(_alvo) or corpo.global_position.distance_to(_alvo.global_position) > ALCANCE_DO_SOCO:
		return
	porradoes += 1
	var rumo := _alvo.global_position - corpo.global_position
	rumo.y = 0.0
	var tranco := rumo.normalized() * 5.0
	if not (_alvo is CharacterBody3D and (_alvo as CharacterBody3D).is_on_floor()):
		tranco += Vector3.DOWN * 14.0              # do ar para o chão
	_alvo.set_meta("autor_do_dano", corpo.get_instance_id())
	_alvo.call("take_damage", DANO / StatusDoJogador.ESCALA_DA_VIDA, corpo.global_position, tranco, 0.25)
	_alvo.remove_meta("autor_do_dano")


# ------------------------------------------------------------------ tropa
func chamar_tropa() -> void:
	if chamou or corpo.has_meta("raider") or corpo.get_parent() == null:
		return
	var cena := get_tree().current_scene
	var prog: Variant = cena.get("progressao") if cena != null else null
	if not (prog is ProgressaoDoPersonagem):
		return
	chamou = true
	var quantos := Companheiros.seguindo(prog).size()
	var nivel := Companheiros.nivel(prog)
	var faccao := str(corpo.ficha.get("faccao", "nenhuma"))
	for i in quantos:
		var ficha := DadosEastBlue.ficha("marine" if faccao == "marinha" else "pirate").duplicate(true)
		ficha["faccao"] = faccao if faccao == "marinha" or faccao.begins_with("pirata:") else "pirata:tropa_de_chefe"
		ficha["alcance_de_perseguicao"] = 70.0
		var p := PersonagemMinePiece.new()
		p.set_meta("semente_da_variante", absi(("%s_%d" % [corpo.name, i]).hash()))
		p.set_meta(META_TROPA, true)
		p.set_meta(META_NIVEL_FIXO, nivel)
		p.montar(ficha, str(ficha.get("modelo", "")))
		p.renasce = false
		p.name = "%s_aliado%d" % [corpo.name, i]
		p.position = corpo.position + Vector3(cos(TAU * i / quantos), 0.0, sin(TAU * i / quantos)) * RAIO_DA_TROPA + Vector3.UP * 0.4
		p.rotation.y = corpo.rotation.y
		p.ponto_de_origem = p.position
		p.yaw_de_origem = p.rotation.y
		tropa.append(p)
		corpo.get_parent().add_child.call_deferred(p)


func dispensar() -> void:
	for p in tropa:
		if is_instance_valid(p):
			p.queue_free()
	tropa.clear()
	chamou = false
