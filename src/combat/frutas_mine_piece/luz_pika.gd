extends Node3D
## ProjectileLaserEntity (Mine Piece v14) — a flecha de luz do Yasakani no Magatama: sem
## gravidade, 8 blocos/tick, perfura 50 corpos; o dano é o da flecha do Minecraft
## (ceil(velocidade × dano base) = ceil(8 × 0,6 × DamageFix)); ao bater no chão/parede
## explode (ProjectileLaserProjectileHitsBlock: partículas, som, blocos → marca) e some.
## Adaptação: a flecha do Minecraft vive até bater; aqui some depois de 3 s no ar.
const B := preload("res://src/combat/goro_mine_piece/mundo_mine_piece.gd")
const PASTA := "res://assets/mine_piece/frutas/pika/"
const VIDA_MAXIMA := 60
const COMPRIMENTO_DO_RASTRO := 1.6      # o dardo de luz vira um traço com cauda (antes 0,6 m: lia como ponto amarelo a distância)

static var _contador_de_dardos := 0
var c
var rumo := Vector3.FORWARD    # blocos/tick
var dano := 6.0                # unidades do mod
var cnt6 := 0.0
var _furou := 0
var _ticks := 0
var _tempo := 0.0
var _visual: MeshInstance3D
var _tremeu := false
## Mira assistida (06/12/2026): a flecha curva até `GIRO_POR_TICK` rad por tick em direção ao alvo guia (com um deslocamento próprio para a rajada
## espalhar pelo corpo) enquanto estiver a mais de 1,2 m dele.
var guia: Node3D = null
var guia_deslocamento := Vector3.ZERO
const GIRO_POR_TICK := 0.42           # ~24°: em 3–4 ticks (0,2 s) a flecha já aponta para o alvo
## Cache dos alvos atacáveis por quadro de física e por atirador: antes cada flecha rodava `ataque_em_area` (varredura de todos os alvos +
## `DestruicaoDeEstruturas.golpe`) a CADA 0,88 m de cada passo, e cada flecha de uma rajada de ~90 fazia isso; era +43 ms de física por quadro.
static var _cache := {}


func _ready() -> void:
	_visual = BeamVisual3D.criar(self, global_position, global_position + rumo.normalized() * COMPRIMENTO_DO_RASTRO, 0.07)
	# Medição (02/12/2026): o cilindro padrão tem 64 faces × 2 (núcleo + halo) ≈ 1,2 mil triângulos por flecha — 40 flechas = ~45 mil.
	# Um traço de 7 cm de raio lê igual com 8 faces e sem anéis (~32 triângulos).
	var cil := _visual.mesh as CylinderMesh
	cil.radial_segments = 8
	cil.rings = 1
	# O dardo de luz 3D (Blender, `pika_lanca_de_luz.glb`) à frente do traço: a flecha deixa de ser só uma linha (24/11/2026).
	# Medição renderizada (02/12/2026): ~95 dardos 3D por rajada = +66 mil triângulos. O modelo vai em 1 de cada 6 flechas (com câmera fixa: 1 em 3 ainda somava +45 mil triângulos); todas
	# mantêm o traço com cauda (BeamVisual3D), que é o que lê a distância.
	_contador_de_dardos += 1
	var dardo: Node3D = AssetsDeTecnica.instanciar("pika_lanca_de_luz", 0.7) if _contador_de_dardos % 6 == 0 else null
	if dardo != null:
		add_child(dardo)
		AssetsDeTecnica.orientar_y(dardo, rumo)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(c) or not c.is_inside_tree() or not is_instance_valid(c.ator):
		queue_free()
		return
	_tempo += delta
	while _tempo >= B.TICK and not is_queued_for_deletion():
		_tempo -= B.TICK
		_passo()


func _passo() -> void:
	_ticks += 1
	if is_instance_valid(guia):
		var para := AlvosDeGolpe.centro(guia) + guia_deslocamento - global_position
		if para.length() > 1.2:
			var atual := rumo.normalized()
			var quer := para.normalized()
			var ang := atual.angle_to(quer)
			if ang > 0.001:
				rumo = atual.slerp(quer, minf(1.0, GIRO_POR_TICK / ang)) * rumo.length()
	var de := global_position
	var ate := de + rumo * B.METROS_POR_BLOCO
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(de, ate, B.MASCARA_MUNDO, [c.ator.get_rid()]))
	var fim: Vector3 = hit.position if not hit.is_empty() else ate
	# Corpos no caminho (perfura até 50): UMA varredura do segmento contra os alvos do quadro (cache); só quem está no caminho paga o golpe completo.
	for alvo in _alvos_do_quadro():
		if not is_instance_valid(alvo):
			continue
		var centro := AlvosDeGolpe.centro(alvo)
		var ponto := Geometry3D.get_closest_point_to_segment(centro, de, fim)
		if centro.distance_to(ponto) > 3.0 or not B.no_cubo(alvo, ponto, 1.0):
			continue
		if not _tremeu:
			_tremeu = true                       # 1ª vez que esta flecha atravessa alguém: tremor leve (a rajada soma, com teto)
			TremorDeImpacto.em(get_tree(), ponto, 0.2)
		if c.servidor():
			_furou += B.ataque_em_area(c.ator, de, ponto, B.Ataque.new(dano, 1.0, 0.0, false), c.tick,
				c.imunidade, PerfilDeFrutas.escala_do_mod(c.fruta_id), 0.3)
		if _furou >= 50:
			queue_free()
			return
	global_position = fim
	BeamVisual3D.atualizar(_visual, fim - rumo.normalized() * COMPRIMENTO_DO_RASTRO, fim)
	if not hit.is_empty():
		_explodir(fim)
	elif _ticks > VIDA_MAXIMA:
		queue_free()


func _alvos_do_quadro() -> Array:
	var chave: int = c.ator.get_instance_id()
	var quadro := Engine.get_physics_frames()
	var e: Array = _cache.get(chave, [-1, []])
	if int(e[0]) != quadro:
		var lista := []
		for alvo in AlvosDeGolpe.todos(get_tree()):
			if alvo != c.ator and B.atacavel(c.ator, alvo):
				lista.append(alvo)
		e = [quadro, lista]
		_cache[chave] = e
	return e[1]


func _explodir(onde: Vector3) -> void:
	TremorDeImpacto.em(get_tree(), onde, 0.08)      # cada flecha é leve; a rajada soma (com teto) no CameraRig
	var k6 := 1.0 + cnt6 * 0.1
	VfxFrutaMinePiece.particulas(self, PASTA + "particle_light_large.png", 5, onde, int(round(k6)) + 1,
		Vector3.ONE * 0.1, 0.0, 0.4, 0.8, 4, true)
	VfxFrutaMinePiece.particulas(self, PASTA + "particle_light_small.png", 5, onde, int(round(4.0 * k6)),
		Vector3.ONE * 0.1, 2.0 * k6, 0.4, 0.3, 12, true)
	VfxFrutaMinePiece.placa(self, onde, B.m(1.0), Color(0.1, 0.08, 0.02, 0.35), 4.0)
	if randf() < 0.25:   # 8 flechas por tick: um som a cada quatro estouros basta
		VfxFrutaMinePiece.som(self, PASTA + "sons/pika_luz_estouro.wav", onde, 0.5 * k6, randf_range(0.85, 1.2))
	queue_free()
