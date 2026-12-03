extends SceneTree
## Mede a PASSAGEM do jogador dentro das casas da vila (27/11/2026): grade de 0,2 m, cápsula real (r 0,5 · h 1,6) contra a colisão do GLB, flood fill a partir da porta
## (térreo) e do patamar da escada (andar de cima). Mostra um mapa ASCII e lista os móveis cujo entorno não é alcançável.
##   godot --headless --path . --script tools/dev_tests/test_passagem_casas.gd [-- id1 id2]
## '#' bloqueado · '.' livre e alcançado · 'o' livre mas ILHADO · letras: C cadeira, B cama, X baú, M mesa/outros (marcadores)
const R := 0.5
const H := 1.6
const PASSO := 0.2
const FOLGA := 0.05
## Distância máxima, do marcador (centro do móvel) até uma célula ALCANÇADA, para o móvel contar como acessível (meia-dimensão do móvel + 0,5 do raio do jogador + folga).
const ALCANCE_POR_TIPO := {"Cama": 1.9, "Mesa": 1.8, "Cadeira": 2.0, "Bau": 1.4, "Estante": 1.6, "Forja": 2.0, "Fogao": 1.7, "Bigorna": 1.4, "Balcao": 2.6, "Escada": 1.2}
const CASAS := ["vila_casa_pequena", "vila_casa_media", "vila_casa_sobrado", "vila_estalagem", "vila_ferraria"]
var falhas := 0
var bolsoes := 0


func _initialize() -> void:
	_rodar.call_deferred()


func _livre(espaco: PhysicsDirectSpaceState3D, forma: Shape3D, x: float, y_chao: float, z: float) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = forma
	q.transform.origin = Vector3(x, y_chao + FOLGA + H * 0.5, z)
	q.collision_mask = 1
	return espaco.intersect_shape(q, 1).is_empty()


func _rodar() -> void:
	var ids: Array = OS.get_cmdline_user_args() if not OS.get_cmdline_user_args().is_empty() else CASAS
	var bib := BibliotecaDeModelos.padrao()
	var mundo := Node3D.new()
	root.add_child(mundo)
	var forma := CapsuleShape3D.new()
	forma.radius = R
	forma.height = H
	var x_off := 0.0
	var pecas := {}
	for id: String in ids:
		var centro: Vector3 = bib.info(id)["centro"]
		var p := {"id": "m_" + id, "tipo": "modelo", "modelo": id, "posicao": Vector3(x_off, centro.y, 0), "tamanho": bib.tamanho_padrao(id), "rotacao_graus": Vector3.ZERO,
			"cor": Color.WHITE, "material": "liso", "colisao": true}
		MapaMontador.montar_peca(mundo, p)
		pecas[id] = x_off
		x_off += 60.0
	for i in 5:
		await physics_frame
	var espaco := mundo.get_world_3d().direct_space_state
	for id: String in ids:
		var ox: float = pecas[id]
		var modelo := mundo.find_child("m_" + id, true, false).get_node("Modelo") as Node3D
		var tam: Vector3 = bib.tamanho_padrao(id)
		var meio_x := tam.x * 0.5
		var meio_z := tam.z * 0.5
		# Andares: o térreo (PISO 0,3) e, se houver patamar de escada, o andar de cima
		var andares: Array = [{"nome": "térreo", "y": 0.3, "semente": null}]
		var marcadores: Array[Node3D] = []
		for n in modelo.find_children("*", "Node3D", true, false):
			var nome := String(n.name)
			for pref in ["Cama_", "Cadeira_", "Bau_", "Mesa_", "Estante_", "Fogao_", "Forja_", "Bigorna_", "Balcao_", "Lareira_", "Escada_"]:
				if nome.begins_with(pref):
					marcadores.append(n)
		var porta: Node3D = null
		for n in modelo.find_children("Porta_*", "Node3D", true, false):
			porta = n
		var semente_terreo := Vector3.ZERO
		if porta != null:
			semente_terreo = porta.global_position + Vector3(0.7, 0, -1.2)
		andares[0]["semente"] = semente_terreo
		for n in marcadores:
			if String(n.name).begins_with("Escada_t"):
				andares.append({"nome": "andar de cima", "y": n.global_position.y, "semente": n.global_position})
		print("\n=== %s (%.1f x %.1f m) ===" % [id, tam.x, tam.z])
		for andar: Dictionary in andares:
			var y: float = andar["y"]
			var nx := int(tam.x / PASSO) + 1
			var nz := int(tam.z / PASSO) + 1
			var x0 := ox - meio_x
			var z0 := -meio_z
			var livre := {}
			for i in nx:
				for k in nz:
					livre[Vector2i(i, k)] = _livre(espaco, forma, x0 + i * PASSO, y, z0 + k * PASSO)
			var sem: Vector3 = andar["semente"]
			var seed_c := Vector2i(roundi((sem.x - x0) / PASSO), roundi((sem.z - z0) / PASSO))
			# a semente pode cair num ponto bloqueado: procura o livre mais perto
			var melhor := Vector2i(-1, -1)
			var dmin := 1e9
			for c: Vector2i in livre:
				if livre[c] and c.distance_squared_to(seed_c) < dmin:
					dmin = c.distance_squared_to(seed_c)
					melhor = c
			var alcancado := {}
			if melhor.x >= 0 and dmin < 100:
				var fila: Array[Vector2i] = [melhor]
				alcancado[melhor] = true
				while not fila.is_empty():
					var c: Vector2i = fila.pop_back()
					for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
						var v := c + d
						if livre.get(v, false) and not alcancado.has(v):
							alcancado[v] = true
							fila.push_back(v)
			var total_livre := 0
			var ilhado := 0
			for c: Vector2i in livre:
				if livre[c]:
					total_livre += 1
					if not alcancado.has(c):
						ilhado += 1
			print("--- %s: %d células livres, %d alcançadas, %d ilhadas (semente %s) ---" % [andar["nome"], total_livre, alcancado.size(), ilhado, str(sem)])
			# Bolsões: componentes livres NÃO alcançados e que não tocam a borda da grade (= dentro da casa), com ≥ 4 células
			var visto := {}
			for c0: Vector2i in livre:
				if not livre[c0] or alcancado.has(c0) or visto.has(c0):
					continue
				var comp: Array[Vector2i] = [c0]
				var pilha: Array[Vector2i] = [c0]
				visto[c0] = true
				var toca_borda := false
				while not pilha.is_empty():
					var c: Vector2i = pilha.pop_back()
					if c.x <= 1 or c.y <= 1 or c.x >= nx - 2 or c.y >= nz - 2:
						toca_borda = true
					for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
						var v := c + d
						if livre.get(v, false) and not alcancado.has(v) and not visto.has(v):
							visto[v] = true
							comp.append(v)
							pilha.push_back(v)
				var soma := Vector2.ZERO
				for c: Vector2i in comp:
					soma += Vector2(x0 + c.x * PASSO - ox, z0 + c.y * PASSO)
				var cm := soma / maxf(comp.size(), 1)
				var minx := 9999
				var maxx := -9999
				var minz := 9999
				var maxz := -9999
				for c: Vector2i in comp:
					minx = mini(minx, c.x)
					maxx = maxi(maxx, c.x)
					minz = mini(minz, c.y)
					maxz = maxi(maxz, c.y)
				# tiras de 1-3 células (dentro de paredes finas, o trimesh deixa a cápsula "atravessar") não são espaço navegável
				var largo := (maxx - minx + 1) >= 4 and (maxz - minz + 1) >= 4
				# só conta o que está DENTRO das paredes (tamanho − beiral 2×0,9 − paredes 2×0,4): o lado de fora é sempre livre e ilhado
				var dentro := absf(cm.x) < (tam.x - 2.6) * 0.5 - 0.1 and absf(cm.y) < (tam.z - 2.6) * 0.5 - 0.1
				if not toca_borda and comp.size() >= 8 and dentro and largo:
					print("  BOLSAO: %d células (%.1f m²) centro local (x %.1f, z %.1f)" % [comp.size(), comp.size() * PASSO * PASSO, soma.x / comp.size(), soma.y / comp.size()])
					bolsoes += 1
			var mapa := {}
			for n in marcadores:
				if absf(n.global_position.y - (y if andar["nome"] == "térreo" else y)) < 1.0:
					var c := Vector2i(roundi((n.global_position.x - x0) / PASSO), roundi((n.global_position.z - z0) / PASSO))
					var nome := String(n.name)
					mapa[c] = "C" if nome.begins_with("Cadeira") else ("B" if nome.begins_with("Cama") else ("X" if nome.begins_with("Bau") else "M"))
			for k in nz:
				var linha := ""
				for i in nx:
					var c := Vector2i(i, k)
					if mapa.has(c):
						linha += mapa[c]
					elif not livre[c]:
						linha += "#"
					elif alcancado.has(c):
						linha += "."
					else:
						linha += "o"
				print(linha)
			# móveis cujo entorno (1,3 m) não tem célula alcançada
			for n in marcadores:
				if absf(n.global_position.y - y) > 1.0:
					continue
				var tipo := String(n.name).get_slice("_", 0)
				if tipo in ["Lareira"]:
					continue
				var ok := false
				for c: Vector2i in alcancado:
					if Vector2(x0 + c.x * PASSO - n.global_position.x, z0 + c.y * PASSO - n.global_position.z).length() <= float(ALCANCE_POR_TIPO.get(tipo, 1.3)):
						ok = true
						break
				if not ok:
					falhas += 1
					print("  INACESSÍVEL: %s em %s" % [n.name, str(n.global_position)])
	print("\nINACESSÍVEIS no total: %d; bolsões: %d" % [falhas, bolsoes])
	quit(1 if (falhas > 0 or bolsoes > 0) else 0)
