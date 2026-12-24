# Afazeres — 2026-12-24 (co-op e desempenho no segundo PC)

## Feito (falta conferir no outro PC)
- [x] Distância de renderização no menu ESC.
- [x] Modo "PC batata" mais leve.
- [x] Botão "Configurações de otimização" (nuvens, sombras, textura, sol e lua, mar e barcos, vento, estrelas).
- [x] HUD e menus na tela do convidado.
- [x] Stands num clone: `tools/preparar_stands.sh` gera os modelos (o OCEAN MAN pede `python3-numpy` e `python3-pil`).

## Aberto
- [ ] **Servidor em LAN não está indo** (relatado pelo dono). Visto no PC principal em 24/12: 6 s escutando e nenhuma
  sala anunciada. Causa ainda não investigada. Conferir: firewall nos dois PCs (UDP 24565 e 24566), se os dois estão
  na mesma sub-rede, se a sala estava aberta e se entrar pelo IP funciona.
- [ ] Medir o desempenho no PC servidor (8 GB). Só foi medido no PC principal (RTX 3050).
- [ ] Otimizações candidatas, ainda não testadas: memória de textura (~880 MB de vídeo, pede mudar a importação) e
  custo de CPU/física por quadro (cerca de 49 mil nós na cena).
- [ ] No convidado, pontos de status gastos no menu M não são gravados nem chegam ao anfitrião.
