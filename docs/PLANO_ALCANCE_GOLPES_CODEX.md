<!-- Escrito pelo Codex em 13/12/2026 (consulta headless). -->
# Plano de complemento dos 10 golpes curtos

**Proposta: garantir alcance efetivo mínimo de 3,4 m, ampliar as janelas de contato e tornar visível o volume que cada golpe pode atingir.** Preservar teclas, identidade, dano, custo e recarga como padrão. **Yami permanece intocada.**

Este documento é planejamento, baseado em leitura dos quatro arquivos de frutas e de `golpe_base.gd`. Não houve edição, execução do jogo ou validação visual. Os números novos abaixo são propostas para implementação e teste.

## 1. Contrato comum de alcance e funcionamento

### Medição

- Distâncias em metros; tempos em segundos.
- **Alcance efetivo:** distância horizontal inicial entre o usuário e o centro do inimigo, em terreno livre e com alturas compatíveis.
- O piso de **3,4 m** precisa funcionar com o alvo parado, inclusive na carga mínima.
- Aproximação garante capacidade de alcançar essa distância, não acerto inevitável: parede, esquiva e interrupção continuam válidas.
- Ângulos são de **abertura total**, conforme o contrato de [`no_cone()`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/golpe_base.gd:165).

**Atenção à implementação:** [`alvos_na_linha()`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/golpe_base.gd:193) consulta uma cápsula. Seu raio também prolonga as extremidades. Portanto, os volumes abaixo especificam limites finais para **centros de alvos**; não adicionar novamente `0,35` nem usar o comprimento nominal como alcance final.

Para os corredores indicados, usar consulta ampla seguida de limites longitudinais, laterais e verticais explícitos. O desenho deve compartilhar esses mesmos parâmetros.

### Regras de contato

1. Consultar durante toda a janela ativa, não apenas em um instante.
2. Golpes simples acertam **um alvo uma vez por uso**. Manchas permite um acerto por perfuração.
3. Após acertar, encerrar a capacidade ofensiva daquele golpe e mostrar o contato. O restante da animação é recuperação.
4. Nas investidas, consultar o volume varrido entre a posição anterior e a atual para não atravessar inimigos entre quadros.
5. Revalidar alvo vivo, hostilidade, distância, altura e cobertura no instante do acerto.
6. Não conceder invulnerabilidade, teleporte ou prisão antecipada como assistência.
7. Nas aproximações, parar com separação mínima de **0,10 m entre colisores**, mesmo que isso anteceda a distância nominal de parada.

### Assistência de mira

- Buscar apenas alvos hostis visíveis, priorizando proximidade angular à mira; desempatar por distância e identificador estável.
- Correção limitada ao preparo. Depois do comprometimento, o alvo pode escapar.
- Sem alvo, golpes livres seguem a mira; mordida e agarrão recusam antes de cobrar.
- Não selecionar através de paredes.
- Para as aproximações, validar também passagem do **corpo**, não só um raio entre os personagens.
- Impedir avanço assistido sobre uma borda sem apoio. O deslocamento termina na borda segura; não ganha voo.

### Correspondência visual

O efeito principal mostra o volume ativo; detalhes de impacto só aparecem após contato confirmado.

- Contorno/transparência leve delimita a área completa; traços internos dão identidade.
- Durante a recuperação, retirar o contorno ativo. Eventual resíduo dura no máximo **0,08 s**, com luminosidade reduzida.
- Nas aproximações, distinguir **trajeto sem dano** de **volume de contato**. Não desenhar um corredor ofensivo onde apenas haverá deslocamento.
- Tremor `L/M/F` somente no contato, uma vez por evento, respeitando a configuração de acessibilidade.

Os motivos visuais seguem os nomes e a identidade já presente no código. Os cortes e envelopes de pressão são adaptações de legibilidade propostas, não uma afirmação de reprodução literal de uma cena do anime.

## 2. Leopard Z — Pistola de Garra

Referência: [`PistolaDeGarra`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/frutas/neko_neko_leopard.gd:19).

**Identidade:** perfuração felina acompanhada de três cortes de garra no ar.

### Área e movimento

- Substituir o passinho por alcance ofensivo próprio, sem deslocamento obrigatório.
- Volume frontal: **3,4 m de comprimento × 1,30 m de largura × 1,40 m de altura**, centrado na altura do peito.
- Forma visual: três lâminas curvas longitudinais, conectadas por uma película de pressão quase transparente. Assim, não existem lacunas visualmente vazias que também causem dano.
- Um alvo por uso; interromper a atividade no primeiro acerto.
- Parede recorta o efeito e impede dano atrás dela. Sem alvo, executar normalmente.

### Tempo e assistência

- Preparo: **0,00–0,14**.
- Ativo: **0,14–0,30**.
- Recuperação: **0,30–0,48**.
- Busca: **3,4 m / 40°**; correção máxima de **12°**, concluída até `0,14`. Direção fixa durante o ativo.

### Apresentação

- Três garras branco-ar, bordas âmbar, separação lateral **0,38 m**, espessura **0,07 m**.
- O conjunto ocupa o volume frontal; opacidade maior nos cortes e baixa no envelope.
- Braço transformado até **0,48 s**.
- `whoosh` na abertura, `snap` no contato; tremor `L`.
- Sangramento mostrado somente no alvo atingido, com pequenos pulsos nos dois tiques.

### Dano e teste específico

Manter **70 + 2×8**, um alvo e substituição da ferida anterior. Os três cortes **não são três aplicações de dano**.

Testar centro, laterais e intervalos entre as garras; alvo entrando no final da janela; parede cortando apenas um lado; exatamente dois tiques após o contato.

## 3. Leopard V — Pistola de Mão

Referência: [`PistolaDeMao`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/frutas/neko_neko_leopard.gd:150).

**Identidade:** cinco dedos convergem numa estocada pesada e concentrada.

### Área e movimento

- Corredor frontal de **3,6 m × 1,10 m × 1,20 m**, sem avanço.
- Um alvo; empurrão atual de **1,2 m**.
- Parede limita o corredor. Sem alvo, estocada livre.

### Tempo e assistência

- Carga mínima **0,25 s**, máxima **0,70 s**, com liberação automática no máximo.
- Soltar antes da mínima agenda a execução em `0,25`.
- Após liberar: **0,08 s** de extensão, **0,18 s** ativos, **0,38 s** de recuperação.
- Total: **0,89–1,34 s**.
- Busca **3,6 m / 30°**; correção máxima **10°**, até a liberação. Sem acompanhamento durante o ativo.

### Apresentação

- Cinco fios âmbar convergem nos primeiros **0,8 m**; seguem como uma lança de pressão branco-dourada.
- Envelope translúcido ocupa toda a largura e altura ofensivas até **3,6 m**.
- Núcleo com espessura **0,10 m**; efeito completo durante os **0,18 s** ativos.
- Carga aumenta luminosidade, não alcance oculto.
- `whoosh` na extensão, `impact` grave de tom **0,8** no contato; tremor `M`.

### Dano e teste específico

Manter **130–180**, sem dano extra pelos cinco fios. Normalizar a curva para atingir 180 em **0,70 s**.

Testar soltura antecipada, carga completa e tecla mantida; limite longitudinal; acerto único mesmo com alvo permanecendo no volume.

## 4. Leopard B — Seis Reis / Rokuogan

Referência: [`SeisReis`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/frutas/neko_neko_leopard.gd:187).

**Identidade:** aproximação curta de posicionamento, dois punhos encostados e descarga concentrada. Não vira disparo à distância.

### Aproximação e área

- Busca **3,4 m / 40°**.
- Após preparação inicial, avançar até **2,2 m**, a **11 m/s**, por no máximo **0,20 s**.
- Parar a **1,2 m do centro do alvo**, ou antes por colisão.
- Contato: corredor local de **1,6 m × 1,60 m × 1,40 m**.
- Alvo a 3,4 m exige 2,2 m de aproximação: entra no contato com margem.
- Sem alvo, executar parado na direção da mira.
- Parede encerra aproximação; só há dano em alvo realmente dentro do volume local e visível.

### Tempo e assistência

- Preparar punhos: **0,00–0,18**.
- Aproximar: **0,18–0,38**, no máximo.
- Firmar o corpo: **0,38–0,50**.
- Ativo: **0,50–0,66**.
- Recuperação: **0,66–1,20**.
- Correção máxima **15°** até o início do avanço; trajetória reta depois disso.
- Alvo próximo mantém o mesmo tempo de impacto, preservando antecipação legível.

### Apresentação

- Dois anéis de compressão nos punhos, raio **0,18 m**, durante o preparo.
- Rastro discreto âmbar nos pés durante aproximação, sem aparência ofensiva.
- No ativo, pressão branca delineia o volume local.
- No contato, **três anéis** de diâmetros **0,5/0,8/1,1 m**, durante **0,10/0,14/0,18 s**, junto ao corpo atingido.
- Remover a longa sequência visual atrás do alvo, que sugere alcance ofensivo inexistente.
- `whoosh` baixo na aproximação, `impact` de tom **0,45**; tremor `F`.

### Dano e teste específico

Manter **260**, um alvo, empurrão **3 m**. Recuperação longa e preparação interrompível preservam compromisso suficiente para começar sem nerf.

Testar alvo fugindo durante o firmamento, parede no avanço, inimigo colado e dois inimigos alinhados. Não prender o alvo durante a aproximação.

## 5. Sabertiger Z — Pistola de Dedo

Referência: [`PistolaDeDedo`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/frutas/neko_neko_sabertiger.gd:18).

**Identidade:** perfurar e recuar; manter sua função de criar distância.

### Área e movimento

- Corredor de pressão de **3,4 m × 0,90 m × 1,10 m**.
- Sem avanço.
- Recuo de **0,8 m**, a **4 m/s**, por **0,20 s**, após a janela ofensiva.
- Parede ou borda segura interrompem o recuo. Sem alvo, perfura e recua normalmente.

### Tempo e assistência

- Preparo **0,00–0,18**.
- Ativo **0,18–0,34**.
- Recuo **0,34–0,54**.
- Recuperação final até **0,62**.
- Busca **3,4 m / 30°**, correção máxima **10°** antes do ativo; sem acompanhamento posterior.

### Apresentação

- Estocada marfim com traço secundário brasa.
- Núcleo de **0,06 m**; envelope translúcido delimita os **0,90 × 1,10 m**.
- Duração ofensiva **0,16 s**.
- Rastro dos pés durante recuo dura **0,12 s**, sem contorno de dano.
- `snap` de tom **0,8** no ataque; `whoosh` curto no recuo; tremor `L` no contato.

### Dano e teste específico

Manter **80**, lentidão e atordoamento atuais.

Testar recuo contra parede e borda, alvo entrando no fim do ativo e ausência de dano durante o recuo. A direção do recuo deve corresponder à direção final da estocada.

## 6. Sabertiger X — Manchas

Referência: [`Manchas`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/frutas/neko_neko_sabertiger.gd:49).

**Identidade:** sequência de seis perfurações alternadas; permanece uma rajada sustentada.

### Área e movimento

- Cada perfuração: corredor de **3,4 m × 1,0 m × 1,20 m**.
- Sem avanço automático.
- Uma vítima por perfuração; pode trocar de vítima entre perfurações.
- Parede bloqueia individualmente cada golpe.
- Sem alvo, continuar enquanto a tecla estiver pressionada.

### Tempo e assistência

- Primeiro golpe em **0,18 s**.
- Inícios seguintes: **0,34 / 0,50 / 0,66 / 0,82 / 0,98**.
- Cada perfuração fica ativa por **0,12 s**.
- Fim da última janela em **1,10**; recuperação de **0,24 s**, total **1,34 s**.
- Soltar cancela golpes ainda não iniciados; a janela atual termina e inicia recuperação.
- Busca **3,4 m / 40°**.
- Direção pode girar a até **60°/s entre perfurações**; assistência limitada a **10°** da mira manual.
- Congelar direção dentro de cada janela ativa.

### Apresentação

- Fios alternados marfim, bordas brasa, espessura **0,05 m**.
- Pequenos anéis de **0,18 m de diâmetro** ao longo do corredor sugerem as “manchas”.
- Mostrar somente o envelope da perfuração atual, por **0,12 s**.
- `snap` por perfuração, com variação de tom entre **0,9 e 1,2**.
- Tremor `L` apenas no último golpe, se acertar.

### Dano e teste específico

Manter **6×24 = 144**, sem novos atordoamentos.

Testar exatamente seis aplicações máximas, soltura entre golpes, rotação manual e alvo cruzando lateralmente. O principal risco é transformar a assistência em perseguição automática: não permitir giro além do limite nem retarget dentro da mesma perfuração.

## 7. Batto Z — Pistola de Dedo

Referência: [`PistolaDeDedo`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/frutas/batto_batto.gd:25).

**Identidade:** estocada leve e veloz, com pressão de ar curta; visual distinto da garra e da lança carregada.

### Área e movimento

- Corredor de **3,4 m × 0,90 m × 1,0 m**.
- Sem deslocamento.
- Impulso de alcance fixo, preso ao gesto; não cria projétil persistente.
- Um alvo. Parede limita o volume; sem alvo, ataque livre.

### Tempo e assistência

- Preparo **0,00–0,12**.
- Ativo **0,12–0,26**.
- Recuperação **0,26–0,42**.
- Busca **3,4 m / 35°**, correção máxima **12°** até `0,12`; depois, direção fixa.

### Apresentação

- Núcleo branco de **0,05 m**, envelope rosa pálido, expansão visual rápida até o limite.
- Duas pequenas curvas laterais próximas à mão evocam asas, sem virar lâminas separadas.
- Volume completo visível por **0,14 s**.
- `snap` de tom **1,5**, tremor `L` somente no contato.
- Remover explosão na ponta quando não houver acerto: ela sugere impacto inexistente.

### Dano e teste específico

Manter **60** e atordoamento atual.

Testar alvo entrando nos últimos quadros, parada na parede e ausência de efeito de contato em erro. Confirmar leitura distinta de Pistola de Mão na câmera real.

## 8. Batto B — Me Perdoe

Referência: [`MePerdoe`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/frutas/batto_batto.gd:209).

**Identidade:** aproximação com asas e mordida que adormece. O sono continua exigindo contato físico.

### Aproximação e área

- Busca **3,4 m / 50°**, diferença vertical máxima **0,8 m**.
- Avanço máximo **2,4 m**, a **10 m/s**, por até **0,24 s**.
- Parar a **1,0 m do centro do alvo**.
- Mordida local: cone de **1,5 m / 50°**, meia-altura **0,8 m**.
- Sem alvo elegível ou passagem corporal livre, recusar antes do custo.
- Se a parede surgir durante a execução, parar; se a vítima escapar, morder em falso.
- Não trocar automaticamente de vítima durante o avanço.

### Tempo e assistência

- Abrir asas/preparar: **0,00–0,14**.
- Aproximar: **0,14–0,38**.
- Mordida ativa: **0,38–0,54**.
- Recuperação até **0,90**.
- Correção máxima **15°** no preparo; direção fixa ao avançar.
- Nenhuma prisão antes do contato.

### Apresentação

- Asas reais da Zoan e rastro rosa de baixa opacidade durante deslocamento.
- Duas presas marfim de **0,20 m**, com envelope vinho translúcido delimitando o cone local durante **0,16 s**.
- `whoosh` de tom **1,3** no avanço; `impact` de tom **1,7** no contato; tremor `L`.
- `Zzz` somente após sono confirmado, durante sua duração real.

### Dano e teste específico

Manter **70**, sono de **1,8 s**, interrupção do sono por dano e imunidade de chefes ao controle.

Testar recusa sem cobrança, fuga durante preparo, dano acordando imediatamente, chefe e reprodução do estado de sono nos outros peers.

## 9. Pachy Z — Cabeçada

Referência: [`Cabecada`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/frutas/ryu_ryu_pachycephalosaurus.gd:16).

**Identidade:** bote curto do corpo terminando numa cabeçada, distinto da corrida carregada do X.

### Aproximação e área

- Busca **3,4 m / 60°**, meia-altura **1,0 m**.
- Bote de até **2,2 m**, a **11 m/s**, por **0,20 s**.
- Parar a **1,2 m do centro do alvo**.
- Contato local: cone de **1,25 m / 60°**, meia-altura **1,0 m**.
- Alcance inicial máximo nominal: **3,45 m**.
- Sem alvo, executar o bote de 2,2 m na mira, respeitando parede e borda.
- Ativar contato durante o bote; parar no primeiro acerto. Sem dano de colisão adicional.

### Tempo e assistência

- Preparo **0,00–0,16**.
- Bote ativo **0,16–0,36**.
- Janela final de contato até **0,46**.
- Recuperação até **0,70**.
- Correção máxima **15°** antes do bote; sem curva depois.

### Apresentação

- Cabeça transformada; arco branco-osso na testa.
- Envelope local acompanha exatamente o cone ofensivo.
- Rastro corporal curto de **0,35 m**, duração **0,10 s**; não permanecer como área perigosa.
- `whoosh` de tom **0,9** no bote; `impact` de tom **1,3**; tremor `L`.

### Dano e teste específico

Manter **80**, atordoamento atual e empurrão de **0,5 m**.

Testar alvo a 3,4 m, inimigo já colado, parede antes do contato e ausência de atravessamento. A consulta varrida deve pegar o primeiro alvo mesmo em baixa frequência de quadros.

## 10. Pachy X — Morteiro

Referência: [`Morteiro`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/frutas/ryu_ryu_pachycephalosaurus.gd:41).

**Identidade:** corrida carregada com o crânio à frente. Aqui o problema principal é a carga mínima.

### Deslocamento e área

- Aumentar deslocamento mínimo de **2,0 para 2,8 m**; manter máximo **5,0 m**.
- Duração da corrida **0,28 s**.
- Velocidade: **10,0–17,86 m/s**, conforme carga.
- Contato local frontal: **0,7 m de comprimento × 1,60 m de largura × 1,60 m de altura**, com limite longitudinal explícito.
- Alcance inicial: **3,5–5,7 m**.
- Primeiro alvo ou parede encerra movimento. Parar sem sobreposição corporal.
- Sem alvo, percorrer a distância carregada e frear.

### Tempo e assistência

- Carga **0,25–0,75 s**, liberação automática no máximo.
- Corrida ativa por até **0,28 s**.
- Se não houver impacto, contato final por **0,10 s**.
- Recuperação **0,42 s** após o encerramento da atividade.
- Busca **5,7 m / 30°**, limitada também ao alcance da carga atual.
- Correção máxima **8°** até a liberação; corrida sem perseguição.

### Apresentação

- Durante carga, indicação discreta de trajeto com comprimento **2,8–5,0 m**, recortada por obstáculo.
- Durante corrida, volume branco-osso ligado à cabeça e rastro de poeira.
- Poeira fica abaixo da cintura e não encobre o contato.
- `whoosh` de tom **0,7**; `impact` de tom **0,7** no acerto; tremor `M`.
- Na parede, efeito de colisão com cenário menor, sem apresentar acerto em inimigo.

### Dano e teste específico

Manter **150** e empurrão **2 m**.

Testar carga mínima atingindo 3,4 m; carga máxima; parede fina; alvo entre duas posições de física; múltiplos inimigos alinhados. Só o primeiro pode receber dano.

## 11. Pachy C — Meteoro

Referência: [`Meteoro`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/frutas/ryu_ryu_pachycephalosaurus.gd:84).

**Identidade:** entrada para agarrar e cabeçada descendente pesada. A aproximação prepara o agarrão; não causa dano.

### Aproximação e área

- Busca **3,4 m / 50°**, meia-altura **1,0 m**.
- Avanço máximo **2,0 m**, a **10 m/s**, por até **0,20 s**.
- Parar a **1,4 m do centro do alvo**.
- Captura: cone local de **1,6 m / 50°**, meia-altura **1,0 m**.
- Sem alvo ou caminho corporal livre, recusar antes da cobrança.
- Parede durante avanço interrompe deslocamento; captura só ocorre se o alvo continuar no cone e visível.
- Não puxar inimigo distante para as mãos.
- Chefe não é preso: precisa continuar no alcance quando a cabeçada acontecer.

### Tempo e assistência

- Preparar braços/cabeça **0,00–0,15**.
- Aproximar **0,15–0,35**.
- Janela de captura **0,35–0,50**.
- Ao capturar em `t_c`, antecipar cabeçada por **0,30 s**.
- Cabeçada ativa entre `t_c + 0,30` e `t_c + 0,42`.
- Recuperação de **0,50 s**.
- Prisão termina no impacto; limite máximo **0,45 s** desde a captura.
- Se não capturar, recuperação de **0,30 s**, encerrando em `0,80`.
- Correção máxima **12°** antes do avanço; nenhuma perseguição depois.

### Apresentação

- Híbrida completa, preservando a transformação existente.
- Braços delimitam o cone de captura com duas curvas discretas, sem parecer dano.
- Cabeça recua durante os **0,30 s** de antecipação.
- No contato, arco descendente branco-osso e compressão junto à vítima, diâmetro máximo **1,2 m**, duração **0,18 s**.
- Sem explosão no chão que sugira dano em área.
- `snap` na captura; `impact` de tom **0,55** na cabeçada; tremor `F`.

### Dano e teste específico

Manter **230**, um alvo e empurrão **2 m**.

Testar interrupção em todas as fases, morte/desaparecimento da vítima, chefe saindo do cone e limpeza da prisão. A redução do tempo preso evita que a nova aproximação também aumente a duração do controle.

## 12. Integração técnica obrigatória

### Estados e duração

Implementar explicitamente preparo, aproximação quando houver, ativo e recuperação.

Não confundir duração do efeito com bloqueio do personagem: [`encerrar()`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/golpe_base.gd:109) agenda encerramento do nó, enquanto ocupação e pose têm contratos próprios.

- Sincronizar `ocupado_ate`, pose e janela ativa.
- Manter sangramento e sono pelo tempo necessário sem prolongar ocupação do usuário.
- Cancelamento limpa movimento, prisão, transformação temporária e efeitos.
- Preservar os fluxos reais de arena e história, incluindo escala de dano existente.

### Colisão e geometria

- Consultas de linha e cone não fazem filtragem de parede por si mesmas.
- Reutilizar a lógica apropriada de visibilidade e varredura, observando as tolerâncias próprias de [`na_frente()`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/golpe_base.gd:513).
- Não alterar globalmente helpers usados por Yami para corrigir estes dez golpes.
- O cone atual aceita qualquer direção quando a distância é menor que **0,6 m**. Para estes golpes frontais, acrescentar filtro local para não acertar diretamente atrás do usuário.
- Nos avanços, usar deslocamento real após colisão, nunca a distância pretendida, para posicionar o contato.

### Rede

A mesma classe rodar em todos os peers **não garante que todos conheçam o alvo atingido**: [`alvos()`](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/golpe_base.gd:189) retorna vazio sem autoridade de dano.

- Servidor decide assistência, destino de aproximação, vítima e contato.
- Reutilizar o transporte existente para compartilhar direção final, fase, posição de contato e identificador da vítima.
- Caso esse contrato ainda não exista, acrescentar eventos discretos de confirmação; não RPC por quadro.
- VFX de execução saem da mesma classe em todos os peers.
- VFX de impacto, sono e captura dependem da confirmação autoritativa.
- Dano e estados não podem ser duplicados por previsão local.

### Balanceamento

**Primeira implementação sem redução de dano, aumento de custo ou aumento de recarga.** O pedido corrige usabilidade insuficiente.

A proposta já limita o ganho:

- um alvo por golpe simples;
- nenhum dano adicional nas aproximações;
- nenhuma invulnerabilidade;
- direção comprometida após preparo;
- recuperação relevante nos ataques fortes;
- redução da prisão do Meteoro.

Só propor compensação numérica após comparação controlada, principalmente para Rokuogan, Me Perdoe e Meteoro. Registrar taxa de acerto, dano por uso, tempo de controle e exposição do usuário com os mesmos atributos e adversários.

## 13. Ordem de implementação

1. **Fixar a geometria e os contratos locais:** limites de alcance, filtragem de parede, deduplicação e separação entre janela ativa e recuperação. Preparar visualização de depuração.
2. **Leopard Z como primeira entrega integrada:** três garras, volume correspondente, sangramento e confirmação de impacto na rede. Validar na câmera real antes de replicar a abordagem.
3. **Golpes sem aproximação:** Sabertiger Z, Batto Z e Leopard V.
4. **Manchas:** seis janelas independentes, giro limitado e cancelamento por soltura.
5. **Pachy X:** corrigir alcance mínimo e validar varredura de movimento.
6. **Aproximações simples:** Pachy Z e Rokuogan.
7. **Aproximações com controle:** Me Perdoe e Meteoro, após validar seleção, parada e confirmação de contato.
8. **Comparação de balanceamento e revisão audiovisual:** arena, história, host e convidado; verificar preservação dos demais golpes e de Yami.

## 14. Critérios de aceite mensuráveis

| Aspecto | Critério |
|---|---|
| Piso de alcance | Cada golpe acerta alvo parado a **3,4 m**, alinhado, em terreno livre, **20/20 usos**; incluir carga mínima. |
| Limite real | Alvos **0,05 m dentro** e **0,10 m fora** de cada fronteira especificada produzem acerto e erro respectivamente, sem tolerância duplicada. |
| Janela ativa | Entradas no começo, meio e último quarto da janela acertam; entrada após seu término não acerta. |
| Dano | Um acerto por golpe simples; Leopard Z apenas **70 + 2×8**; Manchas no máximo **6×24**. |
| Movimento | Distância e velocidade respeitam os valores com tolerância de **0,10 m** e um passo de física; nenhum atravessamento de parede ou personagem. |
| Parede | Zero acertos através de parede nos dez golpes, inclusive paredes laterais cortando parte do efeito. |
| Controle | Sono encerra por dano; chefes não são presos; interrupção, morte e troca de fruta não deixam estado residual. |
| Recusa | Me Perdoe e Meteoro sem alvo válido não consomem energia nem recarga. |
| Visual | Capturas de frente, perfil e câmera real mostram o volume ativo correspondente à consulta; divergência máxima de **0,10 m** nos contornos. |
| Rede | Host e convidado concordam sobre vítima, fase e impacto; zero dano duplicado em testes com **0/100/200 ms de RTT**. |
| Robustez temporal | Mesmo número de contatos a **30/60/120 FPS**, com física configurada igual; investidas não perdem alvos entre quadros. |
| Integração | Executar testes com atributos equivalentes na arena e na história; distinguir dano-base de bônus e escala de progressão. |
| Escopo | Diff sem alterações em Yami e sem mudanças funcionais nos golpes não incluídos. |

**Limitação atual:** o plano foi conferido estruturalmente no código. Qualidade visual, sensação de controle, sincronização e equilíbrio permanecem pendentes de implementação e testes no jogo.
