class_name MokuEfeito
extends Node3D
## Uma técnica da Moku já disparada (Z/X/C/V). Pertence ao mundo; só o servidor (com_dano) fere. As cópias nos convidados só desenham.
var dono: Player
var tecla := ""
var com_dano := false
var dir := Vector3.FORWARD
var idade := 0.0
var percorreu := 0.0
var relogio := 0.0
var raio := 0.0
var estourou := false
var acertados := {}
var tomado := {}
var acertos := 0                 # golpes dados (para os testes)
var _rastro: GPUParticles3D
var _rastro2: GPUParticles3D
var forma: MokuForma               # o CORPO de fumaça (só desenho)
var trilha := PackedVector3Array() # rastro da serpente, mais novo primeiro
var _som_t := 0.0
var _realcados := {}               # V: id do alvo → [MeshInstance3D, overlay anterior] (só na tela do dono da fruta)
var _realce_t := 0.0
var _pousou := false
const MUNDO := preload("res://src/combat/goro_mine_piece/mundo_mine_piece.gd")
static var _mat_realce: StandardMaterial3D


static func criar(autor: Player, t: String, dano: bool, direcao: Vector3, ponto: Vector3) -> MokuEfeito:
	var e := MokuEfeito.new()
	e.dono = autor
	e.tecla = t
	e.com_dano = dano
	var plano := Vector3(direcao.x, 0.0, direcao.z)
	e.dir = plano.normalized() if plano.length_squared() > 0.0001 else Vector3.FORWARD
	if (t == "C" or t == "Z") and direcao.length_squared() > 0.0001:
		e.dir = direcao.normalized()          # pedido do dono (02/12): o C segue a mira em 3D (para cima e para baixo) — luta aérea; o Z também (relatório 09/12: "Z não mira para cima e para baixo")
	autor.get_tree().current_scene.add_child(e)
	e.global_position = ponto
	return e


func _ready() -> void:
	var arv := get_tree()
	if tecla == "V":
		add_to_group(MokuVeu.GRUPO_V)            # quem está dentro tem a tela velada (2D sobre o 3D)
		MokuVeu.garantir(arv)
	match tecla:
		"Z": forma = MokuForma.punho(self)
		"X": forma = MokuForma.serpente(self)
		"C": forma = MokuForma.jato(self)
		"V":
			forma = MokuForma.cupula(self, MokuRegras.V_RAIO * 0.8)
			if forma != null:
				forma.scale = Vector3.ONE * 0.15
	_orientar()
	match tecla:
		"Z": _rastro = MokuFumaca.rastro(arv, self, 75.0, 2.4, 0.9, 0.8)
		"X": _rastro = MokuFumaca.rastro(arv, self, 60.0, 1.9, 1.3, 0.4, false, 0.95)
		"C":
			_rastro = MokuFumaca.rastro(arv, self, 55.0, 1.5, 0.9, 1.0)            # rastro na altura dos PÉS: marca o caminho sem cobrir a câmera
			if _rastro != null:
				_rastro.position = Vector3.DOWN * 0.7
		"V":
			_rastro = MokuFumaca.rastro(arv, self, 34.0, 7.0, 2.2, 0.5, false, 0.85)
			if _rastro != null:
				(_rastro.process_material as ParticleProcessMaterial).emission_sphere_radius = MokuRegras.V_RAIO * 0.75
				_rastro.position = Vector3.UP * 1.6
			_rastro2 = MokuFumaca.rastro(arv, self, 40.0, 0.4, 1.0, 0.3)      # fiapos que giram e são sugados para o meio
			if _rastro2 != null:
				var pm2 := _rastro2.process_material as ParticleProcessMaterial
				pm2.emission_sphere_radius = MokuRegras.V_RAIO * 0.8
				_rastro2.position = Vector3.UP * 1.2
				pm2.tangential_accel_min = 6.0
				pm2.tangential_accel_max = 9.0
				pm2.radial_accel_min = -4.0
				pm2.radial_accel_max = -2.0
			MokuFumaca.fiapos(arv, global_position + Vector3.UP, 24, 8.0)


func _physics_process(dt: float) -> void:
	if not is_instance_valid(dono):
		_fim()
		return
	idade += dt
	match tecla:
		"Z": _white_blow(dt)
		"X": _white_snake(dt)
		"C": _white_launcher()
		"V":
			_white_out(dt)
			if is_inside_tree():
				_realcar(dt)
	if is_inside_tree():
		_animar_forma(dt)


## A forma aponta para onde a técnica vai (eixo -Z local da forma = `dir`).
func _orientar() -> void:
	if is_instance_valid(forma) and tecla != "V" and dir.length_squared() > 0.0001:
		forma.basis = Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.FORWARD)   # mirando reto p/ cima ou p/ baixo, UP é colinear


func _animar_forma(dt: float) -> void:
	if not is_instance_valid(forma):
		return
	match tecla:
		"X":
			_orientar()
			trilha.insert(0, global_position)
			if trilha.size() > 48:
				trilha.resize(48)
			forma.seguir(trilha)
		"C":
			_orientar()
			forma.scale = Vector3.ONE * (0.8 + 0.25 * sin(idade * 40.0) * 0.3 + minf(idade / 0.1, 1.0) * 0.2)   # o jato pulsa
		"V":
			forma.scale = Vector3.ONE * lerpf(forma.scale.x, clampf(raio / (MokuRegras.V_RAIO * 0.8) * 0.8 + 0.2, 0.15, 1.0), clampf(dt * 6.0, 0.0, 1.0))
			forma.rotate_y(dt * 0.35)                                                    # a nuvem gira devagar
			_som_t -= dt
			if _som_t <= 0.0 and idade < MokuRegras.V_DURACAO - 0.8:
				_som_t = 1.8
				MokuFumaca.som(get_tree(), "moku_white_out_nuvem", global_position + Vector3.UP * 2.0, -7.0)      # vento contínuo


func _alvos() -> Array[Node3D]:
	return MaguAcerto.alvos(get_tree(), dono) if com_dano else ([] as Array[Node3D])


## A zona do golpe se dispersa como a do V (o V já tem a nuvem do rastro: 2,2 s de vida). Z: o punho; X: o corpo da
## serpente inteiro (pontos da trilha); C: o jato à frente.
func _dispersar() -> void:
	var arv := get_tree()
	match tecla:
		"Z": MokuFumaca.dispersar(arv, global_position, 1.6, 1.2, 10)
		"X":
			for k in range(0, mini(trilha.size(), 33), 8):
				MokuFumaca.dispersar(arv, trilha[k], 1.3, 0.8, 5)
			if trilha.is_empty():
				MokuFumaca.dispersar(arv, global_position, 1.3, 0.8, 6)
		"C": MokuFumaca.dispersar(arv, global_position + dir * 1.5, 1.6, 1.6, 12)


## Contato de golpe (alvo ou chão): tremor de tela no servidor e nos convidados. Só o efeito COM dano decide (a cópia
## visual do convidado não chama: o evento do servidor é que chega a ele — senão tremeria duas vezes).
static var impactos := 0                # contagem para os testes (headless não tem câmera)
func _impacto(onde: Vector3, forca: float) -> void:
	if not com_dano:
		return
	impactos += 1
	TremorDeImpacto.em(get_tree(), onde, forca)
	var ctl := dono.get_node_or_null("FrutaMinePiece") if is_instance_valid(dono) else null
	if ctl != null and ctl.has_method("mostrar_moku"):
		ctl.mostrar_moku("tremor", {"ponto": onde, "forca": forca})


## Z/X batem no chão/parede (antes atravessavam o terreno): devolve o ponto do contato ou INF.
func _solo_entre(de: Vector3, ate: Vector3) -> Vector3:
	var excluir: Array[RID] = []
	if is_instance_valid(dono):
		excluir.append(dono.get_rid())
	var q := PhysicsRayQueryParameters3D.create(de, ate, MUNDO.MASCARA_MUNDO, excluir)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return hit.position if not hit.is_empty() else Vector3.INF


func _contra_o_solo(onde: Vector3, forca: float) -> void:
	MokuFumaca.nuvem(get_tree(), onde, 8, 2.2, 1.1, 2.0)
	MokuFumaca.fiapos(get_tree(), onde, 14, 5.0)
	MokuFumaca.som(get_tree(), "moku_impacto", onde, -3.0)
	_impacto(onde, forca)
	_fim()


func _ferir(alvo: Node3D, dano: float, de: Vector3, empurrao: Vector3) -> void:
	MaguAcerto.ferir(dono, alvo, dano, de, empurrao)
	acertos += 1


func _white_blow(dt: float) -> void:
	var passo := minf(MokuRegras.Z_VELOCIDADE * dt, MokuRegras.Z_ALCANCE - percorreu)
	var solo := _solo_entre(global_position, global_position + dir * passo)
	if solo != Vector3.INF:
		global_position = solo
		_contra_o_solo(solo, 0.4)
		return
	global_position += dir * passo
	percorreu += passo
	for alvo in _alvos():
		var id := alvo.get_instance_id()
		if acertados.has(id) or AlvosDeGolpe.distancia_ao_corpo(alvo, global_position) > MokuRegras.Z_RAIO:
			continue
		acertados[id] = true
		_ferir(alvo, MokuRegras.Z_DANO, global_position - dir, dir * MokuRegras.Z_EMPURRAO + Vector3.UP * MokuRegras.Z_ELEVA)
		_impacto(alvo.global_position + Vector3.UP, 0.45)
		MokuFumaca.fiapos(get_tree(), alvo.global_position + Vector3.UP, 10, 5.0, dir * 2.5)
		MokuFumaca.nuvem(get_tree(), alvo.global_position + Vector3.UP, 5, 1.8, 0.9, 2.2, dir * 1.5)
		MokuFumaca.som(get_tree(), "moku_impacto", alvo.global_position, -2.0)
	if percorreu >= MokuRegras.Z_ALCANCE - 0.001:
		MokuFumaca.fiapos(get_tree(), global_position, 8, 3.8)
		MokuFumaca.nuvem(get_tree(), global_position, 6, 2.0, 1.0, 1.5)
		MokuFumaca.som(get_tree(), "moku_fumaca", global_position, -8.0)
		_fim()


func _white_snake(dt: float) -> void:
	var melhor: Node3D = null
	var melhor_d := MokuRegras.X_BUSCA
	var alvos := _alvos() if com_dano else MaguAcerto.alvos(get_tree(), dono)       # a cópia também persegue (só não fere)
	for alvo in alvos:
		var d := alvo.global_position.distance_to(global_position)
		if d < melhor_d:
			melhor_d = d
			melhor = alvo
	var quer := dir
	if melhor != null:
		quer = ((melhor.global_position + Vector3.UP * 0.9) - global_position).normalized()
	dir = (dir + (quer - dir) * clampf(MokuRegras.X_GIRO * dt, 0.0, 1.0)).normalized()
	var lado := dir.cross(Vector3.UP).normalized()
	var onda := sin(idade * 11.0) * (1.2 if melhor != null else 2.6)                # a serpente ondula
	var passo := MokuRegras.X_VELOCIDADE * dt
	var solo := _solo_entre(global_position, global_position + dir * passo + lado * onda * dt)
	if solo != Vector3.INF:
		global_position = solo
		_contra_o_solo(solo, 0.4)
		return
	global_position += dir * passo + lado * onda * dt
	percorreu += passo
	if com_dano:
		for alvo in alvos:
			if AlvosDeGolpe.distancia_ao_corpo(alvo, global_position) > MokuRegras.X_RAIO:
				continue
			_ferir(alvo, MokuRegras.X_DANO, global_position, Vector3.ZERO)
			if not bool(alvo.get_meta("is_frozen", false)):
				ImobilizacaoMinePiece.aplicar(alvo, MokuRegras.X_PRENDE, "moku")        # a fumaça enrola e prende
			MokuFumaca.nuvem(get_tree(), alvo.global_position + Vector3.UP, 8, 2.4, 1.4, 1.6)
			MokuFumaca.fiapos(get_tree(), alvo.global_position + Vector3.UP, 12, 4.2)
			MokuFumaca.som(get_tree(), "moku_impacto", global_position, -2.0)
			MokuFumaca.som(get_tree(), "moku_fumaca", global_position, -5.0)
			_impacto(alvo.global_position + Vector3.UP, 0.5)
			_fim()
			return
	if percorreu >= MokuRegras.X_ALCANCE:
		MokuFumaca.fiapos(get_tree(), global_position, 6, 3.0)
		_fim()


func _white_launcher() -> void:
	global_position = dono.global_position + Vector3.UP * 0.9
	for alvo in _alvos():
		var id := alvo.get_instance_id()
		if acertados.has(id) or AlvosDeGolpe.distancia_ao_corpo(alvo, global_position) > MokuRegras.C_RAIO:
			continue
		acertados[id] = true
		_ferir(alvo, MokuRegras.C_DANO, global_position - dir, dir * MokuRegras.C_EMPURRAO + Vector3.UP * MokuRegras.C_ELEVA)
		MokuFumaca.fiapos(get_tree(), alvo.global_position + Vector3.UP, 10, 4.8, dir * 2.0)
		MokuFumaca.som(get_tree(), "moku_impacto", alvo.global_position, -2.0)
		_impacto(alvo.global_position + Vector3.UP, 0.4)
	if idade >= MokuRegras.C_TEMPO and not estourou:
		estourou = true                                                                 # a rajada final: fere e empurra em volta
		for alvo in _alvos():
			if AlvosDeGolpe.distancia_ao_corpo(alvo, global_position) <= MokuRegras.C_RAJADA:
				_ferir(alvo, MokuRegras.C_RAJADA_DANO, global_position, MaguAcerto.empurrao_de(alvo, global_position, 4.5))
		var frente := global_position + dir * 2.2                     # a rajada abre À FRENTE (no corpo, ela pintava o jogador de branco)
		MokuFumaca.nuvem(get_tree(), frente, 12, 2.6, 1.2, 4.0, dir * 3.0)
		MokuFumaca.fiapos(get_tree(), frente, 18, 7.0, dir * 2.0)
		MokuFumaca.som(get_tree(), "moku_explosao", global_position, -2.0)
		_impacto(frente, 0.6)                                        # a rajada final bate no chão à frente
		MokuFumaca.som(get_tree(), "moku_fumaca", global_position, -4.0)
		_fim()


func _white_out(dt: float) -> void:
	raio = MokuRegras.V_RAIO * clampf(idade / 0.5, 0.0, 1.0)
	if not _pousou:
		_pousou = true
		_impacto(global_position, 0.5)                               # a nuvem desaba no chão
	relogio -= dt
	if relogio <= 0.0:
		relogio += MokuRegras.V_TIQUE
		for alvo in _alvos():
			var delta := alvo.global_position - global_position
			delta.y = 0.0
			if delta.length() > raio:
				continue
			var id := alvo.get_instance_id()
			var dano := MokuRegras.teto(float(tomado.get(id, 0.0)), MokuRegras.V_DANO, MokuRegras.V_TETO)
			tomado[id] = float(tomado.get(id, 0.0)) + dano
			if dano > 0.0:
				_ferir(alvo, dano, global_position, Vector3.ZERO)
			if alvo is CharacterBody3D and delta.length_squared() > 0.04:                # a fumaça arrasta para o meio
				var corpo := alvo as CharacterBody3D
				var puxa := -delta.normalized() * MokuRegras.V_PUXAO
				corpo.velocity = Vector3(puxa.x, corpo.velocity.y, puxa.z)
	if idade >= MokuRegras.V_DURACAO:
		_fim()


## V: os inimigos DENTRO da nuvem ficam amarelos e visíveis através da fumaça — só para quem usa a fruta
## (pedido do dono, 02/12/2026). Roda na máquina em que o dono é o jogador local; os outros não veem o realce.
func _realcar(dt: float) -> void:
	_realce_t -= dt
	if _realce_t > 0.0:
		return
	_realce_t = 0.1
	if not is_instance_valid(dono) or not dono._is_authority:
		return
	var dentro := {}
	for alvo in MaguAcerto.alvos(get_tree(), dono):
		var delta := alvo.global_position - global_position
		delta.y = 0.0
		if delta.length() <= raio:
			dentro[alvo.get_instance_id()] = alvo
	for id in _realcados.keys():
		if not dentro.has(id):
			_tirar_realce(id)
	for id in dentro:
		if not _realcados.has(id):
			var lista := []
			for malha in (dentro[id] as Node).find_children("*", "MeshInstance3D", true, false):
				var mi := malha as MeshInstance3D
				lista.append([mi, mi.material_overlay])
				mi.material_overlay = _material_realce()
			_realcados[id] = lista
	if _mat_realce != null:                                       # pulsa de leve para chamar o olho
		_mat_realce.albedo_color.a = MokuRegras.V_REALCE.a * (0.8 + 0.2 * sin(idade * 8.0))


static func _material_realce() -> StandardMaterial3D:
	if _mat_realce == null:
		_mat_realce = StandardMaterial3D.new()
		_mat_realce.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mat_realce.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mat_realce.no_depth_test = true                       # vê através da fumaça e das paredes da nuvem
		_mat_realce.albedo_color = MokuRegras.V_REALCE
		_mat_realce.render_priority = Material.RENDER_PRIORITY_MAX      # por cima da fumaça (com 10 a nuvem cobria e o amarelo saía creme)
	return _mat_realce


func _tirar_realce(id: int) -> void:
	for par in _realcados.get(id, []):
		if is_instance_valid(par[0]):
			(par[0] as MeshInstance3D).material_overlay = par[1]
	_realcados.erase(id)


func _fim() -> void:
	for id in _realcados.keys():
		_tirar_realce(id)
	_dispersar()
	if is_instance_valid(forma):
		forma.dissolver(0.9)                     # a dissipação lenta do V vale para todos (pedido do dono, 02/12)
		forma = null
	MokuFumaca.parar(_rastro)
	MokuFumaca.parar(_rastro2)
	_rastro = null
	_rastro2 = null
	queue_free()
