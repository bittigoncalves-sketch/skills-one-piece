class_name MeraRegras
extends RefCounted
## Kit da Mera Mera no Modo História (02/12/2026). O Z segue o fluxo do mod (Kagerō); X/C/V são autorais.
## Fonte dos golpes: One Piece Wiki (Hiken, Enjōmō, Dai Enkai: Entei). Distâncias em metros, tempos em segundos.
const NUMERO := {"Z": 21, "X": 22, "C": 24, "V": 25}
const NOME := {"X": "Hiken", "C": "Enjōmō", "V": "Dai Enkai: Entei"}
const CUSTO := {"X": 110.0, "C": 120.0, "V": 150.0}
const RECARGA := {"X": 8.0, "C": 14.0, "V": 22.0}
## Tempo mínimo de carga antes de poder soltar.
const PREPARO := {"X": 0.3, "C": 0.4, "V": 1.0}
## Segundos entre soltar e o golpe "nascer" (casa com o quadro de impacto de `MeraPoses`).
const IMPACTO := {"X": 0.12, "C": 0.2, "V": 0.15}
const SEGURAR_MAXIMO := 6.0

# X — Hiken: coluna de fogo do punho; explode no 1º alvo/parede ou no fim do alcance.
const X_ALCANCE := 34.0
const X_VELOCIDADE := 40.0
const X_RAIO := 1.3
const X_DANO_PUNHO := 55.0
const X_RAIO_EXPLOSAO := 4.5
const X_DANO_EXPLOSAO := 45.0

# C — Enjōmō: anel de fogo desenhado pelo braço; o muro fere e empurra para dentro (ninguém sai).
const C_DISTANCIA := 8.0
const C_DISTANCIA_MIN := 3.0
const C_RAIO := 6.5
const C_ALTURA := 3.4
const C_DESENHO := 0.55          # tempo que o braço leva para fechar o círculo
const C_DURACAO := 6.0
const C_TIQUE := 0.4
# Dano CONSTANTE (02/12/2026, pedido do dono): sem teto por alvo. Quem está no fogo paga `dps * tempo`, e só a maior fonte vale
# (não soma): muro > mato em chamas > chão do círculo. Constante = mesmo dano por segundo enquanto durar o fogo.
const C_DPS_MURO := 14.0
const C_DPS_CHAO := 6.0          # o chão dentro do círculo também queima
const C_DPS_MATO := 8.0          # perto de árvore/construção em chamas (dentro ou fora do círculo)
const C_BANDA := 1.4             # largura da faixa do muro que fere
# Fogo no mapa: o muro acende o que é inflamável (árvore, mato, flor, cogumelo, madeira, construção de madeira) e o fogo ANDA.
const INC_ALCANCE := 5.5         # m além do muro que ainda pegam fogo (e dentro do círculo, tudo)
const INC_VELOCIDADE := 2.4      # m/s da frente de fogo, contada a partir do muro
const INC_VIDA_MATO := 9.0       # s que uma planta/árvore arde
const INC_VIDA_PREDIO := 15.0
const INC_MAX := 36              # peças acesas ao mesmo tempo (custo de desenho e de dano)
const INC_RAIO_DANO := 1.6       # m ao redor da peça acesa que fere
const INC_CHAO_FOCOS := 16       # focos de fogo no chão dentro do círculo
const INC_BRASA_APOS := 4.0      # s que a peça fica carbonizada depois de apagar; depois o mapa volta ao normal
const C_SEGMENTOS := 20
# BLOCOS DE FOGO (09/12/2026, relatório de teste: "C precisa colocar fogo em todo o ambiente, literalmente dando origem a blocos de fogo ao redor que causam dano"):
# o fogo vira blocos de verdade na grade voxel, sobre o chão, espalhando-se do círculo para fora e DANDO dano a quem encosta.
const INC_BLOCOS_MAX := 160            # blocos de fogo ao mesmo tempo (custo de malha das seções)
const INC_BLOCOS_DENSIDADE := 0.62     # fração das colunas que ganham fogo (o resto fica falhado, como fogo de verdade)
const INC_BLOCOS_ALCANCE := 9.0        # m além do muro até onde o fogo de blocos se espalha
const INC_BLOCOS_VIDA := 9.0           # s até os blocos de fogo se apagarem (depois do muro)
const C_DPS_BLOCO := 16.0              # dano por segundo de quem está dentro de um bloco de fogo

# V — Dai Enkai: Entei: segura para crescer o sol; solta para lançar.
const V_CARGA_MAX := 3.0
const V_RAIO_SOL_MIN := 0.7
const V_RAIO_SOL_MAX := 3.0
const V_VELOCIDADE := 24.0
const V_ALCANCE := 48.0
const V_DANO_MIN := 90.0
const V_DANO_MAX := 200.0
const V_EXPLOSAO_MIN := 8.0
const V_EXPLOSAO_MAX := 13.0
const V_ALTURA_SOL := 1.9        # o sol paira acima da cabeça (somado ao raio)

const QUEIMADURA_SEGUNDOS := 3.0
const QUEIMADURA_DPS := 4.0

static func carga_v(tempo: float) -> float:
	return clampf(tempo / V_CARGA_MAX, 0.0, 1.0)

static func raio_sol(carga: float) -> float:
	return lerpf(V_RAIO_SOL_MIN, V_RAIO_SOL_MAX, carga)

static func dano_v(carga: float) -> float:
	return lerpf(V_DANO_MIN, V_DANO_MAX, carga)

static func explosao_v(carga: float) -> float:
	return lerpf(V_EXPLOSAO_MIN, V_EXPLOSAO_MAX, carga)
