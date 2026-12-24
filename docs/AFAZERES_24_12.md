# Afazeres — 2026-12-24 (co-op e desempenho no segundo PC)

## Feito (falta conferir no outro PC)
- [x] Distância de renderização no menu ESC.
- [x] Modo "PC batata" mais leve.
- [x] Botão "Configurações de otimização" (nuvens, sombras, textura, sol e lua, mar e barcos, vento, estrelas).
- [x] HUD e menus na tela do convidado.
- [x] Stands num clone: `tools/preparar_stands.sh` gera os modelos (o OCEAN MAN pede `python3-numpy` e `python3-pil`).
- [x] Convidado com soco direcional, espada, guarda e leme (o dano e o barco são decididos no anfitrião); pontos e item na mão são gravados.
- [x] LAN: o dono conseguiu entrar em 24/12.
- [x] Convidado roda o Modo História inteiro (HUD, lojas, conversas, missões, pets, inventário, save próprio); abate de inimigo do anfitrião vale XP e ouro para ele.
- [x] Espelho de entidades otimizado: convidado de 16 para 60 FPS (teto) no PC principal (720p, mesma máquina que o anfitrião).
- [x] Convidado: missões de caça contam com o abate do anfitrião, baú e reputação de chefe, canhões (bala visível nos dois lados), espada no corpo dele no anfitrião.
- [x] Colisão do relevo e fundo do mar de ilhas distantes só são feitos quando o jogador chega a 900 m (-500 MB de RAM, -140 MB de vídeo); 38 ilhas conferidas.
- [x] Teste automatizado não grava mais no save real (apagou a campanha do dono em 24/12; cópia em `progresso.json.bak-apagado-por-teste-24-12`).
- [x] Convidado com vida, energia, dash e fruta da própria ficha; água; vida dos inimigos e chefes; energia e recarga cobradas dele.

## Aberto
- [ ] Jogo ainda usa ~3,5 GB de RAM no modo batata (eram 4,0). Maiores parcelas: relevo em blocos e montagem da ilha inicial. Medir no PC de 8 GB.
- [ ] Compactar os vértices do relevo e do fundo do mar pouparia ~100 MB de vídeo; não foi feito para não abrir frestas entre blocos.
- [ ] Log do convidado: ~95 linhas "Node not found EspelhoDeEntidades" enquanto a cena troca (o anfitrião transmite antes; sem efeito visto).
- [ ] Medir o desempenho no PC servidor (8 GB). Só foi medido no PC principal (RTX 3050).
- [ ] Em rede, a técnica Z cobrou energia em 12 das 18 frutas testadas, igual ao jogo solo (3 ids antigos não equipam; mera, kira e mero não cobram). X, C e F não foram testados.
- [x] Sonda em rede (18/18): o convidado entrega missão, as cenas terminam, o pet sai, ele monta e arremessa a linha.
- [ ] No convidado falta conferir jogando: conversar com o NPC para entregar, puxar um peixe até o fim.
- [ ] Inimigos das missões do convidado existem só no PC dele (o anfitrião não os vê); crises e vila destruída seguem o anfitrião.
