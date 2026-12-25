# Frutas do Codex — lote 1 (18/12/2026): Atsu, Gasu, Susu, Yuki

Arte e movimento: `remaster/0.1` e `remaster/rework/0.1` (quando existe a versão engrossada). Teclas Z/X/C/F; o F é a transformação
(liga; apertar de novo desfaz). À venda por **1 moeda** — gatilho: tirar `PerfilDeFrutas.FRUTAS_DO_CODEX` do preço antes de outros jogarem.

## Como está montado
| Peça | Arquivo |
|---|---|
| Corpo (animação) | `tools/bake_frutas_codex.gd` → `assets/animations/codex/` |
| Efeito | GLB tocado direto: `src/combat/akumas/codex/codex_visual.gd` (GLBs em `assets/models/frutas_codex/`, fora do git) |
| Acerto e forma F | `src/combat/akumas/codex/codex_golpe.gd` |
| Números (dano, alcance, custo, recarga) | `src/combat/akumas/akuma_regras.gd`, chave `"codex"` |

Fruta nova do mesmo tipo: copiar o GLB, rodar o conversor e acrescentar as entradas em `AkumaRegras` (sem código de golpe novo).

## Regras aplicadas
| Fruta | Z | X | C | F |
|---|---|---|---|---|
| Atsu | frente 5,4 m, 55 + queima 3 s | arco 150°, 3,6 m, 85 | campo 3,9 m: 50 + 14 a cada 0,5 s | 10 s: andar ×1,35, dano ×1,2, recebe ×0,8 |
| Gasu | frente 6,5 m, 30 + pulsos | explosão a 4,1 m, 95 | nuvem a 3,7 m, pulsos + lentidão 3 s | 8 s: andar ×1,5, recebe ×0,7 |
| Susu | frente 6,5 m, 45, empurra e segura 0,9 s | 6 corvos, 18 cada, no mais próximo | cúpula a 3,8 m, pulsos + lentidão 3 s | 10 s: andar ×1,3, dano ×1,1, recebe ×0,75 |
| Yuki | faixa 6,8 m, 50 + lentidão | pilar a 3,4 m, 70, prende 2,2 s | nevasca 4,1 m, pulsos + lentidão | 10 s: andar ×1,3, dano ×1,1, recebe ×0,75 |

## Diferenças da proposta do Codex (ainda não feitas)
- Sem perda de visão (fuligem, nevasca): o jogo não tem essa mecânica.
- F sem intangibilidade (decisão do dono sobre logias) e sem voo na Forma Gasosa.
- Gasu C reduz movimento, não a cadência de ataque.
- Atsu F não causa dano por contato nem deixa rastro que fere.
- O F não muda o alcance nem o efeito dos outros golpes (só o dano, onde a tabela diz).
- Cria-corvo do Susu acerta o alvo mais próximo no cone; o voo do efeito segue a trajetória animada, não persegue.

## Validação
- `tools/dev_tests/test_frutas_codex.gd`: 70/70 (cada Z/X/C fere, campos repetem o dano, efeito e animação nascem e somem, F liga/desfaz, tecla F, preço).
- `tools/dev_tests/run_net_frutas_codex.sh`: host + convidado, 0 falhas (Atsu Z e F).
- `tools/dev_tests/test_akumas_nativas.gd`: 198/0 (kits antigos sem regressão).
- Capturas fora da tela das 16 técnicas conferidas. **Falta playtest** (sensação, dano, nuvens do F tampando a câmera).
