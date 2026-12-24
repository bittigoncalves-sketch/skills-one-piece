extends CharacterBody3D
## PERSONAGEM SELVAGEM (17/12/2026): os personagens do remaster soltos no mapa, capturáveis com a bola. Cada um tem o comportamento escrito em `DADOS`;
## o corpo e os clipes são os do arquivo `pi_<id>_ref.glb`. Zerar a vida não mata: ele foge e volta depois (só a captura o tira do mapa).
signal fugiu(id: String)

## `quando_perto`: o que faz ao ver o jogador sem ter sido atacado. `ao_apanhar`: o que faz depois. `golpes`: [clipe, fração do dano, alcance].
const DADOS := {
	"zoro": {"nome": "Zoro", "vida": 420.0, "dano": 14.0, "vel": 5.0, "alcance": 2.8, "pausa": 0.7,
		"quando_perto": "desafia", "ao_apanhar": "duelo",
		"golpes": [["sword_to_right", 1.0, 2.8], ["sword_to_left", 1.0, 2.8], ["sword_overhead", 1.6, 2.8]],
		"texto": "Espadachim: chama para o duelo quando você chega perto e não recua."},
	"nami": {"nome": "Nami", "vida": 180.0, "dano": 7.0, "vel": 6.5, "alcance": 2.2, "pausa": 1.6,
		"quando_perto": "mantem_distancia", "ao_apanhar": "bate_e_foge",
		"golpes": [["sword_rotate", 1.0, 2.4]],
		"texto": "Navegadora: arisca, mantém distância; dá um golpe de bastão e foge."},
	"helmeppo": {"nome": "Helmeppo", "vida": 200.0, "dano": 9.0, "vel": 4.6, "alcance": 14.0, "pausa": 1.8,
		"quando_perto": "ignora", "ao_apanhar": "atira_de_longe",
		"golpes": [["right_arm_front", 1.0, 16.0]],
		"texto": "Atirador covarde: atira de longe e corre quando você encosta."},
	"dadan": {"nome": "Curly Dadan", "vida": 520.0, "dano": 16.0, "vel": 3.6, "alcance": 2.4, "pausa": 1.4,
		"quando_perto": "ignora", "ao_apanhar": "parte_pra_cima",
		"golpes": [["punch_overhead", 1.4, 2.4], ["headbutt_1", 1.0, 2.2]],
		"texto": "Chefona da serra: paciente, mas quando apanha parte para cima com tudo."},
	"rika": {"nome": "Rika", "vida": 90.0, "dano": 0.0, "vel": 5.5, "alcance": 0.0, "pausa": 9.0,
		"quando_perto": "passeia", "ao_apanhar": "foge", "golpes": [],
		"texto": "Cozinheira: não luta; chegue perto e jogue a bola."},
	"robin": {"nome": "Nico Robin", "vida": 340.0, "dano": 12.0, "vel": 4.8, "alcance": 9.0, "pausa": 1.6,
		"quando_perto": "mantem_distancia", "ao_apanhar": "duelo",
		"golpes": [["right_arm_front", 1.0, 9.0], ["punch_overhead", 1.3, 2.4]],
		"texto": "Arqueóloga: observa de longe e, atacada, luta sem recuar."},
}
const VER := 14.0
const DESISTE := 34.0

var id := "zoro"
var ficha := {}
var health := 100.0
var max_health := 100.0
var modelo_visual_id := ""
var casa := Vector3.ZERO
var jogador_de: Callable
var provocado := false
var _anim: AnimationPlayer
var _corpo: Node3D
var _pausa := 0.0
var _golpe_em := 0.0
var _golpe: Array = []
var _passeio := Vector3.ZERO
var _relogio := 0.0


func montar(qual: String) -> bool:
	id = qual
	var d: Dictionary = DADOS[qual]
	modelo_visual_id = "pi_%s_ref" % qual
	_corpo = VariantesDeHumanoide.objeto_de_cena(modelo_visual_id, true)
	if _corpo == null:
		return false
	add_child(_corpo)
	VidaDoNpc.instalar(self, _corpo, _corpo)
	_anim = _corpo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	max_health = float(d.vida)
	health = max_health
	ficha = {"id": "selvagem_" + qual, "nome": d.nome, "xp": 40}
	set_meta("personagem_selvagem", qual)
	add_to_group("alvo_de_golpe")
	add_to_group("moradores")          # alvo da bola sem ser "inimigo": os companheiros só entram depois de provocado
	collision_layer = 0
	collision_mask = 1
	var forma := CapsuleShape3D.new()
	forma.height = 1.8
	forma.radius = 0.35
	var col := CollisionShape3D.new()
	col.shape = forma
	col.position.y = 0.9
	add_child(col)
	HurtboxDeCombate.instalar(self, Vector3(0.7, 1.8, 0.7))
	HurtboxDeCombate.redimensionar(self, Vector3(0.7, 1.8, 0.7), 0.9)
	var nome := Label3D.new()
	nome.name = "Nome"
	nome.text = "%s (selvagem)" % d.nome
	nome.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nome.font_size = 40
	nome.outline_size = 10
	nome.pixel_size = 0.0045
	nome.position.y = 2.4
	nome.modulate = Color(1.0, 0.85, 0.35)
	add_child(nome)
	return true


func nome_de_exibicao() -> String:
	return str(DADOS[id].nome)


func take_damage(amount: float, _de := Vector3.ZERO, knockback := Vector3.ZERO, _stun := 0.0) -> void:
	if health <= 0.0 or amount <= 0.0 or has_meta("em_captura"):
		return
	health = maxf(0.0, health - amount)
	if not ReacaoDeGolpe.paralisado(self):      # o passo que vinha dando morre no golpe; o empurrão dos golpes seguintes soma
		velocity.x = 0.0
		velocity.z = 0.0
	velocity += knockback * 0.4
	ReacaoDeGolpe.ao_ferir(self, _corpo, _de, knockback, _stun, health > 0.0)
	_provocar()
	if health <= 0.0 and not has_meta("capturado"):
		fugiu.emit(id)
		ReacaoDeGolpe.limpar(self)
		VidaDoNpc.queda(self, _corpo, _de)
		queue_free()


func _provocar() -> void:
	if not provocado:
		provocado = true
		add_to_group("enemy")


## Paralisado enquanto recebe o dano: o golpe armado não sai.
func ao_paralisar(_segundos: float) -> void:
	_golpe_em = 0.0


func _physics_process(delta: float) -> void:
	if health <= 0.0 or has_meta("em_captura"):
		return
	if PresoNoCombo.preso(self):                # preso por técnica: perde o golpe armado e só a gravidade age
		_golpe_em = 0.0
		velocity = Vector3(0.0, velocity.y - 24.0 * delta if not is_on_floor() else maxf(velocity.y, 0.0), 0.0)
		move_and_slide()
		tocar_ciclo(0.0)
		return
	if ReacaoDeGolpe.paralisado(self):          # não decide nem anda; o empurrão continua e perde força
		velocity.x = move_toward(velocity.x, 0.0, 14.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 14.0 * delta)
		velocity.y = velocity.y - 24.0 * delta if not is_on_floor() else maxf(velocity.y, 0.0)
		move_and_slide()
		return
	var d: Dictionary = DADOS[id]
	var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	var para := j.global_position - global_position if j != null else Vector3(999, 0, 999)
	para.y = 0.0
	var dist := para.length()
	_pausa = maxf(0.0, _pausa - delta)
	if _golpe_em > 0.0:
		_golpe_em -= delta
		if _golpe_em <= 0.0 and j != null and dist <= float(_golpe[2]) + 0.5:
			CombatResolver.aplicar(j, float(d.dano) * float(_golpe[1]), 0, 0.0, global_position, para.normalized() * 3.0, 0.2, 0.0, false, null, self)
	var rumo := Vector3.ZERO          # para onde andar
	var olhar := para
	if provocado and dist > DESISTE:
		provocado = false
		remove_from_group("enemy")
		health = max_health
	if not provocado:
		match str(d.quando_perto):
			"desafia":
				if dist < VER:
					if dist > 5.0: rumo = para.normalized()
					if dist < 6.0: _provocar()        # o duelo começa (sem golpe: não pisca nem trava)
			"mantem_distancia":
				if dist < 6.0: rumo = -para.normalized()
			_:
				_relogio -= delta
				if _relogio <= 0.0:
					_relogio = randf_range(3.0, 7.0)
					_passeio = casa + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
				var ate := _passeio - global_position
				ate.y = 0.0
				if ate.length() > 1.0:
					rumo = ate.normalized() * 0.45
					olhar = ate
	else:
		var alcance := float(d.alcance)
		match str(d.ao_apanhar):
			"foge":
				rumo = -para.normalized()
				olhar = rumo
			"bate_e_foge":
				if _pausa > 0.4 and _golpe_em <= 0.0:
					rumo = -para.normalized()
					olhar = rumo
				elif dist > alcance * 0.8:
					rumo = para.normalized()
			"atira_de_longe":
				if dist < 6.0:
					rumo = -para.normalized()
				elif dist > alcance:
					rumo = para.normalized()
			_:
				if dist > alcance * 0.8:
					rumo = para.normalized()
		var golpes: Array = d.golpes
		if not golpes.is_empty() and j != null and _pausa <= 0.0 and _golpe_em <= 0.0 and dist <= float((golpes[0] as Array)[2]):
			_golpe = golpes[randi() % golpes.size()]
			_golpe_em = 0.45
			_pausa = float(d.pausa) + 0.45
			_tocar(str(_golpe[0]), false)
	var v := rumo * float(d.vel)
	velocity.x = move_toward(velocity.x, v.x, 22.0 * delta)
	velocity.z = move_toward(velocity.z, v.z, 22.0 * delta)
	velocity.y = velocity.y - 24.0 * delta if not is_on_floor() else maxf(velocity.y, 0.0)
	move_and_slide()
	if olhar.length_squared() > 0.01:
		_corpo.rotation.y = lerp_angle(_corpo.rotation.y, atan2(-olhar.x, -olhar.z) - global_rotation.y, minf(1.0, delta * 9.0))
	if _golpe_em <= 0.0:
		tocar_ciclo(Vector2(velocity.x, velocity.z).length())


## Parado, andando ou correndo; não corta um golpe em curso. O convidado do co-op chama com a velocidade que vê (`fantoches_do_coop.gd`).
func tocar_ciclo(passo: float) -> void:
	if _anim == null or not _anim.is_playing() or _anim.current_animation in ["idle", "walk", "sprint"]:
		_tocar("sprint" if passo > 4.8 else ("walk" if passo > 0.4 else "idle"), true)


## O clipe de golpe que o anfitrião mandou (mesma assinatura do `PersonagemMinePiece`).
func tocar_clipe(clipe: String, _duracao: float) -> void:
	_tocar(clipe, false)


## O importador do Godot tira o "_loop" do nome dos clipes.
func _tocar(clipe: String, repetir: bool) -> void:
	if _anim == null or not _anim.has_animation(clipe) or (repetir and _anim.current_animation == clipe):
		return
	_anim.get_animation(clipe).loop_mode = Animation.LOOP_LINEAR if repetir else Animation.LOOP_NONE
	_anim.play(clipe, 0.15)
	if not repetir:
		EspelhoDeEntidades.difundir_clipe(self, clipe, _anim.get_animation(clipe).length)
