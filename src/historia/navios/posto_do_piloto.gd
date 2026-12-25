extends RefCounted
## ONDE O PILOTO FICA (18/12/2026, pedido do dono: "na parte traseira superior, basicamente em cima da cabine do capitão"). Procura no próprio
## desenho do casco o piso plano MAIS ALTO da popa (+Z), com espaço para ficar de pé; sem um, fica no leme de sempre. Só o corpo de quem dirige usa
## este ponto: embarcar, sair e espalhar a tripulação continuam no `leme`.

const PASSO := 0.45            # m entre as amostras
const APOIO := 0.8             # m em volta que precisa ser piso na mesma altura (amurada, mastro e verga não passam)
const DEGRAU := 0.2
const PE_DIREITO := 2.0
const ALTURA_MAXIMA := 8.0     # m acima do convés: mais que isso é gávea, não cabine
const POPA := Vector2(0.18, 0.47)     # fração do comprimento, do meio para trás


## `raiz` é o nó `visual` do barco; o resultado está no espaço dele. `leme` = ponto de reserva.
static func achar(raiz: Node3D, tamanho: Vector3, conves: float, leme: Vector3) -> Vector3:
	var faces := PackedVector3Array()
	for no in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := no as MeshInstance3D
		if mi.mesh == null:
			continue
		var t := Transform3D.IDENTITY
		var atual: Node3D = mi
		while atual != null and atual != raiz:
			t = atual.transform * t
			atual = atual.get_parent() as Node3D
		for v in mi.mesh.get_faces():
			faces.append(t * v)
	if faces.is_empty():
		return leme
	var forma := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = faces
	forma.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var tri := forma.generate_triangle_mesh()
	if tri == null:
		return leme
	var melhor := Vector3.INF
	var z := tamanho.z * POPA.x
	while z <= tamanho.z * POPA.y:
		for x: float in [0.0, -PASSO, PASSO]:
			var p := _piso_mais_alto(tri, x, z, conves, conves + ALTURA_MAXIMA)
			# o mais alto vence; na mesma altura, o mais central e o mais à ré
			if p != Vector3.INF and (melhor == Vector3.INF or p.y > melhor.y + DEGRAU or (p.y > melhor.y - DEGRAU and absf(p.x) <= absf(melhor.x) and p.z > melhor.z)):
				melhor = p
		z += PASSO
	return melhor if melhor != Vector3.INF and melhor.y > leme.y + 0.6 else leme


static func _piso_mais_alto(tri: TriangleMesh, x: float, z: float, de: float, ate: float) -> Vector3:
	var y := ate + 0.01
	for i in 12:        # descendo camada por camada
		var h := tri.intersect_ray(Vector3(x, y, z), Vector3.DOWN)
		if h.is_empty():
			return Vector3.INF
		var p: Vector3 = h["position"]
		if p.y < de - DEGRAU:
			return Vector3.INF
		if _serve(tri, p):
			return p
		y = p.y - 0.05
	return Vector3.INF


static func _serve(tri: TriangleMesh, p: Vector3) -> bool:
	if not tri.intersect_segment(p + Vector3.UP * 0.15, p + Vector3.UP * PE_DIREITO).is_empty():
		return false
	for d: Vector3 in [Vector3(APOIO, 0, 0), Vector3(-APOIO, 0, 0), Vector3(0, 0, APOIO), Vector3(0, 0, -APOIO)]:
		if tri.intersect_segment(p + d + Vector3.UP * DEGRAU, p + d + Vector3.DOWN * DEGRAU).is_empty():
			return false
	return true
