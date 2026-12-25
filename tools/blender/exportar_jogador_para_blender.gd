extends SceneTree
## Exporta o corpo do jogador do Modo História para GLB com ARMADURA (uma junta do rig = um osso) e uma animação por movimento.
## As poses são as do jogo: o mesmo `ProceduralAnimator` (locomoção e clipes) e o mesmo `AnimacaoDoMod` (golpes do Mine Piece),
## amostrados a 30 quadros por segundo. Partículas e efeitos não entram.
##
## Uso:  godot --headless --path . -s tools/blender/exportar_jogador_para_blender.gd -- <saida.glb> [masculino|feminino] [cinza]
## Com `cinza`: só o corpo, sem roupa, cabelo, rosto ou acessório, num único material cinza (base para o remaster).

const FPS := 30.0
const DT := 1.0 / FPS
const SEGURAR := 0.5           # clipes do mod marcados com 60 s seguram a pose até o golpe trocar: aqui, meio segundo
const MENOR_CICLO := 0.3
const CICLOS := ["parado", "andando", "correndo", "disparada", "agachado_parado", "agachado_andando", "escalando", "nadando"]
const ALTURA := 1.5            # PlayerRig.CHAR_TARGET_H
const Corpo := preload("res://src/player/corpo_historia.gd")
const Deslize := preload("res://src/player/deslize.gd")

## Golpes da Soru Soru: clipes na ordem em que cada procedure os pede (`PlayAnimationPlayerProcedure`). A passiva fica de fora: o clipe
## `invisibility` só esconde o jogador jogando o corpo quilômetros para baixo.
const GOLPES := {
	"soru_ataque_de_cima": ["ragnaraku2", "punch_overhead"],
	"soru_ataque_varrido": ["hakoku_left1", "sword_to_right"],
	"soru_Z_thunder_bolt": ["right_arm_front"],
	"soru_X_heavenly_fire": ["punch_gomu_pistol1", "punch_right_jinbe"],
	"soru_C_fulgora": ["punch_gomu_pistol1", "punch_right_jinbe"],
	"soru_V_marma_raid": ["kick_rotate4", "ragnaraku3"],
	"soru_B_ikoku": ["hakoku_left1", "hakoku_left2"],
}

## Dono do corpo: o animador e os clipes do mod leem metadados e `modo_na_agua` do pai.
class Dono extends Node3D:
	var modo_na_agua := ""


var _cinza: StandardMaterial3D = null  # preenchido = corpo liso
var _juntas: Array[Node3D] = []       # do corpo sendo amostrado, na ordem dos ossos
var _pais: PackedInt32Array
var _nomes: PackedStringArray
var _k := 1.0                         # escala do jogo (altura-alvo / altura do modelo)
var _chao := 0.0                      # y que vira o pé em 0


func _initialize() -> void:
	_exportar.call_deferred()


func _exportar() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("Falta o caminho de saída (.glb).")
		quit(1)
		return
	var tipo: String = args[1] if args.size() > 1 else "masculino"

	if args.size() > 2 and args[2] == "cinza":
		_cinza = StandardMaterial3D.new()
		_cinza.resource_name = "cinza"
		_cinza.albedo_color = Color(0.5, 0.5, 0.5)
		_cinza.roughness = 0.9

	var cena := Node3D.new()
	cena.name = "Jogador_" + tipo
	root.add_child(cena)
	var esqueleto := _criar_esqueleto_e_malha(cena, tipo)
	var biblioteca := AnimationLibrary.new()

	var corrida := func(v: float, sprint := false) -> Callable:
		return func(a: ProceduralAnimator, _d: Dono, _t: float) -> void:
			a.update(Vector3(0, 0, -v), true, false, DT, 0.0, sprint)
	var parkour := func(estado: String, vel: Vector3, no_chao: bool, escalando := false) -> Callable:
		return func(a: ProceduralAnimator, _d: Dono, _t: float) -> void:
			a.update(vel, no_chao, escalando, DT, 0.0, false, false, "", estado)

	_gravar(biblioteca, tipo, "parado", 1.0, 6.0, corrida.call(0.0))
	_gravar(biblioteca, tipo, "andando", 1.0, 4.0, corrida.call(1.6))
	_gravar(biblioteca, tipo, "correndo", 1.0, 3.0, corrida.call(4.2))
	_gravar(biblioteca, tipo, "disparada", 1.0, 3.0, corrida.call(6.5, true))
	_gravar(biblioteca, tipo, "agachado_parado", 0.6, 6.0, parkour.call("agachar", Vector3.ZERO, true))
	_gravar(biblioteca, tipo, "agachado_andando", 0.6, 4.0, parkour.call("agachar", Vector3(0, 0, -1.5), true))
	_gravar(biblioteca, tipo, "escalando", 0.6, 4.0, parkour.call("", Vector3(0, 2.0, 0), false, true))
	# Pulo com a física do Player (JUMP_VELOCITY 16, GRAVITY 32): 1 s no ar e 0,4 s de chão.
	_gravar(biblioteca, tipo, "pulo", 0.5, 1.4, func(a: ProceduralAnimator, _d: Dono, t: float) -> void:
		var no_ar := t >= 0.0 and t < 1.0
		a.update(Vector3(0, 16.0 - 32.0 * t if no_ar else 0.0, 0), not no_ar, false, DT, 0.0))
	_gravar(biblioteca, tipo, "nadando", 1.0, 5.0, func(a: ProceduralAnimator, d: Dono, _t: float) -> void:
		d.modo_na_agua = "nadando"
		a.update(Vector3(0, 0, -2.0), false, false, DT, 0.0))
	_gravar_clipe_de_acao(biblioteca, tipo, "deslize", Deslize.CLIPE)
	_gravar_clipe_de_acao(biblioteca, tipo, "rolamento", "res://assets/animations/sprinting_forward_roll.res")
	_gravar_clipe_de_acao(biblioteca, tipo, "queda_dura", "res://assets/animations/hard_landing.res")
	_gravar_clipe_de_acao(biblioteca, tipo, "morte", "res://assets/animations/dying.res")
	for nome: String in GOLPES:
		_gravar_golpe(biblioteca, tipo, nome, GOLPES[nome])

	var tocador := AnimationPlayer.new()
	tocador.name = "AnimationPlayer"
	cena.add_child(tocador)
	tocador.add_animation_library("", biblioteca)

	var doc := GLTFDocument.new()
	var estado := GLTFState.new()
	var erro := doc.append_from_scene(cena, estado)
	if erro == OK:
		erro = doc.write_to_filesystem(estado, args[0])
	if erro == OK:
		erro = _zerar_raiz(args[0])
	print("EXPORTADO erro=%d ossos=%d animacoes=%d -> %s" % [erro, esqueleto.get_bone_count(), biblioteca.get_animation_list().size(), args[0]])
	quit(0 if erro == OK else 1)


## Monta um corpo novo e devolve [dono, modelo, animador]; o chamador libera o dono.
func _novo_corpo(tipo: String) -> Array:
	var dono := Dono.new()
	root.add_child(dono)
	var modelo: Node3D = Corpo.construir(tipo)["node"]
	dono.add_child(modelo)
	if _cinza != null:
		_despir(modelo)
	var animador := ProceduralAnimator.new()
	dono.add_child(animador)
	animador.setup(BodyScanner.scan(modelo))
	animador.set_process(false)
	animador.set_physics_process(false)
	_listar_juntas(modelo)
	return [dono, modelo, animador]


## Fica só a anatomia: as peças de `corpo_historia` menos a manga (que é roupa sobre o braço).
func _despir(modelo: Node3D) -> void:
	const ANATOMIA := ["Quadril", "Abdomen", "Peito", "Cabeca", "Braco", "Antebraco", "Pulso", "Coxa", "Canela", "Bota", "PontaBota", "BustoL", "BustoR"]
	for m: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		var nome := str(m.name)
		if nome in ANATOMIA or nome.begins_with("Geo_"):
			var caixa := m.mesh.get_aabb()
			if nome != "BustoL" and nome != "BustoR":     # sem a malha com UV de skin: caixa lisa do mesmo tamanho
				var lisa := BoxMesh.new()
				lisa.size = caixa.size
				m.mesh = lisa
				m.position += caixa.get_center()
			m.material_override = _cinza
		else:
			m.get_parent().remove_child(m)
			m.free()


func _listar_juntas(modelo: Node3D) -> void:
	# `Raiz` é um osso fixo: o exportador estraga a posição do osso raiz (ver `_zerar_raiz`), e assim o estrago cai num osso sem movimento.
	_juntas = [modelo]
	_pais = PackedInt32Array([-1])
	_nomes = PackedStringArray(["Raiz"])
	_descer(modelo, 0)


func _descer(no: Node, pai: int) -> void:
	for filho in no.get_children():
		if not filho is Node3D:
			continue
		var indice := pai
		if not filho is VisualInstance3D:
			var nome := str(filho.name)
			while _nomes.has(nome):
				nome += "_2"
			indice = _juntas.size()
			_juntas.append(filho)
			_pais.append(pai)
			_nomes.append(nome)
		_descer(filho, indice)


## Transformação de `no` no espaço do modelo (sem a do próprio modelo).
func _no_modelo(no: Node3D, modelo: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n: Node = no
	while n != modelo:
		t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


## Pose local do osso, já na escala do jogo e com os pés em y = 0.
func _local(i: int, modelo: Node3D) -> Transform3D:
	if i == 0:
		return Transform3D(Basis.IDENTITY, Vector3.ZERO)
	var t := _no_modelo(_juntas[_pais[i]], modelo).affine_inverse() * _no_modelo(_juntas[i], modelo)
	t.origin *= _k
	if _pais[i] == 0:
		t.origin.y -= _chao * _k        # os pés ficam em y = 0
	return t


func _criar_esqueleto_e_malha(cena: Node3D, tipo: String) -> Skeleton3D:
	var partes := _novo_corpo(tipo)
	var modelo: Node3D = partes[1]
	var malhas: Array[Node] = modelo.find_children("*", "MeshInstance3D", true, false)

	var caixa := AABB()
	var primeira := true
	for m: MeshInstance3D in malhas:
		var a := _no_modelo(m, modelo) * m.mesh.get_aabb()
		caixa = a if primeira else caixa.merge(a)
		primeira = false
	_k = ALTURA / caixa.size.y
	_chao = caixa.position.y

	var esqueleto := Skeleton3D.new()
	esqueleto.name = "Esqueleto"
	cena.add_child(esqueleto)
	for i in _juntas.size():
		esqueleto.add_bone(_nomes[i])
		if _pais[i] >= 0:
			esqueleto.set_bone_parent(i, _pais[i])
		esqueleto.set_bone_rest(i, _local(i, modelo))
		esqueleto.reset_bone_pose(i)

	# Uma superfície por material; cada vértice segue 100% o osso da junta onde a peça está presa.
	var por_material := {}
	var base := Transform3D(Basis.from_scale(Vector3.ONE * _k), Vector3(0, -_chao * _k, 0))
	for m: MeshInstance3D in malhas:
		var osso := _juntas.find(_junta_de(m))
		var t := base * _no_modelo(m, modelo)
		var base_normal := t.basis.inverse().transposed()
		for s in m.mesh.get_surface_count():
			var material := m.get_active_material(s)
			if not por_material.has(material):
				por_material[material] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedInt32Array(), PackedInt32Array(), PackedFloat32Array()]
			var saida: Array = por_material[material]
			var dados := m.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
			var indices: PackedInt32Array = dados[Mesh.ARRAY_INDEX] if dados[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(v.size()))
			var inicio: int = saida[0].size()
			for j in v.size():
				saida[0].append(t * v[j])
				saida[1].append((base_normal * (dados[Mesh.ARRAY_NORMAL][j] as Vector3)).normalized())
				saida[2].append(dados[Mesh.ARRAY_TEX_UV][j] if dados[Mesh.ARRAY_TEX_UV] != null else Vector2.ZERO)
				saida[4].append_array([osso, 0, 0, 0])
				saida[5].append_array([1.0, 0.0, 0.0, 0.0])
			for j in indices:
				saida[3].append(inicio + j)

	var malha := ArrayMesh.new()
	for material: Material in por_material:
		var saida: Array = por_material[material]
		var dados := []
		dados.resize(Mesh.ARRAY_MAX)
		dados[Mesh.ARRAY_VERTEX] = saida[0]
		dados[Mesh.ARRAY_NORMAL] = saida[1]
		dados[Mesh.ARRAY_TEX_UV] = saida[2]
		dados[Mesh.ARRAY_INDEX] = saida[3]
		dados[Mesh.ARRAY_BONES] = saida[4]
		dados[Mesh.ARRAY_WEIGHTS] = saida[5]
		malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dados)
		malha.surface_set_material(malha.get_surface_count() - 1, material)

	var mi := MeshInstance3D.new()
	mi.name = "Corpo"
	mi.mesh = malha
	esqueleto.add_child(mi)
	mi.skin = esqueleto.create_skin_from_rest_transforms()
	mi.skeleton = NodePath("..")
	partes[0].free()
	return esqueleto


func _junta_de(no: Node) -> Node3D:
	var n := no.get_parent()
	while n is VisualInstance3D:
		n = n.get_parent()
	return n as Node3D


func _nova_animacao(duracao: float) -> Animation:
	var anim := Animation.new()
	anim.length = duracao
	for i in _nomes.size():
		for tipo_de_faixa in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D]:
			var faixa := anim.add_track(tipo_de_faixa)
			anim.track_set_path(faixa, NodePath("Esqueleto:" + _nomes[i]))
	return anim


## `passo` recebe o tempo desde o começo da gravação (negativo no aquecimento, que assenta os amortecedores).
func _gravar(biblioteca: AnimationLibrary, tipo: String, nome: String, aquecimento: float, duracao: float, passo: Callable) -> void:
	var partes := _novo_corpo(tipo)
	var n_aquecimento := roundi(aquecimento * FPS)
	for i in n_aquecimento:
		passo.call(partes[2], partes[0], (i - n_aquecimento) * DT)
	var poses: Array = []
	for i in roundi(duracao * FPS) + 2:
		passo.call(partes[2], partes[0], i * DT)
		poses.append(_foto(partes[1]))
	var fim := _fim_do_ciclo(poses, 2.0 if nome.ends_with("parado") else MENOR_CICLO) if nome in CICLOS else poses.size() - 2
	_guardar(biblioteca, nome, poses.slice(0, fim + 1))
	partes[0].free()


## Quadro em que o movimento volta ao começo (pose e velocidade), para a animação repetir sem tranco.
func _fim_do_ciclo(poses: Array, minimo: float) -> int:
	var melhor := poses.size() - 2
	var menor := INF
	for q in range(roundi(minimo * FPS), poses.size() - 1):
		var erro := _diferenca(poses[0], poses[q]) + _diferenca(poses[1], poses[q + 1])
		if erro < menor - 0.01:      # entre voltas quase iguais fica a primeira
			menor = erro
			melhor = q
	return melhor


func _diferenca(a: Array, b: Array) -> float:
	var soma := 0.0
	for i in a.size():
		var ta: Transform3D = a[i]
		var tb: Transform3D = b[i]
		soma += ta.basis.get_rotation_quaternion().angle_to(tb.basis.get_rotation_quaternion())
		soma += ta.origin.distance_to(tb.origin) * 4.0
	return soma


func _guardar(biblioteca: AnimationLibrary, nome: String, poses: Array) -> void:
	var anim := _nova_animacao((poses.size() - 1) * DT)
	for q in poses.size():
		for i in _juntas.size():
			var t: Transform3D = poses[q][i]
			anim.position_track_insert_key(i * 2, q * DT, t.origin)
			anim.rotation_track_insert_key(i * 2 + 1, q * DT, t.basis.get_rotation_quaternion())
	biblioteca.add_animation(nome, anim)


func _gravar_clipe_de_acao(biblioteca: AnimationLibrary, tipo: String, nome: String, caminho: String) -> void:
	var clipe := load(caminho) as Animation
	if clipe == null:
		push_warning("Clipe ausente: " + caminho)
		return
	_gravar(biblioteca, tipo, nome, 0.0, clipe.length, func(a: ProceduralAnimator, _d: Dono, t: float) -> void:
		a.acao_clipe = caminho
		a.acao_tempo = clampf(t, 0.0, clipe.length)
		a.update(Vector3.ZERO, true, false, DT, 0.0))


func _gravar_golpe(biblioteca: AnimationLibrary, tipo: String, nome: String, clipes: Array) -> void:
	var partes := _novo_corpo(tipo)
	var dono: Dono = partes[0]
	var animador: ProceduralAnimator = partes[2]
	var mod := AnimacaoDoMod.no_de(dono)
	mod.set_physics_process(false)
	for i in roundi(FPS):
		animador.update(Vector3.ZERO, true, false, DT, 0.0)
	var poses: Array = []
	for clipe: String in clipes:
		if not mod.tocar(clipe, true):
			push_warning("Clipe do mod ausente: " + clipe)
			continue
		var limite := roundi(minf(PoseDoMod.duracao(clipe) + 0.05, _ultima_chave(clipe) + SEGURAR) * FPS)
		for i in limite:
			mod._physics_process(DT)
			animador.update(Vector3.ZERO, true, false, DT, 0.0)
			poses.append(_foto(partes[1]))
	mod.parar()
	for i in roundi(0.6 * FPS):
		mod._physics_process(DT)
		animador.update(Vector3.ZERO, true, false, DT, 0.0)
		poses.append(_foto(partes[1]))
	_guardar(biblioteca, nome, poses)
	dono.free()


func _foto(modelo: Node3D) -> Array:
	var saida := []
	for i in _juntas.size():
		saida.append(_local(i, modelo))
	return saida


## Tempo do último quadro-chave do clipe (o resto da duração é só pose parada).
func _ultima_chave(clipe: String) -> float:
	var fim := 0.0
	for osso: Dictionary in PoseDoMod._clipes[clipe].ossos.values():
		for trilha: Array in osso.values():
			for chave: Array in trilha:
				fim = maxf(fim, float(chave[0]))
	return fim


## O exportador de glTF do Godot (4.6) grava uma posição errada (-1,41 m) no osso raiz em toda animação, mesmo com a faixa certa ou sem faixa.
## `Raiz` é fixo na origem, então basta zerar esses valores no bloco binário do GLB.
func _zerar_raiz(caminho: String) -> Error:
	var bytes := FileAccess.get_file_as_bytes(caminho)
	var tamanho_json := bytes.decode_u32(12)
	var gltf: Dictionary = JSON.parse_string(bytes.slice(20, 20 + tamanho_json).get_string_from_utf8())
	var binario := 20 + tamanho_json + 8
	var zerados := 0
	for anim: Dictionary in gltf.animations:
		for canal: Dictionary in anim.channels:
			if canal.target.path != "translation" or str(gltf.nodes[int(canal.target.node)].name) != "Raiz":
				continue
			var acessor: Dictionary = gltf.accessors[int(anim.samplers[int(canal.sampler)].output)]
			var vista: Dictionary = gltf.bufferViews[int(acessor.bufferView)]
			var inicio := binario + int(vista.get("byteOffset", 0)) + int(acessor.get("byteOffset", 0))
			for j in int(acessor.count) * 3:
				bytes.encode_float(inicio + j * 4, 0.0)
			zerados += 1
	var arquivo := FileAccess.open(caminho, FileAccess.WRITE)
	if arquivo == null:
		return FileAccess.get_open_error()
	arquivo.store_buffer(bytes)
	print("RAIZ zerada em %d animacoes" % zerados)
	return OK
