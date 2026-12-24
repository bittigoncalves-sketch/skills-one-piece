# Sessão principal — paralisia, piscada vermelha e reação ao dano (22/12/2026)

**Pedido:** paralisar o inimigo enquanto recebe dano (sem mover, usar técnica ou item) e piscada vermelha + reação animada em TODOS os NPCs.
**Lista de cobertura:** `grep -rlE "^\s*func take_damage" src Player.gd --include=*.gd` (26 arquivos + a classe interna `NavioPirata` de `mar/perigos_do_mar.gd:41`, que é navio; quem não tem `take_damage` não recebe dano).

| Quem | Piscada | Tranco | Paralisia | Como |
|---|---|---|---|---|
| `personagem_mine_piece`, `besta_do_mar`, `personagem_selvagem`, `inimigo_do_mapa`, `boneco_de_duelo` | ✔ | ✔ (boneco: só sem `combate_direcional`) | ✔ | `ReacaoDeGolpe.ao_ferir` |
| `animal_da_ilha`; `gorila_rei`, `harpia`, `javali_rei` (via `super.take_damage`) | ✔ | recuo do próprio animador ou clipe de dano, não o `TrancoDeGolpe` | ✔ (chefes: pausa) | `ao_ferir(..., com_tranco = false)` |
| `morador_da_dawn`, `aliado_da_tripulacao`, `tripulante_humano`, `gaivota`, `caranguejo` | ✔ | ✔ | não, de propósito (aliados e moradores) | `ao_ferir(..., false)` |
| `TrainingDummy`, `AutoDummy` | ✔ | não: treino, com animação `damage` própria | ✔ | `flash_dano` + `paralisar_por_dano` |
| `BossActor` (arena, fora do Modo História) | ✔ | sistema de reação próprio | sistema próprio | `flash_dano` |
| `Player` | ✔ | animação de dano própria | atordoamento próprio | fora do pedido (não é NPC) |
| `bau_mimico` | não | não | não | morre no 1º golpe e estoura em nuvem: não há etapa de receber dano |
| `mc_corpo_do_mod`, `entulho_ope`, `municao_mine_piece`, `pata_nikyu`, `tornado_moku`, `barco`, `conves_do_navio` | — | — | — | projéteis, objetos e navios, não são NPCs |
| Convidado do co-op | ✔ no código | ✔ no código | só no anfitrião | `espelho_de_entidades.gd` ao cair a vida; 5 de 5 em 2 processos (`.cache_testes/bateria_0245.txt`) |

**Provas:** `test_reacao_de_golpe` 0 falhas; `test_paralisia_npcs` 0 falhas, e 9 falhas na cópia sem a paralisia (`docs/agentes/provas/sem_paralisia_test_paralisia_npcs.log`).
**Dano de chefe:** `test_faixa_de_dano`: 333 combinações na faixa; maior golpe do Arlong 35,0 antes do nível (sem o teto: 59,5).
**Decisões:** números da paralisia aprovados pelo Codex (`docs/agentes/provas/codex_paralisia_22-12.md`); chefe pausa o golpe em vez de perdê-lo.
**NÃO VERIFICADO:** intensidade da piscada e do tranco em tela (falta playtest). "Uso de itens": nenhum inimigo usa item hoje fora das armas,
que passam pelo mesmo bloqueio (`atirador_de_mosquete.gd` consulta a paralisia).

## Disco vermelho preso no chão (23/12)
- **Defeito:** inimigo comum que saía da cena no meio do golpe (captura, ilha descarregada) deixava o aviso vermelho no chão.
- **Correção:** `CerebroMinePiece._exit_tree` apaga o aviso. **Prova:** com ela, 0 falhas; sem ela, 2 (pirata e marinheiro). `docs/agentes/provas/disco_vermelho_preso_23-12.txt`.
- `test_melee_modo_chefe` e `test_paralisia_npcs`: 0 falhas depois da mudança.
- O teste conta como aviso a área no chão e a mira laser do atirador de mosquete.
- **Correção do que eu disse antes (05:35):** o "TUDO OK" das 04:35 para o mosquete era falso positivo: um disco preso de outro inimigo contava como aviso. Sem ele, o teste acusou o tiro
  "sem aviso". Causa: o atirador recua até 10 m, o laser apaga no disparo e a bala voa ~7 quadros; a sonda só tolerava 6. Agora o voo é calculado pela distância e pela velocidade
  da bala, e os DOIS jeitos de lutar (soco e mosquete) rodam sempre, em vez de sorteio. Resultado: 4 casos, 0 falhas; laser visível 1,13–1,2 s antes de cada tiro.
- **Aberto:** no co-op o convidado não vê a mira laser do mosquete (o estado do atirador não é replicado). Por leitura; vai para a fila.
