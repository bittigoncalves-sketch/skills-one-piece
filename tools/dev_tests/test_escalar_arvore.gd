extends SceneTree
## SUBIR NAS ÁRVORES (04/12/2026, docs/DAWN_VEGETACAO_PLANO.md fase V2): as árvores voxel da Dawn montadas como PEÇAS DE MAPA de verdade
## (`MapaMontador`, colisão própria "Colisao" do .glb, meta `escalavel` da loja) e o jogador de verdade com a escalada do parkour
## (teclas W/Espaço, como `test_escalada.gd`). Sobe pela face dos nós (+Z no Godot), sai em cima da copa, anda sobre ela; pelos fundos
## (sem nós) a copa bloqueia por baixo — de propósito.
##   godot --headless --path . --script tools/dev_tests/test_escalar_arvore.gd
var p: CharacterBody3D
var bib: BibliotecaDeModelos
var _falhas := 0
var _ok_n := 0
## Lado da laje caminhável de cada árvore (tools/blender/plantas_dawn.py): a palmeira tem só um mirante de 2,6 m.
const LAJE := {"dawn_planta_carvalho_grande": 5.4, "dawn_planta_palmeira_coco": 2.6, "dawn_planta_laranjeira": 4.6, "dawn_planta_arvore_anciao": 16.0}


func _init() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_escalar_arvore.json")
	get_root().get_node("GameFlow").start_story()
	for i in 120:
		await physics_frame
	p = get_first_node_in_group("player")
	if p == null:
		print("❌ sem jogador"); quit(1); return
	p.set_meta("damage_immune", true)
	bib = BibliotecaDeModelos.padrao()
	for id in ["dawn_planta_carvalho_grande", "dawn_planta_palmeira_coco", "dawn_planta_laranjeira", "dawn_planta_arvore_anciao"]:
		_ok("%s marcada escalável na loja" % id, bib.escalavel(id))
	_ok("pinheiro NÃO é escalável (conífera: só tronco)", not bib.escalavel("dawn_planta_pinheiro"))
	var raiz := Node3D.new()
	current_scene.add_child(raiz)
	var x := 30.0
	for id in ["dawn_planta_carvalho_grande", "dawn_planta_palmeira_coco", "dawn_planta_laranjeira", "dawn_planta_arvore_anciao"]:
		# a posição da peça é o CENTRO da caixa: a base no chão fica meia altura abaixo
		var tam: Vector3 = bib.tamanho_padrao(id)
		var arvore := MapaMontador.montar_peca(raiz, DocumentoMapa.peca_modelo("t_" + id, id, tam, Vector3(x, tam.y / 2.0, 0)))
		_ok("%s montada carrega a meta escalavel" % id, arvore != null and arvore.get_meta("escalavel", false) == true)
		await _subir(id, Vector3(x, 0, 0), bib.info(id)["tamanho"].y)
		x += 40.0
	print("-- pelos fundos (sem nós): a copa bloqueia por baixo --")
	await _pelos_fundos(Vector3(30, 0, 0), bib.info("dawn_planta_carvalho_grande")["tamanho"].y)
	raiz.queue_free()
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	print("\nESCALAR_ARVORE %d conferem | %d divergem" % [_ok_n, _falhas])
	quit(1 if _falhas > 0 else 0)


## Corre de frente para a face dos nós (+Z), pula, agarra, sobe e sai em cima; depois anda 2 m sobre a copa.
func _subir(id: String, base: Vector3, altura_modelo: float) -> void:
	print("-- %s --" % id)
	var esc = p._parkour.escalada
	await _posicionar(base + Vector3(0, 0.9, 5.0), 0.0)
	_tecla(KEY_W, true)
	var face_z := base.z + 0.5
	for i in 240:
		await physics_frame
		if p.global_position.z < face_z + 2.0:
			break
	await _espaco()
	var agarrou := false
	for i in 60:
		await physics_frame
		if esc.ativo:
			agarrou = true
			break
	_ok("agarrou o tronco", agarrou)
	var passo_max := 0.0
	var antes: Vector3 = p.global_position
	var viu_subindo := false
	for i in 2400:
		await physics_frame
		passo_max = maxf(passo_max, (p.global_position - antes).length())
		antes = p.global_position
		viu_subindo = viu_subindo or esc.estado == "subindo"
		if not esc.ativo and viu_subindo:
			break
	_tecla(KEY_W, false)
	for i in 20:
		await physics_frame
	var chao := _chao_sob(p.global_position)
	_ok("subiu a borda sem teleporte (maior passo %.3f m ≤ 0,10)" % passo_max, viu_subindo and passo_max <= 0.10)
	_ok("ficou EM CIMA, apoiado no alto (chão sob os pés a %.2f m; árvore de %.1f m)" % [chao, altura_modelo],
		p.is_on_floor() and chao > altura_modelo * 0.8)
	# anda 1 m para a frente (−Z): sai do topo do tronco e pisa na laje da copa
	if float(LAJE[id]) >= 4.0:
		_tecla(KEY_W, true)
		var z0 := p.global_position.z
		for i in 60:
			await physics_frame
			if z0 - p.global_position.z > 1.0:
				break
		_tecla(KEY_W, false)
		for i in 10:
			await physics_frame
		_ok("anda sobre a copa (pés a %.2f m, chão a %.2f m)" % [p.global_position.y, _chao_sob(p.global_position)],
			p.is_on_floor() and absf(_chao_sob(p.global_position) - chao) < 0.3)


## Pelos fundos (−Z, sem nós): sobe o tronco mas a copa fecha por cima — não chega ao topo.
func _pelos_fundos(base: Vector3, altura_modelo: float) -> void:
	var esc = p._parkour.escalada
	await _posicionar(base + Vector3(0, 0.9, -5.0), PI)
	_tecla(KEY_W, true)
	for i in 240:
		await physics_frame
		if p.global_position.z > base.z - 0.5 - 2.0:
			break
	await _espaco()
	for i in 900:
		await physics_frame
		if esc.estado == "subindo":
			break
	_tecla(KEY_W, false)
	var topo := _topo_da_colisao(base, altura_modelo)
	_ok("pelos fundos não sai em cima da copa (y %.2f < %.2f)" % [p.global_position.y, topo - 0.5], p.global_position.y < topo - 0.5)


## Altura do chão logo abaixo do jogador.
func _chao_sob(pos: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(pos, pos + Vector3.DOWN * 5.0)
	q.exclude = [p.get_rid()]
	var r := root.get_world_3d().direct_space_state.intersect_ray(q)
	return float(r["position"].y) if not r.is_empty() else -99.0


## Altura do topo do TRONCO (o raio desce pelo centro da árvore e acha a primeira colisão).
func _topo_da_colisao(base: Vector3, altura: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(base + Vector3(0, altura + 5.0, 0), base + Vector3(0, -1, 0))
	q.exclude = [p.get_rid()]
	var r := root.get_world_3d().direct_space_state.intersect_ray(q)
	return float(r["position"].y) if not r.is_empty() else -1.0


func _posicionar(pos: Vector3, yaw: float) -> void:
	for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT, KEY_SPACE, KEY_CTRL]:
		_tecla(k, false)
	p._parkour.cancelar()
	p._parkour.escalada._carencia = 0.0
	p.global_position = pos
	p.velocity = Vector3.ZERO
	p._yaw = yaw
	for i in 40:
		await physics_frame


func _espaco() -> void:
	_tecla(KEY_SPACE, true)
	await physics_frame
	_tecla(KEY_SPACE, false)
	await physics_frame


func _ok(rotulo: String, cond: bool) -> void:
	if cond: _ok_n += 1
	else: _falhas += 1
	print("   %s %s" % ["✓" if cond else "❌", rotulo])


func _tecla(codigo: Key, pressionada: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = codigo
	ev.keycode = codigo
	ev.pressed = pressionada
	Input.parse_input_event(ev)
