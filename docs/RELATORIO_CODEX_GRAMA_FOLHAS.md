# Relatório Codex — grama, vento e folhas com pixels

12/12/2026. Pedidos JJJ #578/#580. Somente leitura e planejamento. Escopo confirmado pelo Claude: folhas dos blocos FOLHAS E ArvoreVoxel, só faces externas, mantendo cores por fruta; cubinhos reais perto, simplificação distante condicionada ao orçamento.

## Parecer e evidência

Recomendo vento com campo espacial fixo e deslocamento contínuo, grama distante em cartões cruzados por seção e detalhe de folhas em cubinhos integrados à geração da malha visual. Para árvores ArvoreVoxel, aproveitar a malha compartilhada por forma; para FOLHAS, gerar detalhe determinístico a partir das faces expostas antes do greedy meshing, em superfície visual separável do corpo e da colisão. MultiMesh de cubinhos é alternativa de protótipo se o custo de reconstrução justificar, não escolha automática de menor custo.

Referência inspecionada: `/home/gabriel-bitti/Downloads/folhas.png`. Ela mostra volumes pequenos, faces com verdes variados e saliências nas quinas/bordas; não é apenas textura ou partículas planas. Aplicada a skill design-padrao-ope para fidelidade e acabamento na câmera real, respeitando a direção blocky explícita.

Código lido: `src/voxel/grama/{vento_da_grama.gd,grama.gdshader,grama_interativa.gd}`, `src/voxel/grade_voxel.gd`, `src/voxel/tipos_de_bloco.gd`, `src/world/ArvoreVoxel.gd`, `TreeAndFruitGenerator.gd` e `docs/GRAMA_INTERATIVA.md`. Claude está implementando em paralelo: a análise do vento parte da versão lida antes dessas mudanças; o ponto de integração da GradeVoxel já passou a receber `grama_longe` durante a revisão. Não atribuir tudo ao commit inicial 0ef545b nem tratar proposta como medição final.

## A — Vento contínuo e ordenado

| Alternativa | Prós | Contras/risco | Recomendação |
|---|---|---|---|
| Onda com direção espacial girando | Simples; vento parece mudar de direção. | Fase depende da distância à origem: derivada contém posição × variação da direção. Pode acelerar/inverter a onda longe da origem. | Remover a rotação do eixo espacial ao longo do tempo. Hipótese do Claude é consistente com a equação, mas não foi reproduzida em vídeo nesta revisão. |
| Campo fixo advectado por offset acumulado | Movimento contínuo, sem fase saltar quando muda direção; aceita variação orgânica. | Ruído excessivo perde ordem; coordenadas/offset muito grandes exigem cuidado de precisão. | Boa escolha se direção precisa variar: amostrar campo fixo em posição menos offset, com offset integrado por velocidade em m/s. Não rotacionar o campo novamente pela direção instantânea. |
| Onda de eixo fixo e fase linear | Mais previsível, simples de calibrar e barata; corresponde ao pedido de movimento ordenado. | Pode parecer sincronizada demais; não representa mudança ampla de direção sem cuidado. | Melhor primeira entrega. Claude informou em #580 que escolheu esta linha. Acrescentar apenas pequena variação local estável; não exigir troca por ruído sem defeito observado. |

**Parâmetros iniciais propostos, não aprovados nem medidos:** comprimento de onda 8–12 m (começar em 10 m), velocidade de propagação 0,8–1,2 m/s (começar em 1 m/s). Para onda senoidal, frequência angular = 2π × velocidade/comprimento: em 10 m e 1 m/s, cerca de 0,63 rad/s. A versão lida usa 0,22 ciclos/m (4,55 m) e 2,4 rad/s, cerca de 1,74 m/s; não confundir rad/s com velocidade linear.

Força base 0,35 mantida como ponto inicial. Multiplicador de rajada 0,6–1,0, período 15–25 s (começar 20 s), com variação suave. No shader lido, deslocamento máximo nominal é força × multiplicador ×0,5 m: cerca de 0,105–0,175 m na ponta, antes de combinar pisada/escala. Comparar isso com tufos de 0,3–0,6 m: se deitar demais, reduzir deslocamento, não acelerar frequência. Direção fixa no primeiro teste; se houver deriva, variação pequena e lenta aplicada à inclinação/velocidade sem rotacionar a base espacial. Uma onda projetada em eixo fixo pode parar se advecção girar 90°: limitar deriva ou usar campo 2D para mudanças grandes.

Não reiniciar fase por seção, câmera ou entrada no streaming. Atualização suave do vento deve ser independente da cadência de busca dos corpos. Redução de precisão por módulo só é contínua quando o campo é periódico com o mesmo período; não aplicar wrap arbitrário a ruído não periódico.

**Aceite:** vídeo de 60 s próximo e distante da origem, câmera parada e em movimento; sem aceleração aparente por posição no mapa, sem salto ao carregar seção, mesma velocidade de propagação próxima/distante. Testar pisada junto ao vento e retomada após pausa. Nenhuma alegação de melhora temporal antes desse comparativo.

## B — Densidade próxima e grama distante

| Escolha | Vantagens | Contras/risco | Como implementar/decidir |
|---|---|---|---|
| Aumentar densidade próxima | Atende ao pedido e preenche clareiras visuais. | Mais instâncias, vértices, buffer e cobertura de tela; só aumentar número pode não resolver cor/altura. | O plantio lido admite no máximo um tufo por octante: DENSIDADE 0,8→1,0 dá +25%, cerca de 4,13→5,17 tufos/m². Para mais que isso, criar candidatos extras determinísticos; valor >1 sozinho não gera segundo tufo. Começar por 1,0 e comparar. |
| Cartões cruzados distantes | Malha compartilhada muito pequena; mantém silhueta vertical em vários ângulos. | Alpha recortado ainda custa fragmentos e pode cintilar; dois planos cruzados não são um único quad. | Um conjunto de dois cartões por quatro octantes de topo elegíveis ≈1,29 conjuntos/m², 4 triângulos/conjunto. Não plantar onde há água/cobertura; usar hash e coordenadas da superfície. |
| Faixa 24–100 m com próximo até 38 m | Sobreposição permite passagem gradual e mantém relevo vivo. | Dupla densidade entre 24–38 m, horizonte cortado pelo pai/seções, aumento forte de área coberta. | Entrada distante gradual 24–34 m e retirada próxima 28–38 m como ponto inicial; calibrar cobertura de tela, não somar duas camadas completas. Saída distante 85–100 m. Verificar visibilidade do nó pai e streaming antes de atribuir falha ao shader. |
| Fade por escala | Evita dependência de transparência misturada para transição; simples. | Tufos parecem afundar e faixa pode ficar rala; geometria escalada a zero não elimina buffer nem necessariamente seu processamento. | Enraizar a base e usar hash estável complementar para distribuição. Vídeo andando/voando e câmera rasante; evitar faixa vazia ou faixa mais escura no encontro. |

**Memória e alcance:** com o layout atual de 16 floats/instância, são 64 bytes por conjunto, mesmo que a malha tenha apenas dois planos. Um por quatro octantes usa cerca de 83 bytes/m² de transform/custom data; numa área plana completa de raio 100 m isso dá aproximadamente 2,6 MB de buffer para ~40,6 mil conjuntos (antes de cópias, alocação, seções e recorte do anel próximo). São estimativas matemáticas, não VRAM medida. Próximo + distante simultâneos podem aumentar memória total; “2D usa menos memória” só é verdadeiro comparando população/layout/malhas equivalentes. A documentação relata 325 mil tufos carregados, mas esse valor histórico não foi recontado aqui.

`GradeVoxel` oculta a malha pai fora do anel; grama filha acompanha esse estado. Alcance de shader 100 m não cria dados nem torna visível pai oculto. Raio padrão lido de 8 seções, 16 blocos de 0,88 m, sugere extensão nominal suficiente em terreno carregado, mas mapa/streaming podem sobrescrever e têm transições. Checar ilha real, limites de seção e relevo distante; não aumentar todo o raio de terreno apenas para renderizar cartões. Se necessário, gerenciar buffers de vegetação distante desacoplados da visibilidade próxima e com descarte explícito.

**Cor:** material atual deriva da média da textura do chão. Usar a mesma referência para os dois LODs, ajustada sob a iluminação real, com menos contraste nas pontas distantes; não introduzir mancha verde saturada. Cor média não substitui comparação em sol/sombra e encosta. Manter orientação de iluminação coerente para cartões não parecerem placas escuras. Recorte procedural deve ter silhueta legível, sem fios menores que um pixel distante; avaliar cintilação em movimento. Não chamar alpha scissor de custo zero.

**Aceite:** densidade maior observável na mesma câmera; nenhum degrau visível a 24/38/100 m, sem duplicação escura, sem grama na água ou em ar após cavar. Comparar mesmos trajetos, iluminação, resolução e hardware: CPU/GPU mediana/p95, draw calls, buffers residentes, rebuild por seção e overdraw. Aumentar densidade e distância separadamente para atribuir custo.

## C — Folhas personalizadas

### Caminhos reais e escopo

- **FOLHAS:** tipo 14 registrado como cubo. GradeVoxel gera faces expostas por material em malha de seções, com halo de vizinhos e greedy meshing. Usar máscara de ocupação real para detectar ar: “não coberto por opaco” não é sempre “ar”, sobretudo perto de água/translúcidos. Não decorar contato folha/folha, folha/tronco ou folha/bloco. Não foi comprovado nesta leitura que toda árvore do Modo História seja feita de FOLHAS.
- **ArvoreVoxel:** gerador em `src/world/ArvoreVoxel.gd`, seis formas, células discretas e faces internas removidas. `TreeAndFruitGenerator.create_tree_3d` usa malha procedural e materiais por superfícies nomeadas; preserva cor específica de fruta. O `.glb` antigo não é carregado por esse fluxo, conforme código/comentário. O mesmo gerador oferece caminho de modelos para História; inventariar catálogo/instâncias antes de prometer cobertura de todos os assets exportados. Alterar gerador não altera automaticamente um GLB já exportado.
- **GLBs existentes:** se houver árvores importadas fora desses caminhos, identificar copa e origem exportável; não aplicar saliências cegamente a triângulos quaisquer nem duplicar decoração. Regenerar assets derivados do gerador quando aplicável, preservando escala, superfícies e colisão.

### Escolha de representação

| Opção | Pró | Contra/risco | Recomendação |
|---|---|---|---|
| Cubinhos com faces integradas ao mesher | Volume correto em todos os ângulos, sem nó por detalhe; pode omitir face de contato e compartilhar material. | Mais vértices e custo de rebuild; detalhe pode impedir culling independente se fundido ao corpo. | Preferida para qualidade próxima. Gerar dados na etapa de malha, mas manter detalhe separado da colisão e, se necessário, em superfície/malha visual por seção para LOD. Não fragmentar o greedy da folha-base. |
| MultiMesh de cubinhos por seção/árvore | Malha pequena compartilhada; simples reduzir instâncias/visibilidade por distância. | Buffers por cubo, faces ocultas desenhadas e lote com culling grosso; não garante custo menor. | Alternativa válida para protótipo/perfil. Um lote por seção, não por folha; três tons via dados por instância se pipeline já comportar. Para árvore com malha compartilhada, comparar com detalhe baked compartilhado antes de multiplicar instâncias. |
| Quads como detalhe próximo | Poucos triângulos. | Some de perfil, não tem espessura/quina nem iluminação volumétrica da referência. | Rejeitar como substituto próximo. Só usar no LOD distante se comparação mostrar benefício sobre simplesmente preservar textura/silhueta da copa. |

### Receita inicial concreta

1. Face de folha com vizinho **ar** é candidata. Gerar antes de juntar retângulos para que greedy não altere distribuição. Usar halo real nas fronteiras da seção; ao editar fronteira, invalidar também vizinho. Na ArvoreVoxel, mesma consulta no mapa de células. Pequenas cavidades abertas podem ganhar detalhe; se “externa” excluir cavidade fechada, exigir conectividade com ar exterior em etapa específica, não alegar que um teste de vizinho resolve isso.
2. Escala relativa ao bloco-base da árvore: cubinho nominal **1/8 do lado**, variação limitada 1/10–1/8; nunca confundir bloco 0,88 m com octante 0,44 m. Para bloco de mundo, 1/8 =0,11 m; para voxel de arena 0,4 m, =0,05 m. No modelo exportado, respeitar transformação/escala real. Saliência externa nominal de 1/16–1/8 do bloco, parcialmente embutida para contato firme.
3. Começar com média de **4–8 saliências por face externa de bloco completo**, perto de 6. É ponto de protótipo: não meta universal. Privilegiar bordas/quinas, mantendo parte no miolo; deixar intervalos e assimetria. Gerar por posições em grade 8×8 com jitter discreto, sem cubos flutuantes. Pendente inferior pode descer até 1/8; não criar camada adicional de blocos grandes.
4. Usar hash de coordenada estável + direção da face + índice do candidato + seed da árvore. Não usar ordem de iteração, frame ou posição da câmera. Deduplicar quinas compartilhadas com dono canônico da posição; evitar cubos duplicados entre duas faces ou seções. Para ArvoreVoxel compartilhada, seed por forma/variante mantém reuso; variação por árvore exige custo explícito de buffers/malhas.
5. Três tons relativos à copa original: base dominante (~60%), claro (~25%, luminância +10–15%) e escuro (~15%, −10–15%) como distribuição inicial. Preservar matiz/cor por fruta; não pintar toda copa de verde universal. A referência também mostra três variantes globais (clara/média/escura): se desejadas como presets, derivar delas a mesma paleta local, sem apagar identidade por fruta. Não criar material separado por cubinho.
6. Omitir face embutida e faces completamente ocultas dos pixels. Manter detalhe fora do array de colisão `s.col` e das regras de mineração/ocupação; o jogador interage com o bloco-base. Na árvore, não alterar collider/catalogação por causa do relevo cosmético. Testar seleção na borda para que o detalhe não pareça um bloco coletável.
7. Primeira prova perto: detalhe completo até aproximadamente 20–30 m; reduzir suavemente entre 25–45 m e deixar copa-base/textura depois, sujeito a tamanho em tela. Não criar LOD por distância que corte cubinhos grandes ainda legíveis. Quads distantes só entram se a silhueta perder volume relevante; detalhes subpixel devem desaparecer sem cintilar.

### Orçamento estimável e tolerância de qualidade

Se `F` é número de faces externas de bloco completo e `p` pixels por face, `N≈F×p`. Cubo completo custa 12 triângulos; saliência com face embutida removida custa até 10. Exemplo hipotético F=120 e p=6: ~720 saliências, até 7.200 triângulos adicionais por árvore (ou 8.640 em cubos completos de MultiMesh), antes de deduplicação/oclusão. Não é contagem de árvore real. Medir F/N reais por forma e tamanho; preservar orçamento por área externa quando mesher usa octantes. Malhas repetidas compartilham geometria em memória, mas cada árvore visível ainda custa desenho.

Qualidade mínima: nenhum detalhe entre folhas internas, nenhuma emenda em seção, nenhuma saliência desconectada, três tons legíveis sem ruído excessivo, volume visível em câmera lateral, copa-base ainda reconhecível. Silhueta deve ficar irregular em escala de pixel, sem parecer espinhosa. Textura não substitui cubinhos de contorno próximos. Comparar frente, perfil e câmera de jogo com a referência, não apenas render macro.

Contorno: grama já usa assinatura de roughness 0,37 para excluir lâminas do pós-processo. Não copiar essa exceção para folhas sem avaliação: pode apagar contorno importante da copa. Se pixels produzirem mancha preta, preservar contorno principal e ajustar apenas leitura dos pequenos detalhes mediante captura. Não prometer economia ou acabamento antes dessa prova.

## Etapas para fechar a implementação

1. Claude mantém autoria de A/B e código de árvores; este relatório não altera arquivos de implementação. Confirmado #580: incluir FOLHAS e ArvoreVoxel, sem mudar cor por fruta.
2. Protótipo de folhas com cubinhos visuais no gerador: uma árvore simples, uma densa, uma fruta de cor distinta e dois blocos cruzando fronteira de seção. Medir faces/pixels/triângulos e tempo de geração; validar determinismo e reconstrução ao cavar/colocar.
3. Integrar no caminho real da História e inventariar árvores GLB/exportadas ainda não alcançadas. Não entregar só a árvore da arena. Capturar os três tons, perto/longe e sol/sombra.
4. Comparativo A/B no mesmo percurso: vento corrigido; depois aumento de densidade; depois cartões; depois folhas. Registrar hardware, renderizador, resolução, frame p95, draw calls, VRAM e reconstrução/streaming. Números anteriores por GL em software não aprovam GPU do dono.
5. Dono avalia vento contínuo, preenchimento próximo/distante e fidelidade da copa. Se orçamento falhar, otimizar mecanismo medido (overdraw, instâncias, geometria ou rebuild) preservando silhueta — não reduzir tudo indiscriminadamente.

Validação desta entrega: imagem de referência inspecionada e leitura estática dos caminhos citados. Não executei jogo, benchmarks nem testes; valores propostos são pontos de partida e fórmulas explícitas. Arquivo criado: somente este relatório.
