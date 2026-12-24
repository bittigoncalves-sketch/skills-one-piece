class_name DanoFlutuante
extends Node
## NÚMEROS DE DANO (17/12/2026, pedido do dono): cada dano em um inimigo solta um número com a quantia.
## Um observador só, pela VIDA do corpo: vale para qualquer origem (fruta, arma, clique, companheiro, pet) sem tocar nos caminhos de dano.
## Golpes no mesmo quadro de física saem somados. O golpe final sai mesmo que o corpo suma junto (lido na saída da árvore).
const ALCANCE := 60.0          # longe da câmera não se desenha
const TETO := 40               # números vivos ao mesmo tempo (o feixe e os mísseis geram muitos)
const DURA := 0.8
const COR := Color(1, 1, 1)
const COR_FORTE := Color(1.0, 0.62, 0.15)   # tirou 20 % ou mais da vida máxima
const GRUPO := "numero_de_dano"

static var _vez := 0           # cada número sai numa raia diferente: dois seguidos não se leem como um só
var _vidas := {}               # id da instância → [nó, vida]


func _physics_process(_dt: float) -> void:
	for a: Node in AlvosDeGolpe.todos(get_tree()):
		var id := a.get_instance_id()
		if not _vidas.has(id) and e_inimigo(a):
			_vidas[id] = [a, float(a.get("health"))]
			a.tree_exiting.connect(_saindo.bind(id), CONNECT_ONE_SHOT)
	for id: int in _vidas.keys():
		if is_instance_valid(_vidas[id][0]):
			_conferir(id)
		else:
			_vidas.erase(id)


static func e_inimigo(a: Node) -> bool:
	return a is Node3D and a.get("health") != null and not a.has_meta("espelhado") and not a.is_in_group("fantoche_coop") and not a.is_in_group("player") and not a.is_in_group("npc") \
		and not a.is_in_group(McAliadoDoMod.GRUPO_DO_JOGADOR) and not a.is_in_group("pets_historia")


func _saindo(id: int) -> void:
	if _vidas.has(id):
		_conferir(id)
		_vidas.erase(id)


func _conferir(id: int) -> void:
	var no := _vidas[id][0] as Node3D
	var agora := float(no.get("health"))
	var dano := float(_vidas[id][1]) - agora
	_vidas[id][1] = agora
	if dano > 0.01 and no.is_inside_tree():
		var maxima: Variant = no.get("max_health")
		mostrar(no.get_tree(), AlvosDeGolpe.centro(no) + Vector3.UP * 1.35, dano, maxima != null and dano >= float(maxima) * 0.2)


static func mostrar(arvore: SceneTree, onde: Vector3, dano: float, forte := false) -> Label3D:
	var cena := arvore.current_scene
	var camera := arvore.root.get_camera_3d()
	if cena == null or (camera != null and camera.global_position.distance_to(onde) > ALCANCE) or arvore.get_nodes_in_group(GRUPO).size() >= TETO:
		return null
	var l := Label3D.new()
	l.text = str(maxi(1, roundi(dano)))
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 72 if forte else 52
	l.pixel_size = 0.008
	l.outline_size = 16
	l.modulate = COR_FORTE if forte else COR
	l.outline_modulate = Color(0, 0, 0)
	l.no_depth_test = true
	l.add_to_group(GRUPO)
	cena.add_child(l)
	var lado := camera.global_basis.x if camera != null else Vector3.RIGHT
	_vez = (_vez + 1) % 5
	var raia: float = [0.0, 1.0, -1.0, 2.0, -2.0][_vez]
	l.global_position = onde + lado * raia * 0.65 + Vector3.UP * (0.18 * absf(raia) + randf_range(-0.06, 0.06))
	l.scale = Vector3.ONE * 0.5
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector3.ONE * 1.15, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "position:y", l.position.y + 1.1, DURA).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "scale", Vector3.ONE * 0.05, 0.2)      # encolhe em vez de desbotar: o contorno do jogo apaga material transparente
	tw.parallel().tween_interval(maxf(0.0, DURA - 0.12 - 0.2))
	tw.tween_callback(l.queue_free)
	return l
