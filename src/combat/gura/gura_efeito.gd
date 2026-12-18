class_name GuraEfeito
extends Node3D
## Cada instância pertence ao mundo. Apenas o servidor calcula acertos e altera blocos.
var dono: Player
var componente: GuraGura
var tecla := ""
var com_dano := false
var id_lancamento := 0
var ativo := false
var dir := Vector3.FORWARD
var idade := 0.0
var tempo := 0.0
var percorreu := 0.0
var acertou := false
var relogio := 0.0
var tomado := {}
var blocos := 0
var vidro: MeshInstance3D
var anel: MeshInstance3D
var esfera: MeshInstance3D

static func criar(autor: Player, gura: GuraGura, t: String, dano: bool) -> GuraEfeito:
	var e := GuraEfeito.new()
	e.dono = autor
	e.componente = gura
	e.tecla = t
	e.com_dano = dano
	autor.get_tree().current_scene.add_child(e)
	return e

func _ready() -> void:
	vidro = GuraVisual.plano(self, "gura_vidro_quebrado_gelo_512", 2.5)
	anel = GuraVisual.plano(self, "gura_anel_branco_256", 3.0)
	esfera = GuraVisual.bolha(self, 0.8)
	esfera.visible = tecla == "X" or tecla == "C"
	_posicionar()

func _posicionar() -> void:
	if not is_instance_valid(dono):
		queue_free()
		return
	global_position = dono.global_position + Vector3.UP * 1.1 + dir * 1.3
	if dir.length_squared() > 0.01:
		look_at(global_position + dir, Vector3.UP if absf(dir.normalized().dot(Vector3.UP)) < 0.99 else Vector3.RIGHT)
	var k := lerpf(0.45, 1.0, clampf(idade / float(GuraRegras.PREPARO[tecla]), 0.0, 1.0))
	scale = Vector3.ONE * k

func soltar(direcao: Vector3) -> void:
	dir = direcao.normalized()                     # 3D: o golpe vai para onde a mira aponta, também para cima e para baixo
	if dir.length_squared() < 0.01:
		dir = Vector3.FORWARD
	_posicionar()
	ativo = true
	tempo = 0.0
	scale = Vector3.ONE

func _physics_process(dt: float) -> void:
	if not is_instance_valid(dono) or not is_instance_valid(componente) or dono.morrendo:
		queue_free()
		return
	idade += dt
	if not ativo:
		_posicionar()
		return
	tempo += dt
	if not acertou and tempo >= float(GuraRegras.IMPACTO[tecla]):
		acertou = true
		_impacto()
	if not acertou:
		return
	match tecla:
		"Z", "C":
			if tempo >= float(GuraRegras.IMPACTO[tecla]) + 0.6:
				queue_free()
		"X": _voar(dt)
		"V": _terremoto(dt)

func _impacto() -> void:
	if not is_instance_valid(dono):
		queue_free()
		return
	var peito := dono.global_position + Vector3.UP * 1.1
	match tecla:
		"Z":
			global_position = peito + dir * 2.3
			GuraVisual.estalo(get_tree(), global_position, dir, 4.0, 1.5)
			GuraVisual.estalo(get_tree(), peito + dir * 9.3, dir, 5.0, 1.0)
			for i in 6:
				GuraVisual.onda(get_tree(), global_position + dir * (0.6 + 2.3 * i), dir, 2.0, 0.35 + 0.08 * i)
			GuraVisual.cacos(get_tree(), global_position, 34)
			GuraTremor.perto(get_tree(), peito, 30.0, 0.07, 0.3)
			GuraVisual.pedras_do_chao(get_tree(), dono.global_position + Vector3(dir.x, 0.0, dir.z).normalized() * 3.0, 6)
			if com_dano:
				for alvo in MaguAcerto.alvos(get_tree(), dono):
					if GuraRegras.no_leque(alvo.global_position + Vector3.UP * 0.9 - peito, dir):
						_ferir(alvo, GuraRegras.Z_DANO, dir * 8.0 + Vector3.UP * 4.5)
		"X":
			global_position = peito + dir * 2.3
			GuraVisual.estalo(get_tree(), global_position, dir, 3.0)
			GuraTremor.perto(get_tree(), peito, 20.0, 0.05, 0.25)
		"C":
			global_position = peito + dir * GuraRegras.C_DISTANCIA
			esfera.scale = Vector3.ONE * GuraRegras.C_RAIO / 0.8
			GuraVisual.estalo(get_tree(), global_position, dir, 8.0)
			GuraVisual.cacos(get_tree(), global_position, 24)
			GuraTremor.perto(get_tree(), global_position, 30.0, 0.14, 0.45)
			GuraVisual.pedras_do_chao(get_tree(), global_position - Vector3.UP * 1.0, 12)
			if com_dano:
				for alvo in MaguAcerto.perto(get_tree(), dono, global_position, GuraRegras.C_RAIO):
					_ferir(alvo, GuraRegras.C_DANO, dir * 3.0 + Vector3.UP * 10.0)
		"V":
			# O V SEMPRE toca o solo: ancora no chão sob o conjurador (raio vertical) e todo efeito dele segue o relevo.
			var solo := GuraVisual.chao(get_tree(), dono.global_position, [dono.get_rid()])
			global_position = (solo if solo != Vector3.INF else dono.global_position) + Vector3.UP * 0.05
			vidro.visible = false
			anel.visible = false
			var plano_dir := Vector3(dir.x, 0.0, dir.z)
			GuraVisual.estalo(get_tree(), global_position + Vector3.UP, plano_dir if plano_dir.length_squared() > 0.01 else Vector3.FORWARD, 3.0, 0.5)
			GuraOndaSolo.lancar(get_tree(), global_position, GuraRegras.V_RAIO, 0.8, [dono.get_rid()])
			GuraVisual.fissura(get_tree(), global_position, 12.0, 2.2)
			_brotar(14)
			GuraVisual.cacos(get_tree(), global_position, 40)
			GuraTremor.perto(get_tree(), global_position, GuraRegras.V_RAIO + 12.0, 0.2, 0.7)
			GuraVisual.pedras_do_chao(get_tree(), global_position, 14)

func _ferir(alvo: Node3D, dano: float, impulso: Vector3) -> void:
	if not is_instance_valid(alvo) or dano <= 0.0:
		return
	dano *= FatorDeTecnica.de(dono)                        # técnica acompanha o nível (09/12/2026)
	var spec := DamageSpec.avulso(dano).para_cast()
	var aplicado := CombatResolver.aplicar(alvo, dano, spec.cast_id, 0.0, global_position, impulso, GuraRegras.PASSIVA, 0.0, false, null, dono, false)
	CombatResolver.encerrar(spec.cast_id)
	if aplicado <= 0.0:
		return
	GuraTremor.aplicar(alvo, 0.16, 0.5)
	if is_instance_valid(componente) and alvo is Player:
		componente.controlador.mostrar_gura("vitima", {"caminho": alvo.get_path()})
	# Não se apossa de um congelamento anterior; a imobilização tem token próprio.
	if not bool(alvo.get_meta("is_frozen", false)):
		ImobilizacaoMinePiece.aplicar(alvo, GuraRegras.PASSIVA, "gura")
	if alvo is CharacterBody3D:
		(alvo as CharacterBody3D).velocity = impulso

func _voar(dt: float) -> void:
	var inicio := global_position
	var passo := minf(GuraRegras.X_VELOCIDADE * dt, GuraRegras.X_ALCANCE - percorreu)
	var fim := inicio + dir * passo
	percorreu += passo
	global_position = fim
	if com_dano:
		# A esfera mirada para baixo ou de lado explode no chão/parede em vez de atravessar o mundo.
		var q := PhysicsRayQueryParameters3D.create(inicio, fim, GradeVoxel.CAMADA_MUNDO)
		q.exclude = [dono.get_rid()]
		var bateu: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
		if not bateu.is_empty():
			_explodir(bateu.position - dir * 0.15)
			return
		for alvo in MaguAcerto.alvos(get_tree(), dono):
			var centro := alvo.global_position + Vector3.UP * 0.9
			var ponto := Geometry3D.get_closest_point_to_segment(centro, inicio, fim)
			if AlvosDeGolpe.distancia_ao_corpo(alvo, ponto) <= GuraRegras.X_RAIO:
				_explodir(ponto)
				return
	if percorreu >= GuraRegras.X_ALCANCE:
		_explodir(fim)

func _explodir(ponto: Vector3) -> void:
	if is_queued_for_deletion():
		return
	global_position = ponto
	if com_dano:
		for alvo in MaguAcerto.perto(get_tree(), dono, ponto, GuraRegras.X_EXPLOSAO):
			var fora := Vector3(alvo.global_position.x - ponto.x, 0.0, alvo.global_position.z - ponto.z).normalized()
			_ferir(alvo, GuraRegras.X_DANO, dir * 6.0 + fora * 5.0 + Vector3.UP * 2.5)
		if is_instance_valid(componente):
			componente.controlador.mostrar_gura("explodir", {"ponto": ponto, "id": id_lancamento})
	GuraVisual.estalo(get_tree(), ponto, dir, 6.0)
	GuraVisual.cacos(get_tree(), ponto, 36)
	GuraVisual.som(get_tree(), "gura_vidro", ponto)
	GuraTremor.perto(get_tree(), ponto, 26.0, 0.14, 0.5)
	GuraVisual.pedras_do_chao(get_tree(), ponto - Vector3.UP * 0.8, 12)
	queue_free()

func _terremoto(dt: float) -> void:
	var decorrido := tempo - float(GuraRegras.IMPACTO["V"])
	relogio -= dt
	if relogio <= 0.0:
		relogio += GuraRegras.V_TIQUE
		GuraOndaSolo.lancar(get_tree(), global_position, GuraRegras.V_RAIO, 0.7, [dono.get_rid()])
		GuraTremor.perto(get_tree(), global_position, GuraRegras.V_RAIO + 12.0, 0.09, 0.6)
		for i in 2:
			var ang := randf() * TAU
			var dist := randf_range(1.0, GuraRegras.V_RAIO * 0.8)
			var solo := GuraVisual.chao(get_tree(), global_position + Vector3(cos(ang), 0.0, sin(ang)) * dist, [dono.get_rid()], 4.0, 10.0)
			if solo != Vector3.INF:
				GuraVisual.fissura(get_tree(), solo, 4.0)
		_brotar(10)
		if com_dano:
			for alvo in MaguAcerto.alvos(get_tree(), dono):
				var delta := alvo.global_position - global_position
				delta.y = 0.0
				if delta.length() <= GuraRegras.V_RAIO:
					var id := alvo.get_instance_id()
					var dano := clampf(GuraRegras.V_TETO - float(tomado.get(id, 0.0)), 0.0, GuraRegras.V_DANO)
					tomado[id] = float(tomado.get(id, 0.0)) + dano
					_ferir(alvo, dano, Vector3.UP * 4.2)
			_quebrar_blocos()
	if decorrido >= GuraRegras.V_DURACAO:
		queue_free()

## Quadrados que saem do chão em pontos aleatórios da área do V, cada um na altura E na cor do terreno daquele ponto.
func _brotar(quantos: int) -> void:
	for i in quantos:
		var ang := randf() * TAU
		var dist := sqrt(randf()) * GuraRegras.V_RAIO
		var p := global_position + Vector3(cos(ang), 0.0, sin(ang)) * dist
		var solo := GuraVisual.chao(get_tree(), p, [dono.get_rid()], 4.0, 10.0)
		if solo != Vector3.INF:
			GuraVisual.brotar(get_tree(), solo, GuraVisual.cor_do_solo(get_tree(), solo - Vector3.UP * 0.3), 5)

func _quebrar_blocos() -> void:
	var grade := SunaAcerto.grade(get_tree(), global_position)
	if grade == null:
		return
	for i in GuraRegras.V_BLOCOS_POR_TIQUE:
		if blocos >= GuraRegras.V_BLOCOS:
			return
		var ang := randf() * TAU
		var distancia := randf_range(1.5, GuraRegras.V_RAIO)
		var p := global_position + Vector3(cos(ang), 0.0, sin(ang)) * distancia
		var cel := SunaAcerto.topo(grade, p)
		if cel.y != SunaAcerto.SEM_BLOCO and grade.obter(cel) != GradeVoxel.AR:
			var cor := GuraVisual.cor_do_bloco(grade.obter(cel))
			grade.destruir_por_fruta(cel)
			blocos += 1
			GuraVisual.pedras(get_tree(), GuraVisual.centro_da_celula(cel), cor)
			if is_instance_valid(componente):
				componente.controlador.mostrar_gura("bloco", {"posicao": p, "celula": cel})
