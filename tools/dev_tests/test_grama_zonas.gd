extends SceneTree
## Zonas de grama: sem, curta, normal e alta aparecem em proporções úteis e são fixas no mundo (18/12/2026).
func _init() -> void:
	var G: GDScript = load("res://src/voxel/grama/grama_interativa.gd")
	var n := [0, 0, 0, 0]
	var total := 0
	for x in range(-600, 600, 3):
		for z in range(-600, 600, 3):
			n[G.zona(x, z)] += 1
			total += 1
	var f := n.map(func(v: int) -> float: return snappedf(100.0 * v / total, 0.1))
	print("zonas %% sem/curta/normal/alta = ", f)
	var falhas := 0
	for c in [["sem", f[0], 6.0, 22.0], ["curta", f[1], 8.0, 28.0], ["normal", f[2], 35.0, 70.0], ["alta", f[3], 7.0, 25.0]]:
		if c[1] < c[2] or c[1] > c[3]:
			falhas += 1
			print("FALHA ", c[0], " ", c[1], "%")
	if G.zona(123.0, -45.0) != G.zona(123.0, -45.0):
		falhas += 1
	print("GRAMA_ZONAS falhas=%d" % falhas)
	quit(1 if falhas else 0)
