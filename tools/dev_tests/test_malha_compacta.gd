extends SceneTree
# Relevo de cada ilha: a malha compactada devolve os mesmos vértices (erro máximo), não perde a sobra contra frestas e gasta menos.
# Com placa de vídeo (fora do --headless) também desenha as duas versões e conta os furos.
const Compacta := preload("res://src/world/malha_compacta.gd")
var _falhas := 0

func _init() -> void:
	rodar.call_deferred()

func ok(cond: bool, texto: String) -> void:
	print(("PASS " if cond else "FALHA ") + texto)
	if not cond: _falhas += 1

func rodar() -> void:
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", "user://zz_compacta.json")
	var prog = load("res://src/historia/progressao.gd").carregar("user://zz_compacta.json")
	prog.corpo = "masculino"
	prog.salvar("user://zz_compacta.json")
	change_scene_to_file("res://src/historia/ModoHistoria.tscn")
	for i in 3600:
		await physics_frame
		if current_scene != null and current_scene.has_method("jogador_local") and current_scene.jogador_local() != null: break
	var corpos := get_nodes_in_group("relevo_em_blocos")
	ok(corpos.size() >= 30, "relevo de %d ilhas na cena" % corpos.size())
	var pior := 0.0
	var encolhidos := 0
	var total := 0
	var antes := 0
	var depois := 0
	var amostras: Array = []
	for corpo in corpos:
		var relevo = corpo.get_meta("relevo_em_blocos")
		var tri: Dictionary = relevo.instantaneo().triangulos()
		var v: PackedVector3Array = tri["vertices"]
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = v
		arrays[Mesh.ARRAY_NORMAL] = tri["normais"]
		arrays[Mesh.ARRAY_COLOR] = tri["cores"]
		var cru := ArrayMesh.new()
		cru.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, 0)
		var comp := ArrayMesh.new()
		Compacta.superficie(comp, arrays, 0.44 / 32.0)
		var lido: PackedVector3Array = comp.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for k in v.size():
			var d := lido[k] - v[k]
			pior = maxf(pior, maxf(absf(d.x), maxf(absf(d.y), absf(d.z))))
			# Coordenada que tinha sobra (fora da grade de meios): depois tem de continuar do mesmo lado.
			for e in 3:
				var fora: float = v[k][e] - roundf(v[k][e] / 0.44) * 0.44
				if absf(fora) > 0.001 and absf(fora) < 0.005 and (lido[k][e] - (v[k][e] - fora)) * signf(fora) < absf(fora) - 0.0005:
					encolhidos += 1
		total += v.size()
		antes += _bytes(cru)
		depois += _bytes(comp)
		if amostras.size() < 6 and v.size() > 3000: amostras.append([corpo.name, cru, comp])
	ok(pior <= 0.032, "%d vértices; maior deslocamento %.2f mm (limite 32 mm, ilhas grandes usam passo dobrado)" % [total, pior * 1000.0])
	ok(encolhidos == 0, "nenhuma sobra contra fresta encolheu (%d)" % encolhidos)
	print("MEMORIA relevo cru=%.1f MB compactado=%.1f MB" % [antes / 1048576.0, depois / 1048576.0])
	if DisplayServer.get_name() != "headless":
		ok(depois < antes, "buffer de vídeo menor")
		for a in amostras:
			await _furos(a[0], a[1], a[2])
	_emenda_do_fundo()
	print("RESULTADO falhas=%d" % _falhas)
	quit(1 if _falhas else 0)

## Dois blocos vizinhos do fundo do mar (malhas separadas, alturas diferentes): a borda em comum tem de sair idêntica.
func _emenda_do_fundo() -> void:
	var bordas: Array = []
	for bloco in 2:
		var v := PackedVector3Array()
		var n := PackedVector3Array()
		var idx := PackedInt32Array()
		for j in 33:
			for i in 33:
				var x := bloco * 128.0 + i * 4.0
				var z := j * 4.0
				v.append(Vector3(x, -60.0 + 23.7 * sin(x * 0.031) * cos(z * 0.047) - bloco * 0.0, z))
				n.append(Vector3.UP)
		for j in 32:
			for i in 32:
				var a := j * 33 + i
				idx.append_array([a, a + 34, a + 33, a, a + 1, a + 34])
		if bloco == 1: v[32 * 33 + 32].y = 40.0          # outra faixa de altura que o vizinho
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = v
		arrays[Mesh.ARRAY_NORMAL] = n
		arrays[Mesh.ARRAY_INDEX] = idx
		var m := ArrayMesh.new()
		Compacta.superficie(m, arrays, 1.0 / 256.0)
		var lido: PackedVector3Array = m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var borda := PackedVector3Array()
		for j in 33:
			borda.append(lido[j * 33 + (32 if bloco == 0 else 0)])
		bordas.append(borda)
	var pior := 0.0
	for j in 33:
		pior = maxf(pior, (bordas[0][j] as Vector3).distance_to(bordas[1][j]))
	ok(pior < 0.0001, "emenda entre blocos do fundo do mar: maior abertura %.4f mm" % (pior * 1000.0))

func _bytes(m: ArrayMesh) -> int:
	var s := RenderingServer.mesh_get_surface(m.get_rid(), 0)
	return (s.get("vertex_data", PackedByteArray()) as PackedByteArray).size() + (s.get("attribute_data", PackedByteArray()) as PackedByteArray).size()

## Desenha a malha sobre fundo magenta, de perto e inclinada, e conta os pixels de fundo cercados de chão (furos).
func _furos(nome: String, cru: ArrayMesh, comp: ArrayMesh) -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color.WHITE
	var mi := MeshInstance3D.new()
	mi.material_override = mat
	vp.add_child(mi)
	var cam := Camera3D.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.MAGENTA
	cam.environment = env
	vp.add_child(cam)
	var caixa := cru.get_aabb()
	var soma := [0, 0]
	var diferentes := 0
	for vista in 3:
		var alvo := caixa.get_center()
		alvo.y = caixa.end.y - 6.0
		var dist: float = [15.0, 45.0, 120.0][vista]
		cam.position = alvo + Vector3(0.37, 0.75, 0.55).normalized() * dist
		cam.look_at(alvo)
		var fotos: Array[Image] = []
		for malha: ArrayMesh in [cru, comp]:
			mi.mesh = malha
			for i in 4: await process_frame
			await RenderingServer.frame_post_draw
			fotos.append(vp.get_texture().get_image())
		for k in 2:
			var img := fotos[k]
			for y in range(1, img.get_height() - 1):
				for x in range(1, img.get_width() - 1):
					if _fundo(img, x, y) and not _fundo(img, x - 1, y) and not _fundo(img, x + 1, y) and not _fundo(img, x, y - 1) and not _fundo(img, x, y + 1):
						soma[k] += 1
		for y in fotos[0].get_height():
			for x in fotos[0].get_width():
				if _fundo(fotos[0], x, y) != _fundo(fotos[1], x, y): diferentes += 1
	ok(soma[1] <= soma[0], "%s: furos de 1 px cru=%d compactado=%d; silhueta diferente em %d de %d px" % [nome, soma[0], soma[1], diferentes, 3 * 1280 * 720])
	vp.queue_free()

func _fundo(img: Image, x: int, y: int) -> bool:
	var c := img.get_pixel(x, y)
	return c.r > 0.9 and c.b > 0.9 and c.g < 0.1
