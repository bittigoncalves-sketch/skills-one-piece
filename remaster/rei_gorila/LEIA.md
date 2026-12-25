# Rei Gorila

[Blender editável](rei_gorila.blend) · [GLB animado](rei_gorila.glb) · [Vídeo](ataques.mp4)

![Os quatro golpes](golpes.png)

[Perspectiva](perspectiva.png) · [Frente](frente.png) · [Perfil](perfil.png) · [Costas](costas.png)

Abra o arquivo no Blender e pressione **Espaço** na vista 3D. Os marcadores indicam o começo de cada ação a 60 fps. A investida e o salto deslocam o personagem. A ação seguinte começa novamente na origem.

| Clipe | Quadros | Movimento |
| --- | --- | --- |
| A_Repouso | 1–121 | Respiração e balanço da faixa |
| I_Investida | 122–236 | Avanço de 8 unidades, poeira e freada |
| R_Lancamento_de_Rocha | 237–363 | A rocha sai da mão esquerda no quadro 294 |
| P_Pulo | 364–496 | Decolagem no 396 e aterrissagem no 450 |
| T_Terremoto | 497–625 | Pancada dos punhos no 565, ondas, fissuras e pedras |

Para editar, selecione a armadura **Rei Gorila** pelo Outliner e ative as sobreposições. Os clipes ficam em faixas separadas no editor NLA. A coleção de ossos Efeitos começa oculta. As malhas Efeito I, R, P e T controlam a visibilidade por golpe.

O arquivo segue a referência de Downloads. O eixo frontal no Blender é +X. Os efeitos são animados localmente. O alvo do salto é representado pelo círculo. A posição de combate, as colisões e o dano dependem do jogo. Esta versão está separada do chefe usado no Godot.

O [relatório](fonte/validacao.json) compara os limites de cada malha com o GLB reimportado. As alturas mínimas seguem a ordem pernas, mãos, braços, faixa, tronco e rosto. Os scripts em fonte regeneram os arquivos e sobrescrevem as saídas correspondentes. Preserve as edições manuais em cópias.
