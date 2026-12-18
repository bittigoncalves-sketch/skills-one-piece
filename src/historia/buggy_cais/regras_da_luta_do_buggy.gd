class_name RegrasDaLutaDoBuggy
extends RegrasDeLutaPorTeclas
# ============================================================================
#  REGRAS DA LUTA DO BUGGY NO RINGUE (22/11/2026) — só decisões e contas, sem cena (testável). Pedido do dono: ringue de luta livre; a MESMA mecânica do treino
#  (`RegrasDoTreino`: uma tecla por vez) com METADE do tempo (1,2 s, igual ao treino; era 0,6 s até a 2ª rodada de 22/11) e a tecla F para DEFENDER; cada lutador tem 11 de vida; 11 acertos do jogador = vitória,
#  vida do jogador a zero = o Buggy vence. Recompensa: 1200 moedas + 6500 XP (uma vez) e a missão do barril (Alvida) fica liberada.
#
#  Interpretação (do Claude, a confirmar com o dono): o treino sorteia teclas de ATAQUE (Z/X/C: acertou = soco, errou = nada); aqui a cada rodada sai ou um ataque do
#  jogador (Z/X/C) ou um ATAQUE DO BUGGY (F): defendeu = bloqueia, errou/estourou o tempo = o jogador perde 1 de vida. Errar um ataque NÃO tira vida (só perde a rodada).
#  O estado de UMA luta vive nesta instância; o que fica no save é a fase (`RegrasDoDesafioBuggy.LUTA_VENCIDA`).
#  GATILHO: a luta de outros chefes pede as mesmas contas → `VIDA`, `TEMPO_DO_PROMPT` e `CHANCE_DE_DEFESA` viram campos de uma ficha de luta.
#  05/12/2026: as contas foram para `RegrasDeLutaPorTeclas` (a Alvida usa as mesmas com outra ficha); aqui fica a FICHA do Buggy, os nomes antigos
#  (`vida_buggy`, `dano_buggy`) e o pagamento.
# ============================================================================
const VIDA := 11
const TEMPO_DO_PROMPT := 1.2               # igual ao treino (`RegrasDoTreino.TEMPO_DO_PROMPT`); o dono decidiu em 22/11 (2ª rodada): era 0,6 s ("metade")
const CHANCE_DE_DEFESA := 0.4              # fatia das rodadas em que o Buggy ataca
const XP := 6500
const OURO := 1200
const INSTANTE_DO_CONTATO := 0.14          # s depois de armado
const INTERVALO_ENTRE_GOLPES := 0.14

## O oponente aqui é o Buggy (nome antigo, usado pela `LutaDoBuggy` e pelos testes).
var vida_buggy: int:
	get:
		return vida_oponente
	set(v):
		vida_oponente = v


func _init() -> void:
	super(VIDA, TEMPO_DO_PROMPT, CHANCE_DE_DEFESA)


## Como a base, com o efeito também em `dano_buggy` (nome antigo).
func resolver(tipo: int, acertou: bool) -> Dictionary:
	var efeito := super(tipo, acertou)
	efeito["dano_buggy"] = efeito["dano_oponente"]
	return efeito


## Paga a vitória (uma vez): a missão `defender_a_vila` se cumpre e se entrega (6500 XP + 1200 moedas, da tabela de missões) e a fase vira `luta_vencida`, que
## libera o barril da Alvida. Derrota não muda nada (dá para tentar de novo). Devolve {} se não era a hora (já venceu ou nunca aceitou) — impede pagar duas vezes.
static func concluir(prog: ProgressaoDoPersonagem, venceu: bool) -> Dictionary:
	if not venceu or not RegrasDoDesafioBuggy.luta_disponivel(prog):
		return {}
	var nivel_antes := prog.nivel
	var ouro_antes := prog.ouro
	var xp_antes := prog.xp
	prog.contar_abate("buggy")
	var entregue := prog.entregar_missao(RegrasDoDesafioBuggy.MISSAO_LUTA)
	RegrasDoDesafioBuggy.marcar_luta_vencida(prog)
	return {"venceu": true, "missao_entregue": entregue, "ouro": prog.ouro - ouro_antes, "xp_pedido": XP,
		"xp_ganho": prog.xp - xp_antes, "niveis": prog.nivel - nivel_antes}
