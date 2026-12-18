# Checkpoint — identidade visual das frutas do Mine Piece (12/12/2026)

Meta do dono (/goal): frutas importadas do Mine Piece sem identidade visual própria e ainda não "operadas" passam a ter mecânica funcionando e identidade do Skills One Piece, com o Codex (imagens/relatório) e o Claude (código).
Respostas do dono: **1º lote = Zoans**; "identidade visual" = **VFX + ícone + cor/som por fruta** (sem modelos 3D de forma Zoan).
Relatório do Codex: `docs/RELATORIO_CODEX_IDENTIDADE_FRUTAS.md` (direções, lotes, riscos).

## Como se faz uma fruta (molde nativo, `src/combat/akumas/`)
`AkumaRegras` (FRUTAS, COR, NUMERO, GOLPES Z/X/C/V: investida | projetil | campo | pulsos) + `AkumaFormas` (silhueta própria de projétil/campo) + `AkumaEfeito` (`_tom` do som e a lista de formas) → o `ControladorFrutaDoMod` instancia `AkumaNativa` sozinho (`AkumaRegras.contem`). Teste: `test_akumas_nativas` itera `FRUTAS`. Fotos: `tools/dev_tests/run_captura_kits_akuma.sh [fruta ...]` → `art_src/validation/identidade_frutas/`.

## Estado
| Lote | Frutas | Estado |
|---|---|---|
| já nativas antes | Yami, Mori, Riki, Pika, Mero, Inu Wolf, Inu Okuchi; Magu, Suna, Mera, Hie, Moku, Gura, Goro, Kira, Ushi | feitas |
| 1 (Zoans) | Neko Leopard, Neko Sabertiger, Uo Uo Seiryu | feito 12/12 (VFX por código; 12 fotos) |
| 2 (Zoans) | Ryu Ryu Brachiosaurus, Pachycephalosaurus, Pteranodon | feito 12/12 (C/V do Ptera autorais) |
| pendente | Hito Daibutsu (tem `FlorDeBuda` próprio no controlador: integrar antes), Tori Tori Phoenix (ausente de `tecnicas_do_mod.json`: confirmar alias) | — |
| 3a (paramécias simples) | Aro, Supa, Batto, Imu | feito 12/12 (kits nativos; paletas das folhas do Codex `art_src/codex_frutas/<id>/`) |
| 3b — só pele visual | Kiro (peso), Horo (fantasmas/Kumacy), Soru (almas/raio), Bisu (aliados), Kage (sombra), Uta (invocação/barreira), Zushi (gravidade, K/L) | PENDENTE: recomendação do Codex = **preservar a mecânica original** e trocar só a apresentação (VFX/cor/som); não converter em dano genérico. Folhas de Kiro/Horo/Soru já entregues |

Números dos golpes são PROVISÓRIOS (playtest). Os kits nativos têm 4 teclas Z/X/C/V (regra do dono de 06/12); teclas B/N/K/L do mod ficam só no fluxo cru das frutas que ainda não foram refeitas.
Testes: `test_akumas_nativas` (suíte completa passa de ~4 min; use `SOP_FRUTAS="a,b"` para rodar só algumas) lote 1+2 342/0, lote 3a 152/0; `test_controlador_fruta_do_mod` 31/31; `test_frutas_no_inventario` 23/23; `test_logias_do_mod_paralelas` 8/8.
Falta: aprovação visual e playtest do dono; ícones (`tools/akuma_no_mi/tratar_icones.py` já cobre os 44); imagens do Codex para refinar as silhuetas procedurais (gatilho de `AkumaFormas`: trocar por `AkumaVisual.modelo` só nas aprovadas).

## Verificação das mecânicas únicas (12/12/2026, 3b)
`varredura_frutas_do_mod` + `sonda_golpe_da_fruta` (um golpe por processo) em Kiro, Horo, Soru, Bisu, Kage, Uta, Zushi, Hito: todos os golpes **começam**, exceto os bloqueados por custo > energia máxima 600 (Kage V "Shadow's Asgard" 1000; Zushi B "Meteor" 1250: abrem com nível) e os que têm controlador próprio fora do mapa de teclas da sonda (Zushi K/L → `test_zushi_fujitora` 23/0; Hito X "Flor de Buda" → `test_flor_de_buda` 33/0; Hito → `test_buda_transformacao` 30/0).
Pele visual aplicada na camada `PoderDaFruta` (cor da carga/impacto + forma da onda) com as paletas das folhas do Codex: Kiro, Horo, Soru, Hito e os 10 kits nativos. Falta: Bisu, Kage, Uta, Zushi (folhas do Codex em preparação) e substituição de VFX específicos do mod por arte autoral onde o dono aprovar.

## Bisu, Kage, Uta, Zushi (12/12, sem folha do Codex — limite dele esgotado)
Pele provisória própria em `PoderDaFruta` (paleta + forma da onda): Bisu biscoito-dourado/quadrado, Kage roxo-sombra/triângulo, Uta rosa/círculo, Zushi violeta/círculo. Mecânica original preservada. Trocar pelas paletas das folhas quando o Codex entregar. Phoenix: revisão pendente.

## Golpes próprios (13/12/2026) — substitui o molde investida/projétil/campo/pulsos nas 10 frutas de 12/12
Ficha: `docs/frutas/GOLPES_PROPRIOS.md`; plano do Codex: `docs/PLANO_MECANICAS_FRUTAS_CODEX.md`. Vale para essas dez o conjunto de teclas do mod (inclui B e N); a regra "4 teclas Z/X/C/V" acima não se aplica a elas. Retomar pelo teste `tools/dev_tests/test_golpes_proprios.gd`.
