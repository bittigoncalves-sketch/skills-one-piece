# Tashigi e Doll • combate

[Assistir à sequência com som](../tashigi_e_doll/previas/combate.mp4) · [Ver as 60 poses de ação](../tashigi_e_doll/previas/combate.png) · [Consultar o guia de animação e golpes](../tashigi_e_doll/LEIA.md)

| Personagem | Modelo de descanso | Cena de combate | Biblioteca | Vistas |
| --- | --- | --- | --- | --- |
| Tashigi | [Blender](../tashigi_e_doll/tashigi/tashigi.blend) · [GLB](../tashigi_e_doll/tashigi/tashigi.glb) | [Blender](../tashigi_e_doll/tashigi/combate_tashigi.blend) | [GLB animado](../tashigi_e_doll/tashigi/combate_tashigi.glb) | [Ficha](../tashigi_e_doll/previas/tashigi.png) |
| Doll | [Blender](../tashigi_e_doll/doll/doll.blend) · [GLB](../tashigi_e_doll/doll/doll.glb) | [Blender](../tashigi_e_doll/doll/combate_doll.blend) | [GLB animado](../tashigi_e_doll/doll/combate_doll.glb) | [Ficha](../tashigi_e_doll/previas/doll.png) |

A [Shigure](../tashigi_e_doll/tashigi/shigure.glb) e a [bainha](../tashigi_e_doll/tashigi/bainha.glb) têm pivôs próprios. Nas duas cenas da Tashigi, a coleção 04 contém os dois objetos editáveis. A Doll usa dois ossos adicionais no sobretudo. A versão anterior da personagem permanece separada.

## Tashigi em terceira pessoa

[Comparar as duas câmeras em vídeo](../tashigi_e_doll/previas/tashigi_duas_cameras.mp4) · [Rever os lançamentos em câmera lenta](../tashigi_e_doll/previas/tashigi_lancamentos_lento.mp4) · [Ver os oito movimentos](../tashigi_e_doll/previas/tashigi_duas_cameras.png) · [Conferir as duas mãos no cabo](../tashigi_e_doll/previas/pegada_tashigi.png)

A Shigure mede 1,10 m, incluindo o cabo de 28,2 cm. O arco branco e azul tem curvatura também na direção transversal. O fio deixa um rastro independente que segue a lâmina. A câmera de ombro usa os parâmetros de distância e campo de visão do jogo e uma inclinação de 10° escolhida para a prévia.

Para importar no Godot, use 45 fps para a Tashigi e 30 fps para a Doll. A nova velocidade da Tashigi já está nos tempos do GLB. Reproduza em 1×. A mão esquerda do rig de combate da Tashigi é filha de Weapon_R. Isso mantém os dois pontos do cabo fixos entre as chaves.

## Doll em movimento

[Assistir aos 52 movimentos](../tashigi_e_doll/previas/doll_movimentos.mp4) · [Consultar o painel de poses](../tashigi_e_doll/previas/doll_movimentos.png)

A Doll tem 71 ossos. Os dois ossos da capa acompanham o tronco em tempos diferentes. As tomadas de exploração incluem objetos de demonstração. Os ciclos indicados abaixo devem ser habilitados no importador. Cada repetição usa o deslocamento acumulado no osso Raiz.

## Tashigi por movimento

| Nº | Vídeo | Ação no GLB | Quadros no Blender | Contatos locais | Ciclo |
| --- | --- | --- | --- | --- | --- |
| 01 | [Dash](../tashigi_e_doll/previas/tashigi/01_dash.mp4) · [Ombro](../tashigi_e_doll/previas/tashigi/terceira_pessoa/01_dash.mp4) | `dash` | 1–31 | — | — |
| 02 | [Pulo](../tashigi_e_doll/previas/tashigi/02_pulo.mp4) · [Ombro](../tashigi_e_doll/previas/tashigi/terceira_pessoa/02_pulo.mp4) | `pulo` | 32–75 | — | — |
| 03 | [Corte veloz • solo](../tashigi_e_doll/previas/tashigi/03_corte_veloz_solo.mp4) · [Ombro](../tashigi_e_doll/previas/tashigi/terceira_pessoa/03_corte_veloz_solo.mp4) | `corte_veloz_solo` | 76–112 | 15 | — |
| 04 | [Corte veloz • ar](../tashigi_e_doll/previas/tashigi/04_corte_veloz_ar.mp4) · [Ombro](../tashigi_e_doll/previas/tashigi/terceira_pessoa/04_corte_veloz_ar.mp4) | `corte_veloz_ar` | 113–149 | 15 | — |
| 05 | [Corte aéreo • solo](../tashigi_e_doll/previas/tashigi/05_corte_aereo_solo.mp4) · [Ombro](../tashigi_e_doll/previas/tashigi/terceira_pessoa/05_corte_aereo_solo.mp4) | `corte_aereo_solo` | 150–194 | 27 | — |
| 06 | [Corte aéreo • ar](../tashigi_e_doll/previas/tashigi/06_corte_aereo_ar.mp4) · [Ombro](../tashigi_e_doll/previas/tashigi/terceira_pessoa/06_corte_aereo_ar.mp4) | `corte_aereo_ar` | 195–239 | 27 | — |
| 07 | [Corte lateral • solo](../tashigi_e_doll/previas/tashigi/07_corte_lateral_solo.mp4) · [Ombro](../tashigi_e_doll/previas/tashigi/terceira_pessoa/07_corte_lateral_solo.mp4) | `corte_lateral_solo` | 240–284 | 27 | — |
| 08 | [Corte lateral • ar](../tashigi_e_doll/previas/tashigi/08_corte_lateral_ar.mp4) · [Ombro](../tashigi_e_doll/previas/tashigi/terceira_pessoa/08_corte_lateral_ar.mp4) | `corte_lateral_ar` | 285–329 | 27 | — |

## Doll por movimento

| Nº | Vídeo | Ação no GLB | Quadros no Blender | Contatos locais | Ciclo |
| --- | --- | --- | --- | --- | --- |
| 01 | [Dash](../tashigi_e_doll/previas/doll/01_dash.mp4) | `dash` | 1–31 | — | — |
| 02 | [Pulo](../tashigi_e_doll/previas/doll/02_pulo.mp4) | `pulo` | 32–75 | — | — |
| 03 | [Soco • solo](../tashigi_e_doll/previas/doll/03_soco_solo.mp4) | `soco_solo` | 76–112 | 15 | — |
| 04 | [Soco • ar](../tashigi_e_doll/previas/doll/04_soco_ar.mp4) | `soco_ar` | 113–149 | 15 | — |
| 05 | [Metralhadora • solo](../tashigi_e_doll/previas/doll/05_metralhadora_solo.mp4) | `metralhadora_solo` | 150–204 | 12, 15, 18, 21, 24, 27, 30, 33, 36, 39 | — |
| 06 | [Metralhadora • ar](../tashigi_e_doll/previas/doll/06_metralhadora_ar.mp4) | `metralhadora_ar` | 205–259 | 12, 15, 18, 21, 24, 27, 30, 33, 36, 39 | — |
| 07 | [Repouso](../tashigi_e_doll/previas/doll/07_idle.mp4) | `idle` | 260–314 | — | Sim |
| 08 | [Caminhada](../tashigi_e_doll/previas/doll/08_walk.mp4) | `walk` | 315–347 | — | Sim |
| 09 | [Corrida](../tashigi_e_doll/previas/doll/09_run.mp4) | `run` | 348–370 | — | Sim |
| 10 | [Disparada](../tashigi_e_doll/previas/doll/10_sprint.mp4) | `sprint` | 371–389 | — | Sim |
| 11 | [Recuo](../tashigi_e_doll/previas/doll/11_backpedal.mp4) | `backpedal` | 390–418 | — | Sim |
| 12 | [Passo à esquerda](../tashigi_e_doll/previas/doll/12_strafe_l.mp4) | `strafe_l` | 419–445 | — | Sim |
| 13 | [Passo à direita](../tashigi_e_doll/previas/doll/13_strafe_r.mp4) | `strafe_r` | 446–472 | — | Sim |
| 14 | [Meia-volta](../tashigi_e_doll/previas/doll/14_turn.mp4) | `turn` | 473–493 | — | — |
| 15 | [Agachar](../tashigi_e_doll/previas/doll/15_crouch.mp4) | `crouch` | 494–514 | — | — |
| 16 | [Passo furtivo](../tashigi_e_doll/previas/doll/16_crouch_walk.mp4) | `crouch_walk` | 515–547 | — | Sim |
| 17 | [Saltar](../tashigi_e_doll/previas/doll/17_jump.mp4) | `jump` | 548–566 | — | — |
| 18 | [Queda livre](../tashigi_e_doll/previas/doll/18_fall.mp4) | `fall` | 567–591 | — | — |
| 19 | [Amortecer pouso](../tashigi_e_doll/previas/doll/19_land.mp4) | `land` | 592–611 | — | — |
| 20 | [Deslize](../tashigi_e_doll/previas/doll/20_slide.mp4) | `slide` | 612–641 | — | — |
| 21 | [Rolamento](../tashigi_e_doll/previas/doll/21_roll.mp4) | `roll` | 642–670 | — | — |
| 22 | [Esquiva à esquerda](../tashigi_e_doll/previas/doll/22_dodge_l.mp4) | `dodge_l` | 671–691 | — | — |
| 23 | [Esquiva à direita](../tashigi_e_doll/previas/doll/23_dodge_r.mp4) | `dodge_r` | 692–712 | — | — |
| 24 | [Chute frontal](../tashigi_e_doll/previas/doll/24_kick.mp4) | `kick` | 713–740 | 12 | — |
| 25 | [Chute aéreo](../tashigi_e_doll/previas/doll/25_kick_air.mp4) | `kick_air` | 741–771 | 14 | — |
| 26 | [Rasteira](../tashigi_e_doll/previas/doll/26_sweep.mp4) | `sweep` | 772–801 | 14 | — |
| 27 | [Gancho ascendente](../tashigi_e_doll/previas/doll/27_uppercut.mp4) | `uppercut` | 802–828 | 13 | — |
| 28 | [Direto, cruzado e joelhada](../tashigi_e_doll/previas/doll/28_combo.mp4) | `combo` | 829–871 | 9, 18, 30 | — |
| 29 | [Guarda alta](../tashigi_e_doll/previas/doll/29_guard.mp4) | `guard` | 872–902 | — | Sim |
| 30 | [Bloqueio](../tashigi_e_doll/previas/doll/30_block.mp4) | `block` | 903–924 | 8 | — |
| 31 | [Desvio de punho](../tashigi_e_doll/previas/doll/31_parry.mp4) | `parry` | 925–945 | 9 | — |
| 32 | [Impacto leve](../tashigi_e_doll/previas/doll/32_hit_light.mp4) | `hit_light` | 946–962 | 4 | — |
| 33 | [Impacto pesado](../tashigi_e_doll/previas/doll/33_hit_heavy.mp4) | `hit_heavy` | 963–987 | 5 | — |
| 34 | [Atordoamento](../tashigi_e_doll/previas/doll/34_stun.mp4) | `stun` | 988–1024 | — | Sim |
| 35 | [Derrubada](../tashigi_e_doll/previas/doll/35_knockdown.mp4) | `knockdown` | 1025–1053 | 5, 21 | — |
| 36 | [Levantar](../tashigi_e_doll/previas/doll/36_get_up.mp4) | `get_up` | 1054–1087 | — | — |
| 37 | [Derrota](../tashigi_e_doll/previas/doll/37_ko.mp4) | `ko` | 1088–1127 | 7, 28 | — |
| 38 | [Soru](../tashigi_e_doll/previas/doll/38_soru.mp4) | `soru` | 1128–1154 | — | — |
| 39 | [Geppo](../tashigi_e_doll/previas/doll/39_geppo.mp4) | `geppo` | 1155–1187 | — | — |
| 40 | [Arranque no ar](../tashigi_e_doll/previas/doll/40_dash_air.mp4) | `dash_air` | 1188–1211 | — | — |
| 41 | [Flutuar](../tashigi_e_doll/previas/doll/41_swim_idle.mp4) | `swim_idle` | 1212–1248 | — | Sim |
| 42 | [Nado](../tashigi_e_doll/previas/doll/42_swim.mp4) | `swim` | 1249–1281 | — | Sim |
| 43 | [Mergulho](../tashigi_e_doll/previas/doll/43_dive.mp4) | `dive` | 1282–1316 | — | — |
| 44 | [Escalada](../tashigi_e_doll/previas/doll/44_climb.mp4) | `climb` | 1317–1353 | — | Sim |
| 45 | [Suspensão na borda](../tashigi_e_doll/previas/doll/45_hang.mp4) | `hang` | 1354–1390 | — | Sim |
| 46 | [Subir na borda](../tashigi_e_doll/previas/doll/46_mantle.mp4) | `mantle` | 1391–1426 | — | — |
| 47 | [Corrida na parede](../tashigi_e_doll/previas/doll/47_wall_run.mp4) | `wall_run` | 1427–1461 | — | — |
| 48 | [Salto sobre obstáculo](../tashigi_e_doll/previas/doll/48_vault.mp4) | `vault` | 1462–1493 | — | — |
| 49 | [Interagir](../tashigi_e_doll/previas/doll/49_interact.mp4) | `interact` | 1494–1520 | — | — |
| 50 | [Transportar caixa](../tashigi_e_doll/previas/doll/50_carry.mp4) | `carry` | 1521–1555 | — | Sim |
| 51 | [Pegar objeto](../tashigi_e_doll/previas/doll/51_pick_up.mp4) | `pick_up` | 1556–1585 | — | — |
| 52 | [Continência](../tashigi_e_doll/previas/doll/52_salute.mp4) | `salute` | 1586–1627 | — | — |

Os arquivos de [Tashigi](../tashigi_e_doll/tashigi/clipes.json) e [Doll](../tashigi_e_doll/doll/clipes.json) registram os contatos e a trajetória de Raiz por quadro. Para ajustar um movimento, use os marcadores do Blender. A prévia usa iluminação e halos do renderizador de estúdio. A aparência do brilho no jogo depende do material e do pós-processamento.

## Reconstrução

O [script do lote](../tashigi_e_doll/fonte/executar.sh) regenera os modelos, cenas, GLBs, sons e prévias a partir das fontes. Ele substitui as saídas geradas, inclusive alterações manuais nos arquivos Blender. Usa a base corpo_original, os módulos de frutas_12 e sons, Blender 5.2, Python 3, g++, FFmpeg, DejaVu Sans, Noto Serif CJK e Godot 4.6.3. A variável GODOT permite apontar outro caminho para o executável.
