extends SceneTree
## B16 (05/12/2026, jogadores de teste: "cabelo do jogador bugando, fica meio que piscando"). Mede, para cada cabelo da personalização,
## quanta área de triângulo do cabelo fica COPLANAR (≤ 2 mm) a uma face da cabeça (cubo .48 com a base no nó Head) — z-fighting = pisca.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/medir_cabelo_zfight.gd
const Catalogo := preload("res://src/player/aparencia_historia.gd")
const TOL := 0.002
const Detalhes := preload("res://src/player/detalhes_historia.gd")
const SEM_FOLGA := false            # true = mede sem o ajuste (prova de que a medida acha o defeito: 13 cabelos)


func _init() -> void:
	var total_ruins := 0
	var ids: Array = []
	for f in DirAccess.get_files_at("res://assets/models/cabelos/"):
		if f.ends_with(".glb"):
			ids.append(f.get_basename())
	for id in ids:
		var cena := load("res://assets/models/cabelos/%s.glb" % id) as PackedScene
		var c := cena.instantiate() as Node3D
		var base: Transform3D = Detalhes.transformacao_do_cabelo()
		c.transform = base
		if not SEM_FOLGA:
			Detalhes.afastar_da_cabeca(c)            # o MESMO ajuste do jogo
		var area := 0.0
		for mi in c.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			if m.mesh == null: continue
			var t := base * _ate(m, c)
			var f := m.mesh.get_faces()
			for i in range(0, f.size(), 3):
				var a := t * f[i]; var b := t * f[i + 1]; var d := t * f[i + 2]
				if _na_face_da_cabeca(a, b, d):
					area += (b - a).cross(d - a).length() * 0.5
		c.free()
		var ruim := area > 0.0005
		if ruim: total_ruins += 1
		print("%s %-40s área coplanar à cabeça: %.4f m²" % ["RUIM" if ruim else "ok  ", id, area])
	print("\nCABELOS_COPLANARES %d" % total_ruins)
	quit(1 if total_ruins > 0 else 0)


func _ate(no: Node3D, raiz: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n: Node = no
	while n != null and n != raiz:
		if n is Node3D: t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


## Os 3 vértices numa mesma face do cubo da cabeça (x=±.24, z=±.24, y=0 ou .48), dentro do quadrado da face.
func _na_face_da_cabeca(a: Vector3, b: Vector3, d: Vector3) -> bool:
	for eixo in 3:
		for valor in ([-.24, .24] if eixo != 1 else [0.0, .48]):
			if absf(a[eixo] - valor) <= TOL and absf(b[eixo] - valor) <= TOL and absf(d[eixo] - valor) <= TOL:
				var dentro := true
				for p in [a, b, d]:
					for o in 3:
						if o == eixo: continue
						var lo := 0.0 if o == 1 else -.24
						var hi := .48 if o == 1 else .24
						if p[o] < lo - TOL or p[o] > hi + TOL: dentro = false
				if dentro: return true
	return false
