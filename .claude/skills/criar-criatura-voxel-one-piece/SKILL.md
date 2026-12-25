---
name: criar-criatura-voxel-one-piece
description: Modelar, trocar e animar o corpo de inimigos, chefes, NPCs e animais voxel do SKILLS ONE PIECE (Blender em segundo plano, GLB, clipes, juntas, idle, dor, morte, arma na mão). Use para "caixa branca", "modelo do chefe", "o personagem está duro", "joelho não dobra", "animação de andar feia", "arma não aparece na mão", "tamanho errado", "pés enterrados". Não use para golpe de fruta (construir-skill-one-piece) nem para a lógica do dano (reacao-a-dano-one-piece).
---

# Corpo e animação de criaturas

## Antes de tocar: pode mudar a aparência?
Regra do dono (22/12/2026): qualquer arte já está aprovada, **exceto** malha, textura, cor, proporção e roupa dos inimigos alterados desde 01/12/2026: `pi_*` antigos, `sop_alvida_boss`, `dawn_animal_*` e `fauna_*`. Quem está em caixa branca pode ser feito à vontade. Movimento é livre em todos, desde que em repouso o modelo protegido fique idêntico. Na dúvida, veja a data do `.glb`.

## Qual caminho
| Quero | Caminho |
|---|---|
| Humanoide novo ou saindo da caixa branca | `docs/MODELOS_DE_CHEFES.md` (passo a passo completo) |
| Bicho quadrúpede ou híbrido | `tools/blender/bichos_raros.py` ou `feras_raras.py`, sobre o molde `animais_dawn.py` |
| Joelho, cotovelo, pata, asa | `src/anim/articulacoes.gd` e `docs/ARTICULACOES.md` |
| Respiração, inclinação, peso, queda | `src/anim/vida_do_npc.gd` e `docs/ANIMACAO_NPCS.md` |

## Humanoide, em resumo
1. Confira o visual em fonte pública e olhe os golpes dele em `golpes_de_chefe.gd`: `prep` e `clipe` dizem o que precisa estar na mão.
2. Copie um `tools/blender/*_visual.py` curto (`mr_1_visual.py`). Frente = −Y, mão direita = −X, pés em z = 0. Os grupos de corpo têm nomes obrigatórios.
3. `blender -b -P tools/blender/<id>_visual.py` gera `mapas/modelos/pi_<id>_ref.glb` com os mesmos nós e clipes dos outros.
4. Faça a prancha com `prancha_de_chefe.py` ao lado de um modelo pronto e **olhe a imagem**. Corrija até o nível do vizinho.
5. Ligue em `SUBSTITUTOS` de `src/historia/east_blue/variantes_de_humanoide.gd`; grandes também em `PORTES_PROPRIOS`, gigantes em `ESCALA_PELA_FICHA`.
6. `tools/dev_tests/godot_seguro.sh --import`.

Só Blender em segundo plano (`blender -b`): o Blender aberto na tela é do dono.

## Quem é dono de cada nó
Três sistemas mexem no mesmo corpo e não se atrapalham porque cada um tem o seu nó:

- nó do modelo → `ReacaoDeGolpe` (tranco ao apanhar);
- pivô, a raiz do `.glb` → `VidaDoNpc` (respiração, inclinação, queda);
- ossos e membros → `AnimationPlayer`; as juntas cortadas → `Articulacoes`.

Dois sistemas no mesmo nó causam tremor ou pose travada. Corpo novo: `VidaDoNpc.instalar(corpo, modelo)`, e `VidaDoNpc.queda(...)` antes de liberar na morte.

## Qualidade do movimento
- Todo golpe tem preparação, contato e volta. O contato visual cai no mesmo quadro do dano.
- Andar: o pé de apoio não desliza. O ritmo do clipe acompanha a velocidade real.
- Grupo de iguais não se move em uníssono: fase por instância.
- Preso, petrificado ou invisível fica em repouso.
- Longe da câmera anima menos (18 m e 40 m). Corpo novo respeita essa economia.

## Armadilhas
- O tamanho no jogo vem da ficha, não do arquivo. Chapéu e lança contam na altura e encolhem o corpo.
- Faces no mesmo plano piscam: afaste alguns milímetros.
- Clipe tirado de outro esqueleto pode jogar um membro para longe; meça a posição dos nós no clipe. `fly_front` e `fly_back` jogam as pernas 6250 m para baixo nos `pi_*`.
- Um modelo pode estar no catálogo sem o arquivo existir. Confira o `.glb`.

## Provar
```bash
tools/dev_tests/testar.sh test_modelos_de_chefes test_articulacoes test_animacao_npcs test_sem_caixa_branca test_compila
```
Modelo ou `articulacoes.gd` mudou: rode também `test_repouso_de_todos`. Movimento novo muda custo: use medir-desempenho-one-piece. Aparência final só o dono aprova.
