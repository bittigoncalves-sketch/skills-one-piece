# Dawn Island — referências da vegetação (Lote G)

Folhas geradas para orientar proporções, silhueta e cores; não são desenhos técnicos ortográficos. As medidas abaixo são sugestões de modelagem, salvo onde indicado; réguas desenhadas pela IA não são calibradas. Em caso de inconsistência entre vistas, siga os requisitos do plano. Galhos, nós, copa, frutos e demais partes devem ser modelados em caixas; não reproduza artefatos ou objetos extras das imagens.

Árvores escaláveis: nós salientes a cada aproximadamente 0,8 m e superfície superior da copa plana e caminhável. Árvore Anciã: aproximadamente 35 m, galhos-plataforma em espiral pelo tronco e ninho e baú no topo. Coletáveis devem ser legíveis. Cogumelo-lume: `chapeu` (dia) e `chapeu_noite` (noite); a textura não cria emissão de luz sozinha — o material e a alternância exigem integração.

## Folhas, medidas e legenda técnica de materiais

A lista de materiais é a referência técnica de nomes exatos porque legendas de texto geradas nas imagens podem não estar presentes ou ser imprecisas. Cada nome corresponde a `assets/textures/dawn_island/plantas/<id>/<material>.png`. Algumas superfícies são opcionais ou auxiliares, conforme o formato real da planta.

| Espécie / arquivo `<id>_folha.png` | Medida | Materiais | Estado |
|---|---|---|---|
| `palmeira_coco` | 9 m de altura | `tronco`, `tronco_no`, `galho`, `folhas`, `folhas_sombra`, `raiz`, `fruto` | disponível |
| `carvalho_grande` | 12 m de altura | `tronco`, `tronco_no`, `galho`, `folhas`, `folhas_sombra`, `raiz` | disponível |
| `arvore_anciao` | 35 m de altura (pedido) | `tronco`, `tronco_no`, `galho`, `folhas`, `folhas_sombra`, `raiz`, `plataforma`, `bau`, `ninho`, `ovo` | disponível |
| `pinheiro` | 14 m de altura | `tronco`, `tronco_no`, `galho`, `folhas`, `folhas_sombra`, `raiz` | disponível |
| `abeto` | 13 m de altura | `tronco`, `tronco_no`, `galho`, `folhas`, `folhas_sombra`, `raiz` | disponível |
| `laranjeira` | 6 m de altura | `tronco`, `tronco_no`, `galho`, `folhas`, `folhas_sombra`, `raiz`, `fruto` | disponível |
| `salgueiro` | 9 m de altura | `tronco`, `tronco_no`, `galho`, `folhas`, `folhas_sombra`, `raiz` | disponível |
| `arvore_seca` | 8 m de altura | `tronco`, `tronco_no`, `galho`, `folhas`, `folhas_sombra`, `raiz` | disponível |
| `arvore_caida` | 8 m de comprimento | `tronco`, `tronco_no`, `galho`, `folhas`, `folhas_sombra`, `raiz` | disponível |
| `amoreira` | 3 m de altura | `tronco`, `tronco_no`, `galho`, `folhas`, `folhas_sombra`, `raiz`, `fruto` | disponível |
| `arbusto_praia` | 0,8 m de altura | `folha`, `caule` | disponível |
| `colmeia` | 0,7 m de altura | `galho`, `mel` | disponível |
| `ninho_ovos` | 0,8 m de largura | `ninho`, `ovo` | disponível |
| `cogumelo_marrom` | 0,4 m de altura | `chapeu`, `pintas`, `pe` | disponível |
| `cogumelo_vermelho` | 0,4 m de altura | `chapeu`, `pintas`, `pe` | disponível |
| `cogumelo_lume` | 0,4 m de altura | `chapeu`, `chapeu_noite`, `pintas`, `pe` | disponível |
| `erva_cura` | 0,5 m de altura | `folha`, `caule`, `flor` | disponível |
| `camomila` | 0,45 m de altura | `folha`, `caule`, `flor` | disponível |
| `moita_trevo` | 0,2 m de altura | `folha`, `caule`, `trevo4` | disponível |
| `samambaia` | 0,8 m de altura | `folha`, `caule` | disponível |
| `junco` | 1,2 m de altura | `folha`, `caule`, `espiga` | disponível |
| `lirio_dagua` | 0,5 m de largura | `folha`, `caule`, `flor` | disponível |
| `fogueira_cozinha` | 1 m de largura | `pedra`, `lenha`, `brasa`, `panela` | disponível |

## Azulejos e validação

104 PNGs pixel art, 16×16 RGB sem alfa, com bordas correspondentes; feitos proceduralmente para repetição. A validação do arquivo não comprova que o aspecto ou a densidade de textura estejam corretos nos modelos. Conferir repetição e escala no Blender e, depois da integração, colisões, escalada e aparência no Godot.
