extends SceneTree
## Mar por horário (17/12/2026): altura e rapidez seguem o ciclo, sem salto, e a física dos barcos lê o mesmo mar.
var falhas := 0

func ok(c: bool, m: String) -> void:
	print(("  ✅ " if c else "  ❌ ") + m)
	if not c: falhas += 1

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n: await physics_frame

func rodar() -> void:
	var O: GDScript = load("res://src/world/oceano_historia.gd")
	ok(O.ondas_na_hora(6.0).x < O.ondas_na_hora(12.0).x and O.ondas_na_hora(12.0).x < O.ondas_na_hora(21.0).x, "calmo ao amanhecer, médio ao meio-dia, agitado à noite")
	ok(O.ondas_na_hora(0.0) == O.ondas_na_hora(24.0), "meia-noite sem degrau")
	for h in 241:
		var alt: float = 0.65 * O.ondas_na_hora(h * 0.1).x
		if alt * 0.396 >= 0.62:
			ok(false, "a arrebentação não cobre a praia às %.1f h" % (h * 0.1))
	var ciclo := CicloDiaNoite.new()
	root.add_child(ciclo)
	ciclo.pausado = true
	ciclo.hora = 6.0
	var mar: Node3D = O.new()
	root.add_child(mar)
	mar.configurar({"pecas": [{"id": "baseplate", "tipo": "caixa", "posicao": Vector3.ZERO, "tamanho": Vector3(40, 1, 40), "rotacao_graus": Vector3.ZERO}]})
	var amplitude := func() -> float:
		var menor := INF
		var maior := -INF
		for i in 400:
			var h: float = mar.superficie_em(300.0 + i * 0.7, 0.0)
			menor = minf(menor, h)
			maior = maxf(maior, h)
		return maior - menor
	await quadros(3)
	var calmo: float = amplitude.call()
	ciclo.hora = 21.0
	await quadros(3)
	ok(amplitude.call() < calmo * 1.2, "a hora salta, o mar não estala")
	await quadros(60 * 8)
	var agitado: float = amplitude.call()
	ok(agitado > calmo * 2.5, "à noite o mar do barco cresce (%.2f m → %.2f m)" % [calmo, agitado])
	ok(is_equal_approx(float(mar.material.get_shader_parameter("altura_ondas")), 0.65 * O.ondas_na_hora(21.0).x), "o desenho usa a mesma altura")
	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)
