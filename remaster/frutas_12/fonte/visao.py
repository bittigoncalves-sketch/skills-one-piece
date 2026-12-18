"""Leitura visual das prévias em perspectiva, na ordem dos marcadores do lote."""
observacoes = {
'atsu': {
'Z': 'Os anéis amarelos se encaixam como um funil acima da cabeça. A saída da mão fica encoberta pelo corpo. O clarão mais distante ajuda a seguir o disparo.',
'X': 'O arco sobe pela esquerda e desce à direita. O fio branco percorre uma lâmina laranja com uma borda de fogo recortada, que cruza por instantes a região da mira.',
'C': 'O círculo se abre a partir dos pés e deixa os braços visíveis. As chamas mais próximas saem pela borda inferior. A metade à frente do jogador mostra melhor a expansão.',
'F': 'O rastro aponta de volta para a câmera e cobre parte das pernas. A silhueta laranja diminui conforme avança porque o pivô da prévia fica parado.'},
'bara': {
'Z': 'As meias-luas rosas se abrem dos dois lados da cabeça. As pontas se inclinam em sentidos alternados e o fio claro destaca os gumes mesmo no avanço. Algumas lâminas ainda passam atrás do jogador.',
'X': 'As faixas rosas mostram a espessura da órbita durante o giro. O fio branco contorna a borda e a cabeça fica acima da faixa mais alta. Os rastros se sobrepõem brevemente no tronco.',
'C': 'As duas diagonais se abrem além dos ombros e formam um X de pontas curvas. A cabeça encobre parte da interseção, mas as quatro pontas continuam visíveis.',
'V': 'As pequenas luas se separam na altura da cintura e descem em leque. As mais próximas saem pela borda inferior da tela. A circunferência no piso ajuda a acompanhar a expansão.'},
'batto': {
'Z': 'A cabeça esconde as presas, mas as três marcas curvas sobressaem acima dela e à direita durante a mordida. A vista de estúdio revela melhor o contato da boca.',
'X': 'As faixas magenta em espiral envolvem a massa escura, acima do ombro. Os arcos deixam o centro aberto e ajudam a seguir a rajada mesmo com as caudas vistas de frente.',
'C': 'Os contornos vermelhos mostram a abertura das asas sobre o fundo escuro. Os morcegos se separam acima das mãos e voltam a se agrupar ao longe.',
'F': 'As asas abertas enquadram a cabeça e a direita passa sobre a mira durante boa parte da suspensão. A casaca aparece entre as asas. As presas só ficam claras de frente.'},
'gasu': {
'Z': 'Os volumes roxos se acumulam logo acima do ombro e encobrem o destino. A caveira se mistura com as camadas vistas por trás. O contorno crescente indica a direção da nuvem.',
'X': 'O traço azul liga a mão à detonação. As bolsas se separam em torno do clarão, o que distingue a explosão rápida da nuvem contínua de Z.',
'C': 'Os anéis azuis delimitam a altura da coluna antes que o gás preencha o espaço. A base fica parcialmente atrás do braço levantado e o miolo da coluna fica oculto.',
'F': 'As espirais passam à frente das costas e escondem as pernas durante a flutuação. A cabeça aparece entre as nuvens, que cruzam a região central em parte da órbita.'},
'mochi': {
'Z': 'O punho cresce acima do ombro e o braço esticado forma uma faixa curta na tela. O punho esconde o clarão da face de impacto. A volta da massa evidencia a retração.',
'X': 'As pontas surgem em fileiras até formar uma barreira. As primeiras estacas ocultam a base das seguintes e uma faixa do centro da tela durante a erupção.',
'C': 'A borda rosa destaca a área no piso. As colunas se separam dos dois lados do jogador e os laços continuam visíveis entre elas. O tronco encobre a parte mais próxima da poça.',
'V': 'Os punhos chegam pelos dois lados e se sobrepõem no destino. Quando eles recuam, a espiral que permanece à frente permite distinguir a prisão final da sequência de socos.',
'F': 'As manoplas alargam os braços para os lados sem fechar o campo à frente. A massa nas pernas e nos ombros fica visível. A vista de estúdio mostra melhor o volume do peito.'},
'noro': {
'Z': 'Os pulsos rosas aparecem acima do ombro. A ampulheta é visível de frente no alto do disparo, ligeiramente à esquerda do centro da tela. A cabeça ainda esconde a saída da mão.',
'X': 'Os aros se afastam dos pés. As ampulhetas laterais ficam bem separadas, enquanto a mais próxima passa sobre a silhueta. A borda do anel sai do quadro embaixo.',
'C': 'O aro rosa e a ampulheta branca ficam de frente para o jogador. Os ecos passam sob o símbolo e a marca permanece separada do círculo no chão.',
'V': 'O mostrador fica acima dos braços e os ponteiros continuam visíveis durante a descarga. O clarão cobre o miolo por um instante, mas a circunferência continua legível.'},
'numa': {
'Z': 'A poça se distingue do piso pelo contorno irregular. A mão cobre parte da base e as voltas superiores mostram a lama subindo no ponto de captura.',
'X': 'O jato sai por trás da cabeça e parece curto. Os respingos que se separam da ponta indicam a direção do disparo. A vista de estúdio revela melhor o alcance visual.',
'C': 'A cabeça continua visível sobre a lama e as marolas dão uma referência de deslocamento. O piso opaco oculta as pernas durante o mergulho.',
'V': 'Os olhos brancos da criatura ficam voltados para a câmera. Os braços abrem dos dois lados do jogador e descem em momentos diferentes. O corpo da criatura esconde parte da poça.'},
'ori': {
'Z': 'Os elos refletem luz violeta e se separam no trajeto. Dois arcos destacam o fechamento da algema acima da cabeça. De lado é mais fácil distinguir os dois cabos.',
'X': 'As barras sobem acima dos ombros e deixam frestas visíveis. A cabeça do jogador encobre a parte baixa da cela. O teto e os cantos mostram quando a montagem termina.',
'C': 'Os reflexos violetas acompanham as três correntes. O par central ainda se sobrepõe à cabeça. O movimento dos pares laterais mostra o encurtamento dos cabos.',
'V': 'A prisão ocupa mais largura que a gaiola de X. As diagonais ficam visíveis nos dois lados, mas a cabeça se sobrepõe à parte inferior do cadeado. O aro no chão delimita a base.'},
'oto': {
'Z': 'Os aros se encaixam uns dentro dos outros acima da cabeça. A abertura deixa o clarão de contato visível entre as linhas. A distância entre as ondas aparece melhor de lado.',
'X': 'A estrela branca se abre logo além do ombro e ofusca o ponto de impacto. O arco vertical e os círculos no chão continuam visíveis depois do clarão.',
'C': 'As notas se espalham acima dos ombros e convergem no fim do voo. As hastes e as duas cabeças claras se distinguem bem nas laterais. No destino, algumas notas se sobrepõem.',
'V': 'Os semicírculos ocupam os dois lados e passam por cima do jogador. As marcas radiais deixam clara a largura da onda e os aros no chão mostram até onde ela se abre.'},
'shiro': {
'F_etapa_1': 'As torres e bandeiras se destacam sobre os ombros. Mesmo com a armadura aberta, sobra espaço à direita da cabeça para acompanhar o que há à frente.',
'X': 'As torres laterais indicam a largura da proteção. Quando a parede sobe, o centro fica fechado e perde-se a visão do outro lado. A poeira sinaliza o contato com o solo.',
'C': 'As torres escondem os tubos inferiores. Os clarões sobre as ameias e os projéteis em arco são as melhores indicações da salva. O recuo aparece melhor na vista de estúdio.',
'F_etapa_2': 'As torres das costas ocupam o centro durante a marcha. Os pés e os fragmentos indicam o avanço, mas o caminho à frente fica encoberto. Vale testar um recuo da câmera durante essa forma.'},
'susu': {
'Z': 'A massa escura cresce acima do ombro e se mistura com o fundo. A borda violeta ajuda a localizar a ponta da nuvem, mas é difícil distinguir os filamentos na saída da mão.',
'X': 'Os reflexos violetas mostram as penas em movimento acima dos braços. Os corvos ficam mais próximos uns dos outros ao se reunirem no destino.',
'C': 'As espiras violetas desenham a cúpula antes de a fuligem fechar o volume. A região central fica encoberta por boa parte do efeito. Os contornos laterais permitem acompanhar a dissipação.',
'F': 'A fuligem passa na frente das costas e esconde parte dos braços. As partículas violetas e o anel dos pés dão referências de posição quando o corpo se mistura às nuvens.'},
'yuki': {
'Z': 'O jato claro se destaca do fundo acima do ombro. A perspectiva aproxima as agulhas umas das outras e os cristais soltos ajudam a acompanhar o avanço da rajada.',
'X': 'As pontas surgem dos dois lados da cabeça e formam uma coroa. A fileira próxima encobre o interior da prisão e o centro da tela durante a subida.',
'C': 'As hélices brancas cortam a silhueta em alturas diferentes e passam pelo centro. Pelos intervalos entre as faixas ainda é possível acompanhar o giro dos braços.',
'F': 'Os cristais nos ombros e a coroa alargam o contorno sem bloquear a frente. Os olhos ficam ocultos neste ângulo. As partículas azuis acompanham o retorno à guarda.'}
}
