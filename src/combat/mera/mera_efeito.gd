class_name MeraEfeito
extends Node3D
## Um golpe da Mera (X Hiken, C Enjōmō, V Dai Enkai: Entei). O servidor calcula o dano; todo peer desenha.
## Cada golpe é uma LINHA DO TEMPO: carga (segurando) → nascimento (`IMPACTO` s depois de soltar, casado com a pose)
## → trajeto/duração → fim. Cada peça visual é ancorada à fase em que existe (mão, cabeça, ponto do mundo).
const GEO := preload("res://src/effects/MeraGeometry.gd")
var dono: Player
var componente: MeraMera
var tecla := ""
var com_dano := false
var id_lancamento := 0
var ativo := false
var dir := Vector3.FORWARD
var idade := 0.0           # segundos desde a criação (carga)
var tempo := 0.0           # segundos desde soltar
var carga := 0.0           # V: 0..1, fixada ao soltar
var percorreu := 0.0
var nasceu := false
var terminou := false
var centro := Vector3.ZERO # C: centro do anel (mundo)
var _mats: Array = []
var _corpo: Node3D         # a peça principal (punho / sol)
var _nucleo: MeshInstance3D
var _coroa: Node3D          # V: línguas de fogo radiais do sol
var _disco: MeshInstance3D
var _chama: MeshInstance3D
var _brasas: CPUParticles3D
var _segmentos: Array = [] # C: [{no, ativo, t0}]
var _marca: MeshInstance3D # C: prévia do anel no chão
var _chao_sol: MeshInstance3D
var _ultimo_rastro := Vector3.INF

static func criar(autor: Player, mera: MeraMera, t: String, dano: bool) -> MeraEfeito:
	var e := MeraEfeito.new()
	e.dono = autor
	e.componente = mera
	e.tecla = t
	e.com_dano = dano
	autor.get_tree().current_scene.add_child(e)
	return e

# ============================================================ montagem
func _ready() -> void:
	match tecla:
		"X": _montar_x()
		"C": _montar_c()
		"V": _montar_v()
	_posicionar()

func _material_chama(span: float) -> ShaderMaterial:
	var m := GEO.flame_material(span)
	_mats.append(m)
	return m

func _montar_x() -> void:
	_corpo = Node3D.new()
	add_child(_corpo)
	var malha := MeraVisual.malha("mera_punho")
	var calor := GEO.ember_material(1.0, 0.0, 0.08, 0.6)
	_mats.append(calor)
	if malha != null:
		_nucleo = GEO.instance(_corpo, malha, calor)
		_nucleo.scale = Vector3.ONE * 0.9
	GEO.plume(_corpo, 5, 0.25, 0.9, 0.16, _material_chama(0.9))
	_chama = MeraVisual.plano(_corpo, "mera_chama_flipbook_4x4_1024", Vector2(1.5, 1.5), Color(1, 0.85, 0.6, 0.9), true, 4)
	_brasas = MeraVisual.brasas(_corpo, 26, 0.9, 0.7, 1.0, 3.0)

func _montar_c() -> void:
	_corpo = Node3D.new()
	add_child(_corpo)
	_chama = MeraVisual.plano(_corpo, "mera_chama_flipbook_4x4_1024", Vector2(0.9, 0.9), Color(1, 0.8, 0.5, 0.9), true, 4)
	_brasas = MeraVisual.brasas(_corpo, 18, 0.25, 0.6, 1.2, 1.0)
	if not MeraVisual.headless():
		_marca = MeraVisual.plano(get_tree().current_scene, "mera_anel_fogo_512", Vector2.ONE * MeraRegras.C_RAIO * 2.0, Color(1, 0.7, 0.4, 0.0), false)
		_marca.rotation.x = -PI / 2.0

func _montar_v() -> void:
	_corpo = Node3D.new()
	add_child(_corpo)
	var malha := MeraVisual.malha("mera_sol_nucleo")
	if malha != null:
		# Núcleo liso e luminoso (branco-amarelo → laranja): um SOL, não uma pedra de lava.
		_nucleo = GEO.instance(_corpo, malha, GEO.luminous(Color(1.0, 0.72, 0.28, 0.95), 1.7))
	_disco = MeraVisual.plano(_corpo, "mera_sol_disco_1024", Vector2.ONE * 4.0, Color(1, 0.9, 0.7, 0.9), true)
	# Coroa: línguas de fogo saindo em TODAS as direções a partir da superfície (escalam com o raio do sol).
	_coroa = Node3D.new()
	_corpo.add_child(_coroa)
	var material := _material_chama(1.0)
	for i in 18:
		var y := 1.0 - 2.0 * (float(i) + 0.5) / 18.0                   # distribuição em espiral de Fibonacci
		var raio_xz := sqrt(1.0 - y * y)
		var ang := float(i) * 2.399963
		var d := Vector3(cos(ang) * raio_xz, y, sin(ang) * raio_xz)
		var pivo := Node3D.new()
		_coroa.add_child(pivo)
		pivo.position = d * 0.95
		pivo.basis = Basis(Quaternion(Vector3.UP, d))
		GEO.tongue(pivo, 0.9 + 0.3 * float(i % 3), 0.26, material, float(i) * 1.618)
	_brasas = MeraVisual.brasas(_corpo, 48, 2.2, 1.0, 1.4, 4.5)
	if not MeraVisual.headless():
		_chao_sol = GEO.scorch(get_tree().current_scene, 1.0)

# ============================================================ posições
func _direcao_h() -> Vector3:
	var h := Vector3(dir.x, 0.0, dir.z)
	return h.normalized() if h.length_squared() > 0.001 else Vector3.FORWARD

func mao_direita() -> Vector3:
	var f := _direcao_h()
	return dono.global_position + Vector3.UP * 1.0 + f.cross(Vector3.UP).normalized() * 0.38 - f * 0.1

func _posicionar() -> void:
	if not is_instance_valid(dono):
		queue_free()
		return
	match tecla:
		"X": _posicionar_x()
		"C": _posicionar_c()
		"V": _posicionar_v()

func _orientar(alvo_dir: Vector3) -> void:
	if alvo_dir.length_squared() > 0.01:
		look_at(global_position + alvo_dir, Vector3.UP if absf(alvo_dir.normalized().dot(Vector3.UP)) < 0.99 else Vector3.RIGHT)

func _posicionar_x() -> void:
	var k := clampf(idade / float(MeraRegras.PREPARO["X"]), 0.0, 1.0)
	global_position = mao_direita() + Vector3.UP * 0.0
	_orientar(dir)
	scale = Vector3.ONE * lerpf(0.35, 1.0, k)
	if _chama != null:
		MeraVisual.quadro(_chama, int(idade * 18.0))
	GEO.advance(_mats, idade, k)

func _posicionar_c() -> void:
	global_position = mao_direita() + Vector3.UP * 0.1
	var k := clampf(idade / float(MeraRegras.PREPARO["C"]), 0.0, 1.0)
	_corpo.scale = Vector3.ONE * lerpf(0.3, 1.0, k)
	if _chama != null:
		MeraVisual.quadro(_chama, int(idade * 18.0))
	# Prévia: anel no chão no ponto que a mira indica, acendendo conforme a carga.
	if is_instance_valid(_marca):
		var c := _centro_da_mira()
		_marca.global_position = c + Vector3.UP * 0.08
		(_marca.material_override as StandardMaterial3D).albedo_color.a = 0.55 * k * (0.7 + 0.3 * sin(idade * 9.0))

func _posicionar_v() -> void:
	var c := MeraRegras.carga_v(idade) if not ativo else carga
	var r := MeraRegras.raio_sol(c)
	var topo := dono.global_position + Vector3.UP * (MeraRegras.V_ALTURA_SOL + r)
	if not ativo:
		global_position = topo
		_corpo.rotation.y += 0.04
	_ajustar_sol(r, c)
	if is_instance_valid(_chao_sol) and not ativo:
		var solo := MeraVisual.chao(get_tree(), dono.global_position, [dono.get_rid()])
		_chao_sol.global_position = (solo if solo != Vector3.INF else dono.global_position) + Vector3.UP * 0.05
		_chao_sol.scale = Vector3.ONE * lerpf(1.0, 3.2, c)
	GEO.advance(_mats, idade + tempo, 0.4 + 0.6 * c)

func _ajustar_sol(r: float, c: float) -> void:
	if _nucleo != null:
		_nucleo.scale = Vector3.ONE * r
	if _disco != null:
		(_disco.mesh as QuadMesh).size = Vector2.ONE * r * 4.4
	if _coroa != null:
		_coroa.scale = Vector3.ONE * r
		_coroa.rotation.y += 0.02
	if _brasas != null:
		_brasas.emission_sphere_radius = r * 1.6
	_corpo.scale = Vector3.ONE * (1.0 + 0.04 * sin((idade + tempo) * 11.0) * (0.5 + c))

## Ponto do chão que a mira escolhe para o centro do Enjōmō (limitado a C_DISTANCIA, parando em parede).
func _centro_da_mira() -> Vector3:
	var f := _direcao_h()
	var origem := dono.global_position + Vector3.UP * 1.0
	var alvo := origem + f * MeraRegras.C_DISTANCIA
	var q := PhysicsRayQueryParameters3D.create(origem, alvo, GradeVoxel.CAMADA_MUNDO)
	q.exclude = [dono.get_rid()]
	var bateu: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	if not bateu.is_empty():
		var d := maxf(MeraRegras.C_DISTANCIA_MIN, origem.distance_to(bateu.position) - 0.6)
		alvo = origem + f * d
	var solo := MeraVisual.chao(get_tree(), alvo, [dono.get_rid()])
	return solo if solo != Vector3.INF else Vector3(alvo.x, dono.global_position.y, alvo.z)

# ============================================================ soltar
func soltar(direcao: Vector3, ponto_c := Vector3.INF, carga_v := -1.0) -> void:
	dir = direcao.normalized() if direcao.length_squared() > 0.01 else Vector3.FORWARD
	ativo = true
	tempo = 0.0
	match tecla:
		"V": carga = carga_v if carga_v >= 0.0 else MeraRegras.carga_v(idade)
		"C":
			centro = ponto_c if ponto_c != Vector3.INF else _centro_da_mira()
			if is_instance_valid(_marca):
				_marca.queue_free()
	if tecla == "X":
		_orientar(dir)

func _physics_process(dt: float) -> void:
	if not is_instance_valid(dono) or not is_instance_valid(componente) or dono.morrendo:
		_limpar()
		queue_free()
		return
	if not ativo:
		idade += dt
		_posicionar()
		return
	tempo += dt
	match tecla:
		"X": _passo_x(dt)
		"C": _passo_c(dt)
		"V": _passo_v(dt)

func _limpar() -> void:
	if is_instance_valid(_marca):
		_marca.queue_free()
	if is_instance_valid(_chao_sol):
		_chao_sol.queue_free()
	for s in _segmentos:
		if is_instance_valid(s.no):
			s.no.queue_free()

func _exit_tree() -> void:
	_limpar()

# ============================================================ X — HIKEN
func _passo_x(dt: float) -> void:
	var imp := float(MeraRegras.IMPACTO["X"])
	if tempo < imp:
		# Fase 1 (o braço estica): o punho sai do quadril e chega à frente do peito junto com o quadro de impacto da pose.
		var k := tempo / imp
		global_position = mao_direita().lerp(dono.global_position + Vector3.UP * 1.25 + dir * 1.5, k * k * (3.0 - 2.0 * k))
		scale = Vector3.ONE * lerpf(1.0, 1.25, k)
		MeraVisual.quadro(_chama, int(tempo * 30.0))
		return
	if not nasceu:
		nasceu = true
		MeraVisual.estouro(get_tree(), global_position, 22, 0.8, 5.0)        # clarão de saída do punho
		MeraVisual.som(get_tree(), "mera_hiken", global_position, 1.0, -6.0)
		GuraTremor.perto(get_tree(), global_position, 18.0, 0.05, 0.25)
	scale = Vector3.ONE * 1.25
	_voar_x(dt)

func _voar_x(dt: float) -> void:
	var inicio := global_position
	var passo := minf(MeraRegras.X_VELOCIDADE * dt, MeraRegras.X_ALCANCE - percorreu)
	var fim := inicio + dir * passo
	percorreu += passo
	global_position = fim
	_orientar(dir)
	MeraVisual.quadro(_chama, int(tempo * 30.0))
	GEO.advance(_mats, tempo, 1.0)
	_rastro_x(inicio, fim)
	var q := PhysicsRayQueryParameters3D.create(inicio, fim, GradeVoxel.CAMADA_MUNDO)
	q.exclude = [dono.get_rid()]
	var bateu: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	if not bateu.is_empty():
		_explodir_x(bateu.position - dir * 0.2, null)
		return
	if com_dano:
		for alvo in MaguAcerto.alvos(get_tree(), dono):
			var ponto := Geometry3D.get_closest_point_to_segment(alvo.global_position + Vector3.UP * 0.9, inicio, fim)
			if AlvosDeGolpe.distancia_ao_corpo(alvo, ponto) <= MeraRegras.X_RAIO:
				_explodir_x(ponto, alvo)
				return
	if percorreu >= MeraRegras.X_ALCANCE:
		_explodir_x(fim, null)

## Rastro: uma língua de fogo deixada a cada ~0,7 m do trajeto, que esmaece onde nasceu (a coluna de fogo atrás do punho).
func _rastro_x(inicio: Vector3, fim: Vector3) -> void:
	if MeraVisual.headless():
		return
	if _ultimo_rastro == Vector3.INF:
		_ultimo_rastro = inicio
	while _ultimo_rastro.distance_to(fim) >= 0.7:
		_ultimo_rastro += (fim - _ultimo_rastro).normalized() * 0.7
		var no := Node3D.new()
		get_tree().current_scene.add_child(no)
		no.global_position = _ultimo_rastro
		var mi := MeraVisual.plano(no, "mera_chama_flipbook_4x4_1024", Vector2(1.3, 1.3), Color(1, 0.7, 0.4, 0.85), true, 4)
		MeraVisual.quadro(mi, randi() % 16)
		var mat := mi.material_override as StandardMaterial3D
		var tw := no.create_tween().set_parallel(true)
		tw.tween_property(mat, "albedo_color:a", 0.0, 0.5)
		tw.tween_property(no, "scale", Vector3.ONE * 0.4, 0.5)
		tw.tween_property(no, "global_position:y", no.global_position.y + 0.7, 0.5)
		tw.chain().tween_callback(no.queue_free)

func _explodir_x(ponto: Vector3, atingido) -> void:
	if terminou:
		return
	terminou = true
	global_position = ponto
	if com_dano:
		if atingido != null and is_instance_valid(atingido):
			_ferir(atingido, MeraRegras.X_DANO_PUNHO, dir * 9.0 + Vector3.UP * 3.0)
		for alvo in MaguAcerto.perto(get_tree(), dono, ponto, MeraRegras.X_RAIO_EXPLOSAO):
			_ferir(alvo, MeraRegras.X_DANO_EXPLOSAO, MaguAcerto.empurrao_de(alvo, ponto, 9.0))
		if is_instance_valid(componente):
			componente.controlador.mostrar_mera("explodir", {"ponto": ponto, "id": id_lancamento})
	_explosao_visual(ponto, MeraRegras.X_RAIO_EXPLOSAO, 0.35)
	queue_free()

## Explosão de fogo reutilizada por X e V: casca expandindo, ondas, língua em domo, brasas, marca no chão e tremor.
func _explosao_visual(ponto: Vector3, raio: float, vida: float) -> void:
	var arv := get_tree()
	MeraVisual.som(arv, "mera_explosao", ponto, 1.0 if raio < 8.0 else 0.8, -3.0)
	GuraTremor.perto(arv, ponto, raio * 4.0, 0.06 + raio * 0.012, 0.3 + raio * 0.04)
	MeraVisual.estouro(arv, ponto, int(30 + raio * 8.0), raio, raio * 1.6)
	MeraVisual.onda(arv, ponto, raio * 1.1, vida + 0.2)
	var solo := MeraVisual.chao(arv, ponto, [dono.get_rid()])
	var base := solo if solo != Vector3.INF else ponto
	MeraVisual.marca(arv, base, raio * 0.8, 7.0)
	if MeraVisual.headless():
		return
	var no := Node3D.new()
	arv.current_scene.add_child(no)
	no.global_position = ponto
	var casca := GEO.shell(no, 1.0, GEO.luminous(Color(1.0, 0.42, 0.06, 0.3), 1.3), 24)
	var mat := casca.material_override as StandardMaterial3D
	GEO.plume(no, 12, raio * 0.35, raio * 0.9, raio * 0.18, GEO.flame_material(raio * 0.9))
	var disco := MeraVisual.plano(no, "mera_sol_disco_1024", Vector2.ONE * raio * 2.0, Color(1, 0.85, 0.6, 0.9), true)
	casca.scale = Vector3.ONE * 0.2
	var tw := no.create_tween().set_parallel(true)
	tw.tween_property(casca, "scale", Vector3.ONE * raio, vida).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(mat, "albedo_color:a", 0.0, vida + 0.25)
	tw.tween_property(disco.material_override, "albedo_color:a", 0.0, vida + 0.3)
	tw.tween_property(no, "scale", Vector3(1.0, 1.35, 1.0), vida + 0.3)
	tw.chain().tween_callback(no.queue_free)

# ============================================================ C — ENJŌMŌ
func _passo_c(_dt: float) -> void:
	var imp := float(MeraRegras.IMPACTO["C"])
	if not nasceu and tempo >= imp:
		nasceu = true
		_montar_anel()
		MeraIncendio.iniciar(dono, centro, com_dano)      # o fogo vive mais que o muro: acende o mapa e fere com dano constante
		MeraVisual.som(get_tree(), "mera_enjomo", centro, 1.0, -4.0)
	if not nasceu:
		global_position = mao_direita()
		return
	var decorrido := tempo - imp
	var desenho := clampf(decorrido / MeraRegras.C_DESENHO, 0.0, 1.0)
	# A cabeça do desenho: onde o braço está "pintando" o círculo agora (chama brilhante + fagulhas).
	var ang_cabeca := _angulo_inicial + desenho * TAU
	var ponta := centro + Vector3(cos(ang_cabeca), 0.0, sin(ang_cabeca)) * MeraRegras.C_RAIO
	_corpo.visible = desenho < 1.0
	global_position = ponta + Vector3.UP * 0.6
	MeraVisual.quadro(_chama, int(tempo * 24.0))
	for i in _segmentos.size():
		var s: Dictionary = _segmentos[i]
		if not s.ativo and desenho >= float(i) / _segmentos.size():
			s.ativo = true
			s.t0 = tempo
			MeraVisual.estouro(get_tree(), s.no.global_position + Vector3.UP * 0.4, 6, 0.4, 2.5)
		if s.ativo:
			_animar_segmento(s, decorrido)
	if decorrido >= MeraRegras.C_DURACAO + 0.7:
		terminou = true
		queue_free()

var _angulo_inicial := 0.0

func _montar_anel() -> void:
	if is_instance_valid(_marca):
		_marca.queue_free()
	# O desenho começa do lado do conjurador e dá a volta (o braço varre o círculo).
	var para_dono := Vector3(dono.global_position.x - centro.x, 0.0, dono.global_position.z - centro.z)
	_angulo_inicial = atan2(para_dono.z, para_dono.x)
	var n := MeraRegras.C_SEGMENTOS
	var largura := TAU * MeraRegras.C_RAIO / n * 1.25
	var malha := MeraVisual.malha("mera_muro_segmento")
	for i in n:
		var ang := _angulo_inicial + float(i) / n * TAU
		var p := centro + Vector3(cos(ang), 0.0, sin(ang)) * MeraRegras.C_RAIO
		var solo := MeraVisual.chao(get_tree(), p, [dono.get_rid()])
		var no := Node3D.new()
		get_tree().current_scene.add_child(no)
		no.global_position = solo if solo != Vector3.INF else Vector3(p.x, centro.y, p.z)
		no.rotation.y = -ang + PI / 2.0       # a largura corre ao longo da tangente do círculo
		no.scale = Vector3(1.0, 0.001, 1.0)
		if not MeraVisual.headless():
			if malha != null:
				var m := GEO.flame_material(2.4)
				_mats.append(m)
				var corpo := GEO.instance(no, malha, m)
				corpo.scale = Vector3(largura / 2.4, MeraRegras.C_ALTURA / 1.6, 1.4)
			for rot in [0.0, PI / 2.0]:
				var q := MeraVisual.plano(no, "mera_muro_chama_512", Vector2(largura, MeraRegras.C_ALTURA), Color(1, 0.8, 0.55, 0.85), false)
				q.position.y = MeraRegras.C_ALTURA * 0.5
				q.rotation.y = rot
				(q.material_override as StandardMaterial3D).uv1_offset.x = randf()
			var b := MeraVisual.brasas(no, 6, 0.6, 1.2, 1.6, 0.0, 0.12)
			b.position.y = 0.5
		_segmentos.append({"no": no, "ativo": false, "t0": 0.0})

func _animar_segmento(s: Dictionary, _decorrido: float) -> void:
	var no: Node3D = s.no
	if not is_instance_valid(no):
		return
	var cresce := clampf((tempo - float(s.t0)) / 0.3, 0.0, 1.0)
	var restante := (tempo - float(MeraRegras.IMPACTO["C"])) - MeraRegras.C_DURACAO
	var some := 1.0 - clampf(restante / 0.7, 0.0, 1.0)
	var oscila := 1.0 + 0.06 * sin(tempo * 9.0 + no.global_position.x)
	no.scale = Vector3(1.0, maxf(0.001, cresce * some * oscila), 1.0)
	GEO.advance(_mats, tempo, cresce * some)
	for f in no.get_children():
		if f is MeshInstance3D and f.material_override is StandardMaterial3D:
			(f.material_override as StandardMaterial3D).uv1_offset.x += 0.012

# ============================================================ V — ENTEI
func _passo_v(dt: float) -> void:
	var imp := float(MeraRegras.IMPACTO["V"])
	var r := MeraRegras.raio_sol(carga)
	if tempo < imp:
		# Fase 1 (o arremesso): o sol desce da cabeça para a frente do peito junto com os braços.
		var k := tempo / imp
		var de := dono.global_position + Vector3.UP * (MeraRegras.V_ALTURA_SOL + r)
		var para := dono.global_position + Vector3.UP * 1.5 + dir * (1.6 + r)
		global_position = de.lerp(para, k * k * (3.0 - 2.0 * k))
		_ajustar_sol(r, carga)
		return
	if not nasceu:
		nasceu = true
		if is_instance_valid(_chao_sol):
			_chao_sol.queue_free()
		MeraVisual.som(get_tree(), "mera_entei", global_position, 1.0, -3.0)
		MeraVisual.estouro(get_tree(), global_position, 40, r, 6.0)
		GuraTremor.perto(get_tree(), global_position, 28.0, 0.1, 0.4)
	_voar_v(dt, r)

func _voar_v(dt: float, r: float) -> void:
	var inicio := global_position
	var passo := minf(MeraRegras.V_VELOCIDADE * dt, MeraRegras.V_ALCANCE - percorreu)
	var fim := inicio + dir * passo
	percorreu += passo
	global_position = fim
	_ajustar_sol(r, carga)
	GEO.advance(_mats, tempo * 2.0, 1.0)
	_corpo.rotation.y += 0.05
	var q := PhysicsRayQueryParameters3D.create(inicio, fim + dir * r * 0.6, GradeVoxel.CAMADA_MUNDO)
	q.exclude = [dono.get_rid()]
	var bateu: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	if not bateu.is_empty():
		_explodir_v(bateu.position - dir * 0.3)
		return
	if com_dano:
		for alvo in MaguAcerto.alvos(get_tree(), dono):
			var ponto := Geometry3D.get_closest_point_to_segment(alvo.global_position + Vector3.UP * 0.9, inicio, fim)
			if AlvosDeGolpe.distancia_ao_corpo(alvo, ponto) <= r:
				_explodir_v(ponto)
				return
	if percorreu >= MeraRegras.V_ALCANCE:
		_explodir_v(fim)

func _explodir_v(ponto: Vector3) -> void:
	if terminou:
		return
	terminou = true
	global_position = ponto
	var raio := MeraRegras.explosao_v(carga)
	if com_dano:
		var dano := MeraRegras.dano_v(carga)
		for alvo in MaguAcerto.perto(get_tree(), dono, ponto, raio):
			var d := clampf(AlvosDeGolpe.distancia_ao_corpo(alvo, ponto) / raio, 0.0, 1.0)
			_ferir(alvo, dano * lerpf(1.0, 0.55, d), MaguAcerto.empurrao_de(alvo, ponto, 13.0))
		if is_instance_valid(componente):
			componente.controlador.mostrar_mera("explodir", {"ponto": ponto, "id": id_lancamento, "carga": carga})
	_explosao_visual(ponto, raio, 0.55)
	_chuva_de_brasas(ponto, raio)
	queue_free()

## Fogo que fica no chão depois do Entei: brasas caindo por ~2,5 s na área da explosão.
func _chuva_de_brasas(ponto: Vector3, raio: float) -> void:
	if MeraVisual.headless():
		return
	var no := Node3D.new()
	get_tree().current_scene.add_child(no)
	no.global_position = ponto + Vector3.UP * raio * 0.6
	var p := MeraVisual.brasas(no, 90, raio * 0.8, 1.4, -1.0, 0.0, 0.16)
	p.gravity = Vector3(0, -5.0, 0)
	p.direction = Vector3.DOWN
	p.spread = 25.0
	get_tree().create_timer(2.5).timeout.connect(func() -> void:
		if is_instance_valid(p): p.emitting = false)
	get_tree().create_timer(4.2).timeout.connect(no.queue_free)

# ============================================================ dano
func _ferir(alvo: Node3D, dano: float, impulso: Vector3, queimar := true) -> void:
	MeraEfeito.ferir(alvo, dano, impulso, global_position, dono, queimar)

## Dano da Mera (só servidor). Impulso zero NÃO trava o alvo: fogo constante fere sem empurrar.
static func ferir(alvo: Node3D, dano: float, impulso: Vector3, origem: Vector3, autor: Player, queimar := true) -> void:
	if not is_instance_valid(alvo) or dano <= 0.0:
		return
	dano *= FatorDeTecnica.de(autor)                       # técnica acompanha o nível (09/12/2026)
	var spec := DamageSpec.avulso(dano).para_cast()
	var aplicado := CombatResolver.aplicar(alvo, dano, spec.cast_id, 0.0, origem, impulso, 0.0, 0.0, false, null, autor, false)
	CombatResolver.encerrar(spec.cast_id)
	if aplicado <= 0.0:
		return
	if alvo is CharacterBody3D and impulso != Vector3.ZERO:
		(alvo as CharacterBody3D).velocity = impulso
	if queimar:
		_queimar(alvo)

static func _queimar(alvo: Node3D) -> void:
	if alvo.has_node("MeraQueimadura"):
		return
	var spec := DamageSpec.avulso(MeraRegras.QUEIMADURA_DPS * MeraRegras.QUEIMADURA_SEGUNDOS).para_cast()
	var queima: Node = load("res://src/effects/BurnStatus.gd").new()
	queima.name = "MeraQueimadura"
	alvo.add_child(queima)
	queima.setup(alvo, MeraRegras.QUEIMADURA_SEGUNDOS, MeraRegras.QUEIMADURA_DPS * 2.0, spec)
	alvo.get_tree().create_timer(MeraRegras.QUEIMADURA_SEGUNDOS + 0.6).timeout.connect(func() -> void: CombatResolver.encerrar(spec.cast_id))
