# Jaya — 15ª parada (11/12/2026)

Mangá cap. 218–236: a cidade onde sonhar é piada, a história de Noland, o sino dourado.

## Decisões
- Anexo `mapas/historia/jaya.json`, centro (9900, 1200), meia 160. Liberada por `a_liberdade_de_alabasta` (Alabasta).
- Arco `src/historia/jaya/arco_de_jaya.gd`, 5 missões, dadas pelo NPC `npc_cricket` (ficha/visual/catálogo; GLB provisório copiado do `npc_genzo`):
  bar de Mock Town (cena) → bando do Bellamy (chefe + 3 piratas) → ruína de Noland (cena) → sino (cena) → partida para o Knock Up Stream.
- Mock Town provisória com o saloon e as casas de Whiskey Peak (`wp_*`); modelos próprios quando chegarem as folhas J1–J3 (pedido #539 ao Codex).
- Skypiea NÃO está no plano (a última missão só encerra o arco).

## Feito
- Gerador, decoração (370 plantas), arco, fiação, `test_jaya_arco.gd` 25/25, `run_captura_jaya.sh`.

## Falta (gatilhos)
- Cenário próprio: bar, cadafalso, ruína de ouro, estaca do sino, cabana do Cricket (quando as folhas #539 chegarem).
- Playtest (nível 29). Decidir Skypiea só depois do playtest das ilhas atuais.
