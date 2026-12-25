# Referências da vila inicial

- `casas_voxel.png`: ficha conceitual com cinco tipos, frente, lateral, telhado e corte de interior.
- `moveis_voxel.png`: cama, mesa, cadeira, estante, lareira, baú, balcão e fogão.
- `gerar_texturas.py`: fonte reproduzível das cinco texturas pixel-art de 32 × 32 em `assets/textures/vila_inicial/`. O script evita sobrescrever arquivos existentes; requer Pillow.

As imagens de referência foram geradas com a ferramenta nativa de imagens a partir de instruções para uma vila costeira voxel de cores quentes. As cotas impressas são sugestões visuais geradas, não dimensões verificadas no jogo. A vista superior mostra o telhado; use o corte para interpretar os ambientes. Para cada modelo, conferir no Blender e no jogo a abertura da porta, paredes, acesso entre cômodos, escada, colisão, câmera e escala do personagem. As ilustrações não demonstram que é possível entrar ou caminhar dentro das construções.

Texturas: `madeira.png`, `pedra.png`, `telha.png`, `reboco_claro.png`, `piso_de_tabua.png`; usar amostragem nearest conforme o material e testar repetição/UV nas malhas reais. Aprovação estética e visual no jogo pendente.
