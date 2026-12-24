---
name: criar-fera-gigante-one-piece
description: Criar um animal gigante de One Piece como chefe de ilha secundária no SKILLS ONE PIECE, do modelo no Blender até a luta e o co-op. Use para "animal gigante", "fera", "boss animal", "próximo lote das ilhas de animais", tricerátops, tiranossauro, escorpião, Lapahn, White Walkie, komainu, dragão, pássaro gigante, ou para ajustar o urso-tigre, o tigre-elefante e a tartaruga-vaca. A ilha em si usa criar-ilha-one-piece.
---

# Fera gigante

O plano, a escolha dos animais, as fontes e a ordem dos lotes estão em `docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md`. Leia a linha do animal e o lote antes de começar. Pedido do dono: uma fera diferente por ilha, com biomas variados, escolhida da obra.

## Quatro peças
| Peça | Arquivo |
|---|---|
| 1. Corpo e clipes | `tools/blender/feras_raras.py`: `esp_<id>()` e `clipes_<id>()` |
| 2. Ficha na loja | `tools/mapa_ilha/registrar_feras.gd`: vida, passeio, corrida, alerta |
| 3. Golpes | `src/historia/bosses/feras/golpes_de_fera.gd`: entrada em `TABELA` |
| 4. Lugar no mapa | `area_animais` com `especie: "fera_<id>"` no gerador da ilha |

`combate_de_fera.gd` é o cérebro e `fera_da_ilha.gd` é o corpo; `PopulacaoDeAnimais` lê a tabela. Se um animal parece exigir código novo no cérebro, tente antes combinar os campos existentes.

## Passo a passo
1. **Papel da luta em uma frase**, diferente das outras feras. Hoje: urso-tigre agarra e enfurece; tigre-elefante investe e pisa; tartaruga-vaca é tanque.
2. **Corpo.** Frente = −Y. Reaproveite `patas()` e `cauda()`. Ossos `pata_*` ganham joelho no jogo; mandíbula e cauda são desenhadas no script. Faça idle, andar, correr, dor, morte e um clipe por golpe.
   `blender -b --python tools/blender/feras_raras.py -- --so=<id> --previa`
   Olhe a prancha em `docs/agentes/provas/` antes de seguir: silhueta reconhecível, pés no chão, nada solto.
3. **Registrar:** `tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/registrar_feras.gd` e depois `tools/dev_tests/godot_seguro.sh --import`.
4. **Golpes:** de 3 a 4. `impacto` é o segundo do contato **dentro do clipe**; é ele que casa a pata no chão com o dano.
5. **Mapa:** área com `quantidade: 1`, longe da chegada e do cais. Rode o gerador e depois `decorar_ilhas.gd -- --so=<ilha>`, porque o gerador muda o terreno sob as árvores.
6. **Provar** e atualizar o plano com o que foi medido.

## Números e leitura
- Aviso de 0,6 s no mínimo, mesmo em fúria (`aviso_de` garante). Corpo grande pede mais: as atuais usam de 0,7 a 1,7 s.
- Dano de 25 a 35 da vida base 100, somando os contatos.
- Todo golpe forte tem `recupera`, a janela de contra-ataque. Investida errada atordoa.
- `hitbox` é o tronco, sem a cauda. A caixa do arquivo inteiro dava 12 m de área de acerto.
- `corre` percorre a faixa e fere quem a cabeça alcança; a parede encerra. Confira `toque` contra o tamanho da cabeça.
- `protege` vale só do aviso ao último contato. Uma defesa que sobra depois deixa a fera imune.
- O nível é o topo da faixa da ilha: não embuta nível no dano nem na vida da ficha.

## Formas e recursos já prontos
- `forma: "xis"`: duas faixas cruzadas a 45°; os quatro vãos são seguros. `comprimento` total, `largura`, `frente` até o centro.
- `forma: "meia_lua"`, `"hexagono"` (prisão), `"discos"` (três quedas; `espaco`), `"refugio"` (arena inteira com zona segura; `abrigo`). Cor e símbolo saem do dano e do golpe em `golpes_de_fera.estilo_de`; `nivel`/`simbolo` na tabela forçam outro.
- Conferir no convidado: `SOP_LOTE=2 SOP_FERAS=<id> bash tools/dev_tests/run_net_coop_reacao.sh feras`, um chefe por vez se ele tiver mais de 5 golpes.
- `cava: true` com `salta`: o corpo anda por baixo do chão até o alvo e irrompe. Só o desenho afunda; declare o clipe em `F.ENTERRA` no script do Blender.
- `F.ASSENTA = True`: nenhum quadro põe o pé dentro do chão. `F.exportar_peca(b)`: peça de cenário parada.
- `"livres": [[centro local, raio]]` no estilo do decorador: a decoração não entra na arena.

## Armadilhas
- Em `construcoes` do gerador, o 2º campo é a LARGURA em metros (0 = natural), não escala. Confira o `tamanho` gravado no anexo.
- Rocha visível vem de `SOLO_CALCADA` com degraus na altura (cânion, montanha); `SOLO_ROCHA` sai verde.
- Foto de golpe com um contato só: use a fase `"aviso"` em 0,9–0,97; a fase `"contatos"` dura um instante e a foto sai atrasada.
- Animal que nada ou voa não tem suporte no cérebro atual. Defina antes a janela em que o jogador consegue alcançá-lo.
- Várias feras na mesma ilha não podem perseguir o jogador juntas: separe as áreas e confira `alerta`.
- `dawn_animal_*` e `fauna_*` têm aparência protegida. Faça corpo novo, não edite esses.

## Provar
```bash
tools/dev_tests/testar.sh test_feras_gigantes test_prisao_de_criaturas test_bichos_soltos test_articulacoes test_gorila_rei test_compila
SOP_LOTE=2 SOP_FERAS=<id> SOP_LOG=<scratchpad>/feras bash tools/dev_tests/run_net_coop_reacao.sh feras   # até 6 ids por vez
```
Acrescente a espécie ao teste: acerta dentro e não fora, cada golpe é usado, não sai da área, dá XP e baú. Falta playtest e FPS com placa de vídeo.
