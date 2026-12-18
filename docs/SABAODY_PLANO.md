# Arquipélago Sabaody — 20ª parada (11/12/2026)

Mangá cap. 497–513. Liberada por `rumo_a_luz_do_sol` (Thriller Bark). Peças próprias de arquitetura original (sem as folhas #548 do Codex, ainda pendentes).

- Anexo `mapas/historia/sabaody.json`, centro (13900, 1200), meia 160, solo natural. Arco `ArcoDeSabaody`, 5 missões (a_floresta_de_bolhas, os_cacadores_do_arquipelago [capitão + 3 guardas], a_casa_de_leilao, o_cais_dos_navios_cobertos, rumo_ao_fundo_do_mar), `npc_comida`. Sem personagens do mangá.
- Peças (`tools/blender/construcoes_sabaody.py`): `sb_mangue` (42 m), `sb_bolha` (casa-bolha), `sb_leilao` (casa de leilão com cúpula). Captura de jogo 11/12 confirma. Testes: `test_sabaody_arco` 25/25; streaming espera 27 ilhas.

## Falta
- Bolhas animadas subindo das raízes, bairros numerados, cais dos navios cobertos, Red Line ao fundo; refazer das folhas #548 se chegarem. Playtest.

## Atualização 11/12 (folhas Codex #550 chegaram)
- Refinei as peças pelas folhas S1/S2 (`art_src/references/sabaody_codex/`): casa-bolha colorida de dois andares com toldo e cúpula translúcida em camadas; casa de leilão rosa/dourada com alas amarelas e cúpula pastel de 6 camadas; copa do mangue mais larga.
- Divergências/Falta: cúpulas são caixas opacas escalonadas (sem transparência real, validar custo antes de ativar); cais da folha S4 é bacia fechada, projetar abertura para o navio; Red Line/Mary Geoise (S3) e bolhas animadas pendentes.
