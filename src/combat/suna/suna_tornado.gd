class_name SunaTornado
extends Node3D
## X — Sables: um tornado de areia (coluna do Codex em três planos que giram + grãos). SEGURANDO: nasce no ponto mirado e cresce (segue a mira). Ao soltar
## avança devagar (3,2 s), SUGA e LEVANTA quem está perto, dá dano em tiques (teto por alvo) e atira todos para fora no fim.

var dono: Node3D
var com_dano := true
var ativo := false
var ponto := Vector3.ZERO            # onde o tornado fica enquanto segura (mira)
var dir := Vector3.FORWARD
var presos: Array[Node3D] = []
var _tomado := {}
var _idade := 0.0
var _t_ativo := 0.0
var _tique := 0.0
var _escala := 0.45
var _fx := 0.0
var _funil: Node3D
var _graos: Array = []


static func criar(quem: Node3D, dano: bool) -> SunaTornado:
	var t := SunaTornado.new()
	t.dono = quem
	t.com_dano = dano
	quem.get_tree().current_scene.add_child(t)
	return t


func raio_atual() -> float:
	return SunaRegras.X_RAIO * _escala


func _ready() -> void:
	_funil = Node3D.new()
	add_child(_funil)
	var tex := SunaVisual.textura("redemoinho_areia_256")
	for i in 3:
		SunaVisual.plano(_funil, tex, 5.2, 7.2, float(i) * 60.0, Color(1, 1, 1, 0.95))
	var mat := SunaVisual.material_areia()
	for i in 70:
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		var s := randf_range(0.08, 0.2)
		b.size = Vector3.ONE * s
		m.mesh = b
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_graos.append({"n": m, "h": randf(), "ang": randf() * 360.0, "vel": randf_range(220.0, 420.0), "raio": randf_range(0.75, 1.05)})
	global_position = ponto
	_desenhar()


func atualizar(p: Vector3) -> void:
	ponto = p


func soltar() -> void:
	ativo = true
	_t_ativo = 0.0
	_tique = 0.0
	if is_instance_valid(dono):
		var d := global_position - dono.global_position
		d.y = 0.0
		dir = d.normalized() if d.length_squared() > 0.25 else Vector3.FORWARD


func _chao(p: Vector3) -> Vector3:
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 5.0, p + Vector3.DOWN * 12.0, 1))
	return hit.position if not hit.is_empty() else p


func _physics_process(dt: float) -> void:
	_idade += dt
	if not ativo:
		global_position = _chao(ponto)
		_escala = SunaRegras.escala_segurando(_idade, SunaRegras.PREPARO["X"])
	else:
		_t_ativo += dt
		_escala = 1.0
		global_position = _chao(global_position + dir * SunaRegras.X_VELOCIDADE * dt)
		_funil_de_areia(dt)
		if _t_ativo >= SunaRegras.X_DURACAO:
			_terminar()
			return
	_desenhar()


func _funil_de_areia(dt: float) -> void:
	_fx -= dt
	if _fx <= 0.0:                                                 # areia sobe em espiral pela base do tornado (partículas saindo do chão)
		_fx = 0.08
		SunaVisual.jato(get_tree(), global_position + Vector3(randf_range(-0.9, 0.9), 0.05, randf_range(-0.9, 0.9)), 6, 8.0, 0.1, 1.4, 55.0, 5.0)
	if not com_dano:
		return
	_tique -= dt
	var tick := _tique <= 0.0
	if tick:
		_tique = SunaRegras.X_TIQUE
	for a in SunaAcerto.alvos(get_tree(), dono):
		var d := global_position - a.global_position
		var h := a.global_position.y - global_position.y
		d.y = 0.0
		var dentro := d.length() <= raio_atual() + 3.0 and h > -1.0 and h < SunaRegras.X_ALTURA_MAXIMA + 2.0
		if not dentro:
			presos.erase(a)
			continue
		if not presos.has(a):
			presos.append(a)
		SunaAcerto.carregar(a, global_position, dir * SunaRegras.X_VELOCIDADE, SunaRegras.X_MOLA, SunaRegras.X_VEL_MAXIMA,
			SunaRegras.X_ALTURA_CARGA, SunaRegras.X_LEVANTAR, dt)                      # suga para o eixo, levanta e CARREGA junto
		if tick:
			var id := a.get_instance_id()
			var dano := SunaRegras.permitido(float(_tomado.get(id, 0.0)), SunaRegras.X_DANO_TIQUE, SunaRegras.X_TETO)
			_tomado[id] = float(_tomado.get(id, 0.0)) + dano
			SunaAcerto.ferir_sem_empurrao(dono, a, dano)


func _terminar() -> void:
	for a in presos:
		if is_instance_valid(a):
			SunaAcerto.atirar(a, global_position, SunaRegras.X_ATIRAR, 4.0)       # atirados para fora
	SunaVisual.estouro(get_tree(), global_position + Vector3.UP, 1.5, 80, 7.0)
	queue_free()


func _desenhar() -> void:
	if _funil == null:
		return
	_funil.scale = Vector3.ONE * _escala
	_funil.rotate_y(deg_to_rad(240.0) * get_process_delta_time())
	var altura := 6.5 * _escala
	for g: Dictionary in _graos:
		var ang := deg_to_rad(float(g["ang"]) + Time.get_ticks_msec() * 0.001 * float(g["vel"]) * (1.2 - float(g["h"]) * 0.5))
		var r := lerpf(0.35, SunaRegras.X_RAIO, float(g["h"])) * _escala * float(g["raio"])
		(g["n"] as Node3D).position = Vector3(cos(ang) * r, float(g["h"]) * altura, sin(ang) * r)
