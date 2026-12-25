class_name MissaoDoHiguma
extends Node
# ============================================================================
#  MISSÃO DO HIGUMA (Dawn Island, 03/12/2026 — pedido do dono; docs/DAWN_ISLAND_PLANO.md §7). O ORQUESTRADOR.
#  A Makino (Partys Bar) dá a missão `o_bandido_higuma`. Aceita → o marcador aponta a rua em frente ao bar → ao chegar lá:
#    CENA   o Higuma chega pela rua, entra no bar quebrando mesas e garrafas (estilhaços, estrondo, tremor) e chama o jogador para fora;
#    DUELO  frente a frente, uma pederneira cada. Aparece um Z enorme: N apertos (3–10, escondido) em 5 s (era 2 s até 03/12/2026); cada um treme a tela.
#           Z certo → câmera lenta e 1,5 s REAIS para clicar no Higuma (o 1º clique é o tiro). Regras: `RegrasDoDueloOeste`; tela: `HudDoDueloOeste`.
#    VITÓRIA o Higuma cai; `contar_abate("higuma")` → missão pronta → entregar à Makino.
#    DERROTA o Higuma atira; MORTE INSTANTÂNEA (sem a reanimação do coração) e renascer; o registro da missão é apagado: volta a "disponível".
#  POLÍTICA DE INTERRUPÇÃO: nada da cena é salvo. Fechar o jogo no meio deixa a missão aceita e a cena recomeça ao voltar ao ponto.
#  Tudo que muda o jogo inteiro (tempo, áudio, câmera, trava) é devolvido em `_encerrar`/`_exit_tree` (idempotentes).
#  Só o jogador local vive isto. GATILHO: co-op real → o duelo roda no cliente dono e o servidor valida o resultado.
# ============================================================================
const MISSAO := "o_bandido_higuma"
const ALVO := "higuma"
const MAKINO := "npc_makino"
const HIGUMA := "npc_higuma"
const MarcadorDeMissao := preload("res://src/ui/marcador_de_missao.gd")
const Missoes := preload("res://src/historia/missoes/missoes.gd")

const RAIO_DO_GATILHO := 14.0          # m do ponto do duelo
const FRENTE_DO_DUELO := 15.0          # m à frente da Makino (rua diante do bar)
const MEIA_DISTANCIA := 6.0            # cada duelista a 6 m do centro: 12 m entre eles
const TEMPO_DAS_INSTRUCOES := 4.5       # s reais do cartão "DUELO" antes de valer
const CAMERA_LENTA := 0.2
## Tiro da vitória (03/12/2026, pedido do dono): a bala voa em câmera lenta com a câmera colada nela; depois, a câmera foca a morte do Higuma.
const BALA_LENTA := 0.05               # Engine.time_scale durante o voo (o mundo quase parado)
const AUDIO_DA_BALA := 0.35
const TEMPO_DA_BALA := 1.6             # s REAIS do cano ao peito
const TEMPO_DA_MORTE := 3.4            # s reais com a câmera na queda antes de devolver o jogo
const ATRAS_DA_BALA := 1.1            # m: câmera atrás e ao lado da bala
const AO_LADO_DA_BALA := 0.3
const AUDIO_LENTO := 0.5
const POSE_COLDRE := {"UpperArm_R": Vector3(10, 0, 8), "ForeArm_R": Vector3(10, 0, 0)}
const POSE_MIRA := {"UpperArm_R": Vector3(88, 6, 0), "ForeArm_R": Vector3(0, 0, 0), "Torso": Vector3(0, 12, 0), "Head": Vector3(0, -10, 0)}
enum Etapa { OCIOSO, CENA, DUELO, DESFECHO }

var progressao: ProgressaoDoPersonagem
var hud: Node                          # HistoriaHud (sem citar o tipo: citar compila Player.gd antes dos autoloads nos testes)
var npcs: NpcsDaIlha
var jogador_de: Callable
var biblioteca: BibliotecaDeModelos
var escala_de_tempo := 1.0             # os testes encolhem as esperas da cena (nunca as regras do duelo)
var sorteio: RandomNumberGenerator = null   # testes injetam a semente (N de apertos)
var etapa := Etapa.OCIOSO
var regras: RegrasDoDueloOeste
var tela: HudDoDueloOeste
var higuma: NpcDaIlha
var resultado := ""                    # "vitoria" | "derrota" quando o duelo acaba (leitura/testes)

var _verificar_em := 0.0
var _ponto: Node3D                     # marcador do ponto do duelo (objetivo da missão)
var _camera: Camera3D
var _camera_antes: Camera3D
var _caps_antes := {}
var _imune_antes := false
var _mexeu_no_tempo := false
var _ultimo_us := 0
var _tremor := 0.0
var _arma_do_jogador: Node3D
var _arma_do_higuma: Node3D
var bala: Node3D                       # a bala da vitória enquanto voa (leitura/testes)
var _tentativa := 0                    # cada cena tem um número: esperas de uma cena abortada não continuam a seguinte


func _ready() -> void:
	name = "MissaoDoHiguma"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _exit_tree() -> void:
	_restaurar_tempo()


func _jogador() -> Node3D:
	return jogador_de.call() if jogador_de.is_valid() else null


func makino() -> NpcDaIlha:
	if npcs == null:
		return null
	for n in npcs.npcs:
		if is_instance_valid(n) and n.tipo == MAKINO:
			return n
	return null


## Geometria do duelo a partir da Makino (ela olha para fora do bar): centro na rua, lados ao longo da fachada.
func geometria() -> Dictionary:
	var m := makino()
	if m == null:
		return {}
	var frente := -m.global_basis.z
	frente.y = 0.0
	frente = frente.normalized()
	var lado := Vector3(-frente.z, 0.0, frente.x)
	var centro := m.global_position + frente * FRENTE_DO_DUELO
	return {"frente": frente, "lado": lado, "centro": _no_chao(centro),
		"porta": _no_chao(m.global_position + frente * 8.5), "dentro": m.global_position + frente * 3.2,
		"higuma": _no_chao(centro - lado * MEIA_DISTANCIA), "jogador": _no_chao(centro + lado * MEIA_DISTANCIA),
		"chegada_do_higuma": _no_chao(centro - lado * 22.0)}


func _no_chao(p: Vector3) -> Vector3:
	var mundo := get_viewport().world_3d if is_inside_tree() else null
	if mundo == null:
		return p
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 30.0, p + Vector3.DOWN * 30.0, 1)
	var hit := mundo.direct_space_state.intersect_ray(q)
	return hit["position"] if not hit.is_empty() else p


# ------------------------------------------------------------------ vigia (a cada 0,5 s)
func _process(delta: float) -> void:
	var agora := Time.get_ticks_usec()
	var real := (agora - _ultimo_us) / 1_000_000.0 if _ultimo_us > 0 else 0.0
	_ultimo_us = agora
	if etapa != Etapa.OCIOSO:
		_manter_trava()
		_tremer_camera(real)
	if etapa == Etapa.DUELO and regras != null and not regras.acabou():
		var fase_antes := regras.fase
		if regras.passar(real):
			_ao_esgotar(fase_antes)
		else:
			if regras.fase == RegrasDoDueloOeste.Fase.MIRA:
				_puxar_arma_do_higuma(regras.fracao())
			if is_instance_valid(tela):
				tela.tempo(1.0 - regras.fracao())
	_verificar_em -= delta
	if _verificar_em > 0.0 or progressao == null:
		return
	_verificar_em = 0.5
	var aceita := progressao.estado_da_missao(MISSAO) == Missoes.ACEITA
	_atualizar_ponto(aceita and etapa == Etapa.OCIOSO)
	if aceita and etapa == Etapa.OCIOSO and _perto_do_ponto():
		comecar()


func _atualizar_ponto(ligado: bool) -> void:
	var g := geometria() if ligado else {}
	if g.is_empty():
		if is_instance_valid(_ponto):
			MarcadorDeMissao.marcar(_ponto, MISSAO, 1.0, false)
		return
	if not is_instance_valid(_ponto):
		_ponto = Node3D.new()
		_ponto.name = "PontoDoDuelo"
		add_child(_ponto)
	_ponto.global_position = g["centro"]
	MarcadorDeMissao.marcar(_ponto, MISSAO, 1.2, true)


func _perto_do_ponto() -> bool:
	var j := _jogador()
	var g := geometria()
	if j == null or g.is_empty() or bool(j.get("morrendo")):
		return false
	var d: Vector3 = j.global_position - (g["centro"] as Vector3)
	return Vector2(d.x, d.z).length() <= RAIO_DO_GATILHO


# ------------------------------------------------------------------ a cena
## Começa a cena (o gatilho chama; testes também). Devolve false se não há onde (ilha sem a Makino).
func comecar() -> bool:
	var g := geometria()
	var j := _jogador()
	if g.is_empty() or j == null or etapa != Etapa.OCIOSO:
		return false
	_tentativa += 1
	var minha := _tentativa
	etapa = Etapa.CENA
	resultado = ""
	_atualizar_ponto(false)
	_preparar_jogador(j)
	if hud != null:
		hud.modo_cinema(true)
	_camera_antes = get_viewport().get_camera_3d()
	_camera = Camera3D.new()
	_camera.name = "CameraDoHiguma"
	_camera.fov = 55.0
	add_child(_camera)
	_camera.current = true
	var frente: Vector3 = g["frente"]
	var lado: Vector3 = g["lado"]
	_camera.global_position = (g["centro"] as Vector3) + lado * 4.0 + frente * 3.0 + Vector3.UP * 3.0
	_camera.look_at((g["porta"] as Vector3) + Vector3.UP * 1.5, Vector3.UP)
	j.global_position = (g["jogador"] as Vector3) + Vector3.UP * 0.1
	_virar_jogador(j, (g["porta"] as Vector3) - (g["jogador"] as Vector3))
	higuma = _criar_higuma(g["chegada_do_higuma"])
	_cena(g, minha)
	return true


## A sequência com esperas (corrotina; `comecar` não a espera). Cada espera confere se a cena ainda é a mesma.
func _cena(g: Dictionary, minha: int) -> void:
	var lado: Vector3 = g["lado"]
	await _esperar(0.3)
	if not _segue(minha): return
	higuma.correr_para(g["porta"], g["dentro"])
	await _ate(func() -> bool: return not is_instance_valid(higuma) or higuma.chegou(), 6.0)
	if not _segue(minha): return
	# Reação da Makino à chegada (03/12/2026, pedido do dono): susto, tenta acalmar, ele responde quebrando o bar.
	# A câmera corta para ela (de dentro do bar) e volta para a porta quando ele responde.
	var m := makino()
	var plano_da_porta := _camera.global_transform
	if m != null:
		_enquadrar_makino(m, g)
		m.falar("Ah...! É o Higuma, o bandido da montanha...")
	await _esperar(1.8)
	if not _segue(minha): return
	_camera.global_transform = plano_da_porta
	higuma.falar("Saiam da frente! Este bar agora é meu!")
	await _esperar(1.8)
	if not _segue(minha): return
	if m != null:
		_enquadrar_makino(m, g)
		m.falar("Por favor, não queremos confusão... Eu sirvo o que você quiser!")
	await _esperar(2.2)
	if not _segue(minha): return
	_camera.global_transform = plano_da_porta
	higuma.falar("Servir? Hah! Eu vou é servir a mim mesmo!")
	await _esperar(1.4)
	if not _segue(minha): return
	higuma.correr_para(g["dentro"])
	await _esperar(0.7)
	for k in 3:
		if not _segue(minha): return
		var onde: Vector3 = (g["dentro"] as Vector3) + lado * (k - 1) * 1.6 + Vector3.UP * 0.9
		_estilhacar(onde)
		if k == 1 and m != null:
			m.falar("Por favor, pare! Isto aqui é um bar!")
		await _esperar(0.55)
	if not _segue(minha): return
	if m != null:
		m.falar("Não! Alguém... alguém me ajude!")
	await _esperar(1.2)
	if not _segue(minha): return
	higuma.falar("Hah! E você aí fora? Quer bancar o herói?")
	await _esperar(1.5)
	if not _segue(minha): return
	higuma.correr_para(g["higuma"], g["jogador"])
	await _ate(func() -> bool: return not is_instance_valid(higuma) or higuma.chegou(), 6.0)
	if not _segue(minha): return
	higuma.posicionar_em(g["higuma"], g["jogador"])
	higuma.falar("Uma pederneira para cada um. Quem sacar primeiro, vive.")
	_comecar_o_duelo(g)
	await _esperar(0.6)
	if not _segue(minha): return
	# Indicação (03/12/2026): antes de valer, o jogador lê o que fazer, quanto tempo tem e o que acontece se falhar.
	tela.mostrar_instrucoes("DUELO", [
		"1.  Quando o Z gigante aparecer, aperte  Z  sem parar até sacar a pistola  (%d s)" % int(RegrasDoDueloOeste.TEMPO_DO_Z),
		"2.  O tempo desacelera:  CLIQUE no Higuma  antes que ele atire  (%s s)" % String.num(RegrasDoDueloOeste.TEMPO_DA_MIRA, 1).replace(".", ",")],
		"Demorou ou errou o tiro?  Morte na hora — a missão recomeça com a Makino.")
	await _esperar(TEMPO_DAS_INSTRUCOES)
	if not _segue(minha): return
	tela.esconder_instrucoes()
	tela.texto("Mão no coldre...")
	await _esperar(randf_range(0.8, 1.8))
	if not _segue(minha) or etapa != Etapa.DUELO: return
	regras = RegrasDoDueloOeste.new(sorteio)
	tela.texto("")
	tela.mostrar_z()
	tela.dica("APERTE  Z  SEM PARAR!")
	tela.tempo(1.0)


## Plano médio da Makino atrás do balcão: de frente, 2,6 m, na altura do rosto, um pouco de lado (a porta e o Higuma ao fundo, fora de foco).
func _enquadrar_makino(m: NpcDaIlha, g: Dictionary) -> void:
	if not is_instance_valid(_camera):
		return
	var frente: Vector3 = g["frente"]
	var lado: Vector3 = g["lado"]
	var rosto := m.global_position + Vector3.UP * 1.55 * EscalaDoJogador.escala()
	_camera.global_position = rosto + frente * 2.6 + lado * 0.9 + Vector3.UP * 0.1
	_camera.look_at(rosto + Vector3.DOWN * 0.15, Vector3.UP)


func _segue(minha: int) -> bool:
	return minha == _tentativa and etapa != Etapa.OCIOSO and is_instance_valid(higuma) and _jogador() != null


func _esperar(s: float) -> Signal:
	return get_tree().create_timer(s * escala_de_tempo, true, false, true).timeout


func _ate(condicao: Callable, limite: float) -> void:
	var fim := Time.get_ticks_msec() + int(limite * escala_de_tempo * 1000.0)
	while is_inside_tree() and not condicao.call() and Time.get_ticks_msec() < fim:
		await get_tree().process_frame


func _criar_higuma(onde: Vector3) -> NpcDaIlha:
	var h := NpcDaIlha.new()
	h.name = "Higuma"
	h.tipo = HIGUMA
	h.biblioteca = biblioteca
	h.position = onde
	var raiz := get_parent() if get_parent() is Node3D else get_tree().current_scene
	raiz.add_child(h)
	return h


func _virar_jogador(j: Node3D, direcao: Vector3) -> void:
	direcao.y = 0.0
	if direcao.length() < 0.01:
		return
	var yaw := atan2(-direcao.x, -direcao.z)
	if j.get("_yaw") != null:
		j.set("_yaw", yaw)
		if j.has_method("_update_pivot"):
			j.call("_update_pivot")
	var modelo: Variant = j.get("_char_model")
	if modelo is Node3D:
		(modelo as Node3D).rotation.y = yaw


# ------------------------------------------------------------------ o duelo
func _comecar_o_duelo(g: Dictionary) -> void:
	etapa = Etapa.DUELO
	var j := _jogador()
	j.global_position = (g["jogador"] as Vector3) + Vector3.UP * 0.1
	_virar_jogador(j, (g["higuma"] as Vector3) - (g["jogador"] as Vector3))
	j.set_meta("pose_de_skill", _radianos(POSE_COLDRE))
	_arma_do_jogador = PistolaDePederneira.empunhar(j.get("_char_model") as Node3D)
	var corpo_h := higuma.get("_corpo") as Node3D
	if corpo_h != null:
		corpo_h.set_meta("pose_de_skill", _radianos(POSE_COLDRE))
	var rig_h: Variant = higuma.get("_rig")
	_arma_do_higuma = PistolaDePederneira.empunhar(rig_h.modelo() if rig_h != null else null)
	# Câmera por cima do ombro direito do jogador, olhando o Higuma (a mira precisa dele inteiro na tela).
	var para_h: Vector3 = ((g["higuma"] as Vector3) - (g["jogador"] as Vector3)).normalized()
	var direita := para_h.cross(Vector3.UP).normalized()
	_camera.fov = 48.0
	_camera.global_position = (g["jogador"] as Vector3) - para_h * 2.8 + direita * 0.8 + Vector3.UP * 2.0
	_camera.look_at((g["higuma"] as Vector3) + Vector3.UP * 1.1, Vector3.UP)
	tela = HudDoDueloOeste.new()
	add_child(tela)
	tela.apertou_z.connect(_ao_apertar_z)
	tela.clicou.connect(_ao_clicar)


func _ao_apertar_z() -> void:
	if regras == null or etapa != Etapa.DUELO:
		return
	_tocar(SonsDoDueloOeste.pancada_do_z(), -2.0)
	_tremor = 1.0
	if regras.apertar_z():
		_comecar_a_mira()


func _comecar_a_mira() -> void:
	_mexeu_no_tempo = true
	Engine.time_scale = CAMERA_LENTA
	AudioServer.playback_speed_scale = AUDIO_LENTO
	var j := _jogador()
	if j != null:
		j.set_meta("pose_de_skill", _radianos(POSE_MIRA))
	tela.texto("ATIRE!")
	tela.mostrar_mira()
	tela.dica("CLIQUE NO HIGUMA!", Color(1.0, 0.55, 0.4))
	tela.tempo(1.0, Color(1.0, 0.55, 0.3))


## O Higuma ergue a arma ao longo da janela da mira (quando ela acaba, ele atira).
func _puxar_arma_do_higuma(k: float) -> void:
	var corpo_h := higuma.get("_corpo") as Node3D if is_instance_valid(higuma) else null
	if corpo_h == null:
		return
	var pose := {}
	for osso: String in POSE_MIRA:
		var de: Vector3 = POSE_COLDRE.get(osso, Vector3.ZERO)
		pose[osso] = de.lerp(POSE_MIRA[osso], smoothstep(0.0, 1.0, k)) * PI / 180.0
	corpo_h.set_meta("pose_de_skill", pose)


func _ao_clicar(onde: Vector2) -> void:
	if regras == null or regras.fase != RegrasDoDueloOeste.Fase.MIRA:
		return
	var acertou := clique_acerta(onde)
	regras.atirar(acertou)
	if acertou:
		_vitoria()
	else:
		_derrota()


## O clique acerta se cai no retângulo de tela do corpo do Higuma (pés até o topo da cabeça, 0,4 m para cada lado, +15 % de folga).
func clique_acerta(onde: Vector2) -> bool:
	if not is_instance_valid(higuma) or not is_instance_valid(_camera):
		return false
	var pes := higuma.global_position
	var topo := pes + Vector3.UP * NpcDaIlha.ALTURA * EscalaDoJogador.escala()
	if _camera.is_position_behind(pes) or _camera.is_position_behind(topo):
		return false
	var a := _camera.unproject_position(pes)
	var b := _camera.unproject_position(topo)
	var meia := (_camera.unproject_position(pes + _camera.global_basis.x * 0.4) - a).length() * 1.15
	var y0 := minf(a.y, b.y) - meia * 0.3
	var y1 := maxf(a.y, b.y) + meia * 0.3
	var xc := (a.x + b.x) * 0.5
	return onde.y >= y0 and onde.y <= y1 and absf(onde.x - xc) <= meia


func _ao_esgotar(fase_antes: RegrasDoDueloOeste.Fase) -> void:
	if fase_antes == RegrasDoDueloOeste.Fase.Z and is_instance_valid(higuma):
		_puxar_arma_do_higuma(1.0)            # Z lento: ele saca na hora
	_derrota()


# ------------------------------------------------------------------ desfecho
func _vitoria() -> void:
	etapa = Etapa.DESFECHO
	resultado = "vitoria"
	var minha := _tentativa
	tela.encerrar_entrada()
	tela.texto("")
	progressao.contar_abate(ALVO)             # o duelo já está decidido no clique: o progresso não depende da cinemática
	# 1) O tiro em câmera lenta, com a câmera seguindo a bala.
	var de := PistolaDePederneira.boca(_arma_do_jogador) if is_instance_valid(_arma_do_jogador) else _camera.global_position
	var alvo := higuma.global_position + Vector3.UP * 1.25 * EscalaDoJogador.escala()
	_clarao_da_boca(de)
	_tocar(SonsDoDueloOeste.tiro(), 0.0)
	_mexeu_no_tempo = true
	Engine.time_scale = BALA_LENTA
	AudioServer.playback_speed_scale = AUDIO_DA_BALA
	bala = _criar_bala()
	var dir := (alvo - de).normalized()
	var lado := dir.cross(Vector3.UP).normalized()
	_camera.fov = 42.0
	var tw := create_tween().set_ignore_time_scale(true)
	tw.tween_method(func(k: float) -> void:
		if not is_instance_valid(bala) or not is_instance_valid(_camera):
			return
		var p := de.lerp(alvo, k)
		bala.global_position = p
		bala.look_at(p + dir, Vector3.UP)
		bala.rotate_object_local(Vector3.FORWARD, k * TAU * 6.0)          # o giro da bala
		_camera.global_position = p - dir * ATRAS_DA_BALA + lado * AO_LADO_DA_BALA + Vector3.UP * 0.12
		_camera.look_at(p + dir * 0.8, Vector3.UP), 0.0, 1.0, TEMPO_DA_BALA * escala_de_tempo)
	await tw.finished
	if minha != _tentativa:
		return
	# 2) Impacto: o tempo volta, clarão, estilhaços, e a câmera corta para a morte do Higuma.
	if is_instance_valid(bala):
		bala.queue_free()
	bala = null
	_restaurar_tempo()
	tela.clarao(Color.WHITE, 0.35)
	_tremor = 1.0
	_impacto(alvo, dir)
	_camera_da_morte()
	var queda := _derrubar_higuma()
	if hud != null:
		hud.avisar("Higuma derrotado! Volte ao Partys Bar e fale com a Makino.")
	# A câmera fica na morte até ele estar no chão (+1,4 s): por relógio, um jogo lento cortava a queda no meio. Teto de segurança.
	# O teto conta no relógio do JOGO (o mesmo da animação), não no real: com quadros lentos o motor anda menos que o relógio da parede.
	var teto := get_tree().create_timer(TEMPO_DA_MORTE * 2.0 * escala_de_tempo, true, false, false)
	while queda != null and queda.is_valid() and queda.is_running() and teto.time_left > 0.0 and minha == _tentativa:
		await get_tree().process_frame
	if minha != _tentativa:
		return
	await _esperar(1.4)
	if minha != _tentativa:
		return
	var h := higuma
	_encerrar()
	if is_instance_valid(h):
		get_tree().create_timer(3.0).timeout.connect(h.queue_free)


func _derrota() -> void:
	etapa = Etapa.DESFECHO
	resultado = "derrota"
	if tela != null:
		tela.encerrar_entrada()
		tela.clarao(Color(0.8, 0.05, 0.02), 0.6, 0.6)
	_puxar_arma_do_higuma(1.0)
	var j := _jogador()
	if j != null:
		_disparo(_arma_do_higuma, j.global_position + Vector3.UP * 0.4)
	_restaurar_tempo()
	# A missão volta ao começo: o registro sai e a Makino a oferece de novo.
	if progressao != null and progressao.missoes.has(MISSAO):
		progressao.missoes.erase(MISSAO)
		progressao.mudou.emit()
	var h := higuma
	_encerrar()
	if is_instance_valid(h):
		h.falar("Lento demais, forasteiro.")
		get_tree().create_timer(4.0).timeout.connect(h.queue_free)
	if hud != null:
		hud.avisar("Você perdeu o duelo. Fale com a Makino para tentar de novo.")
	if j != null and j.has_method("die_and_respawn") and not bool(j.get("morrendo")):
		# Morte INSTANTÂNEA: pula a reanimação do coração só nesta chamada.
		var antes: Callable = j.get("ao_morrer")
		j.set("ao_morrer", Callable(MorteDoJogador, "iniciar"))
		j.call("die_and_respawn")
		j.set("ao_morrer", antes)


## A morte do Higuma, em três tempos (o corpo inteiro gira nos pés; os ossos fazem as poses): o tranco do tiro (tronco para trás, braços
## soltos, a pistola cai), dois passos cambaleando com a mão no peito, e a queda de costas.
const POSE_TRANCO := {"Torso": Vector3(-18, 0, 0), "Head": Vector3(-22, 0, 0), "UpperArm_R": Vector3(-25, 0, 35), "UpperArm_L": Vector3(-25, 0, -35)}
const POSE_MAO_NO_PEITO := {"Torso": Vector3(14, 0, 0), "Head": Vector3(18, 0, 0), "UpperArm_R": Vector3(55, 0, -30), "ForeArm_R": Vector3(80, 0, 0),
	"UpperArm_L": Vector3(-5, 0, -15)}
const POSE_CAIDO := {"Torso": Vector3(-10, 0, 0), "Head": Vector3(-25, 0, 10), "UpperArm_R": Vector3(-60, 0, 50), "UpperArm_L": Vector3(-60, 0, -50)}

func _derrubar_higuma() -> Tween:
	if not is_instance_valid(higuma):
		return null
	var n := higuma.get_node_or_null("Nome")
	if n != null:
		n.visible = false
	higuma.falar("Impossível... tão rápido...")
	var corpo_h := higuma.get("_corpo") as Node3D
	var tras := higuma.global_basis.z                    # a frente do NPC é −Z: o tiro o empurra para +Z
	tras.y = 0.0
	tras = tras.normalized()
	if is_instance_valid(_arma_do_higuma):
		_soltar_arma(_arma_do_higuma, tras)
		_arma_do_higuma = null
	var tw := higuma.create_tween()
	var p0 := higuma.global_position
	var pose := func(de: Dictionary, para: Dictionary, k: float) -> void:
		if corpo_h == null or not is_instance_valid(corpo_h):
			return
		var saida := {}
		for osso: String in para:
			saida[osso] = (de.get(osso, Vector3.ZERO) as Vector3).lerp(para[osso], k) * PI / 180.0
		for osso: String in de:
			if not saida.has(osso):
				saida[osso] = (de[osso] as Vector3).lerp(Vector3.ZERO, k) * PI / 180.0
		corpo_h.set_meta("pose_de_skill", saida)
	# tranco: 0,18 s, recua 0,5 m
	tw.tween_method(func(k: float) -> void: pose.call(POSE_MIRA, POSE_TRANCO, k), 0.0, 1.0, 0.18).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(higuma, "global_position", p0 + tras * 0.5, 0.18).set_ease(Tween.EASE_OUT)
	# cambaleia: mão no peito, dois passos curtos para trás, curvando
	tw.tween_method(func(k: float) -> void: pose.call(POSE_TRANCO, POSE_MAO_NO_PEITO, k), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(higuma, "global_position", p0 + tras * 1.1, 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(0.45)
	# queda de costas (gira nos pés), braços abertos
	var giro := higuma.rotation
	giro.x += deg_to_rad(86.0)
	tw.tween_method(func(k: float) -> void: pose.call(POSE_MAO_NO_PEITO, POSE_CAIDO, k), 0.0, 1.0, 0.6)
	tw.parallel().tween_property(higuma, "rotation", giro, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# o baque: poeira e tremor
	tw.tween_callback(func() -> void:
		_tremor = 0.6
		if is_instance_valid(higuma):
			_poeira(higuma.global_position + tras * 1.6))
	return tw


## A pistola do Higuma sai da mão e cai rodando.
func _soltar_arma(arma: Node3D, tras: Vector3) -> void:
	var t := arma.global_transform
	var raiz := get_parent() if get_parent() is Node3D else get_tree().current_scene
	arma.get_parent().remove_child(arma)
	raiz.add_child(arma)
	arma.global_transform = t
	var chao := _no_chao(t.origin)
	var tw := arma.create_tween()
	tw.tween_property(arma, "global_position", Vector3(t.origin.x, chao.y + 0.05, t.origin.z) - tras * 0.4, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(arma, "rotation", arma.rotation + Vector3(PI * 1.5, 0.0, PI * 0.5), 0.5)
	get_tree().create_timer(8.0).timeout.connect(arma.queue_free)


## Plano da morte: de lado (a queda aparece inteira), um pouco à frente do rosto, a 3,8 m; aproxima devagar.
func _camera_da_morte() -> void:
	if not is_instance_valid(_camera) or not is_instance_valid(higuma):
		return
	var frente := -higuma.global_basis.z
	frente.y = 0.0
	frente = frente.normalized()
	var lado := higuma.global_basis.x
	lado.y = 0.0
	lado = lado.normalized()
	var foco := higuma.global_position + frente * -0.9 + Vector3.UP * 0.8           # entre onde ele está e onde cai
	_camera.fov = 50.0
	_camera.global_position = foco + lado * 3.2 + frente * 2.4 + Vector3.UP * 1.2
	_camera.look_at(foco, Vector3.UP)
	var perto := foco + lado * 2.5 + frente * 1.9 + Vector3.UP * 0.9
	var tw := _camera.create_tween().set_ignore_time_scale(true)
	tw.tween_method(func(k: float) -> void:
		if is_instance_valid(_camera):
			_camera.global_position = _camera.global_position.lerp(perto, k * 0.08)
			_camera.look_at(foco + Vector3.DOWN * 0.5 * k, Vector3.UP), 0.0, 1.0, TEMPO_DA_MORTE * escala_de_tempo)


## Devolve TUDO: jogador, câmera, tempo, HUD. Idempotente.
func _encerrar() -> void:
	_restaurar_tempo()
	var j := _jogador()
	if j != null and is_instance_valid(j):
		j.set_meta("is_frozen", false)
		j.set_meta("em_cena", false)
		if j.has_meta("pose_de_skill"):
			j.remove_meta("pose_de_skill")
		if _imune_antes:
			j.set_meta("damage_immune", true)
		elif j.has_meta("damage_immune"):
			j.remove_meta("damage_immune")
		var c: Variant = j.get("capacidades")
		if c != null and not _caps_antes.is_empty():
			c.can_attack = bool(_caps_antes.get("can_attack", true))
			c.can_use_skills = bool(_caps_antes.get("can_use_skills", true))
			c.can_use_fruit = bool(_caps_antes.get("can_use_fruit", true))
	_caps_antes = {}
	_imune_antes = false
	if is_instance_valid(bala):
		bala.queue_free()
	bala = null
	if is_instance_valid(_arma_do_jogador):
		_arma_do_jogador.queue_free()
	_arma_do_jogador = null
	if is_instance_valid(tela):
		tela.queue_free()
	tela = null
	if is_instance_valid(_camera):
		_camera.queue_free()
	_camera = null
	if _camera_antes != null and is_instance_valid(_camera_antes):
		_camera_antes.current = true
	if hud != null:
		hud.modo_cinema(false)
	if resultado.is_empty() and is_instance_valid(higuma):
		higuma.queue_free()                   # cena abortada: ele some junto
	higuma = null if resultado.is_empty() else higuma
	regras = null
	etapa = Etapa.OCIOSO
	_tentativa += 1                            # esperas pendentes da cena encerrada não continuam


## Aborta a cena sem prêmio nem castigo (ilha descarregada, jogador morto por outra coisa, testes).
func abortar() -> void:
	if etapa != Etapa.OCIOSO:
		resultado = ""
		_encerrar()


func _restaurar_tempo() -> void:
	if _mexeu_no_tempo:
		_mexeu_no_tempo = false
		Engine.time_scale = 1.0
		AudioServer.playback_speed_scale = 1.0


# ------------------------------------------------------------------ trava (como na Alvida)
func _preparar_jogador(j: Node3D) -> void:
	j.set_meta("em_cena", true)
	j.set_meta("is_frozen", true)
	j.set("velocity", Vector3.ZERO)
	_imune_antes = bool(j.get_meta("damage_immune", false))
	j.set_meta("damage_immune", true)
	var c: Variant = j.get("capacidades")
	if c != null:
		_caps_antes = {"can_attack": c.can_attack, "can_use_skills": c.can_use_skills, "can_use_fruit": c.can_use_fruit}


## `ModoHistoria.aplicar_progressao` troca `capacidades` a cada `progressao.mudou`: a trava é reaplicada todo quadro.
func _manter_trava() -> void:
	var j := _jogador()
	if j == null or not is_instance_valid(j):
		abortar()
		return
	var c: Variant = j.get("capacidades")
	if c != null:
		c.can_attack = false
		c.can_use_skills = false
		c.can_use_fruit = false
	j.set_meta("damage_immune", true)
	j.set_meta("is_frozen", true)


# ------------------------------------------------------------------ efeitos
func _tremer_camera(real: float) -> void:
	if not is_instance_valid(_camera):
		return
	_tremor = maxf(_tremor - real * 4.0, 0.0)
	_camera.h_offset = randf_range(-1.0, 1.0) * 0.12 * _tremor
	_camera.v_offset = randf_range(-1.0, 1.0) * 0.09 * _tremor


func _tocar(stream: AudioStream, volume_db := 0.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = volume_db
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


## Mesas e garrafas voando: cubos de madeira e vidro com impulso, sem colidir com ninguém (só com o chão), somem em 4 s.
func _estilhacar(onde: Vector3) -> void:
	_tocar(SonsDoDueloOeste.estilhaco(), -1.0)
	_tremor = 0.8
	var raiz := get_parent() if get_parent() is Node3D else get_tree().current_scene
	var cores := [Color(0.45, 0.28, 0.14), Color(0.36, 0.2, 0.1), Color(0.3, 0.55, 0.3, 0.8), Color(0.85, 0.9, 0.95, 0.7)]
	for k in 14:
		var c := RigidBody3D.new()
		c.collision_layer = 0
		c.collision_mask = 1
		var lado := randf_range(0.08, 0.22)
		var forma := CollisionShape3D.new()
		var caixa := BoxShape3D.new()
		caixa.size = Vector3.ONE * lado
		forma.shape = caixa
		c.add_child(forma)
		var malha := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3.ONE * lado
		var mat := StandardMaterial3D.new()
		mat.albedo_color = cores[k % cores.size()]
		if mat.albedo_color.a < 1.0:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bm.material = mat
		malha.mesh = bm
		c.add_child(malha)
		raiz.add_child(c)
		c.global_position = onde + Vector3(randf_range(-0.4, 0.4), randf_range(0.0, 0.4), randf_range(-0.4, 0.4))
		c.apply_central_impulse(Vector3(randf_range(-1, 1), randf_range(0.8, 2.0), randf_range(-1, 1)) * lado * 9.0)
		c.angular_velocity = Vector3(randf_range(-9, 9), randf_range(-9, 9), randf_range(-9, 9))
		get_tree().create_timer(4.0).timeout.connect(c.queue_free)


## A bala de chumbo da pederneira: esfera achatada escura com um rastro claro curto atrás (o rastro é o que se lê na tela).
func _criar_bala() -> Node3D:
	var raiz := get_parent() if get_parent() is Node3D else get_tree().current_scene
	var b := Node3D.new()
	b.name = "BalaDoDuelo"
	var nucleo := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 0.035
	esfera.height = 0.06
	var chumbo := StandardMaterial3D.new()
	chumbo.albedo_color = Color(0.32, 0.33, 0.36)
	chumbo.metallic = 0.8
	chumbo.roughness = 0.35
	esfera.material = chumbo
	nucleo.mesh = esfera
	b.add_child(nucleo)
	var rastro := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(0.018, 0.018, 0.22)
	var fogo := StandardMaterial3D.new()
	fogo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fogo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fogo.albedo_color = Color(1.0, 0.85, 0.5, 0.55)
	caixa.material = fogo
	rastro.mesh = caixa
	rastro.position = Vector3(0, 0, 0.13)          # atrás (a bala olha para −Z)
	b.add_child(rastro)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.7, 0.35)
	luz.light_energy = 1.2
	luz.omni_range = 1.2
	b.add_child(luz)
	raiz.add_child(b)
	return b


func _clarao_da_boca(de: Vector3) -> void:
	var raiz := get_parent() if get_parent() is Node3D else get_tree().current_scene
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.75, 0.35)
	luz.light_energy = 6.0
	luz.omni_range = 5.0
	raiz.add_child(luz)
	luz.global_position = de
	get_tree().create_timer(0.25, true, false, true).timeout.connect(luz.queue_free)


## Acerto no peito: cubinhos vermelho-escuros e lascas do casaco espirram para trás.
func _impacto(onde: Vector3, dir: Vector3) -> void:
	_tocar(SonsDoDueloOeste.estilhaco(), -8.0)
	_cubos(onde, dir * 2.2 + Vector3.UP * 0.6, [Color(0.45, 0.04, 0.04), Color(0.3, 0.02, 0.02), Color(0.46, 0.13, 0.15)], 10, 0.05)


func _poeira(onde: Vector3) -> void:
	_cubos(onde + Vector3.UP * 0.1, Vector3.UP * 1.2, [Color(0.6, 0.52, 0.4, 0.8), Color(0.5, 0.44, 0.34, 0.8)], 12, 0.12)


func _cubos(onde: Vector3, impulso: Vector3, cores: Array, quantos: int, lado: float) -> void:
	var raiz := get_parent() if get_parent() is Node3D else get_tree().current_scene
	for k in quantos:
		var c := RigidBody3D.new()
		c.collision_layer = 0
		c.collision_mask = 1
		var forma := CollisionShape3D.new()
		var caixa := BoxShape3D.new()
		var l := lado * randf_range(0.6, 1.3)
		caixa.size = Vector3.ONE * l
		forma.shape = caixa
		c.add_child(forma)
		var malha := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3.ONE * l
		var mat := StandardMaterial3D.new()
		mat.albedo_color = cores[k % cores.size()]
		if mat.albedo_color.a < 1.0:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bm.material = mat
		malha.mesh = bm
		c.add_child(malha)
		raiz.add_child(c)
		c.global_position = onde + Vector3(randf_range(-0.15, 0.15), randf_range(-0.1, 0.1), randf_range(-0.15, 0.15))
		c.linear_velocity = impulso + Vector3(randf_range(-1, 1), randf_range(0, 1), randf_range(-1, 1)) * 1.2
		c.angular_velocity = Vector3(randf_range(-9, 9), randf_range(-9, 9), randf_range(-9, 9))
		get_tree().create_timer(2.5).timeout.connect(c.queue_free)


## Tiro: estampido, clarão na boca e um risco de fogo até o alvo.
func _disparo(arma: Node3D, alvo: Vector3) -> void:
	_tocar(SonsDoDueloOeste.tiro(), 0.0)
	_tremor = 1.0
	var de := PistolaDePederneira.boca(arma) if is_instance_valid(arma) else alvo
	var raiz := get_parent() if get_parent() is Node3D else get_tree().current_scene
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.75, 0.35)
	luz.light_energy = 6.0
	luz.omni_range = 5.0
	raiz.add_child(luz)
	luz.global_position = de
	var risco := MeshInstance3D.new()
	var bm := BoxMesh.new()
	var comprimento := maxf(de.distance_to(alvo), 0.1)
	bm.size = Vector3(0.03, 0.03, comprimento)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.85, 0.45)
	bm.material = mat
	risco.mesh = bm
	raiz.add_child(risco)
	risco.global_position = (de + alvo) * 0.5
	if comprimento > 0.11:
		risco.look_at(alvo, Vector3.UP)
	for no: Node in [luz, risco]:
		get_tree().create_timer(0.12, true, false, true).timeout.connect(no.queue_free)


static func _radianos(pose: Dictionary) -> Dictionary:
	var saida := {}
	for osso: String in pose:
		saida[osso] = (pose[osso] as Vector3) * PI / 180.0
	return saida
