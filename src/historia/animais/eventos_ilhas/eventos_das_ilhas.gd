class_name EventosDasIlhas
extends RefCounted
# ============================================================================
#  EVENTOS DA 1ª E DA 2ª ILHA (04/12/2026, docs/FAUNA_ILHAS_1_E_2_PLANO.md §4, fase H5).
#
#  Mesma agenda da Dawn (`EventosDaDawn` + `RegrasDosEventosDaDawn`: um evento por vez, só com o jogador na ilha, 2 min de espera,
#  sorteio a cada 30 s) com a tabela e os roteiros de cada ilha. Aqui só as tabelas, os prêmios e a fábrica da agenda.
# ============================================================================

const ILHA_INICIAL := "ilha_inicial"
const ILHA_MACACOS := "ilha_dos_macacos"
## Centro de cada placa no mundo: a 1ª ilha fica na origem; a dos Macacos em (1500, 0) (`gerar_ilha_dos_macacos.gd`).
const CENTROS := {ILHA_INICIAL: Vector2(0, 0), ILHA_MACACOS: Vector2(1500, 0)}

const EVENTOS := {
	ILHA_INICIAL: {
		"debandada": {"nome": "Debandada da Planície", "quando": "dia", "duracao": 90.0, "recarga": RegrasDosEventosDaDawn.DIA_REAL * 0.5},
		"harpia": {"nome": "Grito da Harpia", "quando": "dia", "duracao": 360.0, "recarga": RegrasDosEventosDaDawn.DIA_REAL},
	},
	ILHA_MACACOS: {
		"ladrao": {"nome": "Macaco Ladrão", "quando": "dia", "duracao": 90.0, "recarga": RegrasDosEventosDaDawn.DIA_REAL * 0.5},
		"tambores": {"nome": "Tambores da Selva", "quando": "qualquer", "duracao": 360.0, "recarga": RegrasDosEventosDaDawn.DIA_REAL},
	},
}
const ROTEIROS := {
	ILHA_INICIAL: {
		"debandada": preload("res://src/historia/animais/eventos_ilhas/evento_debandada.gd"),
		"harpia": preload("res://src/historia/animais/eventos_ilhas/evento_grito_da_harpia.gd"),
	},
	ILHA_MACACOS: {
		"ladrao": preload("res://src/historia/animais/eventos_ilhas/evento_macaco_ladrao.gd"),
		"tambores": preload("res://src/historia/animais/eventos_ilhas/evento_tambores_da_selva.gd"),
	},
}
## Bônus por cima do XP normal do abate (que já vem da `PopulacaoDeAnimais`).
const PREMIOS := {
	"debandada_lider": {"xp": 400, "moedas": 60, "comida": "carne_assada", "quantidade": 2},
	"harpia": {"xp": 1500, "moedas": 250, "comida": "", "quantidade": 0},
	"tambores": {"xp": 1200, "moedas": 180, "comida": "refeicao", "quantidade": 3},
}
## Macaco ladrão: quanto leva (fração do ouro, com teto) e o bônus de quem o pega.
const ROUBO_FRACAO := 0.1
const ROUBO_MAXIMO := 80
const BONUS_DO_LADRAO := 30


## Quanto o macaco ladrão leva de quem tem `ouro` moedas (0 = nada para roubar; o evento não começa).
static func roubo(ouro: int) -> int:
	return mini(int(floor(maxf(ouro, 0) * ROUBO_FRACAO)), ROUBO_MAXIMO) if ouro >= 10 else 0


## A agenda de uma ilha: o mesmo nó da Dawn com a ilha, o centro, os roteiros e a tabela desta.
static func nova_agenda(ilha: String) -> EventosDaDawn:
	var ag := EventosDaDawn.new()
	ag.name = "Eventos_" + ilha
	ag.ilha = ilha
	ag.centro = CENTROS[ilha]
	ag.roteiros = ROTEIROS[ilha]
	ag.regras.eventos = EVENTOS[ilha]
	return ag
