# Alabasta — 14ª parada (11/12/2026)

Mangá cap. 155–217, resumido em 6 missões. Anexo `mapas/historia/alabasta.json`, centro (9100, 1200), meia 192.

## Decisões
- Liberada por `rumo_a_alabasta_de_novo` (Drum). Arco `src/historia/alabasta/arco_de_alabasta.gd`, todas da Vivi:
  seca em Nanohana → Mr. 2 (`mp_bon_clay`) → Mr. 1 (`mp_mr_1`, canônico) + 2 agentes → cassino (cena) → Crocodile
  (`mp_crocodile`, vida ×4,5) → palácio (cena final).
- **Motor: solo `deserto`** no código 6 de `TerrenoDoMapa.SOLOS` (era "leito", que nenhum dado usava; os códigos são de 1 dígito e o 9 já era a neve).
  Topo = bloco AREIA (`TOPO_DESERTO`), `RelevoEmBlocos.VERSAO` 7. Praias das outras ilhas não mudam (usam o solo `areia`, código 3).
- `decorar_ilhas.gd` ganhou `"solos"` por ilha (onde aceita plantas) e não trata o solo próprio da ilha como "caminho".
- Modelos próprios a partir das folhas #538 (`art_src/references/alabasta_codex/`): 3 casas de adobe, cassino Rain Dinner, palácio de Alubarna (`tools/blender/construcoes_alabasta.py`).

## Feito
- Gerador, decoração (palmeiras e pedras), arco, fiação, `test_alabasta_arco.gd` 27/27, `run_captura_alabasta.sh`.
- Regressão: blocos_com_forma, relevo_em_blocos, drum_arco, streaming, praia_oceano ok. `test_relevo_marinho` já falhava antes.

## Falta (gatilhos)
- Oásis com tendas feito e posto no deserto; muralha modelada (`alb_muralha`) mas NÃO posta (o corpo bloquearia a estrada; só pôr em dois trechos laterais). Mercado de toldos e tumba do Poneglyph: folhas prontas, sem modelo. A estrada corta 2 construções.
- Vista de longe da ilha mostra o miolo cinza (LOD distante); verificar se incomoda no mar.
- Playtest (nível 27). Próxima parada na rota: Jaya (15ª) — decidir se entra.
