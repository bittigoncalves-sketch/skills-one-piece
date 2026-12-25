extends Node
## E2 — ESTOURO DA FAZENDA (04/12/2026, docs/DAWN_FAUNA_E_EVENTOS_PLANO.md §3.1). De dia a cerca quebra: 6 bichos fogem da fazenda
## para a vila e correm de quem chega perto (viram "presa"). O jogador encosta e aperta E para levá-los de volta ao curral.
## 3 min; prêmio por bicho devolvido + bônus se todos (`RegrasDosEventosDaDawn.premio_do_estouro`).
const BICHOS := ["vaca", "porco", "ovelha", "galinha", "galinha", "cabra"]
const PORTEIRA := Vector2(95, 125)      # saída da fazenda (local da placa)
const CURRAL := Vector2(120, 110)       # de onde eles fogem (centro da fazenda no gerador)
const VILA := Vector2(45, 150)          # por onde eles se espalham
const RAIO := 40.0
const ALCANCE := 2.8                    # m do jogador ao bicho para o E pegar
## Fugitivo: foge de quem chega a 5 m, mas é mais lento que o jogador correndo (dá para encurralar).
const FICHA_DE_FUGITIVO := {"comportamento": "presa", "alerta": 5.0, "corrida": 4.2, "passeio": 1.6}

var dono: EventosDaDawn
var fugitivos: Array[AnimalDaIlha] = []
var devolvidos := 0
var t := 0.0
var _proximo_aviso := 60.0


func iniciar() -> bool:
	var c := dono.ponto(VILA)
	var curral := dono.ponto(CURRAL)
	for esp: String in BICHOS:
		var a := dono.populacao.criar_de_evento(dono.biblioteca, "dawn_animal_" + esp, c, RAIO, FICHA_DE_FUGITIVO, null, EventosDaDawn.ILHA)
		if a != null:
			a.set_meta("fugitivo", true)
			fugitivos.append(a)
			# O ESTOURO se vê: todos saem juntos pela porteira e disparam para longe do curral, rumo à vila (04/12, 1ª captura:
			# nascendo já espalhados pela vila, ninguém percebia que eles tinham fugido).
			a.global_position = dono.ponto(PORTEIRA + Vector2(randf_range(-4.0, 4.0), randf_range(-4.0, 4.0))) + Vector3.UP * 0.1
			a._fugir_de(curral)
	if fugitivos.is_empty():
		return false
	dono.avisar("OS BICHOS FUGIRAM DA FAZENDA!  ·  encoste neles e aperte E para levá-los de volta (3 min)")
	return true


func total() -> int:
	return fugitivos.size()


## Quem ainda está solto. Pela meta, não por `visible`: bicho longe do jogador some da tela (`atualizar_detalhe`), e o evento acabava sozinho
## quando ele se afastava; e o recém-devolvido, ainda encolhendo, podia ser devolvido (e pago) duas vezes (24/12/2026).
func restantes() -> Array[AnimalDaIlha]:
	return fugitivos.filter(func(a: Variant) -> bool: return is_instance_valid(a) and a.vivo() and bool(a.get_meta("fugitivo", false)))


func atualizar(delta: float) -> bool:
	t += delta
	var duracao := float(RegrasDosEventosDaDawn.EVENTOS["estouro"]["duracao"])
	var falta := restantes()
	if falta.is_empty() or t >= duracao:
		var p := RegrasDosEventosDaDawn.premio_do_estouro(devolvidos, total())
		var texto := dono.premiar(int(p["xp"]), int(p["moedas"]))
		if bool(p["completo"]):
			dono.avisar("Todos os bichos de volta! O fazendeiro agradece  ·  " + texto)
		elif devolvidos > 0:
			dono.avisar("Tempo esgotado: %d de %d de volta ao curral  ·  %s" % [devolvidos, total(), texto])
		else:
			dono.avisar("Tempo esgotado: os bichos se espalharam pela ilha...")
		return true
	if t >= _proximo_aviso:
		_proximo_aviso += 60.0
		dono.avisar("Estouro da Fazenda: faltam %d bichos  ·  %d s" % [falta.size(), int(duracao - t)])
	return false


func _mais_perto() -> AnimalDaIlha:
	var j := dono.jogador()
	if j == null:
		return null
	var melhor: AnimalDaIlha = null
	var d_melhor := ALCANCE
	for a in restantes():
		var d := a.global_position.distance_to(j.global_position)
		if d <= d_melhor:
			melhor = a
			d_melhor = d
	return melhor


## Tecla E (via `EventosDaDawn.interagir`): devolve o bicho mais perto.
func interagir() -> bool:
	var a := _mais_perto()
	if a == null:
		return false
	devolver(a)
	return true


func devolver(a: AnimalDaIlha) -> void:
	devolvidos += 1
	a.set_meta("fugitivo", false)
	var nome := a.nome_de_exibicao()
	var tw := a.create_tween()                       # some encolhendo (volta ao curral)
	tw.tween_property(a, "scale", Vector3.ONE * 0.05, 0.35)
	tw.tween_callback(dono.populacao.remover_de_evento.bind(a))
	a.visible = true
	a.collision_layer = 0
	dono.avisar("%s de volta ao curral  (%d/%d)" % [nome, devolvidos, total()])


func dica() -> String:
	var a := _mais_perto()
	return "E: levar %s de volta ao curral" % a.nome_de_exibicao() if a != null else ""


func encerrar() -> void:
	for a in fugitivos:
		if is_instance_valid(a) and not a.is_queued_for_deletion():
			dono.populacao.remover_de_evento(a)
