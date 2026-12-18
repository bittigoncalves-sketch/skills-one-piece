extends Node
## E3 — MATILHA DA LUA (04/12/2026, docs/DAWN_FAUNA_E_EVENTOS_PLANO.md §3.1). À noite, na Floresta do Meio, o Lobo-Alfa e 4 lobos.
## O alfa uiva ao aparecer (clipe `howl` do Blender) e, abaixo de 50 % da vida, uiva de novo e chama 2 lobos de reforço (uma vez).
## Derrotar o alfa: bônus. Ao amanhecer a matilha some.
const CLAREIRA := Vector2(0, -115)
const RAIO := 16.0
const COR := Color(0.55, 0.7, 1.0)
const UIVO := 2.0                        # s do clipe howl (48 q a 24 q/s)
const REFORCOS := 2

var dono: EventosDaDawn
var alfa: AnimalDaIlha
var lobos: Array[AnimalDaIlha] = []
var vencido := false
var chamou_reforco := false
var t := 0.0


func iniciar() -> bool:
	var c := dono.ponto(CLAREIRA)
	alfa = dono.populacao.criar_de_evento(dono.biblioteca, "dawn_animal_lobo_alfa", c, RAIO * 0.4, {}, null, EventosDaDawn.ILHA)
	if alfa == null:
		return false
	EventosDaDawn.farol(alfa, COR)
	alfa.morreu.connect(func(_a: AnimalDaIlha) -> void: vencido = true)
	_chamar(4)
	uivar()
	dono.avisar("UIVOS NA FLORESTA DO MEIO...  ·  a matilha do Lobo-Alfa saiu para caçar")
	return true


func _chamar(n: int) -> void:
	var c := alfa.global_position if is_instance_valid(alfa) else dono.ponto(CLAREIRA)
	for i in n:
		var l := dono.populacao.criar_de_evento(dono.biblioteca, "dawn_animal_lobo", c, RAIO, {}, null, EventosDaDawn.ILHA)
		if l != null:
			lobos.append(l)


## O alfa senta e uiva: o animador fica de fora (exclusivo) durante o clipe.
func uivar() -> void:
	if not is_instance_valid(alfa):
		return
	var aps := alfa.find_children("*", "AnimationPlayer", true, false)
	if aps.is_empty() or not (aps[0] as AnimationPlayer).has_animation("howl"):
		return
	alfa.animador.exclusivo = true
	(aps[0] as AnimationPlayer).play("howl", 0.15)
	EventosDaDawn.som(alfa, "entity.wolf.howl", 0.85, 1.6)          # o alfa é maior: uivo um pouco mais grave e alto
	get_tree().create_timer(UIVO).timeout.connect(func() -> void:
		if is_instance_valid(alfa):
			alfa.animador.exclusivo = false)


func atualizar(delta: float) -> bool:
	t += delta
	if vencido:
		var p: Dictionary = RegrasDosEventosDaDawn.PREMIO_DOS_CHEFES["lobo_alfa"]
		var texto := dono.premiar(int(p["xp"]), int(p["moedas"]), str(p["comida"]), int(p["quantidade"]))
		dono.avisar("O Lobo-Alfa caiu! A Floresta do Meio fica em silêncio  ·  " + texto)
		return true
	if not is_instance_valid(alfa):
		return true
	if not chamou_reforco and alfa.vivo() and alfa.health <= alfa.max_health * 0.5:
		chamou_reforco = true
		uivar()
		_chamar(REFORCOS)
		dono.avisar("O Lobo-Alfa uivou: mais lobos chegam!")
	if not dono.noite():
		dono.avisar("O sol nasceu: a matilha sumiu na mata")
		return true
	return false


func encerrar() -> void:
	if is_instance_valid(alfa) and alfa.vivo():
		dono.populacao.remover_de_evento(alfa)
	for l in lobos:
		if is_instance_valid(l) and l.vivo():
			dono.populacao.remover_de_evento(l)
