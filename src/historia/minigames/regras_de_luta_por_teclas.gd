class_name RegrasDeLutaPorTeclas
extends RefCounted
# ============================================================================
#  LUTA POR TECLAS (05/12/2026) — as contas de um duelo em que, a cada rodada, sai UMA tecla: Z/X/C = o jogador ATACA (acertou: −1 de vida do oponente;
#  errou: nada), F = o oponente ataca e o jogador DEFENDE (acertou: bloqueia; errou ou estourou o tempo: −1 de vida do jogador). Quem zerar o outro vence.
#  Nasceu da luta do Buggy (22/11, `RegrasDaLutaDoBuggy`, que agora a estende) quando o dono pediu o mesmo para a Alvida (05/12): o que muda entre os duelos
#  é a FICHA — vida de cada lado, tempo por tecla e a fatia de rodadas de defesa. Sem nó nem tela (testável); a apresentação é de quem usa
#  (`LutaDoBuggy` no ringue, `MissaoDaAlvida` no convés), com o `PainelDeTecla` comum.
# ============================================================================
const TECLAS_DE_ATAQUE: Array[String] = ["Z", "X", "C"]
const TECLA_DE_DEFESA := "F"
const MAX_SEGUIDAS := 3                    # no máximo 3 rodadas do mesmo tipo em fila (sem sequência injusta)
## Os três golpes (como no treino): Z rápido (um jab), X carregado (pausa para armar, impacto forte), C múltiplo (três golpes). TODOS tiram 1 de vida por rodada
## acertada (decisão do dono, 22/11): muda a animação e o peso do contato. `duracao` = do início do golpe ao fim da rodada.
const GOLPES := {
	"Z": {"nome": "rápido", "golpes": 1, "carga": 0.0, "forca": 0.5, "duracao": 0.4},
	"X": {"nome": "carregado", "golpes": 1, "carga": 0.35, "forca": 1.0, "duracao": 0.9},
	"C": {"nome": "múltiplo", "golpes": 3, "carga": 0.0, "forca": 0.3, "duracao": 0.7},
}

enum Tipo { ATAQUE, DEFESA }

# a ficha do duelo
var vida := 11
var tempo_do_prompt := 1.2
var chance_de_defesa := 0.4

var vida_jogador := 11
var vida_oponente := 11
var rodadas := 0
var acertos := 0                           # ataques do jogador que acertaram
var defesas := 0                           # ataques do oponente bloqueados
var erros := 0
var _ultimo_tipo := -1
var _seguidas := 0
var _ultima_tecla := ""


func _init(a_vida := 11, a_tempo := 1.2, a_chance_de_defesa := 0.4) -> void:
	vida = maxi(a_vida, 1)
	tempo_do_prompt = maxf(a_tempo, 0.1)
	chance_de_defesa = clampf(a_chance_de_defesa, 0.0, 1.0)
	vida_jogador = vida
	vida_oponente = vida


## A próxima rodada: {"tipo": Tipo, "tecla": String}. `sorteio` ∈ [0,1) decide o tipo, `sorteio_tecla` ∈ [0,1) a tecla (injetáveis: teste determinístico).
func proxima(sorteio: float, sorteio_tecla: float) -> Dictionary:
	var tipo := Tipo.DEFESA if sorteio < chance_de_defesa else Tipo.ATAQUE
	if tipo == _ultimo_tipo and _seguidas >= MAX_SEGUIDAS:
		tipo = Tipo.ATAQUE if tipo == Tipo.DEFESA else Tipo.DEFESA
	_seguidas = _seguidas + 1 if tipo == _ultimo_tipo else 1
	_ultimo_tipo = tipo
	var tecla := TECLA_DE_DEFESA
	if tipo == Tipo.ATAQUE:
		var i := mini(int(sorteio_tecla * TECLAS_DE_ATAQUE.size()), TECLAS_DE_ATAQUE.size() - 1)
		if TECLAS_DE_ATAQUE[i] == _ultima_tecla and sorteio_tecla < 0.6:     # como o treino: evita repetir demais a mesma tecla
			i = (i + 1) % TECLAS_DE_ATAQUE.size()
		tecla = TECLAS_DE_ATAQUE[i]
	_ultima_tecla = tecla
	rodadas += 1
	return {"tipo": tipo, "tecla": tecla}


## Fecha a rodada. `acertou` = apertou a tecla certa dentro do tempo. Devolve {"dano_oponente": int, "dano_jogador": int, "bloqueou": bool}.
func resolver(tipo: int, acertou: bool) -> Dictionary:
	var efeito := {"dano_oponente": 0, "dano_jogador": 0, "bloqueou": false}
	if terminou():
		return efeito
	if tipo == Tipo.ATAQUE:
		if acertou:
			acertos += 1
			vida_oponente = maxi(vida_oponente - 1, 0)
			efeito["dano_oponente"] = 1
		else:
			erros += 1
	else:
		if acertou:
			defesas += 1
			efeito["bloqueou"] = true
		else:
			erros += 1
			vida_jogador = maxi(vida_jogador - 1, 0)
			efeito["dano_jogador"] = 1
	return efeito


func terminou() -> bool:
	return vida_oponente <= 0 or vida_jogador <= 0


func jogador_venceu() -> bool:
	return vida_oponente <= 0 and vida_jogador > 0
