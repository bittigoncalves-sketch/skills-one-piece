---
name: criar-ilha-one-piece
description: Criar, ampliar, decorar ou consertar uma ilha do Modo História do SKILLS ONE PIECE (gerador, relevo em blocos, cais, estrada, vila, vegetação, bússola, níveis, streaming). Use para "ilha nova", "mudar o terreno", "adicionar casas ou árvores na ilha", "bioma", "deserto", "tundra", "o cais ficou na água", "a ilha não carrega", "faixa verde no mar". O animal chefe usa criar-fera-gigante-one-piece; a história da ilha usa criar-missao-one-piece.
---

# Ilha

Toda ilha sai de um gerador que pode ser rodado de novo. Editar o JSON do mapa à mão se perde na próxima geração.

## Decidir antes
| Pergunta | Consequência |
|---|---|
| Jornada ou secundária? | Só quem entra em `JORNADA` recebe a bússola. Secundária fica fora, de propósito |
| Onde? | Dentro de x −256 a 5800 e z −1274 a 1392, com 200 m entre placas; fora disso cresce a grade do fundo do mar inteiro |
| Que faixa de nível? | Campo `niveis`; o chefe fica no topo dela |
| Quem nasce solto? | `elenco_mp`. Lista **vazia é sem restrição**; para ninguém use `["nenhum"]` |

Confira esses limites no código e no plano antes de confiar neles: o mapa cresce.

## Passo a passo
1. **Gerador** `tools/mapa_ilha/gerar_ilha_<nome>.gd`, que estende `gerador_de_ilha.gd`. Molde pequeno: `gerar_ilha_animais_raros.gd`. Preencha `_configurar()`; use os ganchos (`_altura_extra`, `_solo_especial`, `_pecas_proprias`) só para o que a configuração não cobre.
2. **Prefixo e grupo exclusivos.** O gerador apaga e refaz tudo com aquele prefixo: um prefixo repetido apaga peças de outra ilha.
3. **Anexo.** Peças vão para um arquivo próprio (`anexo`), não para `baseplate.json`. Há 24 anexos no máximo; ilhas de feras dividem `ilhas_de_animais.json`. Limites em `src/world/mapa_arquivo.gd`.
4. **Tabela:** linha em `src/historia/ilhas/ilhas.gd`.
5. **Gerar e decorar**, nesta ordem:
   ```bash
   tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/gerar_ilha_<nome>.gd
   tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/decorar_ilhas.gd -- --so=<ilha>
   ```
   Estilo de vegetação novo entra em `ESTILOS` de `decorar_ilhas.gd`.
6. **Cais.** `npcs_do_cais.gd` põe sozinho os vendedores a 40 m terra adentro. Ilha pequena precisa de entrada em `DISTANCIA_DO_PIER`, senão eles caem na água ou no morro.
7. **Construção própria:** `tools/blender/construcoes_<ilha>.py` e `tools/mapa_ilha/registrar_construcoes_<ilha>.gd`.

## Desenho
- Um marco visível do mar e uma razão para andar até ele. A chegada é pela borda oeste da placa; o cais, na costa sul.
- `costas_fixas` protege a chegada e o cais do recorte do mar. Sem elas, o jogador nasce dentro da água.
- O perigo maior fica longe da chegada e do cais.
- Duas ilhas do mesmo bioma precisam se distinguir em uma captura: mude relevo e marco, não só a cor.
- Teto sugerido: 400 peças, 700 numa ilha gigante. O peso vem do relevo e das árvores, não do chefe.

## Armadilhas já pagas
- Peça com prefixo `baseplate` tem efeito **global**: uma placa afundada baixou o mar do mundo inteiro.
- Placa 0,65 m acima do mar com costa recortada mostra uma laje verde na água.
- O gerador não grava se o mapa mudou durante a execução. Feche a edição do mapa e rode de novo; não contorne a proteção.
- Rodar o gerador sem redecorar deixa árvores enterradas ou voando.

## Provar
```bash
tools/dev_tests/testar.sh test_mapa_anexos test_streaming_de_ilhas test_npcs_do_cais test_decoracao_ilhas test_compila
```
Crie `test_ilha_<nome>.gd` com base em `test_ilha_animais_raros.gd`: chega e pisa em terra, vendedores no chão, carrega e descarrega, bússola correta, chefe nasce. Confira que a contagem de peças das **outras** ilhas não mudou. Anote memória e tempo de montagem. Falta playtest: costa e aparência só se veem no jogo.
