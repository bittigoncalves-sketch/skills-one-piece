class_name YamiCaptura
extends RefCounted
## Donos compartilhados: campos simultâneos não soltam a captura um do outro.
const Captura := preload("res://src/historia/bosses/harpia/captura_vento.gd")
static var _por_alvo := {}

static func tomar(alvo: Node3D, dono: Node3D, campo: int) -> Node:
	if not is_instance_valid(alvo):
		return null
	var id := alvo.get_instance_id()
	var registro: Dictionary = _por_alvo.get(id, {})
	var captura: Variant = registro.get("captura")
	if not is_instance_valid(captura):
		captura = Captura.tomar(alvo, dono, 0, true)
		if captura == null:
			return null
		registro = {"captura": captura, "campos": {}}
		_por_alvo[id] = registro
	(registro["campos"] as Dictionary)[campo] = true
	return captura


static func soltar(id: int, campo: int, impulso: Vector3) -> void:
	if not _por_alvo.has(id):
		return
	var registro: Dictionary = _por_alvo[id]
	var campos: Dictionary = registro["campos"]
	campos.erase(campo)
	if not campos.is_empty():
		return
	_por_alvo.erase(id)
	var captura: Variant = registro.get("captura")
	if is_instance_valid(captura):
		captura.soltar(impulso)
