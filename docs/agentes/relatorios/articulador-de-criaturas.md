# Relatório articulador-de-criaturas (22–23/12/2026)

## 1. Pedido e cobertura
"Garantir nos movimentos de todas as criaturas o movimento das articulações"; aparência protegida (repouso idêntico).
Cobertura família a família (juntas e motivo de cada exceção) e lista modelo a modelo: `docs/ARTICULACOES.md`.

## 2. O que mudou
- `src/anim/articulacoes.gd` (novo): corte do membro em nós (humanoides, Chouchou, pardal, gaivota), osso `junta_*` (bichos
  `dawn_animal_*`/`fauna_*`), cotovelo do Gorila-rei no osso existente; cache por malha; LOD e revezamento acima de 32.
- Ganchos: `vida_do_npc.gd` (`VidaDoNpc.instalar`), `arco_de_ilha.gd` (`_modelo`), `buggy_cais/chegada_do_buggy.gd` (`_modelo`),
  `orange_town/arco_do_buggy.gd` (`_cao`), `pets/gaivota.gd` (montagem do visual).
- `tools/medir_articulacoes.py` (inventário) e `tools/dev_tests/test_articulacoes.gd`.

## 3. Provas
- `testar.sh test_articulacoes`: 2704 verificações, falhas=0 (cópia do log: `articulador-test_articulacoes.log`).
- Repouso idêntico (posição, UV, cor, material, área) com e sem juntas, com controle "dobrado acusa diferença" (amostra em
  `test_articulacoes`); os 141 modelos cortados: `test_repouso_de_todos`, 141/0. Doll: nada instalado, triângulos iguais.
- Lista fechada (✔ ou exceção com motivo): `docs/ARTICULACOES.md`. Doll, Tashigi, pelicano (os dois) e chefe da arena medidos.
- Falha sem a mudança: `articulador-negativo-gancho.log` e `articulador-negativo-semjuntas.log`.
- Custo só das juntas, 80 humanoides headless: 532 µs/quadro. A soma com a constante do animador foi RETIRADA do teste;
  o total dos dois se mede com `tools/dev_tests/medir_custo_npcs.sh` (não rodado por mim; 1 ms no jogo NÃO VERIFICADO).

## 4. Decisões
- Dobradiça na face de fora (sem fresta, sem skinning nos humanoides); clipes, hitbox, velocidade e dano intactos.
- Braço solto fica reto em repouso (o repouso dobrado foi retirado por causa da aparência protegida).
- Tampas do corte só visíveis com a junta dobrada; metade de baixo afina 1% só dobrada (evita briga de profundidade).
- Morgan: as arestas soltas eram lascas de 1–3 mm em enfeites fundidas pelo arredondamento de 1 mm da medição; o teste ignora < 5 mm.
- Alvida: braços desenhados na horizontal com pai girado 90°; o corte agora usa os eixos do corpo (antes cortaria ao comprido).
- Mais de 32 criaturas: cada junta atualiza em quadros alternados.

## 5. NÃO VERIFICADO / não feito
- Falta playtest: aparência das dobras (joelho/cotovelo quadrados, cruzamento das metades, enfeites cortados ao meio), amplitude
  e revezamento; nada foi visto em tela. Custo de GPU (mais malhas por criatura) não medido.
- Atores `mp_*`: caixa branca, sem membros. Cotovelo da Tashigi parado ao andar (guarda da espada). Dummies da arena: mesmo rig, não medidos na cena.
- `mordu` (esqueleto sem clipe, sem uso achado), peixes/serpente/`worm` (sem membros).

## 6. Pedidos a outros agentes
- testador-qa: regressão ampla (arcos, East Blue, animais, convidado do co-op).
- desempenho-e-rede: medir GPU/draw calls com multidão e conferir as juntas no convidado em duas máquinas.

**Custo somado, medido no jogo (sessão principal, 23/12):** vida + juntas + golpes com 80 NPCs perto = 0,84 a 0,92 ms por quadro (teto 1 ms); prova em `docs/agentes/provas/custo_80_npcs_23-12.txt`.
