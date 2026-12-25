class_name FormaBraquiossauro
extends Node3D
## BRAQUIOSSAURO DE QUEEN (17/12/2026): os dois modelos animados do Codex (híbrida e completa) no lugar das caixas do mod. Filho do
## `FormaZoan`, que segue posição e rumo do jogador; aqui ficam só o modelo e os clipes (mesmos tempos dos golpes em
## `golpes/frutas/ryu_ryu_brachiosaurus.gd`). J cicla humano → híbrida → completa (`controlador.gd`).
## Os efeitos embutidos no GLB miram alvos de demonstração: ficam escondidos e valem os do jogo.

const FRUTA := "ryu_ryu_brachiosaurus"
const META_COMPLETA := "braquio_forma_completa"
const HIBRIDA := "res://assets/models/brachiosaurus/hibrida.glb"
const COMPLETA := "res://assets/models/brachiosaurus/completa.glb"
## Metros por unidade do arquivo: híbrida ≈ 3,3 m de altura; completa ≈ 4,5 m de altura e 8 m do focinho à cauda.
const ESCALA_HIBRIDA := 0.5
const ESCALA_COMPLETA := 0.75
const CLIPES := {"Z": "Z_Bomba_Braquio", "X": "X_Raio_de_Cafe_Negro", "C": "C_Lancador_Braquio", "V": "V_Queen_Cintilante"}
const REPOUSO := "I_Repouso"
const SONS := "res://assets/audio/braquio/%s.wav"
## Locomoção gerada no esqueleto (o Codex entregou só repouso e golpes): [clipe, duração do ciclo, passada em graus, pescoço, cauda].
const LOCOMOCAO := {"andar": [1.1, 24.0, 4.0, 7.0], "correr": [0.66, 40.0, 7.0, 11.0]}
var _base := ""                    # clipe de locomoção em uso
var _golpe_ate := 0.0
var _passo := 0.0
var _no_ar := false

## Transformação parcial (humano): só estas malhas do híbrido, com a base do pescoço presa ao pescoço do jogador.
const PARTE_CABECA := "cabeca"
const PARTE_LANCADORES := "lancadores"
const MALHAS := {PARTE_CABECA: ["Pescoço", "Cabeça e trança"], PARTE_LANCADORES: ["Lançadores"]}
const ESCALA_PARCIAL := 0.34
var parcial := false
var _ator_parcial: Node3D
var _esq: Skeleton3D
var completa := false
var _anim: AnimationPlayer
var _cabeca: BoneAttachment3D
var _escala := ESCALA_HIBRIDA


static func disponivel() -> bool:
	return ResourceLoader.exists(HIBRIDA) and ResourceLoader.exists(COMPLETA)


## O modelo vestido no `dono` (null = não está transformado nesta máquina).
static func de(dono: Node) -> FormaBraquiossauro:
	if not is_instance_valid(dono):
		return null
	var forma := dono.get_node_or_null("FormaZoan")
	return forma.get_node_or_null("Braquiossauro") as FormaBraquiossauro if forma != null else null


static func tocar(dono: Node, tecla: String) -> void:
	var f := de(dono)
	if f != null:
		f._tocar(CLIPES.get(tecla, REPOUSO))


## Ponta do focinho no mundo, para os efeitos saírem da cabeça do modelo; `reserva` quando em forma humana.
static func boca(dono: Node, rumo: Vector3, reserva: Vector3) -> Vector3:
	var f := de(dono)
	if f == null or f._cabeca == null:
		return reserva
	return f._cabeca.global_position + rumo * 0.9 * f._escala


func montar(forma_completa: bool, chao_local: float, partes: Array = [], ator: Node3D = null) -> void:
	name = "Braquiossauro"
	completa = forma_completa
	parcial = not partes.is_empty()
	_ator_parcial = ator
	_escala = ESCALA_PARCIAL if parcial else (ESCALA_COMPLETA if completa else ESCALA_HIBRIDA)
	var modelo := (load(COMPLETA if completa else HIBRIDA) as PackedScene).instantiate() as Node3D
	modelo.name = "Modelo"
	add_child(modelo)
	position.y = -chao_local
	rotation.y = -PI / 2.0              # o arquivo olha para +X; o espaço do `FormaZoan` tem a frente em +Z
	for malha in modelo.find_children("Efeito*", "MeshInstance3D", true, false):
		(malha as MeshInstance3D).visible = false
	if parcial:
		var mostrar: Array = []
		for parte: String in partes:
			mostrar.append_array(MALHAS.get(parte, []))
		for malha in modelo.find_children("*", "MeshInstance3D", true, false):
			(malha as MeshInstance3D).visible = str(malha.name) in mostrar
	var esqueletos := modelo.find_children("*", "Skeleton3D", true, false)
	_esq = esqueletos[0] as Skeleton3D if not esqueletos.is_empty() else null
	if not esqueletos.is_empty() and (esqueletos[0] as Skeleton3D).find_bone("Head") >= 0:
		_cabeca = BoneAttachment3D.new()
		_cabeca.bone_name = "Head"
		esqueletos[0].add_child(_cabeca)
	_anim = modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim != null and _anim.has_animation(REPOUSO):
		_anim.get_animation(REPOUSO).loop_mode = Animation.LOOP_LINEAR
		_anim.play(REPOUSO)
	if _anim != null and not esqueletos.is_empty() and not parcial:
		_criar_locomocao(esqueletos[0] as Skeleton3D)


## Anda, corre ou salta conforme o corpo do jogador; um golpe em curso tem prioridade.
func _process(delta: float) -> void:
	if parcial:
		_prender_no_pescoco()
		return
	var dono := get_parent().get_parent() as CharacterBody3D
	if _anim == null or dono == null:
		return
	_golpe_ate = maxf(0.0, _golpe_ate - delta)
	var v := Vector2(dono.velocity.x, dono.velocity.z).length()
	var ar := not dono.is_on_floor() and absf(dono.velocity.y) > 1.0
	if _no_ar and not ar:
		som(dono, "passo", 0.7, 4.0)
	_no_ar = ar
	if _golpe_ate > 0.0:
		return
	var quer := "salto" if ar else ("correr" if v > 7.0 else ("andar" if v > 0.6 else REPOUSO))
	var clipe := quer if quer == REPOUSO else "loco/" + quer
	if _anim.has_animation(clipe) and _anim.current_animation != clipe:
		_anim.play(clipe, 0.22)
	if quer in LOCOMOCAO:
		_passo -= delta
		if _passo <= 0.0:
			_passo = float(LOCOMOCAO[quer][0]) * 0.5
			som(dono, "passo", 1.0 if quer == "andar" else 1.15, -6.0)


## Parcial: a cada quadro a base do pescoço do modelo fica no pescoço humano (o pulo do clipe é o pulo do próprio jogador).
func _prender_no_pescoco() -> void:
	if _esq == null or not is_instance_valid(_ator_parcial):
		return
	var raiz := _ator_parcial.get("_char_model") as Node3D
	var humano := raiz.find_child("Neck", true, false) as Node3D if raiz != null else null
	var osso := _esq.find_bone("Pescoco.01")
	if humano == null or osso < 0:
		return
	global_position += humano.global_position - _esq.global_transform * _esq.get_bone_global_pose(osso).origin


## O modelo que este golpe usa: o da forma inteira (J) ou o parcial criado pelo próprio golpe.
static func do_golpe(forma: Node) -> FormaBraquiossauro:
	return forma.get_node_or_null("Braquiossauro") as FormaBraquiossauro if is_instance_valid(forma) else null


func tocar_clipe(tecla: String, velocidade := 1.0) -> void:
	_tocar(CLIPES.get(tecla, REPOUSO))
	if _anim != null:
		_anim.speed_scale = velocidade
		if velocidade != 1.0:
			_golpe_ate /= velocidade
			get_tree().create_timer(_golpe_ate).timeout.connect(func() -> void: _anim.speed_scale = 1.0)


func ponta_do_focinho(rumo: Vector3, reserva: Vector3) -> Vector3:
	return _cabeca.global_position + rumo * 0.9 * scale.x * _escala_do_pai() if _cabeca != null and is_inside_tree() else reserva


func _escala_do_pai() -> float:
	return (get_parent() as Node3D).global_basis.get_scale().x if get_parent() is Node3D else 1.0


## Ponto de um lançador das costas (lado −1 ou +1); `reserva` sem o osso.
func lancador(lado: float, reserva: Vector3) -> Vector3:
	var osso := _esq.find_bone("Lancador.L" if lado < 0.0 else "Lancador.R") if _esq != null else -1
	return _esq.global_transform * _esq.get_bone_global_pose(osso).origin if osso >= 0 else reserva


## Som solto no mundo, na posição do dono (todos os peers que rodam o golpe o tocam).
static func som(dono: Node, nome: String, tom := 1.0, volume := 0.0) -> void:
	var caminho := SONS % nome
	if not is_instance_valid(dono) or not dono.is_inside_tree() or not ResourceLoader.exists(caminho):
		return
	var p := AudioStreamPlayer3D.new()
	p.name = "SomBraquio_" + nome
	p.stream = load(caminho)
	p.pitch_scale = tom
	p.volume_db = volume
	p.unit_size = 14.0
	p.max_distance = 90.0
	dono.get_tree().current_scene.add_child(p)
	p.global_position = (dono as Node3D).global_position + Vector3.UP * 2.0
	p.finished.connect(p.queue_free)
	p.play()


## Clipes de locomoção sobre o repouso: cada giro é pensado no eixo LATERAL do modelo (+Z; a frente é +X) e levado para o espaço do osso.
func _criar_locomocao(esq: Skeleton3D) -> void:
	var raiz := _anim.get_node_or_null(_anim.root_node)
	if raiz == null or _anim.has_animation_library("loco"):
		return
	var caminho := str(raiz.get_path_to(esq))
	var lib := AnimationLibrary.new()
	for nome: String in ["andar", "correr", "salto"]:
		var cfg: Array = LOCOMOCAO.get(nome, [0.8, 0.0, 9.0, 12.0])
		var a := Animation.new()
		a.length = float(cfg[0])
		a.loop_mode = Animation.LOOP_LINEAR
		for i in esq.get_bone_count():
			var osso := esq.get_bone_name(i)
			var amp := 0.0
			var fase := 0.0
			var eixo := Vector3(0, 0, 1)
			var fixo := 0.0
			var perna := osso.begins_with("Coxa") or osso.begins_with("Braco") or osso.begins_with("Canela") or osso.begins_with("Antebraco")
			if perna:
				var alto := osso.begins_with("Coxa") or osso.begins_with("Braco")
				var esquerda := osso.ends_with(".L")
				var tras := osso.contains("Tras") or osso.begins_with("Coxa")
				fase = (0.0 if esquerda != tras else PI) + (0.0 if alto else PI * 0.5)
				amp = float(cfg[1]) * (1.0 if alto else 0.6)
				if nome == "salto":
					fixo = (-28.0 if tras else 24.0) * (1.0 if alto else -0.8)
			elif osso.begins_with("Pescoco"):
				fase = float(osso.get_slice(".", 1).to_int()) * 0.45
				amp = float(cfg[2]) * 0.35
			elif osso.begins_with("Cauda"):
				eixo = Vector3.UP
				fase = float(osso.get_slice(".", 1).to_int()) * 0.55
				amp = float(cfg[3]) * 0.5
			else:
				continue
			var pai := esq.get_bone_parent(i)
			var repouso_pai := esq.get_bone_global_rest(pai).basis.get_rotation_quaternion() if pai >= 0 else Quaternion.IDENTITY
			var repouso := esq.get_bone_global_rest(i).basis.get_rotation_quaternion()
			var trilha := a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(trilha, NodePath(caminho + ":" + osso))
			for k in 9:
				var t := a.length * k / 8.0
				var graus := fixo + amp * sin(TAU * k / 8.0 + fase)
				a.rotation_track_insert_key(trilha, t, repouso_pai.inverse() * Quaternion(eixo, deg_to_rad(graus)) * repouso)
		lib.add_animation(nome, a)
	_anim.add_animation_library("loco", lib)


## A forma do mod já escala o `FormaZoan` pela altura da fruta; aqui o tamanho é absoluto.
func ajustar_escala(escala_do_pai: float) -> void:
	scale = Vector3.ONE * (_escala / maxf(escala_do_pai, 0.01))


func _tocar(clipe: String) -> void:
	if _anim == null or not _anim.has_animation(clipe):
		return
	_golpe_ate = _anim.get_animation(clipe).length
	_anim.stop()
	_anim.play(clipe, 0.15)
	if clipe != REPOUSO:
		_anim.clear_queue()
		_anim.queue(REPOUSO)
