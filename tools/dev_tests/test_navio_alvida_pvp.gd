extends SceneTree
## NAVIO DA ALVIDA PARA PVP (09/12/2026: "muito pequeno… pelo menos o dobro e com a colisão consertada"). No MAPA REAL confere: (1) o tamanho 2× (93 m), (2) o convés
## ANDÁVEL por raios (a colisão tem que cobrir o convés na altura certa e não deixar buraco), (3) o jogador em pé em vários pontos do convés não cai nem atravessa,
#Convés do modelo: y=8,8 (local) → ×2 = 17,6 acima da quilha; quilha em −0,65 − 2×3,52.
var _ok_n := 0
var _falhas := 0
const ID := "mpi_ilha_acampamento_pirata_navio_alvida"
const AGUA := -0.65
const ESCALA := 2.0

func _ok(c: bool, msg: String) -> void:
	if c:
		_ok_n += 1
		print("PASS ", msg)
	else:
		_falhas += 1
		print("FAIL ", msg)

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func _init() -> void:
	rodar.call_deferred()

func raio(de: Vector3, ate: Vector3, excluir: Array[RID] = []) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(de, ate, 1, excluir)
	return get_root().get_world_3d().direct_space_state.intersect_ray(q)

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://test_navio_alvida_pvp.json")
	get_root().get_node("GameFlow").start_story()
	await quadros(450)
	var j = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	var navio := current_scene.find_child(ID, true, false) as Node3D
	_ok(navio != null, "o navio da Alvida está no mapa")
	if navio == null:
		quit(1)
		return
	var c: Vector3 = navio.global_position
	var quilha := AGUA - ESCALA * 3.52
	var conves_y := quilha + ESCALA * 8.8
	# (1) tamanho: o corpo estático carrega a malha escalada; mede pelos raios de ponta a ponta no eixo do comprimento (rotação 90°: comprimento ao longo de X)
	var proa := Vector3.INF
	var popa := Vector3.INF
	for sinal in [1.0, -1.0]:
		var h := raio(Vector3(c.x + sinal * 70.0, conves_y + 1.0, c.z), Vector3(c.x, conves_y + 1.0, c.z))
		if not h.is_empty():
			if sinal > 0:
				proa = h.position
			else:
				popa = h.position
	var comprimento := proa.distance_to(popa) if proa != Vector3.INF and popa != Vector3.INF else 0.0
	_ok(comprimento > 60.0, "casco medido por raios na altura do convés = %.1f m (>60; era ~33: o navio inteiro, com gurupés, passou de 46 para 93 m)" % comprimento)
	# (2) convés: grade de raios de cima; a maior parte tem que bater no nível do convés (±0,35 m) — a faixa central do navio é convés livre
	var no_nivel := 0
	var buracos := 0
	var total := 0
	for dx in range(-30, 31, 3):
		for dz in range(-5, 6, 2):
			total += 1
			var h := raio(Vector3(c.x + dx, conves_y + 20.0, c.z + dz), Vector3(c.x + dx, conves_y - 20.0, c.z + dz))
			if h.is_empty():
				buracos += 1
			elif absf(h.position.y - conves_y) < 0.35:
				no_nivel += 1
	print("INFO convés: %d/%d raios no nível, %d sem colisão" % [no_nivel, total, buracos])
	_ok(no_nivel >= total * 0.35, "a faixa central tem convés andável na altura certa (%d de %d)" % [no_nivel, total])
	_ok(buracos <= total * 0.15, "poucos buracos na colisão da faixa central (%d de %d)" % [buracos, total])
	# (3) jogador em pé em até 10 pontos de convés LIVRES espalhados pelo navio (onde o raio bateu no nível) — não cai e não afunda
	var niveis: Array[Vector3] = []
	for dx in range(-30, 31, 3):
		for dz in range(-5, 6, 2):
			var h := raio(Vector3(c.x + dx, conves_y + 20.0, c.z + dz), Vector3(c.x + dx, conves_y - 20.0, c.z + dz))
			if not h.is_empty() and absf(h.position.y - conves_y) < 0.35:
				niveis.append(h.position)
	var pontos: Array[Vector3] = []
	var passo_amostra := maxi(1, niveis.size() / 10)
	for i in range(0, niveis.size(), passo_amostra):
		pontos.append(niveis[i])
	_ok(pontos.size() >= 3, "achou ≥3 pontos de convés livre para testar (%d)" % pontos.size())
	var caiu := 0
	for ponto in pontos:
		j.global_position = ponto + Vector3(0, 2.0, 0)
		j.velocity = Vector3.ZERO
		await quadros(90)
		var y_pes: float = j.global_position.y - 0.8
		if y_pes < conves_y - 0.6 or y_pes > conves_y + 1.2:
			caiu += 1
			print("INFO ponto %s: pés em y %.2f (convés %.2f)" % [str(ponto), y_pes, conves_y])
	_ok(caiu == 0, "em todos os pontos testados o jogador fica em pé sobre o convés (falhas %d)" % caiu)
	print("NAVIO_ALVIDA_PVP %d conferem | %d divergem" % [_ok_n, _falhas])
	quit(1 if _falhas else 0)
