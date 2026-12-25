class_name SeiryuKanabo
extends Node
## O kanabo pertence ao jogador enquanto a Seiryu está equipada.
## Fora de um golpe de maça ele fica NAS COSTAS (preso ao osso Chest, em diagonal, cabeça de ferro acima do ombro esquerdo).
## Nos golpes Z/X/B/N ele sai das costas, vai às duas mãos e segue `SeiryuManobra` (a mesma tabela que gera as animações do Blender);
## ao fim do golpe volta às costas. Na forma Zoan completa (J) ele continua na mão, como antes.

const Manobra = preload("res://src/combat/akumas/seiryu_manobra.gd")
const MODELO: PackedScene = preload("res://assets/akumas_vfx/kanabo.glb")

## Costas, no espaço do osso Chest (Y para cima, +Z para trás): onde fica o pomo e para onde a haste aponta.
const COSTAS_POMO := Vector3(0.20, -0.46, 0.31)
const COSTAS_EIXO := Vector3(-0.68, 0.72, 0.10)
const SACAR_S := 0.14        ## tempo para a maça ir das costas às mãos
const GUARDAR_S := 0.26      ## e das mãos de volta às costas
const SEGURA_ATRAS := 0.10   ## o pomo fica um palmo atrás da mão direita
const MAO_L_AO_LONGO := 0.18 ## a mão esquerda segura mais adiante no cabo

var controlador: Node
var arma: Node3D
var mao: Node3D
## Frente horizontal do golpe em curso (os golpes avisam em `_montar`).
var frente := Vector3.ZERO
var mix := 0.0               ## 0 = nas costas, 1 = nas mãos
var _escala := Vector3.ONE   ## escala global do modelo, medida quando ele nasce no socket


func _process(delta: float) -> void:
	if not is_instance_valid(controlador):
		return
	var ator: Player = controlador.ator
	if not is_instance_valid(ator) or ator._rig == null:
		return
	var nova_mao: Node3D = ator._rig.item_handle
	if not is_instance_valid(nova_mao):
		return
	if mao != nova_mao or not is_instance_valid(arma):
		_remover_arma()
		mao = nova_mao
		arma = MODELO.instantiate() as Node3D
		arma.name = "KanaboSeiryu"
		mao.add_child(arma)
		arma.rotation.x = PI       # o socket Weapon_R aponta para baixo no repouso; a haste fica para cima da mão
		_escala = arma.global_basis.get_scale()
	var transformado := bool(ator.get_meta(FormaZoan.META_ATIVA, false))
	var anim = ator._proc_anim
	var id := str(ator.get_meta("custom_pose", ""))
	var em_golpe := Manobra.com_maca(id) and anim != null and str(anim._akg_state) == id
	# O corpo da forma completa esconde o socket: a maça segue na mão, direto na hierarquia do ator.
	var pai_desejado: Node = ator if (transformado or mix > 0.0 or em_golpe) else mao
	if arma.get_parent() != pai_desejado:
		arma.reparent(pai_desejado, true)
		if pai_desejado == mao:
			arma.position = Vector3.ZERO
	var primeira_pessoa := ator._camera != null and ator._camera.em_primeira_pessoa()
	arma.visible = ator.current_fruit_id == "uo_uo_seiryu" and not ator.morrendo and not primeira_pessoa

	if transformado and not em_golpe:
		mix = 0.0
		arma.global_position = mao.global_position
		arma.global_basis = mao.global_basis * Basis(Vector3.RIGHT, PI)
		return

	var alvo := 1.0 if em_golpe else 0.0
	mix = move_toward(mix, alvo, delta / (SACAR_S if em_golpe else GUARDAR_S))
	var costas := _transform_costas(anim)
	if mix <= 0.0001 and not em_golpe:
		if costas != Transform3D():
			if arma.get_parent() != mao:
				arma.reparent(mao, true)
			arma.global_transform = costas
		return
	var ref := id if em_golpe else str(_ultimo_id)
	if em_golpe:
		_ultimo_id = id
	var dados := Manobra.maca(ref, float(anim._akg_t) if em_golpe and anim != null else 99.0)
	var f := frente if frente.length_squared() > 0.001 else _frente_do_ator(ator)
	var rumo := Manobra.rumo(f, float(dados.yaw), float(dados.pitch))
	var ombros := _centro_dos_ombros(anim)
	var direita := f.cross(Vector3.UP).normalized()
	var m: Vector3 = dados.mao
	var punho := ombros + direita * m.x + Vector3.UP * m.y + f * m.z
	var na_mao := Transform3D(Basis.looking_at(rumo, Vector3.UP if absf(rumo.y) < 0.99 else Vector3.BACK).scaled(_escala), punho - rumo * SEGURA_ATRAS)
	var e := smoothstep(0.0, 1.0, mix)
	if costas == Transform3D():
		arma.global_transform = na_mao
	else:
		var q := costas.basis.orthonormalized().get_rotation_quaternion().slerp(na_mao.basis.orthonormalized().get_rotation_quaternion(), e)
		var pos := costas.origin.lerp(na_mao.origin, e) + Vector3.UP * (sin(PI * e) * 0.30)      # passa por cima da cabeça, não atravessa o corpo
		arma.global_transform = Transform3D(Basis(q).scaled(_escala), pos)
	_ajustar_pegada(ator, punho, rumo, smoothstep(0.35, 1.0, mix))


var _ultimo_id := ""


func disponivel() -> bool:
	return is_instance_valid(arma) and arma.is_inside_tree() and arma.visible


## Compatibilidade com os golpes: informa a frente do golpe em curso (a maça em si segue a tabela da manobra).
func apontar_frente(rumo: Vector3) -> void:
	var h := Vector3(rumo.x, 0.0, rumo.z)
	if h.length_squared() > 0.0001:
		frente = h.normalized()


func _frente_do_ator(ator: Node3D) -> Vector3:
	var h := -ator.global_basis.z
	h.y = 0.0
	return h.normalized() if h.length_squared() > 0.0001 else Vector3.FORWARD


func _centro_dos_ombros(anim: Variant) -> Vector3:
	var nos: Dictionary = anim._n
	return ((nos["UpperArm_L"] as Node3D).global_position + (nos["UpperArm_R"] as Node3D).global_position) * 0.5


## Pose da maça nas costas, em espaço global; Transform3D() (identidade) se o osso ainda não existe.
func _transform_costas(anim: Variant) -> Transform3D:
	if anim == null or not anim._n.has("Chest") or not is_instance_valid(anim._n["Chest"]):
		return Transform3D()
	var peito := anim._n["Chest"] as Node3D
	var local := Basis.looking_at(COSTAS_EIXO.normalized(), Vector3.BACK)
	var base := peito.global_transform.basis.orthonormalized() * local
	return Transform3D(base.scaled(_escala), peito.global_transform * COSTAS_POMO)


## Duas cadeias independentes alcançam dois pontos do mesmo cabo; `peso` mistura o braço da animação com o resultado.
## Só mexe nas juntas visuais: não toca no deslocamento nem nas colisões.
func _ajustar_pegada(ator: Player, punho: Vector3, rumo: Vector3, peso: float) -> void:
	var anim = ator._proc_anim
	if peso <= 0.001 or anim == null or ator._rig == null or not is_instance_valid(ator._rig.item_handle_l):
		return
	var nos: Dictionary = anim._n
	var juntas: Array[Node3D] = []
	for nome in ["UpperArm_L", "ForeArm_L", "UpperArm_R", "ForeArm_R"]:
		if not nos.has(nome) or not is_instance_valid(nos[nome]):
			return
		juntas.append(nos[nome])
	var antes: Array[Quaternion] = []
	for j in juntas:
		antes.append(j.quaternion)
	_resolver_braco(nos, "R", ator._rig.item_handle, punho)
	_resolver_braco(nos, "L", ator._rig.item_handle_l, punho + rumo * MAO_L_AO_LONGO)
	if peso < 0.999:
		for i in juntas.size():
			juntas[i].quaternion = antes[i].slerp(juntas[i].quaternion, peso)
	if anim._driver != null:
		anim._driver.push()
	var forma := ator.get_node_or_null("FormaZoan")
	if forma is FormaZoan:
		forma._seguir()


func _resolver_braco(nos: Dictionary, lado: String, mao_alvo: Node3D, alvo: Vector3) -> void:
	for _i in 20:
		for papel in ["ForeArm_" + lado, "UpperArm_" + lado]:
			var junta := nos[papel] as Node3D
			var atual := mao_alvo.global_position - junta.global_position
			var desejado := alvo - junta.global_position
			if atual.length_squared() < 0.000001 or desejado.length_squared() < 0.000001:
				continue
			var giro := Quaternion(atual.normalized(), desejado.normalized())
			junta.global_basis = Basis(giro) * junta.global_basis
		if mao_alvo.global_position.distance_squared_to(alvo) < 0.000004:
			break


func _remover_arma() -> void:
	if is_instance_valid(arma):
		var pai := arma.get_parent()
		if pai != null:
			pai.remove_child(arma)
		arma.queue_free()
	arma = null
	mao = null


func _exit_tree() -> void:
	_remover_arma()
