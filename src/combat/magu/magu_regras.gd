class_name MaguRegras
extends RefCounted
# ============================================================================
#  MAGU MAGU — REGRAS PURAS (29/11/2026). Sem nós, sem física: testável sozinho.
#  Recriação da Magu feita na Unreal (`~/dev/unreal-magu-magu`, `MaguMaguRules.h`), em METROS (a Unreal usava cm) e na escala de dano da
#  HISTÓRIA que o dono mandou manter (29/11/2026): Z 48,83 · X 68,36 · C 87,89 · V 14,65 por pulso, teto 117,19 (inimigo comum: 250 de vida).
#
#  TODAS as teclas SEGURAM: apertar carrega (corpo paralisado, só a mira gira; o efeito aparece parado), soltar dispara.
#  Z  Inugami Guren — cabeça de cão à frente; ao soltar o jogador avança com ela, perfura e detona.
#  X  Dai Funka     — braço de lava GIGANTE no ombro apontando para a mira; ao soltar, o MESMO braço voa e explode.
#  C  Ryusei Kazan  — braço de lava erguido; ao soltar, 12 meteoros saem da PONTA do braço em arco e caem em volta da mira.
#  V  Corpo de Magma — o corpo vira o monstro de lava; soltar inicia a forma (6 s, aura, chão em brasa); CLIQUE: gotas dos braços.
# ============================================================================

const SEGURAR_MAXIMO := 10.0           # s: a técnica sai sozinha (rede de segurança se o soltar da tecla se perder)
const GRAVIDADE := 9.8                 # m/s²: a mesma dos voos em arco (meteoros e gotas)

## Números das técnicas (chaves de recarga/HUD do controlador).
const NUMERO := {"Z": 21, "X": 22, "C": 24, "V": 25}
const NOME := {"Z": "Inugami Guren", "X": "Dai Funka", "C": "Ryusei Kazan", "V": "Corpo de Magma"}
## Energia por uso (escala do jogo: Hie 60–160) e recarga (s) — a proporção da Unreal (20/40/35/45 e 5/12/14/20).
const CUSTO := {"Z": 60.0, "X": 120.0, "C": 105.0, "V": 135.0}
const RECARGA := {"Z": 5.0, "X": 12.0, "C": 14.0, "V": 20.0}
## Preparo MÍNIMO (s): soltar antes dele dispara só quando acabar. É também o tempo de crescer do efeito que aparece parado.
const PREPARO := {"Z": 0.25, "X": 0.8, "C": 0.5, "V": 0.2}

## 06/12/2026 (dono: "magu magu, aumentar o dano que está baixo"): todos os números subiram ~2× sobre os de 29/11 (Z 48,83→98, X 68,36→140, C teto 87,89→180, V aura 14,65→28), com os tetos junto.
## Dano na escala da história. `*_TETO` = o máximo que UM alvo pode levar da técnica inteira.
const Z_DANO_PERFURAR := 60.0
const Z_DANO_DETONAR := 38.0
const X_DANO := 140.0
## PROJÉTEIS MAIS FORTES (05/12/2026, bug dos jogadores de teste: "dano muito baixo, principalmente nos projéteis individuais do C"): um
## meteoro dava 8. Agora 18 — cada meteoro que acerta dói mais de 2× — e o TETO por alvo segue o 87,89 que o dono mandou manter (a chuva
## espalhada raramente acerta o mesmo alvo muitas vezes; antes eram precisos 11 acertos para chegar ao teto, agora 5).
const C_DANO_METEORO := 30.0           # por meteoro; o teto de 87,89 vale por alvo na chuva inteira
const C_TETO := 180.0
const V_DANO_AURA := 28.0
const V_TETO_AURA := 230.0
const V_DANO_GOTA := 20.0             # gota de lava do clique na forma de monstro (era 7, 05/12/2026)
const V_TETO_GOTAS := 150.0

# ---- Z: Inugami Guren
const Z_DISTANCIA_DO_AVANCO := 6.0     # m: o jogador avança junto com a cabeça
const Z_DURACAO_DO_AVANCO := 0.25      # s
const Z_ALCANCE := 6.0
const Z_TEMPO_DA_CABECA := 0.55        # s que a cabeça fica na tela acompanhando
const Z_RAIO_DE_DETONAR := 3.0
const Z_A_FRENTE := 1.5                # m: a cabeça fica à frente do jogador enquanto segura e durante o avanço
const Z_RAIO_DO_PUNHO := 0.9

# ---- X: Dai Funka (o braço gigante é a própria malha `bracogigante.glb`: 6,29 m do ombro à ponta, escala 1:1)
const X_COMPRIMENTO := 6.29            # m (altura da malha)
const X_VELOCIDADE := 18.0
const X_ALCANCE := 40.0
const X_RAIO_DE_ACERTO := 3.0          # na PONTA (o punho fica ~1,8 m atrás dela)
const X_RAIO_DE_EXPLOSAO := 6.0

# ---- C: Ryusei Kazan
const C_METEOROS := 12
## Tecla C presa (23/12/2026, pedido do dono): a chuva não para nos 12; cada leva a mais custa esta fração da técnica e tem o próprio teto por alvo.
const C_CUSTO_POR_LEVA_A_MAIS := 0.6
const C_AREA := 6.0                    # m: raio onde os meteoros caem, ao redor do ponto mirado
const C_DURACAO := 2.5                 # s que a chuva dura
const C_BRACO_SEGURADO := 2.9          # s que o braço fica erguido depois de soltar (chuva + 0,4) — o jogador fica PRESO
const C_VOO_BASE := 1.6                # s de voo de cada meteoro (+ por metro de distância)
const C_VOO_POR_METRO := 0.03
const C_VOO_MAXIMO := 2.8
const C_RAIO_DE_EXPLOSAO := 1.8
const C_ESCALA := 1.6
const C_BRACO_MULTIPLO := 4.0          # braço de lava do C = 4× o 1º segmento do braço do jogador (0,30 m) = 1,2 m

# ---- V: Corpo de Magma
# DOMÍNIO DE LAVA (09/12/2026, relatório de teste: "V precisa ser refeito: ao invés de se transformar, criar um domínio de lava — uma área que transforma o ambiente em pura lava").
# Substitui o corpo de monstro: a técnica abre uma onda de lava a partir dos pés; o chão do raio vira blocos de LAVA e quem está nele queima e fica lento.
const DOMINIO_RAIO := 18.0
const DOMINIO_ONDA := 1.4              # s para a onda de lava chegar ao raio
const DOMINIO_DURACAO := 12.0
const DOMINIO_VOLTA := 5.0             # s depois do fim até a lava voltar a ser chão (o chão esfria)
const DOMINIO_DPS := 26.0              # dano por segundo de quem está na lava
const DOMINIO_TETO := 420.0            # teto por alvo no domínio inteiro
const DOMINIO_LENTO := 0.65
const DOMINIO_TIQUE := 0.4
const V_DURACAO := 6.0
const V_VELOCIDADE := 1.35             # ×
const V_RAIO_DA_AURA := 2.2
const V_INTERVALO_DA_AURA := 0.4
const V_ALTURA_DO_MONSTRO := 2.0
# gotas (clique)
const GOTAS_POR_MAO := 3
const GOTA_RECUO := 0.2                # s: os braços recuam
const GOTA_SOLTAR := 0.36              # s depois do clique: as gotas saem das mãos (fim do arremesso)
const GOTA_ANIMACAO := 0.75            # s da animação inteira
const GOTA_RECARGA := 0.8
const GOTA_VELOCIDADE := 16.0
const GOTA_ALCANCE := 35.0
const GOTA_ESPALHAR := 0.9             # m: as gotas caem espalhadas neste raio em volta do alvo
const GOTA_AJUDA_DE_MIRA := 0.85       # cos: o inimigo mais perto da mira dentro de ~32°
const GOTA_RAIO_DE_ACERTO := 0.45
const GOTA_RAIO_DE_RESPINGO := 1.1

## Empurrão: na escala das outras frutas (Kira 16–24, Ushi 13–18). Componente vertical = fração do horizontal.
const EMPURRAO := {"Z": 18.0, "X": 26.0, "C": 12.0, "V_AURA": 6.0, "V_GOTA": 8.0}
const ELEVACAO_DO_EMPURRAO := 0.3


## Dano que o teto por alvo ainda permite: `quer` limitado a `teto - tomado`.
static func permitido(tomado: float, quer: float, teto: float) -> float:
	return clampf(teto - tomado, 0.0, quer)


## Deslocamento (x,z) do meteoro `i` dentro do círculo da área, em espiral áurea (cobre a área sem repetir).
static func meteoro_deslocamento(i: int, n := C_METEOROS, area := C_AREA) -> Vector2:
	var raio := area * sqrt((float(i) + 0.5) / float(n))
	var ang := float(i) * 2.39996323
	return Vector2(cos(ang), sin(ang)) * raio


## Instante (s depois de soltar o C) em que o meteoro `i` sai da ponta do braço.
static func meteoro_tempo(i: int, n := C_METEOROS, duracao := C_DURACAO) -> float:
	return duracao * float(i) / float(maxi(1, n - 1))


## Tempo de voo do meteoro até um ponto a `distancia_horizontal` m: o arco sobe para a frente e cai no ponto mirado.
static func meteoro_tempo_de_voo(distancia_horizontal: float) -> float:
	return clampf(C_VOO_BASE + C_VOO_POR_METRO * distancia_horizontal, C_VOO_BASE, C_VOO_MAXIMO)


## Velocidade inicial para ir de `de` a `para` em `t` s sob a gravidade (parábola): v = Δ/t + (0, g·t/2, 0).
static func velocidade_balistica(de: Vector3, para: Vector3, t: float) -> Vector3:
	var tt := maxf(t, 0.05)
	return (para - de) / tt + Vector3(0.0, 0.5 * GRAVIDADE * tt, 0.0)


## Posição de um corpo lançado em `t` s: p0 + v·t − ½·g·t².
static func posicao_balistica(p0: Vector3, v: Vector3, t: float) -> Vector3:
	return p0 + v * t + Vector3(0.0, -0.5 * GRAVIDADE * t * t, 0.0)


## Escala do efeito que cresce enquanto a tecla está segurada (0,45 → 1 em `crescer` s).
static func escala_segurando(idade: float, crescer: float) -> float:
	return lerpf(0.45, 1.0, clampf(idade / maxf(crescer, 0.05), 0.0, 1.0))


## Crescimento do braço de lava (sai do ombro rápido e desacelera): 0..1 → 0..1.
static func braco_crescimento(alfa: float) -> float:
	var a := clampf(alfa, 0.0, 1.0)
	return 1.0 - (1.0 - a) * (1.0 - a)


## Mão que solta cada gota: `i` = 0..GOTAS_POR_MAO-1 por mão; a 1ª de cada mão vai no alvo, as outras em anel (as duas mãos defasadas meio passo).
static func gota_deslocamento(i: int, mao: int) -> Vector3:
	if i == 0:
		return Vector3.ZERO
	var ang := TAU * (float(i) + 0.5 * float(mao)) / float(GOTAS_POR_MAO)
	return Vector3(cos(ang), 0.0, sin(ang)) * GOTA_ESPALHAR


## Soma do dano da técnica no slot (para o HUD e os testes).
static func dano_total(t: String) -> float:
	match t:
		"Z": return Z_DANO_PERFURAR + Z_DANO_DETONAR
		"X": return X_DANO
		"C": return C_TETO
		"V": return DOMINIO_TETO
	return 0.0
