extends AkumaGolpe
## BASE DAS TÉCNICAS DE STAND (THE WORLD, HIEROPHANT GREEN): toma o Stand que acompanha o dono, comanda o corpo dele e o devolve no fim.
## O OCEAN MAN tem palco próprio (coreografia do Codex) e não passa por aqui; paralisia e aviso são os mesmos dele.

const Corpo := preload("res://src/combat/akumas/stands/stand_voxel.gd")
const Aviso := preload("res://src/combat/akumas/ocean_man/aviso_paralisado.gd")
const PARALISIA := "res://src/combat/akumas/golpes/frutas/ocean_man.gd"
const SOM_PUNHO := "res://assets/audio/frutas_codex/ocean_man/%s.wav"
const SOM_TENTACULO := "res://assets/audio/terceiros/vefects_tentaculos/SFX_Vefects_Tentacles_%s_01.wav"
const SOM_ARMA := "res://assets/audio/terceiros/ovani/%s.wav"          # Ovani Sound; fora do git
const SOM_ZA := "res://assets/audio/terceiros/soundza/%s.wav"
const EXPLOSAO := "res://assets/textures/terceiros/pd_explosao/explosao.tscn"          # PixelDreamer; fora do git
const Fitas := preload("res://src/combat/akumas/ocean_man/fitas.gd")
const Prontos := preload("res://src/combat/akumas/stands/efeitos_prontos.gd")
const NO_DO_STAND := "StandDaFruta"

var corpo: Node3D
var _guardiao: Node
var _fitas: Node3D
var _travado: Node3D          # só no servidor
var _atravessados: Array = []


func tomar_stand() -> void:
	_guardiao = nativa.get_node_or_null(NO_DO_STAND) if nativa != null else null
	corpo = _guardiao.comandar(self) if _guardiao != null else Corpo.criar(self, fruta)


func devolver_stand() -> void:
	if is_instance_valid(_guardiao):
		_guardiao.devolver(self)
	elif is_instance_valid(corpo):
		corpo.visible = false
	_guardiao = null


## A técnica ainda manda no Stand? (outra mais nova pode tê-lo tomado)
func com_stand() -> bool:
	return is_instance_valid(corpo) and (_guardiao == null or _guardiao.comandado_por() == self)


func _exit_tree() -> void:
	super()
	devolver_stand()


func virar_dono(rumo_: Vector3) -> void:
	if e_dono_local() and dono.get("_yaw") != null and rumo_.length_squared() > 0.0001:
		dono.set("_yaw", atan2(-rumo_.x, -rumo_.z))


## Posição do Stand ao lado do dono: `f` m à frente, `l` m à esquerda.
func ao_lado(f: float, l := 0.45, alto := 0.12) -> Vector3:
	return pes() + dir * f + Vector3.UP.cross(dir) * l + Vector3.UP * alto


func levar(para: Vector3, frente: Vector3, dt: float, pressa := 22.0) -> void:
	if com_stand():
		corpo.colocar(corpo.global_position.lerp(para, 1.0 - exp(-pressa * dt)), frente)


## Trava em quem está mais perto da mira; vira a técnica para ele e põe `ponto` nele.
func travar(alcance: float, graus: float) -> bool:
	var de := peito()
	var para := rumo(de)
	var menor := deg_to_rad(graus * 0.5)
	_travado = null
	for a in AkumaAcerto.alvos(dono.get_tree(), dono):
		var v := AlvosDeGolpe.centro(a) - de
		if v.length() > alcance or v.length_squared() < 0.01 or not visivel(de, a):
			continue
		var plano := Vector3(v.x, 0.0, v.z)
		var ang := v.angle_to(para) if plano.length() > 2.5 else plano.angle_to(Vector3(para.x, 0.0, para.z)) * 0.6
		if ang < menor:
			menor = ang
			_travado = a
	if _travado == null:
		return false
	ponto = AlvosDeGolpe.centro(_travado)
	var r := ponto - de
	mira = r.normalized()
	r.y = 0.0
	if r.length_squared() > 0.04:
		dir = r.normalized()
	return true


func parar(a: Node3D, seg: float) -> void:
	Aviso.mostrar(a, seg)
	if com_dano:
		load(PARALISIA).paralisar(a, seg)


## Quem está na área, em TODOS os peers (o aviso de paralisia aparece para o convidado); dano e controle são só do servidor.
func em_volta(centro: Vector3, raio: float) -> Array[Node3D]:
	return AkumaAcerto.perto(get_tree(), dono, centro, raio)


func na_linha_de_todos(de: Vector3, ate: Vector3) -> Array:
	return em_volta((de + ate) * 0.5, de.distance_to(ate) * 0.5 + 1.0).filter(func(a: Node3D) -> bool: return AkumaGolpe.na_linha(AlvosDeGolpe.centro(a), de, ate, float(g.raio) + 0.6))


func tocar(caminho: String, onde: Vector3, db := -4.0, tom := 1.0) -> void:
	if DisplayServer.get_name() == "headless" or not ResourceLoader.exists(caminho):
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = load(caminho)
	p.volume_db = db
	p.pitch_scale = tom
	p.max_distance = 60.0
	p.unit_size = 9.0
	get_tree().current_scene.add_child(p)
	p.global_position = onde
	p.finished.connect(p.queue_free)
	p.play()


## O corpo dos inimigos não segura a investida (a parede segura).
func atravessar(sim: bool, centro := Vector3.ZERO, raio := 0.0) -> void:
	if not dono is CharacterBody3D:
		return
	if sim:
		_atravessados = em_volta(centro, raio).filter(func(a: Node3D) -> bool: return a is PhysicsBody3D)
	for a in _atravessados:
		if is_instance_valid(a):
			if sim:
				dono.add_collision_exception_with(a)
			else:
				dono.remove_collision_exception_with(a)
	if not sim:
		_atravessados.clear()


## Marca de soco no ar, na mão do Stand.
func batida(onde: Vector3, forte := false) -> void:
	estouro(onde, 0.9 if forte else 0.35, 26 if forte else 8, 9.0 if forte else 4.0)
	Prontos.acerto(get_tree(), onde, -dir, c1, Prontos.Estilo.CRITICO if forte else Prontos.Estilo.FAISCA, 1.9 if forte else 1.0)
	if forte:
		onda(onde, 2.6, 0.35)


## Rastro de um golpe rápido: fita de `de` até `ate` (mesmas do OCEAN MAN).
func rasto(de: Vector3, ate: Vector3, largura: float, tinta: Color, dura := 0.22) -> void:
	if _fitas == null:
		_fitas = Fitas.criar(self)
		_fitas.sozinha = true
	_fitas.lancar(de, ate, largura, Vector2.ZERO, tinta, dura)


## Explosão do pacote PixelDreamer; `raio` em metros. Fica na cena: encerrar o golpe não corta a fumaça. Sem os arquivos, só o estouro comum.
func explodir(onde: Vector3, raio: float) -> void:
	estouro(onde, raio * 0.45, 18, 9.0)
	Prontos.poeira(get_tree(), onde, raio * 1.4)
	if DisplayServer.get_name() == "headless" or not ResourceLoader.exists(EXPLOSAO):
		return
	var e: Node3D = (load(EXPLOSAO) as PackedScene).instantiate()
	get_tree().current_scene.add_child(e)
	e.global_position = onde
	e.scale = Vector3.ONE * raio / 3.0
	for p: GPUParticles3D in e.find_children("*", "GPUParticles3D", true, false):
		p.restart()
	get_tree().create_timer(3.2).timeout.connect(e.queue_free)
