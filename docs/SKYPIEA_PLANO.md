# Skypiea — 16ª parada (plano, 11/12/2026)

Mangá cap. 237–302. Liberada por `rumo_ao_ceu` (Jaya). Estado (11/12): esqueleto jogável (gerador, `ArcoDeSkypiea`, 5 missões, fiação; `test_skypiea_arco` 25/25) com cenário próprio a partir das folhas #542 (casas de concha, feijoeiro com plataforma, altar do sino, coluna d'água estática). Pendências: coluna animada (VFX), acesso/colisão da rampa do feijoeiro, nuvem fofa (reabrir solo só se a captura pedir).

## Decisões propostas
- Anexo `mapas/historia/skypiea.json`, centro (10700, 1200), meia ~170, mesmo padrão de `gerar_ilha_<x>.gd` + `ArcoDeIlha`.
- Solo: reutilizar NEVE/AREIA em tom claro só se a folha pedir; nuvem como solo novo exige código de solo (códigos 0–9 esgotados: 6=deserto, 9=neve → decidir se reaproveita "calcada"/"neve" branco ou amplia o formato).
- Missões (5): a_subida_pelo_vento (cena do Knock Up), a_praia_dos_anjos, o_feijoeiro_gigante, o_sino_de_shandora (cena), rumo_ao_mar_azul. Inimigos só por catálogo `mp_*` existente; sem modelar personagens.
- Peças de ambiente: vila de nuvem, feijoeiro, altar dourado com sino, coluna de água (VFX).

## Decisão do solo (11/12)
Nuvem = `SOLO_NEVE` (branco já pronto, com formas), sem mexer no formato de 1 dígito. Se a folha pedir nuvem fofa/azulada, reabrir: gatilho = diferença visível na captura.

## Gatilho
Começar a construir quando as folhas de `art_src/references/skypiea_codex/` chegarem. Antes disso, decidir o solo de nuvem (risco: o formato de solo é 1 dígito).
