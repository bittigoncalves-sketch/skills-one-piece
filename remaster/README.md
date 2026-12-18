# Remaster 0.1

Entrada dos arquivos modificados no Blender, uma fruta por pasta: `0.1/<id_da_fruta>/`
(o id é o mesmo usado no jogo, por exemplo `soru_soru`, a fruta da alma).

Em cada pasta, quando a fruta estiver pronta:

- `<id>.blend`: o arquivo de trabalho, com as texturas empacotadas (File > External Data > Pack Resources).
- `<id>.glb`: a exportação para o jogo (File > Export > glTF 2.0, formato GLB, com animações).

Manter os nomes das ações e dos ossos facilita a troca no jogo.

A pasta tem `.gdignore`: o Godot não importa nada daqui. Colocar um arquivo aqui não muda o jogo;
a integração é um passo separado.

Os arquivos de arte daqui ficam fora do git (decisão do dono, 14/12/2026): faça backup deles por fora.

## Outras pastas

- [Katana, mosquete, Morgan, aldeões e Going Merry](comentarios/treino_katana.md) reúne as animações, as prévias e os modelos de 18/12.

- [Esgrima básica, mercado, fauna e bandos](comentarios/esgrima_mercado_fauna_e_bandos.md) reúne os oito golpes, a demonstração e os 33 modelos das referências de 17/12/2026.

- [Modelos voxel e comentários](comentarios/modelos_voxel.md) reúne os 18 modelos dos sete lotes, com prévias, arquivos do Blender, exportações e notas de edição.
- `comentarios/`: anotações sobre o remaster, por exemplo um `<id_da_fruta>.md` por fruta.
- `comentarios/kiro_kiro.md`: escopo de Z, X e da nova proposta de voo em F, áreas de efeito e ações Blender já prototipadas.
- `transformacoes_zoan/<id_da_fruta>/`: os modelos das formas Zoan, com os mesmos nomes de arquivo (`.blend` e `.glb`).
- `corpo_original/`: o corpo do jogador liso e cinza, sem roupa, cabelo, rosto ou acessórios, com armadura e animações.
