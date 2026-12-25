# Riki Riki no Mi — código nativo (06/12/2026)
Refeita SEM Skills Builder: `src/combat/akumas/` (ver `docs/frutas/mori_mori.md`). Id do jogo: `riki_riki`.
Passiva (`AkumaRegras.PASSIVA`, aplicada em `ModoHistoria._aplicar_passiva_do_builder`): corpo ×1,3, dano ×1,25 (meta `passiva_dano`, lida em `AkumaAcerto.ferir` e no soco), defesa 0,8 (recebe ×1,25).
Z Investida de Ombro (9 m, atira o alvo) · X Arremesso de Bloco (arranca 6 blocos, junta a pedra 0,55 s e atira com gravidade; explode 4 m) · C Pisão (choque de 6,5 m, rachadura, atira) · V Terremoto de Força (dois choques: 9 m e 13 m). Pedra: `assets/akumas_vfx/riki_pedra.glb`. Referência: `art_src/references/akuma_remake_codex/riki/`.
Teste: `tools/dev_tests/test_akumas_nativas.gd`. Números PROVISÓRIOS até o playtest.
