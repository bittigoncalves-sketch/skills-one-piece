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
- [x] Relevo com vértices compactados sem fresta: vídeo 706 → 641 MB (no fundo do mar o ganho era de ~2 MB, ficou sem) (`test_malha_compacta`, sem furos).
- [x] Scripts `jogar*.sh` e `servidor.sh` limitam as arenas do alocador: RAM de ~3,9 para 3,4–3,6 GB.
- [x] O anfitrião vê e fere os inimigos de missão do convidado.
- [x] Fim dos ~95 avisos "Node not found" na entrada.
- [x] Convidado aceita e entrega missão conversando (tecla E) e pesca um peixe até o fim.
- [x] Z/X/C/F das frutas iguais no solo e no convidado; corrigidas as técnicas que checavam o chão (Atsu X, Suna Z, Buda, Zushi, era do gelo).
- [x] Relevo calculado em lotes de 4 ilhas: RAM no modo batata 3,9 → 3,2 GB e carregamento do relevo 8,4 → 6,6 s.
- [x] Zushi (K e L) testada em rede; a era do gelo reconhece o convidado no chão. A Flor de Buda não existe no jogo desde o kit nativo (23/12).
- [x] Falha intermitente da sonda do soco: o convidado saía antes da checagem do anfitrião; 4 de 4 depois do ajuste.

## Aberto
- [ ] **Medir e jogar no PC servidor (8 GB)** — único item que depende daquela máquina. Com o jogo aberto: `ps aux --sort=-rss | head -3`.
- [ ] Os inimigos de missão do convidado só atacam o convidado; crises e vila destruída seguem o anfitrião.
- [ ] `test_flor_de_buda` testa a Flor, que o jogo não usa mais: aposentar ou reescrever.
