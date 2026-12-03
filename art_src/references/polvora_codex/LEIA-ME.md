# Referências: mosquete, munição e armeiro

- `mosquete.png`: três acabamentos visuais de mosquete comum, com lateral, vista da boca e personagem apontando. Os acabamentos são sugestões estéticas, sem efeito de jogo presumido.
- `polvora_e_municao.png`: barril, saquinho e chifre de pólvora; bala esférica, cartucho de papel e caixa de munição.
- `armeiro.png`: conceito do vendedor costeiro de avental, vistas frontal e traseira e mesa de exposição.
- `icones/`: PNGs RGBA 64 × 64 transparentes de mosquete, pólvora, bala e cartucho. Os originais gerados estão em `originais_icones/`.
- `preparar_imagens.py`: gera as versões de ícones e as quatro texturas 32 × 32 em `assets/textures/polvora/` a partir dos originais; requer Pillow e não sobrescreve arquivos existentes.

As imagens de referência foram geradas com a ferramenta nativa a partir de instruções de voxel costeiro, madeira quente e ferro. Os ícones finais foram reduzidos com amostragem nearest e alfa binário. As fichas são conceitos para modelagem: escala, empunhadura, visual em câmera de jogo e aplicação de UV precisam ser validados no Blender e no Godot. Aprovação visual e integração no inventário permanecem pendentes.
