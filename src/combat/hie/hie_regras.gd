class_name HieRegras
extends RefCounted
# ============================================================================
#  HIE HIE — REGRAS PURAS (27/11/2026). Sem nós, sem física: testável sozinho.
#  Recriação da Hie Hie feita na Unreal (`~/dev/unreal-hie-hie`, `HieHieRules.h`), em metros e na
#  escala da história (inimigo 250 de vida; jogador da Unreal usava 100 → dano ×2,5).
#
#  Z  Tridentes   — 5 tridentes lado a lado, todos mirando o MESMO ponto; cada acerto: dano + gelo.
#  X  Águia       — percorre o caminho à frente rente ao chão, congelando o chão e o que acertar.
#  C  Ice Ball    — braço para o alto, bola azul nasce na mão, é disparada, se despedaça e congela o local.
#  V  Ice Age     — blocos ao redor viram branco (tom claro) ou azul (tom escuro); chão congelado congela
#                   quem pisa; no ar: velocidade ×0,5 e gasto de energia ×2.
# ============================================================================

## SEGURAR (27/11/2026): apertar a tecla paralisa o corpo (só a direção muda, inclusive no ar) e SOLTAR dispara.
const SEGURAR_MAXIMO := 5.0            # s: a trava solta sozinha (rede de segurança se o soltar da tecla se perder)
const BOLA_DIAMETRO_MINIMO := 0.45     # soltar antes de a bola crescer dispara uma bola pequena

## Números das técnicas (as chaves de recarga/HUD do controlador).
const NUMERO := {"Z": 21, "X": 22, "C": 24, "V": 25}
const NOME := {"Z": "Tridentes", "X": "Águia de Gelo", "C": "Ice Ball", "V": "Ice Age"}
## Energia por uso e recarga (s). Custos na escala do jogo (a Ushi usa 60–150).
const CUSTO := {"Z": 60.0, "X": 100.0, "C": 90.0, "V": 160.0}
const RECARGA := {"Z": 3.0, "X": 6.0, "C": 8.0, "V": 25.0}

# ---- Z: tridentes
const TRIDENTES := 5
const TRIDENTE_ESPACO := 0.75          # m entre vizinhos na saída
const TRIDENTE_ELEVACAO := 0.4         # m: o do meio sai mais alto (arco)
const TRIDENTE_VELOCIDADE := 32.0      # m/s
const TRIDENTE_DANO := 30.0
const TRIDENTE_GELO := 3.5             # s
const TRIDENTE_VIDA := 3.0             # s no ar
const TRIDENTE_ESCALA := 1.5           # tamanho do tridente (modelo e raio de acerto), pedido do dono 28/11/2026
const TRIDENTE_EMPURRAO := 9.0         # por tridente (os 5 somam); +ELEVACAO_DO_EMPURRAO para cima
const ALCANCE_DA_MIRA := 60.0          # m: onde a mira "acerta" quando não há nada na frente

# ---- X: águia
const AGUIA_VELOCIDADE := 18.0
const AGUIA_ALCANCE := 28.0
const AGUIA_RAIO_DO_CHAO := 2.2        # faixa de chão congelada ao redor do caminho
const AGUIA_DANO := 45.0
const AGUIA_GELO := 4.0
const AGUIA_ALTURA := 0.9              # m acima do chão
const AGUIA_EMPURRAO := 20.0
const AGUIA_CUBOS_NA_PARTIDA := 12     # minicubos de gelo soltos do corpo do jogador quando a águia dispara

# ---- C: Ice Ball
const BOLA_CARGA := 0.6                # s crescendo na mão
const BOLA_DIAMETRO := 1.6
const BOLA_VELOCIDADE := 26.0
const BOLA_GRAVIDADE := 0.12           # fração da gravidade: quase reta (é projétil, não arremesso)
const BOLA_DANO := 55.0
const BOLA_GELO := 5.0
const BOLA_FRAGMENTOS := 14
const FRAGMENTO_VIDA := 1.6
const DESPEDACAR_RAIO := 3.2           # o LOCAL congelado (blocos e personagens)
const BOLA_ACIMA_DA_MAO := 0.55        # m acima da mão esticada
const BOLA_VIDA := 5.0
const BOLA_CUBOS_POR_SEGUNDO := 18.0   # minicubos que a bola solta ao redor enquanto o jogador a segura
const BOLA_EMPURRAO := 26.0            # a bola em cheio
const DESPEDACAR_EMPURRAO := 16.0      # onda do despedaço, para fora do impacto

# ---- V: Ice Age
const ERA_RAIO := 25.0                 # (era 15 m; o dono pediu mais alcance, 27/11/2026)
const ERA_CRESCE := 0.6                # s: a onda cobre o raio; é também o tempo do soco no chão com o jogador PARADO (28/11/2026; era 0,35)
const ERA_DURACAO := 12.0
const ERA_GELO := 4.0                  # quem pisa no chão congelado
const ERA_VELOCIDADE_NO_AR := 0.5
const ERA_ENERGIA_NO_AR := 2.0
const ERA_DANO := 40.0                 # uma vez por alvo, quando a onda de gelo o alcança (28/11/2026)
const ERA_EMPURRAO := 10.0
const CHAO_CONGELADO := 30.0           # s até os blocos degelarem (0 = permanente)

# ---- V: água congelada (andável) e estalactites no chão congelado (28/11/2026)
const AGUA_LADRILHO := 3.0             # m: lado de cada placa de gelo sobre a água
const AGUA_ESPESSURA := 0.5            # m: o topo fica ACIMA da superfície (os pés não afundam: submersão ~0)
const AGUA_TOPO_ACIMA := 0.04
const AGUA_DEGELO := 3.0               # s entre o fim da Ice Age e as placas quebrarem
const ESTALACTITES := 40
const ESTALACTITE_DANO := 25.0
const ESTALACTITE_RAIO := 1.3          # m: quem está na base quando ela sobe leva o dano
const ESTALACTITE_ALTURA_MIN := 1.2
const ESTALACTITE_ALTURA_MAX := 2.8
const ESTALACTITE_LIVRE_AO_REDOR := 3.0   # m ao redor do dono sem espetos

## Empurrão (knockback): na escala das outras frutas (Kira 16–24, Ushi 13–18). O componente vertical é uma fração do horizontal.
const ELEVACAO_DO_EMPURRAO := 0.3
const ATORDOAMENTO := 0.4              # s de hitstun do acerto

## Luminância sRGB (0..1) de uma cor; o TOM decide se o bloco congelado fica branco ou azul.
const TOM_CLARO := 0.45


static func luminancia(c: Color) -> float:
	var s := c.linear_to_srgb()
	return 0.2126 * s.r + 0.7152 * s.g + 0.0722 * s.b


## Cor em LINEAR (como `TiposDeBloco.cor`). true = bloco claro → vira BRANCO; false = escuro → AZUL.
static func tom_claro(cor_linear: Color) -> bool:
	return luminancia(cor_linear) >= TOM_CLARO


## Deslocamentos (a partir do ponto de saída) dos N tridentes: fileira lateral em arco (o do meio é o mais alto), da esquerda para a direita.
static func tridente_posicoes(direita: Vector3, cima: Vector3, n := TRIDENTES, espaco := TRIDENTE_ESPACO, elevacao := TRIDENTE_ELEVACAO) -> Array[Vector3]:
	var saida: Array[Vector3] = []
	if n <= 1:
		saida.append(Vector3.ZERO)
		return saida
	var meio := 0.5 * float(n - 1)
	for i in n:
		var u := (float(i) - meio) / meio                       # -1..1
		saida.append(direita * (u * meio * espaco) + cima * (elevacao * (1.0 - u * u)))
	return saida


## Raio da Ice Age `t` segundos depois de nascer (0 → ERA_RAIO em ERA_CRESCE; depois constante).
static func raio_da_era(t: float) -> float:
	return ERA_RAIO * clampf(t / ERA_CRESCE, 0.0, 1.0)


## Gasto de energia com o multiplicador do Ice Age.
static func custo_efetivo(base: float, multiplicador: float) -> float:
	return base * maxf(multiplicador, 0.0)
