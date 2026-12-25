# Water 7 — 17ª parada (esqueleto, 11/12/2026)

Mangá cap. 322–430. Liberada por `rumo_ao_mar_azul` (Skypiea). Estado: jogável com cenário próprio das folhas #544 (praça com fonte, casas azul/rosa, estaleiro com guindastes, estação do trem do mar); `construcoes_water7.py`.

- Anexo `mapas/historia/water7.json`, centro (11500, 1200), meia 170, solo calçada. Arco `ArcoDeWater7`, 5 missões (a_cidade_dos_canais, a_noite_dos_bandidos [chefe + 3 capangas], o_estaleiro, o_trem_do_mar, rumo_a_nova_aventura), dadas por `npc_comida`. Só ambiente e inimigos de catálogo; sem modelar personagens do mangá.
- Testes: `test_water7_arco` 25/25; streaming agora espera 24 ilhas.

## Falta
- Canais: FEITOS (11/12). Gancho novo `_e_canal(l)` no `gerador_de_ilha.gd` (padrão falso, não afeta outras ilhas); em Water 7 duas faixas x=±25 cavam por cima do achatamento das zonas e viram água. Falta: pontes que cruzem os canais (as do modelo da praça ficam a ±25 mas não foram alinhadas em jogo), mais canais e gôndolas.
- Captura feita (`art_src/validation/water7/jogo/`): o chão de calçada ficou escuro e sem canais; ponte do trilho curta (80 m, a folha indica 2.000 m). Playtest pendente.
