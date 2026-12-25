extends Node
## TAMBORES DA SELVA (Ilha dos Macacos, 04/12/2026, docs/FAUNA_ILHAS_1_E_2_PLANO.md §4). Tambores avisam: o MACACO-ALFA desce ao morro
## grande com 4 macacos de guarda (mini-chefe). Farol laranja. Derrubá-lo: bônus. 6 min sem luta: o bando volta para as copas.
const MORRO := Vector2(40, -38)           # local da placa: o morro grande (gerar_ilha_dos_macacos.gd)
const GUARDAS := 4
const COR := Color(1.0, 0.45, 0.1)

var dono: EventosDaDawn
var alfa: AnimalDaIlha
var guarda: Array[AnimalDaIlha] = []
var vencido := false
var t := 0.0
var _batida := 0.0


func iniciar() -> bool:
	var c := dono.ponto(MORRO)
	alfa = dono.populacao.criar_de_evento(dono.biblioteca, "fauna_macaco_alfa", c, 3.0, {}, null, dono.ilha)
	if alfa == null:
		return false
	EventosDaDawn.farol(alfa, COR)
	alfa.morreu.connect(func(_a: AnimalDaIlha) -> void: vencido = true)
	for i in GUARDAS:
		var m := dono.populacao.criar_de_evento(dono.biblioteca, "fauna_macaco", c, 8.0, {}, null, dono.ilha)
		if m != null:
			guarda.append(m)
	dono.avisar("TAMBORES NA SELVA: O MACACO-ALFA DESCEU AO MORRO GRANDE!  ·  siga o farol laranja")
	return true


func atualizar(delta: float) -> bool:
	t += delta
	_batida -= delta
	if _batida <= 0.0 and is_instance_valid(alfa):          # o tambor bate a cada 2 s enquanto o alfa está de pé
		_batida = 2.0
		EventosDaDawn.som(alfa, "block.note_block.basedrum", 0.7, 2.0)
	if vencido:
		var p: Dictionary = EventosDasIlhas.PREMIOS["tambores"]
		dono.avisar("O macaco-alfa caiu e os tambores calaram!  ·  " + dono.premiar(int(p["xp"]), int(p["moedas"]), str(p["comida"]), int(p["quantidade"])))
		return true
	if not is_instance_valid(alfa):
		return true
	if t >= float(dono.regras.eventos["tambores"]["duracao"]) and not alfa.em_combate():
		dono.avisar("Os tambores calaram; o bando voltou para as copas...")
		return true
	return false


func encerrar() -> void:
	for a in [alfa] + guarda:
		if is_instance_valid(a) and a.vivo():
			dono.populacao.remover_de_evento(a)
