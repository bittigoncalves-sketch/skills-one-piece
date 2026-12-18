class_name GoroTempestade
extends Node3D
## V da Goro = Mamaragan em ÁREA MIRADA (02/12/2026, pedido do dono; portado do Unreal `GoroAbilities.cpp`). Substitui os 60 s de tempestade
## canalizada em volta do jogador: círculo telegrafado no chão onde se mira; após o aviso, a nuvem solta raios por 5 s dentro do círculo
## (metade deles cai sobre quem está lá). Sem canalizar, sem prender o conjurador; logia sem intangibilidade.
## Paleta da fruta (GoroFX): nuvem AZUL-ESCURA opaca, raio amarelo-branco aditivo.
## ÁREA MAIOR (05/12/2026, bug dos jogadores de teste: "Mamaragan ruim, pouca área comparada ao Sango"): o Sango cobre ~13 m em volta do
## ponto (raios a ±10 blocos, cada um com cubo de 10 blocos); o V tinha 8 m e descarga de 2,6 m. Agora 14 m e 3,6 m, com raios mais
## frequentes para a densidade por m² ficar parecida (0,2 s em 8 m ≈ 0,065 s em 14 m; usamos 0,08 s).
const RAIO := 14.0
const AVISO := 1.0
const DURACAO := 5.0
const A_CADA := 0.08
const RAIO_DO_RAIO := 3.6
const DANO := 60.0                 # escala do mod, como Vari/El Thor/Sango (16 era a escala do Unreal: o V dava 64 por 800 de energia — 0,08/energia contra 0,6 do El Thor; ciclo 15, 02/12/2026)
const TETO := 360.0                # por alvo: ~1 El Thor e pouco; a área é onde o V compensa (5 alvos ≈ 1500)
const ELEVA := 3.0
const CHANCE_NO_ALVO := 0.5
const ALTURA_DA_NUVEM := 14.0
const MIRA_MAX := 30.0
const MIRA_MIN := 4.0

var dono: Node3D                 # o Player
var goro: Node                   # GoroGoroMinePiece (som e réplica)
var com_dano := false
var idade := 0.0
var raios := 0                   # raios caídos (testes)
var acertos := 0
var _relogio := 0.0
var _tomado := {}
var _disco: MeshInstance3D
var _mat_disco: StandardMaterial3D
var _borda: MeshInstance3D


static func criar(autor: Node3D, controlador: Node, centro: Vector3, dano: bool) -> GoroTempestade:
	var t := GoroTempestade.new()
	t.dono = autor
	t.goro = controlador
	t.com_dano = dano
	autor.get_tree().current_scene.add_child(t)
	t.global_position = centro
	return t


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_disco = MeshInstance3D.new()                                         # o disco que avisa onde os raios vão cair
	var cil := CylinderMesh.new()
	cil.top_radius = RAIO
	cil.bottom_radius = RAIO
	cil.height = 0.04
	cil.radial_segments = 48
	_disco.mesh = cil
	_mat_disco = GoroFX.volt_material(GoroFX.STORM_GLOW, 0.6)
	_mat_disco.albedo_color.a = 0.0
	_disco.material_override = _mat_disco
	_disco.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_disco)
	_disco.position = Vector3.UP * 0.12
	_borda = MeshInstance3D.new()
	var anel := TorusMesh.new()
	anel.inner_radius = RAIO - 0.25
	anel.outer_radius = RAIO
	anel.rings = 48
	anel.ring_segments = 6
	_borda.mesh = anel
	_borda.material_override = GoroFX.volt_material(GoroFX.LIGHTNING_CYAN, 3.0)
	_borda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_borda)
	_borda.position = Vector3.UP * 0.3
	for camada: Array in [[RAIO * 1.05, 26, GoroFX.STORM_NAVY, 0.0], [RAIO * 1.3, 18, GoroFX.STORM_BLUE, 0.9]]:      # nuvem escura no alto (miolo + borda)
		var nuvem := GoroFX.storm_cloud(float(camada[0]), int(camada[1]), camada[2])
		add_child(nuvem)
		nuvem.position = Vector3.UP * (ALTURA_DA_NUVEM + float(camada[3]))
		nuvem.scale = Vector3.ONE * 0.05
		nuvem.create_tween().tween_property(nuvem, "scale", Vector3.ONE, AVISO).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var luz := GoroFX.Flicker.new(GoroFX.STORM_GLOW, 5.0, RAIO * 2.2)
	add_child(luz)
	luz.position = Vector3.UP * (ALTURA_DA_NUVEM - 1.0)


func _physics_process(dt: float) -> void:
	idade += dt
	var fim := AVISO + DURACAO
	if _mat_disco != null:
		var some := clampf(idade / 0.25, 0.0, 1.0) if idade < fim else maxf(0.0, 1.0 - (idade - fim) / 0.6)
		var pulso := 0.55 + 0.45 * absf(sin(idade * 14.0)) if idade < AVISO else 0.35          # no aviso pisca rápido
		_mat_disco.albedo_color.a = 0.55 * some * pulso
	if idade >= AVISO and idade < fim:
		_relogio -= dt
		while _relogio <= 0.0:
			_relogio += A_CADA
			if com_dano:
				_cair(_sortear())
	if idade >= fim + 0.7:
		queue_free()


## Servidor: metade dos raios vai em quem está no círculo; o resto cai em qualquer ponto dele.
func _sortear() -> Vector3:
	var dentro: Array[Node3D] = []
	for alvo in MaguAcerto.alvos(get_tree(), dono):
		var d := alvo.global_position - global_position
		d.y = 0.0
		if d.length() <= RAIO:
			dentro.append(alvo)
	if not dentro.is_empty() and randf() < CHANCE_NO_ALVO:
		var p := dentro[randi() % dentro.size()].global_position
		return Vector3(p.x, global_position.y, p.z)
	var ang := randf() * TAU
	var r := sqrt(randf()) * RAIO
	return global_position + Vector3(cos(ang) * r, 0.0, sin(ang) * r)


## Um raio no ponto: fere (servidor), desenha e avisa os convidados.
func _cair(ponto: Vector3) -> void:
	raios += 1
	var solo := GuraVisual.chao(get_tree(), ponto, [dono.get_rid()] if dono is CollisionObject3D else [], ALTURA_DA_NUVEM, 20.0)
	var em := solo if solo != Vector3.INF else ponto
	desenhar_raio(em)
	if is_instance_valid(goro):
		goro.mostrar_raio_mamaragan(em)
		goro.fx_som(em, "sons/goro_mamaragan_trovao", -8.0)
		goro.fx_tremor(em, 0.3)                                        # cada raio da tempestade bate no chão
	for alvo in MaguAcerto.alvos(get_tree(), dono):
		if AlvosDeGolpe.distancia_ao_corpo(alvo, em + Vector3.UP * 0.9) > RAIO_DO_RAIO:
			continue
		var id := alvo.get_instance_id()
		var dano := clampf(TETO - float(_tomado.get(id, 0.0)), 0.0, DANO)
		if dano <= 0.0:
			continue
		_tomado[id] = float(_tomado.get(id, 0.0)) + dano
		MaguAcerto.ferir(dono, alvo, dano, em, Vector3.UP * ELEVA)
		# Ciclo 22 (02/12): os raios da tempestade CARREGAM a Sobrecarga da Goro (MaguAcerto não passa por ataque_em_area,
		# então o V nunca empilhava). Quem fica no círculo descarrega e o arco salta para quem está perto: a condução da Goro.
		MecanicaDaLogia.ao_ferir(dono, alvo, dano, em)
		acertos += 1


## Só visual (servidor e convidados): o raio da nuvem ao chão, o anel de choque e as fagulhas.
func desenhar_raio(em: Vector3) -> void:
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	var raiz := get_tree().current_scene
	var de := em + Vector3(randf_range(-2.0, 2.0), ALTURA_DA_NUVEM, randf_range(-2.0, 2.0))
	var raio := GoroFX.Bolt.new(de, em, GoroFX.ELECTRIC_YELLOW, 6.0, 10, 0.7, 0.2, 2)
	raiz.add_child(raio)
	raio.global_position = Vector3.ZERO
	raio.get_tree().create_timer(0.12).timeout.connect(func() -> void:
		if is_instance_valid(raio): raio.apagar(0.18))
	GoroFX.shock_ring(raiz, em + Vector3.UP * 0.15, GoroFX.LIGHTNING_CYAN, 3.2, 0.35)
	var faiscas := GoroFX.sparks(14, 0.5, Vector3.UP, 70.0, 3.0, 8.0, 0.12)
	raiz.add_child(faiscas)
	faiscas.global_position = em + Vector3.UP * 0.2
	faiscas.emitting = true
	faiscas.finished.connect(faiscas.queue_free)


## Ponto do chão onde a tempestade cai (mesma regra de mira da White Out).
static func ponto_mirado(olho: Vector3, dir: Vector3, pe: Vector3) -> Vector3:
	return MokuRegras.mira_no_chao(olho, dir, pe, MIRA_MIN, MIRA_MAX)
