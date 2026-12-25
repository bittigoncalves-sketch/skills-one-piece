class_name SunaRegras
extends RefCounted
# ============================================================================
#  SUNA SUNA — REGRAS PURAS (29/11/2026). Sem nós, sem física: testável sozinho.
#  Recriação da Suna feita na Unity (`~/dev/unity-suna-suna`, `SunaRegras.cs`), em metros, na escala de dano da história (inimigo comum: 250 de vida;
#  a campanha ainda aplica ×0,5 a TODAS as frutas). Números PROVISÓRIOS: o dono confirma no playtest.
#
#  TODAS as teclas SEGURAM: apertar carrega (corpo preso, só a mira gira; o efeito aparece parado), soltar dispara (energia e recarga ao soltar).
#  Z  Desert Spada    — chifre de areia ENTERRADO que corre em linha reta e ERGUE quem está no caminho
#  X  Sables          — tornado que avança devagar, SUGA, LEVANTA e atira para fora
#  C  Desert Girasole — areia movediça gigante: puxa, deixa lento e DRENA a energia
#  V  Ground Secco    — onda de dessecação: o chão vira deserto rachado; quem está dentro fica SECO (lento, dano contínuo)
#  Passiva Drenagem Desértica: cada acerto cura o jogador (12 % do dano) e drena a energia do alvo.
# ============================================================================

const SEGURAR_MAXIMO := 10.0
const ALCANCE_DA_MIRA := 40.0
const NUMERO := {"Z": 21, "X": 22, "C": 24, "V": 25}
const NOME := {"Z": "Desert Spada", "X": "Sables", "C": "Desert Girasole", "V": "Ground Secco"}
const CUSTO := {"Z": 60.0, "X": 100.0, "C": 90.0, "V": 140.0}
const RECARGA := {"Z": 5.0, "X": 12.0, "C": 14.0, "V": 20.0}
## Preparo MÍNIMO (s): soltar antes dele dispara só quando acaba; também o tempo de crescer o efeito parado.
const PREPARO := {"Z": 0.25, "X": 0.8, "C": 0.5, "V": 0.6}

# ---- Z: Desert Spada
# Z no CHÃO: lâmina FINA de areia em alta pressão que corre rente ao chão e CORTA os blocos que estiverem à frente (até Z_CORTE_MAX por golpe).
const Z_CORTE_MAX := 12
const Z_ALTURA_LAMINA := 0.45          # m: o que passa disso acima do chão da lâmina não é cortado
# Z no AR: bala de areia supercomprimida; explode por proximidade (Z_BALA_ESPOLETA) ou ao bater em bloco, soltando muitos grãos.
const Z_BALA_VELOCIDADE := 32.0
const Z_BALA_ALCANCE := 35.0
const Z_BALA_ESPOLETA := 1.8
const Z_BALA_EXPLOSAO := 3.2
const Z_BALA_DANO := 30.0
const Z_BALA_GRAOS := 60
const Z_ALCANCE := 18.0
const Z_VELOCIDADE := 28.0
const Z_DANO := 55.0
const Z_ERGUER := 8.0                  # m/s para cima em quem a lâmina acerta
const Z_RAIO := 0.9                    # meia largura da lâmina (fina)
const Z_EMPURRAO := 6.0
# ---- X: Sables
## 06/12/2026 (dono: "X sugar e carregar"): quem entra no raio é SUGADO por uma mola até o eixo e CARREGADO junto com o tornado (que anda mais
## e dura mais), erguido a X_ALTURA_CARGA m. Antes só levava um empurrão de lerp que a IA do inimigo desfazia e ficava para trás.
const X_DURACAO := 4.0
const X_VELOCIDADE := 6.0
const X_RAIO := 3.4
const X_PUXAO := 9.0                   # m/s horizontal para o eixo (só quem ainda não foi sugado)
const X_MOLA := 6.0                    # 1/s: velocidade até o eixo = distância × mola
const X_VEL_MAXIMA := 16.0             # m/s: teto da velocidade horizontal de quem é carregado
const X_ALTURA_CARGA := 3.2            # m acima do chão onde o preso fica girando
const X_LEVANTAR := 7.5                # m/s para cima
const X_ALTURA_MAXIMA := 5.0
const X_DANO_TIQUE := 10.0
const X_TIQUE := 0.4
const X_TETO := 72.0
const X_ATIRAR := 12.0                 # m/s para fora no fim
# ---- C: Desert Girasole
const C_DURACAO := 6.0
const C_RAIO := 11.2                   # DOBRADO em 30/11 (era 5,6 no Unreal e 3,5 na Unity)
const C_AFUNDAR := 0.45                # m que o corpo desce na areia movediça
const C_PULOS_PARA_SAIR := 3
const C_IMUNIDADE := 2.5               # s sem afundar de novo depois de sair
const C_PUXAO := 8.0                    # m/s para o CENTRO (06/12/2026: o C passou a sugar de fato)
const C_LENTO := 0.25                  # fator de velocidade de quem está dentro
const C_DANO_TIQUE := 6.0
const C_TIQUE := 0.5
const C_TETO := 66.0
const C_DRENO := 8.0                   # energia drenada por tique (de quem tem energia)
# ---- V: Ground Secco
const V_AREIA_VOLTA := 40.0            # s para os blocos virarem areia e VOLTAREM ao tipo original (0 = permanente)
const V_TREMOR := 0.14                 # m de amplitude do tremor de câmera ao disparar (1,1 s)
const V_RAIO := 20.0
const V_ONDA := 0.8                    # s para a onda chegar ao raio
const V_DURACAO := 10.0
const V_DANO_TIQUE := 4.0
const V_TIQUE := 0.5
const V_TETO := 64.0
const V_LENTO := 0.6
const V_RESIDUAL := 3.0                # s que o seco dura depois de sair da área
# ---- passiva
const CURA_DO_DANO := 0.12
const DRENO_DE_ENERGIA := 0.10
## Empurrão horizontal dos golpes de contato (escala das outras frutas).
const ELEVACAO_DO_EMPURRAO := 0.3


## Dano que o teto por alvo ainda permite.
static func permitido(tomado: float, quer: float, teto: float) -> float:
	return clampf(teto - tomado, 0.0, quer)


## Escala do efeito que cresce enquanto a tecla está segurada (0,45 → 1 em `crescer` s).
static func escala_segurando(idade: float, crescer: float) -> float:
	return lerpf(0.45, 1.0, clampf(idade / maxf(crescer, 0.05), 0.0, 1.0))


## Raio da onda do Ground Secco `t` segundos depois de soltar (0 → V_RAIO em V_ONDA; depois constante).
static func raio_da_onda(t: float) -> float:
	return V_RAIO * clampf(t / V_ONDA, 0.0, 1.0)


## Quanto do deserto ainda aparece `t` s depois de soltar (some nos últimos 2 s).
static func opacidade_do_deserto(t: float) -> float:
	return clampf((V_DURACAO - t) / 2.0, 0.0, 1.0)


static func cura_da_passiva(dano: float) -> float:
	return dano * CURA_DO_DANO


static func dano_total(t: String) -> float:
	match t:
		"Z": return Z_DANO
		"X": return X_TETO
		"C": return C_TETO
		"V": return V_TETO
	return 0.0
