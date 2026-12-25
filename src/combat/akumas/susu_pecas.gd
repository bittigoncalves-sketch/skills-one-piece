extends RefCounted
## Peças do kit Susu Susu de 19/12 (`remaster/0.1/susu_susu/novo_kit`): corvo montável, lança, fumaça, espinhos, marca.
## Só as MALHAS do GLB do Codex; quem move é o golpe. Frente das peças: +Z. Sem o GLB (fora do git) os golpes ferem sem desenhar.

const CENA := "res://assets/models/frutas_codex/susu_susu.glb"
const ASA_JUNTA := Vector3(0.092, 0.055, 0.084)      # onde a asa prende no corpo (lado +X)
const ASA_COTOVELO := Vector3(0.283, 0.0, 0.041)     # onde a ponta prende na asa

static var _malhas := {}
static var _lido := false


static func _carregar() -> void:
	if _lido or not ResourceLoader.exists(CENA):
		return
	_lido = true
	var cena: Node = (load(CENA) as PackedScene).instantiate()
	for m: MeshInstance3D in cena.find_children("*", "MeshInstance3D", true, false):
		_malhas[str(m.name)] = m.mesh
	cena.free()


static func peca(nome: String, pai: Node3D, escala := 1.0) -> MeshInstance3D:
	_carregar()
	var m := MeshInstance3D.new()
	m.mesh = _malhas.get(nome)
	m.scale = Vector3.ONE * escala
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(m)
	return m


## Um corvo: corpo + duas asas de dois segmentos. `bater(corvo, fase)` anima.
static func corvo(pai: Node3D, escala := 1.0) -> Node3D:
	var ave := Node3D.new()
	pai.add_child(ave)
	ave.top_level = true
	ave.scale = Vector3.ONE * escala
	peca("Z | Corvo 01", ave)
	for k: int in [-1, 1]:                       # -1 = D, 1 = E no espelho do Blender
		var lado := "D" if k == 1 else "E"
		var junta := Node3D.new()
		junta.name = "Asa" + lado
		junta.position = Vector3(ASA_JUNTA.x * k, ASA_JUNTA.y, ASA_JUNTA.z)
		ave.add_child(junta)
		peca("Z | Asa 01 %s 0" % lado, junta)
		var ponta := Node3D.new()
		ponta.name = "Ponta"
		ponta.position = Vector3(ASA_COTOVELO.x * k, ASA_COTOVELO.y, ASA_COTOVELO.z)
		junta.add_child(ponta)
		peca("Z | Asa 01 %s 1" % lado, ponta)
	return ave


static func bater(ave: Node3D, fase: float) -> void:
	var sobe := 0.28 + 0.6 * sin(fase)
	for k: int in [-1, 1]:
		var junta := ave.get_node_or_null("Asa" + ("D" if k == 1 else "E")) as Node3D
		if junta == null:
			continue
		junta.rotation.z = sobe * k
		(junta.get_node("Ponta") as Node3D).rotation.z = (0.2 + 0.68 * sin(fase - 0.92)) * 0.6 * k
