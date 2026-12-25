extends Node
## GRITO DA HARPIA (1ª ilha, 04/12/2026, docs/FAUNA_ILHAS_1_E_2_PLANO.md §4). A harpia-chefe (que fora do evento não nasce:
## `PopulacaoDeAnimais.CHEFES_NASCEM`) desce sobre os morros do noroeste com o roteiro de chefe dela (`harpia_da_ilha.gd`).
## Farol roxo + aviso + tremor. Derrotá-la: bônus. Ninguém luta em 6 min: ela volta para o alto.
const ROTEIRO := preload("res://src/historia/bosses/harpia/harpia_da_ilha.gd")
const NINHO := Vector2(-142, -160)        # local da placa: a área da harpia nos morros (areas_de_animais.json)
const COR := Color(0.7, 0.3, 1.0)

var dono: EventosDaDawn
var chefe: AnimalDaIlha
var vencida := false
var t := 0.0


func iniciar() -> bool:
	chefe = dono.populacao.criar_de_evento(dono.biblioteca, "fauna_harpia", dono.ponto(NINHO), 8.0, {}, ROTEIRO, dono.ilha)
	if chefe == null:
		return false
	EventosDaDawn.farol(chefe, COR)
	chefe.morreu.connect(func(_a: AnimalDaIlha) -> void: vencida = true)
	PoderVfx.tremor(dono, 0.5)
	EventosDaDawn.som(chefe, "entity.phantom.swoop", 0.7, 2.0)
	dono.avisar("UM GRITO NOS MORROS: A HARPIA DESCEU!  ·  siga o farol roxo no noroeste")
	return true


func atualizar(delta: float) -> bool:
	t += delta
	if vencida:
		var p: Dictionary = EventosDasIlhas.PREMIOS["harpia"]
		dono.avisar("A harpia caiu!  ·  " + dono.premiar(int(p["xp"]), int(p["moedas"])))
		return true
	if not is_instance_valid(chefe):
		return true
	if t >= float(dono.regras.eventos["harpia"]["duracao"]) and not chefe.em_combate():
		dono.avisar("A harpia voltou para o alto dos morros...")
		return true
	return false


func encerrar() -> void:
	if is_instance_valid(chefe) and chefe.vivo():
		dono.populacao.remover_de_evento(chefe)
