---
name: balancear-one-piece
description: Ajustar números do SKILLS ONE PIECE - dano, vida, nível, XP, moedas, preços, recargas, custo de energia e dificuldade de inimigos, chefes, frutas e armas. Use para "muito forte", "muito fraco", "morre rápido demais", "sobe de nível devagar", "preço da fruta", "calibrar", "balancear", "voltar os preços de teste", ou ao definir números de conteúdo novo.
---

# Balancear

O dano passa por vários multiplicadores. Quase todo erro grave aqui veio de ajustar um número que já era multiplicado em outro lugar. Descubra o caminho inteiro antes de mudar qualquer valor.

## Onde moram os números
| Assunto | Arquivo |
|---|---|
| Status, pontos por nível, força do inimigo por nível | `src/historia/status_do_jogador.gd` |
| XP, moedas de abate, recompensa de missão | `src/historia/curva_de_xp.gd` |
| Faixa de nível de cada ilha | `src/historia/ilhas/ilhas.gd` |
| Que nível cada inimigo recebe | `src/historia/nivel_dos_inimigos.gd` |
| Piso e teto do golpe básico do inimigo | `src/historia/east_blue/cerebro_mine_piece.gd` |
| Golpes de chefe e de fera | `golpes_de_chefe.gd`, `golpes_de_fera.gd` |
| Fator geral da campanha | `src/historia/dano_da_historia.gd` |
| Frutas akuma | `AkumaRegras`, em `src/combat/akumas/` |
| Lojas | `src/historia/npcs/loja_*.gd` |

## Faixas aprovadas pelo dono
Sobre a vida base 100, antes do nível:

| Quem | Dano por golpe |
|---|---|
| Comum | 8 a 12 |
| Capitão, minichefe | 18 a 22 |
| Chefe, golpe próprio (soma dos contatos) | 25 a 35 |

O inimigo de nível L foi feito para equivaler a um jogador de nível L com pontos divididos por igual. Por isso a luta entre iguais dura o mesmo em qualquer nível. Um ajuste que só funciona no nível 1 quebra essa conta.

## Método
1. **Transforme a queixa em medida.** "Morre rápido" vira golpes até derrotar, segundos de luta ou golpes que o jogador aguenta.
2. **Siga o dano de ponta a ponta:** número da tabela → faixa ou piso → nível → fator da campanha → armadura → vida perdida. Anote cada fator.
3. **Meça hoje** em três níveis: começo, meio e topo da faixa da ilha.
4. **Mude um número só**, no lugar mais específico que resolve. Corrigir um chefe no fator geral muda o jogo inteiro.
5. **Meça de novo** nos mesmos três níveis e confira os vizinhos.
6. **Registre** valor antigo, valor novo e motivo num comentário com data, como fazem os arquivos acima.

Os testes rodam com fator geral 1,0 e a campanha real com 0,5 no dano causado. Diga em qual dos dois mediu.

## Limites
- Decisão que muda o rumo do jogo (preço, ritmo de progressão, kit de fruta) é do dono. Apresente o número atual, o proposto e o efeito. Acerto dentro de faixa já aprovada segue direto.
- Mudança grande de jogabilidade: consulte o Codex pela ponte antes, se ela estiver disponível.
- **Preços de teste:** várias frutas e itens custam 1 moeda para o dono experimentar. Não os "corrija" sem pedido. Para listar o que falta reverter: `grep -rniE "teste|TODO\(dono\)" src/historia/npcs/loja_*.gd` e as notas de preço no índice da memória.
- Dano maior não substitui aviso. Se o golpe parece injusto, veja primeiro o tempo de aviso e a área.
- O convidado do co-op tem calibragem provisória, separada: `docs/COMO_TESTAR_COOP.md`.

## Provar
```bash
tools/dev_tests/testar.sh test_faixa_de_dano test_escala_de_dano test_nivel_dos_inimigos test_curva_de_xp test_status_do_jogador test_compila
```
Fruta: some o teste dela. Preço: `test_loja_frutas_precos`. Se um teste falhar porque a regra mudou de propósito, atualize o esperado e diga isso; nunca alargue a tolerância para passar. Diversão e dificuldade só se confirmam em playtest.
