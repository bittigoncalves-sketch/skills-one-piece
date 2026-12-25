class_name MeraIncendio
extends Node3D
## Fogo no MAPA do Enjōmō (02/12/2026, pedido do dono: "dano constante e interação com o mapa, literalmente colocar fogo no mapa").
##
## Nasce junto com o muro e vive MAIS que ele. Faz três coisas:
##  • ACENDE o que é inflamável (árvore, mato, flor, cogumelo, madeira, construção de madeira) dentro do círculo e até
##    `INC_ALCANCE` m além do muro. A frente de fogo ANDA a `INC_VELOCIDADE` m/s a partir do muro; cada peça arde por um tempo,
##    fica carbonizada e, por fim, o mapa VOLTA ao normal (nada é apagado nem alterado de forma permanente).
##  • Queima o CHÃO dentro do círculo (focos de fogo + marcas de chão queimado).
##  • Fere com dano CONSTANTE (dps, sem teto por alvo): só a maior fonte vale — muro > peça em chamas > chão do círculo.
## Todo peer desenha o MESMO fogo: a escolha de peças e os atrasos saem só do mapa, do centro e do id da peça (nada aleatório
## de verdade), então o servidor não precisa replicar cada chama. O dano é só do servidor (`com_dano`).

const VEGETACAO := ["tree", "bush", "grass", "flower", "flowers", "palmeira", "cerejeira", "mushroom", "arvore", "coqueiro",
		"vine", "plant", "hay", "fern", "pine", "oak", "birch", "elm", "spruce", "willow", "bamboo", "clumps", "reed"]
const MADEIRA := ["house", "hut", "shack", "shed", "tent", "barracks", "stable", "sawmill", "windmill", "farm", "gazebo",
		"dock", "market", "bench", "fence", "crate", "barrel", "cart", "logs", "trunk", "casa", "cabana", "barraca"]

var dono: Player
var com_dano := false
var centro := Vector3.ZERO
var t := 0.0
var _acesos: Array = []          # peças inflamáveis: {corpo, caixa, atraso, vida, ligado, t_ini, no, planos, sobre, mat_sobre, malhas, w}
var _focos: Array = []           # chão do círculo: {pos, atraso, vida, ligado, t_ini, no, plano}
var _tique := 0.0
var _fim := 0.0
var _fogo: TrocaDeChao            # blocos de FOGO na grade voxel (null se o mapa não tem grade)
var _fogo_colunas: Array = []
var _fogo_prox := 0
var _fogo_raio := 0.0

static func iniciar(autor: Player, ponto: Vector3, dano: bool) -> MeraIncendio:
	var inc := MeraIncendio.new()
	inc.dono = autor
	inc.centro = ponto
	inc.com_dano = dano
	autor.get_tree().current_scene.add_child(inc)
	return inc

func _ready() -> void:
	_coletar_pecas()
	_coletar_chao()
	_preparar_blocos_de_fogo()
	_fim = MeraRegras.C_DURACAO + 0.7
	for a: Dictionary in _acesos:
		_fim = maxf(_fim, float(a.atraso) + float(a.vida) + MeraRegras.INC_BRASA_APOS)
	for f: Dictionary in _focos:
		_fim = maxf(_fim, float(f.atraso) + float(f.vida) + 1.0)

## Quantos BLOCOS de fogo existem agora (teste).
func blocos_de_fogo() -> int:
	return 0 if _fogo == null else _fogo.quantas()

## Quantas peças do mapa estão em chamas agora (teste e HUD de depuração).
func acesas() -> int:
	var n := 0
	for a: Dictionary in _acesos:
		if a.ligado and t < float(a.t_ini) + float(a.vida):
			n += 1
	return n

# ============================================================ escolha do que queima
static func _tipo_de(modelo_id: String) -> int:
	# 0 = não queima, 1 = vegetação, 2 = madeira/construção
	for parte in modelo_id.to_lower().split("_"):
		if VEGETACAO.has(parte):
			return 1
	for parte in modelo_id.to_lower().split("_"):
		if MADEIRA.has(parte):
			return 2
	return 0

static func _tremor(chave: String) -> float:
	# Número fixo em [0,1) a partir de um texto: igual em todo peer, sem sorteio.
	return float(absi(chave.hash()) % 1000) / 1000.0

func _coletar_pecas() -> void:
	var raio := MeraRegras.C_RAIO
	var candidatos: Array = []
	for no in get_tree().get_nodes_in_group("assets_transformaveis"):
		var corpo := no as StaticBody3D
		if corpo == null or not corpo.is_inside_tree():
			continue
		var d := Vector2(corpo.global_position.x - centro.x, corpo.global_position.z - centro.z).length()
		if d > raio + MeraRegras.INC_ALCANCE or absf(corpo.global_position.y - centro.y) > 8.0:
			continue
		var modelo := corpo.get_node_or_null("Modelo")
		if modelo == null:
			continue
		var tipo := _tipo_de(str(modelo.get_meta("modelo_id", "")))
		if tipo == 0:
			continue
		var chave := str(corpo.get_meta("peca_id", corpo.name))
		var da_frente := absf(d - raio)
		var atraso := 0.35 + da_frente / MeraRegras.INC_VELOCIDADE + _tremor(chave) * 0.7 + (1.2 if tipo == 2 else 0.0)
		var vida := (MeraRegras.INC_VIDA_PREDIO if tipo == 2 else MeraRegras.INC_VIDA_MATO) * (0.85 + _tremor(chave + "v") * 0.3)
		candidatos.append({"corpo": corpo, "modelo": modelo, "atraso": atraso, "vida": vida, "tipo": tipo})
	candidatos.sort_custom(func(a, b): return float(a.atraso) < float(b.atraso))
	if candidatos.size() > MeraRegras.INC_MAX:
		candidatos.resize(MeraRegras.INC_MAX)
	for c: Dictionary in candidatos:
		var malhas: Array = []
		var caixa := AABB()
		var primeira := true
		for n in (c.modelo as Node).find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.mesh == null:
				continue
			malhas.append(mi)
			var cx := mi.global_transform * mi.mesh.get_aabb()
			caixa = cx if primeira else caixa.merge(cx)
			primeira = false
		if primeira:
			continue
		_acesos.append({"corpo": c.corpo, "caixa": caixa, "atraso": c.atraso, "vida": c.vida, "ligado": false, "t_ini": 0.0,
				"no": null, "planos": [], "sobre": null, "mat_sobre": null, "malhas": malhas, "w": maxf(caixa.size.x, caixa.size.z)})

func _coletar_chao() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i((centro * 100.0).round()))
	var raio := MeraRegras.C_RAIO
	for i in MeraRegras.INC_CHAO_FOCOS:
		var ang := rng.randf() * TAU
		var r := raio * sqrt(rng.randf()) * 0.88
		var p := centro + Vector3(cos(ang), 0.0, sin(ang)) * r
		_focos.append({"pos": p, "atraso": 0.5 + (raio - r) / MeraRegras.INC_VELOCIDADE * 0.7 + rng.randf() * 0.6,
				"vida": MeraRegras.C_DURACAO + 1.0 + rng.randf() * 2.0, "ligado": false, "t_ini": 0.0, "no": null, "plano": null})

# ============================================================ tempo
func _process(delta: float) -> void:
	t += delta
	for a: Dictionary in _acesos:
		if not a.ligado and t >= float(a.atraso):
			_acender(a)
		if a.ligado:
			_animar_peca(a)
	for f: Dictionary in _focos:
		if not f.ligado and t >= float(f.atraso):
			_acender_foco(f)
		if f.ligado:
			_animar_foco(f)
	if com_dano and t >= 0.11:
		_tique -= delta
		if _tique <= 0.0:
			_tique += MeraRegras.C_TIQUE
			_queimar_quem_esta_no_fogo(MeraRegras.C_TIQUE)
	_espalhar_blocos_de_fogo(delta)
	if t >= _fim:
		queue_free()

func _exit_tree() -> void:
	if _fogo != null:
		_fogo.devolver()
	# Cena trocada ou golpe cortado: o mapa nunca fica carbonizado de graça.
	for a: Dictionary in _acesos:
		_restaurar(a)
		if is_instance_valid(a.no):
			(a.no as Node).queue_free()
	for f: Dictionary in _focos:
		if is_instance_valid(f.no):
			(f.no as Node).queue_free()

# ============================================================ peça do mapa em chamas
func _acender(a: Dictionary) -> void:
	a.ligado = true
	a.t_ini = t
	if MeraVisual.headless():
		return
	var caixa: AABB = a.caixa
	var h := maxf(caixa.size.y, 0.4)
	var w: float = a.w
	var base := Vector3(caixa.get_center().x, caixa.position.y, caixa.get_center().z)
	var no := Node3D.new()
	get_tree().current_scene.add_child(no)
	no.global_position = base
	a.no = no
	# Chamas: uma na base e, em árvore alta, outra na copa — flipbook do Codex, com quadro defasado por peça.
	var alturas: Array = [0.22] if h < 3.0 else [0.2, 0.55]
	for k in alturas.size():
		var tam := clampf(minf(w, 2.6) * 0.9, 0.9, 2.4)
		var q := MeraVisual.plano(no, "mera_chama_flipbook_4x4_1024", Vector2(tam, tam * 1.25), Color(1, 0.85, 0.6, 0.92), true, 4)
		q.position.y = h * float(alturas[k]) + tam * 0.55
		q.position.x = (_tremor(str(a.corpo.name) + str(k)) - 0.5) * minf(w * 0.5, 1.2)
		a.planos.append(q)
	var b := MeraVisual.brasas(no, 14, minf(w * 0.4, 1.3), 1.6, 1.8, 0.0, 0.11)
	b.position.y = h * 0.5
	MeraVisual.marca(get_tree(), Vector3(base.x, base.y, base.z), clampf(w * 0.7, 0.8, 2.6), float(a.vida) + MeraRegras.INC_BRASA_APOS)
	MeraVisual.estouro(get_tree(), base + Vector3.UP * h * 0.4, 5, 0.5, 2.0)
	# Carbonização: sobreposição escura que cresce; só em malha sem sobreposição própria.
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.04, 0.025, 0.015, 0.0)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 1.0
	a.mat_sobre = mat
	for mi: MeshInstance3D in a.malhas:
		if is_instance_valid(mi) and mi.material_overlay == null:
			mi.material_overlay = mat
	a.sobre = true

func _animar_peca(a: Dictionary) -> void:
	var dur: float = a.vida
	var idade := t - float(a.t_ini)
	var viva := idade < dur
	if is_instance_valid(a.no):
		var no: Node3D = a.no
		var some := 1.0 - clampf((idade - (dur - 1.6)) / 1.6, 0.0, 1.0)
		no.visible = viva
		no.scale = Vector3.ONE * (0.35 + 0.65 * minf(idade / 0.8, 1.0)) * (0.35 + 0.65 * some)
		for k in a.planos.size():
			MeraVisual.quadro(a.planos[k], int(t * 18.0) + k * 5 + int(_tremor(str(a.corpo.name)) * 16.0))
	var mat := a.mat_sobre as StandardMaterial3D
	if mat != null:
		var carvao := minf(idade / 1.8, 1.0) * 0.72
		var volta := clampf((idade - dur - MeraRegras.INC_BRASA_APOS * 0.5) / (MeraRegras.INC_BRASA_APOS * 0.5), 0.0, 1.0)
		mat.albedo_color.a = carvao * (1.0 - volta)
		if idade >= dur + MeraRegras.INC_BRASA_APOS:
			_restaurar(a)
			if is_instance_valid(a.no):
				(a.no as Node).queue_free()
				a.no = null

func _restaurar(a: Dictionary) -> void:
	if a.sobre == null:
		return
	for mi: MeshInstance3D in a.malhas:
		if is_instance_valid(mi) and mi.material_overlay == a.mat_sobre:
			mi.material_overlay = null
	a.sobre = null
	a.mat_sobre = null

# ============================================================ chão do círculo
func _acender_foco(f: Dictionary) -> void:
	f.ligado = true
	f.t_ini = t
	if MeraVisual.headless():
		return
	var solo := MeraVisual.chao(get_tree(), f.pos, [dono.get_rid()] if is_instance_valid(dono) else [])
	var p: Vector3 = solo if solo != Vector3.INF else Vector3(f.pos.x, centro.y, f.pos.z)
	var no := Node3D.new()
	get_tree().current_scene.add_child(no)
	no.global_position = p
	f.no = no
	var tam := 1.3 + _tremor(str(f.pos)) * 0.9
	f.plano = MeraVisual.plano(no, "mera_chama_flipbook_4x4_1024", Vector2(tam, tam * 1.2), Color(1, 0.85, 0.6, 0.9), true, 4)
	f.plano.position.y = tam * 0.6
	var b := MeraVisual.brasas(no, 8, 0.5, 1.3, 1.4, 0.0, 0.1)
	b.position.y = 0.2
	MeraVisual.marca(get_tree(), p, 1.2 + _tremor(str(f.pos) + "m") * 0.8, float(f.vida) + 3.0)

func _animar_foco(f: Dictionary) -> void:
	if not is_instance_valid(f.no):
		return
	var idade := t - float(f.t_ini)
	var dur: float = f.vida
	var no: Node3D = f.no
	var some := 1.0 - clampf((idade - (dur - 1.2)) / 1.2, 0.0, 1.0)
	no.scale = Vector3.ONE * (0.3 + 0.7 * minf(idade / 0.7, 1.0)) * (0.3 + 0.7 * some)
	if f.plano != null:
		MeraVisual.quadro(f.plano, int(t * 20.0) + int(_tremor(str(f.pos)) * 16.0))
	if idade >= dur:
		no.queue_free()
		f.no = null

# ============================================================ dano constante (só servidor)
func _queimar_quem_esta_no_fogo(tique: float) -> void:
	if not is_instance_valid(dono):
		return
	var raio := MeraRegras.C_RAIO
	var muro_vivo := t <= MeraRegras.C_DURACAO
	for alvo in MaguAcerto.alvos(get_tree(), dono):
		var delta := alvo.global_position - centro
		delta.y = 0.0
		var dist := delta.length()
		var dps := 0.0
		var empurra := Vector3.ZERO
		if muro_vivo:
			if absf(dist - raio) <= MeraRegras.C_BANDA:
				dps = MeraRegras.C_DPS_MURO
				empurra = (-delta).normalized() * 4.0 + Vector3.UP * 1.0     # o muro segura a saída, sem travar o corpo
			elif dist < raio:
				dps = MeraRegras.C_DPS_CHAO
		if dps < MeraRegras.C_DPS_MATO and _perto_de_peca_acesa(alvo.global_position):
			dps = MeraRegras.C_DPS_MATO
		if dps < MeraRegras.C_DPS_BLOCO and _dentro_de_bloco_de_fogo(alvo.global_position):
			dps = MeraRegras.C_DPS_BLOCO                              # BLOCO de fogo da grade: dano constante a quem encosta
		if dps > 0.0:
			MeraEfeito.ferir(alvo, dps * tique, empurra, centro, dono, false)

func _perto_de_peca_acesa(p: Vector3) -> bool:
	for a: Dictionary in _acesos:
		if not a.ligado or t >= float(a.t_ini) + float(a.vida):
			continue
		var c: AABB = a.caixa
		var alcance := maxf(MeraRegras.INC_RAIO_DANO, float(a.w) * 0.5 + 0.8)
		if Vector2(p.x - c.get_center().x, p.z - c.get_center().z).length() <= alcance \
				and p.y >= c.position.y - 1.0 and p.y <= c.end.y + 1.0:
			return true
	return false


# ============================================================ blocos de fogo na grade voxel
func _preparar_blocos_de_fogo() -> void:
	var g := SunaAcerto.grade(get_tree(), centro)
	var id := BlocosExtras.id_de("fogo_vivo")
	if g == null or id == 0:
		return
	_fogo = TrocaDeChao.new(g, id)
	_fogo_colunas = TrocaDeChao.colunas(centro, MeraRegras.C_RAIO + MeraRegras.INC_BLOCOS_ALCANCE)
	_fogo.devolver_em(get_tree(), MeraRegras.C_DURACAO + MeraRegras.INC_BLOCOS_VIDA)
	_fim = maxf(_fim, MeraRegras.C_DURACAO + MeraRegras.INC_BLOCOS_VIDA + 0.2)

## A frente de fogo: enche o círculo logo (o muro acende o chão dentro) e se ESPALHA para fora a `INC_VELOCIDADE` m/s até `INC_BLOCOS_ALCANCE`.
func _espalhar_blocos_de_fogo(_dt: float) -> void:
	if _fogo == null or t > MeraRegras.C_DURACAO + 2.0:
		return
	var dentro := MeraRegras.C_RAIO * clampf((t - 0.15) / 0.6, 0.0, 1.0)
	var fora := maxf(0.0, t - 0.75) * MeraRegras.INC_VELOCIDADE
	_fogo_raio = minf(MeraRegras.C_RAIO + MeraRegras.INC_BLOCOS_ALCANCE, dentro + fora)
	while _fogo_prox < _fogo_colunas.size() and float(_fogo_colunas[_fogo_prox][0]) <= _fogo_raio:
		var c: Array = _fogo_colunas[_fogo_prox]
		_fogo_prox += 1
		if _fogo.quantas() >= MeraRegras.INC_BLOCOS_MAX or _tremor(str(c[1])) > MeraRegras.INC_BLOCOS_DENSIDADE:
			continue
		_fogo.por_sobre_o_topo(c[1])

## O alvo está dentro de algum bloco de fogo (caixa do bloco um pouco inflada)?
func _dentro_de_bloco_de_fogo(p: Vector3) -> bool:
	if _fogo == null:
		return false
	var b := GradeVoxel.BLOCO
	for c: Vector3i in _fogo.celulas():
		var m := (Vector3(c) + Vector3(0.5, 0.5, 0.5)) * b
		if absf(p.x - m.x) <= b * 0.5 + 0.35 and absf(p.z - m.z) <= b * 0.5 + 0.35 and p.y >= m.y - b * 0.5 - 1.7 and p.y <= m.y + b * 0.5 + 0.2:
			return true
	return false
