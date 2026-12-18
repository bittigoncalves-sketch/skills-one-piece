# Fauna das ilhas 1 e 2 — Lote H

Folhas para orientar a modelagem de espécies selvagens; não incluem domésticos. As dimensões são as referências do pedido; as réguas geradas nas imagens são indicativas e podem não estar calibradas. As vistas orientam silhueta e cores, mas não são plantas ortográficas precisas. Modelar partes como caixas e conferir proporções, hierarquia das asas e identificação visual no Blender.

O gorila-das-montanhas é selvagem, com pelagem escura e costas prateadas, sem coroa ou adornos: mantenha-o distinto do Gorila-rei da Ilha dos Macacos. A harpia é a ave de rapina, com crista de penas, não uma criatura humanoide. A envergadura indicada corresponde às asas estendidas.

## Referências e legenda técnica de materiais

Cada material corresponde a `assets/textures/fauna_ilhas_1_2/<id>/<material>.png`. Os nomes são propostos para o gerador Blender; a geometria e o mapeamento efetivos precisam ser alinhados com a integração.

| ID / folha | Medida | Materiais | Estado |
|---|---|---|---|
| `macaco` | 0,7 m em pé | `pelo`, `claro`, `rosto`, `olho`, `unha` | disponível |
| `macaco_alfa` | 1,2 m em pé | `pelo`, `claro`, `rosto`, `olho`, `costas`, `pintura`, `unha` | disponível |
| `papagaio` | 0,4 m de altura | `verde`, `amarelo`, `penas`, `asa`, `bico`, `pe`, `olho` | disponível |
| `raposa` | 0,5 m no ombro | `pelo`, `claro`, `nariz`, `olho`, `pata` | disponível |
| `alce` | 2 m no ombro | `pelo`, `focinho`, `galhada`, `casco`, `olho` | disponível |
| `bufalo` | 1,6 m no ombro | `pelo`, `focinho`, `chifre`, `casco`, `olho` | disponível |
| `bisao` | 1,8 m no ombro | `pelo`, `crina`, `focinho`, `chifre`, `casco`, `olho` | disponível |
| `lagarto` | 0,3 m de altura; 1,2 m de comprimento | `escamas`, `barriga`, `olho`, `unha` | disponível |
| `aguia` | 0,9 m de altura; 2 m de envergadura | `claro`, `penas`, `asa`, `bico`, `pe`, `olho` | disponível |
| `pelicano` | 1,2 m de altura | `penas`, `asa`, `bico`, `bolsa`, `pe`, `olho` | disponível |
| `gorila_montanhas` | 2,2 m em pé | `pelo`, `costas`, `rosto`, `focinho`, `mao`, `unha`, `olho` | disponível |
| `harpia` | 1,1 m de altura; 2,5 m de envergadura | `penas`, `asa`, `barriga`, `crista`, `bico`, `pe`, `olho` | disponível |

## Texturas e validação

70 azulejos PNG 16×16 RGB sem alfa, com bordas correspondentes, produzidos proceduralmente para repetição. As verificações de arquivo não comprovam aparência na malha, alinhamento das listras, voo, animações ou integração no Godot.
