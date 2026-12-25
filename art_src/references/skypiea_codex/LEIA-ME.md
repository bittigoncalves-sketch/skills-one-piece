# Skypiea — referências de ambiente J1–J4

Folhas conceituais feitas com a ferramenta nativa de geração de imagens para orientar modelagem e efeitos. Estética voxel, fundo neutro e vistas alinhadas, sem personagens. São referências visuais, não modelos 3D nem validação em jogo.

| Lote | Arquivo | Conteúdo |
|---|---|---|
| J1 | `vila_nuvens_quatro_vistas.png` | Vila nas nuvens, praia, casas de concha e cais de nuvem em quatro vistas. |
| J2 | `feijoeiro_plataforma_quatro_vistas.png` | Feijoeiro gigante enroscado com passarelas e plataforma de madeira. |
| J3 | `altar_ruina_sino_quatro_vistas.png` | Altar e ruínas douradas com sino suspenso. |
| J4 | `coluna_agua_mar_vistas.png` | Referência da coluna de água, vista do mar e em corte superior. |

## Observações para modelagem e integração

- As réguas são ilustrativas, não aferidas. A vila indica até 500 m, o feijoeiro 1.000 m e a coluna até 20.000 m; definir tamanho compatível com mapa, câmera e jogabilidade.
- A vila representa nuvens arredondadas, com sombras azuladas, e um cais feito de nuvem. O plano `docs/SKYPIEA_PLANO.md` prevê solo de neve já existente e pede reavaliar se uma captura mostrar diferença visível em relação à folha; comparar a implementação real antes de decidir alterar o solo.
- As vistas da vila e do feijoeiro são propostas, não plantas técnicas: conciliar rotas, passarelas, escadas e pontos de acesso, e verificar colisões em jogo.
- Na folha da coluna, o topo do jato está cortado pelo enquadramento. É uma referência estática para silhueta, espuma e cor; movimento ascendente, altura e encontro com o céu precisam ser implementados e validados em execução.
- O sino e as ruínas são um conceito de modelagem; conferir suporte, escala, acesso e ação de tocar o sino na cena integrada.

## Conjunto de prompts

Direção comum: referências de ambiente para jogo voxel inspirado em One Piece, fundo neutro, quatro vistas coerentes e réguas indicativas, sem personagens, emblemas piratas ou cópia de quadros do anime.

1. Vila da ilha das nuvens, praia de nuvem, casas em forma de concha, cais e caminhos. A primeira geração colocou cais de madeira; a folha final foi editada para substituí-lo por nuvem.
2. Feijoeiro gigante de caules enroscados, folhas e plataforma de madeira com acesso.
3. Altar/ruína dourada com sino suspenso, colunas e escadaria.
4. Coluna de água subindo do mar através das nuvens, com jatos espirais e espuma, vista do mar e topo.
