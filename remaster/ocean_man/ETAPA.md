# Revisão do Capitão das Marés
Escopo de arte mantido. O usuário pediu cortes para o efeito de cada ataque, descrição da paralisia, G Onda Final e abertura do Blender ao concluir. Escolheu prancha de água com o Stand conduzindo por trás. Arquivos de trabalho em fonte. Conferir os cortes, transporte do alvo e a paralisia, exportar, testar e abrir o arquivo principal.

A revisão gerou 15 clipes e 53 tomadas de combate. A Onda Final ocupa os quadros 1110 a 1281. A cena abre no 1194. O alvo segue o pivô de transporte por 7,986 m em 69 quadros. O teste do Blender verificou o indicador de paralisia e o apoio dos pés. O Godot percorreu os 1.281 quadros em cada ordem com zero falhas. O MP4 foi decodificado com 15 capítulos, mais a prévia exclusiva de G. Arquivos e roteiro em README.md. Permanece fora do escopo o controle de inimigos em gameplay.

## Revisão de movimento
O usuário escolheu balanço estilizado e pesado, com antecipação marcada e recuperação curta. Rever poses e intervalos do capitão e do Stand, sincronizar a água e as correntes e conferir os contatos em câmera lenta. Manter o transporte em G, a paralisia e a duração dos clipes.

Foram acrescentadas seis referências em WebP para Clique, Z, X, C, V e F. Incorporar os gestos e silhuetas dos efeitos. Preservar os dois punhos em C e a prancha em G. Abrir a nova cena no Blender ao terminar.

A cena e o GLB foram reconstruídos com antecipação, frenagem, balanço do tecido, VFX e a crista deformável. As funções estão em fonte/balanco.py, correnteza.py e referencias.py, com os gestos em movimento.py e tecnicas.py. Renders de teste motivaram reduzir a cobertura do alvo no C e reenquadrar X, F e G. As duas ordens de teste no Godot passaram com 1.281 quadros, 15 clipes e desvio máximo de 0,311 mm arredondado para cima. Pendem o filme, a comparação em câmera lenta e a visualização no Blender.

Revisão concluída. Verificados 1.281 quadros, 15 capítulos e 53 tomadas no pacote. A comparação de 33,87 s a 0,5× apresenta os sete golpes lado a lado. O teste de movimento conferiu os encaixes da âncora e a frenagem dos oito socos. Os hashes foram conferidos. A nova janela do Blender abriu ocean_man.blend no quadro 1194 com a crista deformável e o fim no quadro 1281. O combate da campanha permaneceu fora do escopo.
