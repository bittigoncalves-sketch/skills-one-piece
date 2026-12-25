# Checkpoint — localizador, cartas de captura, vendedor de cartas, altura dos NPCs (04/12/2026)

## Pedido (meta do dono)
1. Item **Localizador** no inventário: uma bússola que aponta, como nas missões, para os NPCs que vendem algo.
2. Tirar a **recarga** das pokébolas e trocar as pokébolas por **cartas**.
3. Um NPC na vila que **vende cartas de captura**.
4. Ajustar a **altura dos NPCs** (o print do dono mostrava NPCs flutuando).

## O que foi feito (não commitado)

| Parte | Arquivos |
|---|---|
| Altura: `mais_baixo` ignora malha vazia e só desce por `Node3D` | `src/historia/npcs/npc_da_ilha.gd` |
| Localizador: item da mochila; ativo na barra, bússola das missões acima da barra; botão direito = próximo; fila da ilha atual | `src/historia/localizador/localizador_de_vendedores.gd`, `ItensDoJogo` (`NA_MOCHILA`), `progressao.itens_possuidos` e `_por_na_mochila`, `HistoriaHud._input` e `ligar_localizador`, `ModoHistoria`, `assets/ui/barra/localizador.svg` |
| Quem vende: `LojaDeNpc.vende()`; falso na corrida e no treino | `loja_de_npc.gd`, `loja_da_corrida.gd`, `loja_do_treinador.gd` |
| Cartas: um visual para a mão, o voo e a captura; sem recarga | `src/historia/captura/carta_de_captura_visual.gd`, `captura_de_inimigos.gd`, `pokebola_arremessada.gd`, `animacao_de_captura.gd`, `assets/ui/barra/carta_de_captura.svg` |
| Vendedor de cartas: feira da Vila Inicial, ao lado do armeiro | `src/historia/npcs/loja_de_cartas.gd`, ficha em `npc_da_ilha.gd`, aparência em `visual_de_morador.gd`, `catalogo.json` + `npc_vendedor_cartas.glb` (cópia do boneco do armeiro, só para o editor), peça `vila_npc_vendedor_cartas` no `baseplate.json` |

## Decisões minhas (a confirmar; cada uma muda em um só lugar)
- **Id interno:** continua `pokebola`, que é a chave do save, da barra e do inventário; o jogador só vê "Carta de captura". Gatilho para migrar: um segundo item de captura.
- **Preços:** 1 carta = 40; maço de 5 = 180 (`LojaDeCartas.OFERTAS`). Estoque inicial 3 e teto 99, como antes.
- **Localizador:**
  - nasce na mochila, e o jogador o arrasta para a barra;
  - aponta primeiro para o vendedor mais perto;
  - o botão direito passa ao próximo;
  - só conta a ilha atual (no mar ou numa ilha sem vendedor, valem todos).
- **Carta:** moldura vermelho-escura, face de pergaminho e selo dourado em losango; voa girando deitada; na captura cai deitada e chacoalha.

## Ajuste pedido pelo dono (04/12/2026)
- **Pedido:** "no disparo da carta disparar em linha reta com uma animação estilosa com a carta indo girando na horizontal, mão direita apoia no ombro esquerdo e lança a carta".
- **Poses** (`CapturaDeInimigos._poses_da_carta` / `_clipe_entre`):
  - preparo: braço direito cruzado e mão no ombro esquerdo, com o tronco torcido;
  - soltura: o braço varre para fora, de revés;
  - o lançamento parte do preparo, sem voltar ao repouso.
- **Voo** (`reta`): sem gravidade, sem atrito e sem ruído, de 20 a 42 m/s pela potência; some aos 48 m. A carta voa deitada, girando no próprio plano.
- **Defeito corrigido junto:** a carta em voo só testava os grupos inimigo, animal e besta do mar. Agora usa `GRUPOS_DE_ALVO`, que inclui os moradores da Dawn.

## Validação

| Teste | Resultado |
|---|---|
| `test_localizador_e_cartas` (cena real) | 24/24 |
| `test_probabilidade_de_captura` (estoque sem recarga, loja, visual) | 35/35 |
| `test_npcs_pes_no_chao` | 75/75 |
| `test_recrutar_mine_piece` (poses e voo reto) | 40/40 |
| `test_animacao_de_captura` (alvo trocado de bandido para pirata: só pirata e marinheiro podem ser aliados) | 16/16 |
| reputação, conversa com NPC, inventário | passaram |

**Visual APROVADO pelo dono (04/12/2026)**: fotos em `art_src/validation/localizador_cartas/` (`tools/dev_tests/capturar_localizador_cartas.gd`).

## Próximo passo
Aprovação visual; calibrar preços se o dono pedir.
