---
name: testar-one-piece
description: Como rodar, escrever e interpretar testes do SKILLS ONE PIECE (Godot headless) sem travar a máquina. Use sempre que for provar uma mudança do jogo, criar um test_*.gd, investigar teste vermelho, separar regressão nova de falha antiga, comparar antes e depois ou fazer regressão ampla. Gatilhos - "testar", "rodar os testes", "ver se quebrou algo", "por que o teste falhou", "validar a mudança". Para dois processos em rede use testar-coop-one-piece; para custo e FPS use medir-desempenho-one-piece.
---

# Testar o SKILLS ONE PIECE

O Godot é um só para todos os agentes e o mapa completo ocupa cerca de 3,5 GB: em 18/12/2026 dois ao mesmo tempo travaram a máquina. Por isso tudo passa por uma fila.

## Comandos (da raiz do projeto)
| Preciso de | Comando |
|---|---|
| Rodar um ou mais testes | `tools/dev_tests/testar.sh test_x test_y` |
| Repetir ignorando o resultado guardado | `FORCAR=1 tools/dev_tests/testar.sh test_x` |
| Teste longo (o padrão é 570 s) | `TETO_S=590 tools/dev_tests/testar.sh test_x` |
| Script avulso (gerador, registro, medição) | `tools/dev_tests/godot_seguro.sh -s res://tools/...` |
| Asset novo ou `class_name` novo | `tools/dev_tests/godot_seguro.sh --import` |
| Todos os scripts compilam? | `tools/dev_tests/testar.sh test_compila` |

- `testar.sh` já pega a fila. Não o embrulhe em `flock`: ele esperaria por si mesmo.
- Ele roda numa foto do código. Editar durante o teste é seguro, mas a edição só vale na rodada seguinte.
- Se nada mudou, devolve o resultado guardado, com o horário. Isso não é uma rodada nova: diga qual das duas foi.
- Nunca abra janela na tela do dono. Bateria longa vai em segundo plano.

## Escolher o que rodar
1. O teste da própria mudança.
2. Os vizinhos: `grep -ln "NomeDaClasse" tools/dev_tests/test_*.gd`.
3. `test_compila`, sempre. O import do editor não acusa erro de script.
4. Regressão ampla só a cada cinco melhorias ou quando mudar algo comum (`personagem_mine_piece.gd`, `reacao_de_golpe.gd`, `Player.gd`, mapa).

## Escrever um teste
Copie a forma de um vizinho curto, como `tools/dev_tests/test_faixa_de_dano.gd`: `extends SceneTree`, função `ok(rotulo, condicao)` que conta falhas e, no fim, `quit(1 if falhas else 0)`.

- **Prove que ele falha sem a mudança.** Use `tools/dev_tests/copia_de_base.sh <pasta no scratchpad>`, desfaça a mudança só na cópia, rode `<pasta>/rodar.sh test_x` e apague a cópia. Teste que passa dos dois jeitos não é evidência.
- Garanta o `quit()` em todos os caminhos. Erro de script no meio de um `await` deixa o Godot parado até o vigia encerrar com código 125.
- Meça a consequência (vida perdida, metros andados, quadro do acerto), não a chamada da função.
- Inclua um controle: "sem a prisão, o inimigo bate". Sem ele, um inimigo quebrado passa como preso.
- Espere quadros de física. Ao entregar missão, a cena deixa o jogador imune: espere acabar antes de medir dano.
- Sorteio pede semente fixa ou várias repetições.

## Ler o resultado
- Código de saída primeiro, depois as linhas `FALHA` e `SCRIPT ERROR`. Um teste pode imprimir "ok" e ter erro de script no meio.
- O log completo é o caminho impresso em `log=`; busque nele com `grep -a` em vez de rodar de novo. O histórico está em `.cache_testes/historico.tsv`.
- Falhou? Antes de chamar de "antiga", prove: rode na cópia sem a sua mudança ou ache o registro em `docs/erros.md`.
- `test_compila` sai com 1 por 11 scripts antigos (medido em 23/12/2026). Compare a lista, não só o código: um 12º é seu.

## Relatar
Diga o comando, o código de saída, a contagem e o que ficou sem verificar. Headless não prova aparência, som, FPS nem sensação: escreva "falta playtest". Causa nova descoberta vai para `docs/erros.md`.
