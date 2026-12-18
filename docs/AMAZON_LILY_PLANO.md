# Amazon Lily — 21ª parada (11/12/2026)

Mangá cap. 514–524. Liberada por `rumo_ao_fundo_do_mar` (Sabaody). Peças próprias de arquitetura original; folhas #551 do Codex pedidas, ainda pendentes.

- Anexo `mapas/historia/amazon_lily.json`, centro (14700, 1200), meia 160, solo natural. Arco `ArcoDeAmazonLily`, 5 missões (a_ilha_da_selva, as_guardas_da_selva [capitã + 3 guardas], a_vila_nas_arvores, a_arena_da_ilha, rumo_ao_mar_aberto), `npc_comida`. Sem personagens do mangá.
- Peças (`tools/blender/construcoes_amazon_lily.py`): `am_arvore` (39 m, plataforma), `am_cabana` (palha sobre pilotis), `am_palacio` (templo escalonado, serpentes), `am_arena` (arquibancadas). Captura de jogo 11/12. Testes: `test_amazon_lily_arco` 25/25; streaming espera 28 ilhas.

## Falta (gatilho: folhas #551)
- Pontes de corda entre as árvores, formato de lírio da ilha, vila em múltiplas árvores; refazer pelas folhas; playtest.

## Atualização 11/12 (folhas Codex #553 chegaram)
- Refinei pelas folhas A1/A3 (`art_src/references/amazon_lily_codex/`): palácio com salão creme, telhado vermelho em 5 camadas, alas, serpentes de pedra e escadaria; arena com pavilhões de telha vermelha nos cantos e serpentes à entrada; árvore com varanda extra.
- Divergências: a arena é quadrada (folha: circular); as serpentes são colunas escalonadas; pontes de corda entre árvores, cachoeiras e a forma de lírio (A2/A4) seguem pendentes; o Codex avisa que a vista geral foi gerada à parte e pede conciliar implantação, acesso e colisões.
