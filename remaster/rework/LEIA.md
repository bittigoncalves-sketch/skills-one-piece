# Rework das frutas do Codex — 18/12/2026

Cópia das 12 frutas de `../frutas_12` com os efeitos que, vistos em terceira pessoa, viravam uma linha fina ou um ponto. **Os originais em `../0.1` não foram alterados.**

- Gerador: `fonte/` (cópia do original; saída em `0.1/`, fora do git). Tabela do que mudou: `fonte/ajustes.py`.
- Comparação antes/depois pela câmera de trás: `antes_depois.png`.
- Regerar uma fruta: compilar `fonte/estudio.cpp`, apontar `ESTUDIO` para o binário e rodar, em `fonte/`,
  `blender -b --factory-startup -P gerar.py -- <nome> rapido` e depois `-P costas.py -- <nome>`. Uma por vez.

| Fruta | Técnica | Traço | Peças |
| --- | --- | ---: | ---: |
| Noro | Z · Tiro Noro Noro | 1,9× | 1,1× |
| Noro | C · Marcação | 2,6× | 1,3× |
| Ori | Z · Algemas | 2,0× | 1,35× |
| Ori | C · Correntes | 2,0× | 1,15× |
| Ori | X e V · Gaiola e Prisão | 1,5× | — (mudança discreta) |
| Oto | Z · Onda Sonora | 2,5× | 1,1× |
| Oto | C · Projéteis Musicais | 2,2× | 1,5× |
| Atsu | X · Lâmina Incandescente | 2,2× | — |
| Batto | Z · Mordida | 1,6× | 1,5× |
| Batto | X · Rajada | 1,4× | 1,35× |
| Batto | C · Enxame | 1,5× | 1,9× |
| Susu | X · Corvos | 1,5× | 1,8× |
| Numa | X · Jato | 1,8× | 1,35× |
| Yuki | Z · Rajada de Neve | 1,8× | 1,4× |

Bara, Gasu, Mochi e Shiro não mudaram: usar os GLB de `../0.1`.

## Integração no jogo

**Lote 1 no jogo (18/12/2026): Atsu, Gasu, Susu e Yuki**, 16 técnicas em Z/X/C/F, à venda por 1 moeda (teste).
Detalhes, regras usadas e limitações: `docs/frutas/FRUTAS_CODEX_LOTE_1.md`.

**19/12: a Bara ganhou kit próprio — `docs/frutas/BARA_BARA.md`.**
**Lotes 2 e 3 no jogo (18/12/2026):** Numa, Ori, Oto, Shiro, Bara, Batto, Mochi e Noro — `docs/frutas/FRUTAS_CODEX_LOTE_2_3.md`.
