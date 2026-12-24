# Atsu Atsu e Mero Mero — kits do Codex aplicados em 19/12/2026

Fontes: `remaster/0.1/{atsu_atsu,mero_mero}/novo_kit/`. Código: `src/combat/akumas/golpes/frutas/{atsu_atsu,mero_mero}.gd`
(base `codex/codex_kit.gd`). Números em `akuma_regras.gd` — **proposta**, o Codex deixou dano, recarga e controle em aberto.

| Fruta | Tecla | Golpe | Dano | Recarga | Pedra (comum / chefe) |
|---|---|---|---|---|---|
| Atsu | clique | Soco Flamejante, 4 golpes | 14 (último 28) | 0,4 s após o 4º | — |
| Atsu | Z | 3 blocos de calor mirados, 24 m | 30 cada | 5 s | — |
| Atsu | X | Net Tire, 16 m, só no chão | 95 | 9 s | — |
| Mero | Z | Teleporta até o alvo (30 m), intangível, 6 chutes + 1 final, volta | 9×6 + 35 | 5 s | 2,5 / 0,8 s |
| Mero | X | Pistol Kiss mirado, 90 m a 95 m/s | 90 | 7 s | 3 / 1 s |
| Mero | C | 12 flechas em leque, curvam ao inimigo mais perto | 20 cada | 10 s | 2,5 / 0,8 s |
| Mero | V | Onda Mellow, cone de 17 m e 100° | 110 | 24 s | 4 / 1,2 s |

Decisões do dono: o C e o F antigos da Atsu saíram; a Mero petrifica (cinza e parado).

- Z: alvo = menor ângulo com a cruz da tela (até 25°), sem parede no meio; sem alvo não gasta. Intangível = `imune_akuma` (a da Yami).
- A pedra usa `material_override`; o clarão de dano usa `material_overlay` e a apagava.
- "Chefe" = o que `imune_a_prisao` diz; mini-chefe é preso como inimigo comum (decisão de 19/12).
- O que no clipe voava até um alvo fixo é escondido (`limite_z`) e refeito seguindo a mira.
- A arte (GLB, `.res`, `.wav`) fica fora do git: recriar com `SOFRUTA=<fruta> godot --headless -s tools/bake_frutas_codex.gd`.
- Teste: `tools/dev_tests/test_mero_atsu.gd`. **Não testado** em rede com dois processos nem jogado à mão.
