# Little Garden — 12ª parada (11/12/2026)

Mangá cap. 115–129: a ilha pré-histórica, o duelo de cem anos de Dorry e Brogy, o Mr. 3.

## Decisões
- Anexo `mapas/historia/little_garden.json`, centro (7500, 1200), meia 150, mata densa (≈540 peças de decoração).
- Liberada por `rumo_a_alabasta` (Whiskey Peak). Arco `src/historia/little_garden/arco_de_little_garden.gd`, 5 missões,
  todas dadas pela Vivi (tripulante canônica nesta etapa): banquete → duelo (Dorry+Brogy, dois chefes) → Mr. 3 + 2 agentes → brinde → partida para Drum.
- Mr. 3 usa PROVISORIAMENTE o modelo do Mr. 1 (não há modelo do Mr. 3). Miss Goldenweek fica de fora.
- Gigantes: modelos `mp_dorry` / `mp_brogy` do catálogo.

## Feito
- `tools/blender/construcoes_little_garden.py`: casa dos gigantes, mesa, barril, ninho com ovos, samambaia, árvore colossal, vulcão (folhas #534 em `art_src/references/littlegarden_codex/`).
- Gerador, decoração, arco, fiação (ilhas, missões, progressão, save, loja, bússola), teste 24/24, capturas.

## Falta (gatilhos)
- Playtest (nível 23).
- Modelos próprios de Dorry, Brogy, Mr. 3 e Miss Goldenweek (folhas L3 prontas).
- 3 avisos "estrada cortando construção" (campo): ajustar o caminho do acampamento se atrapalhar no playtest.
- Dinossauros como fauna da ilha (ainda sem inimigos de mata).
- Próxima parada: Drum Island (13ª).
