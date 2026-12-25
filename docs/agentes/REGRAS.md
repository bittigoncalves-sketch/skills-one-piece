# Regras da equipe (fonte única: todo agente lê antes de agir)

## Segurança do trabalho do dono
- Há muito trabalho NÃO commitado: proibido `git checkout/restore/reset/stash/clean`; não commite. `remaster/` é somente leitura.
- Edite só o seu território (`docs/agentes/EQUIPE.md`). Fora dele: gancho mínimo com Edit, ou descreva a mudança no relatório.
- Outros agentes editam ao mesmo tempo: releia o trecho logo antes de editar; nunca regrave um arquivo inteiro que não é seu.
- Nunca abrir janela na tela. Disco com ~3 GB: nada de vídeo, render ou cópia grande. Temporários com o SEU nome de agente no arquivo.
- Não perguntar ao usuário (ele está no controle remoto): decida, registre a decisão e o motivo.

## Testes (o Godot é um só para todos)
- Rode `tools/dev_tests/testar.sh test_x`: usa a fila única e devolve o resultado guardado se o jogo não mudou. Nada de laço de espera próprio.
- Você roda SÓ o teste da sua mudança e `test_compila`. A regressão ampla é do `testador-qa`.
- O teste roda numa foto do código tirada na hora: editar durante o teste é seguro, mas a sua edição nova só vale na próxima rodada.
- Classe nova com `class_name` pede um `godot_seguro.sh --import` antes. Todo teste termina em `quit()`, mesmo com erro (o vigia encerra com código 125).
- ANTES x DEPOIS: `tools/dev_tests/copia_de_base.sh <pasta no scratchpad>`, desfaça a mudança só na cópia, rode lá, apague a cópia.
- Confira que o teste FALHA sem a mudança. Teste que passa dos dois jeitos não é evidência.
- Disco: um teste não pode passar de 50 MB de saída (o executor encerra). `test_repouso_de_todos` roda quando `articulacoes.gd` ou um modelo de criatura mudar.

## Verdade
- Cada afirmação leva prova: arquivo:linha, comando + saída, número com método e base, ou URL. Sem prova = **NÃO VERIFICADO**.
- "Todos/todas" exige a lista completa com ✔ ou o motivo da exceção. Faça a lista ANTES, por grep, não de memória.
- Memória do modelo (cânone, API) não é fonte: confira na web/doc ou marque NÃO VERIFICADO.
- Aparência, som e sensação só o dono aprova: escreva "falta playtest".

## Relatório: `docs/agentes/relatorios/<seu-nome>.md` (até ~80 linhas)
1. Pedido e lista completa do que ele cobre. 2. O que mudou (arquivo:linha). 3. Provas. 4. Decisões e motivo.
5. NÃO VERIFICADO / não feito. 6. Pedidos a outros agentes. A resposta final é o resumo disso.
- Prova que precisa durar (antes x depois, prova negativa, decisão de outro agente) vai para `docs/agentes/provas/`: `.cache_testes/` e o scratchpad são limpos.
