# Tashigi e Doll

A revisão inclui os modelos editáveis, as duas sequências de animação, os seis GLBs, os sons e as prévias do [índice](../comentarios/tashigi_e_doll.md). A pasta fonte reúne a reconstrução local, a medição dos modelos no Blender e a reprodução dos GLBs em projeto Godot vazio.

- A Tashigi tem oito ações a 45 fps. A Shigure de 1,10 m usa as duas mãos. Os quatro lançamentos partem da trajetória da lâmina e alternam sentido e altura. As prévias mostram a câmera lateral e a de ombro.
- A Doll tem 52 ações a 30 fps, incluindo 15 ciclos. A raiz registra os deslocamentos e a altura. A ação 02 faz o salto completo e 17–19 separam as fases para uso pelo controlador.
- A confirmação no Blender abrange as malhas de 1.956 quadros, a continuidade local dos ciclos, três pares de poses consecutivas e a pegada da Shigure a cada quarto de quadro. A verificação do bisel compara o movimento tangencial do terço externo da lâmina ao sentido do corte nos quadros locais 12–18.
- Na revisão de trocas no Godot, uma pose sem rotação própria na continência podia herdar a coluna da ação anterior. A correção anima a postura da coluna ao levantar o braço. Na interrupção do Soru, os quatro quadros de ocultação agora interpolam as juntas internas entre as poses visíveis para evitar erros de precisão na escala reduzida.
- O Godot 4.6.3 leu seis GLBs. As 120 reproduções e 2.708 transições diretas entre ações de uma mesma personagem passaram sem falhas. O teste inclui a interrupção do Soru no quadro local 10.
- O Blender reabriu as quatro cenas. O maior desvio de pegada foi 0,00151 mm, arredondado para cima. Os 15 ciclos passaram na comparação de pose relativa à raiz. A Shigure isolada mede 1,10 m no GLB. Os 68 vídeos individuais e quatro montagens passaram nas verificações de quadros, duração de áudio e decodificação. As duas novas janelas foram abertas no Blender 5.2. As sessões anteriores continuam abertas.

Os deslocamentos, tempos e pontos de apoio são propostas de animação. A integração no controlador, efeitos de câmera do jogo, colisões e desempenho em partida ficam fora deste lote.

## Segunda revisão visual da Tashigi

Manter a ficha fornecida, a escala da Shigure, os tempos e a pegada. Refinar o modelo, o traje, a espada e as ondas, publicar as prévias e verificar as cenas e a leitura dos GLBs. Preservar separadamente as sessões do Blender antes de fechar as janelas destas personagens.
