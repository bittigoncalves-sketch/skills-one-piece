extends AkumaGolpe
## Base dos kits do Codex com MIRA (19/12/2026: Atsu e Mero). O corpo e o efeito preso ao lançador vêm dos clipes do Blender; o que na cena de
## demonstração voa até um alvo fixo é escondido (`limite_z`) e refeito aqui com as mesmas malhas, seguindo a mira e parando em paredes.
## Todos os peers detectam (o desenho do convidado para onde o do servidor para); dano só no servidor (`acertar`).

const CLIPE := "res://assets/animations/codex/%s_%s.res"
const POSE := "codex"
const E := CodexVisual.ESCALA

var vis: CodexVisual
var limite_z := INF              # unidades do GLB: efeitos da cena mais à frente que isto ficam escondidos
var _solta_em := -1.0
var _malhas := {}


func visual(prefixo := "") -> void:
	vis = CodexVisual.criar(self, fruta, tecla if prefixo == "" else prefixo)
	vis.posicionar(pes(), dir)


## Toca o clipe do corpo de `de` até `ate` (s); `preso` > 0 firma o dono esse tempo.
func corpo(clipe: String, de: float, ate: float, preso: float) -> void:
	if dono.get("_yaw") != null:
		dono.set("_yaw", atan2(-dir.x, -dir.z))
	var anim := _animador()
	var caminho := CLIPE % [fruta, clipe]
	if anim != null and ResourceLoader.exists(caminho):
		anim.play_baked(load(caminho), 1.0, de, "", ate)
	dono.set_meta("custom_pose", POSE)
	_solta_em = t + maxf(preso, ate - de if ate > de else preso)
	if preso > 0.0:
		ocupado_ate = t + preso
		firmar(preso)


func _physics_process(dt: float) -> void:
	if _solta_em >= 0.0 and t >= _solta_em:
		_largar()
	super._physics_process(dt)
	_filtrar()


func _filtrar() -> void:
	if limite_z == INF or not is_instance_valid(vis) or vis.get_child_count() == 0:
		return
	var cena := vis.get_child(0) as Node3D
	for m: MeshInstance3D in cena.find_children("*", "MeshInstance3D", true, false):
		if m.skin == null:
			m.layers = 1 if cena.to_local(m.global_position).z <= limite_z else 0


## Cópia de uma malha do GLB (pelo começo do nome), apontando para −Z do nó devolvido (o que `look_at` usa). Sem o GLB, nó vazio.
func copia(prefixo: String, escala: float) -> Node3D:
	var no := Node3D.new()
	var m := MeshInstance3D.new()
	m.mesh = _malha(prefixo)
	m.scale = Vector3(E, E, -E) * escala
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	no.add_child(m)
	return no


func _malha(prefixo: String) -> Mesh:
	if _malhas.has(prefixo):
		return _malhas[prefixo]
	if is_instance_valid(vis) and vis.get_child_count() > 0:
		for m: MeshInstance3D in vis.get_child(0).find_children("*", "MeshInstance3D", true, false):
			if str(m.name).begins_with(prefixo):
				_malhas[prefixo] = m.mesh
				return m.mesh
	return null


## Som do kit (as faixas do Codex); `de`/`ate` recortam um trecho.
func tocar(faixa: String, de := 0.0, ate := -1.0) -> void:
	var caminho := "res://assets/audio/frutas_codex/%s/%s.wav" % [fruta.get_slice("_", 0), faixa]
	if not ResourceLoader.exists(caminho) or not is_inside_tree():
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = load(caminho)
	p.unit_size = 14.0
	get_tree().current_scene.add_child(p)
	p.global_position = peito()
	p.finished.connect(p.queue_free)
	p.play(de)
	if ate > de:
		get_tree().create_timer(ate - de, false).timeout.connect(func() -> void:
			if is_instance_valid(p):
				p.queue_free())


## A mira de AGORA (quem atira pode virar entre um disparo e outro); nos outros peers vale a do começo do golpe.
func alvo_mirado(ate: float) -> Vector3:
	if nativa != null and e_dono_local():
		return nativa.ponto_mirado(ate)
	return ponto if ponto != Vector3.ZERO else peito() + mira * ate


func _animador() -> Node:
	var rig = dono.get("_rig")
	return rig.procedural() if rig != null and rig.has_method("procedural") else null


func _largar() -> void:
	_solta_em = -1.0
	if is_instance_valid(dono) and dono.get_meta("custom_pose", "") == POSE:
		dono.remove_meta("custom_pose")


func cancelar() -> void:
	var anim := _animador() if is_instance_valid(dono) else null
	if anim != null:
		anim.play_baked(null)
	super.cancelar()


func _exit_tree() -> void:
	_largar()
	super._exit_tree()
