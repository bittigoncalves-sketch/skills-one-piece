extends Node
## CÉREBRO DE GOLPES DAS FERAS (23/12/2026): executa a tabela `GolpesDeFera` num `AnimalDaIlha`. Mesmo contrato do `CombateGorila` (`escolher`, `atualizar`,
## `locomocao`, `ativo`, `reagir_ao_golpe`, `morreu`, `reiniciar`), então a fera herda do Gorila-rei a cura fora de combate, o renascimento e a barra.
##
## Fases: mira (gira para o alvo, sem vermelho) → aviso (a área aparece e NÃO se move mais) → contatos → recuperação. A área travada é o que dá tempo de sair e
## o que deixa o co-op certo: o convidado recebe um evento só e vê o mesmo desenho. Só o anfitrião decide.
## GATILHO: fera que pedir mais de duas regras só dela ganha script próprio em vez de campo novo aqui.
const Golpes := preload("res://src/historia/bosses/feras/golpes_de_fera.gd")
const Aviso := preload("res://src/historia/bosses/gorila_rei/aviso_vermelho.gd")
const Executor := preload("res://src/historia/east_blue/executor_de_golpes_de_chefe.gd")
const GRAVIDADE := 32.0
const MIRA := 0.3
const SALTO := 0.25                     # s antes do contato em que o corpo avança (`avanca`)
const CombateGorila := preload("res://src/historia/bosses/gorila_rei/combate_gorila.gd")      # a regra de altura dos golpes de chão

var corpo: AnimalDaIlha
var tabela: Dictionary
var golpe := ""
var etapa := ""                         # mira | aviso | corrida | contatos | recuperacao
var t := 0.0
var furioso := false
var ultimo_acertou := false
var _dados: Dictionary = {}
var _duracao := 0.0
var _feitos := 0
var _pegos: Array[Node] = []          # corrida: cada um apanha uma vez
var _origem := Vector3.ZERO
var _direcao := Vector3.FORWARD
var _centro := Vector3.ZERO
var _alvo: Node3D
var _aviso: Node3D
var _extras: Array[Node3D] = []         # áreas a mais do mesmo golpe: os outros discos do bombardeio, o refúgio da nevasca
var _centros: Array[Vector3] = []
var _ap: AnimationPlayer
var _clipe := ""
var _recargas := {}
var _intervalo := 0.0
var _morto := false
var _rugir := false
var _anterior := ""
var _cast := 0
var _pausado := false
var _travado := 0.0
var _estava_em := Vector3.ZERO
var _ritmo := 1.0                      # velocidade do clipe em uso; a pausa por dano volta a ela
var _elos := 0                          # investidas já emendadas neste golpe (`elos`)
var _voo := 0.0                         # m que o `salta` percorre
static var _proximo_cast := 780000      # faixa própria (Gorila 700000+, Javali-Rei 740000+)


func _ready() -> void:
	tabela = Golpes.TABELA[corpo.especie]
	_aviso = Aviso.new()
	_aviso.name = "AvisoVermelho"
	add_child(_aviso)
	for filho in corpo._modelo.find_children("*", "AnimationPlayer", true, false):
		_ap = filho
		break
	if _ap != null:
		for nome in ["idle", "walk", "run"]:
			if _ap.has_animation(nome):
				_ap.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	corpo.animador.exclusivo = true
	corpo.set_meta(JogadorDoMod.META_NA_FAIXA, true)      # o dano da tabela já é o final (sem o ×1,5 de chefe): 25–35 dos 100, vezes o nível
	_tocar("idle")


func ativo() -> bool:
	return not golpe.is_empty()


func _e_servidor() -> bool:
	return not multiplayer.has_multiplayer_peer() or multiplayer.is_server()


func _frente() -> Vector3:
	return Vector3(sin(corpo._yaw), 0.0, cos(corpo._yaw))


func _tocar(nome: String, velocidade := 1.0, mistura := 0.15) -> void:
	if _ap == null or not _ap.has_animation(nome):
		return
	if _clipe == nome and _ap.is_playing() and absf(_ap.speed_scale - velocidade) < 0.01:
		return
	if _clipe != nome:
		_ap.play(nome, mistura)
	_clipe = nome
	_ritmo = velocidade
	_ap.speed_scale = velocidade


# ------------------------------------------------------------------ escolha
## Chamado pela perseguição do animal. Entre os golpes prontos que alcançam, evita repetir o último.
func escolher(quem: Node3D, d: float) -> void:
	if ativo() or _intervalo > 0.0 or _morto or not _e_servidor():
		return
	if _rugir:
		_rugir = false
		iniciar(str(tabela.furia.golpe), quem)
		return
	var prontos: Array[String] = []
	for nome: String in tabela.golpes:
		var g: Dictionary = tabela.golpes[nome]
		if d >= float(g.de) and d <= float(g.ate) and float(_recargas.get(nome, 0.0)) <= 0.0 and (furioso or not g.get("so_furia", false)):
			prontos.append(nome)
	if prontos.size() > 1:
		prontos.erase(_anterior)
	if not prontos.is_empty():
		iniciar(prontos.pick_random(), quem)


func iniciar(nome: String, quem: Node3D) -> void:
	_alvo = quem
	golpe = nome
	_anterior = nome
	_dados = tabela.golpes[nome]
	_duracao = Golpes.aviso_de(corpo.especie, nome, furioso)
	etapa = "mira"
	t = 0.0
	_feitos = 0
	_elos = 0
	_pegos.clear()
	ultimo_acertou = false
	corpo.estado = AnimalDaIlha.Estado.PERSEGUINDO


func _comecar_aviso() -> void:
	etapa = "aviso"
	t = 0.0
	_virar(1.0)
	_direcao = _frente()
	_origem = corpo.global_position if corpo.is_on_floor() else CombateGorila.chao_sob(corpo, corpo.global_position)      # descendo um degrau: o vermelho fica no chão
	_centro = _origem + _direcao * float(_dados.get("frente", 0.0))
	if _dados.get("no_alvo", false) and is_instance_valid(_alvo):
		_centro = CombateGorila.chao_sob(corpo, _alvo.global_position)      # o chão, não o meio do corpo do jogador (que pode estar pulando)
	if _dados.has("salta"):                                  # cai com o corpo sobre o vermelho, sem passar por cima do centro
		_voo = maxf(0.0, Vector2(_centro.x - _origem.x, _centro.z - _origem.z).length() - float(_dados.get("pousa", 0.0)))
	var raio := float(_dados.get("raio", 0.0))
	_aviso.vestir(Golpes.estilo_de(corpo.especie, golpe))
	match str(_dados.forma):
		"disco":
			_aviso.disco(_centro, raio)
		"anel":
			_aviso.anel(_centro, float(_dados.interno), raio)
		"cone":
			_aviso.cone(_origem, _direcao, raio, deg_to_rad(float(_dados.angulo) * 0.5))
		"xis":
			_aviso.xis(_centro, _direcao, float(_dados.comprimento), float(_dados.largura))
		"linha":
			_aviso.faixa(_origem, _origem + _direcao * float(_dados.comprimento), float(_dados.largura))
		"meia_lua":
			_aviso.meia_lua(_origem, _direcao, raio)
		"hexagono":
			_aviso.hexagono(_centro, raio)
		"discos":
			_abrir_discos(raio)
		"refugio":
			_abrir_refugio(raio)
	var fica := float(_dados.get("corre", (_dados.get("contatos", [0.0]) as Array)[-1]))
	_nas_areas(func(a: Node3D) -> void: EspelhoDeEntidades.difundir_desenho(a, _duracao, fica))
	_clipe = ""
	_tocar(str(_dados.clipe), float(_dados.impacto) / _duracao, 0.12)
	if _dados.get("cava", false):                            # some na areia: a poeira diz de onde ele saiu
		PoderVfx.solo(corpo, _origem, 3.2)
		_atravessar(true)
	if _dados.get("so_furia", false):
		EventosDaDawn.som(corpo, str(tabela.som), float(tabela.tom), 2.0)


## Área a mais do golpe em curso, com o mesmo tempo da principal.
func _extra(i: int, estilo: int, centro: Vector3, raio: float) -> void:
	while _extras.size() <= i:
		var a: Node3D = Aviso.new()
		a.name = "AvisoExtra%d" % _extras.size()
		add_child(a)
		_extras.append(a)
	_extras[i].vestir(estilo)
	_extras[i].disco(centro, raio)


## Um disco no alvo e dois ao lado, num ângulo sorteado: há sempre vão entre eles.
func _abrir_discos(raio: float) -> void:
	_centros = [_centro]
	_aviso.disco(_centro, raio)
	var lado := _direcao.rotated(Vector3.UP, randf_range(PI * 0.3, PI * 0.7)) * float(_dados.espaco)
	for s: float in [1.0, -1.0]:
		_centros.append(CombateGorila.chao_sob(corpo, _centro + lado * s + Vector3.UP * 1.5))
		_extra(_centros.size() - 2, _aviso.estilo, _centros[-1], raio)


## A arena inteira fere, menos o abrigo: a 6 m do alvo, para dar tempo de chegar, e dentro da área.
func _abrir_refugio(raio: float) -> void:
	_centro = _origem
	_aviso.disco(_centro, raio)
	var de := _alvo.global_position if is_instance_valid(_alvo) else _origem + _direcao * 6.0
	var ponto := de + Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * 6.0
	var para := Vector3(ponto.x - _origem.x, 0.0, ponto.z - _origem.z)
	para = (para.normalized() if para.length() > 0.5 else _direcao) * clampf(para.length(), float(tabela.hitbox.z) * 0.5 + float(_dados.abrigo) + 1.0, raio - float(_dados.abrigo) - 0.5)
	_centros = [CombateGorila.chao_sob(corpo, _origem + para + Vector3.UP * 1.5)]
	_extra(0, Aviso.estilo_de(Aviso.Nivel.PROTECAO, Aviso.Simbolo.ESCUDO), _centros[0], float(_dados.abrigo))


## Faz o mesmo em todas as áreas do golpe em curso.
func _nas_areas(fazer: Callable) -> void:
	for a: Node3D in [_aviso] + _extras:
		if is_instance_valid(a) and a.visible:
			fazer.call(a)


func _virar(peso: float) -> void:
	if not is_instance_valid(_alvo):
		return
	var para := _alvo.global_position - corpo.global_position
	para.y = 0.0
	if para.length() > 0.1:
		corpo._yaw = lerp_angle(corpo._yaw, atan2(para.x, para.z), clampf(peso, 0.0, 1.0))
		corpo._visual.rotation.y = corpo._yaw


# ------------------------------------------------------------------ quadro a quadro
## `true` = o golpe controla o corpo neste quadro.
func atualizar(delta: float) -> bool:
	if _morto or not _e_servidor():
		return false
	if not corpo.vivo():
		cancelar()
		return false
	if _pausado:
		_pausado = false
		_parar_clipe(false)
		_nas_areas(func(a: Node3D) -> void: EspelhoDeEntidades.difundir_pausa(corpo, a, false))
	for k in _recargas:
		_recargas[k] = maxf(0.0, float(_recargas[k]) - delta)
	_intervalo = maxf(0.0, _intervalo - delta)
	_conferir_furia()
	if golpe.is_empty():
		return false
	t += delta
	var anda := Vector3.ZERO
	match etapa:
		"mira":
			_virar(10.0 * delta)
			if t >= MIRA:
				_comecar_aviso()
		"aviso":
			_nas_areas(func(a: Node3D) -> void: a.preencher(t / _duracao))
			if _dados.has("salta") and t >= _duracao - float(_dados.salta):
				anda = _ate(_voo, _voo / float(_dados.salta))
			elif _dados.has("avanca") and t >= _duracao - SALTO:
				anda = _direcao * float(_dados.avanca) / SALTO
			if t >= _duracao:
				etapa = "corrida" if _dados.has("corre") else "contatos"
				if _dados.has("clipe_do_contato"):
					_tocar(str(_dados.clipe_do_contato), 1.0, 0.08)
		"corrida":
			var caminho := float(_dados.comprimento) - float(_dados.toque)
			var passo := caminho / float(_dados.corre)
			anda = _ate(caminho, passo)
			_contato(float(_dados.dano), corpo.global_position)
			var parede := _travou(passo, delta)
			if t >= _duracao + float(_dados.corre) or parede:
				anda = Vector3.ZERO
				if parede or not _emendar():
					_acabar_contatos()
		"recuperacao":
			if t >= float(_dados.recupera) * (0.8 if furioso else 1.0):
				_finalizar()
	if etapa == "contatos":
		var contatos: Array = _dados.get("contatos", [0.0])
		while _feitos < contatos.size() and t >= _duracao + float(contatos[_feitos]):
			_feitos += 1
			_contato(float(_dados.dano) / contatos.size())
		if _feitos >= contatos.size():
			_acabar_contatos()
	corpo.velocity = Vector3(anda.x, maxf(corpo.velocity.y - GRAVIDADE * delta, -30.0), anda.z)
	if anda != Vector3.ZERO:
		EscaladaDeMob.ajudar(corpo, delta)                    # degrau do relevo não para a corrida nem o salto (24/12/2026)
	corpo.move_and_slide()
	return true


## Velocidade para a frente até completar `caminho` m desde a origem: subir degrau adianta o corpo, e sem isto ele passava do fim da área (até 2,9 m).
func _ate(caminho: float, passo: float) -> Vector3:
	return _direcao * passo if (corpo.global_position - _origem).dot(_direcao) < caminho else Vector3.ZERO


## A corrida acaba quando ele encosta numa parede de verdade E deixa de avançar por `TRAVADO_POR`. Só o encosto não basta: a quina de um degrau também
## dá contato horizontal e ele passa por cima (24/12/2026). Segurado por um jogador ou pet, segue tentando.
const TRAVADO_POR := 0.15
func _travou(passo: float, delta: float) -> bool:
	var andou := (corpo.global_position - _estava_em).dot(_direcao)
	_estava_em = corpo.global_position
	if t <= _duracao + 0.1 or andou > passo * delta * 0.3 or not _encosta_em_parede():
		_travado = 0.0
		return false
	_travado += delta
	return _travado >= TRAVADO_POR


func _encosta_em_parede() -> bool:
	for i in corpo.get_slide_collision_count():
		var c := corpo.get_slide_collision(i)
		if not c.get_collider() is CharacterBody3D and c.get_normal().dot(_direcao) < -0.6:
			return true
	return false


## `elos`: a investida recomeça com mira e aviso próprios (`aviso_elo`). Bater na parede, o alvo morrer ou sair do covil encerra a sequência.
func _emendar() -> bool:
	if _elos >= int(_dados.get("elos", 0)) or not corpo._vivo_no(_alvo) or not corpo._dentro_da_area(_alvo.global_position, 0.0):
		return false
	_elos += 1
	_aviso.estourar()
	_pegos.clear()
	_duracao = maxf(float(_dados.aviso_elo), Golpes.AVISO_MINIMO)
	etapa = "mira"
	t = 0.0
	_tocar("walk", 1.6)                                    # gira pisando, sem correr no lugar
	return true


func _acabar_contatos() -> void:
	_nas_areas(func(a: Node3D) -> void: a.estourar())
	_recargas[golpe] = float(_dados.recarga) * (float(tabela.furia.recarga) if furioso else 1.0)
	etapa = "recuperacao"
	t = 0.0
	if _dados.has("clipe_depois"):
		_tocar(str(_dados.clipe_depois))


## Fração do dano que entra agora: o casco fechado protege; na recuperação ele está aberto.
func fator_recebido() -> float:
	return float(_dados.get("protege", 1.0)) if etapa in ["aviso", "contatos"] else 1.0


func _conferir_furia() -> void:
	if furioso or not tabela.has("furia") or corpo.health > corpo.max_health * float(tabela.furia.abaixo):
		return
	furioso = true
	_rugir = true
	_intervalo = 0.0


## A mesma geometria do desenho. Subir nas costas da fera não livra dos golpes em volta dela.
func dentro(p: Vector3) -> bool:
	var h: Vector3 = tabela.hitbox
	var montado := p.y > _origem.y and p.y < _origem.y + h.y + 2.0 and Vector2(p.x - _origem.x, p.z - _origem.z).length() < h.x * 0.6
	if montado and str(_dados.forma) == "disco" and _centro.is_equal_approx(_origem):
		return true
	if not CombateGorila.na_altura_do_golpe(p.y, _origem.y):
		return false
	match str(_dados.forma):
		"disco":
			return Aviso.dentro_disco(p, _centro, float(_dados.raio))
		"anel":
			return Aviso.dentro_anel(p, _centro, float(_dados.interno), float(_dados.raio))
		"cone":
			return Aviso.dentro_cone(p, _origem, _direcao, float(_dados.raio), deg_to_rad(float(_dados.angulo) * 0.5))
		"meia_lua":
			return Aviso.dentro_meia_lua(p, _origem, _direcao, float(_dados.raio))
		"hexagono":
			return Aviso.dentro_hexagono(p, _centro, float(_dados.raio))
		"discos":
			return _centros.any(func(c: Vector3) -> bool: return Aviso.dentro_disco(p, c, float(_dados.raio)))
		"refugio":
			return Aviso.dentro_disco(p, _centro, float(_dados.raio)) and not Aviso.dentro_disco(p, _centros[0], float(_dados.abrigo))
		"xis":
			return Aviso.dentro_xis(p, _centro, _direcao, float(_dados.comprimento), float(_dados.largura))
	return Aviso.dentro_faixa(p, _origem, _origem + _direcao * float(_dados.comprimento), float(_dados.largura))


## `correndo` = onde o corpo está na corrida: só fere, uma vez cada, quem está na faixa e já foi alcançado pela cabeça.
func _contato(dano: float, correndo := Vector3.INF) -> void:
	var corrida := correndo != Vector3.INF
	if not corrida:
		PoderVfx.tremor(corpo, 0.45)
		var onde := _centro if str(_dados.forma) in ["disco", "anel", "xis", "hexagono", "discos", "refugio"] else _origem + _direcao * 5.0
		PoderVfx.solo(corpo, onde, minf(float(_dados.get("raio", 3.0)), 5.0) * 0.7)
		if str(_dados.forma) == "discos":
			for c in _centros.slice(1):
				PoderVfx.solo(corpo, c, 2.4)
		if _dados.get("varre", false):                       # avalanche: o chão estoura ao longo da faixa inteira
			for k in range(1, int(float(_dados.comprimento) / 5.0)):
				PoderVfx.solo(corpo, _origem + _direcao * (5.0 * k + 4.0), 2.6)
	_proximo_cast += 1
	_cast = _proximo_cast
	var alvos: Array[Node] = corpo.get_tree().get_nodes_in_group("player")
	alvos.append_array(corpo.get_tree().get_nodes_in_group("pets_historia"))
	for n in alvos:
		var a := n as Node3D
		if a == null or not a.is_inside_tree() or not a.has_method("take_damage") or float(a.get("health") if a.get("health") != null else 1.0) <= 0.0:
			continue
		if not dentro(a.global_position) or (_dados.has("salta") and _parede_entre(a)):
			continue
		if corrida:
			var adiante := (a.global_position - correndo).dot(_direcao)
			if a in _pegos or adiante > float(_dados.toque) or adiante < -float(_dados.toque):
				continue
			_pegos.append(a)
			PoderVfx.tremor(corpo, 0.45)
		var para := a.global_position - corpo.global_position
		para.y = 0.0
		para = para.normalized() if para.length() > 0.1 else _direcao
		var d := dano * float(corpo.get_meta("fator_dano_nivel", 1.0)) / StatusDoJogador.ESCALA_DA_VIDA
		var antes: Variant = a.get("health")
		CombatResolver.aplicar(a, d, _cast, d, corpo.global_position, para * float(_dados.empurra) + Vector3.UP * float(_dados.get("sobe", 3.0)), 0.4, 0.0, false, null, corpo)
		ultimo_acertou = true
		if _dados.has("prende") and a.is_in_group("player") and antes != null and float(a.get("health")) < float(antes):
			_prender(a, float(_dados.prende))


## Salto barrado por parede ou coluna: quem está do outro lado não apanha (24/12/2026).
func _parede_entre(a: Node3D) -> bool:
	var de := corpo.global_position + Vector3.UP * 1.6
	var q := PhysicsRayQueryParameters3D.create(de, a.global_position + Vector3.UP * 0.6, 1, [corpo.get_rid()])
	for i in 6:
		var h := corpo.get_world_3d().direct_space_state.intersect_ray(q)
		if h.is_empty():
			return false
		if not h.collider is CharacterBody3D:
			return true
		q.exclude = q.exclude + [h.rid]
	return false


## A mesma prisão dos chefes humanos, com a mesma imunidade depois (`Executor.IMUNE_A_PRENDER`).
func _prender(a: Node3D, segundos: float) -> void:
	var quadro := Engine.get_physics_frames()
	if a.get_meta("is_frozen", false) or quadro < int(a.get_meta(Executor.LIVRE_PARA_PRENDER, 0)):
		return
	a.set_meta(Executor.LIVRE_PARA_PRENDER, quadro + ceili((segundos + Executor.IMUNE_A_PRENDER) * Engine.physics_ticks_per_second))
	if a.has_method("net_paralisar") and a.multiplayer.has_multiplayer_peer():
		a.rpc("net_paralisar", segundos)
	else:
		RecepcaoDeDano.paralisar_com_animacao(a, segundos)
	_intervalo = maxf(_intervalo, segundos + 0.5)            # não bate em quem está preso


## Enterrado, passa por baixo das pessoas; volta a colidir quando o golpe acaba.
var _atravessa: Array[Node] = []
func _atravessar(sim: bool) -> void:
	for n in _atravessa:
		if is_instance_valid(n):
			corpo.remove_collision_exception_with(n)
	_atravessa.clear()
	if sim:
		for g in ["player", "pets_historia"]:
			for n in corpo.get_tree().get_nodes_in_group(g):
				if n is PhysicsBody3D:
					corpo.add_collision_exception_with(n)
					_atravessa.append(n)


func _finalizar() -> void:
	_atravessar(false)
	golpe = ""
	etapa = ""
	_nas_areas(func(a: Node3D) -> void: a.esconder())
	_intervalo = maxf(_intervalo, float(tabela.intervalo) * (float(tabela.furia.recarga) if furioso else 1.0))
	_tocar("idle")


## `ReacaoDeGolpe.paralisar`: até retomar, `atualizar` não roda; o vermelho do convidado para junto.
func pausar() -> void:
	if ativo() and etapa != "recuperacao" and not _pausado:
		_pausado = true
		_parar_clipe(true)
		_nas_areas(func(a: Node3D) -> void: EspelhoDeEntidades.difundir_pausa(corpo, a, true))


## O gesto espera junto com o vermelho; senão a pata chega ao chão antes do dano.
func _parar_clipe(sim: bool) -> void:
	if _ap != null:
		_ap.speed_scale = 0.0 if sim else _ritmo


func cancelar() -> void:
	_atravessar(false)
	if _pausado:
		_parar_clipe(false)
	_pausado = false
	golpe = ""
	etapa = ""
	_nas_areas(func(a: Node3D) -> void: a.esconder())


# ------------------------------------------------------------------ fora do golpe
func locomocao() -> void:
	if ativo() or _morto or (_clipe == "damage" and _ap != null and _ap.is_playing()):
		return
	var v := Vector2(corpo.velocity.x, corpo.velocity.z).length()
	if v > 4.0:
		_tocar("run", clampf(v / 9.0, 0.7, 1.6))
	elif v > 0.4:
		_tocar("walk", clampf(v / 2.6, 0.6, 1.6))
	else:
		_tocar("idle")


func reagir_ao_golpe() -> void:
	if golpe.is_empty() and _clipe in ["idle", "walk"]:
		_tocar("damage", 1.0, 0.05)


func morreu() -> void:
	_morto = true
	cancelar()
	_tocar("death", 1.0, 0.1)


func reiniciar() -> void:
	_morto = false
	furioso = false
	_rugir = false
	_recargas.clear()
	_intervalo = 0.0
	cancelar()
	_clipe = ""
	_tocar("idle")
