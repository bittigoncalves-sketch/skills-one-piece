# Checkpoint — reputação, moradores da Dawn, cartazes de raid (04/12/2026)

## Pedido (meta 2 do dono)
1. Acelerar os diálogos com o mouse.
2. Pelo menos 25 NPCs na 3ª ilha (Dawn). Eles passeiam, interagem com o jogador e podem ser capturados.
3. Recompensa (crimes) × honra na lateral direita da tela. O lado do jogador vem dos atos, nunca de uma escolha: o maior dos dois vence.
4. Raids:
   - sem relógio de 10 min e sem início manual;
   - a 1ª raid só libera com 1000 de honra ou recompensa;
   - as raids começam por **cartazes de procurado** pelas casas e muros. Cada cartaz mostra o rosto do chefe, o número e a recompensa;
   - a Dawn tem 3 raids e as outras ilhas abrigam as demais.

Respostas do dono:
- **Cartazes:** cada raid tem o seu cartaz, e a raid começa nele.
- **Captura:** pela pokébola; o morador entra na tripulação, e capturar é crime.

## O que foi feito (não commitado)

| Parte | Arquivos |
|---|---|
| Diálogo acelerado: mouse segurado = ×5 (texto e tempo da cutscene). Clique com a linha completa passa | `src/ui/caixa_de_fala_cinematografica.gd` (`ACELERACAO`, `fator_de_tempo`), `src/cinematica/cena_cinematografica.gd` |
| Reputação (fonte única de valores e regras) | `src/historia/reputacao/reputacao.gd` |
| Painel na lateral direita, abaixo de fome/sede | `src/ui/painel_de_reputacao.gd`, `src/historia/missoes/inicio_da_jornada.gd`, `HistoriaHud.mostrar_ato` |
| Atos: derrota de personagem/bandido, missão entregue, crimes da tripulação | `ModoHistoria.registrar_ato`, `progressao.entregar_missao`, `aliado_da_tripulacao._crime`, `raid._nascer` (`faccao_original`) |
| Jogador da Marinha não é alvo dos marinheiros | `cerebro_mine_piece._hostil_a` (`Reputacao.lado_do_jogador`) |
| 26 moradores na Dawn | `src/historia/dawn/moradores/morador_da_dawn.gd`, `moradores_da_dawn.gd` |
| Captura de morador | `captura_de_inimigos.GRUPOS_DE_ALVO` + "moradores", `regras_de_aliados.pode_ser_aliado` |
| Raid sem relógio e sem bandeira + Z; início por estágio com a ordem do mod | `src/historia/raid/raid.gd` (`iniciar_estagio`, `liberado`, `chefe_principal`) |
| Cartazes de procurado | `src/historia/raid/cartazes_de_procurado.gd` (`RAIDS_POR_ILHA`) |

Os moradores da Dawn:
- usam o corpo em caixas com aparência sorteada;
- passeiam por 7 áreas da vila;
- E conversa com eles (caixa de fala + `ConversaComNpc`); E logo depois da conversa rouba;
- foge quem apanha ou é roubado.

## Decisões minhas (declaradas; mudar em um só lugar)
- **Valores dos atos** (`Reputacao.ATOS`):
  - aumentam a recompensa: roubo 60, morador morto 150, captura 120, marinheiro 100, oficial 400;
  - aumentam a honra: pirata 50, bandido 40, capitão 400, missão 150.
  - As duas só sobem.
- **Distribuição das raids** (`RAIDS_POR_ILHA`):

  | Ilha | Raids |
  |---|---|
  | Dawn | 1, 2, 3 |
  | Arlong | 4, 5, 7 |
  | Ilha do East Blue | 6, 8, EX |

- **Ordem:** a raid N pede a N−1 vencida (o cartaz mostra "bloqueada").
- **Recompensa escrita no cartaz:** fama do chefe pelo mod × 1000.
- **Recruta capturado:** guarda o visual do morador (`visual`, no save) e, na tripulação, é desenhado com o mesmo corpo em caixas (`MoradorDaDawn.vestir_corpo` dentro do `TripulanteHumano`). O `modelo` `npc_*` só serve à checagem da biblioteca.

## Gatilhos para revisitar
- O dono pedir que atos opostos descontem: trocar a soma por saldo em `Reputacao.registrar`.
- O dono pedir que a vila lembre os mortos e capturados: gravar em `sistemas`. Hoje a vila volta cheia ao recarregar.
- Co-op: o lado usado na hostilidade é o do servidor (`lado_do_jogador` é estático). Revisitar se o convidado precisar de lado próprio.
- Uma ilha nova da campanha: mover estágios para ela em `RAIDS_POR_ILHA`.

## Validação

| Teste | Resultado |
|---|---|
| `tools/dev_tests/test_reputacao_moradores_cartazes.gd` (cena real) | **46/46** |
| `test_raid_obrigatoria.gd` | removido: o recurso saiu |
| `test_raid_mine_piece.gd` | atualizado para cartaz/estágio |
| caixa de fala, raid, captura e recrutamento, combate dos aliados, cutscene da missão 3, conversa com NPC, rastreador | passaram |
| `test_status_recrutamento` | 30/31; a falha é o pão do botão direito (regra de comer anterior; ver `docs/erros.md`) |
| `test_compila` | 11 falhas em `aposentados/` e `tools/anim_editor/`, nenhuma em arquivo desta meta |

**Visual APROVADO pelo dono (04/12/2026)**: fotos em `art_src/validation/reputacao_moradores_cartazes/` (`tools/dev_tests/capturar_reputacao_moradores_cartazes.gd`).

## Próximo passo
Calibrar valores e distribuição se o dono pedir.
