# Arlong Park — 8ª parada da jornada (10/12/2026)

Mangá cap. 69–95. A Vila Cocoyasi, o pedido da Nami, Hatchan e Chu, Kuroobi, Arlong e a entrada da Nami no bando.

## Decisão: arco sobre a ilha que já existe
- Usa a **Arlong Island** de 02/12 (`gerar_ilha_arlong.gd`); só entraram três moradores no cais (Nojiko, Genzo, Nami) no lugar de
  dois homens-peixe. Rejeitado: ilha nova — duplicaria o parque.
- Os chefes (Hatchan, Chu, Kuroobi, Arlong) nascem **só durante a missão**; a regra de 02/12 (sem chefe solto no mapa) segue valendo.
- Facção `pirata:arlong` (a mesma dos homens-peixe do parque), para não brigarem entre si.

## Feito
- `src/historia/arlong_park/arco_do_arlong.gd`: 6 missões; a Nami entra na tripulação no fim.
- Rota liberada por `rumo_ao_all_blue` (`ilha_oitava`, com preenchimento de save antigo).
- Teste `tools/dev_tests/test_arlong_arco.gd`; fotos `tools/dev_tests/run_captura_arlong.sh`.

## Arte (11/12, folhas Codex em `art_src/references/arlong_codex/`)
- `tools/blender/construcoes_arlong.py` (10 modelos `al_*`) + `registrar_construcoes_arlong.gd`: torre, portão-tubarão, muralha,
  torreões, piscina, quiosques, palmeiras, casa da Bellemere, laranjal e moinho. Pátio calçado (`PATIO`, solo "calcada").
- `tools/blender/arlong_visual.py`: quepe e rosto do Genzo, faixa da Nojiko.
- Armadilha: o chão em meio-blocos passa até 0,15 m da base do modelo; peça baixa (espelho d'água) precisa de ≥ 0,4 m.
- Fotos em `art_src/validation/arlong_park/jogo/`.

## Verificação (11/12)
Arco 32/32; Baratie 34/34; streaming, anexos, NPCs no chão, localizador, missões e aparência passaram. Fora do arco:
`test_ilhas_mine_piece` 43/44 (navio da Alvida, já falhava antes), `test_central_de_janelas` falha no tamanho da aba Pets
(arquivo de UI de 19/11, não tocado aqui; causa não investigada), `test_reputacao_moradores_cartazes` falhou 1× e passou 46/0 de novo.

## O que falta
- Playtest: dificuldade (oficiais ×2,6, Kuroobi ×3, Arlong ×3,5, nível 15) com os homens-peixe soltos no pátio.
- Modelos próprios de Arlong, Hatchan, Kuroobi, Chew (folhas A3; hoje usam os do mod) e Nami (hoje peças do catálogo).
- Sala dos mapas e a cena do Arlong destruindo o desenho.
