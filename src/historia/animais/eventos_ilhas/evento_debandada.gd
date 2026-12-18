extends Node
## DEBANDADA DA PLANÍCIE (1ª ilha, 04/12/2026, docs/FAUNA_ILHAS_1_E_2_PLANO.md §4). De dia, búfalos e bisões disparam do oeste para o
## leste da planície. Quem está no caminho é ATROPELADO (dano + empurrão). O LÍDER (farol âmbar) vale um bônus se for derrubado.
## Acaba quando a manada chega ao fim da planície, o tempo acaba ou o líder cai e o resto passa.
const LARGADA := Vector2(70, 168)         # local da placa (a planície vai de x 100 a 180, z 165–175: areas_de_animais.json)
const CHEGADA_X := 200.0
const MANADA := ["fauna_bufalo", "fauna_bufalo", "fauna_bisao", "fauna_bufalo", "fauna_bisao"]
const COR := Color(1.0, 0.65, 0.1)
## Em disparada: foge sempre (presa), mais rápido que o jogador andando; o líder aguenta mais.
const FICHA_EM_DISPARADA := {"comportamento": "presa", "corrida": 8.5, "alerta": 0.0}
const DANO_DO_ATROPELO := 6.0
const RAIO_DO_ATROPELO := 1.7
const RECARGA_DO_ATROPELO := 1.0

var dono: EventosDaDawn
var manada: Array[AnimalDaIlha] = []
var lider: AnimalDaIlha
var lider_caiu := false
var t := 0.0
var _atropelo := 0.0


func iniciar() -> bool:
	var c := dono.ponto(LARGADA)
	for i in MANADA.size():
		var extra := FICHA_EM_DISPARADA.duplicate()
		if i == 0:
			extra["vida"] = 320.0
		var a := dono.populacao.criar_de_evento(dono.biblioteca, MANADA[i], c, 6.0, extra, null, dono.ilha)
		if a != null:
			manada.append(a)
	if manada.is_empty():
		return false
	lider = manada[0]
	lider.set_meta("lider_da_debandada", true)
	EventosDaDawn.farol(lider, COR)
	lider.morreu.connect(func(_a: AnimalDaIlha) -> void: lider_caiu = true)
	_empurrar()
	PoderVfx.tremor(dono, 0.5)
	EventosDaDawn.som(lider, "entity.ravager.roar", 0.8, 1.6)
	dono.avisar("DEBANDADA NA PLANÍCIE!  ·  saia do caminho da manada — ou derrube o líder (farol âmbar)")
	return true


## Mantém a manada correndo para o leste. O destino é ditado aqui a cada quadro: o `_fugir_de` da presa fugiria do JOGADOR (que
## pode estar justamente no caminho) e sorteia desvios — a disparada tem de ser em linha reta (1º teste: a manada correu para o oeste).
func _empurrar() -> void:
	for a in restantes():
		a.estado = AnimalDaIlha.Estado.FUGINDO
		a.set("_destino", Vector3(dono.centro.x + CHEGADA_X + 20.0, a.global_position.y, a.global_position.z))
		a.set("_relogio", 8.0)          # ≥ 6 s: com menos, o FUGINDO volta a passear (animal_da_ilha.gd, "d > alerta × 2,2")


func restantes() -> Array[AnimalDaIlha]:
	return manada.filter(func(a: AnimalDaIlha) -> bool: return is_instance_valid(a) and a.vivo())


## O local da placa de um ponto do mundo (x).
func _x_local(p: Vector3) -> float:
	return p.x - dono.centro.x


func atualizar(delta: float) -> bool:
	t += delta
	_atropelo = maxf(0.0, _atropelo - delta)
	if lider_caiu:
		var p: Dictionary = EventosDasIlhas.PREMIOS["debandada_lider"]
		dono.avisar("Você derrubou o líder da manada!  ·  " + dono.premiar(int(p["xp"]), int(p["moedas"]), str(p["comida"]), int(p["quantidade"])))
		lider_caiu = false
		lider = null
	for a in restantes():                         # quem chegou ao fim da planície some no mato
		if _x_local(a.global_position) >= CHEGADA_X:
			dono.populacao.remover_de_evento(a)
	var vivos := restantes()
	if vivos.is_empty():
		dono.avisar("A manada passou.")
		return true
	if t >= float(dono.regras.eventos["debandada"]["duracao"]):
		dono.avisar("A manada se dispersou pela planície.")
		return true
	_empurrar()
	_atropelar(vivos)
	return false


## Bicho em disparada que encosta no jogador o atropela (uma vez por segundo, no máximo).
func _atropelar(vivos: Array[AnimalDaIlha]) -> void:
	var j := dono.jogador()
	if j == null or _atropelo > 0.0 or not j.has_method("take_damage"):
		return
	for a in vivos:
		if a.velocity.length() > 3.0 and a.global_position.distance_to(j.global_position) <= RAIO_DO_ATROPELO:
			var dir := (j.global_position - a.global_position)
			dir.y = 0.0
			j.take_damage(DANO_DO_ATROPELO, a.global_position, dir.normalized() * 9.0 + Vector3.UP * 5.0, 0.4)
			PoderVfx.tremor(dono, 0.35)
			_atropelo = RECARGA_DO_ATROPELO
			return


func encerrar() -> void:
	for a in manada:
		if is_instance_valid(a) and not a.is_queued_for_deletion():
			dono.populacao.remover_de_evento(a)
