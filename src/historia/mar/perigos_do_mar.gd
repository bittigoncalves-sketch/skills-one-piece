extends Node3D
## PERIGOS DO MAR (17/12/2026, pedido do dono): com um barco da frota em mar aberto surgem NAVIOS PIRATAS que atiram balas de canhão, TSUNAMIS e
## FURACÕES. Um por vez, e nunca junto de um encontro com besta. O dano no casco é FRAÇÃO da vida do navio: o perigo é o mesmo num bote e num galeão.
## Contra cada um há resposta: afundar (ou fugir do) pirata, virar a proa para o tsunami, sair de dentro do furacão.
const INTERVALO := 10.0
const MEDIA_ENTRE_PERIGOS := 110.0
const FOLGA := 45.0
const PESOS := {"pirata": 60.0, "tsunami": 20.0, "furacao": 20.0}
const FRACAO_DA_BALA := 0.035
const FRACAO_DO_TSUNAMI := 0.30
const FRACAO_DO_TSUNAMI_DE_PROA := 0.05
const FRACAO_DO_FURACAO_POR_S := 0.012
const RAIO_DO_FURACAO := 28.0
const PREMIO_DO_PIRATA := 120

var mar: Node                          # o `Mar`: dá `encontros` (bestas), `mar_aberto` e `barco_pilotado`
var progressao: ProgressaoDoPersonagem
var hud: Node
var bib: BibliotecaDeModelos
var rng := RandomNumberGenerator.new()
var perigo: Node3D
var barco: Node3D
var _relogio := INTERVALO
var _folga := 20.0


class NavioPirata extends AnimatableBody3D:
	const DISTANCIA := 38.0
	const ALCANCE := 80.0
	const VELOCIDADE := 7.0
	const CADENCIA := 4.5
	const DESISTE := 230.0
	var perigos: Node
	var health := 600.0
	var max_health := 600.0
	var ficha := {"nome": "Navio pirata", "chefe": true}
	var _tiro := 3.0
	var _fim := -1.0
	var _vida: Label3D

	func take_damage(amount: float, _de := Vector3.ZERO, _kb := Vector3.ZERO, _stun := 0.0) -> void:
		if health <= 0.0 or amount <= 0.0:
			return
		health = maxf(0.0, health - amount)
		_vida.text = "Navio pirata  %d / %d" % [ceili(health), roundi(max_health)]
		if health <= 0.0:
			_fim = 4.0
			remove_from_group("enemy")
			remove_from_group("alvo_de_golpe")
			collision_layer = 0
			perigos.premiar()

	func boss() -> bool:
		return true

	func montar(modelo: Node3D) -> void:
		sync_to_physics = false
		add_to_group("enemy")
		set_meta("casco_pirata", true)          # o convidado vê o casco, não uma cápsula
		add_to_group("alvo_de_golpe")
		if modelo != null:
			add_child(modelo)
		var col := CollisionShape3D.new()
		var caixa := BoxShape3D.new()
		caixa.size = Vector3(6, 6, 14)
		col.shape = caixa
		col.position.y = 3.0
		add_child(col)
		_vida = Label3D.new()
		_vida.name = "Vida"
		_vida.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_vida.no_depth_test = true
		_vida.font_size = 48
		_vida.outline_size = 10
		_vida.pixel_size = 0.05
		_vida.position.y = 26.0
		_vida.modulate = Color(1.0, 0.4, 0.3)
		_vida.text = "Navio pirata  %d / %d" % [roundi(health), roundi(max_health)]
		add_child(_vida)

	func _physics_process(delta: float) -> void:
		var alvo: Node3D = perigos.barco
		if _fim >= 0.0:
			_fim -= delta
			position.y -= delta * 2.0
			rotation.z += delta * 0.15
			if _fim <= 0.0:
				queue_free()
			return
		if not is_instance_valid(alvo) or global_position.distance_to(alvo.global_position) > DESISTE:
			queue_free()
			return
		# Persegue até a distância de tiro e então dá voltas, de lado para o alvo.
		var para := alvo.global_position - global_position
		para.y = 0.0
		var rumo := para.normalized()
		if para.length() < DISTANCIA + 6.0:
			rumo = rumo.rotated(Vector3.UP, PI * 0.5) - rumo * clampf((DISTANCIA - para.length()) / 10.0, -1.0, 1.0)
		global_position += rumo.normalized() * VELOCIDADE * delta
		global_position.y = perigos.nivel(global_position, global_position.y)
		rotation.y = lerp_angle(rotation.y, atan2(-rumo.x, -rumo.z), minf(1.0, delta * 1.5))
		_tiro -= delta
		if _tiro <= 0.0 and para.length() <= ALCANCE:
			_tiro = CADENCIA
			atirar(alvo)

	func atirar(alvo: Node3D) -> Node3D:
		var bala := Bala.new()
		bala.perigos = perigos
		bala.origem = global_position + Vector3.UP * 4.0
		var vel: Vector3 = alvo.get("velocity") if alvo.get("velocity") != null else Vector3.ZERO
		# Mira onde o barco VAI estar, com erro: parado ele leva quase tudo, manobrando desvia.
		bala.duracao = clampf(bala.origem.distance_to(alvo.global_position) / 30.0, 0.8, 3.0)
		bala.destino = alvo.global_position + Vector3(vel.x, 0, vel.z) * bala.duracao + Vector3(perigos.rng.randf_range(-3, 3), 1.0, perigos.rng.randf_range(-3, 3))
		perigos.add_child(bala)
		bala.global_position = bala.origem
		McVisual.som(get_tree(), "entity.generic.explode", McVec3.de_godot(bala.origem), 1.2, 0.7)
		return bala


class Bala extends Node3D:
	var perigos: Node
	var origem := Vector3.ZERO
	var destino := Vector3.ZERO
	var duracao := 1.5
	var _t := 0.0

	func _ready() -> void:
		add_to_group("perigo_do_mar")
		set_meta("efeito_coop", "bala")
		var m := MeshInstance3D.new()
		var esfera := SphereMesh.new()
		esfera.radius = 0.45
		esfera.height = 0.9
		m.mesh = esfera
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.07, 0.07, 0.08)
		m.material_override = mat
		add_child(m)

	func _physics_process(delta: float) -> void:
		_t += delta
		var k := minf(_t / duracao, 1.0)
		global_position = origem.lerp(destino, k) + Vector3.UP * sin(k * PI) * 9.0
		var b: Node3D = perigos.barco
		if is_instance_valid(b):
			var local: Vector3 = b.to_local(global_position)
			var casco: Vector3 = b.tamanho_casco
			if k > 0.5 and absf(local.x) <= casco.x * 0.5 and absf(local.z) <= casco.z * 0.5 and local.y <= casco.y + 2.0:
				perigos.ferir(perigos.FRACAO_DA_BALA)
				McVisual.particula(get_tree(), "minecraft:explosion", McVec3.de_godot(global_position), 8, 0.8, 0.5, 0.8, 0.1)
				queue_free()
				return
		if k >= 1.0:
			McVisual.particula(get_tree(), "minecraft:splash", McVec3.de_godot(global_position), 40, 1.0, 0.4, 1.0, 0.1)
			queue_free()


## Muralha de água que atravessa o mar até o barco.
class Tsunami extends Node3D:
	const VELOCIDADE := 16.0
	const LARGURA := 90.0
	var perigos: Node
	var rumo := Vector3.FORWARD
	var _andou := 0.0
	var _bateu := false

	func _ready() -> void:
		# Onda em blocos: colunas de alturas diferentes (crista irregular) com espuma no topo e na frente.
		var agua := [Color(0.07, 0.27, 0.45), Color(0.10, 0.36, 0.55)]
		var largura := LARGURA / 30.0
		for i in 30:
			var x := -LARGURA * 0.5 + (i + 0.5) * largura
			var alto := 9.0 + sin(i * 0.9) * 2.2 + sin(i * 2.3) * 1.1
			_bloco(Vector3(largura, alto, 5.0), Vector3(x, alto * 0.5 - 1.0, 0), agua[i % 2])
			_bloco(Vector3(largura, 1.3, 3.0), Vector3(x, alto - 0.6, -2.2), Color(0.92, 0.96, 1.0))      # a crista dobra para a frente
			_bloco(Vector3(largura * 0.6, 0.9, 1.6), Vector3(x + sin(i * 4.1), 0.2, -3.4), Color(0.80, 0.90, 0.96))
		add_to_group("perigo_do_mar")
		set_meta("efeito_coop", "tsunami")
		look_at(global_position + rumo, Vector3.UP)

	func _bloco(tam: Vector3, pos: Vector3, cor: Color) -> void:
		var m := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = tam
		m.mesh = caixa
		var mat := StandardMaterial3D.new()
		mat.albedo_color = cor            # opaco: o passe de contorno apaga material transparente
		m.material_override = mat
		m.position = pos
		add_child(m)

	func _physics_process(delta: float) -> void:
		var passo := VELOCIDADE * delta
		global_position += rumo * passo
		_andou += passo
		var b: Node3D = perigos.barco
		if not _bateu and is_instance_valid(b):
			var d := b.global_position - global_position
			if absf(d.dot(rumo)) < 4.0 and absf(d.dot(rumo.cross(Vector3.UP))) < LARGURA * 0.5:
				_bateu = true
				perigos.bater_tsunami(b, rumo)
		if _andou > 260.0:
			queue_free()


## Coluna de vento que vaga puxando o que chega perto.
class Furacao extends Node3D:
	const VIDA := 40.0
	const PUXAO := 4.0
	var perigos: Node
	var deriva := Vector3.ZERO
	var _t := 0.0
	var _dano := 0.0

	func _ready() -> void:
		add_to_group("perigo_do_mar")
		set_meta("efeito_coop", "furacao")
		# Funil em blocos: andares de cubos em círculo, cada andar mais largo, girando em velocidades diferentes.
		var cinzas := [Color(0.35, 0.39, 0.45), Color(0.55, 0.60, 0.67), Color(0.80, 0.84, 0.88)]
		for i in 10:
			var andar := Node3D.new()
			andar.position = Vector3(sin(i * 1.7) * 0.9, 1.5 + i * 3.0, cos(i * 1.7) * 0.9)
			add_child(andar)
			var raio := 2.5 + i * 1.25
			var n := 7 + i
			for k in n:
				if (k + i) % 6 == 0:
					continue                                  # vãos: dá para ver o giro
				var a := TAU * k / n
				var cubo := MeshInstance3D.new()
				var caixa := BoxMesh.new()
				caixa.size = Vector3(TAU * raio / n * 1.15, 2.5, 1.6)
				cubo.mesh = caixa
				cubo.material_override = _material(cinzas[(i + k) % 3])
				cubo.position = Vector3(cos(a), 0, sin(a)) * raio
				cubo.rotation.y = PI * 0.5 - a
				andar.add_child(cubo)

	static func _material(cor: Color) -> StandardMaterial3D:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = cor            # opaco: o passe de contorno apaga material transparente
		return mat

	func _physics_process(delta: float) -> void:
		_t += delta
		global_position += deriva * delta
		for i in get_child_count():
			(get_child(i) as Node3D).rotate_y(delta * (6.0 - i * 0.4))
		var b: Node3D = perigos.barco
		if is_instance_valid(b):
			var para := global_position - b.global_position
			para.y = 0.0
			if para.length() < perigos.RAIO_DO_FURACAO:
				b.global_position += para.normalized() * PUXAO * delta
				_dano += delta
				if _dano >= 1.0:
					_dano -= 1.0
					perigos.ferir(perigos.FRACAO_DO_FURACAO_POR_S)
		if _t > VIDA:
			queue_free()


## Co-op: o mesmo desenho no convidado, parado (quem move é o espelho) e fora do grupo (ele não o espelha de volta).
static func so_o_visual(tipo: String) -> Node3D:
	var no: Node3D = Tsunami.new() if tipo == "tsunami" else (Furacao.new() if tipo == "furacao" else Bala.new())
	no.ready.connect(func():
		no.remove_from_group("perigo_do_mar")
		no.process_mode = Node.PROCESS_MODE_DISABLED)
	return no


func _ready() -> void:
	add_to_group("perigos_do_mar")
	rng.randomize()


func nivel(p: Vector3, reserva: float) -> float:
	var n := AguaDoMundo.nivel_em(p.x, p.z)
	return reserva if is_nan(n) else n


func ferir(fracao: float) -> void:
	if not is_instance_valid(barco) or barco.get("max_health") == null:
		return
	barco.take_damage(float(barco.max_health) * fracao / float(barco.FATOR_DE_DANO_NO_CASCO), global_position)


## De proa (ou de popa) a onda passa por baixo; de lado ela quebra no casco.
func bater_tsunami(b: Node3D, rumo: Vector3) -> void:
	var proa := -b.global_basis.z
	proa.y = 0.0
	var alinhado := absf(proa.normalized().dot(rumo)) > 0.82
	ferir(FRACAO_DO_TSUNAMI_DE_PROA if alinhado else FRACAO_DO_TSUNAMI)
	if not alinhado:
		b.global_position += rumo * 6.0
	_avisar("Cortou a onda!" if alinhado else "A onda pegou o casco de lado!")


func premiar() -> void:
	if progressao != null:
		progressao.ouro += PREMIO_DO_PIRATA
		progressao.mudou.emit()
	_avisar("Navio pirata afundado  ·  +%d moedas" % PREMIO_DO_PIRATA)


func _avisar(texto: String) -> void:
	if hud != null and hud.has_method("avisar"):
		hud.avisar(texto)


func surgir(tipo: String, b: Node3D) -> Node3D:
	barco = b
	var lado := Vector3.FORWARD.rotated(Vector3.UP, rng.randf() * TAU)
	match tipo:
		"pirata":
			var navio := NavioPirata.new()
			navio.perigos = self
			navio.montar(bib.instanciar("galeao_pirata") if bib != null else null)
			add_child(navio)
			navio.global_position = b.global_position + lado * 75.0
			navio.global_position.y = nivel(navio.global_position, b.global_position.y)
			perigo = navio
			_avisar("Navio pirata no horizonte! Afunde-o ou fuja.")
		"tsunami":
			var onda := Tsunami.new()
			onda.perigos = self
			onda.rumo = -lado
			onda.position = b.global_position + lado * 110.0
			add_child(onda)
			perigo = onda
			_avisar("TSUNAMI! Vire a proa para a onda.")
		"furacao":
			var clima := get_tree().get_first_node_in_group(VentoDoMar.GRUPO) as VentoDoMar
			if clima != null: clima.tempestade(45.0)
			var f := Furacao.new()
			f.perigos = self
			add_child(f)
			f.global_position = b.global_position + lado * 60.0
			f.deriva = -lado * 2.0
			perigo = f
			_avisar("Furacão! Saia do caminho dele.")
	return perigo


func _sortear() -> String:
	var total := 0.0
	for p in PESOS.values():
		total += p
	var r := rng.randf() * total
	for tipo in PESOS:
		r -= PESOS[tipo]
		if r <= 0.0:
			return tipo
	return "pirata"


func _physics_process(delta: float) -> void:
	if is_instance_valid(perigo):
		if is_instance_valid(barco) and barco.get("afundando") == true:
			perigo.queue_free()
		_folga = FOLGA
		return
	_folga = maxf(0.0, _folga - delta)
	_relogio -= delta
	if _relogio > 0.0:
		return
	_relogio = INTERVALO
	if mar == null or _folga > 0.0 or mar.encontros.fase != 0:
		return
	var b: Node3D = mar.encontros.barco_pilotado()
	if b != null and mar.encontros.mar_aberto(b.global_position) and rng.randf() < 1.0 - exp(-INTERVALO / MEDIA_ENTRE_PERIGOS):
		surgir(_sortear(), b)
