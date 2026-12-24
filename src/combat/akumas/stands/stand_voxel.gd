extends Node3D
## CORPO DE UM STAND em peças (THE WORLD, HIEROPHANT GREEN; 23/12/2026). O GLB (`art_src/stands/gerar_stands.py`) só traz as juntas; o movimento é daqui:
## uma pose = ângulos por junta, e o corpo vai de uma para a outra com pressa própria. Só desenho, em todos os peers. Origem nos pés, frente em -Z.

const PASTA := "res://assets/models/stands/%s.glb"
const JUNTAS := ["quadril", "tronco", "cabeca", "ombro_d", "cotovelo_d", "ombro_e", "cotovelo_e", "coxa_d", "joelho_d", "coxa_e", "joelho_e"]
## Graus (x, y, z) por junta; +x leva o braço e a coxa para a FRENTE, o joelho dobra com -x. O que falta na pose fica em zero.
const POSES := {
	"guarda": {"tronco": [4, 0, 0], "cabeca": [-4, 0, 0], "ombro_d": [28, 0, 14], "cotovelo_d": [78, 0, 0], "ombro_e": [36, 0, -14], "cotovelo_e": [86, 0, 0],
		"coxa_d": [14, 0, 5], "joelho_d": [-34, 0, 0], "coxa_e": [-8, 0, -5], "joelho_e": [-26, 0, 0]},
	"bracos_cruzados": {"tronco": [-4, 0, 0], "cabeca": [2, 0, 0], "ombro_d": [52, 34, 0], "cotovelo_d": [104, 40, 0], "ombro_e": [58, -34, 0], "cotovelo_e": [104, -40, 0],
		"coxa_d": [6, 0, 6], "joelho_d": [-14, 0, 0], "coxa_e": [-4, 0, -6], "joelho_e": [-10, 0, 0]},
	"arma_d": {"quadril": [0, -24, 0], "tronco": [6, -34, 0], "cabeca": [0, 48, 0], "ombro_d": [-42, 0, 20], "cotovelo_d": [112, 0, 0], "ombro_e": [74, 0, -8], "cotovelo_e": [46, 0, 0],
		"coxa_d": [-24, 0, 6], "joelho_d": [-30, 0, 0], "coxa_e": [32, 0, -6], "joelho_e": [-44, 0, 0]},
	"soco_d": {"quadril": [0, 26, 0], "tronco": [14, 38, 0], "cabeca": [-8, -56, 0], "ombro_d": [96, -8, 0], "cotovelo_d": [4, 0, 0], "ombro_e": [-26, 0, -18], "cotovelo_e": [104, 0, 0],
		"coxa_d": [34, 0, 4], "joelho_d": [-40, 0, 0], "coxa_e": [-32, 0, -4], "joelho_e": [-14, 0, 0]},
	"soco_e": {"quadril": [0, -26, 0], "tronco": [14, -38, 0], "cabeca": [-8, 56, 0], "ombro_e": [96, 8, 0], "cotovelo_e": [4, 0, 0], "ombro_d": [-26, 0, 18], "cotovelo_d": [104, 0, 0],
		"coxa_e": [34, 0, -4], "joelho_e": [-40, 0, 0], "coxa_d": [-32, 0, 4], "joelho_d": [-14, 0, 0]},
	"rajada": {"tronco": [16, 0, 0], "cabeca": [-14, 0, 0], "ombro_d": [82, -6, 8], "cotovelo_d": [34, 0, 0], "ombro_e": [82, 6, -8], "cotovelo_e": [34, 0, 0],
		"coxa_d": [26, 0, 8], "joelho_d": [-44, 0, 0], "coxa_e": [-24, 0, -8], "joelho_e": [-22, 0, 0]},
	"braco_erguido": {"tronco": [-12, -10, 0], "cabeca": [18, 0, 0], "ombro_d": [172, 0, 10], "cotovelo_d": [10, 0, 0], "ombro_e": [-14, 0, -30], "cotovelo_e": [46, 0, 0],
		"coxa_d": [12, 0, 6], "joelho_d": [-36, 0, 0], "coxa_e": [-10, 0, -8], "joelho_e": [-16, 0, 0]},
	"abre": {"tronco": [-16, 0, 0], "cabeca": [10, 0, 0], "ombro_d": [30, 0, 78], "cotovelo_d": [30, 0, 0], "ombro_e": [30, 0, -78], "cotovelo_e": [30, 0, 0],
		"coxa_d": [8, 0, 14], "joelho_d": [-30, 0, 0], "coxa_e": [-6, 0, -14], "joelho_e": [-24, 0, 0]},
	"maos_juntas": {"tronco": [-6, 0, 0], "cabeca": [-2, 0, 0], "ombro_d": [58, 26, 0], "cotovelo_d": [66, 28, 0], "ombro_e": [58, -26, 0], "cotovelo_e": [66, -28, 0],
		"coxa_d": [18, 0, 6], "joelho_d": [-48, 0, 0], "coxa_e": [-6, 0, -6], "joelho_e": [-30, 0, 0]},
	"splash": {"tronco": [12, 0, 0], "cabeca": [-10, 0, 0], "ombro_d": [92, 12, 4], "cotovelo_d": [6, 0, 0], "ombro_e": [92, -12, -4], "cotovelo_e": [6, 0, 0],
		"coxa_d": [30, 0, 6], "joelho_d": [-42, 0, 0], "coxa_e": [-28, 0, -6], "joelho_e": [-18, 0, 0]},
	"laco": {"quadril": [0, 14, 0], "tronco": [8, 22, 0], "cabeca": [-6, -34, 0], "ombro_d": [98, 0, 0], "cotovelo_d": [2, 0, 0], "ombro_e": [40, 0, -34], "cotovelo_e": [70, 0, 0],
		"coxa_d": [22, 0, 4], "joelho_d": [-36, 0, 0], "coxa_e": [-22, 0, -4], "joelho_e": [-18, 0, 0]},
	"estocada_arma": {"quadril": [0, -30, 0], "tronco": [2, -30, 0], "cabeca": [0, 52, 0], "ombro_d": [24, 0, 18], "cotovelo_d": [92, 0, 0], "ombro_e": [40, 0, -40], "cotovelo_e": [60, 0, 0],
		"coxa_d": [16, 0, 5], "joelho_d": [-42, 0, 0], "coxa_e": [-12, 0, -8], "joelho_e": [-40, 0, 0]},
	"estocada": {"quadril": [0, 34, 0], "tronco": [16, 30, 0], "cabeca": [-10, -58, 0], "ombro_d": [92, 0, 0], "cotovelo_d": [2, 0, 0], "ombro_e": [-34, 0, -46], "cotovelo_e": [38, 0, 0],
		"coxa_d": [62, 0, 3], "joelho_d": [-58, 0, 0], "coxa_e": [-44, 0, -4], "joelho_e": [-8, 0, 0]},
	"inala": {"tronco": [-22, 0, 0], "cabeca": [26, 0, 0], "ombro_d": [-24, 0, 34], "cotovelo_d": [70, 0, 0], "ombro_e": [-24, 0, -34], "cotovelo_e": [70, 0, 0],
		"coxa_d": [20, 0, 10], "joelho_d": [-40, 0, 0], "coxa_e": [-18, 0, -10], "joelho_e": [-24, 0, 0]},
	"esmaga": {"tronco": [40, 0, 0], "cabeca": [-20, 0, 0], "ombro_d": [70, 0, 6], "cotovelo_d": [12, 0, 0], "ombro_e": [70, 0, -6], "cotovelo_e": [12, 0, 0],
		"coxa_d": [70, 0, 8], "joelho_d": [-90, 0, 0], "coxa_e": [44, 0, -8], "joelho_e": [-80, 0, 0]},
}
const OBJETOS := ["emperor", "sex_pistols", "aerosmith", "white_album"]          # Stands sem corpo humano
const PUNHOS := 8                # cópias do antebraço na metralhadora de socos
static var _materiais := {}

var id := ""
var juntas := {}
var _quer := {}
var _pressa := 12.0
var _fila: Array = []            # [segundos, pose, pressa]
var _t := 0.0
var _punhos: Array[Node3D] = []
var _rajada := 0.0               # m de alcance; 0 = parada
var _vira := 0.0
var _queixo: Node3D               # só o CREAM tem
var _abre := 0.0


static func criar(pai: Node, id_: String) -> Node3D:
	var s: Node3D = load("res://src/combat/akumas/stands/%s.gd" % ("stand_objeto" if id_ in OBJETOS else "stand_voxel")).new()
	s.id = id_
	s.name = "Stand"
	pai.add_child(s)
	s.top_level = true
	return s


func _ready() -> void:
	var caminho := PASTA % id
	if ResourceLoader.exists(caminho):          # arte fora do git: sem o GLB a técnica fere, só não desenha
		var corpo := (load(caminho) as PackedScene).instantiate()
		add_child(corpo)
		pintar(corpo)
		for j: String in JUNTAS:
			juntas[j] = corpo.find_child(j, true, false)
		_queixo = corpo.find_child("mandibula", true, false)
	posar("guarda", 100.0)
	for i in PUNHOS:
		var molde: Node3D = juntas.get("cotovelo_d" if i % 2 == 0 else "cotovelo_e")
		if molde == null:
			break
		var punho := molde.duplicate() as Node3D
		punho.visible = false
		add_child(punho)
		_punhos.append(punho)


## Um material por brilho: a cor mora no vértice e o alfa dela diz o quanto a peça acende.
static func pintar(raiz: Node) -> void:
	if not _materiais.has("stand"):
		var m := ShaderMaterial.new()
		m.shader = load("res://src/combat/akumas/stands/stand.gdshader")
		_materiais["stand"] = m
	for mi: MeshInstance3D in raiz.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = _materiais["stand"]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func posar(nome: String, pressa := 12.0) -> void:
	_fila.clear()
	_ir(nome, pressa)


func _ir(nome: String, pressa: float) -> void:
	var p: Dictionary = POSES[nome]
	_pressa = pressa
	for j: String in JUNTAS:
		var g: Array = p.get(j, [0, 0, 0])
		_quer[j] = Quaternion.from_euler(Vector3(deg_to_rad(g[0]), deg_to_rad(g[1]), deg_to_rad(g[2])))


## Encadeia: [[pose, segundos até a próxima, pressa], ...]
func sequencia(passos: Array) -> void:
	_fila.clear()
	var quando := _t
	for p: Array in passos:
		_fila.append([quando, p[0], p[2]])
		quando += float(p[1])


## Metralhadora de socos: o corpo sacode na pose e as cópias dos antebraços cruzam a frente até `alcance` m.
func rajada(alcance: float) -> void:
	_rajada = alcance
	if alcance > 0.0:
		posar("rajada", 24.0)
	for p in _punhos:
		p.visible = alcance > 0.0


## 0 = fechada, 1 = escancarada.
func mandibula(quanto: float) -> void:
	_abre = quanto


func mao(direita := true) -> Vector3:
	var c: Node3D = juntas.get("cotovelo_d" if direita else "cotovelo_e")
	return c.global_transform * Vector3(0, -0.42, 0) if c != null else global_position + Vector3.UP * 1.4 - global_basis.z * 0.6


func colocar(pes: Vector3, frente: Vector3) -> void:
	var f := Vector3(frente.x, 0.0, frente.z)
	if f.length_squared() < 0.0001:
		f = Vector3.FORWARD
	global_transform = Transform3D(Basis.looking_at(f.normalized(), Vector3.UP), pes)


func _process(dt: float) -> void:
	_t += dt
	while not _fila.is_empty() and _t >= float(_fila[0][0]):
		var p: Array = _fila.pop_front()
		_ir(p[1], p[2])
	var k := 1.0 - exp(-_pressa * dt)
	for j: String in juntas:
		var no: Node3D = juntas[j]
		if no != null and _quer.has(j):
			no.quaternion = no.quaternion.slerp(_quer[j], k)
	if _queixo != null:
		_queixo.rotation.x = lerpf(_queixo.rotation.x, -_abre * 0.95, 1.0 - exp(-26.0 * dt))
	var tronco: Node3D = juntas.get("tronco")
	if tronco == null:
		return
	if _rajada <= 0.0:          # respira: peito e ombros nunca param de todo
		tronco.rotate_x(sin(_t * 2.1) * 0.0025)
		return
	_vira += dt * 38.0
	tronco.rotation.y = sin(_vira) * 0.42
	for i in _punhos.size():
		var fase := fposmod(_t * 7.5 + float(i) / PUNHOS, 1.0)
		var volta := int(_t * 7.5 + float(i) / PUNHOS)
		var ang := float(hash(volta * 31 + i)) * 0.001
		var fora := Vector2.from_angle(ang) * (0.18 + 0.42 * fposmod(ang * 7.3, 1.0))
		var z := -0.35 - _rajada * sin(minf(fase * 1.6, 1.0) * PI * 0.5)
		var p := _punhos[i]
		# O antebraço pende em -Y: deitado para a frente, esticado na ida (borrão de velocidade).
		p.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(1.05, 1.0 + 0.9 * (1.0 - fase), 1.05)), Vector3(fora.x, 1.35 + fora.y, z))
		p.visible = fase < 0.72
