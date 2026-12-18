# Personagem base de esgrima (17/12/2026)

Base para o combate básico com espada. As oito ações ofensivas ficam na cópia [esgrima básica](esgrima_basica/fonte/etapa.md).

- `personagem_base_de_esgrima.blend` (texturas empacotadas) e `.glb` (esqueleto, 20 ações e a espada).
- Corpo e esqueleto: os de `corpo_original/` (armadura `Jogador_masculino`, 69 ossos), sem mudanças. Frente para −Y no Blender.
- Espada: `bandos_e_espadas/espadas/espada_01`, em escala 0,65, filha do osso `Weapon_R` (nó `espada_01`). Lâmina para a frente, gume para baixo na pose de repouso.
- Para golpe com duas mãos, a mão esquerda tem `Grip_L`/`Weapon_L`.
- Manter nomes de ossos e de ações: o jogo depende deles.
- Os dedos não estão fechados em torno do cabo; fechar a mão (`Index*`, `Middle*`, `Ring*`, `Little*`, `Thumb*` `_R`) faz parte das animações de esgrima.
- Refazer o arquivo: `blender -b --factory-startup -P personagem_base_de_esgrima/fonte/montar.py` (a partir de `remaster/`). Isso apaga animações feitas direto no `.blend`: depois que a esgrima começar, edite o `.blend` e não rode o script.
