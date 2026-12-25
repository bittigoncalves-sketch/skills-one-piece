extends SceneTree
## Recepção de golpe (22/12/2026): paralisia, prazo, chefe com imunidade, tranco que volta ao reto, limpeza.
## Uso: tools/dev_tests/godot_seguro.sh -s res://tools/dev_tests/test_reacao_de_golpe.gd

var falhas := 0

func ok(c: bool, o_que: String) -> void:
	print(("  ok    " if c else "  FALHA ") + o_que)
	if not c:
		falhas += 1

func _quadros(n: int) -> void:
	for i in n:
		await physics_frame

class Alvo extends Node3D:
	var ficha := {}
	var cortes := 0
	func ao_paralisar(_s: float) -> void:
		cortes += 1

func _novo(chefe: bool) -> Alvo:
	var a := Alvo.new()
	a.ficha = {"chefe": chefe}
	var m := Node3D.new()
	m.name = "Modelo"
	m.rotation.y = PI
	m.scale = Vector3.ONE * 1.5
	var mi := MeshInstance3D.new()
	mi.mesh = BoxMesh.new()
	m.add_child(mi)
	a.add_child(m)
	root.add_child(a)
	return a

func _init() -> void:
	await process_frame
	var tps := Engine.physics_ticks_per_second
	var a := _novo(false)
	var m := a.get_node("Modelo") as Node3D
	var giro := m.quaternion
	ok(not ReacaoDeGolpe.paralisado(a), "parado, sem paralisia")
	ReacaoDeGolpe.ao_ferir(a, m, Vector3(0, 0, -2), Vector3(0, 0, 9))
	ok(ReacaoDeGolpe.paralisado(a), "o golpe paralisa")
	ok(a.cortes == 1, "o corpo é avisado para cortar o golpe em preparo")
	ok((m.get_child(0) as MeshInstance3D).material_overlay != null, "piscada vermelha aplicada")
	var pico := 0.0
	for i in 20:
		await physics_frame
		pico = maxf(pico, ReacaoDeGolpe.angulo(a))
	ok(pico > 0.2, "o modelo tomba (%.1f°)" % rad_to_deg(pico))
	await _quadros(int(tps * 1.2))
	ok(not ReacaoDeGolpe.paralisado(a), "a paralisia acaba sozinha")
	ok(m.quaternion.angle_to(giro) < 0.001 and m.scale.is_equal_approx(Vector3.ONE * 1.5), "volta ao giro e à escala de origem")
	ok((m.get_child(0) as MeshInstance3D).material_overlay == null, "a piscada some")
	ReacaoDeGolpe.paralisar(a, 2.0)
	ReacaoDeGolpe.paralisar_por_dano(a)
	await _quadros(int(tps * 1.5))
	ok(ReacaoDeGolpe.paralisado(a), "um golpe curto não encurta a trava longa de uma habilidade")
	ReacaoDeGolpe.tranco(a, m, Vector3(0, 0, -2))
	await _quadros(4)
	ReacaoDeGolpe.limpar(a)
	ok(not ReacaoDeGolpe.paralisado(a) and m.quaternion.angle_to(giro) < 0.001, "limpar solta e endireita (morte/renascer)")
	var c := _novo(true)
	ReacaoDeGolpe.paralisar_por_dano(c)
	ok(ReacaoDeGolpe.paralisado(c), "chefe também trava")
	await _quadros(int(tps * 0.5))
	ok(not ReacaoDeGolpe.paralisado(c), "mas a trava dele é curta")
	ReacaoDeGolpe.paralisar_por_dano(c)
	ok(not ReacaoDeGolpe.paralisado(c), "e há imunidade em seguida (sem trava infinita)")
	await _quadros(int(tps * 2.0))
	ReacaoDeGolpe.paralisar_por_dano(c)
	ok(ReacaoDeGolpe.paralisado(c), "passada a imunidade, trava de novo")
	ReacaoDeGolpe.limpar(c)
	ReacaoDeGolpe.paralisar(c, 3.0)
	ok(ReacaoDeGolpe.paralisado(c), "a trava pedida por habilidade vale inteira no chefe")
	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)
