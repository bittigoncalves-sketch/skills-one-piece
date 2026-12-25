---
name: reacao-a-dano-one-piece
description: Regras de receber dano, paralisia, prisão, empurrão, piscada vermelha, interrupção de golpe e imunidade de NPCs, chefes e jogador no SKILLS ONE PIECE. Use para "o inimigo não reage", "ataca enquanto apanha", "chefe preso para sempre", "não fica preso", "não pisca vermelho", "empurrão não funciona", "stun", "congelar", ou ao criar qualquer golpe que prenda, congele, derrube ou empurre.
---

# Reação a dano e controle

Há dois sistemas, e confundi-los é a origem da maioria dos defeitos.

| | Paralisia por dano | Prisão |
|---|---|---|
| Classe | `ReacaoDeGolpe` (`src/combat/reacao_de_golpe.gd`) | `PresoNoCombo` (`src/combat/preso_no_combo.gd`) |
| Quando | Todo golpe recebido | Técnica que segura o alvo |
| Age, usa item ou técnica? | Não | Não |
| Empurrão move o alvo? | **Sim** | **Não** |
| Golpe em preparo | Comum perde; chefe **pausa e retoma** | Cancela |
| Checar com | `ReacaoDeGolpe.paralisado(no)` | `PresoNoCombo.preso(no)` |

O jogador tem o próprio caminho: `RecepcaoDeDano`. Gelo usa a meta `is_frozen` (`IceFX.congelar`); fumaça e Gura usam `ImobilizacaoMinePiece.aplicar`.

## Regras do dono
- Todo NPC ferido pisca vermelho, reage no corpo e fica paralisado durante a recepção: sem mover, sem técnica, sem item.
- Chefe trava 0,25 s e fica imune à paralisia por 1,75 s. Sem isso, um combo de clique o prenderia para sempre.
- `ReacaoDeGolpe.paralisar`, pedido por habilidade, vale inteiro também em chefe.
- Um prazo novo nunca encurta o que já valia.
- Nas frutas, `imune_a_prisao` poupa o **chefe**; o **minichefe** pode ser preso.

## Criatura nova que recebe dano
1. No `take_damage`, depois de descontar a vida, chame `ReacaoDeGolpe.ao_ferir(corpo, modelo, de, knockback, hitstun)`. É a única entrada: não pisque nem trave por fora, ou o efeito dobra.
2. Em **cada** laço que decide ou executa ação (cérebro, executor, atirador, desvio), pare se `paralisado`, `preso` ou congelado. Um `_physics_process` esquecido é o motivo clássico de "ataca enquanto apanha".
   Quem tem cérebro próprio que roda **antes** da física do bicho (Gorila-rei, Javali-Rei, feras, Harpia) precisa da checagem antes dele: em 23/12/2026 todos esses continuavam batendo presos.
   Gelo e `ImobilizacaoMinePiece` desligam a física inteira do corpo e por isso já valiam; `PresoNoCombo` depende de cada corpo consultar.
3. Se o golpe em preparo precisa ser cortado, implemente `ao_paralisar(segundos)` e `interromper(segundos)`.
4. Preso ou ferido no ar: quem voa (`FichaDeAnimal.voa`) fica parado; os outros caem. O gesto pausa junto com o vermelho.
5. Ao cancelar, apague o aviso vermelho, solte a gravidade e devolva a velocidade da animação.

## Golpe novo que prende
- Fruta: `prender(alvo, seg)` do golpe base. Ele já trata chefe, imunidade depois do controle e soltura.
- Fora de fruta: `PresoNoCombo.prender`. Solte com `liberar` se o golpe for interrompido: prisão sem dono é inimigo congelado no mapa.
- Só o servidor prende. A imagem vale para todos.
- `PresoNoCombo` conta **quadros de física**; `_interrompido_ate_ms` conta milissegundos. Não misture os relógios.

## Investigar "não fica preso"
Siga nesta ordem e meça cada passo antes de mexer: o golpe acertou? `prender` foi chamado ou devolveu `false`? O alvo é tratado como chefe? Está na imunidade do controle anterior? A meta foi gravada e apagada antes da hora? A meta vale, mas algum laço não a consulta? O alvo se teleportou ou esquivou antes do contato (Doll, Tashigi)? Teste separado: chamar `PresoNoCombo.prender` direto diz se o problema é do golpe ou da criatura.

## Provar
```bash
tools/dev_tests/testar.sh test_paralisia_npcs test_reacao_de_golpe test_reacao_de_dano_inimigo test_luta_empurrao_paralisia test_imobilizacao test_prisao_de_criaturas test_compila
SOP_LOG=<scratchpad>/reacao bash tools/dev_tests/run_net_coop_reacao.sh reacao
```
Teste em comum, minichefe e chefe, com controle sem prisão. Meça metros andados e vida do jogador, não só a meta.
