class_name YamiEspaguete
extends RefCounted
## Deforma somente a raiz visual; colisão e escala física continuam intactas.
## Campos sobrepostos compartilham a pose original e só o último a restaura.
static var _visuais := {}

static func _visual(alvo: Node3D) -> Node3D:
	for propriedade in ["_visual", "_char_model", "_modelo", "_model", "modelo"]:
		if propriedade in alvo:
			var visual: Variant = alvo.get(propriedade)
			if visual is Node3D and is_instance_valid(visual):
				return visual as Node3D
	for nome in ["Visual", "Modelo", "CharacterModel", "Rig"]:
		var no := alvo.find_child(nome, true, false)
		if no is Node3D:
			return no as Node3D
	for filho in alvo.get_children():
		if filho is Node3D and not filho is CollisionObject3D and not filho is CollisionShape3D and (filho is GeometryInstance3D or not filho.find_children("*", "GeometryInstance3D", true, false).is_empty()):
			return filho as Node3D
	return null


static func deformar(alvo: Node3D, centro: Vector3, intensidade: float, campo: int) -> int:
	var no := _visual(alvo)
	if not is_instance_valid(no) or not no.is_inside_tree():
		return 0
	var id := no.get_instance_id()
	var registro: Dictionary = _visuais.get(id, {})
	if registro.is_empty():
		registro = {"no": no, "base": no.basis, "processo": no.process_mode, "campos": {}}
		_visuais[id] = registro
		# O controle suspende a IA do corpo. A árvore puramente visual precisa
		# continuar no relógio do jogo para a animação e o flash de dano terminarem.
		no.process_mode = Node.PROCESS_MODE_PAUSABLE
	(registro["campos"] as Dictionary)[campo] = true
	var base: Basis = registro["base"]
	var base_global := (no.get_parent() as Node3D).global_basis * base
	var rumo_mundo := centro - AlvosDeGolpe.centro(alvo)
	# A maré estica em direção ao núcleo, não verticalmente só porque o pivô
	# do modelo de um quadrúpede está nos pés.
	var horizontal := Vector2(rumo_mundo.x, rumo_mundo.z).length()
	rumo_mundo.y = clampf(rumo_mundo.y, -horizontal * 0.3, horizontal * 0.3)
	var dir := base_global.inverse() * rumo_mundo
	dir = dir.normalized() if dir.length_squared() > 0.0001 else Vector3.UP
	var k := clampf(intensidade, 0.0, 1.0)
	var transversal := lerpf(1.0, 0.63, k)
	var extra := lerpf(1.0, 2.5, k) - transversal
	var deformacao := Basis(
		Vector3(transversal + extra * dir.x * dir.x, extra * dir.x * dir.y, extra * dir.x * dir.z),
		Vector3(extra * dir.y * dir.x, transversal + extra * dir.y * dir.y, extra * dir.y * dir.z),
		Vector3(extra * dir.z * dir.x, extra * dir.z * dir.y, transversal + extra * dir.z * dir.z))
	no.basis = base * deformacao
	return id


static func restaurar(id: int, campo: int) -> void:
	if not _visuais.has(id):
		return
	var registro: Dictionary = _visuais[id]
	var campos: Dictionary = registro["campos"]
	campos.erase(campo)
	if not campos.is_empty():
		return
	_visuais.erase(id)
	var no: Variant = registro["no"]
	if is_instance_valid(no):
		no.basis = registro["base"]
		no.process_mode = int(registro["processo"])
