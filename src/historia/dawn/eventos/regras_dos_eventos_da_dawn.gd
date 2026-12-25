class_name RegrasDosEventosDaDawn
extends RefCounted
# ============================================================================
#  REGRAS DOS EVENTOS DA DAWN ISLAND — lógica pura, sem cena (04/12/2026).
#
#  Pedido do dono: "eventos na própria ilha para atrair a atenção e entusiasmo do jogador". Plano: docs/DAWN_FAUNA_E_EVENTOS_PLANO.md §3.
#  Aqui fica SÓ a agenda (qual evento pode começar agora) e a conta dos prêmios; quem monta bichos, avisos e câmera são os nós
#  `Evento*` e o `EventosDaDawn`. Tempos em segundos REAIS (o dia do jogo dura 24 min = 1440 s, `CicloDiaNoite.DURACAO_DO_DIA`).
# ============================================================================

const DIA_REAL := 1440.0

## Cada evento: quando pode acontecer, quanto dura no máximo e a recarga depois que acaba (ganhando ou não).
const EVENTOS := {
	"javali_rei": {"nome": "Caçada ao Javali-Rei", "quando": "dia", "duracao": 360.0, "recarga": DIA_REAL},
	"estouro": {"nome": "Estouro da Fazenda", "quando": "dia", "duracao": 180.0, "recarga": DIA_REAL * 0.5},
	"matilha": {"nome": "Matilha da Lua", "quando": "noite", "duracao": 0.0, "recarga": DIA_REAL},     # dura até amanhecer
}
## O jogador precisa estar na ilha há tanto tempo antes do 1º evento (chegar e já levar um susto não deixa ver a vila).
const ESPERA_NA_ILHA := 120.0
## De quanto em quanto tempo a agenda sorteia, e a chance de começar algo quando há evento pronto (não vira relógio previsível).
const INTERVALO_DE_SORTEIO := 30.0
const CHANCE_POR_SORTEIO := 0.4

## Estouro da Fazenda: prêmio por bicho devolvido e o bônus por devolver todos.
const XP_POR_BICHO := 100
const MOEDAS_POR_BICHO := 20
const XP_DE_BONUS_COMPLETO := 300

## Bônus dos chefes de evento por cima do XP normal do abate (que já vem da `PopulacaoDeAnimais` pela dificuldade).
const PREMIO_DOS_CHEFES := {
	"javali_rei": {"xp": 1500, "moedas": 200, "comida": "carne_assada", "quantidade": 4},
	"lobo_alfa": {"xp": 1200, "moedas": 150, "comida": "carne_assada", "quantidade": 3},
}

## A tabela que vale nesta agenda (a da Dawn por padrão; a 1ª e a 2ª ilha trocam pela sua, `EventosDasIlhas`).
var eventos: Dictionary = EVENTOS
var recargas := {}          # id -> s restantes
var tempo_na_ilha := 0.0
var _relogio := INTERVALO_DE_SORTEIO


## Passa o tempo (só conta a estadia quando o jogador está na Dawn; as recargas correm sempre).
func passar(delta: float, na_ilha: bool) -> void:
	for id in recargas.keys():
		recargas[id] = maxf(0.0, float(recargas[id]) - delta)
	tempo_na_ilha = tempo_na_ilha + delta if na_ilha else 0.0
	_relogio -= delta


## Pode começar agora (sem sorte): recarga zerada e hora certa.
func pronto(id: String, noite: bool) -> bool:
	if not eventos.has(id) or float(recargas.get(id, 0.0)) > 0.0:
		return false
	if eventos[id]["quando"] == "qualquer":
		return true
	return (eventos[id]["quando"] == "noite") == noite


## Os eventos que podem começar agora, na ordem da tabela.
func candidatos(noite: bool) -> Array[String]:
	var lista: Array[String] = []
	for id: String in eventos:
		if pronto(id, noite):
			lista.append(id)
	return lista


## Sorteio da agenda: "" = nada agora. Só a cada `INTERVALO_DE_SORTEIO`, depois da `ESPERA_NA_ILHA`, sem outro evento ativo.
## `sorte` ∈ [0, 1) (o chamador passa `randf()`; o teste passa valores fixos).
func escolher(noite: bool, ha_evento_ativo: bool, sorte: float) -> String:
	if _relogio > 0.0:
		return ""
	_relogio = INTERVALO_DE_SORTEIO
	if ha_evento_ativo or tempo_na_ilha < ESPERA_NA_ILHA:
		return ""
	var lista := candidatos(noite)
	if lista.is_empty() or sorte >= CHANCE_POR_SORTEIO:
		return ""
	# Mesmo número de sorte escolhe o evento (dentro da faixa da chance): sem segundo sorteio para o teste controlar tudo.
	return lista[mini(int(sorte / CHANCE_POR_SORTEIO * lista.size()), lista.size() - 1)]


func terminou(id: String) -> void:
	if eventos.has(id):
		recargas[id] = float(eventos[id]["recarga"])


static func premio_do_estouro(devolvidos: int, total: int) -> Dictionary:
	var n := clampi(devolvidos, 0, maxi(total, 0))
	var xp := n * XP_POR_BICHO + (XP_DE_BONUS_COMPLETO if total > 0 and n == total else 0)
	return {"xp": xp, "moedas": n * MOEDAS_POR_BICHO, "completo": total > 0 and n == total}
