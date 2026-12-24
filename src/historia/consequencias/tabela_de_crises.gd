extends RefCounted
## CRISES (23/12/2026, docs/PLANO_CONSEQUENCIAS.md): missões que, não cumpridas, mudam o mundo para sempre. Dados puros; quem age é `regras.gd`.
## Crise nova = uma entrada aqui (e as cenas/falas que citam quem se perdeu). A substituta fica em `Missoes.TABELA` logo depois da missão perdida.
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")

## Longe da ilha além disto (metros) = abandonou; `TOLERANCIA` segundos para voltar.
const DISTANCIA_DE_ABANDONO := 200.0
const TOLERANCIA := 60.0


## A linha curta do risco. O nível vem da tabela das ilhas: escrito à mão, ficou "nível 11" numa ilha 180–230.
static func resumo(id: String) -> String:
	var n := Ilhas.niveis(TABELA[id]["ilha"])
	return "%s  ·  inimigos de nível %d a %d" % [TABELA[id]["resumo"], n.x, n.y]


const TABELA := {
	"syrup_kaya": {
		"ilha": Ilhas.SEXTA,
		"nome": "Salve a Kaya",
		"arma": ["a_ladeira", "os_gatos_de_guarda", "o_capitao_kuro"],
		"salva": "kuro",                     # o alvo (`contar_abate`) que encerra a crise
		"segundos": 1200.0,
		"quedas": 3,
		"perde": "o_capitao_kuro",           # vira `falhou`
		"substituta": "a_vinganca_de_merry",
		"npcs": ["npc_kaya"],
		"tumulo": "KAYA",                    # o nome na lápide, onde o 1º de `npcs` ficava
		"sem_barco": "navio_going_merry",
		"risco": "Se o Kuro não cair, a Kaya morre, para sempre, e o Going Merry não será seu. Você terá 20 minutos e só pode cair duas vezes: a terceira é o fim. Sair da ilha é abandoná-la.",
		"resumo": "20 min  ·  a 3ª queda perde  ·  não saia da ilha",
		"salvou": "A Kaya está a salvo!",
		"quedas_convidado": "O anfitrião caiu pela terceira vez. Ninguém ficou entre o Kuro e a Kaya: ela morreu.",
		"perdeu": {
			"tempo": "Tarde demais. O plano do Kuro se cumpriu: a Kaya morreu.",
			"quedas": "Você caiu pela terceira vez. Ninguém ficou entre o Kuro e a Kaya: ela morreu.",
			"abandono": "Você deixou a ilha. O Kuro chegou à mansão: a Kaya morreu.",
		},
		"textos": {
			"a_ladeira": {"pronta": "A ladeira segurou. Mas... a Kaya... a gente não chegou a tempo."},
			"os_gatos_de_guarda": {
				"oferta": "A senhorita se foi. Aqueles dois gatos ainda guardam a estrada, rindo. Tire-os de lá, por favor.",
				"pronta": "A estrada está livre. Tarde demais para ela.",
			},
			"o_going_merry": {
				"tarefa": "Vá até a ponta do píer e despeça-se de Syrup",
				"oferta": "O Merry era o presente dela. Ainda não consigo entregá-lo. A rota para o próximo mar, essa eu posso dar.",
				"andamento": "A ponta do píer, ao sul.",
				"pronta": "Vá. E conte a alguém, lá fora, quem ela foi.",
				"concluida": "Se quiser mesmo o navio, deixei-o com o vendedor de barcos. Que ele navegue, ao menos.",
			},
		},
	},
}
