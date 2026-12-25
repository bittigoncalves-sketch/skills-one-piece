# Folhas com pixels (12/12/2026)

Pedido do dono: pequenos "pixels" (cubinhos de vários tons de verde) saindo das folhas, **só da camada externa da copa**; referência `~/Downloads/folhas.png`. Relatório do Codex: `docs/RELATORIO_CODEX_GRAMA_FOLHAS.md`.

## O que foi feito
- `ArvoreVoxel.construir(..., pixels := true)` (opt-in; o coração e outras malhas de cubos não mudam): para cada face de célula de COPA voltada para o ar (a camada externa), sorteia por hash de (célula, face) um cubinho de 0,30–0,48 voxel que sobressai 0,12–0,52 voxel da face, em posição deslocada (nunca cobre a face). Chance 40% (22% nas faces de baixo). 5 faces por cubinho (a de trás fica dentro da folha).
- 3 tons relativos à cor da fruta, sem mudar a cor por fruta: `copa`, `copa_clara` (+14%) e a nova superfície `copa_escura` (−16%); `TreeAndFruitGenerator` e `tools/trocar_arvores_por_voxel.gd` mapeiam as três.
- Orçamento: `PIXEL_ORCAMENTO_TRIS` = 5800 (o `test_arvores_voxel_modelos` exige ≤ 6000 por modelo). Modelos grandes recebem menos pixels e os que já estão no teto, nenhum (`_fator_de_pixels`).
- Árvores da arena/`TreeAndFruitGenerator.create_tree_3d`: ganham pixels pelo gerador. Árvores do Modo História (.glb): regeradas em 12/12 com `tools/trocar_arvores_por_voxel.gd` (58 modelos, maior malha 5936 triângulos; backup da ferramenta em `art_src/backups/`). Para refazer: rodar a ferramenta, `--import`, `test_arvores_voxel_modelos`.
- Determinístico: mesma árvore → mesmos pixels. Colisão não muda (malha de desenho).
- Testes: `test_arvore_voxel` (triângulos extras, 3 tons, sem faces invertidas, ≤ 0,6 voxel fora da caixa), `test_arvores_voxel_modelos` 58 OK. Fotos: `art_src/validation/folhas_pixels/` (`tools/dev_tests/run_captura_folhas.sh`).

## Gatilhos / limites
- Pixel mais denso ou sempre cubinhos reais em copas grandes custa triângulos: se o dono quiser mais densidade, subir o orçamento junto com `MAX_TRIANGULOS` e medir na GPU dele.
- Falta aprovação visual no jogo (as fotos são com luz de estúdio) e playtest.
