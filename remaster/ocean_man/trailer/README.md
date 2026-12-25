# 「OCEAN MAN」 · オーシャン・マン

[Assistir ao trailer](trailer.mp4) · [Comparar antes e depois](comparacao_rajadas.mp4) · [Rever as duas rajadas a 0,5×](rajadas_05x.mp4) · [Abrir no Blender](trailer.blend) · [Usar o GLB](trailer.glb)

O capitão bloqueia a investida do rival, chama o Stand e responde com vinte socos. O último empurra o rival para o alcance da âncora. A partir daí, os seis golpes formam uma única luta no cais. O trailer dura 27,27 segundos a 30 fps.

| Tecla | Quadros do Blender | Ação e reação |
|---|---|---|
| Clique | 1–111 | O capitão recua ao bloquear. Os 20 golpes atingem a cabeça, o peito e o abdômen. O último marca o rival. |
| Z | 112–237 | A âncora agarra e puxa. Doze socos completam a mesma habilidade. O rival é lançado, aterrissa e tenta fugir. |
| X | 238–322 | Três impactos abrem fissuras no convés. O rival tropeça, cai de frente e apoia os braços. |
| C | 323–419 | A rosa dos ventos surge na tentativa de levantar. Correntes suspendem o corpo durante três pulsos. |
| V | 420–629 | O vórtice gira o rival e o punho gigante o arremessa. Ele cospe água, apoia os cotovelos e tenta rastejar para longe. |
| G | 630–818 | O capitão surfa na prancha de água. O Stand conduz a onda por trás. A crista captura o rival no quadro 684, carrega-o por 7,99 m e quebra no 753. |

## Barragens de socos

As [manoplas adicionais](fonte/manoplas.py) compartilham as malhas e os materiais dos punhos e antebraços do Stand. As pulseiras, placas e rebites acompanham o giro dos punhos. Os filetes de água saem de trás da pulseira. Até seis manoplas projetadas aparecem juntas durante o avanço e o recuo dos braços.

| Barragem | Quadros do primeiro e do último soco | Socos antes → agora | Dano dos socos rápidos | Último soco | Total da habilidade |
|---|---|---|---|---|---|
| Clique | 25–94 | 10 → 20 | 126 em 19 acertos | 68 | 194 |
| Z | 168–210 | 6 → 12 | 85 em 11 acertos | 85 | 208 com os 38 do gancho |

A [comparação entre versões](validacao/cadencia.json) registra os intervalos e o dano de cada habilidade. A âncora acerta no quadro 141, antes dos socos do Z. Cada soco tem um contato, uma reação corporal, som e dano flutuante. As poses sobrepostas que mostram os braços recolhendo ficam fora da contagem.

## Arquivos e controles

No Blender, pressione Espaço a partir do quadro 1. Os marcadores identificam os ataques. A coleção 05 contém o corpo básico do jogador, com o esqueleto de 69 ossos, roupa vermelha e bandana para separar as silhuetas. A coleção 06 contém a interface e os números flutuantes. A prévia sólida simplifica a água e o brilho. Use F12 para ver os materiais renderizados. O som original está incorporado ao Sequenciador e também em [mare.wav](mare.wav).

O [roteiro](roteiro.json) registra 48 acertos contra o rival. A soma do dano ilustrativo esgota os 1.426 pontos da barra. O bloqueio inicial do capitão recebe uma indicação separada de −9. As janelas de controle são locais a cada ataque e começam no índice zero. Durante essas janelas o rival não responde por conta própria, mas pode ser puxado, suspenso ou lançado.

O GLB contém a animação contínua `OCEAN_MAN` e os trechos `Clique`, `Z`, `X`, `C`, `V` e `G`. Os trechos preservam as posições da luta e as reações do rival. A câmera, a interface, o cenário e o áudio ficam na apresentação do Blender e no filme. A [biblioteca de golpes originais](../README.md) continua disponível, inclusive F e os ataques aéreos.

A apresentação simula a jogabilidade. Não altera as regras de combate, os danos ou a IA da campanha.

## Reconstrução e testes

O pacote usa o [corpo original](../../corpo_original/corpo_original.blend), o [gerador da dupla](../fonte/dupla.py), as [referências locais](../../imagens%20a%20contruir%20asset/) e a [síntese sonora do projeto](../../sons/sintese.py). Os arquivos de trabalho estão em [fonte](fonte/). No repositório de origem, execute `bash fonte/reproduzir.sh` com as etapas `montar`, `exportar`, `render`, `video` e `validar`. Cada etapa substitui suas saídas. A montagem usa o Python com NumPy do Blender 5.2 e as fontes Noto instaladas na máquina.

- [Blender](validacao/blender.txt) confere 32 contatos com os volumes da cabeça, do peito e do abdômen, as batidas no chão, a altura da malha, o encaixe da bandana e o transporte do rival.
- [Godot](validacao/godot.txt) compara oito pontos da dupla e do rival, os 20 controles das manoplas adicionais, a contagem de efeitos ativos e a deformação da onda. Percorre a luta inteira e depois os seis trechos em ordem inversa.
- [Áudio](validacao/audio.txt) confere a mixagem do arquivo reaberto. [Vídeo](validacao/video.json) registra os capítulos, a imagem e a faixa estéreo.
