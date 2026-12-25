# Enies Lobby — 18ª parada (esqueleto, 11/12/2026)

Mangá cap. 375–430. Liberada por `rumo_a_nova_aventura` (Water 7). Estado: esqueleto jogável com peças provisórias (praça, estaleiro e cabana de Jaya); referências de ambiente pedidas ao Codex (#545).

- Anexo `mapas/historia/enies_lobby.json`, centro (12300, 1200), meia 160, solo calçada. Arco `ArcoDeEniesLobby`, 5 missões (a_ilha_da_justica, a_travessia_da_ponte [capitão + 3 guardas], o_tribunal, a_torre_da_justica, rumo_ao_mar_livre), dadas por `npc_comida`. Só ambiente e inimigos de catálogo; sem modelar personagens do mangá.
- Testes: `test_enies_lobby_arco` 25/25; streaming espera 25 ilhas.

## Feito (11/12): torre, portão, ponte (60 m, solta) e tribunal em arquitetura própria (`construcoes_enies_lobby.py`), sem as folhas. Fosso (`_e_canal`, y=100) e ponte el_ponte colocada; captura 11/12 confirma a travessia. Falta (gatilho: folhas #545)
- Torre da justiça, portão, ponte sobre a cachoeira, pátio com tribunal e prisão, cachoeira circular (canal em anel via gancho `_e_canal`). Captura do jogo desta ilha e playtest.

## Atualização 11/12 (folhas Codex #546 chegaram)
- Peças refeitas das folhas E1–E3 (`art_src/references/enies_lobby_codex/`): complexo da torre (muralha, 4 torres de canto, corpo escalonado com telhados azuis, 66×51 m), tribunal com pátio e prisão escura (50×38 m), portão com torreões e ponte da Esperança (60 m: arcadas, cascatas, trecho levadiço de ferro e torres de ponta). Captura do jogo confirma.
- Divergências deliberadas: escala do jogo (folhas dizem 325 m/1.200 m); torre da E1 e vista E4 divergem entre si — segui a E1 para a torre. Ponte levadiça não anima (só visual); fosso é linear em y=100, não o anel da E4.
- Falta: cachoeira circular real (E4), levadiço funcional, playtest. Gatilho: após playtest das pontes.
