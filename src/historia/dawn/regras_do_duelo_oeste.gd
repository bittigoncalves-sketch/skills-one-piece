class_name RegrasDoDueloOeste
extends RefCounted
# ============================================================================
#  DUELO DE VELHO OESTE (Dawn Island, 03/12/2026 — pedido do dono): as REGRAS, sem cena nem tela (testáveis headless).
#    1) Aparece um Z enorme: apertar Z `pedidos` vezes, número sorteado entre 3 e 10 e NUNCA mostrado, em até 2 s. Não chegar = derrota.
#    2) Z certo → câmera lenta; o jogador tem 1,5 s REAIS para clicar no Higuma. O 1º clique é o tiro: acertou = vitória, errou = derrota.
#       Passar do tempo = o Higuma atira primeiro = derrota.
#  Tempos em segundos REAIS (quem chama mede com relógio de parede; `Engine.time_scale` não entra aqui).
# ============================================================================
enum Fase { Z, MIRA, VITORIA, DERROTA }

const MIN_APERTOS := 3
const MAX_APERTOS := 10
const TEMPO_DO_Z := 5.0           # 03/12/2026: o dono pediu 5 s (era 2 s)
const TEMPO_DA_MIRA := 1.5

var fase := Fase.Z
var pedidos := 0                 # quantos Z são precisos (escondido do jogador)
var feitos := 0
var tempo_na_fase := 0.0
var motivo := ""                 # derrota: "z_lento" | "errou" | "lento"


func _init(rng: RandomNumberGenerator = null) -> void:
	var r := rng if rng != null else RandomNumberGenerator.new()
	if rng == null:
		r.randomize()
	pedidos = r.randi_range(MIN_APERTOS, MAX_APERTOS)


func acabou() -> bool:
	return fase == Fase.VITORIA or fase == Fase.DERROTA


## Um aperto de Z. Devolve true se foi o que completou a sequência (a mira começa).
func apertar_z() -> bool:
	if fase != Fase.Z:
		return false
	feitos += 1
	if feitos >= pedidos:
		_ir(Fase.MIRA)
		return true
	return false


## O tiro do jogador (só o primeiro clique da mira conta).
func atirar(acertou: bool) -> void:
	if fase != Fase.MIRA:
		return
	if acertou:
		_ir(Fase.VITORIA)
	else:
		motivo = "errou"
		_ir(Fase.DERROTA)


## Passa o relógio real. Devolve true se a fase mudou por tempo esgotado.
func passar(segundos: float) -> bool:
	if acabou():
		return false
	tempo_na_fase += segundos
	if fase == Fase.Z and tempo_na_fase > TEMPO_DO_Z:
		motivo = "z_lento"
		_ir(Fase.DERROTA)
		return true
	if fase == Fase.MIRA and tempo_na_fase > TEMPO_DA_MIRA:
		motivo = "lento"
		_ir(Fase.DERROTA)
		return true
	return false


## 0..1: quanto da janela da fase atual já passou (a HUD e o saque do Higuma usam).
func fracao() -> float:
	match fase:
		Fase.Z: return clampf(tempo_na_fase / TEMPO_DO_Z, 0.0, 1.0)
		Fase.MIRA: return clampf(tempo_na_fase / TEMPO_DA_MIRA, 0.0, 1.0)
	return 1.0


func _ir(f: Fase) -> void:
	fase = f
	tempo_na_fase = 0.0
