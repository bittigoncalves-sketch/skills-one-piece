# Thriller Bark — referências de ambiente T1–T4

Folhas conceituais feitas com a ferramenta nativa de geração de imagens para orientar modelagem. Estética voxel gótica, materiais desgastados, névoa leve e fundo neutro; sem personagens ou emblemas identificáveis de facções reais. Não são modelos 3D nem validação em jogo.

| Lote | Arquivo | Conteúdo |
|---|---|---|
| T1 | `casco_proa_popa_quatro_vistas.png` | Exterior do navio-ilha, proa, casco, popa e planta. |
| T2 | `cemiterio_quatro_vistas.png` | Cemitério com lápides, árvores retorcidas e mausoléus. |
| T3 | `mansao_gotica_patio_quatro_vistas.png` | Mansão gótica, torres e pátio. |
| T4 | `ilha_navio_geral_quatro_vistas.png` | Vista geral da ilha-navio, castelo, cemitério e névoa. |

## Observações para modelagem e integração

- Réguas são ilustrativas e não aferidas: a folha do casco indica até 5.000 m e a vista geral até 2.000 m. Ajustar dimensões ao mapa, câmera e jogabilidade.
- As imagens foram geradas separadamente: o casco em T1 é alongado e a vista geral T4 é mais arredondada. A mansão e a posição do cemitério também variam; reconciliar as formas e a implantação antes de modelar.
- O cemitério tem um navio e castelo ao fundo acrescentados pela geração; usar T2 para lápides, vegetação e caminhos, não como planta obrigatória do casco.
- A névoa impressa é estática e conceitual. Definir e validar densidade, leitura do cenário, desempenho e efeitos em jogo; conferir acessos e colisões dos caminhos e edifícios.

## Conjunto de prompts

Direção comum: ambientes de navio-ilha gótico em blocos voxel, fundo neutro, quatro vistas e escala indicativa, sem personagens, emblemas de facções reais ou cópia de quadros do anime.

1. Exterior de navio-ilha, casco de madeira, proa e popa, com vista superior.
2. Cemitério com lápides, árvores retorcidas, caminhos e névoa leve.
3. Mansão ou castelo gótico com torres, portão e pátio.
4. Ilha-navio inteira com castelo, cemitério e névoa, em quatro vistas.
