# Como testar o co-op do Modo História em duas máquinas (30/11/2026; revisto em 23/12/2026)

**Anfitrião (máquina A)**
1. Abra o jogo → aba inicial → **CRIAR SERVIDOR** → botão **📜 NA HISTÓRIA**. O jogo mostra o ID da sala (o ID codifica o IP).
2. Redes diferentes (casa x casa): libere/encaminhe a porta **UDP 24565** no roteador da máquina A (ou use uma VPN de jogos/Tailscale e passe o IP dela). Na mesma rede local não precisa.

**Convidado (máquina B)**
1. Abra o jogo → **ENTRAR** → digite o ID da sala (ou o IP do anfitrião).
2. Ele cai na cena do convidado (o mapa carrega por ilhas; leva ~10 s). O progresso do convidado (XP, nível, golpes) fica no PC dele em `user://coop_convidado.json`.

**O que testar e me contar**
- Atraso: o clique do convidado (golpe básico) demora a mostrar o efeito? Os inimigos "teleportam"?
- Convidado com fruta: precisa ter uma fruta no próprio save (`prog.fruta_a_equipar()`); Suna, Hie, Magu e Kira foram validadas por sonda (as outras NÃO). Z/X/C/V funcionam? O anfitrião vê o efeito e o dano?
- Corpos: inimigos, chefes, NPCs, moradores da Dawn, personagens selvagens, bestas do mar e animais aparecem no convidado com o MESMO corpo do
  anfitrião, andando, golpeando, piscando ao apanhar e caindo ao morrer. Cápsula colorida virou defeito: anote onde foi e o que devia ser.
- Mosquete: quando o atirador mira em VOCÊ (convidado), dá para ver o laser e sair da frente? Ele trava 0,3 s antes do tiro.
- Chefe: o vermelho no chão termina de encher na hora do golpe, mesmo quando alguém fere o chefe no meio (o golpe pausa 0,25 s)? A onda da
  Tashigi aparece? Com atraso de internet de verdade isso ainda não foi medido.
- Entrar numa vila cheia: o convidado monta alguns corpos por quadro; se travar ao chegar, diga em qual ilha.
- Calibragem provisória: dano do golpe do convidado = 12; XP = 2 por golpe e +10 ao derrotar. Está leve, pesado, certo?
- Se travar/desconectar, anote a hora e o que estava fazendo.

**Limites conhecidos:** convidado não tem inventário nem soco direcional; o "?" de missão, a fala dos NPCs, a bala do mosquete e as bolhas da besta
do mar não aparecem para ele (o dano chega); o boneco de treino (F8) anda, mas não mostra os socos; quando o anfitrião vai para outra ilha, os
habitantes da ilha antiga somem também para o convidado que ficou; só 1 convidado foi testado de ponta a ponta (2 entram, mas o 2º não foi exercitado em combate).
Plano técnico e resultados: `docs/MODO_HISTORIA_COOP_PLANO.md`, `tools/rede/README.md`.
