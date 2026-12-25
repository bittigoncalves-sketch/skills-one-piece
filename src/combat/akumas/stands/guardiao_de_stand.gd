extends Node
## O Stand que acompanha o dono (THE WORLD, HIEROPHANT GREEN). Há UM corpo só: a técnica o toma (`comandar`) e o devolve ao acabar (`devolver`).
## Filho do `AkumaNativa`: existe em todos os peers e sai na troca de fruta.

const Corpo := preload("res://src/combat/akumas/stands/stand_voxel.gd")
const POSTO := Vector3(-0.95, 0.30, 0.75)          # à esquerda e atrás do dono (mesmo lado do OCEAN MAN, pedido do dono)
const DESCANSO := {"the_world": "bracos_cruzados", "hierophant_green": "guarda",
	"magicians_red": "bracos_cruzados", "silver_chariot": "estocada_arma", "star_platinum": "guarda",
	"emperor": "", "sex_pistols": "", "aerosmith": "", "cream": "guarda", "white_album": ""}          # todo Stand que usa este guardião entra aqui

var nativa: AkumaNativa
var corpo: Node3D
var oculto := false          # CREAM dentro do vazio
var _chefe: WeakRef
var _t := 0.0


func _ready() -> void:
	corpo = Corpo.criar(self, nativa.fruta_id)
	corpo.posar(DESCANSO[nativa.fruta_id], 100.0)
	corpo.colocar(nativa._pes(), Vector3.FORWARD)


func comandado_por() -> Node:
	var g = _chefe.get_ref() if _chefe != null else null
	return g if is_instance_valid(g) and not (g as Node).is_queued_for_deletion() else null


## A técnica mais nova manda.
func comandar(golpe: Node) -> Node3D:
	_chefe = weakref(golpe)
	corpo.rajada(0.0)
	return corpo


func devolver(golpe: Node) -> void:
	if comandado_por() == golpe:
		_chefe = null
		corpo.rajada(0.0)
		corpo.mandibula(0.0)
		oculto = false
		corpo.posar(DESCANSO[nativa.fruta_id], 8.0)


func _process(dt: float) -> void:
	var a := nativa.ator()
	if not is_instance_valid(a):
		return
	corpo.visible = not a.morrendo and not oculto
	if corpo.has_method("vestir"):
		corpo.vestir(a.modelo_visual() if a.has_method("modelo_visual") else null)
	if comandado_por() != null:
		return
	_t += dt
	var modelo: Node3D = a.modelo_visual() if a.has_method("modelo_visual") else null
	var frente := -modelo.global_basis.z if modelo != null else -a.global_basis.z
	frente.y = 0.0
	frente = frente.normalized() if frente.length_squared() > 0.0001 else Vector3.FORWARD
	var base := Basis.looking_at(frente, Vector3.UP)
	if corpo.has_method("posto"):          # Stand-objeto: ele sabe onde fica (na mão, no ar)
		var lugar: Array = corpo.posto(nativa._pes(), base, _t)
		var longe: bool = corpo.global_position.distance_to(lugar[0]) > 9.0
		corpo.colocar(lugar[0] if longe else corpo.global_position.lerp(lugar[0], 1.0 - exp(-22.0 * dt)), lugar[1])
		return
	var alvo: Vector3 = nativa._pes() + base * POSTO + Vector3.UP * sin(_t * 1.8) * 0.08
	var pos: Vector3 = alvo if corpo.global_position.distance_to(alvo) > 9.0 else corpo.global_position.lerp(alvo, 1.0 - exp(-11.0 * dt))
	var olha: Vector3 = (-corpo.global_basis.z).rotated(Vector3.UP, (-corpo.global_basis.z).signed_angle_to(frente, Vector3.UP) * (1.0 - exp(-10.0 * dt)))
	corpo.colocar(pos, olha)
