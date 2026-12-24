---
name: testar-coop-one-piece
description: Fazer e provar que uma mudança do SKILLS ONE PIECE funciona no co-op do Modo História, para anfitrião e convidado, em 2 processos. Use sempre que mexer em inimigo, chefe, aviso vermelho, dano, morte, projétil, NPC, navio, fruta ou qualquer coisa que o segundo jogador precise ver ou sofrer, mesmo que o pedido não cite rede. Gatilhos - "co-op", "convidado não vê", "multiplayer", "rede", "dessincronizado", "aparece como cápsula".
---

# Co-op do Modo História

O anfitrião decide tudo (IA, dano, morte) e o convidado mostra. O defeito típico deste projeto é o recurso funcionar perfeitamente sozinho e o convidado não ver nada.

## Onde fica cada coisa
| Arquivo | Papel |
|---|---|
| `src/historia/espelho_de_entidades.gd` | Posição, vida, remoção, avisos, clipes e golpes, do anfitrião para o convidado |
| `src/historia/fantoches_do_coop.gd` | Monta no convidado o corpo de quem não é `PersonagemMinePiece` |
| `src/historia/ModoHistoriaConvidado.gd` | A cena e o teclado do convidado |
| `tools/dev_tests/net_coop_host_probe.gd` e `net_coop_client_probe.gd` | As duas pontas da sonda |
| `docs/COMO_TESTAR_COOP.md` | Roteiro em duas máquinas e limites conhecidos |

## O que enviar
| O convidado precisa ver | Função do `EspelhoDeEntidades` |
|---|---|
| Área vermelha no chão | `difundir_aviso` ou `difundir_desenho` |
| Área que se move com o dono | `acompanhar_aviso` |
| Golpe que pausa quando o chefe é ferido | `difundir_pausa` |
| Gesto do corpo | `difundir_clipe` |
| Golpe da tabela de chefes | `difundir_golpe` (o executor já chama) |
| Onda ou mira | `difundir_onda`, `difundir_mira` |

Leia a assinatura antes de chamar. Prefira uma dessas a um RPC novo: elas já tratam entrada tardia e dono que sumiu.

## Regras que evitam os defeitos já vistos
- **Dano só no anfitrião.** A cópia visual não fere, senão conta em dobro.
- **Controle do jogador precisa chegar a ele.** Prender a cópia do convidado no servidor não prende o convidado, e ela ainda passa a recusar as técnicas dele. Veja como `executor_de_golpes_de_chefe.gd` usa `net_paralisar`.
- **A cópia não roda física.** `is_on_floor()` nela mente; confira como a fruta mede o chão (`no_chao()`).
- **Efeito pendurado em corpo desligado para no tempo.** Quem tem prazo precisa de `process_mode` próprio.
- **Ordem não é garantida entre canais.** Posição vai por canal sem confirmação e remoção por canal confiável; um pacote atrasado não pode ressuscitar quem saiu.
- **Pacote grande se perde.** O lote fica abaixo de 1100 bytes; não o aumente.
- **Entrada tardia:** quem chega no meio vê o estado atual?
- RPC que o convidado pode chamar confere o remetente e limita os valores no servidor.

## Rodar
```bash
SOP_LOG=<scratchpad>/coop bash tools/dev_tests/run_net_coop_reacao.sh <caso>
```
Casos: `reacao`, `ocean`, `chefe`, `corpos`, `feras`, `vila`, `mapa`. O script já entra na fila; não use `flock` por fora. `SOP_LOTE=2` troca o lote de `corpos` e, em `feras`, testa as outras três. `mapa` conta quem o convidado ainda vê como cápsula.

Caso novo: acrescente nas duas pontas da sonda, com o mesmo nome, e faça o convidado medir o que **ele** vê (corpo, clipe, vida própria), não o que o anfitrião afirma ter enviado.

## Pronto quando
- Saída 0 nos dois processos e nenhum `SCRIPT ERROR` novo nos dois logs.
- A sonda falha sem a mudança.
- O teste de um jogador só continua passando.
- O relatório diz que foi na mesma máquina. Atraso, perda de pacote e segundo convidado não foram medidos, a menos que tenham sido.
