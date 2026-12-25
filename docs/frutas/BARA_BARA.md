# Bara Bara no Mi — kit de 19/12/2026 (Modo História)

Especificação do dono + peças e corpo do Codex (`remaster/0.1/bara_bara/novo_kit`). Substitui o kit de 18/12 (Z leque, X giro, C X, V chuva).
A arena continua com o `BaraController` antigo.

| Entrada | Técnica | Alcance (blocos de 0,88 m) | Dano | Energia | Recarga |
|---|---|---|---:|---:|---:|
| Clique | Punho Lançado, mãos alternadas | 5 | 14 + empurrão 0,8 m | 0 | 0,35 s |
| Z | 9 esferas (1 m, sem dano) → 9 meias-luas | 20 | 14 cada | 25 | 7 s |
| X | 2 cortes em X girando, marca rosa 5 s | 30 | 130 (um por alvo) | 45 | 12 s |
| C | Canhão a 2 m, bola explosiva | 40, raio 10 | 170 + arremesso | 60 | 16 s |
| F | Par de rupturas, uma travessia, 8 s | 50 | — | 10 | 16 s |

Custos proporcionais à especificação (80/140/180/30) por decisão do dono: a barra começa em 100.

Código: `src/combat/akumas/golpes/frutas/bara_bara.gd`, peças em `src/combat/akumas/bara_pecas.gd`, números em `AkumaRegras`.
Arte (fora do git): copiar o GLB do kit para `assets/models/frutas_codex/bara_bara.glb`, importar e
`SOFRUTA=bara_bara godot --headless --path . -s tools/bake_frutas_codex.gd` (o erro da mão no M1 é esperado: o punho sai do braço).

Testes: `tools/dev_tests/test_bara_fruta.gd`; co-op `sh tools/dev_tests/run_net_bara.sh`.

## Escolhas feitas, a confirmar no playtest
- Chefe não é arremessado nem atravessa a ruptura.
- A saída da ruptura fica na horizontal da mira, no chão; bloqueada, recua metro a metro (`_destino_seguro`).
- A explosão não destrói blocos e o usuário não se fere. Parede não protege de explosão.
- O corpo não se desmembra (o esqueleto não separa); no F o corpo some 0,3 s entre cubos.

## Saída do F (correção do dono, 19/12)
A segunda fenda abre no ponto que a mira aponta, nunca além de 50 blocos (44 m); telhado vale. Sem espaço ali, volta metro a metro até haver corpo livre e chão embaixo.

## Ajustes do playtest (19/12)
- **Z** (2ª rodada): cortes surgem parados no ar em volta do inimigo mais próximo (até 20 blocos; sem inimigo, no ponto mirado), 40 cortes com nascimento e duração próprios durante 1,95 s, sem bolinhas. Cada alvo num raio de 3 m leva até 9 acertos de 14.
- **X** com o dobro do alcance (60 blocos ≈ 53 m) e voo de 0,9 s (antes 26 m em 0,85 s).
