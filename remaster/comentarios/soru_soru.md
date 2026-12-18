# Fruta da Alma (Soru Soru no Mi) — Remaster 0.1

Feito no Blender pelo Codex (versão 3, 14/12/2026). Salvo aqui e exportado pelo Claude.

## Golpes

Frente = +Y no Blender. Linha do tempo a 30 quadros por segundo, com 810 quadros.

| Tecla | Golpe | Quadros | Tempo no GLB |
|---|---|---|---|
| Z | Raio do Zeus | 1–125 | 0,0–4,1 s |
| X | Chamas do Prometheus | 140–280 | 4,6–9,3 s |
| C | Tempestade do Zeus | 300–580 | 10,0–19,3 s |
| V | Bola de fogo do Prometheus | 600–810 | 20,0–27,0 s |

**Z — Raio do Zeus.** No toque da tecla, o Zeus diminui (12% do tamanho) e vai para a palma da mão. O braço se estende para a frente, com a mão aberta. O Zeus dispara um raio a 26 m. Quando o raio termina, ele volta para o lado do jogador.

**X — Chamas do Prometheus.** O mesmo movimento do Z: o Prometheus diminui, vai para a palma e lança chamas em linha reta, a cerca de 26 m. Quando as chamas acabam, ele volta para o lado do jogador.

**C — Tempestade do Zeus.** O Zeus aparece 18 m à frente e cresce até cerca de 18 m de largura (escala 7,5). Descem 210 descargas em cerca de 7 segundos, com chuva, num raio de cerca de 9 m. Não há marcação da área no chão. O pedido original falava em aparecer em cima do inimigo: na demonstração não há inimigo, o ponto é fixo.

**V — Bola de fogo do Prometheus.** O Prometheus cresce, vira uma bola de fogo gigante e é lançado 30 m à frente (quadro 630). A explosão acontece **no final da trajetória** (quadro 666): clarão branco, ondas de choque, fragmentos e um cogumelo de fogo (708) que escurece em fumaça (752) e some (790).

## O que há em cada arquivo

`0.1/soru_soru/soru_soru.blend` — a cena completa: jogador, fruta, Zeus, Prometheus, todos os efeitos, luzes, câmeras e marcadores por golpe. Texturas empacotadas.

`0.1/soru_soru/soru_soru.glb` — jogador, fruta, Zeus e Prometheus com texturas, numa única animação (`Scene`, 27 s) com os movimentos, o teleporte e as mudanças de tamanho.

**Não estão no GLB** (o formato não leva; precisam ser refeitos no Godot):

- raios, faíscas, chamas em linha, chuva, explosão, cogumelo e fumaça;
- luzes, clarões e o brilho do compositor;
- o fogo do Prometheus animado (no GLB é um quadro parado);
- sumir e aparecer de objetos (visibilidade).

## Pendências para levar ao jogo

- O jogador está 1,41 m abaixo do chão nestes dois arquivos (a raiz foi mantida a pedido do dono). O corpo com a altura certa está em `corpo_original/`.
- Os golpes são só demonstração: sem tecla, dano, colisão, mira ou rede.
- O jogo hoje tem outro conjunto na Soru Soru (Thunder Bolt, Heavenly Fire, Fulgora, Marma-Raid e, no B, Ikoku Sovereignty). Este remaster define Z, X, C e V; o B não foi tratado.
- Aprovação visual do dono e medição de desempenho (a tempestade tem 2.730 traços de chuva).

## Origem

Versões anteriores e scripts: `art_src/mine_piece/blender/soru_alma/` (a v3 é a atual).
