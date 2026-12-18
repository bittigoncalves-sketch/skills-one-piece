# Companheiros: comportamentos (17/12/2026)

Até **6** seguem você; os demais ficam no navio (cada vigia tira 5 % do dano no casco, navegador e Nami 10 %, teto 40 %).
Todos: andam soltos em volta (não colam), têm lealdade (0,75 a 1,25 no dano; abaixo de 20 não seguem), ganham 10 % do ouro que você ganha
e compram comida e armadura, caem em vez de morrer (reanime ficando perto 3 s; sem socorro em 45 s voltam feridos ao navio).
Fonte dos números: `src/historia/tripulantes/companheiros.gd` (`CLASSES`).

| Classe | Onde fica | O que faz |
|---|---|---|
| Guerreiro | 4,5 m | Vai à frente; soco, gancho e investida |
| Atirador | 8 m | Atira de longe (até 24 m); coronhada se encostarem |
| Médico | 7 m | Cura o grupo (1,5 %/s) e levanta caídos |
| Músico | 6 m | Grupo bate 15 % mais forte |
| Navegador | 9 m | Começa no navio; protege o casco em dobro |
| Mapas | 8,5 m | +5 % de ouro para o grupo |
| Textos antigos | 7,5 m | Ganha lealdade 50 % mais depressa |
| Domador | 6,5 m | Pets batem 20 % mais forte |
| Pet | 5 m | Morde |

## Personagens capturáveis (selvagens)

Aparecem a até 30 m do lugar onde o personagem mora no mapa, com o nome em amarelo "(selvagem)". Zerar a vida não mata: foge e volta em 5 min.
Capturado, não aparece de novo. Fonte: `src/historia/captura/personagem_selvagem.gd`.

| Personagem | Selvagem | Como companheiro |
|---|---|---|
| Zoro (perto da Rika) | Chama para o duelo quando você chega perto | Espadachim: avança e corta; "Três lâminas" |
| Nami (perto da vila da Nami) | Mantém distância; bate e foge | Bastão e raio; protege o casco em dobro |
| Helmeppo (perto da Rika) | Covarde: atira de longe e corre | Atirador que fica a 11 m |
| Dadan (perto da casa dela) | Só reage se apanhar, e parte para cima | Aguenta pancada: 25 % menos dano |
| Rika (perto da vila dela) | Não luta, passeia e foge | Cozinheira: não luta; cura o grupo |

## Bola de captura
Cubo azul e latão, lançado em arco (segure o botão direito e solte). Com a bola na mão, o grupo poupa alvos abaixo de 35 % de vida.
Quem está dentro da bola não leva dano.

## Navio como base
- **E** ao lado ou a bordo do seu barco abre o **Porão** (54 vagas): guardar e pegar itens, deixar e chamar companheiros.
- Com navio na frota, só se chama companheiro perto dele. Sem navio, de qualquer lugar.
- **O porão afunda junto com o navio.**

## Perigos no mar (pilotando em mar aberto)
| Perigo | Dano no casco | Como responder |
|---|---|---|
| Navio pirata (balas de canhão) | 3,5 % por bala | Afundar (+120 moedas), manobrar ou fugir |
| Tsunami | 30 % de lado, 5 % de proa | Virar a proa (ou popa) para a onda |
| Furacão | 1,2 % por segundo dentro, e puxa | Sair do raio de 28 m |

Médio de um perigo a cada ~110 s, com 45 s de folga; nunca junto de uma besta do mar. Ajustes: `src/historia/mar/perigos_do_mar.gd`.

## Limites conhecidos
- Co-op: o convidado **vê** o navio (com vida) e os companheiros do anfitrião; não usa porão, não captura e não ataca o que é do anfitrião.
- O navio pirata aparece ao convidado com casco e vida.
- Tsunami, furacão e balas de canhão aparecem ao convidado (só o desenho; o dano é no anfitrião).

## Captura ampla e categorias (17/12/2026)
- A bola captura qualquer ser vivo. Ficam de fora chefes, vendedores e personagens de missão (`Regras.pode_capturar`).
- Alvo abaixo do seu nível: +50 % de chance por nível de diferença, até 4× (`ProbabilidadeDeCaptura`).
- Bicho entra como pet: Montaria, Voador, Aquático, Combatente ou Companhia. Gente entra com uma classe (`tripulantes/categorias.gd`).
- O Mestre ferreiro vende armadura de ferro e peças visuais (elmos, kabutos, capacetes, peitorais). As visuais protegem como couro.
- Limite: besta do mar capturada anda em terra como os outros pets. GATILHO: o dono querer pet que nade.
