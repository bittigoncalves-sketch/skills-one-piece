class_name VidaDoNpc
extends Node
## CAMADA DE VIDA DOS NPCs (22/12/2026, "melhoria das animações de todos os npcs"): respiração e troca de peso com fase por
## instância, inclinação ao arrancar/parar/virar, antecipação e follow-through no golpe e queda no lugar do sumiço seco.
## Só VISUAL: não lê nem muda velocidade, hitbox, dano ou tempo de golpe. Detalhes em docs/ANIMACAO_NPCS.md.
##
## Mexe num ÚNICO nó, o PIVÔ: a raiz do .glb DENTRO do nó do modelo. O nó do modelo é do `ReacaoDeGolpe` (tranco) e os ossos
## são do `AnimationPlayer`, então ninguém disputa o mesmo transform. A pose é sempre `deslocamento × repouso`, girando em
## torno dos PÉS (origem do pai do pivô): deslocamento zero = repouso exato.

## Distâncias da câmera (m): perto anima todo quadro; no meio, 1 a cada PASSO_LONGE; além, repouso.
const PERTO := 18.0
const LONGE := 40.0
const PASSO_LONGE := 3
const MUITOS := 24                    # a cada tantos PERTO da câmera, um quadro a mais entre os passos (até 3)

const RESPIRO_S := 3.4                # período da respiração
const RESPIRO := 0.016                # fração da altura
const PESO_PARADO := 1.2              # graus: troca de peso de uma perna à outra
const OLHAR_PARADO := 3.0             # graus
const INCLINA_POR_VEL := 1.3          # graus por m/s
const INCLINA_POR_ACEL := 0.55        # graus por m/s² (arrancar joga à frente, parar joga atrás)
const INCLINA_MAX := 10.0
const CURVA_POR_GIRO := 1.6           # graus por rad/s
const GOLPE_GRAUS := 7.0
const GOLPE_AVANCO := 0.12            # m
const DOR_GRAUS := 9.0
const DOR_S := 0.35
const CLIPES_DE_GOLPE: Array[String] = ["punch", "kick", "attack", "ataque", "headbutt", "slash", "iai", "onigiri", "sword_overhead", "sword_to", "bite"]

const QUEDA_S := 0.6                  # até bater no chão
const QUIQUE_S := 0.22
const AFUNDA_S := 0.5
const QUEDA_GRAUS := 86.0
const MAX_QUEDAS := 24
const GRUPO_DE_QUEDA := "quedas_de_npc"

## false = tudo em repouso (medições de custo e comparação visual).
static var ligado := true

var dono: Node3D = null
var frente: Node3D = null             # o −Z deste nó é a frente do personagem
var movel: Node3D = null              # quem se desloca (mede-se no espaço do pai: o convés não conta como passo)
var pivo: Node3D = null
var anim: AnimationPlayer = null
## Amplitude geral (bicho grande balança menos).
var intensidade := 1.0
## Encolhe ao perder vida: só para quem não tem clipe de dano nem o tranco do `ReacaoDeGolpe`.
var dor_propria := false
var _vida_antes := 0.0
var _dor_t := -1.0

var _base := Transform3D.IDENTITY
var _t := 0.0
var _pos_antes := Vector3.INF
var _vel := Vector3.ZERO
var _yaw_antes := 0.0
var _rumo := Vector3.FORWARD
var _inclina := 0.0
var _inclina_v := 0.0
var _torcao := 0.0
var _torcao_v := 0.0
var _andando := 0.0
var _golpe_t := -1.0
var _golpe_dur := 0.5
var _clipe_antes := ""
var _sujo := false
var _fase_clipe := false
var _acumulado := 0.0
var _morte_t := -1.0
var _morte_prazo := 0.0
var _morte_tomba := false
var _morte_eixo := Vector3.RIGHT


## Liga a camada no `modelo` de `quem`. null = o modelo não tem um nó livre para animar.
static func instalar(quem: Node3D, modelo: Node3D, a_frente: Node3D = null, quem_anda: Node3D = null) -> VidaDoNpc:
	if quem == null or modelo == null:
		return null
	Articulacoes.instalar(quem, modelo)          # juntas (joelho/cotovelo): não depende de haver pivô livre
	var p := pivo_de(modelo)
	if p == null:
		return null
	var v := VidaDoNpc.new()
	v.name = "VidaDoNpc"
	v.dono = quem
	v.frente = a_frente if a_frente != null else quem
	v.movel = quem_anda if quem_anda != null else quem
	v.pivo = p
	v._base = p.transform
	var achados := modelo.find_children("*", "AnimationPlayer", true, false)
	v.anim = achados[0] as AnimationPlayer if not achados.is_empty() else null
	v._t = randf() * 100.0
	quem.add_child(v)
	return v


## A raiz do .glb: o irmão do `AnimationPlayer` que nenhum clipe anima. Sem player, o primeiro filho 3D.
static func pivo_de(modelo: Node3D) -> Node3D:
	var achados := modelo.find_children("*", "AnimationPlayer", true, false)
	var ap: AnimationPlayer = achados[0] if not achados.is_empty() else null
	var raiz: Node = modelo if ap == null else ap.get_parent()
	for filho in raiz.get_children():
		if filho is Node3D and not filho is Skeleton3D and (ap == null or not _animado(ap, raiz, filho)):
			return filho
	return null


static func _animado(ap: AnimationPlayer, raiz: Node, no: Node) -> bool:
	var base: Node = ap.get_node_or_null(ap.root_node)
	if base == null:
		base = raiz
	for nome in ap.get_animation_list():
		var a := ap.get_animation(nome)
		for i in a.get_track_count():
			var caminho := a.track_get_path(i)
			if caminho.get_subname_count() == 0 and base.get_node_or_null(NodePath(String(caminho.get_concatenated_names()))) == no:
				return true
	return false


## Golpe: recua (antecipação), lança o peso à frente e volta passando do ponto. `dur` em s.
func golpe(dur := 0.5) -> void:
	_golpe_dur = clampf(dur, 0.35, 0.7)
	_golpe_t = 0.0


## Morte com o corpo ainda em cena: sem clipe de morte, tomba; nos dois casos afunda no chão ao fim de `prazo` s.
func morrer(tem_clipe: bool, prazo: float, de := Vector3.ZERO) -> void:
	_morte_t = 0.0
	_morte_prazo = prazo
	_morte_tomba = not tem_clipe
	_golpe_t = -1.0
	_morte_eixo = _local(_eixo_de_queda(dono, de))
	set_process(true)


func reviver() -> void:
	_morte_t = -1.0
	_golpe_t = -1.0
	_dor_t = -1.0
	_vida_antes = 0.0
	_inclina = 0.0
	_inclina_v = 0.0
	_torcao = 0.0
	_torcao_v = 0.0
	_vel = Vector3.ZERO
	_pos_antes = Vector3.INF
	repousar()
	set_process(true)


func repousar() -> void:
	if _sujo and is_instance_valid(pivo):
		pivo.transform = _base
	_sujo = false


## Desvio atual do repouso (rad): testes e depuração.
func desvio() -> float:
	return pivo.transform.basis.get_rotation_quaternion().angle_to(_base.basis.get_rotation_quaternion()) if is_instance_valid(pivo) else 0.0


static var _seguinte := 0
static var _quadro := -1
static var _perto := 0
static var _perto_antes := 0
var _vez := 0


func _enter_tree() -> void:
	_seguinte += 1
	_vez = _seguinte


## De quantos em quantos quadros um personagem PERTO se move: 1 até MUITOS, 2 até o dobro, 3 além. Conta quem esteve perto no quadro anterior.
static func cada_quantos() -> int:
	var q := Engine.get_process_frames()
	if q != _quadro:
		_quadro = q
		_perto_antes = _perto
		_perto = 0
	_perto += 1
	return clampi(1 + _perto_antes / MUITOS, 1, PASSO_LONGE)


func _process(delta: float) -> void:
	if not is_instance_valid(pivo) or not is_instance_valid(dono):
		set_process(false)
		return
	if not ligado:
		repousar()
		return
	if _morte_t >= 0.0:
		_passo_da_morte(delta)
		return
	_acumulado += delta
	var cam := pivo.get_viewport().get_camera_3d()
	if cam != null:
		var d2 := cam.global_position.distance_squared_to(dono.global_position)
		if d2 > LONGE * LONGE:
			repousar()
			_pos_antes = Vector3.INF
			_acumulado = 0.0
			return
		var cada := PASSO_LONGE if d2 > PERTO * PERTO else cada_quantos()
		if cada > 1 and (Engine.get_process_frames() + _vez) % cada != 0:
			return
	var passo := minf(_acumulado, 0.1)
	_acumulado = 0.0
	avancar(passo)


## Um passo da camada (separado do `_process` para os testes e a medição de custo).
func avancar(delta: float) -> void:
	if delta <= 0.0:
		return
	# Preso, petrificado, invisível, morto ou com a pose tomada por uma habilidade: repouso, já.
	var animador: Variant = dono.get("animador")
	# Chefe com kit próprio deixa `exclusivo` sempre ligado (Gorila-rei): quem diz se há golpe em curso é o `combate.ativo()`.
	var combate: Variant = dono.get("combate")
	var tomado: bool = combate.ativo() if combate is Node and combate.has_method("ativo") else animador is AnimadorDeAnimal and animador.exclusivo
	if PresoNoCombo.preso(dono) or Time.get_ticks_msec() < int(dono.get_meta("pedra_ate", 0)) or not dono.is_visible_in_tree() \
			or (dono.has_method("vivo") and not dono.call("vivo")) or tomado:
		repousar()
		_pos_antes = Vector3.INF
		return
	var dt := delta * Lentidao.fator(dono) * TempoLocal.fator_de(dono)
	if dt <= 0.0:
		return
	_t += dt
	if not _fase_clipe:
		_fase_clipe = true
		dessincronizar_clipe(anim)
	_medir(dt)
	_ler_clipe()
	var pai := pivo.get_parent() as Node3D
	var inv := pai.global_transform.basis.inverse() if pai != null else Basis.IDENTITY
	var parado := 0.0 if ReacaoDeGolpe.paralisado(dono) else 1.0

	# no ar (pulo, voo) não há peso de passada
	var no_chao := 0.0 if movel is CharacterBody3D and movel.is_inside_tree() and not (movel as CharacterBody3D).is_on_floor() \
		and absf((movel as CharacterBody3D).velocity.y) > 1.0 else 1.0
	var plano := Vector2(_vel.x, _vel.z)
	var rapidez := plano.length()
	var alvo_andando := clampf(rapidez / 1.0, 0.0, 1.0)
	var acel := (alvo_andando - _andando) / maxf(dt, 0.001)
	_andando = move_toward(_andando, alvo_andando, dt * 4.0)
	if rapidez > 0.3:
		_rumo = Vector3(plano.x, 0, plano.y) / rapidez
	# Molas pouco amortecidas: o corpo atrasa na saída, passa do ponto na parada e assenta.
	var quer := clampf(rapidez * INCLINA_POR_VEL + acel * INCLINA_POR_ACEL * 0.6, -INCLINA_MAX, INCLINA_MAX) * parado * no_chao * intensidade
	_inclina_v += ((quer - _inclina) * 90.0 - _inclina_v * 9.0) * minf(dt, 0.05)
	_inclina = clampf(_inclina + _inclina_v * minf(dt, 0.05), -INCLINA_MAX, INCLINA_MAX)
	var yaw := frente.global_rotation.y
	var giro := clampf(wrapf(yaw - _yaw_antes, -PI, PI) / dt, -8.0, 8.0) if _pos_antes != Vector3.INF else 0.0
	_yaw_antes = yaw
	_torcao_v += ((-giro * CURVA_POR_GIRO * parado * no_chao * intensidade - _torcao) * 70.0 - _torcao_v * 8.0) * minf(dt, 0.05)
	_torcao = clampf(_torcao + _torcao_v * minf(dt, 0.05), -INCLINA_MAX, INCLINA_MAX)

	var quieto := (1.0 - _andando) * parado * intensidade
	var sopro := sin(_t * TAU / RESPIRO_S) * RESPIRO * quieto
	var escala := Vector3(1.0 - sopro * 0.4, 1.0 + sopro, 1.0 - sopro * 0.4)

	var rumo_local := _no_pai(inv, _rumo)
	var q := Quaternion(_no_pai(inv, Vector3.UP), deg_to_rad(OLHAR_PARADO * sin(_t * 0.31) * quieto + _torcao * 0.6 * parado))
	# inclina para onde anda
	q = q * Quaternion(_no_pai(inv, Vector3.UP.cross(_rumo).normalized()), deg_to_rad(_inclina))
	# pende para dentro da curva
	q = q * Quaternion(rumo_local, deg_to_rad(_torcao * _andando))
	var diante := -frente.global_transform.basis.z
	diante.y = 0.0
	diante = diante.normalized() if diante.length_squared() > 0.01 else Vector3.FORWARD
	q = q * Quaternion(_no_pai(inv, diante), deg_to_rad(PESO_PARADO * sin(_t * 0.55) * quieto))
	var pos := Vector3.ZERO
	if _golpe_t >= 0.0:
		_golpe_t += dt
		var f := _golpe_t / _golpe_dur
		if f >= 1.0:
			_golpe_t = -1.0
		else:
			var k := curva_do_golpe(f) * parado
			q = q * Quaternion(_no_pai(inv, Vector3.UP.cross(diante).normalized()), deg_to_rad(GOLPE_GRAUS * k * intensidade))
			pos = inv * (diante * GOLPE_AVANCO * k * intensidade)
	if dor_propria:
		var vida: Variant = dono.get("health")
		if vida is float:
			if vida < _vida_antes:
				_dor_t = 0.0
			_vida_antes = vida
	if _dor_t >= 0.0:
		_dor_t += dt
		if _dor_t >= DOR_S:
			_dor_t = -1.0
		else:
			# tranco para trás, achatando
			var d := sin(_dor_t / DOR_S * PI) * intensidade
			q = q * Quaternion(_no_pai(inv, Vector3.UP.cross(-diante).normalized()), deg_to_rad(DOR_GRAUS * d))
			escala *= Vector3(1.0 + 0.05 * d, 1.0 - 0.07 * d, 1.0 + 0.05 * d)
	_aplicar(q, escala, pos)


## −0,6 no recuo (antecipação), 1 no contato, rebote para trás e zero no fim.
static func curva_do_golpe(f: float) -> float:
	if f < 0.25:
		return -0.6 * sin(f / 0.25 * PI * 0.5)
	if f < 0.45:
		return lerpf(-0.6, 1.0, smoothstep(0.0, 1.0, (f - 0.25) / 0.2))
	var g := (f - 0.45) / 0.55
	return (1.0 - g) * cos(g * PI * 1.3)


## Fase de um clipe em laço sorteada: dois do mesmo modelo não mexem em uníssono.
static func dessincronizar_clipe(ap: AnimationPlayer) -> void:
	if ap == null or not ap.is_playing() or ap.current_animation.is_empty():
		return
	var a := ap.get_animation(ap.current_animation)
	if a.loop_mode != Animation.LOOP_NONE:
		ap.seek(randf() * a.length, false)


func _medir(dt: float) -> void:
	var p := movel.position
	if _pos_antes == Vector3.INF or p.distance_to(_pos_antes) > 3.0:      # primeiro passo ou teleporte
		_pos_antes = p
		_yaw_antes = frente.global_rotation.y
		return
	var v := (p - _pos_antes) / dt
	var pai := movel.get_parent() as Node3D
	if pai != null and pai.is_inside_tree():
		v = pai.global_transform.basis * v
	v.y = 0.0
	_vel = _vel.lerp(v.limit_length(12.0), clampf(dt * 12.0, 0.0, 1.0))
	_pos_antes = p


func _ler_clipe() -> void:
	if anim == null:
		return
	var nome := String(anim.current_animation)
	if nome == _clipe_antes:
		return
	_clipe_antes = nome
	for termo in CLIPES_DE_GOLPE:
		if termo in nome:
			golpe(anim.get_animation(nome).length)
			return


static func _no_pai(inv: Basis, dir: Vector3) -> Vector3:
	var v := inv * dir
	return v.normalized() if v.length_squared() > 1e-8 else Vector3.RIGHT


## Direção do mundo no espaço do pai do pivô (normalizada).
func _local(dir: Vector3) -> Vector3:
	var pai := pivo.get_parent() as Node3D
	var v := pai.global_transform.basis.inverse() * dir if pai != null else dir
	return v.normalized() if v.length_squared() > 1e-8 else Vector3.RIGHT


## Deslocamento em metros do mundo → unidades do pai do pivô.
func _para_o_pai(v: Vector3) -> Vector3:
	var pai := pivo.get_parent() as Node3D
	return pai.global_transform.basis.inverse() * v if pai != null else v


func _aplicar(q: Quaternion, escala: Vector3, pos: Vector3) -> void:
	pivo.transform = Transform3D(Basis(q.normalized()) * Basis.from_scale(escala), pos) * _base
	_sujo = true


func _passo_da_morte(delta: float) -> void:
	_morte_t += delta
	var angulo := queda_em(_morte_t) if _morte_tomba else 0.0
	var fundo := clampf((_morte_t - (_morte_prazo - AFUNDA_S)) / AFUNDA_S, 0.0, 1.0)
	var pos := _para_o_pai(Vector3.UP * (0.15 * angulo / deg_to_rad(QUEDA_GRAUS) - 0.7 * fundo * fundo))
	_aplicar(Quaternion(_morte_eixo, angulo), Vector3.ONE, pos)
	if _morte_t >= _morte_prazo:
		set_process(false)
		_morte_t = -1.0      # quem morreu some em seguida (`_sumir`); o repouso volta em `reviver`


## Ângulo da queda no instante `t`: acelera como peso, bate e quica.
static func queda_em(t: float) -> float:
	var alvo := deg_to_rad(QUEDA_GRAUS)
	if t < QUEDA_S:
		return alvo * pow(t / QUEDA_S, 2.2)
	if t < QUEDA_S + QUIQUE_S:
		return alvo - deg_to_rad(8.0) * sin((t - QUEDA_S) / QUIQUE_S * PI)
	return alvo


## Eixo (mundo) para tombar PARA LONGE de quem bateu; sem rumo, de costas.
static func _eixo_de_queda(quem: Node3D, de: Vector3) -> Vector3:
	var rumo := Vector3.ZERO
	if de != Vector3.ZERO:
		rumo = quem.global_position - de
		rumo.y = 0.0
	if rumo.length() < 0.05:
		rumo = quem.global_transform.basis.z
		rumo.y = 0.0
	if rumo.length() < 0.05:
		rumo = Vector3.BACK
	return Vector3.UP.cross(rumo.normalized()).normalized()


## Para quem SOME na morte (`queue_free`/`visible = false`): deixa no lugar uma cópia sem script nem colisão que tomba,
## quica, afunda e se apaga sozinha. Chamar ANTES de esconder ou liberar o corpo.
static func queda(quem: Node3D, visual: Node3D, de := Vector3.ZERO) -> Node3D:
	if not ligado or quem == null or visual == null or not quem.is_inside_tree() or not visual.is_inside_tree() \
			or quem.get_parent() == null or not visual.is_visible_in_tree() \
			or quem.get_tree().get_node_count_in_group(GRUPO_DE_QUEDA) >= MAX_QUEDAS:
		return null
	var pe := quem.global_position
	var sola := NpcDaIlha.mais_baixo(visual, Transform3D.IDENTITY)
	if sola != INF:
		pe.y = sola
	var fantasma := Queda.new()
	fantasma.name = "Queda"
	fantasma.eixo = _eixo_de_queda(quem, de)
	fantasma.add_to_group(GRUPO_DE_QUEDA)
	quem.get_parent().add_child(fantasma)
	fantasma.global_position = pe
	var copia := visual.duplicate(0) as Node3D
	for no in copia.find_children("*", "", true, false):
		if not is_instance_valid(no):            # filho de um nó que este laço acabou de liberar
			continue
		if no is CollisionObject3D or no is AnimationPlayer or no is Label3D:
			no.get_parent().remove_child(no)
			no.free()
		elif no is MeshInstance3D:
			(no as MeshInstance3D).material_overlay = null          # a piscada vermelha não fica presa na cópia
	fantasma.add_child(copia)
	copia.global_transform = visual.global_transform
	fantasma.base = fantasma.global_transform
	return fantasma


class Queda extends Node3D:
	const DEITADO_S := 0.8
	var eixo := Vector3.RIGHT
	var base := Transform3D.IDENTITY
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		var angulo := VidaDoNpc.queda_em(t)
		var fim := VidaDoNpc.QUEDA_S + VidaDoNpc.QUIQUE_S + DEITADO_S
		var fundo := clampf((t - fim) / VidaDoNpc.AFUNDA_S, 0.0, 1.0)
		global_transform = Transform3D(Basis(eixo, angulo) * base.basis,
			base.origin + Vector3.UP * (0.15 * angulo / deg_to_rad(VidaDoNpc.QUEDA_GRAUS) - 0.7 * fundo * fundo))
		if fundo >= 1.0:
			queue_free()
