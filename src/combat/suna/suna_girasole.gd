class_name SunaGirasole
extends Node3D
## C — Desert Girasole: areia movediça gigante. SEGURANDO: um anel de areia gira no chão do ponto mirado (segue a mira). Ao soltar vira um poço (6 s) que
## PUXA para o centro, deixa LENTO e DRENA a energia de quem está dentro (dano em tiques com teto por alvo). Quem sai fica livre; no fim todos são cuspidos.

var dono: Node3D
var com_dano := true
var ativo := false
var ponto := Vector3.ZERO
var dentro: Array[Node3D] = []
var _tomado := {}
var _idade := 0.0
var _t_ativo := 0.0
var _tique := 0.0
var _escala := 0.45
var _fx := 0.0
var _disco: MeshInstance3D
var _graos: Array = []
var _giro := 0.0


static func criar(quem: Node3D, dano: bool) -> SunaGirasole:
	var g := SunaGirasole.new()
	g.dono = quem
	g.com_dano = dano
	quem.get_tree().current_scene.add_child(g)
	return g


func _ready() -> void:
	_disco = SunaVisual.disco(self, SunaVisual.textura("areia_movedica_512"), SunaRegras.C_RAIO, 1.0, true)
	var mat := SunaVisual.material_areia()
	for i in 50:
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3.ONE * randf_range(0.1, 0.26)
		m.mesh = b
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_graos.append({"n": m, "ang": randf() * 360.0, "alt": randf(), "raio": randf_range(0.2, 1.0)})
	global_position = ponto
	_desenhar(0.0)


func atualizar(p: Vector3) -> void:
	ponto = p


func soltar() -> void:
	ativo = true
	_t_ativo = 0.0
	_tique = 0.0


func _chao(p: Vector3) -> Vector3:
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 5.0, p + Vector3.DOWN * 12.0, 1))
	return hit.position if not hit.is_empty() else p


func _physics_process(dt: float) -> void:
	_idade += dt
	if not ativo:
		global_position = _chao(ponto) + Vector3.UP * 0.05
		_escala = SunaRegras.escala_segurando(_idade, SunaRegras.PREPARO["C"])
		_desenhar(dt)
		return
	_t_ativo += dt
	_escala = 1.0
	if com_dano:
		_puxar(dt)
	if _t_ativo >= SunaRegras.C_DURACAO:
		_terminar()
		return
	_desenhar(dt)


func _puxar(dt: float) -> void:
	_fx -= dt
	if _fx <= 0.0:                                                  # grãos sobem do poço
		_fx = 0.12
		var ang := randf() * TAU
		var r := sqrt(randf()) * SunaRegras.C_RAIO * 0.9
		SunaVisual.jato(get_tree(), global_position + Vector3(cos(ang) * r, 0.1, sin(ang) * r), 4, 4.0, 0.09, 1.1, 40.0, 3.0)
	_tique -= dt
	var tick := _tique <= 0.0
	if tick:
		_tique = SunaRegras.C_TIQUE
	for a in SunaAcerto.alvos(get_tree(), dono):
		var d := global_position - a.global_position
		var h := a.global_position.y - global_position.y
		d.y = 0.0
		if d.length() > SunaRegras.C_RAIO * 1.05 or absf(h) > 2.5:
			if dentro.has(a):
				dentro.erase(a)
				a.remove_meta("suna_afundado")
			continue
		if not dentro.has(a):
			dentro.append(a)
			a.set_meta("suna_afundado", true)                                           # a areia ENGOLE: preso no lugar (sem andar para os lados)
			SunaVisual.jato(get_tree(), a.global_position, 10, 4.5, 0.1, 1.0, 60.0)
			SunaVisual.som(get_tree(), "suna_afundar", a.global_position, 0.0)
		SunaAcerto.sugar_ao_centro(a, global_position, SunaRegras.C_PUXAO, dt)           # SUGA para o centro (o dano de tique não empurra)
		if tick:
			var id := a.get_instance_id()
			var dano := SunaRegras.permitido(float(_tomado.get(id, 0.0)), SunaRegras.C_DANO_TIQUE, SunaRegras.C_TETO)
			_tomado[id] = float(_tomado.get(id, 0.0)) + dano
			SunaAcerto.ferir_sem_empurrao(dono, a, dano)
			SunaAcerto.drenar_energia(a, SunaRegras.C_DRENO)                          # drena a energia


func _terminar() -> void:
	for a in dentro:
		if is_instance_valid(a):
			a.remove_meta("suna_afundado")
			SunaAcerto.atirar(a, global_position, 3.0, 5.0)
	SunaVisual.estouro(get_tree(), global_position + Vector3.UP * 0.3, 2.0, 90, 6.0)
	queue_free()


func _desenhar(dt: float) -> void:
	if _disco == null:
		return
	_giro += dt * (1.6 if ativo else 0.7)
	_disco.scale = Vector3.ONE * _escala
	(_disco.material_override as ShaderMaterial).set_shader_parameter("girar", -_giro)
	for g: Dictionary in _graos:
		g["ang"] = float(g["ang"]) + (120.0 + 160.0 * (1.0 - float(g["raio"]))) * dt
		var r := float(g["raio"]) * SunaRegras.C_RAIO * _escala
		var a := deg_to_rad(float(g["ang"]))
		(g["n"] as Node3D).position = Vector3(cos(a) * r, 0.15 + float(g["alt"]) * 0.5 * (1.0 if ativo else 0.4), sin(a) * r)
