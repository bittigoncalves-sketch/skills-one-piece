# Afazeres — 2026-12-24 (co-op e desempenho no segundo PC)

## Feito (falta conferir no outro PC)
- [x] Distância de renderização no menu ESC.
- [x] Modo "PC batata" mais leve.
- [x] Botão "Configurações de otimização" (nuvens, sombras, textura, sol e lua, mar e barcos, vento, estrelas).
- [x] HUD e menus na tela do convidado.
- [x] Stands num clone: `tools/preparar_stands.sh` gera os modelos (o OCEAN MAN pede `python3-numpy` e `python3-pil`).
- [x] Convidado com soco direcional, espada, guarda e leme (o dano e o barco são decididos no anfitrião); pontos e item na mão são gravados.
- [x] LAN: o dono conseguiu entrar em 24/12.
- [x] Convidado com vida, energia, dash e fruta da própria ficha; água; vida dos inimigos e chefes; energia e recarga cobradas dele.

## Aberto
- [ ] Medir o desempenho no PC servidor (8 GB). Só foi medido no PC principal (RTX 3050).
- [ ] Otimizações candidatas, ainda não testadas: memória de textura (~880 MB de vídeo, pede mudar a importação) e
  custo de CPU/física por quadro (cerca de 49 mil nós na cena).
- [ ] Só Suna, Silver Chariot, soco direcional e leme foram testados em rede; espada (T), guarda e as outras frutas não.
- [ ] No convidado ainda não há: missões, lojas, conversa com NPC, baús, canhões no leme, Liechtenauer replicado no anfitrião.
