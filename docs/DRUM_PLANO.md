# Drum Island — 13ª parada (11/12/2026)

Mangá cap. 130–154: o reino sem médico, o Castelo de Drum, o Wapol, a Dra. Kureha, a cerejeira do Hiriluk.

## Decisões
- Anexo `mapas/historia/drum.json`, centro (8300, 1200), meia 160. Liberada por `rumo_a_drum` (Little Garden).
- **Motor: solo `neve` (código 9, no fim de `TerrenoDoMapa.SOLOS`)**. Topo do terreno vira o bloco NEVE (`TOPO_NEVE` em
  `relevo_em_blocos.gd`, `CAMADAS` em `gerador_de_relevo.gd`; NEVE entrou em `MATERIAIS_COM_FORMAS`, então tem laje/escada/octantes).
  `RelevoEmBlocos.VERSAO` 5→6 invalida o cache. Teste: blocos_com_forma, grade_voxel, relevo_* ok; `relevo_marinho` falha 3 (já falhava antes).
- Arco `src/historia/drum/arco_de_drum.gd`, 5 missões, todas da Vivi: 6 soldados do Wapol na vila → subir ao castelo →
  Wapol (Mr. 1 como modelo provisório, +2 soldados) → cerejeira do Hiriluk → partida para Alabasta.
- Chopper NÃO entra na tripulação ainda (sem modelo/ficha); a cena da cerejeira só conta a história.

## Feito
- `tools/blender/construcoes_drum.py`: casa de pedra com neve, igreja, Castelo de Drum (rosa, torres azuis), cerejeira em flor (folhas #537 em `art_src/references/drum_codex/`).
- Gerador, decoração (140 pinheiros), arco, fiação, teste `test_drum_arco.gd` 24/24, capturas `run_captura_drum.sh`.

## Falta (gatilhos)
- Laboratório/bandeira do Hiriluk, escada e teleférico do castelo (folhas prontas, sem modelo), poço e lampiões de neve.
- Chopper tripulante; modelos de Wapol, Kureha, Dalton. Playtest (nível 25).
- Próxima parada: Alabasta (14ª).
