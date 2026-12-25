# Modelos voxel do remaster

Os sete lotes reúnem 18 modelos. Cada ficha traz os arquivos editáveis, as exportações, as prévias e os comentários sobre a organização das peças.

| Ficha | Modelos | Prévia |
| --- | ---: | --- |
| [Marinha](marinha.md) | 2 | [Perspectiva](../marinha%20atualiza%C3%A7%C3%A3o/perspectiva.png) |
| [Piratas](piratas.md) | 2 | [Perspectiva](../piratas%20atualiza%C3%A7%C3%A3o/perspectiva.png) |
| [Dadan, Rika e Helmeppo](trio_voxel.md) | 3 | [Perspectiva](../trio%20voxel%20atualiza%C3%A7%C3%A3o/perspectiva.png) |
| [Navio base](navio_base.md) | 1 | [Perspectiva](../navio%20base%20atualiza%C3%A7%C3%A3o/perspectiva.png) |
| [Armas de fogo](armas_de_fogo.md) | 3 | [Perspectiva](../armas%20de%20fogo%20atualiza%C3%A7%C3%A3o/perspectiva.png) |
| [Armas e ferramentas de ferro](armas_e_ferramentas_de_ferro.md) | 4 | [Perspectiva](../armas%20e%20ferramentas%20de%20ferro%20atualiza%C3%A7%C3%A3o/perspectiva.png) |
| [Espadas do Zoro](espadas_do_zoro.md) | 3 | [Perspectiva](../espadas%20do%20zoro%20atualiza%C3%A7%C3%A3o/perspectiva.png) |

## Edição e conferência

- Abra o arquivo `.blend` para editar o modelo. Selecione o grupo no Outliner para mover todas as peças associadas. O `.glb` contém a versão exportada.
- As prévias mostram os GLBs reimportados no Blender. Os relatórios registram as medidas antes dos ajustes de câmera e escala de apresentação.
- O gerador `fonte/modelar.py` recria o lote inteiro e substitui os arquivos locais. Guarde uma cópia das edições antes de executá-lo. Cada ficha aponta para os comandos do lote.
- Os modelos ficam fora do Git. A pasta `remaster` tem `.gdignore`, portanto o Godot não importa estes arquivos automaticamente.

## Validação

O Blender reabriu os 18 arquivos editáveis. Os nomes e as relações entre objetos coincidiram com os nós dos GLBs. As contagens de malhas, grupos e triângulos coincidiram com os relatórios. Os modelos são estáticos. Esta conferência cobre os arquivos de arte e não mede desempenho no jogo.
