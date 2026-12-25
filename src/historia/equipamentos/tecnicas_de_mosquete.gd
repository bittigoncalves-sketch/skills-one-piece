class_name TecnicasDeMosquete
extends Node
# ============================================================================
#  Z, X, C e V DO MOSQUETE (19/12/2026). Pedido do dono, pela prancha `remaster/Feitos/Combate com mosquete skills z x c v.png`:
#   Z Tiro Perfurante — atravessa a fila de inimigos, com coice;
#   X Saraivada de Pólvora — esquiva de lado e três tiros em leque;
#   C Quebra-Baioneta — investida com estocada que lança e coronhada em giro (não gasta munição);
#   V Bala Trovão — carrega a bala especial, dispara e explode longe.
#  Filho do `MosqueteDoJogador`. Custos, recargas e danos são escolha minha (o dono não deu números): ajustar no playtest.
# ============================================================================

const NOMES := {"Z": "Tiro perfurante", "X": "Saraivada de pólvora", "C": "Quebra-baioneta", "V": "Bala trovão"}
const CUSTO := {"Z": 20.0, "X": 35.0, "C": 40.0, "V": 60.0}
const RECARGA := {"Z": 4.0, "X": 7.0, "C": 10.0, "V": 18.0}
const MUNICAO := {"Z": 1, "X": 3, "C": 0, "V": 1}       # pólvora e bala gastas
const DANO_Z := 70.0
const DANO_X := 35.0
const DANO_C := [40.0, 45.0]                            # estocada, coronhada
const DANO_V := 130.0
const ESQUIVA_X := 4.0
const INVESTIDA_C := 6.0
const RAIO_DO_GIRO := 2.8
const CARGA_V := 0.9
const ALCANCE_V := 50.0
const RAIO_DA_EXPLOSAO := 6.0

var recarga := {"Z": 0.0, "X": 0.0, "C": 0.0, "V": 0.0}
var usando := ""                      # técnica em andamento ("" = nenhuma)
var _arma: Node                       # o MosqueteDoJogador
var _j: CharacterBody3D
var _fila: Array = []                 # [instante, Callable] ainda por acontecer
var _t := 0.0
var _passo := Vector3.ZERO            # m/s do deslocamento em curso
var _passo_ate := 0.0
var _brilho: OmniLight3D


func _ready() -> void:
	_arma = get_parent()
	_j = _arma.get_parent() as CharacterBody3D


func disponivel() -> bool:
	return _arma != null and _arma.na_mao()


func estado_da_tecla(slot: String) -> Dictionary:
	var custo: float = CUSTO[slot]
	return {"recarga": float(recarga[slot]), "recarga_total": float(RECARGA[slot]), "custo": custo,
		"bloqueada": float(_j.max_energy) + 0.001 < custo,
		"sem_energia": float(_j.energy) + 0.001 < custo or not _tem_municao(int(MUNICAO[slot]))}


func _tem_municao(n: int) -> bool:
	var inv = _arma.progressao.inventario
	return n == 0 or (inv.contar(ItensDePolvora.tag("polvora")) >= n and inv.contar(ItensDePolvora.tag("bala")) >= n)


## true se a técnica começou (só então cobra munição, energia e recarga).
func usar(slot: String) -> bool:
	if not disponivel() or not CUSTO.has(slot) or usando != "" or float(recarga[slot]) > 0.0 or not _j.call("corpo_livre_para_golpe"):
		return false
	if float(_j.energy) + 0.001 < float(CUSTO[slot]):
		return false
	var n := int(MUNICAO[slot])
	if not _tem_municao(n):
		_arma.avisar("Mosquete: faltam %d de pólvora e bala" % n)
		return false
	if n > 0:
		var inv = _arma.progressao.inventario
		inv.remover(ItensDePolvora.tag("polvora"), n)
		inv.remover(ItensDePolvora.tag("bala"), n)
		_arma.progressao.mudou.emit()
	_j.call("gastar_energia", float(CUSTO[slot]))
	recarga[slot] = float(RECARGA[slot])
	usando = slot
	_t = 0.0
	_fila.clear()
	_virar_para_a_mira()
	match slot:
		"Z": _z()
		"X": _x()
		"C": _c()
		"V": _v()
	return true


func _z() -> void:
	_j.set_meta("mosquete_mirando", true)
	_fila = [[0.25, func() -> void:
		var dir := _direcao()
		if absf(dir.y) < 0.35:                  # a câmera olha um pouco de cima: sem isto a linha morria no chão atrás do 1º alvo
			dir = Vector3(dir.x, 0.0, dir.z).normalized()
		_perfurar(dir)
		_deslocar(-_frente() * 1.4, 0.18)                       # coice
		_tremer(0.18)], [0.6, _fim]]


## Acerto em LINHA até a primeira parede: projétil rápido só enxerga um corpo por quadro e pulava o terceiro da fila. A bala é só o desenho.
func _perfurar(dir: Vector3) -> void:
	var origem: Vector3 = _arma.boca()
	var espaco := _j.get_world_3d().direct_space_state
	var fora: Array[RID] = [_j.get_rid()]
	var fim := origem + dir * 80.0
	for i in 16:                                     # o raio pula quem leva dano e para no que não leva
		var q := PhysicsRayQueryParameters3D.create(origem, origem + dir * 80.0, 1, fora)
		var r := espaco.intersect_ray(q)
		if r.is_empty():
			break
		if not (r["collider"] as Object).has_method("take_damage"):
			fim = r["position"]
			break
		fora.append(r["rid"])
	var comprimento := maxf(origem.distance_to(fim), 0.5)
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(0.7, 0.9, comprimento)
	var zona := DamageZone.new()
	_j.get_parent().add_child(zona)
	zona.global_position = (origem + fim) * 0.5
	zona.look_at(fim, Vector3.UP if absf(dir.y) < 0.99 else Vector3.RIGHT)
	zona.setup(DANO_Z * _fator(), 6.0, Vector3.ZERO, 0.12, _j, 0.0, caixa)
	zona.sem_janela_de_acerto = true
	zona.override_kb_dir = dir
	var desenho := _arma.bala(dir, 0.0, 150.0, comprimento, true, Color(0.5, 0.95, 1.0)) as DamageZone
	desenho.monitoring = false
	desenho.scale = Vector3(2.0, 2.0, 2.0)


func _x() -> void:
	var lado := _frente().cross(Vector3.UP)
	if Input.is_physical_key_pressed(KEY_A):
		lado = -lado
	_deslocar(lado * ESQUIVA_X, 0.28)
	_j.set_meta("mosquete_mirando", true)
	_fila = [[0.3, func() -> void:
		_virar_para_a_mira()
		var d := _direcao()
		for graus in [-14.0, 0.0, 14.0]:
			var tiro := _arma.bala(d.rotated(Vector3.UP, deg_to_rad(graus)), DANO_X * _fator(), 110.0, 40.0, false, Color(1.0, 0.75, 0.25)) as DamageZone
			tiro.sem_janela_de_acerto = true
		_tremer(0.2)], [0.65, _fim]]


func _c() -> void:
	_j.call("tocar_clipe_de_golpe", Esgrima.CLIPE % "z")
	_deslocar(_frente() * INVESTIDA_C, 0.3)
	_fila = [
		[0.3, func() -> void:
			_golpe(_j.global_position + _frente() * 1.4 + Vector3.UP, 1.6, DANO_C[0] * _fator(), 9.0, Vector3.UP)      # estocada que lança
			_tremer(0.15)],
		[0.5, func() -> void: _j.call("tocar_clipe_de_golpe", Esgrima.CLIPE % "c")],
		[0.85, func() -> void:
			_golpe(_j.global_position + Vector3.UP, RAIO_DO_GIRO, DANO_C[1] * _fator(), 11.0, Vector3.ZERO)             # coronhada em giro
			_anel(_j.global_position + Vector3.UP, RAIO_DO_GIRO, Color(0.9, 0.95, 1.0))
			_tremer(0.25)],
		[1.2, _fim]]


func _v() -> void:
	_j.set_meta("mosquete_mirando", true)
	_brilho = OmniLight3D.new()
	_brilho.light_color = Color(0.35, 0.65, 1.0)
	_brilho.omni_range = 6.0
	_brilho.light_energy = 0.0
	_j.add_child(_brilho)
	_brilho.position = Vector3(0.0, 1.3, -0.9)
	_brilho.create_tween().tween_property(_brilho, "light_energy", 6.0, CARGA_V)
	_fila = [[CARGA_V, func() -> void:
		_virar_para_a_mira()
		var tiro := _arma.bala(_direcao(), 0.0, 90.0, ALCANCE_V, false, Color(0.45, 0.75, 1.0)) as DamageZone
		tiro.scale = Vector3.ONE * 2.5
		var mundo := _j.get_parent()
		var onde := [tiro.global_position]
		var detonar := func(ponto: Vector3) -> void:            # uma vez só: a bala pode encostar em dois corpos no mesmo quadro
			if not tiro.has_meta("explodiu"):
				tiro.set_meta("explodiu", true)
				_explodir.call_deferred(mundo, ponto)
		tiro.collided_with_any.connect(func(_b: Node3D) -> void: detonar.call(tiro.global_position))
		# Sem acertar nada, detona no fim do alcance.
		var seguir := tiro.create_tween().set_loops()
		seguir.tween_callback(func() -> void: onde[0] = tiro.global_position).set_delay(0.05)
		tiro.tree_exiting.connect(func() -> void: detonar.call(onde[0]))
		if is_instance_valid(_brilho):
			_brilho.queue_free()
		_deslocar(-_frente() * 2.0, 0.22)
		_tremer(0.45)], [CARGA_V + 0.45, _fim]]


func _explodir(mundo: Node, onde: Vector3) -> void:
	if not is_instance_valid(mundo) or not mundo.is_inside_tree() or not is_instance_valid(_j):
		return
	var zona := _golpe(onde, RAIO_DA_EXPLOSAO, DANO_V * _fator(), 14.0, Vector3.ZERO)
	zona.exige_linha_de_visao = false
	_anel(onde, RAIO_DA_EXPLOSAO, Color(0.45, 0.75, 1.0))
	_anel(onde + Vector3.UP * 2.0, RAIO_DA_EXPLOSAO * 0.5, Color(0.85, 0.95, 1.0))
	var luz := OmniLight3D.new()
	luz.light_color = Color(0.4, 0.7, 1.0)
	luz.omni_range = 14.0
	luz.light_energy = 8.0
	mundo.add_child(luz)
	luz.global_position = onde + Vector3.UP
	var t := luz.create_tween()
	t.tween_property(luz, "light_energy", 0.0, 0.5)
	t.tween_callback(luz.queue_free)
	var som := get_node_or_null("/root/AudioFX")
	if som != null and som.has_method("pistol"):
		som.call("pistol", mundo, onde, 0.45)          # mais grave: estrondo
	_tremer(0.5)


## Golpe parado (esfera) por um instante, como o soco: acerta cada corpo uma vez.
func _golpe(onde: Vector3, raio: float, dano: float, empurrao: float, rumo_do_empurrao: Vector3) -> DamageZone:
	var zona := DamageZone.new()
	_j.get_parent().add_child(zona)
	zona.global_position = onde
	zona.setup(dano, empurrao, Vector3.ZERO, 0.15, _j, raio)
	zona.corpo_a_corpo = true
	zona.sem_janela_de_acerto = true
	zona.override_kb_dir = rumo_do_empurrao
	if rumo_do_empurrao == Vector3.UP:
		zona.derruba = 0.9
	return zona


func _anel(onde: Vector3, raio: float, cor: Color) -> void:
	var m := MeshInstance3D.new()
	var toro := TorusMesh.new()
	toro.inner_radius = 0.85
	toro.outer_radius = 1.0
	m.mesh = toro
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(cor, 0.85)
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_j.get_parent().add_child(m)
	m.global_position = onde
	m.scale = Vector3.ONE * 0.3
	var t := m.create_tween().set_parallel()
	t.tween_property(m, "scale", Vector3.ONE * raio, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(mat, "albedo_color:a", 0.0, 0.35)
	t.chain().tween_callback(m.queue_free)


func _fim() -> void:
	usando = ""
	_j.remove_meta("mosquete_mirando")


func _fator() -> float:
	return float(_j.get_meta("fator_combate", 1.0))


func _frente() -> Vector3:
	var yaw := float(_j.get("_yaw"))
	return Vector3(-sin(yaw), 0.0, -cos(yaw))


func _virar_para_a_mira() -> void:
	var rumo: Vector3 = _j.call("_aim_target_point") - _j.global_position
	rumo.y = 0.0
	if rumo.length_squared() > 0.01:
		_j.set("_yaw", atan2(-rumo.x, -rumo.z))


func _direcao() -> Vector3:
	return (_j.call("_aim_target_point") - _arma.boca()).normalized()


func _deslocar(total: Vector3, segundos: float) -> void:
	_passo = total / segundos
	_passo_ate = _t + segundos


func _tremer(forca: float) -> void:
	var ex = _j.get("combate_direcional")
	if ex != null and ex.ator != null:
		ex.ator.tremer_camera(forca)


func _physics_process(delta: float) -> void:
	for slot in recarga:
		recarga[slot] = maxf(0.0, float(recarga[slot]) - delta)
	if usando == "":
		return
	_t += delta
	if _t <= _passo_ate:
		var passo := _passo * delta
		var batida := _j.move_and_collide(passo)
		if batida != null:                            # o chão encosta a cada quadro: desliza; parede de frente segura
			_j.move_and_collide(batida.get_remainder().slide(batida.get_normal()))
	while not _fila.is_empty() and _t >= float(_fila[0][0]):
		(_fila.pop_front()[1] as Callable).call()
