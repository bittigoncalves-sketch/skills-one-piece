# testador-qa — relatório (23/12, PARCIAL ~01:45)

Logs: `.cache_testes/` (citados abaixo) e `/tmp/claude-1000/s/528682100767/scratchpad/` (temporário).
"base" = cópia `copia_de_base.sh` com a mudança desligada só na cópia.

## 1. Pedido e lista completa
- Regressão da reação a golpe (paralisia) + teste novo provando no jogo: FEITO.
- Arcos, Alvida, avisos, chefes, ícones da loja, imobilização, oto_oto, animais, test_compila: ver tabela e seção 5.

## 2. O que mudou (só tools/dev_tests; src/ não editado)
- `test_paralisia_npcs.gd` (novo).
- `test_loja_frutas_precos.gd` (HUD atual, regras de ícone, OCEAN MAN no topo).
- `test_chefes_e_capangas.gd:110` (ZONA_DO_REVIDE, commit 359c425d).
- `test_alabasta_arco.gd:80` (teto 200 -> 600 golpes).
- `test_alvida_no_mapa.gd` (barril sai do Pescador; guarda contra nulo, sem afrouxar asserção).
- `test_alvida_chefe_modelo.gd:42` (combate próprio no lugar da IA do mod retirada).

## 3. Provas e classificação
| teste | antes/base | depois | classificação | log |
|---|---|---|---|---|
| test_paralisia_npcs | sem paralisia: 9 FALHAS | 0 falhas | a paralisia faz passar | test_paralisia_npcs.36b6ab390ecd.log |
| test_gorila_rei | "não se cura 440→631" | igual | ANTIGA | scratchpad/antes_test_gorila_rei.log |
| test_harpia_investida | 2 falhas | iguais | ANTIGA | antes_test_harpia_investida.log |
| test_harpia_voo | "Harpia no mapa vivo" | igual | ANTIGA | antes_test_harpia_voo.log |
| test_moradores_quadrados | 8 falhas | iguais | ANTIGA | antes_test_moradores_quadrados.log |
| test_reputacao_moradores_cartazes | "ROSTO do chefe" | igual | ANTIGA | antes_test_reputacao_moradores_cartazes.log |
| test_comportamento_bestas_mar | 59/64 | 59/64 | ANTIGA | scratchpad/abres |
| test_ataques_agua_bestas | 36/40 | 36/40 | ANTIGA | scratchpad/abres |
| test_animais | 8 falhas | 8 linhas idênticas | ANTIGA (lista abaixo) | test_animais.4664fc1de488.log |
| test_loja_frutas_precos | não compilava | 500/500 | teste atualizado | test_loja_frutas_precos.fc9bc3d66086.log |
| test_alabasta_arco | sem golpes de chefe: HP idêntico golpe a golpe | 27/27 | teto do TESTE | scratchpad/alabasta*.log |
| test_chefes_e_capangas | - | saida=0 | teste atualizado | resto_saida.txt |
| test_alvida_chefe_modelo | exigia ia_do_mod | saida=0 | teste desatualizado | test_alvida_chefe_modelo.2f39e79defff.log |
| test_arlong_arco | 125 (articulacoes.gd em edição) | saida=0 | resultado antigo inválido | test_arlong_arco.d7ec8d61ecc9.log |
| test_alvida_no_mapa | quebrava em :62 | 3 FALHAS (boca/textura) | DEFEITO DO JOGO, não é da paralisia | test_alvida_no_mapa.611c01b8cae7.log |
| test_avisos_de_comum | - | 2 FALHAS "lutou (golpes>=1)" | TESTE desatualizado | test_avisos_de_comum.6d2f727eb246.log |
| test_avisos_de_tecnica | - | 5 FALHAS "técnicas usadas: []" | TESTE desatualizado (mesma causa) | test_avisos_de_tecnica.26a76e323183.log |
| test_aliados_combate | - | 2 FALHAS | 1 teste desatualizado, 1 defeito do jogo | test_aliados_combate.1b96c2c3ac9d.log |
| test_imobilizacao | sem reação: também falha | X/V falham | não é da paralisia (abaixo) | scratchpad/imob_*.log |

### Causas
- **Alvida de cena em caixa branca**: `palco_da_alvida.gd:12` usa `mp_alvida`; `mapas/modelos/mp_alvida.glb` não existe (catalogo.json:11006 ainda o lista). `carregar` devolve o bloco (:100-104), sem cabeça nem boca. Correção sugerida: usar `sop_alvida_boss`. A chefe da luta está certa.
- **avisos_de_comum/tecnica**: os testes medem a IA do mod; `PersonagemMinePiece` não cria mais `IaDoMod` (só `mc_corpo_do_mod.gd:43`), e `auditoria` só é alimentada por técnicas. Aviso do corpo a corpo básico: coberto por test_melee_modo_chefe (rodado pelo coordenador, não por mim).
- **aliados "pets antigos desligados"**: teste velho; `regras_de_aliados.gd:12` `PETS_ANTIGOS_ATIVOS := true` (dono, 17/12).
- **aliados "perfil sai do modelo"**: defeito pequeno do jogo. Variantes (`pi_marine_m_ref`, `pi_pirate_*`) não entram em `_por_modelo` (`dados_east_blue.gd:49-59`); capturado não grava `perfil` (`recrutamento.gd:91`); cai no perfil PADRAO, dano 10 em vez de 12/14 (`combate_do_aliado.gd:30`). Sonda: `pi_marine -> ficha '' dano=10`. Não testei capturando no jogo.
- **imobilizacao, X**: a Doll faz golpe com `teleporte` (`oficial_da_marinha.gd:99-100` e `:180-200`) e salta de z=-8 para z=+1,3 no quadro 10, antes do acerto. Falha também sem reação a golpe e sem golpes de chefe. Sem o teleporte: X passou nas 3 execuções. Golpe é sorteado, por isso é intermitente. Decisão de jogo pendente: a Mochi deve ou não poder errar a Doll que se teleporta.
- **imobilizacao, V**: sem teleporte passou 2 de 3; na outra a Doll ficou parada em z=-8 e não foi presa. Causa do V: NÃO VERIFICADA (sem reação: também falha).

### test_animais, as 8
1-2. "56 áreas" e "155 animais": o teste só exclui `macacos_`/`dw_`; baseplate tem 32/82 e os anexos somam 24/73. Teste velho.
3. voadores fora da altura (`fauna_papagaio`): causa NÃO VERIFICADA.
4, 5, 8. cow (x2), dog, beagle: retirados de propósito (`fauna_removida.gd:9-12`). Teste velho.
6-7. `gorilla_-_animated_low_poly` não está no mapa (usa `fauna_gorila_montanhas`). Teste velho.

### Passaram (sem classificação a fazer)
reacao_de_golpe, lamina_interrompe, empurrao_do_alvo, luta_empurrao_paralisia 11/0, animais_ilha_toda_e_dano, bestas_mar, brigas_de_npc, aliados_invocados, selvagens, doll_espelha, combate_historia, golpes_de_chefes, luta_do_buggy_no_mapa, alvida (cenas_geometria, derrota_no_mapa, fuzz_e_save, modelo_proprio), arcos amazon_lily, baratie, cabo_gemeo, drum, jaya, little_garden, loguetown.

## 4. Decisões
- Atualizei teste só com mudança de jogo identificada em arquivo:linha; onde o defeito é do jogo, a asserção continua falhando.
- Descartei resultados com "Could not resolve class Articulacoes" e o do intervalo de disco cheio, e repeti.
- Ícones da loja: vi a folha dos 43 não brancos; todos carregam e são distintos. gura/suke quase iguais (só o dono julga). 13 brancos são intencionais.

## 5. NÃO VERIFICADO / não feito
- oto_oto Z intermitente: atual dano 0 em 1 de 3, base 0 de 2. Amostra pequena: causa e relação com a paralisia NÃO VERIFICADAS.
- shiro_shiro F falhou em 1 de 3 (atual). Causa NÃO VERIFICADA.
- Pendentes na fila: arcos restantes, test_compila, desafio_buggy_no_mapa.
- `src/` mudou depois das 00:15 (reacao_de_golpe.gd 00:39, personagem_mine_piece.gd 00:39): repetir os testes de paralisia.
- test_inimigo_lutador não roda: falta `assets/models/base_v2/base_v2_runtime.glb`.
- Sondas de rede co-op: não rodadas por mim. Aparência e sensação: falta playtest.

## 6. Pedidos a outros agentes
- especialista-chefes: Alvida de cena (`palco_da_alvida.gd:12`); Doll teleporta por cima do golpe em preparo.
- engenheiro-de-combate: pausar o clipe do Gorila-rei/Javali-Rei na paralisia (andou 0,14/0,08 s).
- aliados: perfil das variantes recrutadas.
