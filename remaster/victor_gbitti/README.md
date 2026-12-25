# O último segundo · Victor × Gbitti

[Assistir à luta de 90 segundos](duelo.mp4) · [Roteiro por quadro](ROTEIRO.md) · [Prancha de cenas](quadros.jpg) · [Mapa da luta](percurso.svg) · [Blender](duelo.blend) · [GLB](duelo.glb)

Victor usa azul e Gbitti, verde. O duelo percorre três setores do [pátio da Dough](../0.1/mochi_mochi/novo_kit/fonte/arena.py), com a [decoração de cinema](../0.1/mochi_mochi/novo_kit/cinema/filmar.py). Os dois combatentes e os três ecos usam o [corpo do jogador](../corpo_original/corpo_original.blend). As fichas [Victor](../imagens%20a%20contruir%20asset/victor%20skills.webp) e [Gbitti](../imagens%20a%20contruir%20asset/gbittiskills.webp) orientaram o desenho dos efeitos.

A nova edição alterna combate direto, perseguição e poderes. Alguns movimentos reaparecem em diferentes setores, com mudança de ângulo, cadência e variações de ataque. A galeria tem um corte duplo. O último assalto acrescenta uma segunda fileira de balas à primeira parte da rajada. O golpe que desfaz Victor em pó só ocorre no desfecho.

A posição depois de cada corrida, esquiva e impacto determina de onde sai o próximo golpe. Victor atira do ponto que recebe na troca, usa o rebote da parede para invocar a tempestade e abre o Campo Santo onde se recupera. O círculo elétrico fica no local de Gbitti no instante da invocação. A câmera acompanha as ações pela lateral e inverte o eixo na galeria.

![Trajetórias e locais dos ataques](percurso.svg)

| Ação | Quadros para rever no Blender |
|---|---|
| Chute aéreo de Victor | 64, 1564 |
| Corrida, esquiva do fogo e apoio na parede | 236–332, 1073–1162, 1736–1832 |
| Troca de lugar | 347, 1176, 1847 |
| Socos laterais no tempo parado | 445–521, 1275–1351, 1945–2021 |
| Impacto na parede oposta | 554, 1384, 2054 |
| Raio lançado da mão para formar a nuvem | 596, 1426, 2096 e na preparação da última descarga |
| Entrada no Campo Santo | 670, 2170 |
| Kamehameha de energia azul | 779, 2281 |
| Domínio Temporal | 867, 2370 |
| Pó, reconstrução e queda simultânea | 2548–2700 |

O círculo elétrico tem raio de 5,92 m. O Campo Santo tem raio de 3,74 m e para de mostrar cura quando Victor sai do perímetro. Durante a parada temporal, a base de Victor e as três balas ficam paradas. A cabeça e o tronco reagem aos doze socos. O último golpe rompe o relógio.

## Reprodução

No Blender, Shift + seta esquerda volta ao início e Espaço inicia a reprodução. A câmera está enquadrada e há marcadores das habilidades. O editor de texto contém o roteiro e o Sequenciador contém a [trilha estéreo](duelo.wav). Os efeitos de áudio combinam 26 amostras do jogo com síntese nova. O filme acrescenta reflexo, brilho, turbulência de calor, linhas de velocidade, placar da parada temporal e títulos.

O GLB reúne os lutadores, os ecos e os efeitos na animação contínua `O_ultimo_segundo`. O cenário, a câmera e o som pertencem à apresentação. São movimentos dirigidos para o duelo. O código da campanha continua inalterado.

## Conferências

- [Blender](validacao/blender.txt) avalia o enquadramento dos 2.700 quadros, os 36 contatos dos ganchos com o volume da cabeça, a imobilidade dos pés e das balas, os indicadores de cura, a orientação no domínio e a queda dos dois combatentes.
- [Percurso](validacao/posicoes.json) mede as posições no início de cada capítulo, a continuidade nas passagens 1002–1003 e 1500–1501 e a fixação dos campos. O mapa marca os lançamentos selecionados durante as ações.
- [Apoios](validacao/apoios.txt) mede a folga entre a malha base de Victor e as faces do pátio perto dos seis contatos com as paredes.
- [Godot](validacao/godot.txt) compara dez controles do GLB com a cena reaberta a cada quadro. O teste usa um projeto isolado.
- [Vídeo](validacao/video.json) e [sons](validacao/sons.txt) registram as faixas e os efeitos usados.

Para reconstruir no repositório de origem, execute `bash fonte/gerar.sh` com Blender 5.2, Godot 4.6.3, FFmpeg com libass, Noto Sans e g++ com OpenMP. PYTHON_SOM e GODOT permitem mudar os caminhos dos executáveis. O script substitui as saídas. Em fonte/plano.py, a função eventos converte um tempo da coreografia em seus quadros na edição final.
