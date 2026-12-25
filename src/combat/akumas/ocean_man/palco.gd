extends Node3D
## O PALCO do OCEAN MAN: uma cópia do GLB de jogo (`tools/enxugar_ocean_man.py`) com o Stand e os efeitos nas coordenadas da coreografia do Codex.
## Origem nos pés do dono, frente para `dir`. O relógio do clipe é nosso (`passo`), para encurtar/esticar o palco até o alvo (`k`) depois de cada pose.

const CENA := "res://assets/models/stands/ocean_man.glb"
static var caminho_da_cena := CENA          # o teste aponta para um caminho vazio para provar o jogo sem a arte
const ESCALA := 1.1          # capitão do GLB (~1,75 m de cabeça) -> corpo do jogo (1,92 m); o Stand fica com ~2,75 m

var cena: Node3D
var tocador: AnimationPlayer
var stand: Node3D
var capitao: Node3D          # raiz sem malhas: o avanço do F e do G
var alvo_da_onda: Node3D     # "G • Transporte do alvo"
var k := 1.0                 # fator das distâncias para a frente (alvo real / alvo de ensaio)
var desloca := 0.0           # m do GLB somados à frente em vez de `k`: o punho encosta no alvo a qualquer distância (Rajada)
var mira_dos_canhoes := Vector3.INF          # X: ponto do mundo para onde canhões, tiros e impactos apontam
var preso_no_capitao := false                # G pilotado: a origem do palco acompanha o capitão do clipe (o corpo do jogador)
var com_efeitos := true
var recentra := 0.0          # V: m do GLB que os efeitos da frente recuam, para o redemoinho ficar em volta do dono
var punho_perto := 0.0       # V: m do GLB que o Stand (e o impacto dele) recua: o punho cai onde a corrente juntou os inimigos
var para_baixo := false      # F: o rastro do clipe, que saía para trás, desce na vertical
var _efeitos: Array[Node3D] = []
var _repouso_inteiro := {}   # idem com giro e escala, só quando a técnica mexe neles
var _punhos := {}
var _repouso := {}           # nó -> posição de repouso (senão o fator se acumula em quem não tem pista)


static func criar(pai: Node) -> Node3D:
	var p: Node3D = load("res://src/combat/akumas/ocean_man/palco.gd").new()
	p.name = "PalcoOceanMan"
	pai.add_child(p)
	p.top_level = true
	p._montar()
	return p


func _montar() -> void:
	if not ResourceLoader.exists(caminho_da_cena):          # arte fora do git: sem o GLB a técnica fere, só não desenha
		return
	cena = (load(caminho_da_cena) as PackedScene).instantiate()
	add_child(cena)
	var achados := cena.find_children("*", "AnimationPlayer", true, false)
	if not achados.is_empty():
		tocador = achados[0]
		tocador.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for filho in cena.get_children():
		if not filho is Node3D:
			continue
		var n := filho as Node3D
		var nome := str(n.name)
		if nome == "Leme guardiao":
			stand = n
		elif nome == "Leme capitao":
			capitao = n
		elif nome.begins_with("G • Transporte"):
			alvo_da_onda = n
		else:
			_efeitos.append(n)
		_repouso[n] = n.position
	for m: GeometryInstance3D in cena.find_children("*", "GeometryInstance3D", true, false):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func posicionar(pes: Vector3, dir: Vector3) -> void:
	var rumo := Vector3(dir.x, 0.0, dir.z)
	if rumo.length_squared() < 0.0001:
		rumo = Vector3.FORWARD
	# O GLB ataca para +Z. Girar (sem espelhar) mantém o Stand à ESQUERDA do dono, como no Blender (pedido do dono, 23/12/2026).
	global_transform = Transform3D(Basis.looking_at(-rumo.normalized(), Vector3.UP) * Basis.from_scale(Vector3.ONE * ESCALA), pes)


func tocar(clipe: String, de := 0.0, mistura := -1.0) -> void:
	if tocador != null and tocador.has_animation(clipe):
		tocador.play(clipe, mistura)
		if de > 0.0:
			tocador.seek(de)
		passo(0.0)


func passo(dt: float) -> void:
	if tocador == null:
		return
	for n: Node3D in _repouso:
		n.position = _repouso[n]
	for n: Node3D in _repouso_inteiro:
		n.transform = _repouso_inteiro[n]
	tocador.advance(dt)
	if mira_dos_canhoes != Vector3.INF:
		_apontar()
	elif k != 1.0:
		for n in _efeitos:
			if n.position.z > 0.0:
				n.position.z *= k
				if str(n.name).begins_with("Elos vivos"):          # a corrente do Z estica com a distância, sem abrir entre os elos
					n.scale.y *= k
		if stand != null and stand.position.z > 0.0:
			stand.position.z *= k
	if recentra != 0.0:
		_recentrar()
	if desloca != 0.0:
		for n: Node3D in _efeitos + ([stand] if stand != null else []):
			n.position.z += desloca * clampf(n.position.z / 1.4, 0.0, 1.0)
	for n in _efeitos:
		n.visible = com_efeitos and n.scale.length_squared() > 0.0004


func _recentrar() -> void:
	var do_punho := tocador.current_animation_position >= 3.3          # daqui em diante Choque/Ruptura são o impacto do punho
	for n in _efeitos:
		if n.position.z > 3.0:
			var nome := str(n.name)
			if do_punho and nome.begins_with("Vórtice"):          # encolhido, o contorno do jogo o transformava num rabisco preto
				n.scale = Vector3.ONE * 0.001
			n.position.z -= punho_perto if do_punho and (nome.begins_with("Choque") or nome.begins_with("Ruptura") or nome.begins_with("Frente")) else recentra
	if stand != null:
		stand.position.z -= punho_perto * clampf(stand.position.z / 3.0, 0.0, 1.0)


## Clareia os azuis quase pretos e tira o contorno escuro das peças do efeito (gotas e anéis pequenos viravam pontos pretos). Material trocado uma vez só.
const ABISMO := Color("037498")
static var _claros := {}

func aguas_claras() -> void:
	for n in _efeitos:
		for m: MeshInstance3D in ([n] if n is MeshInstance3D else []) + n.find_children("*", "MeshInstance3D", true, false):
			for s in m.mesh.get_surface_count():
				var antes := m.get_active_material(s) as BaseMaterial3D
				if antes == null:
					continue
				if not _claros.has(antes):
					var novo := antes.duplicate() as BaseMaterial3D
					novo.roughness = 0.435          # assinatura lida por contorno.gdshader
					novo.roughness_texture = null
					if novo.emission_enabled and novo.emission.get_luminance() < 0.3:
						novo.emission = Color("16a6c9")
					_claros[antes] = novo
				m.set_surface_override_material(s, _claros[antes])


## Técnicas com laço (F e G): o clipe vai para o instante pedido em vez de só avançar.
func ir_para(seg: float) -> void:
	if tocador == null:
		return
	for n: Node3D in _repouso:
		n.position = _repouso[n]
	for n: Node3D in _repouso_inteiro:
		n.transform = _repouso_inteiro[n]
	tocador.seek(seg, true)
	if preso_no_capitao and capitao != null:
		recuar(capitao.position.z * ESCALA, capitao.position.x)
	for n in _efeitos:
		n.visible = com_efeitos and n.scale.length_squared() > 0.0004


## Traz a cena `metros` para trás (o que o capitão do clipe já andou), para ela ficar em volta do corpo de verdade.
func recuar(metros: float, x := 0.0) -> void:
	if cena != null:
		cena.position = Vector3(-x, 0.0, -metros / ESCALA)


## F: tira a altura que o clipe dá (quem ergue é o corpo) e inclina a cena com a subida, em torno do peito.
func voar(inclina: float) -> void:
	if cena == null or capitao == null:
		return
	var y := altura_do_capitao(tocador.current_animation_position) / ESCALA
	var eixo := Vector3(0, 1, 0)
	var giro := Basis(Vector3.RIGHT, -inclina)
	cena.transform = Transform3D(giro, eixo - giro * eixo + giro * Vector3(0, -y, 0))
	if para_baixo:          # o que o clipe solta para trás (-Z) passa a cair (-Y do MUNDO, qualquer que seja a inclinação)
		var pivo := Vector3(0, y + 0.25, 0)
		var desce := giro.inverse() * Basis(Vector3.RIGHT, -PI * 0.5)
		for n in _efeitos:
			var nome := str(n.name)
			if nome.begins_with("Anel") or nome.begins_with("Espiral") or nome.begins_with("Respingos"):
				n.transform = Transform3D(desce, pivo - desce * pivo) * n.transform


## Metros que o clipe ergue o capitão em `t` (prancha do G, voo do F).
func altura_do_capitao(t: float) -> float:
	if tocador == null or capitao == null or tocador.current_animation == "":
		return 0.0
	var anim := tocador.get_animation(tocador.current_animation)
	var i := anim.find_track(cena.get_path_to(capitao), Animation.TYPE_POSITION_3D)
	return maxf(anim.position_track_interpolate(i, clampf(t, 0.0, anim.length)).y - anim.position_track_interpolate(i, 0.0).y, 0.0) * ESCALA if i >= 0 else 0.0


## X: cada peça vai do lugar da cena de ensaio para a linha canhão -> alvo de verdade. Na boca do canhão só gira; no impacto, está no alvo.
const IMPACTO_X := Vector3(0.1, 1.06, 4.24)          # onde os tiros batem no GLB
const BOCAS_X := Vector3(0.15, 1.96, 0.38)           # meio dos três canhões

func mirar_canhoes(onde: Vector3) -> void:
	mira_dos_canhoes = onde
	guardar_repouso()

## Para quem mexe no giro das peças depois da pose: sem isto a mudança de um quadro se soma à do seguinte em peça sem pista de giro.
func guardar_repouso() -> void:
	for n in _efeitos:
		_repouso_inteiro[n] = n.transform

func _apontar() -> void:
	var alvo := global_transform.affine_inverse() * mira_dos_canhoes
	for n in _efeitos:
		var p := n.position
		if n.scale.length_squared() < 0.0004 or p.z < 0.0:
			continue
		var s := clampf((p.z - 1.0) / (IMPACTO_X.z - 1.15), 0.0, 1.0)
		if s < 1.0:
			var de := p if s == 0.0 else BOCAS_X
			n.basis = Basis(Quaternion((IMPACTO_X - de).normalized(), (alvo - de).normalized())) * n.basis
		n.position = p + (alvo - IMPACTO_X) * s


## Punho do Stand no mundo; sem o GLB, `senao`.
func punho(lado: String, senao: Vector3) -> Vector3:
	if not _punhos.has(lado):
		_punhos[lado] = cena.find_child("Leme guardiao mao_" + lado, true, false) if cena != null else null
	return (_punhos[lado] as Node3D).global_position if _punhos[lado] != null else senao


func mostrar_stand(ver: bool) -> void:
	if stand != null:
		stand.visible = ver


## Onde a raiz do capitão está no clipe em `t`, em metros à frente da origem.
func avanco_em(t: float) -> float:
	if tocador == null or capitao == null or tocador.current_animation == "":
		return 0.0
	var anim := tocador.get_animation(tocador.current_animation)
	var i := anim.find_track(cena.get_path_to(capitao), Animation.TYPE_POSITION_3D)
	return anim.position_track_interpolate(i, clampf(t, 0.0, anim.length)).z * ESCALA if i >= 0 else 0.0


## Cópia da insígnia da Marca da Maré, do tamanho da cena, para pendurar num inimigo.
func copia_da_marca() -> Node3D:
	for n in _efeitos:
		if str(n.name).begins_with("Marca da Maré") and n is MeshInstance3D:
			var c := n.duplicate() as Node3D
			c.transform = Transform3D(Basis.from_scale(Vector3.ONE * ESCALA), Vector3.ZERO)
			c.visible = true
			return c
	return null
