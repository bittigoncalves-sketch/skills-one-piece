# Checkpoint — 17/12/2026: companheiros, lutadores/atiradores, árvores, grama

Decisões do dono: corpo a corpo = socos e chutes; "árvores anteriores" = modelos antigos que voltavam ao longe.

- Fruta braquiossauro na mochila do save principal (cópia: `progresso.json.bak-braquio-17-12`).
- Aba PETS → COMPANHEIROS, cards reaproveitados (`MenuDeComportamento`); textos quebram linha (mesma largura das outras abas).
- Pirata/marinheiro: só `*_m_ref`/`*_f_ref`; 40 arquivos antigos apagados (no git). Nomes antigos redirecionam (`VariantesDeHumanoide._corpo_retirado`).
- Básicos: 2/3 lutadores (combo soco, soco, chute, com aviso; dano 0,6/0,6/1,0), 1/3 atiradores (mosquete apontado por código, mão esquerda apoiada, laser vermelho; mira 1,1 s, trava nos 0,3 s finais). Marinheiro básico deixou de usar o fuzil do mod.
- Navio: `Tripulacao.MINIMO` = 1.
- Árvores: modelo antigo nunca aparece; além de 96 m vai malha de blocos (até 400 m), depois as copas do `LodDasIlhas`.
- Grama: não nasce nas pegadas das construções (550 no mapa principal; conferido 0 tufos dentro).

## Testes
`test_pacote_17_12` 46/0, variantes 765/0, braquiossauro 24/0, LOD, central de janelas, atiradores do mod, árvore em blocos, grama.

## Falhas que ficaram
- (resolvido na segunda leva) `test_tripulacao`.
- `test_piratas_referencia_recrutamento`: procura malha `PirataRef_head__0`; o corpo atual usa `Remaster_*`.
- `test_inimigos_historia` (2, soco), `test_melee_trava` (precisa de janela), `test_inimigo_lutador` (GLB ausente): sem comparação com o HEAD.

## Não visto em tela
Pose do rifle, laser, cards, árvores ao longe, grama junto às casas, FPS.

## Segunda leva (17/12): braquiossauro, companheiros, navio
- Braquiossauro: andar/correr/salto gerados no esqueleto (`forma_braquiossauro.gd`); 8 sons sintetizados em `assets/audio/braquio/`.
- Companheiros (`tripulantes/companheiros.gd`): 8 classes distintas + pet, até 3 golpes, lealdade, 10% do ouro que entra, compras próprias (refeição, peitoral de ferro), dar/pegar itens e armadura no card, máximo 6 seguindo, resto no convés (protege o casco), caem em vez de morrer (3 s perto reanima; 45 s volta ao navio).
- Pets voltaram a ser permitidos (`PETS_ANTIGOS_ATIVOS = true`, religa também o domador).
- Navio: barra de vida acima; a zero, sai da frota (já era assim).
- Testes: `test_companheiros` 33/0, tripulação, pets, navios, central de janelas ok.
- **Falta:** golpes por classe, lealdade e dano em pets (pets usam o combate próprio; só recebem cair/reanimar, seguir/ficar e a etiqueta); animações próprias por golpe dos humanos; ver em tela; co-op. **Gatilho:** playtest do dono.

## Terceira leva (17/12): escala de dano, pets, animações, rede
- Escala (nível 1→35): técnicas 1→6,1x (igual à vida do inimigo); arma de 20: 23→125. Corrigido: golpe de fruta direto do mod (`McEntidade.hurt`) e aliados/pets não escalavam.
- Aliados e pets: nível do jogador × lealdade × arma (mosquete 1,5; machado 1,4; espada 1,35) × apoio do grupo (`Companheiros.fator_do_aliado`).
- Cada golpe tem clipe próprio do modelo (o `golpear()` antigo não achava clipe nenhum). Corpos sem esses clipes e pets usam o gesto próprio.
- Onda da Yoru disparada sem autor (arena/chefe) continua com dano fixo.
- Rede (2 processos): base, mapa real (host pronto antes do convidado), Suna, Gura, Moku ok. Yami C: 10 falhas; `test_yami_buraco_negro` local também falha (`_centro` liberado) — sondas anteriores ao remake das akumas, não comparado com o HEAD.
- **Companheiros e barra do navio não são replicados ao convidado** (`test_escala_de_dano` 30/0).

## 4ª leva (17/12): bolas, selvagens, porão, perigos do mar, co-op

Feito: bola cúbica em arco (id `pokebola` mantido); Zoro/Nami/Helmeppo/Dadan/Rika selvagens (`captura/personagem_selvagem*.gd`); porão
(`navios/porao_do_navio.gd`); piratas/tsunami/furacão (`mar/perigos_do_mar.gd`); espelho do co-op com navio, companheiros e casco pirata.
Correções: criatura em captura não leva dano (o companheiro a matava); card do médico passou a curar de fato; card da Nami não promete rumo.
Comportamentos escritos: `docs/COMPANHEIROS_COMPORTAMENTOS.md`. Testes: test_selvagens, test_porao, test_perigos_do_mar, rede `navio`.

Visto em capturas (ver abaixo); falta playtest com o dono. Gatilhos: convidado usar porão/capturar ou ver tsunami/furacão → replicar esses sistemas;
reclamação de dificuldade no mar → ajustar as constantes no topo de `perigos_do_mar.gd`.
Regressão final: rede `navio` 6/0 e `base` 22/0; 19 testes passam, exceto `test_encontros_no_mar` (3 falhas do abate da besta, iguais com os
perigos desligados). Gatilho: decidir com o dono se o golpe único do teste deve matar a besta, que tem vida em 10 barras.

Capturas (`tools/dev_tests/captura_navio_base.gd`, weston headless): corrigidos vida do navio ilegível e baixa, tsunami e furacão apagados pelo
passe de contorno (material transparente some — usar opaco), nomes das frutas no porão. Teste do mar atualizado para as 10 barras.
