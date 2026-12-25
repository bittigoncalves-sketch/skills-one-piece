extends SceneTree
## Exporta as duas camadas e todas as juntas usadas na forma J do jogo.

func _init() -> void:
	_exportar.call_deferred()

func _donos(no: Node, raiz: Node) -> void:
	for filho in no.get_children():
		filho.owner = raiz
		_donos(filho, raiz)

func _exportar() -> void:
	var classe = load("res://src/minecraft/forma_zoan.gd")
	var raiz := Node3D.new()
	var forma: Node3D = classe.new()
	var k := 0.88 / 16.0 * 0.9375
	forma.set("_k", k)
	raiz.add_child(forma)
	forma._construir("uo_uo_seiryu")
	# Mesmo giro e deslocamento vertical aplicados por FormaZoan._seguir.
	forma.transform = Transform3D(Basis(Vector3.UP, PI), Vector3.UP * 24.0 * k)
	root.add_child(raiz)
	_donos(raiz, raiz)
	var documento := GLTFDocument.new()
	var estado := GLTFState.new()
	var resultado := documento.append_from_scene(raiz, estado)
	if resultado == OK:
		resultado = documento.write_to_filesystem(estado, "res://remaster/0.1/uo_uo_seiryu/seiryu_forma_completa.glb")
	print("SEIRYU_FORMA_COMPLETA meshes=", raiz.find_children("*", "MeshInstance3D", true, false).size(), " status=", resultado)
	quit(0 if resultado == OK else 1)
