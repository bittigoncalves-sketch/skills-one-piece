# Grama interativa e vento (12/12/2026)

Meta do dono: decorar o mapa com grama interativa (reage a quem passa) e, na 2ª etapa, vento que inclina a grama na direção dele; desempenho acima de tudo.
Respostas do dono: **todas as ilhas de relevo**, **lâminas finas em tufo**, **jogador + inimigos + NPCs** dobram a grama.

## Como funciona (e por que é barata)
- **Plantio no mesher** (`GradeVoxel._faces_do_material`, já em thread): para cada face de TOPO exposta do material grama (octante de 0,44 m) sorteia-se, pelo hash da célula do mundo, ≈ 0,8 tufos → ≈ 4 tufos/m².
  Sem água em cima, sem bloco cobrindo. **Determinístico**: refazer a seção (cavar, construir) devolve a mesma grama. Custo medido: +1,3 ms por seção cheia de grama, em thread.
- **1 `MultiMeshInstance3D` por seção** (filho da malha: segue o liga/desliga do anel do jogador), malha de tufo e material **compartilhados**; 16 floats por tufo (64 B). Sem sombra projetada, sem GI.
- **Tudo é do shader** (`src/voxel/grama/grama.gdshader`): pisada, vento, afinamento e sumiço por distância (12 m começa a afinar, 26–38 m encolhe, instância sai do desenho a 44 m). Zero custo por lâmina na CPU.
- **Corpos** (`GramaInterativa._process`, 20×/s): até 6 corpos mais próximos da câmera (grupos `player`, `enemy`, `npc`, ≤ 40 m) + **trilha** (até 10 pontos que encolhem em 1,4 s: a grama volta de pé aos poucos) = 16 vagas no uniform `corpos`.
- **Vento** (`VentoDaGrama`): direção, força e velocidade; o tufo se inclina PARA ONDE o vento sopra (`h²`) e a rajada anda pelo chão no mesmo sentido. Padrão: brisa fraca (0,35) com deriva lenta de direção/força.
  Em jogo: `VentoDaGrama.definir(ângulo_rad, força 0..1, velocidade, deriva)` e `VentoDaGrama.padrao()`.
- **Contorno**: a tela tem um contorno de silhueta (`fx/shaders/contorno.gdshader`) que, sobre milhares de lâminas, vira mancha preta. A grama grava `ROUGHNESS = 0.37` (assinatura) e o contorno não desenha sobre pixels assim.
- Chave: `GRAMA=0` desliga tudo (comparar/depurar).

## Medições
- `test_grama_interativa` (headless): plantio, determinismo, água/cobertura, MultiMesh refeito ao editar, corpos/trilha, vento — tudo OK.
- Jogo real (janela oculta, GL por software, referência RELATIVA): triângulos 2,28 M → 2,43 M (+6,5 %), chamadas de desenho +11, VRAM +20 MB, 325 mil tufos em memória (todas as seções carregadas).
  Tempo de quadro: dentro do ruído da execução (primeiras rodadas 25,21 ms sem × 25,28 ms com; segundas 7,04 sem × 7,65 com). **Não há medida na GPU do dono**: validar no PC dele (`tools/dev_tests/run_medir_grama.sh`, com e sem `GRAMA=0`).
- Fotos: `art_src/validation/grama_interativa/` (visão geral, pisada, trilha, volta de pé, calmaria × vento).

## Gatilhos
- Se a GPU passar de ~2 ms no mapa real: baixar `DENSIDADE` (0,8) ou `DIST_FIM`/`dist_*` do shader; se ainda pesar, plantar só nas seções a ≤ 4 do jogador (hoje todas as carregadas ganham buffer: ~20 MB).
- Se mais de 16 corpos precisarem dobrar a grama, subir `N_CORPOS` (shader e script juntos).
- Se o vento precisar de fontes locais (golpe, tornado), acrescentar um segundo uniform de sopros; hoje o vento é global.

## Limites conhecidos
- Aprovação visual e playtest do dono pendentes (altura dos tufos ~0,3–0,6 m, densidade e cor foram escolhas minhas).
- Terra/areia/neve não ganham grama; só o material grama com o topo exposto. Detalhes (flores, tufos altos) ficam para depois.
- Animais da fauna não dobram a grama (só `player`/`enemy`/`npc`).
