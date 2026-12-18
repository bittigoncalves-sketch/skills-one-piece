# Marinha

Referência em `Marinheiros voxel em pose T.png`.

O uniforme tem gola, faixas e insígnia em relevo. O quepe e o cabelo pertencem à cabeça, então é possível ajustar um sem deslocar o outro.

- **Marinheiro** — expanda `Cabeça → Quepe → Insígnia` para selecionar o emblema sem mover a copa. A gola acompanha o tronco.
- **Marinheira** — o grupo `Cabeça → Cabelo → Coque lateral` reúne cinco peças. Na vista de costas, confira o espaço entre o coque e o quepe depois de mudar a pose.

Na conferência de pivôs, a mão acompanha o braço, a sola acompanha a coxa e a âncora acompanha a cabeça. O teste também verifica se uma peça de outro grupo continua parada.

## Arquivos e prévias

[Frente](../marinha%20atualiza%C3%A7%C3%A3o/frente.png) · [Perspectiva](../marinha%20atualiza%C3%A7%C3%A3o/perspectiva.png) · [Costas](../marinha%20atualiza%C3%A7%C3%A3o/costas.png)

| Modelo | Editável | Exportação | Malhas | Grupos | Materiais | Triângulos |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| marinheiro | [Blender](../marinha%20atualiza%C3%A7%C3%A3o/marinheiro.blend) | [GLB](../marinha%20atualiza%C3%A7%C3%A3o/marinheiro.glb) | 164 | 21 | 24 | 28.872 |
| marinheira | [Blender](../marinha%20atualiza%C3%A7%C3%A3o/marinheira.blend) | [GLB](../marinha%20atualiza%C3%A7%C3%A3o/marinheira.glb) | 176 | 22 | 27 | 35.212 |

Os grupos incluem a raiz de cada arquivo. As contagens correspondem aos GLBs.

Os personagens estão em pose T, com pivôs rígidos e sem esqueleto ou animações. Os lados `.L` e `.R` indicam a esquerda e a direita do personagem. As costas e o perfil foram interpretados a partir da vista frontal.

## Fontes do lote

[Modelagem](../marinha%20atualiza%C3%A7%C3%A3o/fonte/modelar.py) · [Teste de pivôs](../marinha%20atualiza%C3%A7%C3%A3o/fonte/verificar.py) · [Conferência e prévias](../marinha%20atualiza%C3%A7%C3%A3o/fonte/conferir.py) · [Medidas](../marinha%20atualiza%C3%A7%C3%A3o/fonte/medidas.json) · [Reprodução](../marinha%20atualiza%C3%A7%C3%A3o/fonte/etapa.md)

[Voltar aos sete lotes](modelos_voxel.md)
