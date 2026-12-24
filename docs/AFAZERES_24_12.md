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
- [x] Espelho de entidades otimizado: convidado de 16 para ~34 FPS no PC principal (720p, mesma máquina que o anfitrião).
- [x] Teste automatizado não grava mais no save real (apagou a campanha do dono em 24/12; cópia em `progresso.json.bak-apagado-por-teste-24-12`).
- [x] Convidado com vida, energia, dash e fruta da própria ficha; água; vida dos inimigos e chefes; energia e recarga cobradas dele.

## Aberto
- [ ] Log do convidado: ~95 linhas "Node not found EspelhoDeEntidades" enquanto a cena troca (o anfitrião transmite antes; sem efeito visto).
- [ ] Medir o desempenho no PC servidor (8 GB). Só foi medido no PC principal (RTX 3050).
- [ ] Otimizações candidatas, ainda não testadas: memória de textura (~880 MB de vídeo, pede mudar a importação) e
  custo de CPU/física por quadro (cerca de 49 mil nós na cena).
- [ ] Só Suna, Silver Chariot, soco direcional e leme foram testados em rede; espada (T), guarda e as outras frutas não.
- [ ] No convidado falta conferir jogando: completar uma missão do começo ao fim, baús, pesca, montaria, canhões no leme.
- [ ] Inimigos das missões do convidado existem só no PC dele (o anfitrião não os vê); crises e vila destruída seguem o anfitrião.
