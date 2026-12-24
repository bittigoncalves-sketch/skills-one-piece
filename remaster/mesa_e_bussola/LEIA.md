# Mesa de trabalho e bússola

A [referência](../imagens%20a%20contruir%20asset/mesa%20de%20trabalho%20e%20bussola.png) orientou as proporções e o mosaico de materiais. Medidas adotadas para a cena em metros.

- [Bancada](mesa_de_trabalho.png) com tampo de 1,97 m. Mova a gaveta em Y negativo. A lanterna, o serrote, o martelo, o esquadro, a caixa, o malho, o formão e o cabo são objetos separados. [Blender](mesa_de_trabalho.blend) · [GLB](mesa_de_trabalho.glb)
- [Bússola](bussola.png) com estojo de cerca de 25 cm. A tampa gira no eixo local X da dobradiça, de −111° aberta até 0° fechada. Gire a agulha no eixo local Z. [Blender](bussola.blend) · [GLB](bussola.glb)

As peças são estáticas, com pivôs para edição. As luzes, câmeras e o fundo de estúdio ficam fora dos GLBs. O comando `blender -b --factory-startup -P fonte/gerar.py` nesta pasta recria os arquivos e as prévias. Guarde as edições manuais antes de rodar.
