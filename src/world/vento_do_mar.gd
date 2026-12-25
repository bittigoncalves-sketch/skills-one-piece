class_name VentoDoMar
extends Node3D
## VENTO E CHUVA NO MAR (17/12/2026, pedido do dono). O vento muda de rumo devagar e sopra mais forte nas horas de mar agitado; a chuva vem em
## pancadas (mais comuns à noite). Só se VÊ e se OUVE sobre o mar, perto da câmera. O navio lê `fator_de_velocidade`; o oceano, a `chuva`.
const GRUPO := "clima_do_mar"
const BONUS_A_FAVOR := 0.4
const PENA_CONTRA := 0.3
const SEM_VELAS := 0.4            # velas recolhidas: corrente e remo, o navio nunca fica parado
const CHANCE_DE_DIA := 0.15
const CHANCE_DE_NOITE := 0.35
const GOTAS := 1800

var rumo := 0.0                   # rad: PARA onde o vento sopra (0 = +Z)
var forca := 0.3                  # 0..1
var chuva := 0.0                  # 0..1
var molha := 0.0                  # chuva onde a câmera está (0 em terra): o céu fecha por ela
var automatico := true            # o convidado e os testes recebem/definem os valores
var _rumo_alvo := 0.0
var _troca_de_rumo := 0.0
var _pancada := 0.0               # s de chuva que faltam
var _proximo_sorteio := 90.0
var _gotas: GPUParticles3D
var _riscos: GPUParticles3D
var _som: AudioStreamPlayer


func _ready() -> void:
	add_to_group(GRUPO)
	rumo = randf() * TAU
	_rumo_alvo = rumo
	_gotas = _particulas(GOTAS, Vector3(0.025, 0.55, 0.025), Color(0.72, 0.82, 0.95), 1.0, Vector3(22, 1, 22))
	_riscos = _particulas(60, Vector3(0.012, 0.9, 0.012), Color(0.95, 0.98, 1.0), 1.4, Vector3(20, 4, 20))
	_som = AudioStreamPlayer.new()
	_som.stream = _ruido()
	_som.volume_db = -60.0
	add_child(_som)


## Vetor horizontal do vento (para onde sopra).
func direcao() -> Vector3:
	return Vector3(sin(rumo), 0.0, cos(rumo))


static func fator(frente: Vector3, vento: Vector3, intensidade: float, velas: float) -> float:
	var a_favor := Vector2(frente.x, frente.z).normalized().dot(Vector2(vento.x, vento.z).normalized())
	var peso := a_favor * (BONUS_A_FAVOR if a_favor > 0.0 else PENA_CONTRA)
	return lerpf(SEM_VELAS, 1.0, velas) * (1.0 + peso * velas * lerpf(0.5, 1.0, intensidade))


func fator_de_velocidade(frente: Vector3, velas: float) -> float:
	return fator(frente, direcao(), forca, velas)


## "de popa", "de través" ou "de proa" para um barco que aponta para `frente`.
func como_chega(frente: Vector3) -> String:
	var a := Vector2(frente.x, frente.z).normalized().dot(Vector2(direcao().x, direcao().z))
	return "de popa" if a > 0.5 else ("de proa" if a < -0.5 else "de través")


func nos() -> int:
	return roundi(4.0 + forca * 26.0)


func tempestade(segundos: float) -> void:
	_pancada = maxf(_pancada, segundos)


func _process(delta: float) -> void:
	if automatico:
		_evoluir(delta)
	_mostrar()


func _evoluir(delta: float) -> void:
	var ciclo := get_tree().get_first_node_in_group("ciclo_dia_noite") as CicloDiaNoite
	var hora := ciclo.hora if ciclo != null else 12.0
	_troca_de_rumo -= delta
	if _troca_de_rumo <= 0.0:
		_troca_de_rumo = randf_range(90.0, 180.0)
		_rumo_alvo = rumo + randf_range(-1.4, 1.4)
	rumo = rotate_toward(rumo, _rumo_alvo, 0.03 * delta)
	_pancada = maxf(0.0, _pancada - delta)
	_proximo_sorteio -= delta
	if _proximo_sorteio <= 0.0:
		_proximo_sorteio = randf_range(120.0, 240.0)
		if randf() < (CHANCE_DE_NOITE if hora >= 18.0 or hora < 5.0 else CHANCE_DE_DIA):
			tempestade(randf_range(60.0, 150.0))
	chuva = move_toward(chuva, 1.0 if _pancada > 0.0 else 0.0, delta / 8.0)
	var da_hora: float = preload("res://src/world/oceano_historia.gd").ondas_na_hora(hora).x
	forca = move_toward(forca, clampf((da_hora - 0.4) / 1.6 + chuva * 0.2, 0.15, 1.0), 0.1 * delta)


## Chuva e riscos de vento acompanham a câmera, e somem em terra.
func _mostrar() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var p := camera.global_position
	var no_mar := 0.0 if is_nan(AguaDoMundo.nivel_em(p.x, p.z)) else 1.0
	var agua := get_tree().current_scene.get_node_or_null("Oceano") if get_tree().current_scene != null else null
	if agua != null:
		no_mar = smoothstep(4.0, 30.0, float(agua.distancia_da_costa(Vector2(p.x, p.z))))
	molha = chuva * no_mar
	_gotas.global_position = p + Vector3.UP * 14.0
	_gotas.emitting = molha > 0.02
	_gotas.amount_ratio = clampf(molha, 0.01, 1.0)
	(_gotas.process_material as ParticleProcessMaterial).direction = (Vector3.DOWN + direcao() * forca * 0.5).normalized()
	_riscos.global_position = p + Vector3.UP * 1.5
	_riscos.emitting = no_mar > 0.1 and forca > 0.3 and PerfilGrafico.ligada("vento")
	_riscos.amount_ratio = clampf(forca * no_mar, 0.01, 1.0)
	(_riscos.process_material as ParticleProcessMaterial).direction = direcao()
	_som.volume_db = linear_to_db(maxf(molha * 0.25 + forca * no_mar * 0.05, 0.001))
	if _som.volume_db > -50.0 and not _som.playing and DisplayServer.get_name() != "headless":
		_som.play()


func _particulas(quantas: int, tamanho: Vector3, cor: Color, vida: float, caixa: Vector3) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = quantas
	p.lifetime = vida
	p.local_coords = false
	p.emitting = false
	p.visibility_aabb = AABB(Vector3(-40, -30, -40), Vector3(80, 60, 80))
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = caixa
	m.spread = 2.0
	m.initial_velocity_min = 16.0
	m.initial_velocity_max = 20.0
	m.gravity = Vector3.ZERO
	m.particle_flag_align_y = true      # gota e risco deitam no rumo em que vão
	p.process_material = m
	var malha := BoxMesh.new()
	malha.size = tamanho
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED      # opaca: o contorno do jogo apaga material transparente
	malha.material = mat
	p.draw_pass_1 = malha
	p.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Y_TO_VELOCITY
	add_child(p)
	return p


## Um segundo de ruído suave em laço (chuva e vento).
func _ruido() -> AudioStreamWAV:
	var dados := PackedByteArray()
	dados.resize(22050 * 2)
	var anterior := 0.0
	for i in 22050:
		anterior = lerpf(anterior, randf_range(-1.0, 1.0), 0.45)
		dados.encode_s16(i * 2, int(anterior * 14000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = 22050
	s.data = dados
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_end = 22050
	return s
