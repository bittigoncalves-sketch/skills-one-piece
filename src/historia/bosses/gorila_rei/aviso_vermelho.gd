extends MeshInstance3D
## Área de dano dos inimigos mostrada no chão. Nasceu vermelha (22/11/2026, Gorila-rei); desde 24/12/2026 (LISTA 6 do dono, "Attack Telegraph") a COR diz o
## perigo e o SÍMBOLO diz o golpe. Só apresentação: quem decide o dano são os combates, com as MESMAS funções de geometria daqui (`dentro_*`), então o que se
## vê é exatamente o que machuca. Enche de 0 a 1 durante a preparação (25% começa a encher, 50% sobem fagulhas, 75% a borda pulsa, 90% brilha);
## `estourar()` dá o clarão branco no contato. O desenho é projetado no chão: `area_de_perigo.gdshader`.
enum Forma { DISCO, ANEL, FAIXA, CONE, XIS = 6, MEIA_LUA, HEXAGONO }          # os números são os `FORMA_*` do EspelhoDeEntidades (4 e 5 = vento da Harpia)
enum Nivel { LEVE, MEDIO, PESADO, ESPECIAL, DEVASTADOR, PROTECAO }
enum Simbolo { NENHUM, GARRAS, SETAS, ONDAS, FLOCO, RACHADURAS, ALVO, GRADE, ESCUDO, ENERGIA, BLOCO }      # BLOCO = alvo com um bloco de gelo caindo
const SOBE_DO_CHAO := 0.06
const ALTURA := 2.5                 # m acima e abaixo do chão do golpe em que a área ainda é pintada
const CORES := {                    # [cor, cor clara da linha interna e do símbolo]
	Nivel.LEVE: [Color("ffd21a"), Color("fff59a")],
	Nivel.MEDIO: [Color("ff7a12"), Color("ffd08a")],
	Nivel.PESADO: [Color("ff1f14"), Color("ff9d8a")],
	Nivel.ESPECIAL: [Color("a02cff"), Color("e3b0ff")],
	Nivel.DEVASTADOR: [Color("ff1812"), Color("ff7a6a")],
	Nivel.PROTECAO: [Color("16b8ff"), Color("b4f2ff")],
}
const FAGULHAS := 26
const SHADER := preload("res://src/historia/bosses/gorila_rei/area_de_perigo.gdshader")
const SHADER_FAGULHAS := preload("res://src/historia/bosses/gorila_rei/fagulhas_de_perigo.gdshader")
static var _cubo: BoxMesh
var _plano := BoxMesh.new()
var _material := ShaderMaterial.new()
var _fagulhas: MultiMeshInstance3D
var _mat_fagulhas: ShaderMaterial
var estilo := Nivel.PESADO          # nível + símbolo × 16: um número só, que vai ao convidado
var forma := Forma.DISCO
var centro := Vector3.ZERO          # centro da forma no mundo (DISCO/ANEL) ou ponto médio (FAIXA)
var raio := 0.0
var raio_interno := 0.0
var inicio := Vector3.ZERO          # FAIXA
var fim := Vector3.ZERO
var largura := 0.0
var abertura := 0.0               # CONE: rad para cada lado
var rumo := Vector3.FORWARD
var _intensidade := 1.0
var _enchimento := 0.0
var _medida: Array = []
var _enfeites: Node3D


func _ready() -> void:
	top_level = true
	visible = false
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_material.shader = SHADER
	_material.set_shader_parameter("altura", ALTURA)
	_material.render_priority = 10
	mesh = _plano
	material_override = _material
	vestir(estilo)


## Cor pelo dano que o golpe tira dos 100 de vida; o que prende é sempre roxo.
static func nivel_do_dano(dano: float, prende := false) -> int:
	if prende:
		return Nivel.ESPECIAL
	return Nivel.LEVE if dano < 27.0 else (Nivel.MEDIO if dano < 30.0 else (Nivel.PESADO if dano < 34.0 else Nivel.DEVASTADOR))


## Símbolo NENHUM = o da forma (setas na faixa, ondas no cone, rachaduras no anel).
static func estilo_de(nivel: int, simbolo := Simbolo.NENHUM) -> int:
	return nivel + simbolo * 16


func vestir(novo: int) -> void:
	estilo = novo
	var cores: Array = CORES[nivel()]
	_material.set_shader_parameter("cor", cores[0])
	_material.set_shader_parameter("cor_clara", cores[1])
	_material.set_shader_parameter("devastador", nivel() == Nivel.DEVASTADOR)
	_material.set_shader_parameter("protege", nivel() == Nivel.PROTECAO)
	_material.render_priority = 11 if nivel() == Nivel.PROTECAO else 10
	_material.set_shader_parameter("simbolo", simbolo())


func nivel() -> int:
	return estilo % 16


func simbolo() -> int:
	var s := estilo >> 4
	if s == Simbolo.NENHUM:
		return {Forma.FAIXA: Simbolo.SETAS, Forma.CONE: Simbolo.ONDAS, Forma.ANEL: Simbolo.RACHADURAS, Forma.MEIA_LUA: Simbolo.GARRAS,
			Forma.HEXAGONO: Simbolo.GRADE}.get(forma, Simbolo.NENHUM)
	return s


## Círculo cheio de `r` m em `c` (a altura é a do chão em `c`).
func disco(c: Vector3, r: float) -> void:
	forma = Forma.DISCO
	abertura = 0.0
	centro = c
	raio = r
	raio_interno = 0.0
	_caixa(r * 2.0, r * 2.0)
	global_transform = Transform3D(Basis.IDENTITY, Vector3(c.x, c.y + SOBE_DO_CHAO, c.z))
	_material.set_shader_parameter("forma", 0)
	_material.set_shader_parameter("raio", r)
	_aparecer()


## Anel entre `r_interno` e `r` m em torno de `c`.
func anel(c: Vector3, r_interno: float, r: float) -> void:
	forma = Forma.ANEL
	abertura = 0.0
	centro = c
	raio = r
	raio_interno = r_interno
	_caixa(r * 2.0, r * 2.0)
	global_transform = Transform3D(Basis.IDENTITY, Vector3(c.x, c.y + SOBE_DO_CHAO, c.z))
	_material.set_shader_parameter("forma", 1)
	_material.set_shader_parameter("raio", r)
	_material.set_shader_parameter("raio_interno", r_interno)
	_aparecer()


## Faixa de `a` até `b`, com `l` m de largura. O enchimento vai de `a` (o chefe) até `b`.
func faixa(a: Vector3, b: Vector3, l: float) -> void:
	forma = Forma.FAIXA
	abertura = 0.0
	raio = 0.0
	raio_interno = 0.0
	inicio = a
	fim = b
	largura = l
	var caminho := Vector3(b.x - a.x, 0.0, b.z - a.z)
	var comprimento := maxf(caminho.length(), 0.1)
	var direcao := caminho / comprimento
	centro = Vector3((a.x + b.x) * 0.5, a.y, (a.z + b.z) * 0.5)
	_caixa(l, comprimento)
	global_transform = Transform3D(Basis.looking_at(direcao, Vector3.UP), Vector3(centro.x, a.y + SOBE_DO_CHAO, centro.z))
	_material.set_shader_parameter("forma", 2)
	_material.set_shader_parameter("meio", Vector2(l * 0.5, comprimento * 0.5))
	_aparecer()


## Setor de `r` m a partir de `c`, virado para `direcao`, com `meio_angulo` rad para cada lado.
func cone(c: Vector3, direcao: Vector3, r: float, meio_angulo: float) -> void:
	forma = Forma.CONE
	centro = c
	raio = r
	raio_interno = 0.0
	abertura = meio_angulo
	rumo = Vector3(direcao.x, 0.0, direcao.z).normalized()
	_caixa(r * 2.0, r * 2.0)
	global_transform = Transform3D(Basis.looking_at(rumo, Vector3.UP), Vector3(c.x, c.y + SOBE_DO_CHAO, c.z))
	_material.set_shader_parameter("forma", 3)
	_material.set_shader_parameter("raio", r)
	_material.set_shader_parameter("abertura", meio_angulo)
	_aparecer()


## Duas faixas de `comprimento` × `l` m cruzadas em `c`, a 45° de `direcao` (corte em X do louva-a-deus, 24/12/2026).
func xis(c: Vector3, direcao: Vector3, comprimento: float, l: float) -> void:
	forma = Forma.XIS
	abertura = 0.0
	centro = c
	raio = comprimento * 0.5
	raio_interno = 0.0
	largura = l
	rumo = Vector3(direcao.x, 0.0, direcao.z).normalized()
	var lado := (comprimento + l) * 0.70710678
	_caixa(lado, lado)
	global_transform = Transform3D(Basis.looking_at(rumo, Vector3.UP), Vector3(c.x, c.y + SOBE_DO_CHAO, c.z))
	_material.set_shader_parameter("forma", 6)
	_material.set_shader_parameter("meio", Vector2(l * 0.5, comprimento * 0.5))
	_aparecer()


## Patada em meia-lua: `r` m a partir de `c`, aberta para trás (colado no chefe não machuca).
func meia_lua(c: Vector3, direcao: Vector3, r: float) -> void:
	forma = Forma.MEIA_LUA
	abertura = 0.0
	centro = c
	raio = r
	raio_interno = 0.0
	rumo = Vector3(direcao.x, 0.0, direcao.z).normalized()
	_caixa(r * 2.0, r * 2.0)
	global_transform = Transform3D(Basis.looking_at(rumo, Vector3.UP), Vector3(c.x, c.y + SOBE_DO_CHAO, c.z))
	_material.set_shader_parameter("forma", 7)
	_material.set_shader_parameter("raio", r)
	_aparecer()


## Hexágono de `r` m do centro ao meio de cada lado, com dois lados paralelos ao eixo X.
func hexagono(c: Vector3, r: float) -> void:
	forma = Forma.HEXAGONO
	abertura = 0.0
	centro = c
	raio = r
	raio_interno = 0.0
	_caixa(r * 2.32, r * 2.0)
	global_transform = Transform3D(Basis.IDENTITY, Vector3(c.x, c.y + SOBE_DO_CHAO, c.z))
	_material.set_shader_parameter("forma", 8)
	_material.set_shader_parameter("raio", r)
	_aparecer()


func _caixa(x: float, z: float) -> void:
	_plano.size = Vector3(x + 0.1, ALTURA * 2.0, z + 0.1)


## Ponto da borda em `u` (0 a 1), no espaço do desenho.
func _na_borda(u: float) -> Vector3:
	var a := u * TAU
	match forma:
		Forma.FAIXA:
			var x := _plano.size.x * 0.5
			var z := _plano.size.z * (u * 2.0 - floorf(u * 2.0) - 0.5)
			return Vector3(x if u < 0.5 else -x, 0.0, z)
		Forma.CONE:
			a = lerpf(-abertura, abertura, u)
			return Vector3(sin(a), 0.0, -cos(a)) * raio
		Forma.MEIA_LUA:
			a = lerpf(-2.0, 2.0, u)
			return Vector3(sin(a), 0.0, -cos(a)) * raio
		Forma.XIS:
			a = floorf(u * 4.0) * PI * 0.5 + PI * 0.25
			return Vector3(sin(a), 0.0, cos(a)) * raio * (0.4 + 0.6 * fmod(u * 4.0, 1.0))
	return Vector3(sin(a), 0.0, cos(a)) * raio


## Quadradinhos da cor do perigo; garras e rachaduras soltam também pedras, o floco solta gelo.
func _espalhar_fagulhas() -> void:
	if _fagulhas == null:
		if _cubo == null:
			_cubo = BoxMesh.new()
			_cubo.size = Vector3.ONE * 0.16
		_mat_fagulhas = ShaderMaterial.new()
		_mat_fagulhas.shader = SHADER_FAGULHAS
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = _cubo
		mm.instance_count = FAGULHAS
		_fagulhas = MultiMeshInstance3D.new()
		_fagulhas.multimesh = mm
		_fagulhas.material_override = _mat_fagulhas
		_fagulhas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_fagulhas)
	var s := simbolo()
	var cores: Array = CORES[nivel()]
	_mat_fagulhas.set_shader_parameter("sentido", -1.0 if s in [Simbolo.ALVO, Simbolo.BLOCO] else 1.0)
	for i in FAGULHAS:
		var solta := i % 3 == 0 and s in [Simbolo.GARRAS, Simbolo.RACHADURAS, Simbolo.FLOCO, Simbolo.ALVO, Simbolo.BLOCO]
		var onde := _na_borda((i + randf() * 0.8) / FAGULHAS) * (randf_range(0.35, 0.95) if solta else randf_range(0.97, 1.06))
		var tinta: Color = cores[i % 2]
		if solta:
			tinta = Color("bfe9ff") if s in [Simbolo.FLOCO, Simbolo.BLOCO] else Color("6b4a33")
		_fagulhas.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, randf() * TAU), onde))
		_fagulhas.multimesh.set_instance_color(i, tinta)
		_fagulhas.multimesh.set_instance_custom_data(i, Color(randf(), randf_range(0.45, 0.9), randf_range(1.6, 2.6) if solta else randf_range(0.7, 1.2),
			6.0 if s in [Simbolo.ALVO, Simbolo.BLOCO] else randf_range(0.8, 1.8)))


func _aparecer() -> void:
	_material.set_shader_parameter("simbolo", simbolo())
	var tamanho := [forma, _plano.size, estilo]                # a mira que segue o alvo chama isto a cada quadro: as fagulhas só mudam com a área
	if tamanho != _medida:
		_medida = tamanho
		_espalhar_fagulhas()
		_enfeitar()
	_intensidade = 1.0
	_enchimento = 0.0
	_por("enchimento", 0.0)
	_por("intensidade", 1.0)
	_material.set_shader_parameter("clarao", 0.0)
	visible = true


## Peças do golpe que dependem só da área e da carga (por isso o convidado as vê sem mensagem própria): cristais nos cantos da prisão, bloco que cai no
## alvo, cúpula e nevasca do refúgio.
func _enfeitar() -> void:
	if is_instance_valid(_enfeites):
		_enfeites.queue_free()
	_enfeites = Node3D.new()
	add_child(_enfeites)
	if forma == Forma.HEXAGONO:
		for k in 6:
			var a := k * TAU / 6.0
			for lado: float in [0.0, -0.45, 0.45]:
				var alto := raio * (0.62 if lado == 0.0 else 0.34)
				var c := _peca(BoxMesh.new(), CORES[nivel()][1] if lado == 0.0 else CORES[nivel()][0])
				(c.mesh as BoxMesh).size = Vector3(raio * 0.12, alto, raio * 0.12)
				c.set_meta("pe", Vector3(cos(a), 0.0, sin(a)) * raio * 1.1547 + Vector3(-sin(a), 0.0, cos(a)) * lado)
				c.set_meta("alto", alto)
				c.rotation = Vector3(0.0, -a, lado * 0.5)
	elif simbolo() == Simbolo.BLOCO:
		var b := _peca(BoxMesh.new(), Color("a9e2ff"))
		(b.mesh as BoxMesh).size = Vector3.ONE * raio * 0.75
		b.rotation = Vector3(0.5, 0.7, 0.3)
	elif simbolo() == Simbolo.ESCUDO:
		var meia := SphereMesh.new()
		meia.radius = raio
		meia.height = raio
		meia.is_hemisphere = true
		meia.radial_segments = 24
		meia.rings = 8
		_peca(meia, Color(CORES[nivel()][0], 0.22))
		var neve := MultiMesh.new()
		neve.transform_format = MultiMesh.TRANSFORM_3D
		neve.mesh = BoxMesh.new()
		neve.mesh.size = Vector3(0.9, 0.05, 0.05)
		neve.instance_count = 160
		for i in neve.instance_count:
			var a := randf() * TAU
			neve.set_instance_transform(i, Transform3D(Basis(Vector3.UP, -a + PI * 0.5), Vector3(cos(a), 0.0, sin(a)) * randf_range(raio * 1.3, raio + 13.0) + Vector3.UP * randf_range(0.2, 5.5)))
		var n := MultiMeshInstance3D.new()
		n.multimesh = neve
		n.material_override = _tinta(Color(1.0, 1.0, 1.0, 0.7))
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.set_meta("gira", true)
		_enfeites.add_child(n)
	_mover_enfeites(0.0)


func _peca(malha: Mesh, tinta: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = malha
	m.material_override = _tinta(tinta)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_enfeites.add_child(m)
	return m


static func _tinta(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.render_priority = 12                                  # depois da área, que é pintada por cima de tudo que é transparente
	return m


func _mover_enfeites(f: float) -> void:
	for n: Node3D in _enfeites.get_children():
		if n.has_meta("pe"):                                   # o cristal brota na segunda metade da carga
			var k := smoothstep(0.4, 0.95, f)
			n.scale = Vector3(1.0, maxf(k, 0.01), 1.0)
			n.position = (n.get_meta("pe") as Vector3) + Vector3.UP * float(n.get_meta("alto")) * 0.5 * k
		elif n.has_meta("gira"):
			n.rotation.y = f * 5.0
		elif simbolo() == Simbolo.BLOCO:                       # aparece no alto e chega ao chão junto com o contato
			var queda := clampf((f - 0.6) / 0.4, 0.0, 1.0)
			n.visible = queda > 0.0
			n.position.y = 15.0 * (1.0 - queda * queda) + raio * 0.3


func _por(nome: String, valor: float) -> void:
	_material.set_shader_parameter(nome, valor)
	_mat_fagulhas.set_shader_parameter(nome, valor)


## `f` de 0 a 1: quanto da preparação já passou (o cheio chega à borda no contato).
func preencher(f: float) -> void:
	_enchimento = clampf(f, 0.0, 1.0) * 1.02
	_por("enchimento", _enchimento)
	_mover_enfeites(minf(_enchimento, 1.0))


## No contato: clarão branco e some em 0,25 s.
func estourar() -> void:
	_por("enchimento", 2.0)
	var t := create_tween()
	t.tween_method(func(v: float) -> void:
		_por("intensidade", minf(1.0, v * 1.6))
		_material.set_shader_parameter("clarao", clampf(v * 2.0 - 1.0, 0.0, 1.0)), 1.0, 0.0, 0.25)
	t.tween_callback(esconder)


func esconder() -> void:
	visible = false


# ------------------------------------------------------------------ geometria do dano (a MESMA do que se vê)
## `p` (plano XZ) dentro do círculo de `r` m em `c`?
static func dentro_disco(p: Vector3, c: Vector3, r: float) -> bool:
	return Vector2(p.x - c.x, p.z - c.z).length() <= r


static func dentro_anel(p: Vector3, c: Vector3, r_interno: float, r: float) -> bool:
	var d := Vector2(p.x - c.x, p.z - c.z).length()
	return d <= r and d >= r_interno


static func dentro_cone(p: Vector3, c: Vector3, direcao: Vector3, r: float, meio_angulo: float) -> bool:
	var v := Vector2(p.x - c.x, p.z - c.z)
	if v.length() > r:
		return false
	return v.length() < 0.001 or absf(v.angle_to(Vector2(direcao.x, direcao.z))) <= meio_angulo


static func dentro_meia_lua(p: Vector3, c: Vector3, direcao: Vector3, r: float) -> bool:
	var f := Vector2(direcao.x, direcao.z).normalized()
	var v := Vector2(p.x - c.x, p.z - c.z)
	return v.length() <= r and v.distance_to(-f * 0.35 * r) >= 0.75 * r


static func dentro_hexagono(p: Vector3, c: Vector3, r: float) -> bool:
	var v := Vector2(absf(p.x - c.x), absf(p.z - c.z))
	return v.y <= r and v.x * 0.8660254 + v.y * 0.5 <= r


static func dentro_xis(p: Vector3, c: Vector3, direcao: Vector3, comprimento: float, l: float) -> bool:
	for lado: float in [PI / 4.0, -PI / 4.0]:
		var meia := Vector3(direcao.x, 0.0, direcao.z).normalized().rotated(Vector3.UP, lado) * comprimento * 0.5
		if dentro_faixa(p, c - meia, c + meia, l):
			return true
	return false


## `p` dentro da faixa de `a` a `b` com `l` m de largura (as pontas incluem meia largura, como o desenho)?
static func dentro_faixa(p: Vector3, a: Vector3, b: Vector3, l: float) -> bool:
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var ap := Vector2(p.x - a.x, p.z - a.z)
	var comprimento := ab.length()
	if comprimento < 0.001:
		return ap.length() <= l * 0.5
	var u := ab / comprimento
	var ao_longo := ap.dot(u)
	var lateral := absf(ap.dot(Vector2(-u.y, u.x)))
	return ao_longo >= 0.0 and ao_longo <= comprimento and lateral <= l * 0.5
