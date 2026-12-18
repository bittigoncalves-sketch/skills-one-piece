# East Blue

Os três personagens estão em pose T. Cada modelo tem um arquivo Blender editável e um GLB independente. As imagens desta página mostram os GLBs reimportados no Blender.

![Buggy, Nami e Zoro](personagens_frente.png)

[Ver em perspectiva](personagens_perspectiva.png) · [Ver de costas](personagens_costas.png)

| Modelo | Arquivos | Altura em unidades do Blender | Triângulos |
| --- | --- | ---: | ---: |
| Buggy com bicorne | [Blender](buggy.blend) · [GLB](buggy.glb) | 2,159 | 32.336 |
| Nami | [Blender](nami.blend) · [GLB](nami.glb) | 1,741 | 20.648 |
| Zoro | [Blender](zoro.blend) · [GLB](zoro.glb) | 1,847 | 32.860 |

As referências foram `Buggy em cores clássicas de East Blue.png` e `Nami e Zoro em voxel.png`. Os grupos de cabeça, tronco e membros permitem editar cada peça. A profundidade e as costas foram interpretadas a partir da vista frontal.

## Navios

| Modelo | Arquivos | Comprimento em unidades do Blender | Triângulos |
| --- | --- | ---: | ---: |
| Galeão pirata | [Blender](galeao_pirata.blend) · [GLB](galeao_pirata.glb) | 58,174 | 320.232 |
| Navio creme | [Blender](navio_creme.blend) · [GLB](navio_creme.glb) | 32,550 | 153.692 |
| Galeão naval | [Blender](galeao_naval.blend) · [GLB](galeao_naval.glb) | 58,174 | 318.780 |

No Outliner do Blender, oculte a coleção **01 • Velame** para ver o convés de cima. Para ver o interior de frente, oculte também **02 • Lateral removível** e **03 • Cabine removível**. No GLB, use os grupos com os mesmos nomes, sem a numeração. O corte e a planta usam a mesma geometria do exterior.

### Galeão pirata voxel de três mastros

![Galeão pirata](galeao_pirata_perspectiva.png)

[Planta](galeao_pirata_planta.png) · [Corte](galeao_pirata_corte.png)

### Navio naval creme com velas azuis

![Navio creme](navio_creme_perspectiva.png)

[Planta](navio_creme_planta.png) · [Corte](navio_creme_corte.png)

### Galeão naval voxel em três vistas

![Galeão naval](galeao_naval_perspectiva.png)

[Planta](galeao_naval_planta.png) · [Corte](galeao_naval_corte.png)

## Edição e validação

A escala é artística. A distribuição de móveis, canhões e escadas concilia as diferentes vistas dos desenhos. Os modelos são estáticos, sem esqueleto, animações, colisões ou navegação. O desempenho no jogo ainda precisa ser medido. A pasta remaster fica fora da importação do Godot.

O [gerador](fonte/modelar.py) usa materiais internos. Guarde cópias de edições manuais antes de regenerar, pois o comando de modelagem substitui os arquivos do lote. Execute com o Blender 5.2 a partir desta pasta. Para gerar só um modelo, acrescente o nome depois de `--`, por exemplo `-- nami`.

```bash
blender -b --factory-startup --python-exit-code 1 -P fonte/modelar.py
blender -b --factory-startup --python-exit-code 1 -P fonte/verificar.py
for vista in frente perspectiva costas; do
  blender -b --factory-startup --python-exit-code 1 -P fonte/conferir.py -- "$vista" buggy nami zoro
done
for navio in galeao_pirata navio_creme galeao_naval; do
  for vista in perspectiva planta corte; do
    blender -b --factory-startup --python-exit-code 1 -P fonte/conferir.py -- "$vista" "$navio"
  done
done
```

[Verificação das peças](fonte/verificar.py) · [Reimportação e prévias](fonte/conferir.py) · [Registro das revisões](fonte/etapa.md)
