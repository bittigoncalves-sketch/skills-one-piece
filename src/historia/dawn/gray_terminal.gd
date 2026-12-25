class_name GrayTerminal
extends Node3D
# ============================================================================
#  GRAY TERMINAL (Dawn, 04/12/2026; docs/DAWN_O_QUE_FALTA.md, bloco 2). Dois acontecimentos do lixão fora do muro de Goa:
#
#  O BANDO DO BLUEJAM (cap. 583–584) — missão `o_bando_do_bluejam` (Dadan): aceita e com o jogador a `CHEGADA` m do centro, nascem os piratas
#    (`PersonagemMinePiece`, ficha do pirata do East Blue, facção "raid:bluejam" = hostil ao jogador, não renascem) e o PORCHEMY (chefe: 4× a vida,
#    nome próprio). Cada um derrotado conta `bando_do_bluejam` e dá o XP normal (`ao_derrotar`). Longe demais (`DESISTE`), os vivos somem; na volta
#    nascem só os que faltam (o progresso fica na missão).
#  O INCÊNDIO (cap. 586–587) — missão `o_incendio` (Dadan): aceita e com o jogador a `CHEGADA` m, o lixão pega fogo em `FOCOS` (chamas e fumaça do
#    Minecraft + luz laranja tremendo) e `PRESOS` moradores ficam no meio. E perto de um morador = resgatado (conta `resgate_no_incendio`). As chamas
#    queimam quem passa por dentro. `TEMPO_DO_FOGO` s para tirar todos; se acabar, o fogo apaga, a contagem volta a zero e recomeça na próxima chegada.
#  Nada disso é salvo além do estado da missão.
#  GATILHO: o Bluejam em pessoa (e o capitão do incêndio) quando houver modelo próprio dele — hoje só o Porchemy, num corpo de pirata do mod.
# ============================================================================

const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Marcador := preload("res://src/ui/marcador_de_missao.gd")

const CENTRO := Vector3(2250, 0, -160)    # zona "gray_terminal" do gerador (local (0, −160))
const CHEGADA := 45.0
const DESISTE := 150.0
const MISSAO_BANDO := "o_bando_do_bluejam"
const MISSAO_FOGO := "o_incendio"
const PIRATAS := ["mp_pirate_pirate4", "mp_pirate_pirate5", "mp_pirate_pirate6", "mp_pirate_pirate7", "mp_pirate_pirate8"]
const PORCHEMY := "mp_pirate_pirate3"
const VIDA_DO_PORCHEMY := 4.0              # × a vida do pirata
const FACCAO := "raid:bluejam"
## Focos de fogo: os barracos e o lixo do gerador (locais em relação a CENTRO).
const FOCOS := [Vector2(-28, -8), Vector2(25, -14), Vector2(8, 20), Vector2(-14, 22), Vector2(30, 16), Vector2(-6, -24), Vector2(0, 0), Vector2(-20, 10)]
const PRESOS := [Vector2(-24, -4), Vector2(21, -10), Vector2(5, 16), Vector2(-10, 18), Vector2(27, 12)]
const RAIO_DO_FOGO := 3.0
const DANO_DO_FOGO := 2.0                  # por toque (a cada `TOQUE_DO_FOGO` s dentro de um foco)
const TOQUE_DO_FOGO := 0.6
const TEMPO_DO_FOGO := 150.0
const ALCANCE_DO_RESGATE := 2.6

var progressao: ProgressaoDoPersonagem
var hud: Node
var jogador_de: Callable
var ao_derrotar: Callable                  # (PersonagemMinePiece) -> void: XP e moedas (`ModoHistoria._ao_derrotar_personagem_east_blue`)

var bando: Array[PersonagemMinePiece] = []
var focos: Array[Node3D] = []
var presos: Array[Node3D] = []
var queimando := false
var tempo_restante := 0.0
var _rng := RandomNumberGenerator.new()
var _toque := 0.0
var _faisca := 0.0
var _esperando_sair := false               # o fogo venceu: só reacende numa NOVA chegada (sair além de CHEGADA + 15 m e voltar)


func _ready() -> void:
	name = "GrayTerminal"


func _process(delta: float) -> void:
	var j := _jogador()
	if j == null or progressao == null:
		return
	var longe := Vector2(j.global_position.x - CENTRO.x, j.global_position.z - CENTRO.z).length()
	_cuidar_do_bando(longe)
	_cuidar_do_fogo(j, longe, delta)


# ------------------------------------------------------------------ o bando do Bluejam
func _cuidar_do_bando(longe: float) -> void:
	bando = bando.filter(func(p) -> bool: return is_instance_valid(p) and not p.has_meta("bluejam_caiu"))
	var aceita := progressao.estado_da_missao(MISSAO_BANDO) == Missoes.ACEITA
	if not aceita or longe > DESISTE:
		for p in bando:
			if not p.has_meta("bluejam_caiu"):
				p.queue_free()                  # foi embora: os vivos somem (na volta nascem os que faltam)
		bando.clear()
		return
	if bando.is_empty() and longe < CHEGADA:
		chamar_o_bando()


## Os que faltam para a meta nascem em volta do centro; o Porchemy só se ainda não caiu (ele é o último a contar).
func chamar_o_bando() -> Array[PersonagemMinePiece]:
	var faltam := int(Missoes.dados(MISSAO_BANDO)["meta"]) - progressao.abates_da_missao(MISSAO_BANDO)
	for k in faltam:
		var chefe := k == 0                 # o Porchemy primeiro (sobrevive à volta: se faltar 1, é ele)
		var modelo := PORCHEMY if chefe else str(PIRATAS[k % PIRATAS.size()])
		var ficha := DadosEastBlue.ficha_do_modelo(modelo).duplicate(true)
		if ficha.is_empty():
			push_warning("GrayTerminal: sem ficha para " + modelo)
			continue
		ficha["faccao_original"] = str(ficha.get("faccao", ""))
		ficha["faccao"] = FACCAO
		ficha["alcance_de_perseguicao"] = 60.0
		if chefe:
			ficha["nome"] = "Porchemy"
			ficha["vida"] = float(ficha.get("vida", 20.0)) * VIDA_DO_PORCHEMY
			ficha["chefe"] = true
		else:
			ficha["nome"] = "Pirata do Bluejam"
		var p := PersonagemMinePiece.new()
		p.montar(ficha, modelo)
		p.renasce = false
		p.name = "Bluejam_%s_%d" % ["porchemy" if chefe else "pirata", k]
		var ang := TAU * float(k) / float(maxi(faltam, 1))
		p.position = _no_chao(CENTRO + Vector3(cos(ang), 0, sin(ang)) * (3.0 if chefe else 9.0))
		p.rotation.y = ang + PI
		p.ponto_de_origem = p.position
		p.yaw_de_origem = p.rotation.y
		add_child(p)
		p.derrotado.connect(_ao_derrotar_pirata)
		Marcador.marcar(p, MISSAO_BANDO, 2.4, true)
		bando.append(p)
	if not bando.is_empty():
		_avisar("O PORCHEMY e os piratas do Bluejam estão no Gray Terminal!")
	return bando


func _ao_derrotar_pirata(p: PersonagemMinePiece) -> void:
	p.set_meta("bluejam_caiu", true)
	Marcador.marcar(p, MISSAO_BANDO, 2.4, false)
	progressao.contar_abate("bando_do_bluejam")
	if ao_derrotar.is_valid():
		ao_derrotar.call(p)
	if str(p.ficha.get("nome", "")) == "Porchemy":
		_avisar("O Porchemy caiu!")


# ------------------------------------------------------------------ o incêndio
func _cuidar_do_fogo(j: Node3D, longe: float, delta: float) -> void:
	var aceita := progressao.estado_da_missao(MISSAO_FOGO) == Missoes.ACEITA
	if not queimando:
		if _esperando_sair and longe > CHEGADA + 15.0:
			_esperando_sair = false
		if aceita and longe < CHEGADA and not _esperando_sair:
			acender()
		return
	if not aceita:
		apagar()
		return
	tempo_restante -= delta
	if hud != null and hud.has_method("avisar") and int(tempo_restante + delta) != int(tempo_restante) and int(tempo_restante) % 15 == 0:
		_avisar("Fogo no Gray Terminal · %d s · resgatados %s" % [int(tempo_restante), Missoes.contagem(MISSAO_FOGO, progressao)])
	if tempo_restante <= 0.0:
		progressao.missoes[MISSAO_FOGO]["abates"] = 0
		progressao.mudou.emit()
		apagar()
		_esperando_sair = true
		_avisar("O fogo tomou o Gray Terminal... Volte e tente de novo.")
		return
	_faisca -= delta
	if _faisca <= 0.0:
		_faisca = 0.25
		for f in focos:
			McVisual.particula(get_tree(), "minecraft:flame", McVec3.de_godot(f.global_position + Vector3.UP * 0.6), 6, 0.9, 0.7, 0.9, 0.02)
			McVisual.particula(get_tree(), "minecraft:large_smoke", McVec3.de_godot(f.global_position + Vector3.UP * 2.0), 2, 0.8, 0.6, 0.8, 0.03)
	for f in focos:
		var luz := f.get_child(0) as OmniLight3D
		if luz != null:
			luz.light_energy = 2.4 + 0.9 * sin(Time.get_ticks_msec() * 0.013 + f.position.x)
	_toque -= delta
	if _toque <= 0.0 and no_fogo(j.global_position):
		_toque = TOQUE_DO_FOGO
		if j.has_method("take_damage"):
			j.take_damage(DANO_DO_FOGO, j.global_position + Vector3.UP)


## O lixão pega fogo e os moradores ficam presos. Devolve quantos presos.
func acender() -> int:
	apagar()
	queimando = true
	tempo_restante = TEMPO_DO_FOGO
	for v: Vector2 in FOCOS:
		var f := Node3D.new()
		f.name = "Foco"
		add_child(f)
		f.global_position = _no_chao(CENTRO + Vector3(v.x, 0, v.y))
		var luz := OmniLight3D.new()
		luz.light_color = Color(1.0, 0.45, 0.12)
		luz.omni_range = 9.0
		luz.shadow_enabled = false
		f.add_child(luz)
		luz.position = Vector3.UP * 1.4
		focos.append(f)
	var faltam := int(Missoes.dados(MISSAO_FOGO)["meta"]) - progressao.abates_da_missao(MISSAO_FOGO)
	for k in mini(faltam, PRESOS.size()):
		var v: Vector2 = PRESOS[k]
		var corpo := Node3D.new()
		corpo.name = "Preso_%d" % k
		add_child(corpo)
		corpo.global_position = _no_chao(CENTRO + Vector3(v.x, 0, v.y))
		corpo.rotation.y = _rng.randf() * TAU
		var visual := {"corpo": "feminino" if k % 2 == 0 else "masculino", "tom": ["claro", "medio", "moreno"][k % 3],
			"aparencia": {"cabelo": "curto", "cor_cabelo": "castanho"}, "capa": "6b5a48", "calca": "3a3028"}
		MoradorDaDawn.vestir_corpo(corpo, visual).dessincronizar()   # cada preso respira no seu tempo
		var rotulo := Label3D.new()
		rotulo.text = "SOCORRO!"
		rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		rotulo.modulate = Color(1.0, 0.85, 0.3)
		rotulo.outline_size = 8
		rotulo.pixel_size = 0.005
		rotulo.font_size = 40
		rotulo.position = Vector3.UP * 2.3
		corpo.add_child(rotulo)
		Marcador.marcar(corpo, MISSAO_FOGO, 2.6, true)
		presos.append(corpo)
	_avisar("O GRAY TERMINAL ESTÁ PEGANDO FOGO! Tire os moradores (E) — %d s" % int(TEMPO_DO_FOGO))
	return presos.size()


func apagar() -> void:
	queimando = false
	for n in focos + presos:
		if is_instance_valid(n):
			n.queue_free()
	focos.clear()
	presos.clear()


func no_fogo(p: Vector3) -> bool:
	for f in focos:
		if is_instance_valid(f) and Vector2(p.x - f.global_position.x, p.z - f.global_position.z).length() < RAIO_DO_FOGO:
			return true
	return false


func _preso_perto() -> Node3D:
	var j := _jogador()
	if j == null:
		return null
	for c in presos:
		if is_instance_valid(c) and c.global_position.distance_to(j.global_position) < ALCANCE_DO_RESGATE:
			return c
	return null


## Interagível da HUD (`HistoriaHud.ligar_interagivel`).
func dica() -> String:
	return "E — tirar o morador do fogo" if queimando and _preso_perto() != null else ""


func interagir() -> bool:
	var c := _preso_perto() if queimando else null
	return c != null and resgatar(c)


func resgatar(c: Node3D) -> bool:
	if not presos.has(c):
		return false
	presos.erase(c)
	McVisual.particula(get_tree(), "minecraft:cloud", McVec3.de_godot(c.global_position + Vector3.UP), 8, 0.4, 0.6, 0.4, 0.04)
	c.queue_free()
	progressao.contar_abate("resgate_no_incendio")
	if progressao.estado_da_missao(MISSAO_FOGO) == Missoes.PRONTA:
		apagar()
		_avisar("Todos fora do fogo! Volte à Dadan.")
	else:
		_avisar("Resgatado! %s" % Missoes.contagem(MISSAO_FOGO, progressao))
	return true


# ------------------------------------------------------------------ apoio
func _no_chao(p: Vector3) -> Vector3:
	if not is_inside_tree():
		return p
	var de := Vector3(p.x, 80.0, p.z)
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, de + Vector3.DOWN * 120.0, 1))
	return (hit["position"] as Vector3) + Vector3.UP * 0.05 if not hit.is_empty() else Vector3(p.x, 6.0, p.z)


func _avisar(texto: String) -> void:
	if hud != null and hud.has_method("avisar"):
		hud.avisar(texto)


func _jogador() -> Node3D:
	return jogador_de.call() if jogador_de.is_valid() else null
