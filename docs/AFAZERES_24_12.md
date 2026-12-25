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
- [x] Relevo e fundo do mar com vértices compactados sem fresta: vídeo 706 → 639 MB, carregamento +0,75 s (`test_malha_compacta`, sem furos).
- [x] Scripts `jogar*.sh` e `servidor.sh` limitam as arenas do alocador: RAM de ~3,9 para 3,4–3,6 GB.
- [x] O anfitrião vê e fere os inimigos de missão do convidado.
- [x] Fim dos ~95 avisos "Node not found" na entrada.
- [x] Convidado aceita e entrega missão conversando (tecla E) e pesca um peixe até o fim.
- [x] Z/X/C/F das frutas iguais no solo e no convidado; corrigidas as técnicas que checavam o chão (Atsu X, Suna Z, Buda, Zushi, era do gelo).

## Aberto
- [ ] Medir e jogar no PC servidor (8 GB). Abrir por `./jogar.sh` ou `./jogar_historia.sh`: aberto pelo editor do Godot o limite de memória não vale.
- [ ] Ainda 3,4–3,6 GB de RAM no modo batata; o maior salto é o relevo das 38 ilhas (~1,2 GB). Próximo passo seria montar o relevo distante só quando a ilha estiver à vista.
- [ ] Os inimigos de missão do convidado só atacam o convidado; crises e vila destruída seguem o anfitrião.
- [ ] Buda, Zushi e era do gelo: corrigidos, sem teste em rede próprio.
- [ ] `net_historia_host_probe`: o soco direcional falhou em 1 de 3 execuções (corrida de tempo entre os processos).
