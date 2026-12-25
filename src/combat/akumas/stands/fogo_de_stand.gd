extends Node3D
## Labareda do pacote Vefects Free Fire (24/12/2026, pedido do dono: usar o fogo baixado). Os arquivos moram em `terceiros/`, FORA do git (licença: só dentro
## do jogo); sem eles entra a chama do nosso shader. Da cena original ficaram só as chamas: luz, som em laço e distorção de calor pesavam com muitas juntas.

const PASTA := "res://assets/textures/terceiros/vefects_fogo/%s.tscn"
const APAGA := 0.7          # s para as últimas partículas sumirem depois de parar de emitir

var _emissores: Array[GPUParticles3D] = []
var _nossa: ShaderMaterial


## `tipo`: pequena | media | grande | chao. `dura` <= 0: fica até o pai sair.
static func acender(pai: Node, onde: Vector3, tipo: String, escala := 1.0, dura := 0.0) -> Node3D:
	var f: Node3D = load("res://src/combat/akumas/stands/fogo_de_stand.gd").new()
	pai.add_child(f)
	f.top_level = pai is Node3D and dura > 0.0
	if f.top_level:
		f.global_position = onde
	else:
		f.position = onde
	f.scale = Vector3.ONE * escala
	f.montar(tipo)
	if dura > 0.0:
		var tw := f.create_tween()
		tw.tween_interval(dura)
		tw.tween_callback(f.apagar)
		tw.tween_interval(APAGA)
		tw.tween_callback(f.queue_free)
	return f


func montar(tipo: String) -> void:
	if ResourceLoader.exists(PASTA % tipo):
		var cena := (load(PASTA % tipo) as PackedScene).instantiate()
		add_child(cena)
		for p: GPUParticles3D in cena.find_children("*", "GPUParticles3D", true, false):
			p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_emissores.append(p)
		return
	var alto: float = {"pequena": 0.9, "media": 1.7, "grande": 2.8, "chao": 0.7}[tipo]
	var mi: MeshInstance3D = load("res://src/combat/akumas/golpes/frutas/magicians_red.gd").labareda(alto * 0.35, alto, randf() * 9.0)
	_nossa = mi.material_override
	add_child(mi)


func apagar() -> void:
	for p in _emissores:
		p.emitting = false
	if _nossa != null:
		_nossa.set_shader_parameter("forca", 0.0)
