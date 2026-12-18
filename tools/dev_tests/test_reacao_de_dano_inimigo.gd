extends SceneTree
## Recepção de dano do inimigo do Modo História (06/12/2026, dono: "os inimigos não fazem a pose de recepção de dano"): o corpo inclina para o lado do golpe e
## volta. Também mede o recuo dos golpes da Moku (dono: "o knockback se demonstrou insuficiente").
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_reacao_de_dano_inimigo.gd
var total := 0
var falhas := 0

func _init() -> void:
	rodar.call_deferred()

func ok(c: bool, m: String) -> void:
	total += 1
	falhas += 0 if c else 1
	print(("  ✅ " if c else "  ❌ ") + m)

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func rodar() -> void:
	await process_frame
	var raiz := Node3D.new()
	root.add_child(raiz)
	var chao := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(200, 1, 200)
	cs.shape = caixa
	chao.add_child(cs)
	chao.position.y = -0.5
	raiz.add_child(chao)
	var p := PersonagemMinePiece.new()
	p.montar(DadosEastBlue.ficha("arlong"), "mp_arlong")
	raiz.add_child(p)
	p.global_position = Vector3(0, 0.1, 0)
	await quadros(30)
	ok(p.angulo_da_reacao() < 0.001, "parado, o corpo está reto")
	var x0 := p.global_position.x
	p.take_damage(5.0, Vector3(-2, 0, 0), Vector3(10, 0, 0), 0.3)
	var maximo := 0.0
	var recuo := 0.0
	for i in 40:
		await physics_frame
		maximo = maxf(maximo, p.angulo_da_reacao())
		recuo = maxf(recuo, p.global_position.x - x0)
	ok(maximo > 0.25, "levar dano INCLINA o corpo (%.0f°)" % rad_to_deg(maximo))
	await quadros(40)
	ok(p.angulo_da_reacao() < 0.001, "e ele volta ao reto (%.1f°)" % rad_to_deg(p.angulo_da_reacao()))
	# golpe da Moku: Z lança 17 m/s num inimigo comum (o Arlong tem 50 % de resistência a empurrão, de propósito)
	p.ficha["resistencia_a_empurrao"] = 0.0
	await quadros(30)
	x0 = p.global_position.x
	p.take_damage(5.0, Vector3(-2, 0, 0), Vector3(MokuRegras.Z_EMPURRAO, MokuRegras.Z_ELEVA, 0), 0.3)
	recuo = 0.0
	for i in 90:
		await physics_frame
		recuo = maxf(recuo, p.global_position.x - x0)
	ok(recuo > 4.0, "o Z da Moku lança o inimigo para longe (%.1f m; antes ~1,7 m)" % recuo)
	print("%d/%d" % [total - falhas, total])
	quit(1 if falhas > 0 else 0)
