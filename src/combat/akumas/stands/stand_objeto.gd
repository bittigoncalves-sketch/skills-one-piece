extends Node3D
## Stand que NÃO é um corpo humano (24/12/2026): EMPEROR (revólver na mão), SEX PISTOLS (revólver e seis ajudantes) e AEROSMITH (avião).
## Mesma interface de `stand_voxel.gd`, para o guardião e as técnicas não saberem a diferença; quem manda no lugar é `posto()`.

const PASTA := "res://assets/models/stands/%s.glb"
const Pintor := preload("res://src/combat/akumas/stands/stand_voxel.gd")
const NUMEROS := [1, 2, 3, 5, 6, 7]          # não existe o nº 4: dá azar
const VESTE := "white_album"          # armadura: cada peça segue a junta do corpo do jogador (`corpo_historia.gd`)
const ARMA := {"emperor": 1.35, "sex_pistols": 1.0}

var id := ""
var juntas := {}
var bichos: Array[Node3D] = []
var _modelo: Node3D
var _t := 0.0
var _coice := 0.0
var _giro := 0.0
var _pecas := {}              # nome da junta do jogador -> peça da armadura
var _corpo_do_dono: WeakRef
var _em_missao := {}          # índice do ajudante -> [onde, até quando]


func _ready() -> void:
	_modelo = _peca("emperor" if ARMA.has(id) else id)
	_modelo.scale = Vector3.ONE * float(ARMA.get(id, 1.0))
	if id == VESTE:
		for mi: Node3D in _modelo.find_children("*", "Node3D", true, false):
			var nome := String(mi.name)
			if nome.ends_with("_d") or nome.ends_with("_e"):          # `_d`/`_e` do molde = `_R`/`_L` do corpo
				nome = nome.left(-1) + ("R" if nome.ends_with("d") else "L")
			if nome in ["Chest", "SpineMid", "Torso", "Head", "elmo"] or nome.get_slice("_", 0) in ["UpperArm", "ForeArm", "Thigh", "Shin", "Foot"]:
				mi.top_level = true
				_pecas[nome] = mi
		if _pecas.has("elmo"):
			juntas["elmo"] = _pecas.elmo
		fechar(false)
	for j in ["tambor", "cao", "helice", "bomba"]:
		var n := _modelo.find_child(j, true, false)
		if n != null:
			juntas[j] = n
	if id == "sex_pistols":
		for i in NUMEROS.size():
			var b := _peca("sex_pistol")
			b.top_level = true
			var l := Label3D.new()
			l.text = str(NUMEROS[i])
			l.font_size = 40
			l.pixel_size = 0.0022
			l.outline_size = 10
			l.modulate = Color("5a2d91")
			l.outline_modulate = Color("ffe792")
			l.position = Vector3(0, 0.315, -0.085)
			l.rotation.y = PI
			b.add_child(l)
			bichos.append(b)


func _peca(nome: String) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	if ResourceLoader.exists(PASTA % nome):          # arte fora do git: sem o GLB a técnica fere, só não desenha
		var m := (load(PASTA % nome) as PackedScene).instantiate()
		n.add_child(m)
		Pintor.pintar(m)
	return n


# ------------------------------------------------------------------ interface comum dos Stands
func posar(_nome: String, _pressa := 12.0) -> void:
	pass


func sequencia(_passos: Array) -> void:
	pass


func rajada(_alcance: float) -> void:
	pass


## Boca do cano, ou das metralhadoras do avião.
func mao(_direita := true) -> Vector3:
	if ARMA.has(id):
		return global_transform * (Vector3(0, 0.135, -0.56) * float(ARMA[id]))
	return global_transform * Vector3(0, -0.05, -0.75)


func colocar(pos: Vector3, frente: Vector3) -> void:
	var f := frente.normalized() if frente.length_squared() > 0.0001 else Vector3.FORWARD
	global_transform = Transform3D(Basis.looking_at(f, Vector3.UP if absf(f.y) < 0.98 else Vector3.RIGHT), pos)


## Onde fica em descanso: [posição, frente]. `base` olha para onde o dono olha.
func posto(pes: Vector3, base: Basis, tempo: float) -> Array:
	if ARMA.has(id):
		return [pes + base * Vector3(0.44, 1.02, -0.38), base * Vector3(0, -0.35, -1.0)]          # mão direita, cano para baixo
	if id == VESTE:
		return [pes, -base.z]
	var a := tempo * 1.1
	return [pes + Vector3(cos(a) * 1.7, 2.35 + sin(tempo * 1.7) * 0.12, sin(a) * 1.7), Vector3(-sin(a), 0.0, cos(a))]


## Armadura: o guardião diz a cada quadro qual é o corpo do dono.
func vestir(modelo: Node3D) -> void:
	if id != VESTE or modelo == null:
		return
	if _corpo_do_dono == null or _corpo_do_dono.get_ref() != modelo:
		_corpo_do_dono = weakref(modelo)
		for nome: String in _pecas:
			(_pecas[nome] as Node3D).set_meta("junta", modelo.find_child("Head" if nome == "elmo" else nome, true, false))
	for nome: String in _pecas:
		var peca: Node3D = _pecas[nome]
		var junta: Variant = peca.get_meta("junta", null)
		var serve: bool = is_instance_valid(junta) and visible and (junta as Node3D).is_visible_in_tree()
		peca.visible = serve and (nome != "elmo" or _fechada)
		if serve:
			peca.global_transform = (junta as Node3D).global_transform


var _fechada := false


func fechar(sim: bool) -> void:
	_fechada = sim


func mandibula(_quanto: float) -> void:
	pass


# ------------------------------------------------------------------ gestos
func tiro() -> void:
	_coice = 1.0
	_giro += TAU / 6.0


## O ajudante `i` corre até `onde` e chuta a bala; volta sozinho.
func mandar(i: int, onde: Vector3, seg := 0.35) -> void:
	if i < bichos.size():
		_em_missao[i] = [onde, _t + seg]


func _process(dt: float) -> void:
	_t += dt
	if id == VESTE:
		return
	_coice = move_toward(_coice, 0.0, dt * 7.0)
	if ARMA.has(id):
		_modelo.rotation.x = _coice * 0.55
		_modelo.position.z = _coice * 0.10
		if juntas.has("tambor"):
			(juntas.tambor as Node3D).rotation.z = lerp_angle((juntas.tambor as Node3D).rotation.z, _giro, 1.0 - exp(-25.0 * dt))
		if juntas.has("cao"):
			(juntas.cao as Node3D).rotation.x = _coice * 0.9
	else:
		if juntas.has("helice"):
			(juntas.helice as Node3D).rotate_z(dt * 38.0)
		_modelo.position.z = _coice * 0.06
	for i in bichos.size():
		var b := bichos[i]
		b.visible = is_visible_in_tree()
		var chutando: bool = _em_missao.has(i) and _t < float(_em_missao[i][1])
		var a := _t * 1.5 + TAU * i / bichos.size()
		var centro := global_position - global_basis.x * 0.4
		var alvo: Vector3 = _em_missao[i][0] if chutando else centro + Vector3(cos(a) * 0.95, 0.15 + sin(_t * 3.0 + i * 1.7) * 0.22, sin(a) * 0.95)
		var antes := b.global_position
		b.global_position = alvo if antes.distance_to(alvo) > 30.0 else antes.lerp(alvo, 1.0 - exp((-30.0 if chutando else -9.0) * dt))
		var olha := Vector3(alvo.x - antes.x, 0.0, alvo.z - antes.z) if chutando else -global_basis.z
		olha.y = 0.0
		if olha.length_squared() > 0.001:
			b.global_basis = Basis.looking_at(olha.normalized(), Vector3.UP)
		var perna := b.find_child("perna", true, false) as Node3D
		if perna != null:
			perna.rotation.x = 1.7 if chutando else sin(_t * 6.0 + i) * 0.25
