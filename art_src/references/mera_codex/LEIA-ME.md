# Mera Mera — imagens para o Modo História

Entrega de arte em PNG RGBA, gerada com a ferramenta de imagens integrada do Codex e redimensionada com Pillow (Lanczos). Os originais estão em `originais/`. A arte foi produzida para o briefing repassado pelo Claude no JJJ #433; Blender, integração e testes do jogo pertencem ao Claude.

## Exportações entregues

As seis imagens abaixo também foram copiadas para `assets/mera/texturas/`:

| Arquivo | Dimensão | Conteúdo |
| --- | --- | --- |
| `mera_chama_flipbook_4x4_1024.png` | 1024 × 1024 | 16 chamas em grade 4 × 4; leitura da esquerda para a direita e de cima para baixo. |
| `mera_punho_fogo_512.png` | 512 × 512 | Punho e coluna de fogo em vista lateral. |
| `mera_anel_fogo_512.png` | 512 × 512 | Anel visto de cima, com centro transparente. |
| `mera_sol_disco_1024.png` | 1024 × 1024 | Disco solar com espiral e chamas. |
| `mera_marca_chao_512.png` | 512 × 512 | Marca de chão queimado com brasas. |
| `mera_brasa_128.png` | 128 × 128 | Fagulha isolada. |

## Pendente: muro

`candidata_mera_muro_chama_512.png` é uma faixa de fogo com alfa, mas as bordas esquerda e direita diferem. Uma segunda geração também não produziu bordas correspondentes. A repetição sem emenda não está comprovada; por isso o placeholder `assets/mera/texturas/mera_muro_chama_512.png` foi preservado. O próprio placeholder também apresenta diferenças nas bordas e não deve ser considerado validado como tileável.

## Verificação e limites

- Arquivos exportados conferidos como RGBA, dimensões e presença de pixels totalmente transparentes. As cópias de destino foram comparadas por hash.
- No flipbook, as divisões verticais da grade não têm pixels com alfa acima de 32; há 18 e 22 pixels acima desse limiar, respectivamente, nas linhas de divisão y=256 e y=512. Pode haver pequenos fragmentos entre quadros; a animação ainda precisa ser avaliada em reprodução.
- O resultado no Godot, blend aditivo, repetição, filtragem, legibilidade em jogo e aprovação artística não foram validados nesta entrega.

## Direção dos prompts

Todas as gerações pediram fundo transparente, estética anime e fogo com núcleo amarelo-branco, corpo laranja e borda vermelha. Foram pedidos: chama crescente em 16 quadros separados; punho em chamas voltado à direita com rastro; anel de chamas visto de cima; faixa de muro repetível; sol espiralado com protuberâncias; marca circular de chão carbonizado; e uma única fagulha. O chão foi regenerado pedindo explicitamente ausência de fundo quadriculado, névoa e moldura.
