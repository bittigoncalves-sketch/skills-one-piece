class_name MokuForma
extends Node3D
## CORPO de fumaça de uma técnica da Moku (pedido do dono, 02/12/2026: "falta dar forma à fumaça").
## As bolhas billboard (MokuFumaca) não seguram silhueta; aqui a forma é feita de LÓBULOS 3D (esferas
## deformadas por ruído, brancas, borda macia por fresnel, superfície "fervendo"). Só desenho: nunca colide nem fere.
## Um material compartilhado (1 shader) e ~6–16 lóbulos por forma; nada em modo sem tela.
const SHADER := """
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, blend_mix;
uniform float opacidade : hint_range(0.0, 1.0) = 0.92;
uniform float dissolver : hint_range(0.0, 1.0) = 0.0;
uniform float semente = 0.0;
varying vec3 pos_mundo;

float hash(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float ruido(vec3 x) {
	vec3 i = floor(x); vec3 f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1,0,0)), f.x), mix(hash(i + vec3(0,1,0)), hash(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash(i + vec3(0,0,1)), hash(i + vec3(1,0,1)), f.x), mix(hash(i + vec3(0,1,1)), hash(i + vec3(1,1,1)), f.x), f.y), f.z);
}
float fbm(vec3 p) { return ruido(p) * 0.55 + ruido(p * 2.1) * 0.3 + ruido(p * 4.3) * 0.15; }

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float n = fbm(w * 1.6 + vec3(0.0, TIME * 0.9, semente));
	VERTEX += NORMAL * (n - 0.45) * 0.35 * (1.0 + dissolver * 1.5);      // superfície empelotada que ferve
	pos_mundo = w;
}

void fragment() {
	float borda = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float n = fbm(pos_mundo * 2.4 + vec3(TIME * 0.6, -TIME * 0.8, semente));
	float a = smoothstep(0.0, 0.55, borda) * (0.78 + 0.22 * n);           // borda macia: não parece bola sólida
	a *= smoothstep(dissolver, dissolver + 0.25, n * 0.8 + 0.2);          // ao dissolver, abre buracos de ruído
	ALBEDO = mix(vec3(0.90, 0.92, 0.95), vec3(1.0), smoothstep(0.15, 0.8, borda) * 0.7 + n * 0.3);   // centro branco puro
	ALPHA = a * opacidade;
}
"""
static var _material: ShaderMaterial
static var _esfera: SphereMesh

var lobulos: Array[MeshInstance3D] = []
var _mat: ShaderMaterial


static func _malha() -> SphereMesh:
	if _esfera == null:
		_esfera = SphereMesh.new()
		_esfera.radius = 0.5
		_esfera.height = 1.0
		_esfera.radial_segments = 20
		_esfera.rings = 10
	return _esfera


## Cria uma forma vazia presa a `pai`. Devolve null sem tela (testes headless).
static func criar(pai: Node3D) -> MokuForma:
	if MokuFumaca.sem_tela() or not is_instance_valid(pai):
		return null
	if _material == null:
		var sh := Shader.new()
		sh.code = SHADER
		_material = ShaderMaterial.new()
		_material.shader = sh
	var f := MokuForma.new()
	f._mat = _material.duplicate()                  # cópia por forma: cada uma dissolve sozinha
	f._mat.set_shader_parameter("semente", randf() * 50.0)
	pai.add_child(f)
	return f


## Um lóbulo de `diametro` m em `local` (no espaço da forma); `alongar` estica no eixo Z local.
func lobulo(local: Vector3, diametro: float, alongar := 1.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = _malha()
	m.material_override = _mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = local
	m.scale = Vector3(diametro, diametro, diametro * alongar)
	add_child(m)
	lobulos.append(m)
	return m


## Solta a forma no mundo e a desfaz: incha, abre buracos e some (não "pisca" ao acabar).
func dissolver(tempo := 0.35) -> void:
	if not is_inside_tree():
		queue_free()
		return
	var raiz := get_tree().current_scene
	if raiz != null and get_parent() != raiz:
		var t := global_transform
		get_parent().remove_child(self)
		raiz.add_child(self)
		global_transform = t
	var tw := create_tween().set_parallel(true)
	tw.tween_method(func(v: float) -> void: _mat.set_shader_parameter("dissolver", v), 0.0, 1.0, tempo)
	tw.tween_property(self, "scale", scale * 1.35, tempo).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(queue_free)


# ---- silhuetas das quatro técnicas (eixo -Z local = para onde a técnica vai) ----

## Z: punho fechado de fumaça (~2 m) com antebraço afinando para trás. Nós dos dedos SALIENTES à frente
## e falanges dobradas embaixo: é o que faz ler "punho" e não "nuvem comprida" (captura lateral de 02/12).
static func punho(pai: Node3D) -> MokuForma:
	var f := criar(pai)
	if f == null:
		return null
	f.lobulo(Vector3(0, 0, 0.15), 1.7, 1.05)                                 # dorso da mão
	for k in 4:                                                              # nós dos dedos, em arco, salientes
		var x := -0.6 + 0.4 * k
		f.lobulo(Vector3(x, 0.32 - absf(x) * 0.22, -0.78), 0.62, 1.0)
		f.lobulo(Vector3(x, -0.22, -0.72), 0.55, 0.9)                      # falange dobrada (fecha o punho)
		f.lobulo(Vector3(x * 0.95, -0.55, -0.35), 0.45, 0.9)               # ponta do dedo encostada na palma
	f.lobulo(Vector3(-0.92, -0.15, -0.3), 0.55, 1.5)                         # polegar por cima dos dedos
	f.lobulo(Vector3(-0.55, -0.35, -0.62), 0.42, 1.0)
	f.lobulo(Vector3(0, -0.05, 1.05), 1.2, 1.2)                              # pulso
	for k in 4:                                                              # antebraço que afina e se desfaz
		f.lobulo(Vector3(0, -0.08 * k, 1.75 + 0.6 * k), 1.05 - 0.17 * k, 1.5)
	return f


## X: serpente — gomos SOBREPOSTOS que seguem o caminho (`seguir`), cabeça com mandíbula aberta e "olhos".
static func serpente(pai: Node3D, gomos := 16) -> MokuForma:
	var f := criar(pai)
	if f == null:
		return null
	f.lobulo(Vector3.ZERO, 1.15, 1.5)                                        # crânio
	f.lobulo(Vector3(0, 0.28, -0.75), 0.75, 1.7)                             # maxila
	f.lobulo(Vector3(0, -0.32, -0.62), 0.6, 1.6)                             # mandíbula (abaixo: boca aberta)
	for k in gomos:
		f.lobulo(Vector3(0, 0, 0.6 + 0.4 * k), lerpf(1.0, 0.3, float(k) / gomos), 1.5)
	return f


## Recoloca o corpo da serpente sobre o RASTRO (`trilha`: posições de mundo, mais nova primeiro).
func seguir(trilha: PackedVector3Array) -> void:
	var corpo := lobulos.slice(3)
	for k in corpo.size():
		var i := mini(int((k + 1) * 2), trilha.size() - 1)
		if i < 0:
			return
		corpo[k].global_position = trilha[i]
		var prox := trilha[mini(i + 3, trilha.size() - 1)]
		if prox.distance_squared_to(trilha[i]) > 0.0001:
			corpo[k].look_at(prox, Vector3.UP)
			corpo[k].scale = corpo[k].scale.abs()


## C: lançamento — PONTA DE LANÇA afiada à frente do peito e o JATO saindo dos pés para trás (fino no corpo, abrindo
## no fim). A versão de 02/12 (cone grande atrás + anel de bolas) ficava entre a câmera e o corpo e branqueava a tela.
static func jato(pai: Node3D) -> MokuForma:
	var f := criar(pai)
	if f == null:
		return null
	f._mat.set_shader_parameter("opacidade", 0.8)
	f.lobulo(Vector3(0, 0.1, 0.0), 1.1, 1.3)                                # o CORPO virou fumaça (o modelo some durante o C):
	f.lobulo(Vector3(0, 0.6, -0.1), 0.7, 1.0)                                # tronco, cabeça e a cintura que vira jato
	f.lobulo(Vector3(0, -0.4, 0.25), 0.85, 1.5)
	f.lobulo(Vector3(0, 0.05, -1.25), 0.95, 1.6)                             # ponta de lança: fura o ar à frente (começa FORA do peito)
	f.lobulo(Vector3(0, 0.05, -2.0), 0.6, 2.2)
	f.lobulo(Vector3(0, 0.05, -2.6), 0.32, 2.4)
	for lado in [-1.0, 1.0]:                                                 # duas lâminas de ar descolando da ponta
		f.lobulo(Vector3(0.6 * lado, 0.0, -0.95), 0.42, 2.4).rotation.y = 0.5 * lado
	for k in 5:                                                              # jato dos pés: começa atrás das pernas, abre para trás e para baixo
		f.lobulo(Vector3(0, -0.7 - 0.05 * k, 0.75 + 0.55 * k), 0.4 + 0.22 * k, 1.7)
	return f


## V: cúpula — anel de lóbulos grandes na borda, segundo anel mais alto e coluna no meio.
static func cupula(pai: Node3D, raio: float) -> MokuForma:
	var f := criar(pai)
	if f == null:
		return null
	var borda := maxi(12, ceili(TAU * raio / 4.0))                 # lóbulos de 4,4 m a cada ~4 m: a parede da nuvem fica fechada em qualquer raio
	for k in borda:
		var ang := TAU * k / float(borda)
		f.lobulo(Vector3(cos(ang) * raio, 1.6, sin(ang) * raio), 4.4, 1.0)
	var meio := maxi(7, ceili(TAU * raio * 0.55 / 5.0))
	for k in meio:
		var ang := TAU * (k + 0.5) / float(meio)
		f.lobulo(Vector3(cos(ang) * raio * 0.55, 3.6, sin(ang) * raio * 0.55), 5.0, 1.0)
	for k in 3:
		f.lobulo(Vector3(0, 1.5 + 2.0 * k, 0), 3.4 - 0.5 * k, 1.0)
	return f
