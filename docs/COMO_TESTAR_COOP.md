# Como testar o co-op do Modo História em duas máquinas (30/11/2026)

**Anfitrião (máquina A)**
1. Abra o jogo → aba inicial → **CRIAR SERVIDOR** → botão **📜 NA HISTÓRIA**. O jogo mostra o ID da sala (o ID codifica o IP).
2. Redes diferentes (casa x casa): libere/encaminhe a porta **UDP 24565** no roteador da máquina A (ou use uma VPN de jogos/Tailscale e passe o IP dela). Na mesma rede local não precisa.

**Convidado (máquina B)**
1. Abra o jogo → **ENTRAR** → digite o ID da sala (ou o IP do anfitrião).
2. Ele cai na cena do convidado (o mapa carrega por ilhas; leva ~10 s). O progresso do convidado (XP, nível, golpes) fica no PC dele em `user://coop_convidado.json`.

**O que testar e me contar**
- Atraso: o clique do convidado (golpe básico) demora a mostrar o efeito? Os inimigos "teleportam"?
- Convidado com fruta: precisa ter uma fruta no próprio save (`prog.fruta_a_equipar()`); Suna, Hie, Magu e Kira foram validadas por sonda (as outras NÃO). Z/X/C/V funcionam? O anfitrião vê o efeito e o dano?
- Animais aparecem com o modelo; o resto das criaturas é cápsula colorida (vermelho = inimigo, verde = NPC).
- Calibragem provisória: dano do golpe do convidado = 12; XP = 2 por golpe e +10 ao derrotar. Está leve, pesado, certo?
- Se travar/desconectar, anote a hora e o que estava fazendo.

**Limites conhecidos:** convidado não tem inventário nem soco direcional; fantoches deslizam sem animação; só 1 convidado foi testado de ponta a ponta (2 entram, mas o 2º não foi exercitado em combate).
Plano técnico e resultados: `docs/MODO_HISTORIA_COOP_PLANO.md`, `tools/rede/README.md`.
