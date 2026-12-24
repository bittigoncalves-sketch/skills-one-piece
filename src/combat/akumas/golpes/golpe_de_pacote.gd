class_name GolpeDePacote
extends AkumaGolpe
## Base dos golpes de longe feitos com os pacotes importados pelo dono (23/12/2026): mira no centro da tela, tiras de pixel art, círculos e sons.
## `assets/vfx/pixel_cc0` é CC0 (vai para o git). `assets/textures/terceiros` e `assets/audio/terceiros` ficam FORA do git: sem eles o golpe continua
## valendo, só perde o círculo e usa o som sintetizado de sempre.
const TIRAS := "res://assets/vfx/pixel_cc0/%s.png"
const CIRCULOS := "res://assets/textures/terceiros/circulos/%s.png"
const VOZES := "res://assets/audio/terceiros/soundza/%s.wav"
static var _cache := {}
var _ja := {}


static func _carregar(caminho: String) -> Resource:
	if not _cache.has(caminho):
		_cache[caminho] = load(caminho) if ResourceLoader.exists(caminho) else null
	return _cache[caminho]


# ------------------------------------------------------------------ mira
## O inimigo mais perto do CENTRO da mira, até `desvio` m dela. A linha da mira passa por `ponto` na direção `mira`.
func da_mira() -> Node3D:
	var melhor: Node3D
	var menor := float(g.get("desvio", 4.0))
	for a in AkumaAcerto.alvos(dono.get_tree(), dono):
		var c := AlvosDeGolpe.centro(a)
		var rel := c - peito()
		if rel.length() > float(g.get("alcance", 12.0)) or rel.dot(mira) <= 0.0:
			continue
		var fora := (c - ponto).cross(mira.normalized()).length() if ponto != Vector3.ZERO else rel.cross(mira.normalized()).length()
		if fora < menor and bate_parede(peito(), c).is_empty():
			menor = fora
			melhor = a
	return melhor


## Servidor, antes de avisar os outros: `ponto` vira o alvo, e todos os peers partem do mesmo lugar.
func mirar_assistido() -> void:
	var a := da_mira()
	if a == null:
		return
	ponto = AlvosDeGolpe.centro(a)
	mira = (ponto - peito()).normalized()
	var plano := Vector3(mira.x, 0.0, mira.z)
	if plano.length_squared() > 0.0001:
		dir = plano.normalized()


## Golpe contínuo: para onde a câmera olha AGORA, corrigido para sair do peito (a câmera fica no ombro) e puxado ao alvo perto da mira.
func remirar() -> Vector3:
	if nativa != null:
		mira = nativa._mira()
		ponto = nativa.ponto_mirado(float(g.get("alcance", 12.0)))
	var a := da_mira()
	var r := (AlvosDeGolpe.centro(a) - peito()).normalized() if a != null else rumo(peito())
	var plano := Vector3(r.x, 0.0, r.z)
	if plano.length_squared() > 0.01:
		dir = plano.normalized()
	return r


# ------------------------------------------------------------------ tempo e dano
func _canal_voltou(_seg: float) -> void:
	for q in _ja.keys():
		if float(q) >= float(canal[0]):
			_ja.erase(q)


## Verdadeiro uma única vez, quando o relógio do golpe passa de `q` segundos.
func em(q: float) -> bool:
	if t < q or _ja.has(q):
		return false
	_ja[q] = true
	return true


func ferir(lista: Array[Node3D], dano: float, de: Vector3, prende_s := 0.0, longe := 0.0, mais := {}) -> void:
	for a in lista:
		acertar(a, dano, de, mais)
		if prende_s > 0.0:
			prender(a, prende_s)
		if longe > 0.0:
			var fora := (a.global_position - de) * Vector3(1, 0, 1)
			empurrar(a, fora if fora.length_squared() > 0.01 else dir, longe, 0.2)


## Cura o dono em `fracao` da vida máxima (só no servidor; a barra replica).
func curar(fracao: float) -> void:
	if com_dano and is_instance_valid(dono) and float(dono.health) > 0.0:
		dono.health = minf(float(dono.max_health), float(dono.health) + float(dono.max_health) * fracao)


# ------------------------------------------------------------------ desenho e som
## Tira animada (quadros quadrados lado a lado) de frente para a câmera.
func quadro(tira: String, onde: Vector3, tamanho: float, dur := 0.5, tinta := Color.WHITE, voltas := 1, pai: Node3D = null) -> Sprite3D:
	var tex := _carregar(TIRAS % tira) as Texture2D
	if tex == null:
		return null
	var s := Sprite3D.new()
	s.texture = tex
	s.hframes = maxi(1, tex.get_width() / tex.get_height())
	s.pixel_size = tamanho / tex.get_height()
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.modulate = tinta
	s.shaded = false
	(pai if pai != null else self as Node3D).add_child(s)
	if pai == null:
		s.top_level = true
		s.global_position = onde
	else:
		s.position = onde
	var tw := s.create_tween().set_loops(voltas)
	tw.tween_method(func(q: float) -> void: s.frame = mini(int(q), s.hframes - 1), 0.0, float(s.hframes), dur)
	if voltas > 0:
		tw.finished.connect(s.queue_free)
	return s


## Círculo no chão (ou de pé, com `normal`), girando.
func circulo(nome: String, onde: Vector3, raio: float, dur: float, normal := Vector3.UP, tinta := Color.WHITE) -> MeshInstance3D:
	var tex := _carregar(CIRCULOS % nome) as Texture2D
	var forma := PlaneMesh.new()
	forma.size = Vector2.ONE * raio * 2.0
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = tinta if tex != null else Color(c1, 0.25)
	mat.albedo_texture = tex
	var m := malha(self, forma, mat)
	m.top_level = true
	var b := Basis(Quaternion(Vector3.UP, normal.normalized())) if normal.normalized().dot(Vector3.UP) > -0.999 else Basis(Vector3.RIGHT, PI)
	m.global_transform = Transform3D(b, onde + normal * 0.06)
	var tw := m.create_tween()
	tw.tween_method(func(q: float) -> void:
			var k := minf(1.0, minf(q * 8.0, (1.0 - q) * 6.0))
			m.global_transform.basis = b * Basis(Vector3.UP, q * dur * 1.6) * Basis.from_scale(Vector3.ONE * maxf(k, 0.01)), 0.0, 1.0, dur)
	tw.tween_callback(m.queue_free)
	return m


func anel(onde: Vector3, raio: float, cor: Color, grosso := 0.08) -> MeshInstance3D:
	var forma := TorusMesh.new()
	forma.outer_radius = raio
	forma.inner_radius = raio - grosso
	forma.rings = 40
	var m := malha(self, forma, material_vivo(cor, 1.8, 0.95))
	m.top_level = true
	m.global_position = onde
	return m


## Som do pacote; sem o arquivo, o sintetizado `reserva`.
func voz(nome: String, onde: Vector3, tom := 1.0, db := -4.0, reserva := "impact") -> void:
	var fluxo := _carregar(VOZES % nome) as AudioStream
	if fluxo == null:
		som(reserva, onde, tom)
		return
	var cena := get_tree().current_scene
	if cena == null:
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = fluxo
	p.volume_db = db
	p.pitch_scale = tom * rng.randf_range(0.96, 1.04)
	p.unit_size = 9.0
	p.max_distance = 70.0
	cena.add_child(p)
	p.global_position = onde
	p.finished.connect(p.queue_free)
	p.play()


## Barra de 1 m esticada de `de` até `ate` (braços, lâminas, raios). Devolve a mesma malha para mover depois.
func barra(m: MeshInstance3D, de: Vector3, ate: Vector3, grossura: float, mat: Material = null) -> MeshInstance3D:
	if m == null:
		var caixa := BoxMesh.new()
		m = malha(self, caixa, mat)
		m.top_level = true
	var rel := ate - de
	apontar(m, de + rel * 0.5, rel)
	m.scale = Vector3(grossura, grossura, maxf(rel.length(), 0.02))
	return m


## Matéria comum (pele, massa, pedra, sombra): recebe a luz do mundo. `material_vivo` com pouca energia sai preto (fotos de 23/12/2026).
static func solido(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.roughness = 0.9
	return m


## Onde pousar perto de `p` sem cair em cima de alguém: recua do inimigo na direção de quem chega.
func pouso(p: Vector3) -> Vector3:
	for a in alvos_perto(p, 1.8):
		var fora := (pes() - a.global_position) * Vector3(1, 0, 1)
		var antes := fora.normalized() if fora.length() > 0.1 else -dir
		# alvo colado: parar antes dele seria não sair do lugar; atravessa e chega nas costas
		return chao(a.global_position + antes * (1.7 if fora.length() > 3.7 else -1.7))
	return p


static func bola(pai: Node3D, raio: float, mat: Material, pos := Vector3.ZERO, achata := Vector3.ONE) -> MeshInstance3D:
	var forma := SphereMesh.new()
	forma.radius = raio
	forma.height = raio * 2.0
	forma.radial_segments = 14
	forma.rings = 7
	var m := malha(pai, forma, mat, pos)
	m.scale = achata
	return m


static func caixa(pai: Node3D, tam: Vector3, mat: Material, pos := Vector3.ZERO, giro := Vector3.ZERO) -> MeshInstance3D:
	var forma := BoxMesh.new()
	forma.size = tam
	return malha(pai, forma, mat, pos, giro)


## Projétil teleguiado comum destes kits. `o` acrescenta/troca chaves de `atirar_projetil`.
func teleguiado(de: Vector3, rumo_: Vector3, visual: Node3D, o := {}) -> Dictionary:
	var vel := float(g.get("velocidade", 24.0))
	var base := {"vel": rumo_.normalized() * vel, "vida": float(g.get("alcance", 30.0)) / vel + 0.3, "raio": 0.5, "guiado": 6.0, "dano": float(g.get("dano", 0.0)), "visual": visual}
	base.merge(o, true)
	return atirar_projetil(de, base)
