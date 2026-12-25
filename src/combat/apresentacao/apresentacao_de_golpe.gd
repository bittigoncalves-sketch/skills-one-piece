extends Node3D
## CAMADA DE CINEMA DOS GOLPES (13/12, pedido do dono; desenho do Codex em docs/PLANO_ANIMACAO_HOLD_CINEMA_CODEX.md).
## Só apresentação, igual para toda fruta (a Yami fica de fora), sem tocar em dano:
##   rastros()  fitas nas mãos e pés enquanto o corpo ataca
##   clarao()   luz curta e estrela na emissão do golpe
##   acerto()   estrela, faíscas e uma parada curtinha da pose de quem bateu
##   trilha()   a mesma fita atrás de um projétil (23/12/2026)
## As fitas usam o material do pacote Vefects Trails do ELEMENTO da fruta, nas cores dela; sem o pacote (fora do git) valem as fitas lisas.
## Orçamento: 2 luzes, 16 fitas no corpo + 12 em projéteis, 4 impactos a cada 0,1 s; sem sombra e sem pós-processo por golpe.

const Eu := preload("res://src/combat/apresentacao/apresentacao_de_golpe.gd")
const EXCLUIDAS := ["yami_yami"]
const MAX_LUZES := 2
const MAX_FITAS := 16
const MAX_IMPACTOS := 4
const AMOSTRAS := 14
const VIDA_DO_PONTO := 0.22          # s que cada trecho da fita fica no ar
const MEMBROS := {"Hand_R": 0.5, "Hand_L": 0.5, "Foot_R": 0.38, "Foot_L": 0.38}

const MAX_TRILHAS := 12
const FOLGA_DA_MASCARA := 2.6        # o traço ocupa perto de 1/3 da altura das texturas do pacote
const PACOTE := "res://assets/textures/terceiros/vefects_trails/M_VFX_URP_Trail_%s_Mesh.tres"
const ELEMENTO := {
	"mera_mera": "Fire_01", "atsu_atsu": "Fire_02", "tori_tori_phoenix": "Fire_02", "uo_uo_seiryu": "Fire_01", "magu_magu": "Fire_01", "bomu_bomu": "Fire_02",
	"hie_hie": "Ice_01", "yuki_yuki": "Ice_01", "goro_goro": "Electric_01", "pika_pika": "Electric_01", "ocean_man": "Water_01", "numa_numa": "Earth_01",
	"suna_suna": "Earth_01", "mori_mori": "Nature_01", "hierophant_green": "Nature_01", "riki_riki": "Earth_01", "ryu_ryu_brachiosaurus": "Earth_01",
	"uta_uta": "Sound_01", "oto_oto": "Sound_01", "gura_gura": "Sound_01", "horo_horo": "Void_01", "soru_soru": "Void_01", "kage_kage": "Dark_01",
	"susu_susu": "Dark_01", "batto_batto": "Dark_01", "imu": "Dark_01", "the_world": "Cosmos_01", "ope_ope": "Cosmos_01", "gasu_gasu": "Void_01",
	"moku_moku": "Void_01", "mero_mero": "Cosmos_01", "magicians_red": "Fire_01", "star_platinum": "Cosmos_01", "aerosmith": "Fire_01", "cream": "Void_01", "white_album": "Ice_01",
}

static var _de_pacote := {}               # fruta+cores -> ShaderMaterial (ou null sem o pacote)
static var _trilhas := 0
static var _materiais := {}
static var _luzes := 0
static var _fitas := 0
static var _impactos: Array = []          # ms dos últimos impactos

var _alvo: Node3D
var _pontos: Array = []
var _idades: Array = []
var _malha := ImmediateMesh.new()
var _resta := 0.0
var _largura := 0.3
var _cor := Color.WHITE
var _textura: ShaderMaterial              # null = fita lisa
var _de_projetil := false


static func fruta_de(ator: Node) -> String:
	var c := ator.get_node_or_null("FrutaMinePiece") if is_instance_valid(ator) else null
	return str(c.get("fruta_id")) if c != null else ""


static func cor_de(ator: Node) -> Color:
	var f := fruta_de(ator)
	if AkumaRegras.COR.has(f):
		return AkumaRegras.COR[f][0]
	return PoderDaFruta.cor(f) if f != "" else Color(0.95, 0.95, 1.0)


## Material da fita: a textura do elemento, tingida com as duas cores da fruta.
static func material_da_fita(fruta: String, c1: Color, c2: Color) -> ShaderMaterial:
	var chave := "%s%s%s" % [fruta, c1.to_html(), c2.to_html()]
	if not _de_pacote.has(chave):
		var caminho := PACOTE % ELEMENTO.get(fruta, "Water_01")
		var m: ShaderMaterial = null
		if ResourceLoader.exists(caminho):
			m = (load(caminho) as ShaderMaterial).duplicate()
			m.set_shader_parameter("color01", c1)
			m.set_shader_parameter("color02", c2)
			m.set_shader_parameter("emissive_intensity", 3.0)
			# o pacote foi feito para trilhas de dezenas de metros: aqui o desenho cabe em 3 a 6 m e a distorção não o tira da faixa
			m.set_shader_parameter("mask_uv_scale", Vector4(0.7, 1.0, 0.0, 0.0))
			var suave: Variant = m.get_shader_parameter("mask_smoothstep_smoothness")          # null = o padrão do shader, que é 1
			m.set_shader_parameter("mask_smoothstep_smoothness", minf(suave, 0.3) if suave != null else 0.3)
			m.set_shader_parameter("distortion_amount", 0.08)
			m.set_shader_parameter("mask_distortion_intensity", 1.0)
		_de_pacote[chave] = m
	return _de_pacote[chave]


## Fita atrás de um projétil. Some sozinha quando ele acaba; a fita excedente do orçamento simplesmente não nasce.
static func trilha(no: Node3D, fruta: String, c1: Color, c2: Color, raio: float) -> void:
	var raiz := _raiz(no)
	if raiz == null or fruta in EXCLUIDAS or _trilhas >= MAX_TRILHAS:
		return
	var m := material_da_fita(fruta, c1, c2)
	if m == null:
		return
	var fita: Eu = Eu.new()
	fita._alvo = no
	fita._resta = 30.0                      # quem manda é a vida do projétil
	fita._largura = clampf(raio * 1.5, 0.25, 1.6)
	fita._cor = c1
	fita._textura = m
	fita._de_projetil = true
	raiz.add_child(fita)


static func _raiz(de: Node) -> Node:
	return de.get_tree().current_scene if is_instance_valid(de) and de.is_inside_tree() else null


static func _material(cor: Color, estrela := false, mistura := false) -> StandardMaterial3D:
	var chave := "%s%s%s" % [cor.to_html(), estrela, mistura]
	if not _materiais.has(chave):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if estrela and not mistura else BaseMaterial3D.BLEND_MODE_MIX      # fita/faísca aditiva some contra o céu
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.vertex_color_use_as_albedo = true
		m.albedo_color = Color(cor.r * 1.6, cor.g * 1.6, cor.b * 1.6, 0.9)
		if estrela:
			m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			m.billboard_keep_scale = true
		_materiais[chave] = m
	return _materiais[chave]


## Estrela de quatro pontas (duas lâminas cruzadas), sempre de frente para a câmera.
static func _estrela(raio: float) -> ArrayMesh:
	var v := PackedVector3Array()
	var c := PackedColorArray()
	for eixo in [Vector3.RIGHT, Vector3.UP]:
		var lado: Vector3 = (Vector3.UP if eixo == Vector3.RIGHT else Vector3.RIGHT) * raio * 0.11
		for s in [1.0, -1.0]:
			v.append_array([lado, eixo * s * raio, -lado])
			c.append_array([Color.WHITE, Color(1, 1, 1, 0), Color.WHITE])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_COLOR] = c
	var malha := ArrayMesh.new()
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return malha


static func _brilho(raiz: Node, pos: Vector3, cor: Color, raio: float, dur: float) -> void:
	var m := MeshInstance3D.new()
	m.mesh = _estrela(raio)
	m.material_override = _material(cor.lerp(Color.WHITE, 0.45), true)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.add_child(m)
	m.global_position = pos
	# base colorida em mistura (aparece contra o céu) e miolo branco: os dois são filhos e somem junto com a estrela
	for camada in [[_estrela(raio * 1.2), _material(cor, true, true)], [_miolo(raio * 0.16), _material(Color.WHITE, true, true)]]:
		var extra := MeshInstance3D.new()
		extra.mesh = camada[0]
		extra.material_override = camada[1]
		extra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.add_child(extra)
	m.scale = Vector3.ONE * 0.35
	var tw := m.create_tween()
	tw.tween_property(m, "scale", Vector3.ONE, 0.03).set_ease(Tween.EASE_OUT)
	tw.tween_property(m, "scale", Vector3.ONE * 0.05, maxf(dur - 0.03, 0.05)).set_ease(Tween.EASE_IN)
	tw.tween_callback(m.queue_free)


## Disco do miolo (mesmo formato de vértices da estrela, para usar o mesmo material).
static func _miolo(raio: float) -> ArrayMesh:
	var v := PackedVector3Array()
	var c := PackedColorArray()
	for i in 10:
		var a0 := TAU * i / 10.0
		var a1 := TAU * (i + 1) / 10.0
		v.append_array([Vector3.ZERO, Vector3(cos(a0), sin(a0), 0) * raio, Vector3(cos(a1), sin(a1), 0) * raio])
		c.append_array([Color.WHITE, Color.WHITE, Color.WHITE])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_COLOR] = c
	var malha := ArrayMesh.new()
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return malha


static func _luz(raiz: Node, pos: Vector3, cor: Color, dur: float) -> void:
	if _luzes >= MAX_LUZES:
		return
	_luzes += 1
	var l := OmniLight3D.new()
	l.light_color = cor
	l.light_energy = 2.6
	l.omni_range = 6.0
	l.shadow_enabled = false
	raiz.add_child(l)
	l.global_position = pos
	l.tree_exiting.connect(func() -> void: Eu._luzes -= 1)
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, dur)
	tw.tween_callback(l.queue_free)


static func clarao(ator: Node3D, fruta: String) -> void:
	var raiz := _raiz(ator)
	if raiz == null or fruta in EXCLUIDAS:
		return
	var cor := cor_de(ator)
	var frente := -ator.global_basis.z
	var yaw: Variant = ator.get("_yaw")
	if yaw != null:
		frente = Vector3.FORWARD.rotated(Vector3.UP, float(yaw))
	var pos := ator.global_position + frente * 0.7 + Vector3.UP * 0.3
	_brilho(raiz, pos, cor, 0.85, 0.16)
	_luz(raiz, pos, cor, 0.12)


## `forte` = golpe pesado (estrela maior e a pose para um instante).
static func acerto(autor: Node3D, pos: Vector3, forte: bool) -> void:
	var raiz := _raiz(autor)
	if raiz == null or fruta_de(autor) in EXCLUIDAS:
		return
	var agora := Time.get_ticks_msec()
	_impactos = _impactos.filter(func(ms: int) -> bool: return agora - ms < 100)
	if _impactos.size() >= MAX_IMPACTOS:
		return
	_impactos.append(agora)
	var cor := cor_de(autor)
	_brilho(raiz, pos, cor, 1.15 if forte else 0.65, 0.18 if forte else 0.13)
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 18 if forte else 9
	p.lifetime = 0.28
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 7.5 if forte else 5.0
	p.gravity = Vector3(0, -9.0, 0)
	var risco := BoxMesh.new()
	risco.size = Vector3(0.035, 0.16, 0.035)
	p.mesh = risco
	p.material_override = _material(cor)
	p.particle_flag_align_y = true
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.add_child(p)
	p.global_position = pos
	p.emitting = true
	autor.get_tree().create_timer(0.5, false).timeout.connect(p.queue_free)
	if forte:
		_luz(raiz, pos, cor, 0.14)
		var anim: Variant = autor.get("_proc_anim")
		if anim != null and anim.has_method("trigger_hitstop"):
			anim.trigger_hitstop(0.045, 0.02)               # só a pose para: física, recarga e dano seguem


static func rastros(ator: Node3D, dur: float) -> void:
	var raiz := _raiz(ator)
	var modelo := ator.get("_char_model") as Node3D if is_instance_valid(ator) else null
	if raiz == null or modelo == null or fruta_de(ator) in EXCLUIDAS:
		return
	var cor := cor_de(ator)
	for nome: String in MEMBROS:
		var membro := modelo.find_child(nome, true, false) as Node3D
		if membro == null:
			continue
		if membro.has_meta("fita_de_golpe"):                  # já tem fita: o golpe continua, ela só dura mais
			var viva: Variant = instance_from_id(int(membro.get_meta("fita_de_golpe")))
			if viva != null and is_instance_valid(viva):
				viva._resta = maxf(viva._resta, dur)
				continue
		if _fitas >= MAX_FITAS:
			continue
		var fita: Eu = Eu.new()
		fita._alvo = membro
		fita._resta = dur
		fita._largura = MEMBROS[nome]
		fita._cor = cor
		var par: Array = AkumaRegras.COR.get(fruta_de(ator), [cor, cor.lerp(Color.WHITE, 0.5)])
		fita._textura = material_da_fita(fruta_de(ator), par[0], par[1])
		raiz.add_child(fita)
		membro.set_meta("fita_de_golpe", fita.get_instance_id())


func _ready() -> void:
	if _de_projetil:
		_trilhas += 1
	else:
		_fitas += 1
	var mi := MeshInstance3D.new()
	mi.mesh = _malha
	mi.material_override = _textura if _textura != null else _material(_cor)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _exit_tree() -> void:
	if _de_projetil:
		_trilhas -= 1
	else:
		_fitas -= 1


func _physics_process(dt: float) -> void:
	_resta -= dt
	for k in _idades.size():
		_idades[k] += dt
	if _resta > 0.0 and is_instance_valid(_alvo) and _alvo.is_inside_tree():
		var p := _alvo.global_position
		if _pontos.is_empty() or p.distance_to(_pontos[0]) > 0.015:     # só risca quem se move
			_pontos.push_front(p)
			_idades.push_front(0.0)
	while not _pontos.is_empty() and (_pontos.size() > AMOSTRAS or float(_idades[-1]) > VIDA_DO_PONTO):
		_pontos.pop_back()
		_idades.pop_back()
	_malha.clear_surfaces()
	if _pontos.size() < 2:
		if _resta <= 0.0 or not is_instance_valid(_alvo):
			queue_free()
		return
	var camera := get_viewport().get_camera_3d()
	var olho: Vector3 = camera.global_position if camera != null else _pontos[0] + Vector3.BACK * 4.0
	if _textura != null:
		_riscar_textura(olho)
		return
	# duas faixas: centro cheio e bordas suaves dos dois lados
	for borda in [1.0, -1.0]:
		if borda < 0.0:
			_malha.surface_end()
		_malha.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in _pontos.size():
			var q: Vector3 = _pontos[i]
			var rumo: Vector3 = _pontos[maxi(i - 1, 0)] - _pontos[mini(i + 1, _pontos.size() - 1)]
			var lado: Vector3 = rumo.cross(olho - q).normalized() * borda
			var queda := 1.0 - float(i) / float(_pontos.size())
			_malha.surface_set_color(Color(1, 1, 1, queda))
			_malha.surface_add_vertex(q)
			_malha.surface_set_color(Color(1, 1, 1, 0.0))
			_malha.surface_add_vertex(q + lado * _largura * 0.5 * queda)
	_malha.surface_end()


## Uma faixa com UV (x ao longo da fita, y de um lado ao outro); o alfa do vértice é o quanto o shader do pacote a corrói.
func _riscar_textura(olho: Vector3) -> void:
	var n := _pontos.size()
	_malha.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in n:
		var q: Vector3 = _pontos[i]
		var rumo: Vector3 = _pontos[maxi(i - 1, 0)] - _pontos[mini(i + 1, n - 1)]
		var lado: Vector3 = rumo.cross(olho - q).normalized()
		var x := float(i) / float(n - 1)
		var meia := _largura * FOLGA_DA_MASCARA * 0.5 * lerpf(1.0, 0.5, x)
		for y: float in [0.0, 1.0]:
			_malha.surface_set_color(Color(1, 1, 1, 1.0 - x * x))
			_malha.surface_set_normal((olho - q).normalized())          # o shader do pacote lê normal e tangente; sem elas avisa a cada fita
			_malha.surface_set_tangent(Plane(rumo.normalized(), 1.0))
			_malha.surface_set_uv(Vector2(x, y))
			_malha.surface_add_vertex(q + lado * meia * (1.0 - 2.0 * y))
	_malha.surface_end()
