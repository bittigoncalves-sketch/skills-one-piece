extends SceneTree
## Bichos do spawn_natural.json com corpo de `tools/blender/bichos_raros.py`, no `PersonagemMinePiece`: altura, chão, frente, clipes que o combate pede,
## juntas dobrando ao andar e golpe que mexe o corpo. No fim, quem dos lotes D e E nasce solto e em que ilha, pelas regras do próprio spawn.
## Uso: tools/dev_tests/testar.sh test_bichos_soltos

const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const CLIPES := ["idle", "walk", "sprint", "punch_right", "punch_left", "kick_right", "damage", "death"]
## id → juntas (joelho, cotovelo ou ponta da nadadeira) que têm de dobrar andando
const BICHOS := {"bananawani": 4, "komachiyo": 4, "hiking_bear": 4, "super_penguin": 4, "kungfu_jugon": 2, "fighting_fish": 2, "island_whale": 2}
const PESSOAS := ["charlotte_linlin_wano_country", "chinjao", "elizabello_ii", "gunko", "kyros", "queen", "ryokugyu", "shamrock", "shanks_knightsof_god", "zephyr"]
const DT := 1.0 / 60.0
var _f := 0
var _n := 0


func ok(cond: bool, o_que: String) -> void:
	_n += 1
	if not cond:
		_f += 1
	print("  %s %s" % ["ok" if cond else "FALHA", o_que])


func _init() -> void:
	rodar.call_deferred()


func rodar() -> void:
	var cena := Node3D.new()
	root.add_child(cena)
	current_scene = cena
	for id: String in BICHOS:
		await _bicho(id)
	_onde_nascem()
	print("BICHOS_SOLTOS %d/%d falhas=%d" % [_n - _f, _n, _f])
	quit(1 if _f > 0 else 0)


## Mais baixo e mais alto da pele na pose atual, pelos vértices.
func _alturas(esq: Skeleton3D, malhas: Array) -> Vector2:
	var r := Vector2(INF, -INF)
	for m: MeshInstance3D in malhas:
		if not m.visible or m.skin == null:
			continue
		var pose: Array[Transform3D] = []
		for b in m.skin.get_bind_count():
			var nome := m.skin.get_bind_name(b)
			var osso := esq.find_bone(nome) if not nome.is_empty() else m.skin.get_bind_bone(b)
			pose.append(esq.global_transform * esq.get_bone_global_pose(osso) * m.skin.get_bind_pose(b))
		for s in m.mesh.get_surface_count():
			var arr := m.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var o: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var por := o.size() / maxi(v.size(), 1)
			for i in v.size():
				var y := (pose[o[i * por]] * v[i]).y
				r = Vector2(minf(r.x, y), maxf(r.y, y))
	return r


func _bicho(id: String) -> void:
	print("-- " + id)
	var ficha := DadosEastBlue.ficha(id).duplicate(true)
	var p := PersonagemMinePiece.new()
	p.montar(ficha, str(ficha["modelo"]))
	current_scene.add_child(p)
	p.set_physics_process(false)
	p.cerebro.set_physics_process(false)
	await physics_frame
	ok(p.modelo_visual_id == "pi_%s_ref" % id and p.find_child("CaixaBranca", true, false) == null, "nasce com %s" % p.modelo_visual_id)
	var anim := p.player_de_animacao()
	var esq := p.find_child("Skeleton3D", true, false) as Skeleton3D
	if anim == null or esq == null:
		ok(false, "tem AnimationPlayer e esqueleto")
		p.free()
		return
	anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	ok(CLIPES.all(func(c: String) -> bool: return p._achar_clipe(c) != ""), "clipes %s" % [CLIPES])
	ok(["idle", "walk", "sprint"].all(func(c: String) -> bool: return anim.get_animation(p._achar_clipe(c)).loop_mode == Animation.LOOP_LINEAR), "parado, andar e correr em laço")
	anim.play(p._achar_clipe("idle"), 0.0)
	anim.advance(0.0)
	var malhas: Array[Node] = p.get("_modelo").find_children("*", "MeshInstance3D", true, false)
	var h := _alturas(esq, malhas)
	ok(absf(h.y - h.x - float(ficha["altura"])) < float(ficha["altura"]) * 0.06 and absf(h.x) < 0.05 * float(ficha["altura"]), "%.2f m (ficha %.2f), base a %.2f m" % [h.y - h.x, ficha["altura"], h.x])
	var de := func(osso: String) -> Vector3: return (esq.global_transform * esq.get_bone_global_pose(esq.find_bone(osso))).origin
	ok(de.call("cabeca").z < de.call("corpo").z, "olha para a frente do jogo (-Z)")
	var juntas := p.find_child("Articulacoes", true, false) as Articulacoes
	ok(juntas != null and juntas.juntas.size() == int(BICHOS[id]), "%d juntas" % (juntas.juntas.size() if juntas != null else 0))
	if juntas != null:
		anim.play(p._achar_clipe("walk"), 0.0)
		var maior := {}
		var baixo := INF
		for i in 100:
			anim.advance(DT)
			juntas.avancar(DT)
			for k in juntas.flexoes():
				maior[k] = maxf(maior.get(k, 0.0), absf(juntas.flexoes()[k]))
			if i > 40 and i % 6 == 0:
				baixo = minf(baixo, _alturas(esq, malhas).x)
		ok(maior.values().all(func(x: float) -> bool: return x > deg_to_rad(4.0)), "andando, todas dobram (%s)" % ", ".join(maior.values().map(func(x: float) -> String: return "%d°" % rad_to_deg(x))))
		ok(baixo > -0.12 * float(ficha["altura"]), "andando, não entra no chão (%.2f m)" % baixo)
	for golpe in ["punch_right", "punch_left", "kick_right"]:
		anim.play(p._achar_clipe(golpe), 0.0)
		anim.advance(0.0)
		var antes: Array[Vector3] = []
		for b in esq.get_bone_count():
			antes.append((esq.global_transform * esq.get_bone_global_pose(b) * Transform3D(Basis(), Vector3.ONE * 0.2 * float(ficha["altura"]))).origin)
		var andou := 0.0
		for i in 15:
			anim.advance(DT)
			for b in antes.size():
				andou = maxf(andou, antes[b].distance_to((esq.global_transform * esq.get_bone_global_pose(b) * Transform3D(Basis(), Vector3.ONE * 0.2 * float(ficha["altura"]))).origin))
		ok(andou > 0.12 * float(ficha["altura"]), "%s: o corpo se mexe até o contato (%.2f m)" % [golpe, andou])
	p.take_damage(1.0, Vector3(0, 1, -3))
	ok(malhas.all(func(m: MeshInstance3D) -> bool: return m.material_overlay != null or not m.visible), "piscada vermelha cobre o corpo")
	p.take_damage(99999.0, Vector3(0, 1, -3))
	ok(anim.current_animation == p._achar_clipe("death"), "morre com o clipe próprio")
	p.free()


func _onde_nascem() -> void:
	var podem := {}
	for e: Dictionary in SpawnNaturalMinePiece.entradas_que_nascem():
		podem[str(e["id"])] = e
	for id: String in BICHOS.keys() + PESSOAS:
		if not podem.has(id):
			print("NASCE %s: nunca (bioma específico ou categoria de água, que o spawn ainda não atende)" % id)
			continue
		var regra := str(podem[id]["regra"])
		var na_regiao: Array[String] = []
		var fora: Array[String] = []
		for ilha: String in Ilhas.TABELA:
			var elenco: Array = Ilhas.elenco_mp(ilha)
			if elenco.is_empty() or id in elenco:
				var dentro: bool = regra == "superficie" or regra in SpawnNaturalMinePiece.REGIAO_DO_MAR.get(Ilhas.mar(ilha), [])
				(na_regiao if dentro else fora).append(ilha)
		print("NASCE %s: regra %s, chance cheia em %s; só pelo 1 %% de fora da região em %s" % [id, regra, na_regiao, fora])
