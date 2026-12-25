# Vila Syrup — a 6ª ilha da jornada do Luffy (plano de 10/12/2026)

Origem: mesma meta de [[ORANGE_TOWN_PLANO]] (seguir o Modo História na ordem do mangá). Arco dos cap. 23–41 (memória do mangá;
conferir antes de fixar fala ou cena). As escolhas são minhas e podem ser trocadas.

## Arco → jogo
| Missão | Quem dá | O que acontece |
|---|---|---|
| `o_mentiroso` | Usopp (praia) | segui-lo até a casa da Kaya |
| `o_plano_do_mordomo` | Usopp | ouvir Klahadore e Jango na falésia (cena) |
| `a_ladeira` | Usopp | defender a subida da praia: piratas e **Jango**, com o óleo na ladeira |
| `os_gatos_de_guarda` | Merry | **Sham e Buchi** na estrada da mansão |
| `o_capitao_kuro` | Kaya | chefe **Kuro** |
| `o_going_merry` | Merry | o navio é entregue; **Usopp** entra na tripulação; rota do Baratie |

Modelos do mod já existentes: `mp_kuro`, `mp_jango`, `mp_sham`, `mp_buchi`, piratas, `mpe_ship_going_merry`.
Faltam: Usopp, Kaya e Merry (NPCs, via aparência de morador ou folha S5), mansão, casas da vila, falésia (folhas S1–S4).

## Construção
- Gerador `gerar_ilha_syrup.gd`, anexo `mapas/historia/syrup_village.json`, prefixo `sy_`; placa 448 × 448 m a leste de Orange Town
  (conferir os limites do mapa e a folga de mar antes de fixar o centro).
- Arco `arco_do_kuro.gd` sobre `ArcoDeIlha`; desbloqueio `ilha_sexta` (premiar `rumo_a_syrup` + preencher save antigo).
- Fases como em Orange Town: A mapa → B missões/arco/teste → C modelos das folhas do Codex.

## Decisões a confirmar com o dono (não bloqueiam a fase A)
- O Going Merry vira o barco do jogador (substitui o atual) ou fica atracado como cenário? Proposta: vira opção de barco, sem tirar o atual.

## Estado (10/12/2026) — A, B e C (construções) feitas; falta playtest
- **Mapa:** anexo `syrup_village.json`; ladeira esculpida em `gerar_ilha_syrup.gd` (`_altura_extra`: rampa de 9 m entre paredões).
- **Arte própria:** `tools/blender/construcoes_syrup.py` (kit de Orange Town) → mansão, portão, cerca e 3 casas.
- **Arco:** `src/historia/syrup_village/arco_do_kuro.gd`, 6 missões; teste `test_syrup_arco.gd` (38 verificações).
- **Base comum:** `ArcoDeIlha` agora tem os pontos do mapa e aceita luta com dois chefes.

### O que falta
- Playtest: dificuldade (Jango ×3, gatos ×2,5, Kuro ×3,2), três levas, escala da mansão.
- **Usopp não entra na tripulação:** o catálogo não tem corpo animado para ele. Idem Going Merry como barco do jogador (hoje só na cena).
- Personagens (folha S5) usam aparência de morador; o nariz do Usopp e os chifres do Merry pedem acessórios no Blender.
- Casas fechadas (sem interior); mercado e poço ainda são os da Vila Inicial.
- **Personagens (10/12, depois do estado acima):** Usopp e Merry ganharam peças próprias (`tools/blender/syrup_visual.py`: cabelo, nariz,
  bandana com óculos, alças e bolsa; lã, chifres, bigode, jabot). Fotos: `tools/dev_tests/run_captura_npcs.sh ilha_syrup syrup_village npc_usopp npc_merry`. Kaya segue com o catálogo.
