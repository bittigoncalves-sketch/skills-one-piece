---
name: medir-desempenho-one-piece
description: Medir e melhorar desempenho do SKILLS ONE PIECE - FPS, engasgo, custo por quadro, carga do mapa, memória, multidão de NPCs, efeitos pesados e custo no convidado. Use para "está travando", "FPS baixo", "lag com muitos inimigos", "demora para carregar", "PC fraco", "otimizar", ou depois de acrescentar NPC, animação, efeito, árvore ou ilha em quantidade.
---

# Medir desempenho

Sem número antes e depois, não houve melhoria. Várias otimizações plausíveis deste projeto não deram ganho quando medidas; fundir as casas da vila é um exemplo.

## 1. Classificar a queixa
| Sintoma | Suspeito | Medir com |
|---|---|---|
| Lento parado, olhando a paisagem | Desenho (placa de vídeo) | exige janela: peça a medida ao dono |
| Lento perto de inimigos | Script e física | `medir_cpu_perto_de_inimigos.gd`, `medir_custo_npcs.sh` |
| Tranco isolado | Criação de nó, shader ou modelo no quadro | pior quadro, não a média |
| Demora para abrir | Carga do mapa | `medir_entrada_historia.gd` (meta: até 3 s) |
| Só o convidado sofre | Corpos do co-op | `medir_custo_convidado.sh` |
| Piora com o tempo | Nós ou timers que sobram | contagem de nós ao longo da luta |

As ferramentas estão em `tools/dev_tests/medir_*`. Leia o cabeçalho antes: ele diz o que mede e se precisa de janela.

**Limite importante:** nossas medidas são headless, só CPU. Elas não dizem o FPS. Medida de desenho abre janela, o que é proibido na tela do dono; entregue a ele o comando pronto.

## 2. Medir direito
- Rode pelo `tools/dev_tests/godot_seguro.sh`, um por vez. Outro Godot ou Blender aberto muda o resultado: anote a carga da máquina.
- Alterne antes e depois por rodada (A B, B A). Duas medições em sequência medem também o aquecimento.
- Três rodadas ou mais; informe mediana e pior quadro.
- `Cronometro` separa o custo por função. Ligue só na medição.
- Meça no mapa real. Cena vazia esconde o custo da colisão.
- Para o "antes", use `tools/dev_tests/copia_de_base.sh <pasta no scratchpad>`, com a mudança desfeita só na cópia.

## 3. Referências já medidas
| O quê | Valor | Fonte |
|---|---|---|
| 80 NPCs com vida, juntas e golpes | 0,84 a 0,92 ms por quadro (teto 1 ms) | `docs/ARTICULACOES.md` |
| Montar uma ilha de 512 m | 133 a 135 ms | `docs/SHELLS_TOWN_PLANO.md` |
| Memória com carga por distância | 1700 → 1145 MB | `docs/CARGA_DO_MODO_HISTORIA.md` |

São da época em que foram medidas. Refaça antes de usar como base de comparação.

## 4. Consertar, do mais barato ao mais caro
1. **Não fazer:** longe, invisível ou parado não calcula. Já existe economia a 18 m e 40 m da câmera.
2. **Fazer menos vezes:** alternar quadros entre instâncias, com fases diferentes.
3. **Fazer uma vez:** cache por modelo ou malha, não por instância.
4. **Espalhar:** orçamento de tempo por quadro, como o espelho do co-op faz ao montar corpos.
5. **Agrupar o desenho:** `MultiMesh` para grama e repetidos.
6. Reescrever o algoritmo, por último.

Não corte qualidade visual em silêncio: em jogos, a prioridade do dono é qualidade. Se o ganho exige perder acabamento, prefira ligá-lo a um modo gráfico.

## 5. Pronto quando
O número melhorou além da variação entre rodadas, os testes da área passam e o comportamento é o mesmo. Relate comando, máquina, rodadas, mediana, pior quadro e o que ficou sem medir. Se não houve ganho, diga isso, desfaça a sua mudança e registre a tentativa para ninguém repeti-la.
