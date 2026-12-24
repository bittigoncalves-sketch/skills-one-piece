---
name: criar-missao-one-piece
description: Criar ou consertar missões, arcos de história, cenas, falas e consequências do Modo História no SKILLS ONE PIECE. Use para "missão nova", "arco da ilha", "cutscene", "diálogo do NPC", "a missão não completa", "o marcador aponta errado", "recompensa", "salvar a Kaya", "se falhar a missão, a ilha é destruída". Golpes do chefe da missão usam criar-chefe-one-piece; terreno usa criar-ilha-one-piece.
---

# Missão e arco

Três camadas, da mais simples à mais cara. Use a menor que resolve.

| Preciso de | Onde |
|---|---|
| Falar, matar N, juntar, entregar | Só uma entrada em `TABELA` de `src/historia/missoes/missoes.gd` |
| Lugares, levas de inimigos, chefe, cena no local | Um arco que estende `src/historia/arco_de_ilha.gd` |
| Cena com objeto-símbolo próprio | Cena que herda `src/historia/missoes/cena_de_missao.gd` |

A cena de oferta e a de entrega já saem sozinhas para toda missão da tabela (`cenas_de_missao.gd`).

## Entrada na tabela
Obrigatórios em todas: `nome`, `npc`, `alvo`, `meta`, `xp`, `ouro`, `tarefa`, `contador`, `oferta`, `andamento`, `pronta`, `concluida`. Quase sempre: `ilha` e `depois_de`. Opcionais: `premio`, `marcar`, `icone`, `por_evento`, `barco`, `paralela`.

- `alvo` é o **evento** contado por `contar_abate(alvo)`, não o nome do inimigo. Se nada no código emite aquele evento, a missão nunca termina. Procure com `grep -rn '"<alvo>"' src`.
- `depois_de` forma a cadeia. Confira que o anterior existe e que não há volta.
- `por_evento` significa que nenhum NPC oferece: alguém no código precisa iniciá-la.
- XP e moedas seguem as contas de `src/historia/curva_de_xp.gd` (missão = 3 níveis da ilha; opcional = 1). Use balancear-one-piece se fugir disso.
- `tarefa` diz onde ir e o que fazer. `andamento` ajuda quem esqueceu; não repete a oferta.

## Arco
1. Escreva a sequência no topo do arquivo, com capítulo do mangá e o evento que cada missão conta. Molde: `src/historia/syrup_village/arco_do_kuro.gd`.
2. Use o que a base já dá: `nascer` (inimigo de missão), `ponto` e `medir_pontos` (altura real do chão), `tocar` (cena), `_legenda`, `sumir_inimigos`.
3. Ligue em `src/historia/ModoHistoria.gd` como os vizinhos: progressão, HUD, jogador, `ao_derrotar`, `ligar_no_mapa` e `ligar_interagivel`. Faltou uma dessas linhas, o arco existe e nada acontece.
4. Fidelidade: confira o capítulo em fonte aberta. Separe o que é da obra do que é adaptação.

## Casos que quebram missão
- Sair do jogo no meio e voltar. O save guarda o estado; inimigos e cena precisam se refazer.
- Morrer, ou fugir para longe, durante a luta. Os inimigos somem e a missão deve poder recomeçar.
- Matar o alvo antes de aceitar.
- NPC morto, capturado ou recrutado que ainda precisa pagar.
- Modelo ausente: tente carregar uma vez, não a cada quadro.
- Cena que toca com menu aberto ou junto com outra. `CenasDeMissao` já espera a vez; não a contorne.
- Véu preto: mate o tween anterior antes de criar outro, ou a tela fica escura para sempre.

## Consequências de falhar
Regras e perguntas em aberto estão em `docs/PLANO_CONSEQUENCIAS.md`. As respostas da seção 9 são do dono: não implemente uma perda permanente sem elas. Toda consequência precisa ser avisada **antes** da falha, sobreviver ao save e chegar ao convidado. Uma perda que o jogador não podia prever parece defeito.

## Provar
```bash
tools/dev_tests/testar.sh test_cenas_de_missao test_missoes_por_ilha test_conversa_com_npc test_<ilha>_arco test_compila
```
O teste do arco percorre a cadeia inteira, da oferta à recompensa, e cobre salvar e recarregar no meio. No co-op, diga o que o convidado vê: o "?" e as falas ainda não aparecem para ele.
