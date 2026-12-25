# Baratie — 7ª parada da jornada (10/12/2026)

Mangá cap. 42–68. Arco do Don Krieg: o prato do Gin, a abordagem, o Pearl, o Gin, o Don Krieg e a saída do Sanji.

## Decisão: navio-ilha com platô escondido
- Escolhido: placa de ilha normal, relevo submerso e um **platô de terreno sob o convés** (`gerar_ilha_baratie.gd`, `_altura_final`);
  o navio é um modelo só, por cima. NPCs, inimigos, marcadores e streaming funcionam sem caso especial.
- Rejeitado: NPCs e lutas sobre a colisão do modelo, sem terreno — exigiria mudar o gerador e cada "pé no chão".
- Custo: convés sempre plano e numa altura só (2,28). **Gatilho para revisitar:** andares jogáveis ou o salão por dentro (folhas B2).
- A placa fica afundada (`y = −3`). O oceano só considera terra as bases que emergem (`TOPO_MINIMO_DE_TERRA`).

## Feito
- Navio próprio (`tools/blender/construcoes_baratie.py`): casco das folhas B1, plataformas-ringue da B3, proa de peixe, píer a boreste.
- Arco `src/historia/baratie/arco_do_krieg.gd`: 5 missões; o Sanji entra na tripulação no fim.
- Zeff e Sanji como moradores; rota liberada por `o_going_merry` (`ilha_setima`, com preenchimento de save antigo).
- Teste `tools/dev_tests/test_baratie_arco.gd`; fotos `tools/dev_tests/run_captura_baratie.sh`.

## O que falta
- Playtest: dificuldade (Pearl ×4, Gin ×3, Krieg ×3,5, nível de referência 13) e como é cair na água e voltar pela escada.
- Pearl é um capanga com o nome dele. Zeff e Sanji já têm peças próprias (`tools/blender/baratie_visual.py`), sem a perna de pau.
- Galeão destruído do Krieg (B4), salão e cozinha (B2) e a cena do Mihawk com o Zoro.
- Zeff e Sanji reaproveitam o GLB provisório de morador no catálogo (a aparência vem do sistema de personalização).
