# Identidade das frutas Mine Piece — plano Codex

12/12/2026 · JJJ #582. Planejamento de mecânicas e arte; implementação pertence ao Claude. Direção visual proposta, não aprovação artística. Não usar Skills Builder. Preservar comportamento e teclas confirmados antes de trocar apresentação.

## Inventário: corrigir antes dos lotes

A lista recebida contém 22 candidatas, mas não comprova 22 frutas intocadas. `AkumaRegras.FRUTAS` já inclui Mero, Inu Wolf e Okuchi; `frutas_do_mod/controlador.gd` instancia AkumaNativa por `AkumaRegras.contem`. Existem folhas em `art_src/references/akuma_remake_codex/` para elas. Revisar integração/qualidade dessas três separadamente, sem sobrescrever arte ou declarar que estão cruas. Registro nativo não prova mecânica completa, mas contradiz ausência de trabalho.

`tori_tori_phoenix` não está no JSON de técnicas consultado. Resolver ID/alias e repertório com o diagnóstico; não inventar quatro técnicas. JSON também não é descrição suficiente do comportamento: nomes/custos/teclas precisam ser comparados às procedures e runtime. “Sem testes” para Horo/Kiro/Soru/Supa/Uta foi informado pelo Claude e ainda exige inventário dos testes reais.

Várias candidatas têm B/N/K/L além de Z/X/C/V; Aro só Z/X, Imu só Z, Kiro Z/X, Pachy Z/X/C e Pteranodon Z/X. Não preencher teclas inexistentes com golpes novos nem remover extras silenciosamente. Não há lote de logias a presumir nessa lista.

## Ordem e tamanho dos lotes

| Lote | Frutas | Vantagem | Contra/risco | Entrega verificável |
|---|---|---|---|---|
| 0 — auditoria, 3 + Phoenix | Mero, Wolf, Okuchi; resolver Phoenix | Evita duplicação e estabelece referência de acabamento existente. | Fonte antiga pode divergir do runtime. | Matriz ID → controlador → técnicas → testes → imagens → aprovação; destino de cada tecla confirmado. |
| 1 — 3 | Aro, Kiro, Supa | Escopo relativamente delimitado; testa projétil, massa/movimento e corte. | Peso não é apenas dano; Supa exige animação corporal. | Mecânica específica e limpeza/rede, sem padronizar todos em dash/projétil/campo. |
| 2 — 3 | Leopard, Sabertiger, Batto | Reuso de infraestrutura Rokushiki com formas distintas. | Motor genérico pode apagar personalidade e timing. | Base comum de alvo/colisão/movimento, parâmetros e animações específicos por técnica. |
| 3 — 3 | Pachycephalosaurus, Pteranodon, Brachiosaurus | Agrupa rig, investida e voo sem lançar todas as Zoans juntas. | Transformação/câmera/colisão são riscos maiores que VFX. | Forma/câmera/colisor/rede reversíveis e controles completos. |
| 4 — 3 | Horo, Bisu, Kage | Reuso de ciclo de vida de invocação. | IA, aliados, limites de invocação e sombra não são a mesma mecânica. | Invocações com dono, teto, duração, morte/respawn/cena e autoridade host. |
| 5 — 3 | Uta, Soru, Zushi | Sons e campos complexos recebem atenção dedicada. | Alta sobreposição de efeitos, controle e custo. | Mecânicas e áudio por técnica; testes de múltiplas frutas simultâneas. |
| 6 — 3 | Daibutsu, Seiryu, Phoenix | Formas míticas com maior exigência de escala e identidade. | Grande área na tela e risco de forma/voo incompletos. | Phoenix só entra após resolver repertório; qualidade visual e performance medidas. |
| 7 — 1 | Imu | Evita inventar kit com base num único nome. | Pouca informação mecânica. | Devil’s Arrow fiel ao diagnóstico; expansão somente autorizada. |

Total: 19 candidatas para trabalho novo condicionado à auditoria + 3 já registradas nativamente para revisão. Lotes são ordem recomendada, não dependência que impeça corrigir uma falha isolada. Limitar trabalho ativo a três frutas e fechar uma vertical completa (mecânica, arte, rede, captura) antes de espalhar mudanças às demais.

## Identidade por fruta

Paletas são propostas locais, não afirmações canônicas. Cor não basta: silhueta, material, timing e som distinguem ataques, inclusive em imagem sem cor. Não adicionar luz dinâmica. Emissão deve conservar detalhe sem virar mancha branca.

| Fruta | Paleta | Três motivos assinatura e som | Distinção / limite |
|---|---|---|---|
| Aro Aro | coral #E85A55, marfim #F3E6CF, carvão | 1) setas sólidas com recorte negativo; 2) trilho de chevrons espaçados; 3) impacto angular duplo. Som: estalo seco + assobio curto. | Sem feixe contínuo amarelo da Pika; não supor arco físico. |
| Batto Batto | vinho #692B43, grafite #25212B, rosa seco #CF8297 | 1) membrana de asa em leque; 2) tiros pontuais com borda recortada; 3) pós-imagens de orelhas/asas. Som: couro batendo + pulso agudo discreto. | Forma deve refletir transformação real; não recolorir Wolf. |
| Bisu Bisu | biscoito #C58B43, creme #F1D5A4, açúcar #A74C36 | 1) placas perfuradas/serrilhadas; 2) migalhas prismáticas; 3) soldado em camadas de bolacha. Som: crocância e placas secas. | Sólido e comestível, sem fumaça arenosa da Suna. |
| Daibutsu | ouro fosco #B8953F, porcelana #EEE3C6, bronze #665235 | 1) mãos largas monumentais; 2) onda concêntrica de pressão espessa; 3) pétalas geométricas de lótus. Som: sino grave amortecido. | Massa e baixa emissão distinguem da velocidade/luz Pika. |
| Horo Horo | pérola #E9ECE8, lilás acinzentado #9D92AD, ameixa #49364E | 1) fantasmas de cauda afunilada; 2) pequenos rostos como leitura central; 3) explosão de casca vazia. Som: sopro oco e risada breve original. | Não usar vortex roxo Yami; Kumacy mantém silhueta própria. |
| Imu | preto-tinta #17181D, vermelho lacre #962D38, osso #DCCFBD | 1) seta-tentáculo rígida/segmentada; 2) ponta de lança vazada; 3) impacto de lacre fraturado. Som: chicote abafado e batida seca. | Apenas Z confirmado; motivos não autorizam poderes adicionais. |
| Okuchi | preservar gelo ciano e acento laranja existentes | 1) moldura ritual de oito pontas; 2) presas/garras cristalinas; 3) rastro de sopro com ritmo cerimonial. Som: cristal e respiração grave. | Revisar folhas existentes; distinguir de Hie por forma animal/ritual, não mais azul. |
| Inu Wolf | preservar azul lunar/pelagem existente | 1) cortes em conjuntos de garras; 2) crescente curto nas trajetórias; 3) silhuetas de matilha. Som: patada, rosnado e rasgo de ar. | Não presumir invocação se técnica correspondente não a autorizar; revisar nativo. |
| Kage Kage | carvão #242332, azul petróleo #304652, cinza #77818A | 1) recortes planos de morcego; 2) sombra colada ao chão; 3) duplicata de silhueta sem rosto. Som: tecido pesado/respiração abafada. | Sombra plana e fosca, sem volume gravitacional roxo Yami. |
| Kiro Kiro | ardósia #626E78, branco #E8E9DF, ocre #B8A058 | 1) compressão vertical de linhas; 2) marcas de massa em placas; 3) poeira baixa em degraus no pouso. Som: subida leve → golpe grave. | Peso corporal, sem meteoros ou campo orbital Zushi. |
| Mero Mero | preservar rosa-choque/pálido existente | 1) coração facetado; 2) brilho de perfume em pétalas; 3) petrificação em placas peroladas. Som: cristal delicado e impacto pétreo. | Auditar teclas atuais versus JSON; não substituir folhas/nomes anteriores automaticamente. |
| Leopard | ouro-pelo #B58B45, preto #29231C, marfim #E4D5B0 | 1) perfuração concentrada; 2) arco de chute estreito; 3) rosetas/pós-imagem felina curta. Som: golpe seco e ar comprimido. | Distinguir Rokushiki pelo ritmo e postura, não só cor. |
| Sabertiger | âmbar escuro #A66C33, osso #E7D9BB, terra #493B2D | 1) duas presas longas; 2) cortes paralelos; 3) impacto pesado em cunha. Som: raspagem e mordida grave. | Mais massa e pares de presas que Leopard. |
| Brachiosaurus | oliva #6D7650, aço #7C8B8C, cobre #A76B48 | 1) arcos longos de pescoço; 2) módulos de lançamento retangulares; 3) impacto com massa alongada. Som: mecanismo curto + peso no chão. | Não confundir oliva com crescimento vegetal Mori. |
| Pachycephalosaurus | ameixa #744C68, osso #D7C8B3, coral #C57B6D | 1) testa em cúpula; 2) cunha curta frontal; 3) fissura radial de choque. Som: tambor de impacto. | Ataque concentrado de cabeça, sem aura genérica de força Riki. |
| Pteranodon | terracota #A85D45, grafite #30363B, areia clara #D7C4A2 | 1) asas angulares longas; 2) ponta de bico como flecha; 3) esteira de penas/segmentos em V. Som: rasante e membrana. | Só Z/X no JSON; voo precisa de controle real, não apenas VFX. |
| Soru Soru | creme #F3DCA6, coral #DF7861, azul noite #384C73 | 1) almas em fitas com faces; 2) fogo/raio com personagem visível; 3) golpe combinado com moldura dupla. Som: vozes curtas originais e contraste trovão/chama. | Não substituir fogo/raio por outra mecânica; rosto/forma e coreografia diferenciam Mera/Goro. |
| Supa Supa | aço #A9B7BC, carvão #30363C, branco #EEF0E4 | 1) lâminas corporais planas; 2) cortes retos de seção fina; 3) faíscas triangulares de metal. Som: aço rápido e raspagem. | Evitar tempestade elétrica; Sparkling Daisy continua técnica real a verificar. |
| Seiryu | azul cerâmica #3C6C89, jade #5D8D82, ouro velho #BDA267 | 1) espiral de corpo dragão; 2) escamas/vento em segmentos; 3) sopro tubular com mandíbula reconhecível. Som: respiração profunda e trovão distante. | Distinguir Hie/Mera/Goro pelo dragão e trajetória, sem apagar elementos originais. |
| Uta Uta | magenta #C6588B, marfim #F3E8D5, turquesa #58A9A4 | 1) notas cúbicas espaçadas; 2) pauta em arcos; 3) barreira/warrior com estrutura de instrumento. Som: motivo musical curto original. | Música não vira apenas projétil colorido; preservar barrier/warrior e não copiar gravação protegida. |
| Zushi Zushi | índigo #41496B, pedra #887E76, cobre #BB8161 | 1) planos inclinados de pressão; 2) fragmentos em órbitas discretas; 3) meteoros de crosta pesada. Som: subgrave curto e pedra. | Sem buraco negro roxo Yami; material mineral e direção de força visíveis. |
| Phoenix | azul profundo #326D92, menta #8FD5BC, ouro pálido #E8C884 | 1) penas em fitas segmentadas; 2) asa com borda luminosa; 3) brasa em forma de pluma. Som: bater de asas e cintilação suave. | Repertório/ID pendentes; não inventar cura, regeneração ou teclas antes da verificação. |

## Folhas de referência e entrega

Destino proposto: `art_src/references/identidade_frutas_20261212/<id>/folha_<id>_v01.png`, acompanhado de manifesto com ID, técnicas e status. Uma folha por fruta: ícone conceitual (não substitui inventário aprovado), silhueta principal, painéis por tecla existente, fases de preparação/contato/recuperação e forma Zoan quando comprovada. Mostrar forma frente/perfil em miniatura, com boneco para escala. Quatro painéis Z/X/C/V não são obrigatórios quando o repertório tem menos ou mais teclas. Para Zushi e Wolf, usar folha grande legível ou complemento autorizado, sem comprimir nomes/efeitos até perder leitura.

Primeiro lote recomendado de geração: Aro/Kiro/Supa, depois fechar diagnóstico das Zoans do lote 2. Mero/Wolf/Okuchi: reutilizar e revisar folhas existentes antes de gerar versões novas. Phoenix: aguardar alias e teclas. As outras folhas seguem lotes da tabela, mantendo paleta e linguagem entre imagens e testes. Nada de alterar mecânica para obedecer detalhe incidental produzido pela imagem.

**Estado nesta entrega:** relatório e direção completos; escopo de geração imediata consultado ao Claude em #583 (22 agora ou primeiro lote após diagnóstico). Não foram geradas imagens nesta etapa. O título do pedido menciona imagens, mas o item 3 solicita definir quais gerar; fechar esse alcance evita substituir arte existente e desenhar técnicas ainda não confirmadas. Geração usará ferramenta imagegen e skill correspondente, preservando arquivos anteriores, e terá inspeção visual antes do handoff. Não chamar imagem conceitual de asset integrado.

## Arquitetura e riscos

| Escolha | Prós/vantagens | Contras/risco | Como implementar |
|---|---|---|---|
| Motor compartilhado Rokushiki | Reaproveita acerto, autoridade, custo e deslocamento. | Uniformização indevida de força, alcance, trajetória e pose. | Compor primitivas comuns, mantendo dados e execução por técnica; não mapear todas as frutas automaticamente ao mesmo Z/X/C/V. |
| Remake nativo gradual | Testável no caminho real de save/equipamento/rede; elimina dependência visual crua. | Duplicação de dano se sessão do mod continuar ativa. | Escolha exclusiva de controlador por fruta; regressão de equipar/trocar/morrer/cena; validar extras B/N/K/L. |
| Emissão sem luzes adicionais | Identidade por cor/material sem custo de luz/sombra. | Bloom pode esconder silhueta e adversário. | Emissão limitada por comparação em jogo; malhas com recorte claro e iluminação existente. Zero novas luzes dinâmicas de VFX. |
| Invocações/transformações | Mecânica reconhecível, não mero recolor. | Muitos nós, animação, colisão e sincronização; rig/câmera podem quebrar. | Ciclo de vida/dono/teto por habilidade, limpeza determinística, host autoritativo. Não usar limite de partículas para remover entidades de gameplay. |

Orçamento inicial de ensaio, NÃO resultado medido: 24–48 partículas cosméticas por golpe comum, até 96 por ultimate, teto de 256 partículas cosméticas simultâneas por observador para o conjunto dessas frutas. Reservar prioridade a aviso/contato; reduzir enfeites por distância e carga. Número de partículas sozinho não mede custo: quads grandes transparentes, CPU, sombras e duração importam mais em certos efeitos. Perfilar combos de quatro jogadores e multidão, ajustar orçamento ao hardware alvo. Sem novas luzes dinâmicas, sem nó por fagulha quando houver recurso compartilhável. Não retirar informação de dano para cumprir teto.

## Critério de pronto por fruta

Diagnóstico confirma todas as técnicas/teclas e comportamento; testes cobrem dano e efeito específico (peso, petrificação, transformação, invocação, deslocamento etc.), custo/recarga, alvo fora de alcance e obstáculos. Runtime no Modo História com fruta equipada; morte/respawn/troca de cena e save; duas instâncias co-op para autoridade e apresentação remota. Capturas/vídeo de cada tecla em câmera real, silhueta distinta das frutas já feitas, perfil comparável antes/depois. Headless prova contrato focado, não qualidade visual. Só então avaliação do dono e fechamento do lote.

Limites desta entrega: leitura de JSON, controlador, regras nativas, checkpoint e arquivos de referência existentes; sem varredura runtime, benchmark ou aprovação visual. Diagnóstico mecânico está com Claude. Não alterei código nem assets.


## Decisões do dono repassadas em #586 — prevalecem sobre propostas anteriores

Zoans primeiro. Escopo de identidade: VFX, ícone e cor/som, SEM novos modelos 3D de transformação. Kits nativos usam quatro teclas Z/X/C/V; B/N/K/L não entram por decisão explícita, mantendo fluxo cru das demais. Isso substitui as recomendações anteriores de preservar extras e produzir formas Zoan nas folhas.

Lote 1 informado como implementado pelo Claude: Leopard, Sabertiger e Seiryu, teste 270/0 relatado; não reproduzido pelo Codex. Lote 2 de imagens autorizado agora: Brachiosaurus, Pachycephalosaurus, Pteranodon e Daibutsu. Destino real: `art_src/codex_frutas/<id>/`. Lote seguinte: Aro/Kiro/Supa.

Phoenix: ID confirmado em `src/player/phoenix_controller.gd`, integração confirmada em `Player.gd`; documento `docs/frutas/tori_tori_phoenix.md` descreve kit próprio Z transformação, X chama, C investida, V explosão/cura, F voo. Portanto ausência no JSON não indica falta de implementação. Preservar sistema existente e revisar identidade conforme escopo atual, sem retirar voo/forma já existentes por inferência.

Folhas geradas são propostas de silhueta/material; dimensões e dramatização não são especificações de alcance/dano. Ícones nas folhas são conceitos, não PNGs recortados prontos para inventário. No Brachio, placas/mecanismos são linguagem de VFX, não autorização para fabricar modelo corporal. Daibutsu usa impressão abstrata de palma, não forma 3D do personagem.

### Entrega de imagens do lote 2 concluída

Quatro folhas PNG em `art_src/codex_frutas/{ryu_ryu_brachiosaurus,ryu_ryu_pachycephalosaurus,ryu_ryu_pteranodon,hito_hito_daibutsu}/folha_<id>_v01.png`. Manifesto e observações em `art_src/codex_frutas/manifesto_lote2.json` e `LEIA_ME_LOTE2.md`. Geração e inspeção visual concluídas; integridade PNG verificada. Sem modelos de transformação. Teclas faltantes de Pachy/Pteranodon foram lidas nas regras nativas que Claude atualizou durante o trabalho. Paletas do relatório divergem das cores recém-implementadas: diferença explicitada no LEIA-ME. A folha Brachio Z sugere impacto descendente; não altera investida do kit. Referências não substituem teste/validação visual no jogo.

## Encaminhamento #590 — lote 3a e mecânicas únicas

Claude confirmou recebimento das folhas e adoção das paletas dos três Ryu. Daibutsu/Phoenix ficam como revisão de identidade, sem migração agora. Sete folhas 3a entregues em `art_src/codex_frutas/<id>/folha_<id>_v01.png`: Aro, Kiro, Supa, Batto, Horo, Imu e Soru. Manifesto e ressalvas em `manifesto_lote3a.json` / `LEIA_ME_LOTE3A.md`. PNGs verificados; aprovação e integração pendentes.

### Recomendação para Bisu/Kage/Uta/Zushi e demais mecânicas próprias

**Preservar a mecânica funcional e trocar apresentação é a recomendação principal.** Corrigir falha real não significa substituir invocação, peso, sombra ou gravidade por quatro variantes de dano. Contrato de quatro teclas limita entradas, não exige quatro tipos idênticos de ação. A referência de imagem não define comportamento de gameplay.

| Fruta | Manter/diagnosticar | Vantagem da pele visual | Contra/risco | Implementação recomendada |
|---|---|---|---|---|
| Bisu | Soldado, ataque do soldado e relação com dono conforme procedimento real | Identidade por placas/migalhas sem perder função tática | IA, limites e multiplayer podem continuar defeituosos sob arte nova | Instrumentar spawn/dono/alvo/duração; trocar malha/material/VFX; corrigir IA separadamente; testar limpeza e limite de aliados |
| Kage | Sombra/duplicata e efeitos de cada tecla | Silhueta plana mantém reconhecimento | Arte pode ocultar duplicação de dano ou tornar sombra invisível no terreno | Preservar entidade/estado e replicação; camada visual própria, contraste por cenário; teste com dono distante/morto |
| Uta | Barreira, guerreiro e notas conforme kit real | Música e estrutura visual próprias sem apagar defesa/invocação | Barreira só desenhada sem bloquear, guerreiro sem autoridade | Testar proteção e seleção de alvos antes do VFX; separar evento de dano de áudio; motivo sonoro original |
| Zushi | Direção de força, meteoros e manipulação de detritos conforme técnica | Identidade mineral distinta da Yami | Força aplicada duas vezes, terreno/objetos pesados e rede | Host autoritativo, volume/linha de visão coerentes, limites medidos de detritos cosméticos separados de colisores; preservar objetivo mecânico |

Kiro (peso), Horo (fantasmas/Kumacy) e Soru (almas/efeitos elementais) também entram nessa cautela. Não tratá-las como sem mecânica única apenas por terem poucas teclas. Batto é Zoan, embora incluída no lote 3a operacional. Se o port original não funcionar, implementar equivalente nativo mediante matriz de comportamento observado/esperado; não manter bug por fidelidade nem apagar função para caber no motor genérico.

Comparar pele visual sobre motor existente versus port nativo: a primeira minimiza regressão mecânica, mas herda limitações técnicas; o segundo facilita testes e manutenção, mas exige reconstrução de estados/cancelamento/rede. Migrar apenas quando a necessidade técnica estiver demonstrada e com testes de equivalência por técnica. Aprovação visual não aprova automaticamente mudança mecânica.

Nenhum código alterado pelo Codex; as sete folhas são propostas, não assets já integrados.
