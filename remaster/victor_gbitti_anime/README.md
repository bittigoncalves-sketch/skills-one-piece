# O último segundo · edição anime

[Ver a batalha de 90 s](duelo.mp4) · [Duelo nas paredes de 16,5 s](paredes.mp4) · [Cenas](quadros.jpg) · [Mapa](percurso.svg) · [Roteiro](ROTEIRO.md)

Nos vídeos e capítulos, Victor aparece como **Azul** e Gbitti como **Verde**. Os nomes originais continuam no roteiro e nos modelos 3D. O [vídeo com os nomes originais](anteriores/Victor%20x%20Gbitti%20-%20O%20último%20segundo%20%28Anime%29.mp4) está arquivado no projeto.

A luta usa o [corpo original](../corpo_original/corpo_original.blend) e o [pátio da Dough](../0.1/mochi_mochi/novo_kit/fonte/arena.py). A [versão anterior](../victor_gbitti/README.md) permanece na pasta de origem.

## Para assistir e editar

Em [duelo.blend](duelo.blend), use **Shift + seta esquerda** e depois **Espaço**. A primeira abertura da prévia de materiais pode levar um tempo para compilar os shaders. Há marcadores por ação, roteiro no editor de texto e [som estéreo](duelo.wav) incorporado ao sequenciador. O filme inclui o tratamento de cor, brilho por camada, refração do calor, linhas de velocidade e títulos.

| Quadro inicial | O que observar |
|---|---|
| 406 | O tempo para. Os pés e três tiros ficam presos, o tronco e o rosto reagem aos ganchos. |
| 670 | Começam 50 segundos de luta contínua sem repetir a sequência da abertura. |
| 923 | O soco de Victor se prolonga em disparos de mana. |
| 986 | A corrida muda do piso para a parede. Victor dispara na subida. |
| 1106 | Chute no pouso, soco de resposta e contra-ataque. |
| 1186 | O F inverte lado e altura no ar. |
| 1616 | Victor e Gbitti trocam golpes durante a queda. |
| 1705 | Gbitti alterna o sopro e o feixe azul com os pés na alvenaria. |
| 1973 | Os dois correm por paredes opostas e disparam até perder o apoio. |
| 2074 | Chute ao aterrissar e quatro respostas antes de cruzarem de lado. |
| 2170 | O Campo Santo permanece fixo enquanto os anéis giram. |
| 2548 | Gbitti desfaz Victor em pó. O último raio e a cura levam ao empate. |

## Como mudar os ataques

O bloco 670–2169 usa tempo local de 0 a 1499. Em [galeria.py](fonte/galeria.py), a trilha tem o instante seguido das coordenadas XYZ de Victor e das de Gbitti em metros. Ajuste a trajetória e as janelas de apoio no mesmo arquivo. Em [plano.py](fonte/plano.py), as listas de contatos e lançamentos controlam o ritmo, os marcadores e os sons. Em [poderes_ar.py](fonte/poderes_ar.py), o ponto de saída vem da pose do osso no instante do disparo. Mover o lutador leva a origem do ataque junto. A chama lançada continua sozinha, os feixes acompanham as mãos e os selos de área ficam ancorados no chão.

O [GLB](duelo.glb) contém os dois lutadores, os três ecos e as técnicas em uma faixa contínua. A cena e o filme são coreografados. O arquivo exportado não acrescenta comandos de jogador, física ou seleção de alvo à campanha. A câmera, o cenário e o som fazem parte da apresentação no Blender.

## Validação

- [Contatos](validacao/contatos.txt) mede a distância da malha do pé ou da mão ao corpo atingido na galeria e a penetração na alvenaria. Valores negativos na parede são folgas. [Apoios](validacao/apoios.txt) cobre os dois impactos da abertura.
- [Blender](validacao/blender.txt) confere os 2.700 quadros, a presença de ao menos um eixo de tronco ou cabeça na câmera, o plano dedicado ao pó, os doze ganchos, a cura, os ecos e a queda. A projeção não detecta oclusões. A prancha oferece uma inspeção visual por amostragem.
- [Energia](validacao/energia.json) registra os lançamentos, os giros, os lotes de partículas e os materiais exportados com transparência. [Posições](validacao/posicoes.json) registra o deslocamento nas transições e a fixação das áreas.
- [Godot](validacao/godot.txt) importa o arquivo em um projeto isolado e compara posição e escala de dez controles por quadro. [Vídeo](validacao/video.json) registra duração, resolução, capítulos e faixas. [Nível](validacao/nivel.txt) mede a trilha codificada.

Para reconstruir nesta pasta, use `bash fonte/gerar.sh`. O gerador substitui as saídas desta edição. Usa Blender 5.2, Python do Blender, NumPy, Godot 4.6.3, g++ com OpenMP, FFmpeg com libass e Noto Sans. Os caminhos podem ser ajustados por PYTHON_SOM e GODOT. Defina VG para usar uma pasta temporária própria.
