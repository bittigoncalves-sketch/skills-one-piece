# Thriller Bark — 19ª parada (esqueleto, 11/12/2026)

Mangá cap. 442–489. Liberada por `rumo_ao_mar_livre` (Enies Lobby). Estado: esqueleto jogável montado sem folhas do Codex (pedidas em #547), reusando as peças `el_*` de Enies Lobby como substitutas.

- Anexo `mapas/historia/thriller_bark.json`, centro (13100, 1200), meia 160. Arco `ArcoDeThrillerBark`, 5 missões (a_nevoa_sobre_o_mar, o_cemiterio_inquieto [capitão + 3 guardas], a_mansao_gotica, o_salao_das_sombras, rumo_a_luz_do_sol), dadas por `npc_comida`. Sem personagens do mangá; inimigos de catálogo.
- Testes: `test_thriller_bark_arco` 25/25; streaming espera 26 ilhas.

## Falta (gatilho: folhas Codex #547)
- Casco/proa/popa do navio-ilha, cemitério, mansão gótica, névoa e luz. Trocar as peças `el_*` pelas próprias (`tb_*`). Captura de jogo e playtest.

## Atualização 11/12 (peças próprias, sem as folhas #547)
- Modeladas em `tools/blender/construcoes_thriller_bark.py` (arquitetura gótica original: pedra escura, casco de madeira, telhados roxos): `tb_mansao` (54×34 m), `tb_cemiterio` (cerca, lápides, mausoléu, árvores mortas), `tb_proa` (casco com rampa, mastro, caveira de proa), `tb_salao` (torre sombria 48 m). Substituíram as `el_*`; o fosso foi removido. Captura de jogo 11/12 confirma.
- Falta: névoa/iluminação sombria, casco/popa do navio-ilha inteiro, folhas #547 (trocar por elas se chegarem), playtest.

## Atualização 11/12 (folhas Codex #549 chegaram)
- Comparei com T2/T3: as peças próprias já seguem a linguagem (pedra escura, telhados roxos, cerca, mausoléus, árvores mortas). Refinei `tb_mansao` (pátio murado com 4 torreões, arco de portão, rosácea acesa; 54×46 m) e `tb_cemiterio` (arco de entrada, 2º mausoléu de telhado roxo, mais lápides).
- Divergências: casco da T1 é alongado e a T4 mais arredondada (folhas inconsistentes); o navio-ilha inteiro e a névoa seguem como pendência.
