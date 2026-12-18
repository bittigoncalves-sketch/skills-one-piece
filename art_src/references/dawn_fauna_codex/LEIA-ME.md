# Fauna de Dawn Island — referências para modelagem

Folhas geradas para orientar silhueta, cores e materiais; medidas em metros são referências de projeto, não medições confiáveis das réguas desenhadas pela IA. Use o valor indicado aqui e ajuste as vistas no Blender: as imagens não são plantas ortográficas precisas, e pequenas inclinações ou detalhes que não sejam caixas devem ser simplificados em cuboides.

## Evento — entregue

| Espécie | Folha | Dimensão de referência | Observação |
|---|---|---|---|
| Javali-Rei | `javali_rei_folha.png` | cerca de 3,2 m de comprimento | valor do pedido; a régua da folha não está calibrada. Presas, crina e cicatrizes. |
| Lobo-Alfa | `lobo_alfa_folha.png` | altura de ombro sugerida 1,25 m | sugestão para modelagem, não medida aprovada; cicatriz no olho e juba escura. |

## Espécies novas — primeiro grupo

| Espécie | Folha | Dimensão de referência |
|---|---|---|
| Lobo | `lobo_folha.png` | 0,8 m de altura no ombro, sugestão |
| Cervo | `cervo_folha.png` | 1,2 m de altura no ombro, sugestão |
| Serpente | `serpente_folha.png` | cerca de 3 m de comprimento, pedido |
| Coelho | `coelho_folha.png` | 0,3 m de altura no corpo, sugestão |
| Corvo | `corvo_folha.png` | 0,5 m de altura, sugestão |
| Cabra | `cabra_folha.png` | 0,8 m de altura no ombro, sugestão |
| Caranguejo | `caranguejo_folha.png` | 0,6 m de largura do corpo, sugestão |
| Rato | `rato_folha.png` | 0,2 m de comprimento do corpo, sugestão |
| Sapo | `sapo_folha.png` | 0,5 m de comprimento do corpo, sugestão |

## Espécies refeitas — primeiro grupo

| Espécie | Folha | Dimensão de referência |
|---|---|---|
| Gaivota | `gaivota_folha.png` | 0,6 m de altura, sugestão |
| Ovelha | `ovelha_folha.png` | 0,8 m de altura no ombro, sugestão |
| Cachorro | `cachorro_folha.png` | 0,5 m de altura no ombro, sugestão |
| Tigre | `tigre_folha.png` | 1 m de altura no ombro, sugestão |
| Vaca | `vaca_folha.png` | 1,3 m de altura no ombro, sugestão |
| Galinha | `galinha_folha.png` | 0,7 m de altura, sugestão |
| Urso | `urso_folha.png` | 1,5 m de altura no ombro, sugestão |
| Javali | `javali_folha.png` | 1,1 m de altura no ombro, sugestão |
| Crocodilo | `crocodilo_folha.png` | 3 m de comprimento, sugestão |
| Gato | `gato_folha.png` | 0,3 m de altura no ombro, sugestão |
| Porco | `porco_folha.png` | 0,7 m de altura no ombro, sugestão |

## Azulejos

Em `assets/textures/dawn_island/animais/<id>/<material>.png`. Javali-Rei e Lobo-Alfa, mais as nove espécies novas, têm todos os nomes de material solicitados: 46 arquivos 16×16 RGB, sem alfa, com bordas correspondentes; materiais lisos são cores chapadas. Feitos proceduralmente como pixel art para repetição. São referências para conferir no modelo: não há ainda validação visual no Blender nem no Godot. Os 13 azulejos existentes das espécies antigas foram preservados; 33 materiais lisos adicionais usam as cores do gerador Blender.

## Estado e limites

As 22 folhas solicitadas estão disponíveis. As medidas fora do pedido são sugestões, sujeitas à definição durante a modelagem. O gato foi ajustado para cinza, em conformidade com o azulejo de pelo existente. A aplicação dos materiais, o acabamento geométrico e a escala precisam ser conferidos no Blender e no jogo.
