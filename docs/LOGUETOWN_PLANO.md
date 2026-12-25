# Loguetown — 9ª parada da jornada (11/12/2026)

Mangá cap. 96–100: as espadas do Zoro, o cadafalso, a vingança de Buggy e Alvida, Tashigi, Smoker e a tempestade.

## Decisões
- Ilha nova em anexo (`mapas/historia/loguetown.json`, centro 3050, 1200), liberada por `a_navegadora` (`ilha_nona`).
- Inimigos do arco são `raid:loguetown`: atacam o jogador mesmo do lado da Marinha e não brigam entre si.
- Smoker não é para vencer (vida ×8): a missão é chegar ao píer.
- Costa recortada: a placa-base fica 0,98 m abaixo do zero (sob as ondas) e `oceano_historia.gd` não deixa essa placa baixar o
  mar. Antes aparecia como laje verde na água (Orange Town e Syrup também; corrigidas em 11/12). Shells Town não foi conferida:
  GATILHO — regenerar quando alguém mexer nela.

## Feito
- `tools/mapa_ilha/gerar_ilha_loguetown.gd`, `src/historia/loguetown/arco_de_loguetown.gd` (5 missões).
- `tools/blender/construcoes_loguetown.py` (11 modelos `lg_*`, folhas L1–L2 em `art_src/references/loguetown_codex/`).
- NPC Ipponmatsu. Teste `test_loguetown_arco.gd` (28/28); fotos `run_captura_loguetown.sh`.

## O que falta
- Playtest: dificuldade (nível 17), subida da escada do cadafalso e a fuga do Smoker.
- Modelo próprio do Ipponmatsu (folha L3; hoje peças do catálogo). Smoker e Tashigi usam os do mod.
- Arco do norte e bar Gold Roger sem interação; o píer do catálogo aparece só como postes sobre a areia.
- Zoro com as espadas novas (muda o tripulante) e a travessia da Reverse Mountain (10ª parada).
