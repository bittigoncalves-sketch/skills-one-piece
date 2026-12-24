# THE WORLD e HIEROPHANT GREEN (23/12/2026)

Pedido do dono (lista 3). Os dois vêm como flecha, vendida pelo Dio (1 moeda, preço de teste). Números PROVISÓRIOS até o playtest: `AkumaRegras.GOLPES`.

| Tecla | THE WORLD | HIEROPHANT GREEN |
|---|---|---|
| Clique | Muda! (soco, 4,5 m) | Chicote Esmeralda (6,5 m) |
| Z | Soco Perfurante: o Stand voa até 14 m; paralisa 0,8 s | Emerald Splash: 14 esmeraldas em cone |
| X | Chuva de Facas: 9 facas que fecham no alvo travado (leque sem alvo) | Laço: 3 tentáculos puxam de até 16 m; prende 1,6 s |
| C | MUDA MUDA MUDA: 2,6 s de rajada + soco final; prende | Nó de Tentáculos: área de 5 m; prende 2,5 s |
| V | ZA WARUDO: 22 m, 4 s de tempo parado (chefe 2 s); as facas ferem quando o tempo volta | Barreira de 20 Metros: 12 m de raio, 5 s de esmeraldas; prende |
| F | Passo no Tempo: teleporte de 12 m, às costas do alvo travado | Cipó Esmeralda: puxa o dono até 25 m |
| G | ROLO COMPRESSOR: cai, esmaga e estoura (raio 5) | — |

- **Código:** `src/combat/akumas/golpes/frutas/{the_world,hierophant_green}.gd`; base em `src/combat/akumas/stands/`. Há UM corpo por dono: `guardiao_de_stand.gd` o empresta à técnica e o recebe de volta.
- **Animação:** poses por junta em `stand_voxel.gd:POSES` (11 juntas, com cotovelo e joelho).
- **Modelos:** `python3 -I art_src/stands/gerar_stands.py`; retratos e flechas em `retratos.py` e `flechas.py`. Os GLB saem em `assets/models/stands/`, FORA do git: regerar em máquina nova.
- **Tentáculos:** braço, ruído e sons do pacote Vefects Tentacles (licença: uso no jogo, sem redistribuir), fora do git. Sem o pacote, o golpe usa o nosso `tentaculo.gdshader`.
- **Stand novo:** entra em `ItensDeFruta.STANDS`, `AkumaRegras` (COR, NUMERO, GOLPES), `FrutasDoMod.FRUTAS`, `PerfilDeFrutas`, `_ALIAS_DE_MODELO` e em `AkumaNativa._ready`.
- **Testes:** `SOP_FRUTAS=the_world,hierophant_green` + `test_golpes_proprios`; rede: `SOP_STAND=<id> run_net_coop_reacao.sh stands`; fotos em `art_src/validation/golpes_proprios/`.
- **Limites conhecidos:** no ZA WARUDO param os personagens, não os projéteis já no ar. Falta playtest, som ouvido e medida de FPS.
