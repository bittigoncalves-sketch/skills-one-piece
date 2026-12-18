extends Node3D
## Corpo próprio de um personagem pronto transformado (GLB feito no Blender): segue o jogador, aparece na forma Zoan e
## toca a locomoção e o Rankyaku. Só VISUAL: dano, alcance e energia continuam os da fruta.
## GATILHO: replicar para convidados quando os prontos entrarem no co-op.
const RANKYAKU := 23
const CORRENDO := 6.0                # m/s: acima disto é corrida (o passo do jogador é 4,2)
const EM_LOOP := ["Idle", "Walk", "Run", "Fall"]

var caminho_do_modelo := ""          # a subclasse preenche em `_init`
var fruta_do_pronto := ""
var ator: Player
var _modelo: Node3D
var _anim: AnimationPlayer
var _golpe := ""                     # "" = livre; senão o golpe manda no corpo enquanto dura
var _no_rankyaku := false
var _no_ar := false
var _pouso := 0.0


func _ready() -> void:
	ator = get_parent() as Player
	top_level = true
	ator.set_meta(FormaZoan.META_MODELO_PROPRIO, true)
	_modelo = (load(caminho_do_modelo) as PackedScene).instantiate()
	add_child(_modelo)
	_anim = _modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	for nome: String in EM_LOOP:
		if _anim.has_animation(nome):
			_anim.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	_modelo.visible = false
	_anim.play("Idle")


func fruta_do_ator() -> ControladorFrutaDoMod:
	return ControladorFrutaMinePiece.de(ator) as ControladorFrutaDoMod


func transformado() -> bool:
	var fruta := fruta_do_ator()
	return fruta != null and fruta.fruta_id == fruta_do_pronto and fruta.forma_atual() > 0


func _process(delta: float) -> void:
	if not is_instance_valid(ator) or not ator._is_authority:
		return
	var raiz := ator.get("_char_model") as Node3D
	if raiz == null:
		return
	var forma := transformado()
	var camera: Variant = ator.get("_camera")
	_modelo.visible = forma and not (camera != null and camera.em_primeira_pessoa())
	# O modelo olha para +Z; o corpo do jogo olha para −Z.
	var giro := raiz.global_basis.orthonormalized() * Basis(Vector3.UP, PI)
	global_transform = Transform3D(giro, raiz.global_position)
	_golpes(fruta_do_ator())
	if forma:
		_locomocao(delta)


func _golpes(fruta: ControladorFrutaDoMod) -> void:
	var chute := fruta != null and fruta.fruta_id == fruta_do_pronto and fruta.ativo and fruta.selecao == RANKYAKU
	if chute and not _no_rankyaku:
		tocar_golpe("rankyaku", "Rankyaku")
	_no_rankyaku = chute
	if _golpe != "" and _golpe != "pronto" and not _anim.is_playing():
		_golpe = ""


func tocar_golpe(golpe: String, clipe: String) -> void:
	_golpe = golpe
	_anim.speed_scale = 1.0
	_anim.play(clipe, 0.1)


func _locomocao(delta: float) -> void:
	var no_chao := ator.is_on_floor()
	if no_chao and _no_ar:
		_pouso = 0.25
	_no_ar = not no_chao
	_pouso = maxf(0.0, _pouso - delta)
	if _golpe != "":
		return
	var corrida := Vector2(ator.velocity.x, ator.velocity.z).length()
	var clipe := "Idle"
	var ritmo := 1.0
	if not no_chao:
		clipe = "Jump" if ator.velocity.y > 0.5 else "Fall"
	elif corrida > CORRENDO:
		clipe = "Run"
		ritmo = clampf(corrida / 9.0, 0.8, 1.6)
	elif corrida > 0.4:
		clipe = "Walk"
		ritmo = clampf(corrida / 3.0, 0.7, 1.6)
	elif _pouso > 0.0:
		clipe = "Land"
	_anim.speed_scale = ritmo
	if _anim.assigned_animation != clipe or (clipe in EM_LOOP and not _anim.is_playing()):
		_anim.play(clipe, 0.12)
