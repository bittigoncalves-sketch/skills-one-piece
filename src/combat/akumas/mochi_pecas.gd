extends RefCounted
## Peças do kit Mochi de 19/12 (`remaster/0.1/mochi_mochi/novo_kit`): só as MALHAS do GLB do Codex; quem move é o golpe.
## Punhos apontam +Z; "Massa elástica" é um cilindro de comprimento 1 no eixo Y. Sem o GLB (fora do git) os golpes ferem sem desenhar.

const CENA := "res://assets/models/frutas_codex/mochi_mochi.glb"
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
	m.mesh = _malhas.get(nome.replace(".", "_"), _malhas.get(nome))
	m.scale = Vector3.ONE * escala
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(m)
	return m
