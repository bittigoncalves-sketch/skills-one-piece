# Inimigos Mine Piece: combate com antecipação de chefe

Estado: planejamento, 12/12/2026. Pedido recebido pela ponte JJJ #555. Nenhum código alterado. Responsável por este documento: Codex; implementação e integração a combinar com Claude após confirmação do dono.

## Escopo confirmado e decisões pendentes

Proposta A (confirmada pelo dono, conforme repasse do Claude #558): manter habilidades, identidade, dano e efeitos do mod; substituir execução sem leitura por preparação visível, impacto delimitado e recuperação. Todos os inimigos combatentes recebem aviso, inclusive comuns, jabs e fallback sem IA do mod. Não transformar NPC neutro em agressor, não adicionar defesa nem skill builder. Chefes próprios continuam como referência; migrá-los não faz parte deste pedido.

Alternativa B: “retirar combate antigo” significa remover também seleção/cadência da IA do mod e criar um controlador de chefe para cada inimigo. Isso amplia muito o escopo e exige contrato separado de fidelidade. Alternativa C: apenas ampliar o desenho atual, preservando dano independente; não satisfaz “dano só dentro da área”. A foi confirmada no repasse #558; B/C ficam apenas como histórico de alternativas descartadas. Ainda falta definir se cada impacto de combo precisa de nova antecipação ou se uma sequência previamente anunciada basta.

## Evidência e lacunas atuais

Inspecionados `avisos_de_tecnica.gd`, `ia_do_mod.gd`, `cerebro_mine_piece.gd`, invólucro `ajustadas/RangeAttackProcedure.gd`, `mc_rede.gd` e `docs/AVISOS_DE_TECNICA.md`.

- `forte()` restringe a chefe ou vida ≥100; a ferramenta também passa por esse filtro. Não basta medir mais personagens sem removê-lo na coleta.
- Sem tabela, alvo jogador ou carga ≥0,3 s, não há desenho. Jabs 100/101 ficam excluídos. Fallback `_melee_vanilla` aplica dano direto por `hurt`, uma vez por segundo, sem aviso.
- Detecção compara skill antes/depois de todo o tick, após `LivingTickEvent`: dano no mesmo tick pode anteceder a detecção; skill repetida ou iniciada e zerada no mesmo tick pode escapar.
- `RangeAttackProcedure` apenas observa e chama a original. A área desenhada não é autorização de dano.
- Medição usa percentis 10/90, carga mediana e janela de 1 s após primeiro impacto. Não garante contenção de todos os cubos, tempos mínimos ou ataques posteriores. Disco calculado pela maior dimensão não contém necessariamente cantos do retângulo medido.
- Origem acompanha o atacante até deslocamento de 0,6 m; depois trava, sem obrigar o ataque real a obedecer. Projéteis posteriores e combos precisam de identidade própria.
- Gerente local: convidado não recebe aviso. `McRede` não é transporte genérico pronto: absorve/conta pacotes, com caminho específico para animação do jogador.
- Documento antigo relata 71 fortes/271 golpes medidos; números históricos, não cobertura atual comprovada.

## Contrato proposto de ataque

Cada execução tem identificador único, atacante/dono, técnica, fase, forma e altura, transformação, instante de início, trava, impacto e fim. Host é autoridade. Estados: preparar → travar → executar → recuperar; cancelar é terminal. Desenho e filtro de dano usam o MESMO descritor.

Interceptar início antes de efeitos ofensivos, não apenas observar mudança de skill após o tick. Inventariar chamadas diretas de `hurt`, contato, projéteis, explosões e dano periódico para evitar caminhos paralelos. Não atrasar uma chamada com referências mutáveis e reaplicá-la depois sem revalidar atacante, alvo e execução.

Na execução, dano continua condicionado às regras originais (colisão, alcance, obstáculos, relações e imunidades) E à inclusão no volume anunciado. Isso não faz todo ponto vermelho causar dano automaticamente. Definir teste por interseção do volume do alvo, inclusive tolerância de borda; projeção no chão sozinha não autoriza dano entre andares. Knockback e efeitos ofensivos dependem da mesma autorização do impacto.

Travar posição/direção antes do impacto com janela de fuga real. Não permitir rastreamento instantâneo após trava. Movimentos necessários à técnica seguem trajetória anunciada; divergência cancela/reanuncia, nunca causa dano invisível. Não reiniciar contadores/efeitos arbitrariamente ao pausar: validar semântica de cada caminho do mod.

Combos: representar fases e janelas distintas, incluindo golpes tardios. Projéteis levam o ID da execução do disparo, mesmo que o dono comece outra skill; anunciar corredor/trajetória e explosão quando aplicável. Área persistente mantém sinalização durante sua atividade. A solução exata para projéteis guiados exige protótipo antes de prometer fidelidade.

## Cobertura de golpes

Inventariar por personagem + técnica + variante + fase, com proveniência e versão da medição. Exercitar distâncias, rotações, alvo móvel, altura e obstáculos; ausência de técnica em amostragem aleatória não prova ausência no repertório.

Para técnicas: medir toda janela ofensiva, incluindo jabs, e preferir volumes derivados dos parâmetros reais. Percentis servem para diagnóstico, não limite seguro. Usar união de formas por fase quando uma área única ficar excessiva. Validar contenção com amostras independentes; limitar dano ao descritor em runtime garante o contrato mesmo fora da amostra, mas pode alterar efetividade e precisa de revisão.

Para melee vanilla: descritor calculado do alcance já existente (largura da ficha e conversão de blocos), direção e altura reais. Preservar dano da ficha; substituir tentativa instantânea por preparação e impacto revalidado. Área genérica é aceitável somente quando derivada desse alcance e usada também na execução.

Técnica desconhecida: não inventar círculo por conveniência. Registrar lacuna e exigir descritor validado antes de liberar esse ataque no novo modo. Bloqueio temporário serve ao desenvolvimento, não é critério de entrega: todos os golpes disponíveis devem estar cobertos. Liberar por grupos completos evita inimigo sem repertório.

## Ritmo e custo

Decisão do dono repassada em #558: tabela conforme carga original e dano, com exemplos carga 0,2 s → aviso 0,1 s; carga 2 s → aviso 1 s; teto 1,5 s. Substitui a proposta anterior de pisos por classe.

Implementação observada do Claude: `clamp(carga × 0,5 × fator_dano, 0,1, 1,5)`, com fatores por `Damage` do mod: <8 → 0,8; <24 → 1; <40 → 1,2; ≥40 → 1,4. Os exemplos exatos correspondem ao fator médio (ou ao piso no primeiro exemplo); outros danos alteram o resultado. Os limiares/fatores são detalhamento da implementação relatada, não confirmação independente de cada coeficiente pelo dono. Aviso ocupa o trecho final da carga; apenas carga menor que o aviso é pausada pela diferença. Preservar recuperação e cadência sem duplicar atraso.

### Revisão estática do risco de primeiro tick (#558)

A pausa atual NÃO garante cobertura do dano ocorrido no mesmo tick. Em `IaDoMod.um_tick`, as procedures de base/classe e `LivingTickEvent` executam antes de `ao_mudar_skill`. Só depois este remove o efeito, zera skill e instala `META_SEGURANDO`. Logo, se o jab causar dano naquele evento, a pausa de 0,05 s para completar aviso de 0,1 s chega tarde; não desfaz dano nem knockback. Se a skill já terminar/zerar no evento, a comparação pode nem detectar o início.

Para jab medido com carga de 0,05 s, o valor da tabela por si só NÃO prova se o dano está no tick inicial ou seguinte: é preciso observar a ordem real de início, registro e primeiro `hurt`. Se o dano ainda não ocorreu, a pausa pode adiar a execução futura, mas depende do agendamento entre timer e tick e não comprova antecipação mínima em relógio real. Retomar via StartTechnique também reinicia contadores, portanto exige verificar duplicação de efeitos.

Correção a planejar: capturar início antes do despacho ofensivo e impedir dano sem preparação válida no caminho autoritativo. Mover apenas o observador antes de LivingTickEvent cobre inícios em baseTick, mas não garante inícios dentro do próprio evento ou dano direto nas procedures anteriores. Teste obrigatório: registrar tempo/ordem de início, aviso visível e cada aplicação de dano para jabs 100/101, incluindo início+impacto no mesmo tick e skill que volta a zero; exigir nenhum dano anterior ao aviso e duração ≥0,1 s no caso do piso. Esta conclusão é estática, sem reprodução runtime nesta revisão.

Claude relata remedição de 84 spawns com dano em andamento; não tratar o processo em execução como resultado validado. A seção de lacunas acima descreve o estado anterior a #558: o filtro de comuns e a exclusão explícita de jabs já estão sendo substituídos; continuam observados o retorno sem medição/alvo jogador e a detecção posterior ao evento.

Avisar todos reduz pressão de jabs; não compensar automaticamente com dano maior. Comparar tempo para vencer, dano recebido e proporção de esquivas com mesmos equipamentos, inimigos e seed. Testar legibilidade de áreas sobrepostas. Escalonamento de ataques pode ajudar multidões, mas altera dificuldade e depende de aprovação de design.

Medir cenário igual com 1, 10, 30 e 50 inimigos, antes/depois: CPU/GPU por frame (mediana/p95), nós, alocações, draw calls, memória, raycasts e tráfego por segundo. O gerente atual recalcula chão e desenho a cada frame: avaliar cache de chão e geometria travada, recursos compartilhados e pool somente se perfil justificar. Preenchimento deve variar por instância. Não ocultar aviso de ataque que ainda pode atingir o jogador para ganhar desempenho. Definir orçamento com hardware/renderizador alvo antes de aceitar; nenhum ganho medido neste planejamento.

## Co-op — transporte real verificado em #560

`ModoHistoria._ligar_coop()` cria `EspelhoDeEntidades`; `ModoHistoriaConvidado.gd` cria o mesmo nó antes de pedir nascimento. As duas cenas têm raiz chamada `ModoHistoria`: o caminho compartilhado é `/root/ModoHistoria/EspelhoDeEntidades`. Reutilizar esse endpoint, não criar RPC no gerente local de avisos que ainda não existe no convidado.

`espelho_de_entidades.gd` envia posição, yaw, tipo, vida e visual por `_receber.rpc`, authority/call_remote/unreliable, em lotes de 8 a cada 0,1 s; força retrato completo a cada 5 s. Remoções usam `_remover.rpc`, reliable. Identidade existente: caminho relativo à raiz do mapa, ou prefixo `~` com caminho relativo à cena para entidades dinâmicas. O cliente interpola e pode criar marcador quando não existe nó local. Comentário inicial sobre ausência de entidades dinâmicas está desatualizado diante desse código.

Jogadores usam MultiplayerSpawner e visibilidade de MultiplayerSynchronizer. `GameFlow._pedir_nascer_na_historia` encaminha nascimento ao host; `nascer_convidado` registra `_prontos_coop`. Esse é o ponto para entregar snapshot de avisos ativos ao peer pronto. `McRede.send` não fornece barramento genérico de efeitos: absorve/conta pacotes, e animação usa RPC específico no corpo do jogador. Não encaminhar avisos como pacote Forge fictício.

### Menor evento visual proposto

Adicionar ao Espelho um RPC novo authority/call_remote/reliable, enviado imediatamente apenas aos convidados prontos, sem aguardar rodada de estado de 0,1 s. Payload para disco estático: `(id_aviso, centro_global, raio, duracao_total, restante_ao_enviar)`. ID monotônico por sessão identifica cada impacto, inclusive jabs repetidos. O centro inclui altura já calculada pelo host. Nenhuma ficha, técnica, nó do atacante ou tabela local é necessária para desenhar: o convidado cria `AvisoVermelho`, chama `disco` e atualiza `preencher`. Isso funciona mesmo se o inimigo ainda for marcador ou estiver fora do streaming.

Esse payload mínimo prova apenas desenho. Começar com progresso `1 - restante/duracao` e contar localmente a partir da chegada atrasa o fim pela latência. Para sincronização efetiva, usar tempos de início/fim do host e estimativa de offset/RTT; não comparar diretamente `Time.get_ticks_msec()` de processos diferentes. Nenhum sincronizador de relógio foi confirmado nesta leitura. Aviso de 0,1 s pode chegar após impacto: reliable não resolve a antecedência. Definir orçamento e política de latência antes de declarar pronto para combate.

Adicionar evento terminal `(id_aviso, motivo)` para impacto/cancelamento; tombstone ignora início atrasado/duplicado. Expiração local é salvaguarda, não substituto de cancelamento. Snapshot ao peer pronto repete os avisos ainda ativos com tempo restante, sem reiniciar duração. Limpar tudo ao sair/trocar cena. IDs devem incluir geração/sessão se sobreviverem à recriação do endpoint.

Para avisos que seguem o atacante antes de travar, replicar transformação/revisão ou mudar explicitamente o contrato para área fixa; um evento inicial estático não reproduz o comportamento atual. Generalização mínima seguinte: discriminador disco/faixa e respectivos parâmetros geométricos, mais revisão e trava. Não enviar RPC confiável a cada frame; medir frequência necessária e garantir estado final de trava confiável. Origem do aviso vem do host, não do yaw interpolado do fantoche.

### Etapa 4 concreta e aceite

1. Conectar emissão do gerente de avisos ao Espelho existente; cliente mantém mapa id → visual, sem IA/dano. Primeira prova: disco fixo e jab repetido, incluindo inimigo sem nó local.
2. Acrescentar evento terminal, snapshot no nascimento pronto, limpeza e deduplicação; testar cancelamento antes/depois de início, entrada tardia e desconexão.
3. Replicar faixa e transformações/trava. Testar host e convidado com alvo em direções diferentes; geometria mundial deve coincidir, independentemente da interpolação do inimigo.
4. Validar tempos em dois processos com RTT/jitter/perda controlados e capturas simultâneas. Reportar atraso entre aviso visível e impacto; não considerar aprovado se o aviso de 0,1 s chegar depois do dano. Cliente nunca autoriza impacto.

Arquivos candidatos de implementação (Claude): `src/historia/espelho_de_entidades.gd`, `src/historia/east_blue/avisos_de_tecnica.gd`, ponto de snapshot em `src/historia/ModoHistoria.gd`; eventual relógio exige definição separada. Nenhum desses arquivos foi editado nesta revisão.

### Estado recebido em #560

Claude relata troca da pausa por retenção de dano em `RangeAttackProcedure`, auditoria de pirata/marinheiro (5 rodadas, zero sem aviso/curtos) e medição de 84 personagens/303 técnicas com dano. O invólucro atual foi conferido: chama `adia_golpe` antes da original. Resultados runtime são do colega, não reproduzidos nesta revisão e não demonstram cobertura global. A análise de pausa em #558 acima é histórica e não descreve mais esse mecanismo atual.

Continuam abertos segundo o colega: Cabaji 1357 atinge ~5,9 m fora do disco, frente sem alvo, convidado e ausência de filtro de dano pela área. Portanto replicar o desenho é uma entrega parcial; não resolve o contrato de dano contido. Revisão de cancelamento/estado capturado dos callbacks adiados permanece fora desta inspeção focada no transporte.

## Etapas e critérios de pronto

1. Escopo A confirmado; fechar unidade de aviso de combos. Inventariar caminhos de dano e transporte; entregar matriz de cobertura com lacunas explícitas.
2. Prototipar comum melee, jab do mod e Cabaji carregado. Pronto: nenhum dano antes da preparação; dentro/fora/borda/altura/obstáculo obedecem descritor; skill iniciada e concluída no mesmo tick não escapa. Manter comparação com técnica original.
3. Cobrir repertório completo por grupos, inclusive projétil, investida, combo e campo persistente. Pronto: cada execução ofensiva tem descritor, nenhuma aplicação sem ID/fase válida; jogador e NPC neutro preservados. Testar morte, stun, alvo perdido, respawn e projétil sobrevivente conforme política definida.
4. Integrar co-op real de dois processos pelo Espelho e pelos passos da seção Co-op acima. Pronto: convidado vê antecipação e preenchimento, impacto único, cancelamento e snapshot corretos sob latência/perda controladas; nenhum dano autorizado pelo cliente.
5. Validar multidão e arte no Modo História real. Capturar host/convidado e câmera normal, áreas em terreno irregular e sobrepostas. Aprovação visual separada de teste automatizado. Comparar perfil e dificuldade nas mesmas condições e registrar orçamento/resultados.
6. Remover bypass instantâneo apenas com cobertura completa e confirmação de escopo. Atualizar `AVISOS_DE_TECNICA.md` e testes que hoje esperam comum sem aviso. Regressão focada inclui IA, dano, missões/chefes próprios e limpeza; distinguir resultados focados de regressão global.

## Riscos e checkpoint

Principais riscos: pausa quebrar contadores do mod; redução de dano efetivo por recorte de área; volumes enormes eliminarem esquiva; ataques diretos escaparem do gancho; projétil associado à skill errada; perseguição mover a área durante carga; sobreposição ilegível; timers antigos retomarem ataque cancelado; atraso de rede tornar aviso inútil.

Mitigação: identidade por execução/fase, cancelamento com geração, descritor compartilhado, instrumentação de dano sem autorização e protótipos representativos antes da expansão. Não editar procedures geradas em massa sem verificar o processo de geração e pontos estáveis de adaptação.

Validação deste documento: leitura estática dos caminhos citados e revisão dos seis itens pedidos. Sem testes runtime, benchmark ou aprovação visual executados. Próximo passo: Claude corrigir/verificar a ordem do primeiro dano, concluir a remedição e fechar inventário/transporte. Tempos e escopo atualizados pelo repasse #558; sem editar código concorrente. Arquivo alterado nesta entrega: apenas este plano.
