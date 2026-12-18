class_name MecanicaDaLogia
extends RefCounted
## Mecânica ÚNICA de cada logia refeita (02/12/2026, meta "inserir mecânicas únicas"). Um só gancho — `ao_ferir`, chamado por
## `MundoMinePiece.ataque_em_area` depois de cada dano — e três identidades diferentes, todas por ALVO e que se desfazem sozinhas:
##  • GORO — SOBRECARGA: cada acerto empilha carga estática; no 4º a carga DESCARREGA (dano seco + arco para quem está perto + faíscas).
##    A passiva declarada "Sobrecarga Voltaica" (volt meter) nunca existiu: nasce aqui como a pilha do alvo.
##  • PIKA — OFUSCAR: o 1º acerto marca o alvo; cada acerto seguinte, enquanto a marca vive, solta um ECO de luz (+20 % do dano).
##    Recompensa o golpe que acerta em sequência (laser + chute, rajada), não o que espera a recarga.
##  • MOKU — SUFOCAR: cada acerto adensa a fumaça no alvo; no 3º ele é ENVOLTO e fica preso por 1,2 s (com recarga de 4 s por alvo:
##    nunca vira prisão eterna). Combina com o campo do White Out e com o tornado.
## Só o servidor fere (quem chama já é o servidor). O eco/descarga NÃO empilha de novo (usam `CombatResolver` direto).
const META := "_pilha_logia"
const VALE_S := 6.0                 # sem acertar por tanto tempo, a pilha some
const GORO := "goro_goro_mine_piece"
const PIKA := "pika_pika_mine_piece"
const MOKU := "moku_moku_mine_piece"
const GORO_PILHA := 4
const GORO_DESCARGA := 40.0         # dano final no alvo (escala da história, mesmo número de HP que o resto)
const GORO_ARCO := 0.5              # fração para cada outro alvo a até GORO_RAIO
const GORO_RAIO := 3.5
const GORO_RECARGA_S := 2.5         # por alvo: o Sango (vários raios por tick) enchia a pilha toda hora; 2,5 s de intervalo entre descargas
const PIKA_ECO := 0.2
const PIKA_MARCA_S := 4.0
const MOKU_PILHA := 3
const MOKU_PRESO_S := 1.2
const MOKU_RECARGA_S := 4.0

static func fruta_de(ator: Node) -> String:
	if ator == null or not is_instance_valid(ator):
		return ""
	var f = ator.get("current_fruit_id")
	return str(f) if f != null else ""

## `dano` = o que o golpe acabou de tirar (escala final); `onde` = centro do golpe.
static func ao_ferir(ator: Node3D, alvo: Node3D, dano: float, onde: Vector3) -> void:
	var fruta := fruta_de(ator)
	if fruta != GORO and fruta != PIKA and fruta != MOKU:
		return
	if not is_instance_valid(alvo) or dano <= 0.0:
		return
	var agora := Time.get_ticks_msec()
	var pilhas: Dictionary = alvo.get_meta(META, {})
	var p: Dictionary = pilhas.get(fruta, {"n": 0, "t": 0, "livre": 0})
	if agora - int(p.t) > int(VALE_S * 1000.0) and fruta != PIKA:
		p.n = 0
	match fruta:
		GORO:
			p.n = int(p.n) + 1
			p.t = agora
			if int(p.n) >= GORO_PILHA and agora >= int(p.livre):
				p.n = 0
				p.livre = agora + int(GORO_RECARGA_S * 1000.0)
				_descarregar(ator, alvo)
			elif int(p.n) >= GORO_PILHA:
				p.n = GORO_PILHA - 1          # carregado e esperando: "quase" até a recarga acabar
		PIKA:
			var viva := agora - int(p.t) <= int(PIKA_MARCA_S * 1000.0) and int(p.n) > 0
			p.n = 1
			p.t = agora
			if viva:
				_eco(ator, alvo, dano * PIKA_ECO)
		MOKU:
			p.n = int(p.n) + 1
			p.t = agora
			if int(p.n) >= MOKU_PILHA and agora >= int(p.livre):
				p.n = 0
				p.livre = agora + int((MOKU_PRESO_S + MOKU_RECARGA_S) * 1000.0)
				ImobilizacaoMinePiece.aplicar(alvo, MOKU_PRESO_S, "moku_sufocar")
				var cp := alvo.global_position + Vector3.UP * 0.9
				apresentar(alvo, TIPO_FUMACA, cp, 0, PackedVector3Array())
				_replicar(ator, TIPO_FUMACA, cp, 0, PackedVector3Array())
			elif int(p.n) >= MOKU_PILHA:
				p.n = MOKU_PILHA - 1          # em recarga: a fumaça não passa de "quase"
	pilhas[fruta] = p
	alvo.set_meta(META, pilhas)
	_indicador(alvo, fruta, int(p.n))
	_replicar(ator, TIPO_PILHA, alvo.global_position, int(p.n), PackedVector3Array([Vector3(float(FRUTAS.find(fruta)), 0, 0)]))

const COR := {GORO: Color(0.6, 0.85, 1.0), PIKA: Color(1.0, 0.9, 0.45), MOKU: Color(0.92, 0.94, 0.97)}
const MAXIMO := {GORO: GORO_PILHA, PIKA: 1, MOKU: MOKU_PILHA}

## Indicador NO MUNDO sobre a cabeça do alvo (sem ícone novo no StatusFX): uma esfera por carga da pilha, acesa até `n` e apagada no
## resto; some sozinho quando a pilha vence. Só desenha com janela (nenhum nó em headless). Host-only, como todo VFX das logias.
static func _indicador(alvo: Node3D, fruta: String, n: int) -> void:
	if DisplayServer.get_name() == "headless" or not alvo.is_inside_tree():
		return
	var no := alvo.get_node_or_null("IndicadorLogia") as Node3D
	if n <= 0:
		if no != null:
			no.queue_free()
		return
	if no == null:
		no = Node3D.new()
		no.name = "IndicadorLogia"
		alvo.add_child(no)
		no.position = Vector3(0.0, 2.4, 0.0)
	for f in no.get_children():
		f.queue_free()
	_esferas(no, fruta, n)
	var vale := PIKA_MARCA_S if fruta == PIKA else VALE_S
	var fim := Time.get_ticks_msec() + int(vale * 1000.0)
	no.set_meta("fim", fim)
	alvo.get_tree().create_timer(vale + 0.1).timeout.connect(func() -> void:
		if is_instance_valid(no) and Time.get_ticks_msec() >= int(no.get_meta("fim", 0)):
			no.queue_free())

static func _esferas(no: Node3D, fruta: String, n: int) -> void:
	var total: int = MAXIMO[fruta]
	for i in total:
		var esfera := SphereMesh.new()
		esfera.radius = 0.15      # medição visual (02/12/2026): com 0,08 a esfera tinha ~6 px a 5 m e não lia
		esfera.height = 0.30
		esfera.radial_segments = 8
		esfera.rings = 4
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.no_depth_test = true      # o jogador precisa ler a pilha mesmo com o alvo na frente
		var cor: Color = COR[fruta]
		mat.albedo_color = Color(cor.r, cor.g, cor.b, 1.0 if i < n else 0.22)
		var mi := MeshInstance3D.new()
		mi.mesh = esfera
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position.x = (float(i) - float(total - 1) * 0.5) * 0.42
		no.add_child(mi)

## No CLIENTE o alvo pode não ter o mesmo nó: o indicador fica solto no mundo, na posição do acerto, e é substituído por outro da mesma
## fruta a menos de 1,5 m (some sozinho quando a pilha vence). Não acompanha o alvo que se move — limite aceito (GATILHO: playtest
## em co-op achar o indicador "parado" → replicar o caminho do nó do alvo).
static func _indicador_flutuante(ref: Node, fruta: String, n: int, pos: Vector3) -> void:
	var raiz: Node = ref.get_tree().current_scene
	if raiz == null:
		return
	# Grupo + meta em vez de nome: o nome do nó que acabou de levar queue_free() ainda existe e o novo viraria "@Node3D@N".
	for velho in raiz.get_tree().get_nodes_in_group("indicador_logia"):
		if velho.get_meta("fruta", "") == fruta and not velho.is_queued_for_deletion() \
				and (velho as Node3D).global_position.distance_to(pos + Vector3(0, 1.5, 0)) < 1.5:
			velho.queue_free()
	if n <= 0:
		return
	var suporte := Node3D.new()
	suporte.add_to_group("indicador_logia")
	suporte.set_meta("fruta", fruta)
	raiz.add_child(suporte)
	suporte.global_position = pos + Vector3(0, 1.5, 0)
	_esferas(suporte, fruta, n)
	var vale := PIKA_MARCA_S if fruta == PIKA else VALE_S
	ref.get_tree().create_timer(vale + 0.1).timeout.connect(func() -> void:
		if is_instance_valid(suporte):
			suporte.queue_free())

## Pilha atual do alvo (teste e HUD de depuração).
static func pilha(alvo: Node, fruta: String) -> int:
	var pilhas: Dictionary = alvo.get_meta(META, {})
	return int(pilhas.get(fruta, {}).get("n", 0))

static func _descarregar(ator: Node3D, alvo: Node3D) -> void:
	var centro := alvo.global_position + Vector3.UP * 0.9
	_aplicar(ator, alvo, GORO_DESCARGA, centro, Vector3.UP * 1.5)
	var arcos := PackedVector3Array()
	for outro in AlvosDeGolpe.todos(ator.get_tree()):
		if outro == alvo or not (outro is Node3D) or not MundoMinePiece.atacavel(ator, outro):
			continue
		if (outro as Node3D).global_position.distance_to(alvo.global_position) > GORO_RAIO:
			continue
		arcos.append((outro as Node3D).global_position + Vector3.UP * 0.9)
		_aplicar(ator, outro, GORO_DESCARGA * GORO_ARCO, centro, Vector3.UP)
	apresentar(alvo, TIPO_DESCARGA, centro, 0, arcos)
	_replicar(ator, TIPO_DESCARGA, centro, 0, arcos)

# ------------------------------------------------------------------ apresentação (host e clientes)
const TIPO_DESCARGA := 0
const TIPO_FUMACA := 1
const TIPO_ECO := 2
const TIPO_PILHA := 3
const FRUTAS := [GORO, PIKA, MOKU]

## Só desenha (sem dano, sem estado): roda no host e, por RPC, nos clientes (`FrutaMinePiece._logia_visual`). `extras` = pontas dos arcos (descarga);
## para TIPO_PILHA `n` = cargas acesas e `extras[0].x` = índice da fruta (0 Goro, 1 Pika, 2 Moku).
static func apresentar(ref: Node, tipo: int, pos: Vector3, n: int, extras: PackedVector3Array) -> void:
	if ref == null or not is_instance_valid(ref) or not ref.is_inside_tree():
		return
	match tipo:
		TIPO_DESCARGA:
			_tela(ref, Color(0.72, 0.9, 1.0), 0.5, 14.0, pos)
			VfxGoroMinePiece.clarao(ref, pos, 1.6, 0.18)
			VfxGoroMinePiece.faiscas(ref, pos, 18, 1.4, 4.0)
			for fim in extras:
				VfxGoroMinePiece.relampago(ref, VfxGoroMinePiece.zigue_zague(pos, fim, 0.35, 6))
		TIPO_FUMACA:
			VfxGoroMinePiece.fumaca(ref, pos, 18, 0.9, 1.4)
			var eu := ref.get_tree().get_first_node_in_group("player") as Node3D
			if eu != null and eu.global_position.distance_to(pos) < 1.8:
				_tela(ref, Color(0.93, 0.95, 0.98), 0.45, 99.0, pos)      # quem é envolto ENXERGA a fumaça fechar
		TIPO_ECO:
			VfxFrutaMinePiece.onda_de_choque(ref, pos, 0.9, Color(1.0, 0.95, 0.6), 0.25)
		TIPO_PILHA:
			_indicador_flutuante(ref, FRUTAS[clampi(int(extras[0].x), 0, 2)], n, pos)

## Replica a apresentação para os outros peers (o VFX das logias nasce no servidor).
static func _replicar(ator: Node, tipo: int, pos: Vector3, n: int, extras: PackedVector3Array) -> void:
	var ctl := ator.get_node_or_null("FrutaMinePiece") if ator != null and is_instance_valid(ator) else null
	if ctl != null and ctl.has_method("mostrar_logia"):
		ctl.mostrar_logia(tipo, pos, n, extras)

## Camada 2D por cima do 3D (02/12/2026, meta "sobreposição de efeitos 2D e 3D"): flash de tela (`ScreenFX.flash`) para o jogador LOCAL,
## mais forte quanto mais perto de `onde` (nada além de `alcance` m). O efeito 3D (arco, fumaça) e o véu 2D contam a mesma história:
## o 3D diz ONDE, o 2D diz que foi PERTO. Inerte em headless e sem ScreenFX.
static func _tela(ref: Node, cor: Color, forca: float, alcance: float, onde: Vector3) -> void:
	if DisplayServer.get_name() == "headless" or ref == null or not ref.is_inside_tree():
		return
	var fx: Node = ref.get_tree().root.get_node_or_null("ScreenFX")
	var eu := ref.get_tree().get_first_node_in_group("player") as Node3D
	if fx == null or eu == null or not fx.has_method("flash"):
		return
	var d := eu.global_position.distance_to(onde)
	var f := clampf(forca * (1.0 - d / alcance), 0.0, forca)
	if f > 0.02:
		fx.flash(cor, f)

static func _eco(ator: Node3D, alvo: Node3D, dano: float) -> void:
	if dano <= 0.0:
		return
	var cp := alvo.global_position + Vector3.UP * 0.9
	apresentar(alvo, TIPO_ECO, cp, 0, PackedVector3Array())
	_replicar(ator, TIPO_ECO, cp, 0, PackedVector3Array())
	_aplicar(ator, alvo, dano, alvo.global_position, Vector3.ZERO)

static func _aplicar(ator: Node3D, alvo: Node, dano: float, de: Vector3, empurrao: Vector3) -> void:
	CombatResolver.aplicar(alvo, dano * FatorDeTecnica.de(ator), 0, 0.0, de, empurrao, 0.1, 0.0, false, null, ator)      # técnica acompanha o nível (09/12/2026)
