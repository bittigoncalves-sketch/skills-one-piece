extends SceneTree
## Exercita o movimento real de MoradorDaDawn contra uma borda de um bloco.

func _init() -> void:
	_rodar.call_deferred()

func _caixa(mundo: Node3D, centro: Vector3, tamanho: Vector3) -> void:
	var corpo := StaticBody3D.new()
	var colisao := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = tamanho
	colisao.shape = forma
	corpo.add_child(colisao)
	corpo.position = centro
	mundo.add_child(corpo)

func _caso(mundo: Node3D, x: float, ajuda: bool) -> Vector3:
	EscaladaDeMob.ligada = ajuda
	_caixa(mundo, Vector3(x, 0.44, -5.0), Vector3(5, 0.88, 6))
	var morador := MoradorDaDawn.new()
	mundo.add_child(morador)
	morador.global_position = Vector3(x, 0.05, 0)
	morador.set("_espera", 0.0)
	morador.set("_destino", Vector3(x, 0, -6))
	for i in 200:
		await physics_frame
	var pos := morador.global_position
	morador.queue_free()
	return pos

## Buraco de dois blocos de largura e um de profundidade, cercado nos quatro lados.
func _buraco(mundo: Node3D, x: float, ajuda: bool) -> Vector3:
	EscaladaDeMob.ligada = ajuda
	_caixa(mundo, Vector3(x, 0.44, -3.44), Vector3(8, 0.88, 5.12))
	_caixa(mundo, Vector3(x, 0.44, 3.44), Vector3(8, 0.88, 5.12))
	_caixa(mundo, Vector3(x - 2.44, 0.44, 0), Vector3(3.12, 0.88, 1.76))
	_caixa(mundo, Vector3(x + 2.44, 0.44, 0), Vector3(3.12, 0.88, 1.76))
	var morador := MoradorDaDawn.new()
	mundo.add_child(morador)
	morador.global_position = Vector3(x, 0.05, 0)
	morador.set("_espera", 0.0)
	morador.set("_destino", Vector3(x, 0, -4))
	for i in 200:
		await physics_frame
	var pos := morador.global_position
	morador.queue_free()
	return pos

func _rodar() -> void:
	await process_frame
	var mundo := Node3D.new()
	root.add_child(mundo)
	_caixa(mundo, Vector3(0, -0.5, 0), Vector3(50, 1, 30))
	var sem: Vector3 = await _caso(mundo, -10.0, false)
	var com: Vector3 = await _caso(mundo, 10.0, true)
	var preso: Vector3 = await _buraco(mundo, -20.0, false)
	var saiu: Vector3 = await _buraco(mundo, 20.0, true)
	EscaladaDeMob.ligada = true
	var passou := sem.z > -2.1 and com.z < -2.5 and com.y > 0.7 and preso.z > -1.0 and saiu.z < -1.2 and saiu.y > 0.7
	print("MORADOR_DAWN_SOBE: sem=%s com=%s buraco_sem=%s buraco_com=%s %s" % [sem, com, preso, saiu, "OK" if passou else "FALHOU"])
	quit(0 if passou else 1)
