# Treino com katana e modelos de 18/12

Abra [visualizar_katana.blend](../treino_katana/visualizar_katana.blend) e aperte **Espaço** para reproduzir ou pausar. A cena tem 337 quadros a 30 fps e volta à guarda. Os nomes de teclas identificam as pranchas e os marcadores da linha do tempo. A reprodução é contínua, sem comandos de combate, dano ou integração com o Godot.

[Vídeo](../treino_katana/katana.mp4) · [Câmera lenta](../treino_katana/katana_lenta.mp4) · [Quadros de revisão](../treino_katana/previa.png) · [Demonstração GLB](../treino_katana/visualizar_katana.glb)

| Marcador | Quadros | Movimento |
|---|---|---|
| Clique | 1–73 | Avanço, corte horizontal, retorno ascendente, giro e corte vertical |
| Z | 73–127 | Preparação baixa, varredura e onda à distância |
| X | 127–181 | Seis cortes alternados e ondas cruzadas |
| C | 181–249 | Elevação com duas mãos, carga em espiral e meia-lua gigante |
| V | 249–337 | Desaparecimento, cortes com vultos, salto giratório e pouso |

Os limites são compartilhados pelas ações consecutivas. As faixas do editor NLA em [katana.blend](../treino_katana/katana.blend) e as cinco ações Katana em [katana.glb](../treino_katana/katana.glb) usam os 69 ossos da base. O figurino articulado e a katana curva foram feitos para estas pranchas. As mãos fechadas fazem parte do figurino. Os deslocamentos do teleporte, o boneco e os efeitos ficam na demonstração. As prévias em vídeo usam a geometria animada com enquadramento, sombras e brilho próprios. Na demonstração, a prévia de materiais usa EEVEE com o compositor ativado e o efeito Fog Glow. A vista sólida omite o halo. O GLB conserva os materiais emissivos e as malhas animadas. O halo depende do renderizador que o reproduz.

### Duas mãos e efeitos de corte

A mão direita fica junto à guarda. A esquerda segura o cabo 15,8 cm atrás dela, inclusive no salto e na aterrissagem do V. A posição de ambas acompanha a mesma katana nos cinco movimentos.

- **Sword Trail** segue a ponta curva da lâmina no espaço da cena. A cauda afina e se fecha em três quadros nos cortes rápidos e quatro nos demais.
- **Slash VFX** desenha o arco maior do golpe com núcleo branco, faixas ciano e azuis, filetes externos e partículas. Cada um dos quinze cortes tem o próprio arco e rastro. As ondas que se desprendem do Z, X e C têm animações independentes.

[Captura no Blender](../treino_katana/katana_blender.png) · [Verificação da pega e da ponta](../treino_katana/fonte/duas_maos.json) · [Versão anterior](../treino_katana/antes_duas_maos.zip)

## Mosquete e Morgan

- [Mosquete no Blender](../treino_katana/visualizar_mosquete.blend) · [GLB](../treino_katana/visualizar_mosquete.glb) · [Vídeo](../treino_katana/mosquete.mp4) · [Prancha](../treino_katana/mosquete.png). Tiro perfurante, salva em leque, baioneta com giro e coronhada e disparo elétrico começam nos quadros 1, 49, 101 e 165. O personagem sem o cenário está em [mosquete.blend](../treino_katana/mosquete.blend) e [mosquete.glb](../treino_katana/mosquete.glb).
- [Morgan no Blender](../treino_katana/visualizar_morgan.blend) · [GLB](../treino_katana/visualizar_morgan.glb) · [Vídeo](../treino_katana/morgan.mp4) · [Prancha](../treino_katana/morgan.png). Varredura, investida, queda do machado e giro com impacto começam nos quadros 1, 52, 111 e 167. A animação usa os pivôs do modelo existente em tripulacoes/robin_morgan. O GLB de demonstração é uma faixa contínua.

## Aldeões e navio

[Elenco](../treino_katana/aldeoes/elenco.png) · [Arquivos individuais e vistas de frente e costas](../treino_katana/aldeoes/). Cada personagem tem um par Blender e GLB com peças articuladas. As costas foram interpretadas a partir da vista frontal.

| Ordem | Personagem | Blender | GLB |
|---|---|---|---|
| 01 | Makino | [Editar](../treino_katana/aldeoes/01_makino.blend) | [Exportação](../treino_katana/aldeoes/01_makino.glb) |
| 02 | Higuma | [Editar](../treino_katana/aldeoes/02_higuma.blend) | [Exportação](../treino_katana/aldeoes/02_higuma.glb) |
| 03 | Woop Slap | [Editar](../treino_katana/aldeoes/03_woop_slap.blend) | [Exportação](../treino_katana/aldeoes/03_woop_slap.glb) |
| 04 | Boodle | [Editar](../treino_katana/aldeoes/04_boodle.blend) | [Exportação](../treino_katana/aldeoes/04_boodle.glb) |
| 05 | Kaya | [Editar](../treino_katana/aldeoes/05_kaya.blend) | [Exportação](../treino_katana/aldeoes/05_kaya.glb) |
| 06 | Ninjin | [Editar](../treino_katana/aldeoes/06_ninjin.blend) | [Exportação](../treino_katana/aldeoes/06_ninjin.glb) |
| 07 | Piiman | [Editar](../treino_katana/aldeoes/07_piiman.blend) | [Exportação](../treino_katana/aldeoes/07_piiman.glb) |
| 08 | Tamanegi | [Editar](../treino_katana/aldeoes/08_tamanegi.blend) | [Exportação](../treino_katana/aldeoes/08_tamanegi.glb) |

[Going Merry](../treino_katana/going_merry/going_merry.blend) · [GLB](../treino_katana/going_merry/going_merry.glb) · [Perspectiva](../treino_katana/going_merry/perspectiva.png) · [Corte](../treino_katana/going_merry/corte.png) · [Planta](../treino_katana/going_merry/planta.png). O casco do navio-base foi adaptado para o carneiro, velame, timão, tangerineira e mobiliário. Para inspecionar o interior, oculte as coleções Lateral removível e Cabine removível. A disposição interna foi adaptada aos conveses disponíveis. O modelo mede 27,41 × 8,73 × 18,99 m.

## Conferência e reprodução

[Medidas da katana](../treino_katana/fonte/medidas.csv) · [Comparação após reimportação](../treino_katana/fonte/reimportacao.json) · [Medidas dos aldeões](../treino_katana/fonte/medidas/) · [Medidas do navio](../treino_katana/going_merry/fonte/medidas.json).

O teste de movimento amostra matrizes de peças selecionadas a cada quadro das três demonstrações. A escala residual de 0,0001 no GLB evita matrizes nulas durante o desaparecimento. O CSV da katana exclui os seis quadros totalmente invisíveis. O script validar_katana.py mede as duas palmas em todos os 337 quadros do arquivo do personagem e nos 331 visíveis da demonstração. Também compara o início de cada rastro com a posição da ponta durante sua emissão.

Os scripts abaixo partem de remaster/treino_katana. Eles substituem as saídas geradas, portanto preserve edições manuais antes de rodar. Dependem da estrutura de pastas do remaster, Blender, g++, OpenMP e FFmpeg.

```bash
bash fonte/gerar.sh
bash fonte/extras.sh mosquete
bash fonte/extras.sh morgan
bash fonte/revisar.sh mosquete morgan
bash fonte/elenco.sh
bash going_merry/fonte/gerar.sh
blender -b --factory-startup --python-exit-code 1 -P fonte/reimportar.py
```
