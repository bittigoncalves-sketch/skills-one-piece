# Cabo Gêmeo — 10ª parada, a porta da Grand Line (11/12/2026)

Mangá cap. 101–105: a Reverse Mountain, o Crocus, a Laboon, os caçadores de baleia e o Log Pose.

## Decisões
- Ilha em anexo (`mapas/historia/cabo_gemeo.json`, centro 5900, 1200), `mar: grand_line`, liberada por `a_tempestade`.
- A Reverse Mountain é só paisagem (além da borda norte); a travessia subindo o canal NÃO é jogável. Motivo: exige barco e
  corrente, que o jogo não tem. GATILHO: Going Merry virar barco do jogador → fazer a travessia.
- A Laboon é posta pelo arco (não é peça do mapa), para trocar a lisa pela pintada depois da promessa. Sem colisão.
- Miss Wednesday não entrou como inimiga (o jogo não tem o modelo); a luta é Mr. 9 + 2 agentes.

## Feito
- `tools/mapa_ilha/gerar_ilha_cabo_gemeo.gd`, `src/historia/cabo_gemeo/arco_do_cabo_gemeo.gd` (4 missões).
- `tools/blender/construcoes_cabo.py`: farol, Laboon (2 pinturas), paredão (folhas R1–R2 em `art_src/references/reverse_codex/`).
- NPC Crocus. Teste `test_cabo_gemeo_arco.gd` (24/24); fotos `run_captura_cabo_gemeo.sh`.

## O que falta
- Playtest (nível 19; vida do Mr. 9 ×3).
- Modelos próprios de Crocus, Miss Wednesday e Mr. 9 (folhas R3).
- Próxima parada: Whiskey Peak (11ª) — a agulha do Log Pose já aponta para lá na cena final.
