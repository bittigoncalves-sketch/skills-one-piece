# Pedido ao Codex: mecânicas das 10 frutas do remake (13/12/2026)

## O pedido do dono
> "As mecânicas usadas no remake ficaram muito ruins, tornaram-se repetitivas: todas ficaram com investida, projétil, ataque em área e ultimate. Refazer todas, tendo seus efeitos fiéis aos nomes dos ataques das frutas. O Codex fica responsável pelo planejamento dos ataques de alta qualidade: dê as informações e os nomes dos ataques ao Codex e ele deve criar as mecânicas, descrevendo o que cada ataque deve fazer com base no nome e no anime."

Você decide as mecânicas; o Claude implementa e testa. Internet liberada para pesquisar anime/mangá/wiki. Entregue **só o documento** `docs/PLANO_MECANICAS_FRUTAS_CODEX.md` (não edite `src/` nem `tools/`).

## O que está errado hoje
`src/combat/akumas/akuma_efeito.gd` tem 4 tipos (`investida`, `projetil`, `campo`, `pulsos`) e toda fruta do lote usa Z investida / X projétil / C área / V ultimate em área (`akuma_regras.gd`). Só mudam cor, silhueta e número. **A regra antiga "Z investida · X projétil · C área · V ultimate" está revogada para estas frutas.** A tecla não define mais o tipo de golpe: o NOME define.

## Frutas e golpes (nomes originais do mod, com a tecla do mod)
Fonte: `docs/frutas/tecnicas_do_mod.json`. O que o Java de cada um faz (dano, alcance, entidades, sons): `docs/frutas/SKILLS_FRUTAS_DO_MOD_GERADO.md` (há uma seção por fruta; o texto "Objetivo" é inferido, o resto vem do código; alguns procedures foram achados só por aproximação de nome).

| Fruta (id) | Golpes do mod | Nomes inventados hoje no remake (podem ser descartados) |
|---|---|---|
| aro_aro | Z Arrow · X Two-Hit Combo | Flecha Veloz, Combo de Duas Flechadas, Chuva de Flechas, Tempestade de Flechas |
| supa_supa | Z Projectile Slash · X Atomic Spurt · C Sparkling Daisy · V Spar Break | Corte Projétil, Jato Atômico, Margarida Cintilante, Quebra-Giro |
| batto_batto | Z Finger Pistol · X Tempest Kick · C Flying Finger Pistol · V Paper Art: Afterimage · B Forgive Me...♡ | Asa Cortante, Chute Tempestade, Rastro Fantasma, Revoada Noturna |
| imu | Z Devil's Arrow | Flecha do Demônio, Lança do Vazio, Trono Sombrio, Decreto do Vazio |
| neko_neko_leopard | Z Finger Pistol · X Tempest Kick · C Tempest Kick "Victory Bird" · V Hand Pistol · B Six King Gun | Salto do Leopardo, Rankyaku, Pássaro da Vitória, Rajada dos Seis Reis |
| neko_neko_sabertiger | Z Finger Pistol · X Finger Pistol Spots · C Fang Pistol · V Fang Flash | Mordida de Sabre, Manchas do Tigre, Presas Gêmeas, Clarão das Presas |
| uo_uo_seiryu | Z Thunder Bagua · X Vajra Arrow · C Demolition Gust · V Blast Breath · B Conqueror of Three Worlds Ragnaraku · N Ikoku Sovereignty | Bagua do Trovão, Flecha Vajra, Vendaval Demolidor, Sopro Destruidor |
| ryu_ryu_brachiosaurus | Z Brachio Bomber · X Black Coffee Beam · C Brachio Launcher · V Sparking Queen | Bombardeio Brachio, Raio de Café Negro, Lançador Brachio, Rainha Cintilante |
| ryu_ryu_pachycephalosaurus | Z Headbutt · X Ulti-Mortar · C Ulti-Meteor | Cabeçada, Ulti-Morteiro, Ulti-Meteoro, Chuva de Meteoros |
| ryu_ryu_pteranodon | Z Imperial Archer · X Imperial Slings And Arrows | Arqueiro Imperial, Flechas e Fundas, Mergulho das Penas, Tempestade Imperial |

## Decisões que são suas (diga qual e por quê)
1. **Kit por fruta:** todos os golpes do mod entram (inclusive B e N, que o remake tinha deixado de fora; o jogo já tem as teclas B e N). Onde o mod tem menos de 4 golpes (Aro, Imu, Pachy, Ptera), complete Z/X/C/V com técnicas canônicas do anime/mangá ou diga que a fruta fica com menos teclas. Marque o que é canônico, o que é do mod e o que é autoral.
2. Se o nome do mod estiver errado ou for tradução estranha, diga o golpe canônico (nome em japonês/inglês) e o nome em português para o HUD.
3. Transformação parcial no golpe (pescoço do braquiossauro, asas, patas, presas) é permitida como modelo temporário feito no Blender; o dono não pediu formas Zoan completas. Diga onde ela é indispensável para o nome fazer sentido.

## O que o motor permite (Godot 4.6, voxel, servidor autoritativo)
- Segurar e soltar (carga), tecla apertada várias vezes (combo/etapas), golpe que liga um estado por N segundos, guarda/contra-ataque, teleporte, voo curto, mirar no chão.
- Mover o próprio corpo (dash, salto, mergulho) e o do inimigo: puxar, atirar, lançar para cima, travar, lentidão, atordoar.
- Vários projéteis com trajetória própria (ricochete, bumerangue, guiado, queda em arco), hitbox em linha, cone, arco, disco, anel, cápsula; dano em vários tempos; marca no alvo que detona depois.
- Arrancar/destruir blocos do mundo (cubos voxel voando), tremor de câmera, hit-stop, som sintetizado/biblioteca, partículas, shaders, malhas do Blender (`assets/akumas_vfx/*.glb`), poses do personagem por código.
- Rede: servidor calcula dano; os outros peers redesenham o golpe com a mesma semente. Evite mecânica que dependa de física não determinística para o dano.
- Referência de qualidade do projeto: `src/combat/akumas/yami_*.gd` (carregar, sugar, absorver), Suna/Magu/Moku em `src/combat/`. Inimigo comum tem 250 de vida; a campanha multiplica o dano das frutas por 0,5. Energia máxima inicial 600.

## O que entregar, por golpe
1. Referência no anime/mangá (quem usa, o que se vê; diga quando não houver e for só do mod).
2. **O que o jogador faz e o que acontece**, em fases com tempos em segundos (preparo, ativo, recuperação); entrada (toque, segurar, repetir).
3. Forma exata do acerto (tipo, comprimento/raio/ângulo em metros, quantos acertos), dano por acerto, efeito no alvo, custo de energia e recarga.
4. Movimento do corpo e pose.
5. Visual e som: silhueta, cor, o que aparece no chão e no ar, tremor; o que precisa de modelo no Blender (dimensões).
6. Uso tático e como o inimigo/jogador se defende (o risco do golpe).
7. Um critério de aceite testável sem tela (ex.: "alvo a 6 m leva 2 acertos separados por 0,25 s; alvo ao lado não leva nada").

## Critério contra repetição (obrigatório)
- Dois golpes de uma mesma fruta não podem ter o mesmo verbo principal.
- Golpes de mesmo nome em frutas diferentes (Finger Pistol, Tempest Kick) devem ter a base do Rokushiki reconhecível, mas com a assinatura do animal.
- Inclua no final uma matriz golpe × mecânica mostrando que nenhuma fruta repete o esqueleto da outra, e uma ordem de implementação em lotes (primeiro as que exigem menos sistema novo, listando os sistemas novos compartilhados).

Se o limite de uso apertar, entregue o documento fruta por fruta (salve a cada fruta concluída) e avise pela ponte.
