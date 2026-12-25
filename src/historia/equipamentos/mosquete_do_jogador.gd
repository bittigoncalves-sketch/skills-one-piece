extends Node
## TIRO DO MOSQUETE DO JOGADOR (18/12/2026, pedido do dono). Com o mosquete selecionado na barra: botão esquerdo atira na mira,
## gastando 1 pólvora e 1 bala; depois recarrega. O modelo na mão é da `FerramentaNaMao`. GATILHO: replicar quando o convidado ganhar mochila.

signal avisou(texto: String)

const DANO := 45.0
const RECARGA_S := 2.5
const VELOCIDADE := 120.0
const ALCANCE := 60.0
const RAIO := 0.25
const POSE_S := 0.7          # braços erguidos depois do tiro

var progressao: ProgressaoDoPersonagem
var disparos := 0
var _recarga := 0.0
var _pose := 0.0
var tecnicas: TecnicasDeMosquete          # Z, X, C e V (19/12/2026)


func _ready() -> void:
	tecnicas = TecnicasDeMosquete.new()
	tecnicas.name = "TecnicasDeMosquete"
	add_child(tecnicas)


func na_mao() -> bool:
	return progressao != null and progressao.inventario != null \
		and InventarioMinecraft.id_de(progressao.inventario.na_mao()) == ItensDePolvora.tag("mosquete")


func recarga_restante() -> float:
	return _recarga


## O `Player` entrega o mouse aqui antes dos blocos e do soco. `true` = o clique é do mosquete.
func tratar(evento: InputEvent) -> bool:
	var botao := evento as InputEventMouseButton
	if botao == null or botao.button_index != MOUSE_BUTTON_LEFT or not na_mao():
		return false
	if botao.pressed and not get_parent().call("_menu_de_tela_aberto"):
		atirar()
	return true


func atirar() -> bool:
	var j := get_parent() as Node3D
	if not na_mao() or _recarga > 0.0 or tecnicas.usando != "" or not j.call("corpo_livre_para_golpe"):
		return false
	var inv := progressao.inventario
	if inv.contar(ItensDePolvora.tag("polvora")) < 1 or inv.contar(ItensDePolvora.tag("bala")) < 1:
		avisar("Mosquete: falta pólvora e bala (o armeiro da vila vende)")
		return false
	inv.remover(ItensDePolvora.tag("polvora"), 1)
	inv.remover(ItensDePolvora.tag("bala"), 1)
	progressao.mudou.emit()
	var mira: Vector3 = j.call("_aim_target_point")
	var rumo := mira - j.global_position
	rumo.y = 0.0
	if rumo.length_squared() > 0.01:
		j.set("_yaw", atan2(-rumo.x, -rumo.z))
	bala((mira - boca()).normalized(), DANO * float(j.get_meta("fator_combate", 1.0)), VELOCIDADE, ALCANCE, false, Color(1.0, 0.8, 0.4))
	var som := get_node_or_null("/root/AudioFX")
	if som != null and som.has_method("pistol"):
		som.call("pistol", j.get_parent(), boca(), 1.0)
	disparos += 1
	_recarga = RECARGA_S
	_pose = POSE_S
	j.set_meta("mosquete_mirando", true)
	return true


func boca() -> Vector3:
	var j := get_parent() as Node3D
	var yaw := float(j.get("_yaw"))
	return j.global_position + Vector3.UP * 0.55 + Vector3(-sin(yaw), 0.0, -cos(yaw)) * 0.8


## Uma bala. Para na parede; para no primeiro alvo, a não ser que `atravessa`.
func bala(dir: Vector3, dano: float, velocidade: float, alcance: float, atravessa: bool, cor: Color) -> DamageZone:
	var j := get_parent() as Node3D
	var origem := boca()
	var mundo := j.get_parent()
	var zona := DamageZone.new()
	mundo.add_child(zona)
	zona.global_position = origem
	zona.look_at(origem + dir, Vector3.UP if absf(dir.y) < 0.99 else Vector3.RIGHT)
	zona.setup(dano, 4.0, dir * velocidade, alcance / velocidade, j, RAIO)
	zona.is_projectile = true
	zona.feedback_global = false
	zona.collided_with_any.connect(func(b: Node3D) -> void:
		if not (atravessa and b.has_method("take_damage")):
			zona.set_deferred("vel", Vector3.ZERO)
			zona.queue_free())
	zona.add_child(_rastro(cor))
	_clarao(mundo, origem)
	return zona


func _physics_process(delta: float) -> void:
	_recarga = maxf(_recarga - delta, 0.0)
	if _pose > 0.0:
		_pose -= delta
		if _pose <= 0.0:
			get_parent().remove_meta("mosquete_mirando")


func avisar(texto: String) -> void:
	avisou.emit(texto)
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("avisar"):
		hud.call("avisar", texto)


func _rastro(cor: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(0.07, 0.07, 1.4)
	m.mesh = caixa
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = cor
	m.material_override = mat
	m.position.z = 0.7
	return m


func _clarao(mundo: Node, origem: Vector3) -> void:
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.75, 0.35)
	luz.light_energy = 3.0
	luz.omni_range = 5.0
	mundo.add_child(luz)
	luz.global_position = origem
	var t := luz.create_tween()
	t.tween_property(luz, "light_energy", 0.0, 0.1)
	t.tween_callback(luz.queue_free)
