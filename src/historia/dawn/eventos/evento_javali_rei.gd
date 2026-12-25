extends Node
## E1 — CAÇADA AO JAVALI-REI (04/12/2026, docs/DAWN_FAUNA_E_EVENTOS_PLANO.md §3.1). De dia, numa clareira da encosta oeste do Colubo,
## o Javali-Rei desce com 2 javalis de escolta. Farol vermelho + tremor + aviso. Derrotá-lo: bônus (o XP do abate e o baú de chefe
## já vêm da `PopulacaoDeAnimais`). Ninguém luta em 6 min: ele volta para o fundo do Colubo.
const ROTEIRO := preload("res://src/historia/dawn/eventos/javali_rei_da_ilha.gd")
const CLAREIRA := Vector2(-35, 30)      # local da placa: a área dos javalis comuns (gerar_ilha_dawn.gd)
const RAIO := 12.0
const COR := Color(1.0, 0.18, 0.08)

var dono: EventosDaDawn
var chefe: AnimalDaIlha
var escolta: Array[AnimalDaIlha] = []
var vencido := false
var t := 0.0


func iniciar() -> bool:
	var c := dono.ponto(CLAREIRA)
	chefe = dono.populacao.criar_de_evento(dono.biblioteca, "dawn_animal_javali_rei", c, RAIO * 0.5, {}, ROTEIRO, EventosDaDawn.ILHA)
	if chefe == null:
		return false
	EventosDaDawn.farol(chefe, COR)
	chefe.morreu.connect(func(_a: AnimalDaIlha) -> void: vencido = true)
	for i in 2:
		var j := dono.populacao.criar_de_evento(dono.biblioteca, "dawn_animal_javali", c, RAIO, {}, null, EventosDaDawn.ILHA)
		if j != null:
			escolta.append(j)
	PoderVfx.tremor(dono, 0.6)
	EventosDaDawn.som(chefe, "entity.hoglin.angry", 0.6, 2.0)      # o rugido que anuncia a descida (grave: é um chefe de 3 m)
	dono.avisar("O JAVALI-REI DESCEU DO COLUBO!  ·  siga o farol vermelho na encosta oeste")
	return true


## true = acabou.
func atualizar(delta: float) -> bool:
	t += delta
	if vencido:
		var p: Dictionary = RegrasDosEventosDaDawn.PREMIO_DOS_CHEFES["javali_rei"]
		var texto := dono.premiar(int(p["xp"]), int(p["moedas"]), str(p["comida"]), int(p["quantidade"]))
		dono.avisar("Você derrubou o Javali-Rei! A vila vai comer bem hoje  ·  " + texto)
		return true
	if not is_instance_valid(chefe):
		return true
	if t >= float(RegrasDosEventosDaDawn.EVENTOS["javali_rei"]["duracao"]) and not chefe.em_combate():
		dono.avisar("O Javali-Rei voltou para o fundo do Colubo...")
		return true
	return false


func encerrar() -> void:
	if is_instance_valid(chefe) and chefe.vivo():
		dono.populacao.remover_de_evento(chefe)
	for j in escolta:
		if is_instance_valid(j) and j.vivo():
			dono.populacao.remover_de_evento(j)
