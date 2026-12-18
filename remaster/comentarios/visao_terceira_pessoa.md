# Visão do jogador em terceira pessoa

[Comparar os ângulos na galeria](../frutas_12/index.html) · [Índice das técnicas](frutas_12.md)

## O que conferir primeiro

- **Shiro, F do segundo estágio.** As torres nas costas ficam entre a câmera e o caminho. Vale testar uma câmera mais alta ou afastada durante a marcha. Na muralha de X, a própria barreira esconde o outro lado.
- **Batto, F.** A asa direita passa sobre o centro durante a suspensão. Ao integrar, testar a mira com as asas abertas e durante o batimento.
- **Susu, C.** A cúpula encobre seu interior. Conferir separadamente o que o lançador, um aliado e uma vítima deveriam ver.
- **Disparos frontais.** A perspectiva encurta as trajetórias. Com o ombro deslocado, um golpe que segue para a frente do corpo pode terminar à esquerda do centro. Os vídeos mostram especialmente bem esse desvio na Atsu Z e na Noro Z. A orientação de uma técnica contra um alvo real depende da integração.

## Como ler a tabela

A coluna **Quadros** conta as amostras em que a geometria ocupa pelo menos metade do quadrado central de 16 × 16 pixels. **Sequência** é a maior quantidade de quadros seguidos nessa condição. **Pico local** indica o primeiro quadro de ocupação máxima, contado a partir de zero. Um traço indica que a região ficou livre em todo o clipe. Os links abrem os vídeos por trás.

O teste considera o corpo e os efeitos desenhados sobre o piso. Ele exclui sombra, brilho ao redor das peças e interface. O limite de 128 pixels serve para comparar as ações. Ele não mede a visibilidade de um inimigo fora do centro nem determina se uma técnica acerta. Os comentários de cada ficha também consideram contraste, direção e sobreposição.

## Câmera e limites

A câmera fica 4 m atrás do pivô, com deslocamento de 1,1 m para a direita, pivô a 1,8 m do piso, inclinação de −0,25 rad e campo vertical de 68°. As medidas vêm de [CameraRig](../../src/player/camera_rig.gd), [Player](../../Player.gd) e [PlayerRig](../../src/player/player_rig.gd). A projeção foi comparada em 27 pontos com a câmera em repouso no Godot 4.6.3. O desvio máximo ficou abaixo de 0,001 pixel em 960 × 540.

Cada clipe usa a escala do arquivo Blender a 30 quadros por segundo. O pivô permanece na origem enquanto o corpo pode avançar. A iluminação e o piso são do estúdio local. A prévia não simula colisões da câmera, ajuste de escala do personagem, movimento do jogador no mapa ou reação dos inimigos.

## Atsu Atsu no Mi

| Técnica | Quadros | Sequência | Pico local |
| --- | ---: | ---: | ---: |
| [Z · Explosão Térmica](../0.1/atsu_atsu/previas/costas/Z.mp4) | 0 de 61 | 0 | — |
| [X · Lâmina Incandescente](../0.1/atsu_atsu/previas/costas/X.mp4) | 6 de 61 | 6 | 33 |
| [C · Campo de Superaquecimento](../0.1/atsu_atsu/previas/costas/C.mp4) | 0 de 73 | 0 | 49 |
| [F · Corpo de Calor](../0.1/atsu_atsu/previas/costas/F.mp4) | 0 de 91 | 0 | — |

[Ver os comentários de Atsu](atsu_atsu.md)

## Bara Bara no Mi

| Técnica | Quadros | Sequência | Pico local |
| --- | ---: | ---: | ---: |
| [Z · Lâminas Dispersas](../0.1/bara_bara/previas/costas/Z.mp4) | 0 de 61 | 0 | — |
| [X · Giro Desmembrado](../0.1/bara_bara/previas/costas/X.mp4) | 2 de 61 | 1 | 24 |
| [C · Lâminas Cruzadas](../0.1/bara_bara/previas/costas/C.mp4) | 0 de 73 | 0 | 24 |
| [V · Chuva de Retalhos](../0.1/bara_bara/previas/costas/V.mp4) | 24 de 73 | 12 | 21 |

[Ver os comentários de Bara](bara_bara.md)

## Batto Batto no Mi

| Técnica | Quadros | Sequência | Pico local |
| --- | ---: | ---: | ---: |
| [Z · Mordida Vampírica](../0.1/batto_batto/previas/costas/Z.mp4) | 0 de 61 | 0 | — |
| [X · Rajada Sombria](../0.1/batto_batto/previas/costas/X.mp4) | 0 de 61 | 0 | — |
| [C · Enxame de Morcegos](../0.1/batto_batto/previas/costas/C.mp4) | 0 de 73 | 0 | — |
| [F · Transformação Vampírica](../0.1/batto_batto/previas/costas/F.mp4) | 45 de 91 | 45 | 29 |

[Ver os comentários de Batto](batto_batto.md)

## Gasu Gasu no Mi

| Técnica | Quadros | Sequência | Pico local |
| --- | ---: | ---: | ---: |
| [Z · Nuvem Tóxica](../0.1/gasu_gasu/previas/costas/Z.mp4) | 0 de 61 | 0 | 49 |
| [X · Explosão Gasosa](../0.1/gasu_gasu/previas/costas/X.mp4) | 0 de 61 | 0 | — |
| [C · Paralisia Asfixiante](../0.1/gasu_gasu/previas/costas/C.mp4) | 0 de 73 | 0 | 30 |
| [F · Forma Gasosa](../0.1/gasu_gasu/previas/costas/F.mp4) | 11 de 91 | 7 | 72 |

[Ver os comentários de Gasu](gasu_gasu.md)

## Mochi Mochi no Mi

| Técnica | Quadros | Sequência | Pico local |
| --- | ---: | ---: | ---: |
| [Z · Punho Elástico de Mochi](../0.1/mochi_mochi/previas/costas/Z.mp4) | 0 de 61 | 0 | — |
| [X · Lanças de Mochi](../0.1/mochi_mochi/previas/costas/X.mp4) | 20 de 61 | 20 | 25 |
| [C · Domínio Pegajoso](../0.1/mochi_mochi/previas/costas/C.mp4) | 0 de 73 | 0 | 25 |
| [V · Metralhadora de Mochi](../0.1/mochi_mochi/previas/costas/V.mp4) | 14 de 91 | 7 | 38 |
| [F · Corpo de Mochi](../0.1/mochi_mochi/previas/costas/F.mp4) | 0 de 91 | 0 | 27 |

[Ver os comentários de Mochi](mochi_mochi.md)

## Noro Noro no Mi

| Técnica | Quadros | Sequência | Pico local |
| --- | ---: | ---: | ---: |
| [Z · Tiro Noro Noro](../0.1/noro_noro/previas/costas/Z.mp4) | 0 de 61 | 0 | — |
| [X · Anel de Lentidão](../0.1/noro_noro/previas/costas/X.mp4) | 0 de 61 | 0 | — |
| [C · Marcação Noro Noro](../0.1/noro_noro/previas/costas/C.mp4) | 0 de 73 | 0 | — |
| [V · Explosão de Tempo](../0.1/noro_noro/previas/costas/V.mp4) | 0 de 73 | 0 | 18 |

[Ver os comentários de Noro](noro_noro.md)

## Numa Numa no Mi

| Técnica | Quadros | Sequência | Pico local |
| --- | ---: | ---: | ---: |
| [Z · Prisão de Pântano](../0.1/numa_numa/previas/costas/Z.mp4) | 0 de 61 | 0 | — |
| [X · Jato Lamacento](../0.1/numa_numa/previas/costas/X.mp4) | 0 de 61 | 0 | — |
| [C · Mergulho no Pântano](../0.1/numa_numa/previas/costas/C.mp4) | 0 de 91 | 0 | — |
| [V · Monstro do Pântano](../0.1/numa_numa/previas/costas/V.mp4) | 0 de 91 | 0 | 73 |

[Ver os comentários de Numa](numa_numa.md)

## Ori Ori no Mi

| Técnica | Quadros | Sequência | Pico local |
| --- | ---: | ---: | ---: |
| [Z · Algemas Negras](../0.1/ori_ori/previas/costas/Z.mp4) | 0 de 61 | 0 | — |
| [X · Gaiola de Ferro](../0.1/ori_ori/previas/costas/X.mp4) | 0 de 61 | 0 | — |
| [C · Correntes de Repressão](../0.1/ori_ori/previas/costas/C.mp4) | 14 de 73 | 14 | 32 |
| [V · Prisão Absoluta](../0.1/ori_ori/previas/costas/V.mp4) | 1 de 73 | 1 | 26 |

[Ver os comentários de Ori](ori_ori.md)

## Oto Oto no Mi

| Técnica | Quadros | Sequência | Pico local |
| --- | ---: | ---: | ---: |
| [Z · Onda Sonora](../0.1/oto_oto/previas/costas/Z.mp4) | 0 de 61 | 0 | 32 |
| [X · Explosão Sônica](../0.1/oto_oto/previas/costas/X.mp4) | 0 de 61 | 0 | 27 |
| [C · Projéteis Musicais](../0.1/oto_oto/previas/costas/C.mp4) | 0 de 73 | 0 | — |
| [V · Onda Sônica Massiva](../0.1/oto_oto/previas/costas/V.mp4) | 0 de 73 | 0 | 28 |

[Ver os comentários de Oto](oto_oto.md)

## Shiro Shiro no Mi

| Técnica | Quadros | Sequência | Pico local |
| --- | ---: | ---: | ---: |
| [F · 1º estágio · Castelo Humano](../0.1/shiro_shiro/previas/costas/F_etapa_1.mp4) | 0 de 91 | 0 | — |
| [X · Muralha do Castelo](../0.1/shiro_shiro/previas/costas/X.mp4) | 22 de 61 | 22 | 26 |
| [C · Canhões da Fortaleza](../0.1/shiro_shiro/previas/costas/C.mp4) | 0 de 91 | 0 | — |
| [F · 2º estágio · Castelo Gigante](../0.1/shiro_shiro/previas/costas/F_etapa_2.mp4) | 51 de 91 | 51 | 24 |

[Ver os comentários de Shiro](shiro_shiro.md)

## Susu Susu no Mi

| Técnica | Quadros | Sequência | Pico local |
| --- | ---: | ---: | ---: |
| [Z · Nuvem de Fuligem](../0.1/susu_susu/previas/costas/Z.mp4) | 0 de 61 | 0 | 49 |
| [X · Corvos de Fuligem](../0.1/susu_susu/previas/costas/X.mp4) | 0 de 61 | 0 | — |
| [C · Cúpula de Sufocação](../0.1/susu_susu/previas/costas/C.mp4) | 36 de 73 | 36 | 25 |
| [F · Corpo de Fuligem](../0.1/susu_susu/previas/costas/F.mp4) | 11 de 91 | 7 | 72 |

[Ver os comentários de Susu](susu_susu.md)

## Yuki Yuki no Mi

| Técnica | Quadros | Sequência | Pico local |
| --- | ---: | ---: | ---: |
| [Z · Rajada de Neve](../0.1/yuki_yuki/previas/costas/Z.mp4) | 0 de 61 | 0 | — |
| [X · Pilar Congelante](../0.1/yuki_yuki/previas/costas/X.mp4) | 23 de 61 | 23 | 28 |
| [C · Nevasca](../0.1/yuki_yuki/previas/costas/C.mp4) | 12 de 73 | 4 | 45 |
| [F · Forma de Neve](../0.1/yuki_yuki/previas/costas/F.mp4) | 0 de 91 | 0 | 41 |

[Ver os comentários de Yuki](yuki_yuki.md)
