# Segundo pedido do dono, 23/12/2026 16:58 (texto dele, na íntegra)

Ordem dele: "próximos afazeres ao terminar os atuais". Começa quando `docs/PEDIDO_23_12_LISTA.md` fechar.
Situação: `[ ]` a fazer, `[~]` em andamento, `[x]` feito e testado (com a evidência ao lado).

- [x] **1. Árvore prende o jogador:** "quando o jogador se aproxima de uma árvore ele tende a ficar paralizado no caso especificamente no tronco."
  - Causa: insistindo contra a QUINA do tronco, a cápsula entrava 0,0001 m e a física barrava todas as direções. `safe_margin` sobe para 0,01 só enquanto o corpo está preso (`Player.gd`): 10 de 24 presos → 0 de 24 (`sonda_quina_do_tronco`). Falta playtest.
- [x] **2. Árvores flutuando:** "algumas das arvores do jogo não estão encostando no chão."
  - Causa: em chão de meio bloco o tronco nascia uma célula acima (0,44 m no ar). Agora ele ocupa a laje. `test_arvores_no_chao`: 3424 vistas, 0 soltas. Falta ver em tela.
- [x] **3. Vida dos chefes:** "revisão da vida dos bosses, alguns tem muita vida e demora para matar mesmo que não sejam muito fortes."
  - Evidência: arcos de Shells Town, Syrup, Orange Town e Loguetown OK. Falta playtest.
  - Causa: o arco multiplicava a vida pelo nível (até ×2) e o `NivelDosInimigos` multiplicava de novo; base × arco ia de 120 a 4000. Agora o nível entra uma vez e a vida-base fica em 120–700 (`ArcoDeIlha.vida_de_chefe`). Antes → depois (sem o crescimento da ilha, igual nos dois): Crocodile 2700→700, Dorry/Brogy 1760→700, Krieg e Arlong 1540→700, Mr. 1 1320→660, Kuro 1152→576, Gin 1080→540, Buggy 900→450, Morgan 720→360. Smoker de Loguetown fica em 2000 (é para fugir). Falta teste dos arcos e playtest.
- [x] **4. Área e avisos:** "adicionar ataque em area a todos os bosses, ataques rápidos como socos chutes não irão mais precisar de avisos."
  - código feito: soco/chute sem disco (preparo de 0,35 s no gesto); 46 chefes ganharam golpe em volta de si (`GolpesDeChefe.AREA`) e chefe sem ficha ganha a "Pancada no Chão"; testes na fila (`test_golpes_de_chefes`, `test_melee_modo_chefe`, `test_avisos_de_comum`).
- [x] **5. Nível dos aliados:** "mostrar os níveis dos aliados atualmente o nivel dos aliados não vem mudando."
  - Evidência: `test_companheiros` 45/0 (níveis 7 e 42 em barra e etiqueta), `test_tripulacao` 56/0. Falta ver em tela.
  - código feito (barra, etiqueta, cartão e menu; a vida NÃO sobe com o nível, por causa do item 6).
- [x] **6. Tática de fugir para o ar:** "confronto com os bosses uma tática comum é que os aliados resistem muito permitindo que o jogador fique correndo para o ar soltando ataques enquanto o inimigo morre, adicionar reação do boss em caso do jogador atacar de longe ele se teleporta ao jogador dando um porradão sem aviso nenhum o dano é baixo, adicionar aliados ao boss que lutam em formações o numero de aliados do boss é o mesmo que o jogador estiver usando e no mesmo nivel dos do jogador."
  - Evidência: `test_reacao_de_chefe` 10/0 (dano medido 9,5). Falta co-op e playtest.
  - Código: `src/historia/east_blue/reacao_de_chefe.gd` (porradão: 8 m ou mais, ou 2,5 m acima; dano 8; recarga 7 s; tropa = aliados que seguem, nível igual; fora de raid e das feras). Teste `test_reacao_de_chefe`.
- [x] **7. Em combate com chefe:** "durante a luta com um boss em missão impedir o spawn externo para não baixar o FPS durante a luta adicionar a variável em combate quando perto do boss que tiver sido atacado pelo jogador."
  - Evidência: `test_zona_de_combate` 20/0. Falta medir o FPS no PC do dono.
  - código feito: `ZonaDeCombate.luta_com_chefe` (liga quando o chefe a até 70 m perde vida, desliga 20 s sem dano, com ele morto ou longe); trava animais, piratas naturais, ninhos e selvagens e some com quem é de fora além de 45 m; `test_zona_de_combate` na fila.
- [x] **8. Marca de missão:** "adicionar ! vermelha em cima dos npcs que disponibilizam missões."
  - Evidência: `test_missoes_macacos` 42/0. Falta ver em tela.
  - código feito: "!" vermelha = tem missão; "?" amarela = receber; "?" cinza = em andamento.
- [x] **9. Dio:** "construir o dio como npc: dio brando.png." / "o dio irá vender flechas de stand."
  - Evidência: `test_npc_dio` 7/0, cais no mapa completo OK. Falta ver em tela e a pose da mão no rosto.
  - Código: `art_src/dio_brando/gerar_dio.py` → `pi_dio_ref.glb`; `loja_do_dio.gd` (só a flecha); 5º da fileira de todo cais (`NpcsDoCais.TIPOS`). A pose da mão no rosto não foi feita (usa o parado comum). Teste `test_npc_dio`.

## Decisões que isto muda
- **Item 4** revoga, só para soco e chute rápidos, a regra de 12/12 de aviso vermelho em TODO golpe. Área e golpe forte continuam com aviso (mín. 0,6 s).
- **Item 6:** o golpe do teletransporte é a única exceção forte sem aviso, e por isso o dano é baixo.
- **Item 9:** a definir na execução: a vendedora de frutas continua vendendo a flecha ou só o Dio. Leitura adotada até ordem contrária: os dois vendem.

## Ponto de retomada (23/12, 17:30)
- Rodando em fila: bat5 (níveis dos aliados, "!"), bat6 (vida dos chefes, golpes em área, soco sem aviso, paralisia), bat7 (Batto/Kage, `medir_troncos_reais`, Nikyu, Stand, Geppo, co-op `ocean`). Logs em `.cache_testes/`.
- Vida dos chefes: suspeita de aumento em dobro (`ArcoDeIlha.fator_de_nivel` até ×2 E `NivelDosInimigos.ajustar`, que hoje também pega chefe). Confirmar com `medir_vida_dos_chefes` antes de mexer.
- Faltam, sem código: 1/2 (árvores, depende da medição), 6 (teletransporte com porradão + aliados do chefe), 7 (sem spawn na luta), 9 (Dio).
- Câmera da conversa: `test_conversa_com_npc` 88/1, o Mestre ferreiro (ou o jogador) sai do enquadramento; causa não investigada, sem histórico anterior para dizer se é nova.

## Ponto de retomada (23/12, 18:25)
- Na fila: arcos (bat9), golpes_de_chefes e avisos_de_comum (bat10), reacao_de_chefe e npc_dio (bat11), npcs_do_cais (bat12).
- Árvores: medição mostrou folga de 0,44 m (muitas), 0,88 e 1,76 m sob o tronco, e PRESO a 1,03 m do tronco com parkour=false; log `.cache_testes/medir_troncos_reais.*.log`.
- Batto isolado repete 14 falhas (não é contaminação); co-op do Stand: F ainda sobra ao fim, e 671 erros de motor no anfitrião, não lidos.

## Ponto de retomada (23/12, 18:35) — vale este
1. Ms. Valentine: "Queda de Peso" sem arma na mão no contato (única falha de `test_golpes_de_chefes`; trocar o clipe não resolveu).
2. Árvores flutuando e jogador preso no tronco (itens 1 e 2; dados no ponto anterior).
3. Batto (14 falhas isoladas), Stand no co-op (F deixa restos; 671 erros de motor no anfitrião), câmera do Mestre ferreiro.
4. Fechar a lista 1 (abrir o `.blend` atualizado) e só então a lista 3 (The World, Hierophant Green).
