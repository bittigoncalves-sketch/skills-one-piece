extends RefCounted
## EFEITOS DOS PACOTES BAIXADOS (LISTA 7, 24/12/2026) usados pelos Stands: acerto, bala, estilhaço de gelo, explosão de fogo, trevas e onda de choque.
## Origem: github.com/kai777123/godot-4-free-vfx (MIT, licença dentro de cada pasta de `addons/`) e Kenney Particle Pack (CC0).
## Só desenho: cada tela cria o seu, na cena (cancelar o golpe não corta o efeito). Com muitos vivos, os novos não nascem.

const ADDONS := "res://addons/%s"
const ACERTO := "edgeflux_fx/presets/3d/hit_spark_steel.tscn"
const PALETA_DE_ACERTO := "edgeflux_fx/core/edgeflux_palette.gd"
const BALA := "muzzlux_fx/presets/3d/impact_%s.tscn"
const GELO := "glacilux_fx/presets/3d/impact_shards.tscn"
const FOGO := "pyrolux_fx/presets/3d/explosion_grenade.tscn"
const TREVAS := "glyphlux_fx/presets/3d/dark_impact.tscn"
const ONDA := "blastlux_fx/presets/3d/shockwave_dust_ring.tscn"
const PALETA_DA_ONDA := "blastlux_fx/core/blastlux_palette.gd"
const CLARAO := "res://assets/textures/kenney_particulas/clarao_%d.png"
const MAX_VIVOS := 18          # ao mesmo tempo, somando todos os jogadores

enum Estilo {FAISCA, CRITICO, SECO, MAGICO}          # mesma ordem de EdgefluxHit3D.Style

static var _vivos := 0
static var _paletas := {}
static var _terra: Resource


static func vivos() -> int:
	return _vivos


## `ajustes` entram ANTES de o nó ir para a cena: mudar o tamanho depois faz os pacotes remontarem as peças e perderem o disparo.
static func _por(arvore: SceneTree, caminho: String, dura: float, ajustes: Dictionary) -> Node3D:
	if DisplayServer.get_name() == "headless" or arvore == null or arvore.current_scene == null or _vivos >= MAX_VIVOS:
		return null
	var cena := load(ADDONS % caminho) as PackedScene
	if cena == null:
		return null
	var no := cena.instantiate() as Node3D
	if "autoplay" in no:
		no.set("autoplay", false)
	for p: String in ajustes:
		no.set(p, ajustes[p])
	arvore.current_scene.add_child(no)
	_contar(arvore, no, dura)
	return no


static func _contar(arvore: SceneTree, no: Node, dura: float) -> void:
	_vivos += 1
	no.tree_exited.connect(func() -> void: _vivos -= 1)
	arvore.create_timer(dura).timeout.connect(no.queue_free)


## Acerto de punho ou lâmina, na cor do Stand. Luz só no golpe pesado: uma rajada de socos acenderia uma dúzia.
static func acerto(arvore: SceneTree, onde: Vector3, para: Vector3, cor: Color, estilo := Estilo.FAISCA, tamanho := 1.0) -> void:
	var no := _por(arvore, ACERTO, 1.6, {"palette": _paleta(cor), "style": estilo, "size": tamanho, "light_enabled": estilo == Estilo.CRITICO})
	if no != null:
		no.call("hit", onde, para)


static func _paleta(cor: Color) -> Resource:
	if not _paletas.has(cor):
		var p: Resource = load(ADDONS % PALETA_DE_ACERTO).new()
		p.set("core_color", cor.lerp(Color.WHITE, 0.75))
		p.set("glow_color", cor)
		p.set("tail_color", cor.darkened(0.45))
		p.set("spark_color", cor.lerp(Color.WHITE, 0.35))
		p.set("light_color", cor)
		_paletas[cor] = p
	return _paletas[cor]


## Bala que bateu: faísca de metal em corpo, lasca e poeira em parede ou chão.
static func bala(arvore: SceneTree, onde: Vector3, normal: Vector3, no_corpo: bool, forca := 1.0) -> void:
	var no := _por(arvore, BALA % ("metal" if no_corpo else "concrete"), 2.2, {"size": 4.5 * forca, "debris_size": 0.1})
	if no != null:
		no.call("burst", onde, normal)


## Estilhaços de gelo presos ao chão, com névoa.
static func gelo(arvore: SceneTree, onde: Vector3, raio: float) -> void:
	var no := _por(arvore, GELO, 3.2, {"radius": raio, "force": 3.0 + raio * 1.4, "crown_size": 0.35 + raio * 0.3})
	if no != null:
		no.global_position = onde
		no.call("trigger")          # `burst_at` com normal para cima espelha o nó e as peças saem com tamanho negativo (defeito do pacote)


## Bola de fogo. Sem fumaça (cobria a câmera no golpe de área) e sem marca no chão.
static func fogo(arvore: SceneTree, onde: Vector3, raio: float) -> void:
	var no := _por(arvore, FOGO, 2.6, {"scorch": false, "burn_time": 0.0, "smoke": 0, "dust": false, "radius": raio})
	if no != null:
		no.call("explode_at", onde)


static func trevas(arvore: SceneTree, onde: Vector3, para: Vector3, tamanho: float) -> void:
	var no := _por(arvore, TREVAS, 1.6, {"size": tamanho})
	if no != null:
		no.call("burst", onde, para, 1.0)


## Onda de poeira que corre pelo chão até `raio` m. A distorção de tela fica com a onda do jogo.
static func poeira(arvore: SceneTree, onde: Vector3, raio: float) -> void:
	if _terra == null:
		_terra = load(ADDONS % PALETA_DA_ONDA).new()
		var cores := {"core": Color("fff4dc"), "hot": Color("f0dcb4"), "cool": Color("c8ae84"), "smoke": Color(0.80, 0.72, 0.58, 0.55), "dust": Color(0.86, 0.78, 0.64, 0.6), "light": Color("ffe9c4")}
		for c: String in cores:
			_terra.set(c, cores[c])
	var no := _por(arvore, ONDA, 2.4, {"ripple": false, "palette": _terra})
	if no != null:
		no.call("wave_at", onde, raio)


## Clarão na boca da arma: dois planos cruzados ao longo do cano, por 90 ms.
static func clarao(arvore: SceneTree, onde: Vector3, para: Vector3, tamanho: float) -> void:
	if DisplayServer.get_name() == "headless" or arvore == null or arvore.current_scene == null or _vivos >= MAX_VIVOS:
		return
	var imagem := load(CLARAO % (randi() % 3 + 1)) as Texture2D
	if imagem == null:
		return
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = imagem
	m.albedo_color = Color(1.9, 1.35, 0.6)
	var plano := QuadMesh.new()
	plano.size = Vector2.ONE * tamanho
	plano.center_offset = Vector3(0, tamanho * 0.42, 0)          # a base da chama fica na boca do cano
	plano.material = m
	var raiz := Node3D.new()
	arvore.current_scene.add_child(raiz)
	var eixo := para.normalized()
	raiz.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, eixo)) if eixo.y > -0.99 else Basis(Vector3.RIGHT, PI), onde)
	for i in 2:
		var peca := MeshInstance3D.new()
		peca.mesh = plano
		peca.rotation.y = i * PI * 0.5
		peca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		raiz.add_child(peca)
	_contar(arvore, raiz, 0.09)
