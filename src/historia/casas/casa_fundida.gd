class_name CasaFundida
extends RefCounted
## CASA FUNDIDA (19/12/2026, pedido do dono: FPS caía nas vilas). Cada casa são 13–25 peças (folhas que abrem), 23–36 chamadas de desenho,
## repetidas nas sombras. Enquanto nada está aberto, desenha-se UMA malha com uma superfície por material — mesma geometria e materiais, sem
## diferença visual; casas do mesmo modelo dividem a malha (o motor as instancia juntas). O `CasasInterativas` acorda as peças quando alguém
## chega a uma porta ou janela. A tampa do baú fica de fora (é animada à parte).
static var _malhas := {}             # id do modelo → ArrayMesh

var no: MeshInstance3D               # a malha única (filha do modelo)
var pecas: Array[MeshInstance3D] = []
var folhas: Array = []               # as folhas desta casa (dicionários do `CasasInterativas`)
var detalhada := true


static func montar(modelo: Node3D, id_modelo: String, folhas_da_casa: Array) -> CasaFundida:
	var casa := CasaFundida.new()
	casa.folhas = folhas_da_casa
	for m: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		var nome := String(m.name)
		if m.visible and m.mesh != null and m.skin == null and not nome.begins_with("BauTampa") and nome != "CasaFundida":
			casa.pecas.append(m)
	if casa.pecas.size() < 2:
		return null
	if not _malhas.has(id_modelo):
		_malhas[id_modelo] = _fundir(modelo, casa.pecas)
	casa.no = MeshInstance3D.new()
	casa.no.name = "CasaFundida"
	casa.no.mesh = _malhas[id_modelo]
	casa.no.cast_shadow = casa.pecas[0].cast_shadow
	casa.no.visible = false
	modelo.add_child(casa.no)
	return casa


static func _fundir(modelo: Node3D, pecas: Array[MeshInstance3D]) -> ArrayMesh:
	var por_material := {}
	for m in pecas:
		var t := Transform3D.IDENTITY                     # da peça até o modelo (vale fora da árvore também)
		var n: Node = m
		while n != modelo:
			t = (n as Node3D).transform * t
			n = n.get_parent()
		for s in m.mesh.get_surface_count():
			var mat := m.get_active_material(s)
			if not por_material.has(mat):
				por_material[mat] = SurfaceTool.new()
			(por_material[mat] as SurfaceTool).append_from(m.mesh, s, t)
	var malha := ArrayMesh.new()
	for mat: Material in por_material:
		(por_material[mat] as SurfaceTool).commit(malha)
		malha.surface_set_material(malha.get_surface_count() - 1, mat)
	return malha


## Algo aberto ou abrindo pede as peças; tudo fechado volta à malha única.
func atualizar() -> void:
	if not is_instance_valid(no):
		return
	var quer := folhas.any(func(f: Dictionary) -> bool: return float(f["t"]) > 0.0 or float(f["alvo"]) > 0.0)
	if quer == detalhada:
		return
	detalhada = quer
	no.visible = not quer
	for p in pecas:
		if is_instance_valid(p):
			p.visible = quer
