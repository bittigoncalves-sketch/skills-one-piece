# Mar do jogo no Blender (19/12/2026)

Base para montar os desastres naturais e outras cenas de mar.

| Arquivo | O que é |
|---|---|
| `mar_do_jogo.blend` | o mar (Geometry Nodes) e os 5 navios, com as texturas embutidas |
| `navios/*.glb` | cópias dos navios do jogo |
| `medidas.json` | posição de cada navio na água e amostras de onda tiradas do jogo |

## Usar
- Aperte Espaço para animar (30 quadros por segundo, 900 quadros).
- Objeto **Mar do jogo** → aba de modificadores: altura das ondas, velocidade, lado do mar, vértices, largura do raso e a ilha
  (retângulo que liga o raso, a arrebentação e a espuma de praia).
- Para mover um navio, mova o objeto com o nome dele: a origem fica no centro, na linha d'água. Os navios não balançam sozinhos.
- Para um desastre, duplique o objeto do mar ou acrescente nós **depois** do `Set Position`, e o mar original continua intacto.
- Z = 0 é o nível do mar. No jogo ele fica 0,65 m abaixo do chão da ilha. Eixos: Godot (x, y, z) = Blender (x, −z, y).

## Valores do jogo por hora (altura / velocidade)
A altura é o fator × 0,65; a chuva multiplica por até 1,25, com teto de 1,46.

| Hora | 0h | 4h | 6h | 9h | 12h | 16h | 18h | 21h |
|---|---|---|---|---|---|---|---|---|
| Altura (m) | 1,17 | 0,91 | 0,36 | 0,52 | 0,65 | 0,94 | 0,75 | 1,24 |
| Velocidade | 1,2 | 1,1 | 0,8 | 0,9 | 1,0 | 1,12 | 1,05 | 1,25 |

## Refazer (quando o mar ou um navio mudar no jogo)
    godot --headless --path . -s tools/blender/exportar_medidas_do_mar.gd
    for i in remaster/mar/navios/*.glb; do cp "mapas/modelos/$(basename "$i")" "$i"; done
    blender -b --factory-startup -P tools/blender/mar_do_jogo.py

Refazer **sobrescreve** o `.blend`: salve os desastres em outro arquivo.
