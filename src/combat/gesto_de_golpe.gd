extends RefCounted
## TODO GOLPE MEXE O CORPO (13/12, pedido do dono). Gesto RESERVA: quando o servidor aceita a tecla de uma técnica, cada peer fotografa a pose do
## boneco e, 0,1 s depois, confere se algum sistema a mexeu. Se ninguém mexeu, soma um gesto de ataque daquela tecla (camada própria do
## `ProceduralAnimator`: não troca a `custom_pose` de ninguém). Coberto por `tools/dev_tests/test_animacao_todas_frutas.gd`.

const GESTO := {"Z": ["akg_vetor", 0.55, 0.16], "X": ["akg_rajada", 0.7, 0.2], "C": ["akg_sopro", 0.8, 0.3],
	"V": ["akg_kanabo_alto", 0.9, 0.4], "B": ["akg_cruz", 0.7, 0.25], "N": ["akg_punhos", 0.8, 0.35]}
const ESPERA := 0.1
const Apresentacao = preload("res://src/combat/apresentacao/apresentacao_de_golpe.gd")
const PARADO := 12.0                  # graus: abaixo disto o corpo está praticamente parado
const JUNTAS := ["Chest", "UpperArm_R", "UpperArm_L"]
const META := "gesto_de_golpe"        # [nome, duração, contato, início em ms]


static func _pose(ator: Node3D) -> Array:
	var raiz := ator.get("_char_model") as Node3D
	if raiz == null:
		return []
	return JUNTAS.map(func(n: String) -> Quaternion:
		var j := raiz.find_child(n, true, false) as Node3D
		return j.basis.orthonormalized().get_rotation_quaternion() if j != null else Quaternion.IDENTITY)


static func comecar(ator: Node3D, tecla: String) -> void:
	if not is_instance_valid(ator) or not ator.is_inside_tree() or not GESTO.has(tecla):
		return
	Apresentacao.rastros(ator, 0.7)                        # fitas nos membros que se mexerem (em todos os peers)
	ator.get_tree().create_timer(ESPERA, false, true).timeout.connect(_conferir.bind(ator.get_instance_id(), tecla, _pose(ator)))


static func _conferir(id: int, tecla: String, antes: Array) -> void:
	var ator := instance_from_id(id) as Node3D
	if ator == null or not ator.is_inside_tree():
		return
	var anim: Variant = ator.get("_proc_anim")
	if anim != null and (anim.get("_baked") != null or str(anim.get("acao_clipe")) != ""):
		return
	var andando: bool = ator is CharacterBody3D and Vector2(ator.velocity.x, ator.velocity.z).length() > 0.5      # os braços balançam sozinhos
	var agora := _pose(ator)
	var mexeu := 0.0
	for i in mini(antes.size(), agora.size()):
		mexeu = maxf(mexeu, rad_to_deg((antes[i] as Quaternion).angle_to(agora[i])))
	if mexeu >= PARADO and not (andando and str(ator.get_meta("custom_pose", "")) == ""):
		return
	var g: Array = GESTO[tecla]
	ator.set_meta(META, [g[0], g[1], g[2], Time.get_ticks_msec()])
