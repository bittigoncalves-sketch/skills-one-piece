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

## Atualização 12/12 (noite): vento contínuo, mais grama, grama distante
- **Vento instável (corrigido):** a fase da rajada era `dot(posição_no_mundo, direção)` e a direção derivava no tempo; longe da origem (x≈150) qualquer giro deslocava a fase em (distância × giro) → a rajada acelerava. Agora a frente de onda tem direção FIXA (`VentoDaGrama.onda()`), fase linear no tempo e duas harmônicas na mesma velocidade (`grama_vento.gdshaderinc`: λ≈7 m e 3,2 m; ≈1,7 m/s); só a inclinação deriva (±0,25 rad, ~3 min) e a força respira (~50 s, 0,8–1,0 do padrão 0,5). O desvio por tufo caiu para ±0,5 rad.
- **Mais grama:** `DENSIDADE` 0,8 → 1,4 tufos por octante (≈ 7/m²); tufos 3D vão até 40 m (antes 38).
- **Grama distante (LOD 2D):** cartões cruzados (`grama_longe.gdshader`, lâminas por ALPHA_SCISSOR procedural, sem textura) em outro MultiMesh por seção (`GramaLonge`): ≈ 1,5 cartões/m², crescem de 24 a 38 m (enquanto os tufos encolhem) e somem entre 98 e 114 m. Buffer de cartões ≈ 21% do de tufos por seção; 8 triângulos por cartão.
- Gatilhos novos: se a memória dos buffers passar de ~60 MB, plantar tufos 3D só nas seções ≤ 4 do jogador; se o cartão aparecer "furado" no horizonte, subir `CARTOES` (0,3).
