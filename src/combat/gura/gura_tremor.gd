class_name GuraTremor
extends Node
## Tremor só na câmera do jogador atingido. O servidor avisa o peer dono.
var resta := 0.0
var duracao := 0.5
var amplitude := 0.0
var camera: Camera3D
var base_h := 0.0
var base_v := 0.0

static func aplicar(alvo: Node, forca: float, segundos: float) -> void:
	if not alvo is Player or not alvo._is_authority or not is_instance_valid(alvo._cam):
		return
	var efeito := alvo.get_node_or_null("GuraTremor") as GuraTremor
	if efeito == null:
		efeito = GuraTremor.new()
		efeito.name = "GuraTremor"
		efeito.camera = alvo._cam
		efeito.base_h = alvo._cam.h_offset
		efeito.base_v = alvo._cam.v_offset
		alvo.add_child(efeito)
	efeito.amplitude = maxf(efeito.amplitude, forca)
	efeito.duracao = segundos
	efeito.resta = maxf(efeito.resta, segundos)

## Treme a câmera do jogador LOCAL se ele estiver a até `raio` do `ponto` (some com a distância). Roda em todos os peers:
## quem lança, quem está perto do terremoto e quem apanha sentem; o servidor dedicado (sem câmera) ignora.
static func perto(arvore: SceneTree, ponto: Vector3, raio: float, forca: float, segundos: float) -> void:
	if arvore == null or DisplayServer.get_name() == "headless":
		return
	for jogador in arvore.get_nodes_in_group("player"):
		if jogador is Player and jogador._is_authority:
			var d: float = jogador.global_position.distance_to(ponto)
			if d <= raio:
				aplicar(jogador, forca * (1.0 - 0.6 * d / raio), segundos)

func _process(dt: float) -> void:
	if not is_instance_valid(camera):
		queue_free()
		return
	resta -= dt
	if resta <= 0.0:
		queue_free()
		return
	var forca := amplitude * clampf(resta / duracao, 0.0, 1.0)
	camera.h_offset = base_h + randf_range(-forca, forca)
	camera.v_offset = base_v + randf_range(-forca, forca)

func _exit_tree() -> void:
	if is_instance_valid(camera):
		camera.h_offset = base_h
		camera.v_offset = base_v
