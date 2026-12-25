extends StaticBody3D
## TÚMULO de quem se perdeu numa crise: base, lápide com o topo em degraus e flores, em blocos. Montado em código (12 caixas, sem textura).
const PEDRA := Color(0.62, 0.63, 0.66)
const PEDRA_ESCURA := Color(0.42, 0.43, 0.47)
const TERRA := Color(0.36, 0.25, 0.16)
const FLORES := [Color(0.97, 0.95, 0.9), Color(0.95, 0.8, 0.35), Color(0.75, 0.6, 0.9)]


func _init(nome := "") -> void:
	name = "Tumulo"
	collision_layer = 1
	collision_mask = 0
	_caixa(Vector3(1.3, 0.16, 2.1), Vector3(0, 0.08, 0.35), TERRA)
	_caixa(Vector3(1.5, 0.22, 0.6), Vector3(0, 0.11, -0.75), PEDRA_ESCURA)
	_caixa(Vector3(1.1, 1.1, 0.28), Vector3(0, 0.77, -0.75), PEDRA)
	_caixa(Vector3(0.8, 0.16, 0.28), Vector3(0, 1.4, -0.75), PEDRA)
	_caixa(Vector3(0.7, 0.06, 0.04), Vector3(0, 0.62, -0.6), PEDRA_ESCURA)
	for i in 6:
		var p := Vector3(-0.45 + 0.3 * (i % 4), 0.0, 1.0 - 0.35 * (i / 4))
		_caixa(Vector3(0.05, 0.3, 0.05), p + Vector3(0, 0.3, 0), Color(0.25, 0.5, 0.25))
		_caixa(Vector3(0.16, 0.14, 0.16), p + Vector3(0, 0.5, 0), FLORES[i % 3])
	if not nome.is_empty():
		var l := Label3D.new()
		l.text = nome
		l.font_size = 48
		l.pixel_size = 0.005
		l.outline_size = 0
		l.modulate = Color(0.15, 0.15, 0.18)
		l.position = Vector3(0, 0.95, -0.6)
		add_child(l)
	var c := CollisionShape3D.new()
	var f := BoxShape3D.new()
	f.size = Vector3(1.5, 1.5, 0.6)
	c.shape = f
	c.position = Vector3(0, 0.75, -0.75)
	add_child(c)


## Onde o NPC `tipo` ficava no mapa (null = ele não está neste mapa).
static func lugar(pecas: Array, bib: BibliotecaDeModelos, tipo: String) -> Variant:
	for p: Dictionary in pecas:
		if bib != null and str(p.get("tipo", "")) == "modelo" and bib.tem(str(p.get("modelo", ""))) and bib.comportamento_do_modelo(p["modelo"]) == tipo:
			return Transform3D(Basis(Vector3.UP, deg_to_rad((p["rotacao_graus"] as Vector3).y)), NinhoDeInimigo.pe_da_peca(p))
	return null


func _caixa(tamanho: Vector3, onde: Vector3, cor: Color) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = tamanho
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.roughness = 1.0
	b.material = mat
	m.mesh = b
	m.position = onde
	add_child(m)
