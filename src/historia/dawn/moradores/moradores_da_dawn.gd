class_name MoradoresDaDawn
extends Node
# ============================================================================
#  POVO DA DAWN (04/12/2026, pedido do dono: "pelo menos 25 NPCs que habitam a ilha"). Cria `QUANTOS` `MoradorDaDawn` espalhados pelos
#  bairros da Vila Foosha (praça, mercado, casas, fazenda, cais) e pela Gray Terminal/Edge Town, e é o interagível do E (HUD):
#    E perto de um morador → conversa (caixa de fala, enquadrada pela `ConversaComNpc`);
#    E logo depois da conversa (até `JANELA_DO_ROUBO` s, ao lado dele) → ROUBO: ouro + recompensa, o morador foge.
#  Crimes (roubar, matar, capturar) viram `Reputacao` por `ao_ato` (ModoHistoria.registrar_ato) — este arquivo não decide valores.
#  Economia: o morador só anda com o jogador NA DAWN e a até `RAIO_ATIVO`; o animador só roda até `RAIO_ANIMA`.
#  Os mortos/capturados NÃO voltam na mesma sessão (o crime é permanente); ao recarregar o jogo a vila está cheia de novo — GATILHO para
#  guardar no save: o dono pedir que a vila "lembre" quem sumiu.
# ============================================================================

const ILHA := "ilha_vila_comercio"            # Ilhas.COMERCIO (a Dawn ocupa a 3ª ilha)
const CENTRO := Vector2(2250, 0)              # centro da placa (tools/mapa_ilha/gerar_ilha_dawn.gd)
const QUANTOS := 26
const RAIO_ATIVO := 140.0
const RAIO_ANIMA := 45.0
const ALCANCE := 2.6
const JANELA_DO_ROUBO := 5.0
const OURO_DO_ROUBO := Vector2i(8, 30)
## Áreas da vila onde se passeia (coordenadas LOCAIS da placa, as mesmas do gerador): centro, raio, peso (quantos moram ali).
const AREAS := {
	"praca": [Vector2(0, 165), 22.0, 6],
	"mercado": [Vector2(-75, 150), 16.0, 5],
	"casas": [Vector2(75, 160), 18.0, 5],
	"fazenda": [Vector2(120, 105), 16.0, 3],
	"cais": [Vector2(-35, 222), 10.0, 3],
	"estrada": [Vector2(-30, 110), 10.0, 2],
	"edge_town": [Vector2(0, -226), 14.0, 2],
}

var biblioteca: BibliotecaDeModelos
var hud: Node
var progressao: ProgressaoDoPersonagem
var jogador_de: Callable
var ilha_de: Callable
## `registrar_ato(ato)` do ModoHistoria: soma a reputação e avisa. Sem ele (testes) a reputação é somada direto.
var ao_ato: Callable
var centro := CENTRO
var moradores: Array[MoradorDaDawn] = []
var _rng := RandomNumberGenerator.new()
var _area_de := {}                 # morador → área de origem (passeia nela e às vezes vai a outra)
var _ultimo_conversado: MoradorDaDawn = null
var _conversa_ate := -INF
var _tempo := 0.0
var _na_ilha_cache := false
var _cache_t := 0.0
var _montados := false


func _ready() -> void:
	_rng.seed = 1997
	montar.call_deferred()


func montar() -> void:
	if _montados or not is_inside_tree():
		return
	_montados = true
	var areas := AREAS.keys()
	var n := 0
	while n < QUANTOS:
		for area in areas:
			for i in int(AREAS[area][2]):
				if n >= QUANTOS:
					break
				_criar(str(area), n)
				n += 1


func _criar(area: String, n: int) -> void:
	var m := MoradorDaDawn.new()
	m.name = "Morador_%02d" % n
	m.semente = 4000 + n * 37
	m.biblioteca = biblioteca
	m.dono = self
	_area_de[m] = area
	add_child(m)
	m.global_position = _ponto_na_area(area) + Vector3.UP * 0.2
	m.rotation.y = _rng.randf() * TAU
	m.morreu.connect(_ao_morrer)
	m.capturado.connect(_ao_capturar)
	moradores.append(m)


func vivos() -> Array[MoradorDaDawn]:
	var lista: Array[MoradorDaDawn] = []
	for m in moradores:
		if is_instance_valid(m) and m.vivo():
			lista.append(m)
	return lista


# ------------------------------------------------------------------ mundo
func jogador() -> Node3D:
	return jogador_de.call() if jogador_de.is_valid() else null


func jogador_na_ilha() -> bool:
	if _tempo - _cache_t < 0.5 and _cache_t > 0.0:
		return _na_ilha_cache
	_cache_t = _tempo
	var j := jogador()
	_na_ilha_cache = j != null and (not ilha_de.is_valid() or str(ilha_de.call(j.global_position)) == ILHA)
	return _na_ilha_cache


func ativo_para(m: MoradorDaDawn) -> bool:
	var j := jogador()
	return j != null and jogador_na_ilha() and j.global_position.distance_to(m.global_position) <= RAIO_ATIVO


func animar(m: MoradorDaDawn) -> bool:
	var j := jogador()
	return j != null and j.global_position.distance_to(m.global_position) <= RAIO_ANIMA


## Ponto do mundo para uma coordenada LOCAL da placa, no chão (raio de cima para baixo, só camada 1).
func ponto(local: Vector2) -> Vector3:
	var x := centro.x + local.x
	var z := centro.y + local.y
	var y := 0.0
	if is_inside_tree():
		var q := PhysicsRayQueryParameters3D.create(Vector3(x, 300, z), Vector3(x, -50, z), 1)
		var h := get_viewport().get_world_3d().direct_space_state.intersect_ray(q)
		if not h.is_empty():
			y = float((h["position"] as Vector3).y)
	return Vector3(x, y, z)


func _ponto_na_area(area: String) -> Vector3:
	var a: Array = AREAS[area]
	var ang := _rng.randf() * TAU
	var r := sqrt(_rng.randf()) * float(a[1])
	return ponto((a[0] as Vector2) + Vector2(cos(ang), sin(ang)) * r)


## Próximo destino do passeio: quase sempre na própria área; 1 em 5 vai a outra (a vila "circula").
func proximo_destino(m: MoradorDaDawn, rng: RandomNumberGenerator) -> Vector3:
	var area := str(_area_de.get(m, "praca"))
	if rng.randf() < 0.2:
		var areas := AREAS.keys()
		area = str(areas[rng.randi() % areas.size()])
		_area_de[m] = area
	var a: Array = AREAS[area]
	var ang := rng.randf() * TAU
	var r := sqrt(rng.randf()) * float(a[1])
	return ponto((a[0] as Vector2) + Vector2(cos(ang), sin(ang)) * r)


func ponto_seguro(rng: RandomNumberGenerator) -> Vector3:
	var a: Array = AREAS["praca"]
	return ponto((a[0] as Vector2) + Vector2(rng.randf_range(-8, 8), rng.randf_range(-8, 8))) + Vector3.UP * 0.5


func _process(delta: float) -> void:
	_tempo += delta
	if is_instance_valid(_ultimo_conversado) and _ultimo_conversado.conversando() and not _conversa_aberta():
		_ultimo_conversado.terminar_conversa()
		_conversa_ate = _tempo                # a janela do roubo começa quando a fala termina


func _conversa_aberta() -> bool:
	return hud != null and hud.has_method("conversa_aberta") and bool(hud.call("conversa_aberta"))


# ------------------------------------------------------------------ interação (E)
func mais_perto() -> MoradorDaDawn:
	var j := jogador()
	if j == null or not jogador_na_ilha():
		return null
	var melhor: MoradorDaDawn = null
	var melhor_d := ALCANCE
	for m in moradores:
		if not is_instance_valid(m) or not m.vivo() or m.fugindo():
			continue
		var d := m.global_position.distance_to(j.global_position)
		if d <= melhor_d:
			melhor_d = d
			melhor = m
	return melhor


## O morador que acabou de conversar ainda está ao alcance e dentro da janela do roubo?
func alvo_do_roubo() -> MoradorDaDawn:
	var j := jogador()
	if j == null or not is_instance_valid(_ultimo_conversado) or _ultimo_conversado.conversando():
		return null
	if _tempo - _conversa_ate > JANELA_DO_ROUBO or not _ultimo_conversado.pode_ser_roubado():
		return null
	if _ultimo_conversado.global_position.distance_to(j.global_position) > ALCANCE + 0.6:
		return null
	return _ultimo_conversado


func interagir() -> bool:
	var alvo := alvo_do_roubo()
	if alvo != null:
		return roubar(alvo)
	var m := mais_perto()
	if m == null:
		return false
	return conversar(m)


func dica() -> String:
	var alvo := alvo_do_roubo()
	if alvo != null:
		return "E: roubar a bolsa de %s  (crime: a recompensa sobe)" % alvo.nome_de_exibicao()
	var m := mais_perto()
	return "E: conversar com %s" % m.nome_de_exibicao() if m != null else ""


func conversar(m: MoradorDaDawn) -> bool:
	if hud == null:
		return false
	var j := jogador()
	m.comecar_conversa(j)
	_ultimo_conversado = m
	_conversa_ate = INF
	if hud.has_method("_comecar_conversa"):
		hud.call("_comecar_conversa", m)
	var caixa: Variant = hud.call("caixa_de_fala") if hud.has_method("caixa_de_fala") else null
	var lado := Reputacao.lado(progressao) if progressao != null else Reputacao.CIVIL
	if caixa != null and not caixa.ativa():
		if hud.has_method("barra"):
			caixa.barra = hud.call("barra")
		caixa.tocar(m.dialogo(lado))
	elif hud.has_method("avisar"):
		hud.avisar("%s: %s" % [m.nome_de_exibicao(), m.dialogo(lado)[0]["texto"]])
	return true


## Roubo: ouro já, crime registrado, o morador foge.
func roubar(m: MoradorDaDawn) -> bool:
	if m == null or not m.pode_ser_roubado():
		return false
	var j := jogador()
	var ouro := _rng.randi_range(OURO_DO_ROUBO.x, OURO_DO_ROUBO.y)
	if progressao != null:
		progressao.ouro += ouro
	m.sofrer_roubo(j.global_position if j != null else m.global_position)
	m.set_meta("vitima_de_roubo", true)
	_ultimo_conversado = null
	_ato("roubar_morador", "Você roubou %d moedas de %s" % [ouro, m.nome_de_exibicao()])
	return true


func _ao_morrer(m: MoradorDaDawn, pelo_jogador: bool) -> void:
	moradores.erase(m)
	if pelo_jogador:
		_ato("matar_morador", "")


func _ao_capturar(m: MoradorDaDawn) -> void:
	moradores.erase(m)
	_ato("capturar_morador", "")


func _ato(ato: String, texto: String) -> void:
	if not texto.is_empty() and hud != null and hud.has_method("avisar"):
		hud.avisar(texto)
	if ao_ato.is_valid():
		ao_ato.call(ato)
	elif progressao != null:
		Reputacao.registrar(progressao, ato)
