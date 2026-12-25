# Inventário de Shells Town

[Processo de construção](PROCESSO.md) · [Como abrir e editar](README.md) · [Planta](previas/planta.png)

A montagem exportada em 20/12/2026 contém **457 ocorrências de 34 modelos**.
Cada linha dá acesso à peça original. A primeira coluna segue o nome usado
em [montagem.json](fonte/montagem.json). A coluna **Entrada** indica a primeira
ocorrência nesse arquivo, contando desde 1. A ordem das demais cópias pode
variar entre níveis da ilha.

As dimensões em metros são os extremos externos de cada modelo individual,
incluindo beirais, mastros e ornamentos. Medi a caixa alinhada aos eixos com
os limites de posição do GLB, reconvertidos à ordem X × Y × Z do Blender.
Os objetos avulsos têm transformações locais de identidade. Valores arredondados
a 1 cm. A escala de cada ocorrência pode mudar na cidade.

**Partes** conta as malhas editáveis de uma peça. **Triângulos** conta a
geometria de uma única ocorrência. O objeto pai não acrescenta triângulos.
O mar animado é exclusivo do arquivo de trabalho e fica fora do inventário.

## Casario · 66 ocorrências

[Prancha de referência](previas/casas_e_arvores.png)

| Modelo | Arquivos | Cópias | Entrada | X × Y × Z (m) | Partes | Triângulos |
|---|---|---:|---:|---|---:|---:|
| `casa_marfim` | [BLEND](pecas/casa_marfim.blend) · [GLB](pecas/casa_marfim.glb) | 7 | 44 | 8,90 × 8,15 × 7,79 | 6 | 1816 |
| `casa_lima` | [BLEND](pecas/casa_lima.blend) · [GLB](pecas/casa_lima.glb) | 10 | 12 | 8,40 × 8,05 × 6,19 | 5 | 1948 |
| `casa_rosa` | [BLEND](pecas/casa_rosa.blend) · [GLB](pecas/casa_rosa.glb) | 7 | 15 | 9,20 × 8,35 × 8,19 | 6 | 2296 |
| `casa_menta` | [BLEND](pecas/casa_menta.blend) · [GLB](pecas/casa_menta.glb) | 11 | 31 | 8,10 × 8,05 × 7,20 | 5 | 1780 |
| `casa_ocre` | [BLEND](pecas/casa_ocre.blend) · [GLB](pecas/casa_ocre.glb) | 3 | 14 | 8,60 × 8,45 × 7,17 | 5 | 2260 |
| `casa_perola` | [BLEND](pecas/casa_perola.blend) · [GLB](pecas/casa_perola.glb) | 11 | 16 | 8,30 × 7,95 × 5,99 | 5 | 1948 |
| `sobrado_celeste` | [BLEND](pecas/sobrado_celeste.blend) · [GLB](pecas/sobrado_celeste.glb) | 10 | 13 | 9,10 × 8,25 × 10,39 | 6 | 2572 |
| `sobrado_palha` | [BLEND](pecas/sobrado_palha.blend) · [GLB](pecas/sobrado_palha.glb) | 5 | 23 | 8,30 × 8,15 × 9,27 | 5 | 3160 |
| `casa_do_cais` | [BLEND](pecas/casa_do_cais.blend) · [GLB](pecas/casa_do_cais.glb) | 2 | 237 | 7,10 × 6,95 × 5,49 | 5 | 1804 |

## Vegetação · 178 ocorrências

[Árvores](previas/casas_e_arvores.png) · [Arbusto](previas/fortaleza_e_costa.png)

| Modelo | Arquivos | Cópias | Entrada | X × Y × Z (m) | Partes | Triângulos |
|---|---|---:|---:|---|---:|---:|
| `arvore_turquesa` | [BLEND](pecas/arvore_turquesa.blend) · [GLB](pecas/arvore_turquesa.glb) | 45 | 156 | 6,78 × 6,84 × 8,76 | 2 | 820 |
| `arvore_esmeralda` | [BLEND](pecas/arvore_esmeralda.blend) · [GLB](pecas/arvore_esmeralda.glb) | 42 | 157 | 6,81 × 7,06 × 8,76 | 2 | 904 |
| `arvore_azul` | [BLEND](pecas/arvore_azul.blend) · [GLB](pecas/arvore_azul.glb) | 49 | 158 | 7,18 × 7,14 × 8,96 | 2 | 988 |
| `arbusto` | [BLEND](pecas/arbusto.blend) · [GLB](pecas/arbusto.glb) | 42 | 22 | 3,53 × 2,96 × 2,03 | 1 | 196 |

## Fortaleza · 41 ocorrências

[Prancha de referência](previas/fortaleza_e_costa.png)

| Modelo | Arquivos | Cópias | Entrada | X × Y × Z (m) | Partes | Triângulos |
|---|---|---:|---:|---|---:|---:|
| `torre_principal` | [BLEND](pecas/torre_principal.blend) · [GLB](pecas/torre_principal.glb) | 1 | 107 | 39,90 × 39,95 × 45,36 | 14 | 24532 |
| `torre_leste` | [BLEND](pecas/torre_leste.blend) · [GLB](pecas/torre_leste.glb) | 1 | 108 | 25,70 × 25,75 × 27,32 | 12 | 16216 |
| `quartel` | [BLEND](pecas/quartel.blend) · [GLB](pecas/quartel.glb) | 2 | 121 | 18,70 × 10,95 × 13,85 | 4 | 1948 |
| `guarita` | [BLEND](pecas/guarita.blend) · [GLB](pecas/guarita.glb) | 2 | 122 | 7,70 × 7,95 × 13,55 | 4 | 1108 |
| `muralha` | [BLEND](pecas/muralha.blend) · [GLB](pecas/muralha.glb) | 26 | 110 | 10,00 × 3,10 × 6,38 | 1 | 576 |
| `bastiao` | [BLEND](pecas/bastiao.blend) · [GLB](pecas/bastiao.glb) | 6 | 115 | 8,05 × 8,05 × 14,77 | 2 | 308 |
| `portal` | [BLEND](pecas/portal.blend) · [GLB](pecas/portal.glb) | 1 | 109 | 11,32 × 4,54 × 7,03 | 1 | 296 |
| `mastro_costeiro` | [BLEND](pecas/mastro_costeiro.blend) · [GLB](pecas/mastro_costeiro.glb) | 2 | 337 | 4,24 × 1,40 × 6,66 | 2 | 172 |

## Costa · 140 ocorrências

[Prancha de referência](previas/fortaleza_e_costa.png)

| Modelo | Arquivos | Cópias | Entrada | X × Y × Z (m) | Partes | Triângulos |
|---|---|---:|---:|---|---:|---:|
| `batel` | [BLEND](pecas/batel.blend) · [GLB](pecas/batel.glb) | 1 | 376 | 6,00 × 6,47 × 10,42 | 5 | 672 |
| `rochedo` | [BLEND](pecas/rochedo.blend) · [GLB](pecas/rochedo.glb) | 139 | 240 | 7,68 × 6,12 × 3,20 | 1 | 112 |

## Vias · 24 ocorrências

[Escadas laterais](previas/terreno_e_escadas.png) · [Escada reta](previas/fortaleza_e_costa.png)

| Modelo | Arquivos | Cópias | Entrada | X × Y × Z (m) | Partes | Triângulos |
|---|---|---:|---:|---|---:|---:|
| `escada_reta` | [BLEND](pecas/escada_reta.blend) · [GLB](pecas/escada_reta.glb) | 7 | 25 | 5,30 × 10,69 × 5,65 | 1 | 936 |
| `escada_oeste` | [BLEND](pecas/escada_oeste.blend) · [GLB](pecas/escada_oeste.glb) | 8 | 9 | 8,99 × 10,69 × 5,65 | 1 | 936 |
| `escada_leste` | [BLEND](pecas/escada_leste.blend) · [GLB](pecas/escada_leste.glb) | 9 | 10 | 8,99 × 10,69 × 5,65 | 1 | 936 |

## Relevo · 8 ocorrências

[Prancha de referência](previas/terreno_e_escadas.png)

| Modelo | Arquivos | Cópias | Entrada | X × Y × Z (m) | Partes | Triângulos |
|---|---|---:|---:|---|---:|---:|
| `patamar_00` | [BLEND](pecas/patamar_00.blend) · [GLB](pecas/patamar_00.glb) | 1 | 1 | 219,97 × 164,17 × 7,40 | 3 | 11180 |
| `patamar_01` | [BLEND](pecas/patamar_01.blend) · [GLB](pecas/patamar_01.glb) | 1 | 2 | 205,13 × 149,45 × 5,96 | 4 | 13088 |
| `patamar_02` | [BLEND](pecas/patamar_02.blend) · [GLB](pecas/patamar_02.glb) | 1 | 3 | 189,59 × 133,41 × 5,96 | 4 | 12184 |
| `patamar_03` | [BLEND](pecas/patamar_03.blend) · [GLB](pecas/patamar_03.glb) | 1 | 4 | 178,14 × 118,52 × 5,95 | 4 | 11196 |
| `patamar_04` | [BLEND](pecas/patamar_04.blend) · [GLB](pecas/patamar_04.glb) | 1 | 5 | 169,65 × 104,35 × 5,96 | 4 | 10484 |
| `patamar_05` | [BLEND](pecas/patamar_05.blend) · [GLB](pecas/patamar_05.glb) | 1 | 6 | 161,66 × 88,72 × 5,95 | 4 | 9892 |
| `patamar_06` | [BLEND](pecas/patamar_06.blend) · [GLB](pecas/patamar_06.glb) | 1 | 7 | 149,73 × 73,94 × 5,92 | 4 | 9056 |
| `patamar_07` | [BLEND](pecas/patamar_07.blend) · [GLB](pecas/patamar_07.glb) | 1 | 8 | 138,94 × 59,36 × 5,90 | 4 | 8700 |
