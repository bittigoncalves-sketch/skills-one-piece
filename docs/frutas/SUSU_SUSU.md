# Susu Susu no Mi (fuligem) — kit de 19/12/2026
Substitui o kit Codex de 18/12 no Modo História. Código: `src/combat/akumas/golpes/frutas/susu_susu.gd` + `susu_pecas.gd`; números em `AkumaRegras`; malhas de `remaster/0.1/susu_susu/novo_kit/` (GLB em `assets/`, fora do git).

| Tecla | Golpe | Energia / recarga | Dano |
|---|---|---|---|
| Z | Caçada de Karasu: 6 corvos teleguiados (18 m); o último explode e tapa a visão do alvo por 3 s | 16 / 8 s | 6×14 + 35 |
| X | Lanças de Fuligem: segurar mira, soltar dispara 5 retas (30 m), atravessam 1 | 24 / 10 s | 40 (20 no segundo) |
| C | Enxame: corpo vira 36 corvos, imune, 3 mergulhos + convergência, refaz perto do alvo | 60 / 28 s | 3×25 + 90 |
| F | Voo dos Sete Corvos: WASD na direção da câmera, Espaço/Ctrl sobe/desce, Shift acelera; F, clique ou outra técnica encerra | 15 / 6 s | nenhum |

## Escolhas feitas (a especificação não dava o número; dono pode mudar)
- Custos, recargas, danos, alcances e velocidades da tabela; custos proporcionais à barra de 100.
- C (19/12, playtest): tempestade com o dobro do tamanho (raio 8,4 m, dano final em 8 m), procura inimigo até 32 m e SEMPRE lança; sem inimigo vai ao ponto mirado. Antes recusava em silêncio.
- F não tem limite de tempo nem custo contínuo.
- F aumenta o FOV (1,12 / 1,22) só durante o voo, como pedido nesta fruta.
- Z passa por cima de obstáculo baixo (até 1,4 m); parede maior encerra o corvo.

## Validado
`tools/dev_tests/test_susu_fruta.gd`, `run_net_susu.sh` (2 processos), captura em weston headless.
## Não validado
Playtest, som, custo de FPS do C (36 corvos) e do F no mapa real; passagem do F por grade estreita (usa a cápsula do jogador).
