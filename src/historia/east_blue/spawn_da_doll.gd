class_name SpawnDaDoll
extends RefCounted
## MINI-CHEFE DOLL (18/12/2026, pedido do dono: "inserir a Doll como mini-chefe com spawn em todas as ilhas a partir da terceira, estilo de luta com
## katana básica"). Uma Doll por ilha, quando o jogador está nela; derrotada, volta depois do tempo de um chefe. Quem chama é o `SpawnNaturalMinePiece`.

const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const ID := "doll"
const DISTANCIA := Vector2(22.0, 40.0)          # m do jogador: fora do alcance de perseguição na chegada
const TENTATIVAS := 6

var _vivas := {}        # ilha → Doll
var _volta_em := {}     # ilha → instante (ms) em que pode nascer outra


## "A partir da terceira": as ilhas da faixa de níveis da Dawn Island em diante (os acampamentos 30–60 ficam de fora).
static func ilha_tem_doll(ilha: String) -> bool:
	if not Ilhas.TABELA.has(ilha):
		return false
	return (Ilhas.TABELA[ilha]["niveis"] as Vector2i).x >= (Ilhas.TABELA[Ilhas.COMERCIO]["niveis"] as Vector2i).x


## Um ciclo (1 s): faz nascer a Doll da ilha `ilha` se couber. Devolve a que nasceu, ou null.
func ciclo(raiz: Node3D, ilha: String, jogador: Vector3, rng: RandomNumberGenerator, proibido := Callable()) -> PersonagemMinePiece:
	if not ilha_tem_doll(ilha) or Time.get_ticks_msec() < int(_volta_em.get(ilha, 0)):
		return null
	if is_instance_valid(_vivas.get(ilha)):
		return null
	var ficha := DadosEastBlue.ficha(ID)
	for i in TENTATIVAS:
		var a := rng.randf() * TAU
		var p := jogador + Vector3(cos(a), 0.0, sin(a)) * rng.randf_range(DISTANCIA.x, DISTANCIA.y)
		var pe := _chao(raiz, p)
		if pe == Vector3.INF or (proibido.is_valid() and proibido.call(pe)):
			continue
		var doll := PersonagemMinePiece.new()
		doll.montar(ficha, str(ficha.get("modelo", "")))
		doll.renasce = false
		doll.name = "MPN_doll_%s" % ilha
		doll.position = pe
		doll.rotation.y = rng.randf() * TAU
		doll.ponto_de_origem = pe
		doll.yaw_de_origem = doll.rotation.y
		doll.set_meta("ilha_do_spawn", ilha)
		doll.derrotado.connect(func(_p: PersonagemMinePiece) -> void:
			_volta_em[ilha] = Time.get_ticks_msec() + int(PersonagemMinePiece.tempo_de_renascer_chefe * 1000.0))
		raiz.add_child(doll)
		_vivas[ilha] = doll
		return doll
	return null


## Chão firme acima do mar e com espaço para o corpo em `p`; `Vector3.INF` se não houver. Vale com ou sem relevo em blocos.
static func _chao(raiz: Node3D, p: Vector3) -> Vector3:
	var espaco := raiz.get_world_3d().direct_space_state
	var raio := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 30.0, p + Vector3.DOWN * 40.0, 1)
	var h := espaco.intersect_ray(raio)
	if h.is_empty() or (h["position"] as Vector3).y < 0.5 or (h["normal"] as Vector3).y < 0.7:
		return Vector3.INF
	var forma := CapsuleShape3D.new()
	forma.radius = 0.4
	forma.height = 2.0
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = forma
	q.transform = Transform3D(Basis(), (h["position"] as Vector3) + Vector3.UP * 1.1)
	q.collision_mask = 1
	return h["position"] if espaco.intersect_shape(q, 1).is_empty() else Vector3.INF
