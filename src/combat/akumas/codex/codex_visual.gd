class_name CodexVisual
extends Node3D
## O efeito de UMA técnica do Codex, tocado do próprio GLB (o boneco de estúdio fica escondido). Origem nos pés, frente para `dir`.

const CENA := "res://assets/models/frutas_codex/%s.glb"
const Corpo := preload("res://src/player/corpo_historia.gd")
const ESCALA := 1.4          # GLB -> jogo (o boneco do Codex é ~1,4× menor que o corpo do jogo)

var tocador: AnimationPlayer
var clipe := ""
var _cena: Node3D
var _tecla := ""


static func criar(pai: Node, fruta: String, tecla: String) -> CodexVisual:
	var v := CodexVisual.new()
	v.name = "CodexVisual"
	pai.add_child(v)
	v.top_level = true
	if not ResourceLoader.exists(CENA % fruta):        # arte fora do git: sem o GLB o golpe fere, só não desenha
		return v
	v._tecla = tecla
	v._cena = (load(CENA % fruta) as PackedScene).instantiate()
	v.add_child(v._cena)
	for m in v._cena.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		mi.visible = mi.skin == null and str(mi.name).begins_with(tecla.left(1) + " ")      # "F2" usa as peças "F …"
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var achados := v._cena.find_children("*", "AnimationPlayer", true, false)
	if not achados.is_empty():
		v.tocador = achados[0]
		for nome in v.tocador.get_animation_list():
			var resto := str(nome).trim_prefix(fruta + "_")
			var segundo := "etapa_2" in resto
			if (resto.begins_with(tecla.left(1) + "_") or resto.begins_with(tecla + "1_")) and segundo == (tecla == "F2"):      # "M" acha a ação "M1_…"
				v.clipe = nome
		if v.clipe != "":
			v.tocador.play(v.clipe)
	return v


func posicionar(pes: Vector3, dir: Vector3) -> void:
	var rumo := Vector3(dir.x, 0.0, dir.z)
	if rumo.length_squared() < 0.0001:
		rumo = Vector3.FORWARD
	# os golpes do GLB vão para +Z: espelhar em Z (como o corpo, no conversor) leva-os para a frente sem trocar os lados
	global_transform = Transform3D(Basis.looking_at(rumo.normalized(), Vector3.UP) * Basis.from_scale(Vector3(ESCALA, ESCALA, -ESCALA)), pes)


## Repete o trecho [de, ate] do clipe (forma mantida ligada).
func manter(de: float, ate: float) -> void:
	if tocador != null and clipe != "" and tocador.current_animation_position >= ate:
		tocador.seek(de, true)


func pular_para(t: float) -> void:
	if tocador != null and clipe != "":
		tocador.seek(t, true)


## FORMA: copia para as juntas do corpo vivo as peças presas a ossos ("F calor • Chest"), como estão no instante `t` do clipe.
## Devolve os nós criados (quem chamou os apaga ao desfazer a forma).
func vestir(modelo: Node3D, corpo_do_clipe: Animation, t: float, porte := 1.0) -> Array[Node3D]:
	var criados: Array[Node3D] = []
	if tocador == null or clipe == "" or modelo == null or corpo_do_clipe == null:
		return criados
	var antes := global_transform
	var posicao_do_clipe := tocador.current_animation_position
	var molde: Node3D = Corpo.construir("masculino")["node"]
	add_child(molde)
	molde.top_level = true
	molde.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * porte), Vector3.ZERO)      # corpo gigante: as juntas onde o clipe as espera
	global_transform = Transform3D(Basis.from_scale(Vector3(ESCALA, ESCALA, -ESCALA)), Vector3.ZERO)
	tocador.seek(t, true)
	_posar(molde, corpo_do_clipe, t)
	for m in _cena.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if not mi.visible or not "•" in str(mi.name):
			continue
		var osso := str(mi.name).get_slice("•", 1).strip_edges().get_slice("_", 0).get_slice(" ", 0)
		var centro := mi.global_transform * mi.get_aabb().get_center()
		var junta: Node3D = null
		for nome in [osso, osso + "_L", osso + "_R"]:          # o nome da peça não diz o lado: vale a junta mais perto
			var j := molde.find_child(nome, true, false) as Node3D
			if j != null and (junta == null or j.global_position.distance_to(centro) < junta.global_position.distance_to(centro)):
				junta = j
		if junta == null:
			continue
		var viva := modelo.find_child(str(junta.name), true, false) as Node3D
		if viva == null:
			continue
		var copia := MeshInstance3D.new()
		copia.mesh = mi.mesh
		copia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		viva.add_child(copia)
		copia.transform = junta.global_transform.affine_inverse() * mi.global_transform
		criados.append(copia)
		mi.visible = false
	molde.queue_free()
	global_transform = antes
	tocador.seek(posicao_do_clipe, true)
	return criados


func _posar(molde: Node3D, anim: Animation, t: float) -> void:
	for i in anim.get_track_count():
		var partes := String(anim.track_get_path(i)).split(":")
		var no := molde.find_child("Torso" if partes[0] == "Corpo" else partes[0], true, false) as Node3D
		if no == null:
			continue
		if partes[1] == "rotation":
			no.rotation = anim.value_track_interpolate(i, t)
		elif partes[1] == "queda":
			no.position += anim.value_track_interpolate(i, t)
