# Trailer do Ocean Man
Manter a biblioteca anterior. Montar uma cena contínua separada com o corpo de remaster/corpo_original, duas rajadas, perseguição, queda, prisão, vórtice, recuperação e final na onda. Gravar a coreografia, impactos, reações, dano ilustrativo e nome japonês. Validar contatos, trajetória, câmera, áudio e vídeo.

## Primeira versão
O usuário confirmou um único V antes de G. A animação tem 818 quadros. O roteiro coordena a interface, 32 danos de ataque, dez socos no Clique e seis no Z. O corpo tem 69 ossos e conserva a malha original, com materiais e bandana para leitura. As prévias revelaram rotação divergente na cabeça e no corpo. A raiz foi corrigida e a checagem dos contatos foi refeita.

Finalizado e aberto em uma nova janela do Blender na câmera no quadro 1. O servidor MCP permaneceu na janela anterior. Exportadas sete animações no GLB. Os testes no Godot cobriram 1.636 quadros comparando oito pontos, a contagem de efeitos e os pesos da crista. O recorte de Z foi ajustado para eliminar uma ondulação residual. Filme em 818 quadros, seis capítulos, áudio estéreo e prévia de Clique e Z em 474 quadros. Evidências em validacao.

## Rajadas ampliadas
Replicar as peças originais das mãos e dos antebraços. Dobrar os acertos mantendo as janelas de tempo dos golpes do Clique e Z. Conferir a cadência, o placar, os contatos, o áudio e a reprodução do GLB em todas as animações.

A revisão mantém os 1.426 pontos e os golpes finais. Clique passou de 10 para 20 socos e Z de 6 para 12. As malhas compartilhadas em fonte/manoplas.py, as reações em rival.py, o áudio, a interface e o roteiro acompanham os novos contatos. O Blender mediu 32 contatos em 818 quadros e até seis manoplas projetadas ao mesmo tempo. A validação do GLB no Godot comparou 1.636 quadros sem falhas. O WAV incorporado coincidiu com a mixagem. O placar foi conferido nos 818 quadros, com 48 acertos. Trailer, recorte em meia velocidade e comparação lado a lado foram validados com 818, 474 e 296 quadros, respectivamente. O Blender confirmou a câmera da cena revisada no quadro 55. A revisão se limita ao trailer e às animações exportadas.
