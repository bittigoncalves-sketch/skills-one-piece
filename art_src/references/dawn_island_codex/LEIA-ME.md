# Dawn Island — referências de modelagem, lotes A e B

Referências conceituais geradas com a ferramenta de imagens integrada do Codex;
não são modelos, plantas executivas, imagens do mangá ou validação dentro do jogo.
A modelagem, a integração e os testes no jogo são de responsabilidade do Claude.

## Folhas

| Arquivo | Conteúdo |
|---|---|
| `dawn_mapa_conceito.png` | Visão de cima baseada na planta real da Fase A: sul embaixo, mercado à esquerda da praça, casas e fazenda à direita, mata, Terminal e muro ao norte. |
| `foosha_vista_geral.png` | Vista 3/4 da vila, moinho, bar, cais e Monte Colubo. |
| `foosha_moinho_tres_vistas.png` | Moinho em frente, lado e costas, com figura humana. |
| `foosha_partys_bar_tres_vistas.png` | Exterior do bar em três vistas. |
| `foosha_partys_bar_interior.png` | Corte visual do interior com balcão, mesas e circulação. |
| `foosha_casas_variantes.png` | Cinco fachadas; a quarta, azul e cercada por jardim, é uma sugestão para o prefeito. |
| `foosha_cais_e_bote.png` | Cais, banca de peixe e bote com barril. |
| `dawn_paleta_materiais.png` | Referência visual dos seis materiais; não é um atlas de jogo. |
| `dawn_mapa_conceito_estudo_anterior.png` | Estudo anterior à planta; não usar para posicionamento ou escala. |

**Posicionamento:** a planta medida em `art_src/validation/dawn_island/planta.png`
é a fonte de verdade, com 1 px = 1 m e placa de 512 × 512 m. A imagem
conceitual acompanha a disposição geral, mas a IA alterou distâncias, contorno
e detalhes; não medir nem transferir coordenadas a partir dela. O estudo
anterior exibe uma escala em quilômetros inventada e deve ser ignorada. A
aparência do Terminal também é esquemática, não uma solução final para o lixão.
As réguas e dimensões nas folhas são aproximações visuais geradas, não medidas
aprovadas. As diferenças entre vistas e a vista geral devem ser resolvidas na
modelagem; o interior não é uma planta arquitetônica precisa.

## Lote B — Monte Colubo

| Arquivo | Conteúdo |
|---|---|
| `colubo_vista_geral.png` | Visão 3/4 de uma montanha baixa, mata e trilha ascendente. |
| `colubo_casa_dadan_tres_vistas.png` | Abrigo rústico de madeira e paliçada, frente, perfil e costas; proporção sugerida de 10 × 8 m. |
| `colubo_casa_na_arvore.png` | Árvore com plataforma, cabana, escada de corda e bandeira, frente e perfil. |

As imagens do lote B são conceitos gerados com a ferramenta de imagens
integrada, não modelos ou reprodução comprovada do cânone. A vista geral é
uma proposta de atmosfera e não reproduz a posição dos marcos na planta
do jogo; para posicionamento use `art_src/validation/dawn_island/planta.png`.
As medidas, inclusive a altura indicada na casa da Dadan, são aproximadas;
ajuste o modelo ao terreno e à escala do jogador. A bandeira com três copos é
um detalhe autoral sugerido. A folha da casa na árvore traz legenda e textos
adicionais gerados pela ferramenta, apesar da solicitação de poucos rótulos.

O letreiro final `assets/textures/dawn_island/placa_partys_bar.png` é um PNG
RGB de 128 × 32, com a inscrição literal `Partys Bar` desenhada em pixels
escuros sobre tábua clara. Foi criado proceduralmente com Pillow e inspecionado
ampliado com nearest. A textura tem proporção 4:1 e o painel informado mede
3,5 × 0,6 m (aprox. 5,83:1): se todo o UV ocupar o painel, a inscrição será
esticada horizontalmente. Ajustar o UV, a área de aplicação ou as dimensões
conforme a aparência desejada. A leitura no modelo e no jogo ainda não foi
validada por nós.

Prompts resumidos: panorama 3/4 do Colubo baixo e florestado com trilha;
abrigo da Dadan rústico, madeira e paliçada, em três vistas; cabana na árvore
em duas vistas, plataforma, escada de corda e bandeira de três copos.

## Materiais

### Animais da Dawn Island

Azulejos 16 × 16, RGB, pixel art de três cores, sem transparência ou
antialiasing, em `assets/textures/dawn_island/animais/`:

| Espécie | Materiais entregues |
|---|---|
| `urso` | `pelo` |
| `tigre` | `pelo` com listras |
| `javali` | `pelo`, `crina` |
| `crocodilo` | `pele` com escamas |
| `vaca` | `couro` com manchas |
| `ovelha` | `la` |
| `porco` | `pele` |
| `galinha` | `penas` |
| `cachorro` | `pelo` |
| `gato` | `pelo` com listras |
| `gaivota` | `penas`, `asa` |

Os arquivos foram desenhados proceduralmente em pixels com Pillow. As bordas
opostas foram comparadas pixel a pixel e os padrões foram inspecionados em
repetição 2 × 2; especialmente em superfícies grandes a repetição pode ficar
visível. Os materiais de detalhes lisos continuam no fallback do gerador dos
modelos. A aplicação nos GLBs e a aparência no jogo dependem de regeneração e
validação pelo responsável pelos modelos; não foram verificadas nesta entrega.

### Materiais da vila

Seis PNGs opacos de 32 × 32 em `assets/textures/dawn_island/`, produzidos
proceduralmente com Pillow a partir de paletas discretas, sem iluminação
direcional pintada. As bordas opostas foram verificadas pixel a pixel; a
repetição pode ainda formar padrões visíveis quando aplicada em grandes áreas.

| Arquivo | Cores, da mais escura à mais clara |
|---|---|
| `grama.png` | `#63913D`, `#6B9944`, `#72A04A`, `#7BA750` |
| `terra.png` | `#B17F4B`, `#B98852`, `#C29059`, `#C99960` |
| `madeira.png` | `#8B5832`, `#976137`, `#A0693E`, `#A97244` |
| `telha.png` | `#B3583E`, `#BC6144`, `#C66A4B`, `#D07552` |
| `pedra.png` | `#9D9787`, `#A8A291`, `#B4AD9B`, `#BEB7A5` |
| `pano_moinho.png` | `#D7CCB2`, `#E0D5BC`, `#E7DDC6`, `#EDE4CF` |

Para pixel art, usar filtragem nearest e ajustar mipmaps/UV conforme o modelo.
A aparência com a iluminação, repetição e escala do jogo ainda precisa ser
avaliada no Godot. A folha de paleta é interpretativa: os PNGs finais têm as
cores exatas acima e não são recortes da imagem gerada.

## Prompts visuais resumidos

- Mapa: editar a planta real, vista ortográfica superior, manter costa,
  caminhos e distribuição das zonas, com visual de jogo em blocos.
- Vila: panorama 3/4 do cais, moinho, bar, casas e Colubo ao fundo.
- Moinho: torre clara de pedra, teto verde, pás de madeira e pano cru, frente,
  perfil e costas com escala humana.
- Bar: madeira, reboco claro, telhado vermelho, varanda e toldo listrado;
  três vistas externas e corte interno com balcão, mesas e passagem.
- Casas: cinco fachadas rurais com telhados variados; uma casa do prefeito.
- Cais: píer de madeira, banca de peixe e bote pequeno com barril.
- Paleta: amostras de grama, terra, madeira, telha, pedra e pano de moinho.

Todas as imagens são interpretações originais para orientar a produção;
fidelidade histórica e aprovação artística permanecem pendentes.
