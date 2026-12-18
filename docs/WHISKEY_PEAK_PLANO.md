# Whiskey Peak — 11ª parada (11/12/2026)

Mangá cap. 106–114: a festa de boas-vindas que é armadilha da Baroque Works; a Vivi se revela.

## Decisões
- Anexo `mapas/historia/whiskey_peak.json`, centro (6700, 1200), `mar: grand_line`, liberada por `o_log_pose` (Cabo Gêmeo).
- Arco `src/historia/whiskey_peak/arco_de_whiskey_peak.gd`: 5 missões (festa → 11 caçadores em 3 levas → Mr. 5 → pedido da Vivi → partida).
- A base `ArcoDeIlha` só conta abate de chefe: os caçadores são contados em `_ao_derrotar` do próprio arco.
- Sem Miss All Sunday / Miss Valentine / Mr. 8 como lutadores (sem modelo no jogo). Igaram e Vivi são NPCs (GLB provisório copiado do Genzo).
- O emblema dos Chapéus de Palha que a folha do Codex pôs no saloon NÃO foi modelado.

## Feito
- `tools/blender/construcoes_whiskey.py`: wp_cacto, wp_saloon, wp_casa, wp_casa_tabua, wp_igreja, wp_mesa (folhas em `art_src/references/whiskey_codex/`).
- `gerar_ilha_whiskey_peak.gd`, registro, decoração, `test_whiskey_peak_arco.gd` (26/26), `run_captura_whiskey_peak.sh`.

## Falta
- Playtest (nível 21; vida do Mr. 5 ×3,5).
- Modelos próprios de Igaram, Vivi, Mr. 5 (folhas W3 existem).
- Lápides dos morros são só no topo.
- Próxima parada: Little Garden (12ª) — a agulha do Log Pose aponta para lá.
