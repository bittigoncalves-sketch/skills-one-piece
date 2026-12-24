class_name OficialDaMarinha
extends Node
## GOLPES DA DOLL E DA TASHIGI (19/12/2026, entrega do Codex em `remaster/tashigi_e_doll`). Substitui o combate básico dos inimigos: o
## `CerebroMinePiece` continua escolhendo o alvo e andando; na hora de atacar chama `decidir`. Todo golpe tem o aviso vermelho antes, e o dano
## só pega quem ainda está no disco. Nos COMBOS DE SOCO a Doll se teleporta para as costas do jogador (pedido do dono). Os quadros de contato
## vêm do `clipes.json` de cada uma (Doll 30 fps, Tashigi 45 fps).

const Aviso := preload("res://src/historia/bosses/gorila_rei/aviso_vermelho.gd")
const SONS := "res://assets/audio/oficiais/%s/%s.wav"
const AVISO_MINIMO := 0.6
const ATRAS := 1.3                       # m nas costas do alvo
## tipo: "corpo" (soco/corte de perto), "onda" (projétil), "avanco" (só aproxima). `dano` = fração do piso, somada nos contatos.
const GOLPES := {
	"doll": [
		{"clipe": "soco_solo", "ar": "soco_ar", "tipo": "corpo", "contatos": [15], "ate": 2.8, "raio": 2.0, "dano": 1.0},
		{"clipe": "kick", "ar": "kick_air", "tipo": "corpo", "contatos": [12], "ate": 2.8, "raio": 2.0, "dano": 1.0},
		{"clipe": "sweep", "tipo": "corpo", "contatos": [14], "ate": 2.8, "raio": 2.4, "dano": 0.9},
		{"clipe": "uppercut", "tipo": "corpo", "contatos": [13], "ate": 2.6, "raio": 1.8, "dano": 1.2},
		{"clipe": "combo", "tipo": "corpo", "contatos": [9, 18, 30], "ate": 12.0, "raio": 2.2, "dano": 1.5, "teleporte": true, "recarga": 6.0},
		{"clipe": "metralhadora_solo", "ar": "metralhadora_ar", "tipo": "corpo", "contatos": [12, 15, 18, 21, 24, 27, 30, 33, 36, 39],
			"ate": 16.0, "raio": 2.4, "dano": 1.8, "teleporte": true, "recarga": 11.0},
	],
	"tashigi": [
		{"clipe": "corte_veloz_solo", "ar": "corte_veloz_ar", "tipo": "corpo", "contatos": [15], "ate": 4.5, "raio": 2.4, "dano": 1.0, "investe": 2.5},
		{"clipe": "corte_aereo_solo", "ar": "corte_aereo_ar", "tipo": "onda", "solta": 16, "contatos": [27], "de": 3.5, "ate": 14.0, "raio": 1.8, "dano": 0.8, "recarga": 3.0},
		{"clipe": "corte_lateral_solo", "ar": "corte_lateral_ar", "tipo": "onda", "solta": 16, "contatos": [27], "de": 3.5, "ate": 14.0, "raio": 2.2, "dano": 0.9, "recarga": 3.0},
		{"clipe": "dash", "tipo": "avanco", "contatos": [], "de": 5.0, "ate": 14.0, "investe": 3.25, "recarga": 4.0},
	],
}
const FPS := {"doll": 30.0, "tashigi": 45.0}
const PAUSA := Vector2(0.5, 1.1)

var corpo: PersonagemMinePiece
var id := ""
var _golpe: Dictionary = {}
var _alvo: Node3D = null
var _t := 0.0                            # s desde a decisão
var _atraso := 0.0                       # s até o clipe começar (o resto do aviso)
var _feitos := 0                         # contatos já resolvidos
var _clipe := ""
var _tocando := false
var _soltou := false
var _acumulado := 0.0                  # dano dos socos ainda não entregue
var _centro := Vector3.ZERO
var _aviso: Node = null
var _livre_em := 0                       # ms
var _recargas := {}                      # clipe → ms
var _rng := RandomNumberGenerator.new()
var _aviso_s := 1.0                      # s do aviso até o primeiro contato
var _pausado := false
var _velocidade_anim := 1.0
var _voo: Tween = null                   # o voo da onda


func _ready() -> void:
	corpo = get_parent() as PersonagemMinePiece
	_rng.randomize()


func ocupado() -> bool:
	return not _golpe.is_empty()


func cancelar() -> void:
	if not ocupado():
		return
	_apagar_aviso(false)
	_retomar()
	_golpe = {}
	if is_instance_valid(corpo):
		corpo.definir_flutuar(false)
		corpo.definir_movimento_de_skill(Vector3.ZERO, false, true)
		corpo._clipe_trava = 0.0
		corpo._clipe_atual = ""


## Chamado pelo cérebro (a cada meio segundo) com um alvo vivo.
func decidir(alvo: Node3D) -> void:
	if ocupado() or Time.get_ticks_msec() < _livre_em or not corpo.vivo():
		return
	var d := corpo.global_position.distance_to(alvo.global_position)
	var agora := Time.get_ticks_msec()
	var possiveis: Array = (GOLPES[id] as Array).filter(func(g: Dictionary) -> bool:
		return d >= float(g.get("de", 0.0)) and d <= float(g.ate) and agora >= int(_recargas.get(g.clipe, 0)))
	if possiveis.is_empty():
		return
	executar(possiveis[_rng.randi() % possiveis.size()], alvo)


func executar(golpe: Dictionary, alvo: Node3D) -> void:
	_golpe = golpe
	_alvo = alvo
	_t = 0.0
	_feitos = 0
	_tocando = false
	_soltou = false
	_acumulado = 0.0
	_recargas[golpe.clipe] = Time.get_ticks_msec() + int(float(golpe.get("recarga", 0.0)) * 1000.0)
	var alto := alvo.global_position.y - corpo.global_position.y > 1.0
	_clipe = str(golpe.ar) if golpe.has("ar") and (alto or _rng.randf() < 0.3) else str(golpe.clipe)
	if golpe.get("teleporte", false):
		_teleportar_para_as_costas()
	corpo.encarar(alvo.global_position)
	if (golpe.contatos as Array).is_empty():                   # avanço: sem dano, sem aviso
		_atraso = 0.0
		return
	var primeiro := float(golpe.contatos[0]) / float(FPS[id])
	var aviso := maxf(AVISO_MINIMO, primeiro)
	_atraso = aviso - primeiro
	_aviso_s = aviso
	_centro = alvo.global_position
	if golpe.tipo == "corpo" and not golpe.get("teleporte", false):
		var rumo := _plano(alvo.global_position - corpo.global_position)
		_centro = corpo.global_position + rumo * minf(1.2, corpo.global_position.distance_to(alvo.global_position))
		_centro.y = alvo.global_position.y
	_aviso = AvisosDeTecnica.aviso_de_disco(corpo.get_tree(), Vector3(_centro.x, _chao_de(_centro), _centro.z), float(golpe.raio), aviso)


func _physics_process(delta: float) -> void:
	if not ocupado():
		return
	if not is_instance_valid(corpo) or not corpo.vivo() or corpo.interrompido() or PresoNoCombo.preso(corpo) or corpo.esta_caido():
		cancelar()
		return
	# Chefe e mini-chefe PAUSAM, como no `ExecutorDeGolpesDeChefe`: o golpe anunciado não se anula com um clique (23/12/2026).
	if ReacaoDeGolpe.paralisado(corpo):
		if ReacaoDeGolpe.e_chefe(corpo):
			_pausar(delta)
		else:
			cancelar()
		return
	_retomar()
	_t += delta * Lentidao.fator(corpo)
	if is_instance_valid(_aviso):
		_aviso.call("preencher", clampf(_t / _aviso_s, 0.0, 1.0))
	var fps := float(FPS[id])
	var no_clipe := _t - _atraso
	corpo.andar(Vector3.ZERO)
	if is_instance_valid(_alvo) and _feitos == 0:
		corpo.encarar(_alvo.global_position)
	if not _tocando and no_clipe >= 0.0:
		_tocando = true
		var anim := corpo.player_de_animacao()
		corpo.tocar_clipe(_clipe, anim.get_animation(_clipe).length)
		_som(_clipe)
		if _clipe.ends_with("_ar") or _clipe == "kick_air":
			corpo.pular(8.0)
	if _tocando:
		if (_clipe.ends_with("_ar") or _clipe == "kick_air") and no_clipe > 0.22:
			corpo.definir_flutuar(true)          # no alto até o fim do golpe
		if _golpe.has("investe") and no_clipe * fps < 15.0:
			var frente := -corpo.global_basis.z
			var v := float(_golpe.investe) / (15.0 / fps)
			if not is_instance_valid(_alvo) or corpo.global_position.distance_to(_alvo.global_position) > 1.4:
				corpo.definir_movimento_de_skill(frente * v, false)
		if _golpe.tipo == "onda" and not _soltou and no_clipe >= float(_golpe.solta) / fps:
			_soltou = true
			_lancar_onda(float(int(_golpe.contatos[0]) - int(_golpe.solta)) / fps)
		var contatos: Array = _golpe.contatos
		while _feitos < contatos.size() and no_clipe >= float(contatos[_feitos]) / fps:
			_feitos += 1
			_acertar()
		var fim: float = corpo.player_de_animacao().get_animation(_clipe).length
		if no_clipe >= fim:
			var recuo := _rng.randf_range(PAUSA.x, PAUSA.y)
			cancelar()
			_livre_em = Time.get_ticks_msec() + int(recuo * 1000.0)


func _pausar(delta: float) -> void:
	if _tocando:
		corpo._clipe_trava += delta          # o clipe parado não pode perder a vez para o andar
	if _pausado:
		return
	_pausado = true
	var anim := corpo.player_de_animacao()
	if anim != null:
		_velocidade_anim = anim.speed_scale
		anim.speed_scale = 0.0
	if _voo != null and _voo.is_valid():
		_voo.pause()
	EspelhoDeEntidades.difundir_pausa(corpo, _aviso, true)


func _retomar() -> void:
	if not _pausado or not is_instance_valid(corpo):
		return
	_pausado = false
	var anim := corpo.player_de_animacao()
	if anim != null:
		anim.speed_scale = _velocidade_anim
	if _voo != null and _voo.is_valid():
		_voo.play()
	EspelhoDeEntidades.difundir_pausa(corpo, _aviso, false)


## Um contato: soma o dano de quem ainda está no disco (o último de uma sequência vale o dobro). Entrega no PRIMEIRO e no ÚLTIMO contato: o
## jogador ignora golpes com menos de meio segundo entre si, e a rajada tem um a cada décimo.
func _acertar() -> void:
	var n: int = (_golpe.contatos as Array).size()
	var parte := (2.0 if _feitos == n and n > 1 else 1.0) / float(n + 1 if n > 1 else 1)
	var ultimo := _feitos == n
	if ultimo:
		_apagar_aviso(true)
	if is_instance_valid(_alvo) and Aviso.dentro_disco(_alvo.global_position, _centro, float(_golpe.raio)) \
			and absf(_alvo.global_position.y - _centro.y) <= 2.5:
		var base := maxf(float(corpo.ficha.get("dano_corpo", 1.0)) * float(corpo.ficha.get("escala_do_golpe", 1.0)), corpo.cerebro.piso_de_dano())
		_acumulado += base * float(_golpe.dano) * parte
	if _acumulado <= 0.0 or not (_feitos == 1 or ultimo) or not is_instance_valid(_alvo):
		return
	if _alvo.is_in_group("player"):
		# direto, sem o `hurt` do Minecraft; o `take_damage` já aplica a escala da vida
		_alvo.set_meta("autor_do_dano", corpo.get_instance_id())
		_alvo.call("take_damage", _acumulado, corpo.global_position, Vector3.ZERO, 0.15)
		_alvo.remove_meta("autor_do_dano")
	else:
		corpo.cerebro.alvo = _alvo
		corpo.cerebro._melee_acertar(_acumulado)
	_acumulado = 0.0


## Aparece atrás do alvo (atrás = contra o rumo da câmera dele). Sem espaço nas costas, tenta os lados; sem nenhum, ataca de onde está.
func _teleportar_para_as_costas() -> void:
	var yaw: float = float(_alvo.get("_yaw")) if _alvo.get("_yaw") != null else _alvo.global_rotation.y
	var costas := Vector3(sin(yaw), 0.0, cos(yaw))
	var espaco := corpo.get_world_3d().direct_space_state
	for giro: float in [0.0, 0.9, -0.9, PI * 0.5, -PI * 0.5]:
		var onde := _alvo.global_position + costas.rotated(Vector3.UP, giro) * ATRAS
		var parede := PhysicsRayQueryParameters3D.create(_alvo.global_position + Vector3.UP * 0.6, onde + Vector3.UP * 0.6, 1,
			[corpo.get_rid(), (_alvo as CollisionObject3D).get_rid()])
		if not espaco.intersect_ray(parede).is_empty():
			continue
		var chao := PhysicsRayQueryParameters3D.create(onde + Vector3.UP * 1.5, onde + Vector3.DOWN * 6.0, 1,
			[corpo.get_rid(), (_alvo as CollisionObject3D).get_rid()])
		var h := espaco.intersect_ray(chao)
		if h.is_empty():
			continue
		var de := corpo.global_position
		corpo.global_position = h.position + Vector3.UP * 0.05
		corpo.velocity = Vector3.ZERO
		corpo.rotation.y = atan2(costas.x, costas.z)
		SoruEfeito.tocar(corpo, [], de + Vector3.UP * 0.9, corpo.global_position + Vector3.UP * 0.9)
		return


## O crescente sai da ponta da espada e chega ao disco no quadro do contato. O convidado do co-op desenha a mesma onda.
func _lancar_onda(duracao: float) -> void:
	var de := corpo.global_position + Vector3.UP * 1.2 - corpo.global_basis.z * 1.2
	var ate := _centro + Vector3.UP * 0.2
	var graus := 8.0 if "lateral" in _clipe else (-40.0 if _clipe.ends_with("_ar") else 40.0)
	_voo = desenhar_onda(corpo.get_tree().current_scene, de, ate, graus, duracao).get_meta("tween")
	EspelhoDeEntidades.difundir_onda(corpo, de, ate, graus, duracao)


## Só a imagem; a meta "tween" é o voo (quem pausa o golpe pausa o voo).
static func desenhar_onda(cena: Node, de: Vector3, ate: Vector3, graus: float, duracao: float) -> MeshInstance3D:
	var onda := MeshInstance3D.new()
	onda.name = "OndaDaTashigi"
	onda.mesh = _crescente()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	onda.material_override = mat
	onda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cena.add_child(onda, true)
	onda.global_position = de
	if de.distance_to(ate) > 0.1:
		onda.look_at(ate, Vector3.UP)
	onda.rotate_object_local(Vector3.FORWARD, deg_to_rad(graus))
	var t := onda.create_tween().set_parallel()
	onda.set_meta("tween", t)
	t.tween_property(onda, "global_position", ate, duracao)
	t.tween_property(onda, "scale", Vector3.ONE * 1.6, duracao)
	t.chain().tween_callback(onda.queue_free)
	return onda


## Meia-lua no plano local XY/Z: branca no meio, azul nas bordas, as pontas puxadas para trás.
static func _crescente() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 17:
		var a := lerpf(-1.25, 1.25, i / 16.0)
		var grossura := 0.42 * cos(a / 1.25 * PI * 0.5) + 0.02
		var borda := Vector3(sin(a) * 1.3, 0.0, (1.0 - cos(a)) * 1.1)
		st.set_color(Color(0.95, 0.98, 1.0, 0.95))
		st.add_vertex(borda)
		st.set_color(Color(0.25, 0.55, 1.0, 0.35))
		st.add_vertex(borda + Vector3(0.0, 0.0, grossura))
	return st.commit()


func _som(clipe: String) -> void:
	var caminho := SONS % [id, clipe]
	if not ResourceLoader.exists(caminho):
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = load(caminho)
	p.unit_size = 10.0
	corpo.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func _apagar_aviso(acertou: bool) -> void:
	if is_instance_valid(_aviso):
		if acertou:
			_aviso.call("estourar")
		AvisosDeTecnica.apagar_depois(_aviso, 0.25 if acertou else 0.0)
	_aviso = null


func _chao_de(p: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.5, p + Vector3.DOWN * 8.0, 1, [corpo.get_rid()])
	var h := corpo.get_world_3d().direct_space_state.intersect_ray(q)
	return p.y if h.is_empty() else (h.position as Vector3).y + 0.05


static func _plano(v: Vector3) -> Vector3:
	v.y = 0.0
	return v.normalized() if v.length_squared() > 0.0001 else Vector3.FORWARD
