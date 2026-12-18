# Kiro Kiro — ações, áreas e animações

Estado: Z e X têm VFX voxel e poses procedurais integrados ao combate do Godot,
com comparação visual contra `~/Downloads/fruta do kilo.png` e capturas em
`art_src/validation/kiro_remaster/`. As mecânicas de dano seguem no controlador
autoral `src/combat/kiro_kiro.gd`; F permanece como protótipo visual no Blender,
sem implementação de voo/queda no Godot.

## Técnicas e comportamento esperado

| Tecla | Técnica | Movimento do personagem | Área/efeito |
|---|---|---|---|
| Z | **Soco Pesado** | O braço direito recua enquanto tronco e pernas carregam a força; o punho estende rapidamente, acompanha o tronco e retorna à guarda. Pode ser usado no chão e no ar. | Seis frentes de pressão brancas, arqueadas e segmentadas saem do punho em linha reta, crescem durante o avanço e deixam rastros curtos. Uma conjuração causa no máximo um acerto por alvo; obstáculos sólidos bloqueiam o acerto. Alcance visual: 24 m; alcance de combate: 26 m. |
| X | **Pisão Mortal** | Levanta a perna direita, firma a perna de apoio, inclina o tronco e projeta o pé contra o chão; absorve o impacto e recupera a postura. Nesta integração, só inicia com o personagem no chão. | Explosão central voxel com espículas brancas, duas frentes circulares segmentadas, fragmentos cúbicos e poeira rasteira. O VFX alcança 4,8 m de raio; a área de combate permanece em 3,6 m (duas alturas do jogador). A cada alvo válido a onda aplica um acerto; obstáculos sólidos bloqueiam o acerto. |
| F | **Guarda-chuva — voo e queda** *(nova técnica Kiro Kiro aprovada pelo dono)* | Segurar F abre o guarda-chuva e eleva o personagem até, no máximo, 30 m acima do solo. Mantendo F no teto, paira. Soltar F fecha o guarda-chuva e inicia a queda; o personagem se prepara, toca o chão e volta à postura. | No contato com o solo, produz uma explosão pequena e breve ao redor do ponto de pouso. O raio final e a interação com terreno/alvos precisam ser definidos na implementação do jogo. |

## Complemento do planejamento — Z aéreo (aprovado pelo dono)

Estado desta seção: a autorização de Z aéreo, a pose procedural e as frentes de pressão estão integradas no jogo e conferidas em câmera lateral e traseira. A referência fornecida orientou os arcos ao plano vertical do golpe; a aprovação artística final continua sendo do dono.

### Comportamento confirmado

- O **Z — Soco Pesado** pode ser usado no chão e em pleno ar, permitindo luta aérea. Estar sem contato com o solo não deve impedir o disparo.
- No ar, o jogador desfere o soco e emite ondas de impacto a partir do punho, sem precisar aterrissar para produzi-las.
- A representação das ondas é feita por **anéis que começam pequenos e crescem à medida que se afastam do jogador**. O crescimento deve acompanhar a distância percorrida pela onda, e não apenas o tempo transcorrido.
- Cada anel nasce na origem do golpe, avança na direção do disparo e aumenta gradualmente de diâmetro. Os anéis já emitidos continuam sua trajetória independentemente do deslocamento posterior do jogador.
- O efeito aéreo não depende de contato com o terreno nem produz poeira de chão durante a emissão.

### Execução visual

1. Adaptar a preparação do Z para uma pose aérea: pernas equilibram o corpo sem simular apoio dos pés; tronco e ombro preparam o soco.
2. No disparo, registrar a posição do punho e a direção do golpe. Emitir uma sequência curta de anéis com pequenos intervalos, preservando a leitura do soco.
3. Orientar cada frente no plano vertical do golpe para que o perfil da onda continue legível pela câmera lateral. Próximo ao punho, os arcos são menores; mais longe, ficam maiores, comunicando a propagação da pressão.
4. Proposta de crescimento: interpolar do raio inicial ao raio máximo usando a fração da distância já percorrida em relação ao alcance. Os limites de raio, alcance, velocidade e quantidade de anéis ainda dependem de ajuste.
5. Ao final do percurso, dissipar os anéis por redução de intensidade e espessura, evitando fazê-los encolher de volta ao ponto de origem.
6. Recuperar a postura aérea e retornar ao estado de locomoção correspondente.

### Parâmetros iniciais escolhidos para o combate

- **Z:** 120 de energia, 4,5 s de recarga; dano-base 128 pela tabela `Balance`; preparação de cerca de 0,20 s; velocidade 38 m/s; seis ondas emitidas em intervalos de 0,09 s, começando em 0,20 s; raio da hitbox cresce de aproximadamente 0,22 m a 1,65 m ao longo do percurso, limitado a 26 m. O arco visual é maior e independente do raio da hitbox. A direção de mira 3D fica travada ao iniciar.
- **X:** 180 de energia, 7 s de recarga; dano-base 190 pela tabela `Balance`; impacto após cerca de 0,32 s e onda branca horizontal visual que expande até 4,8 m de raio em 0,82 s. A área de acerto mantém o limite original de 3,6 m (duas alturas do jogador, 1,8 m cada); não começa no ar e exige uma superfície detectada sob os pés.
- **Dano:** a tabela `Balance` aplica escalas de dano do perfil/fruta; `CombatResolver` limita e registra cada conjuração. Um alvo já atingido não recebe dano das ondas seguintes do mesmo Z.
- **Mira e autoridade de rede:** direção 3D travada no disparo; o cliente envia sua mira ao servidor antes da tecla Z. Servidor cobra energia, mantém recarga e resolve dano; RPCs reproduzem as poses e as ondas visuais nos clientes.
- **Visual implementado:** Z usa seis arcos brancos voxelizados semitransparentes com intervalo de 0,09 s, rastros alongados e poeira/fragmentos somente quando há chão próximo. A velocidade mecânica continua 38 m/s para preservar a sincronização com o acerto. X usa espículas e dois anéis segmentados semitransparentes; seu raio visual de 4,8 m é independente da hitbox de 3,6 m. Núcleo cúbico e emissores de poeira/cubos também usam alfa reduzido, sem colisores nem edição do cenário.
- **Animação procedural:** `src/anim/KiroPoses.gd` define preparação, extensão, pisão e recuperação com curvas suaves; `ProceduralAnimator.gd` aplica o estado sincronizado pelo controlador. Não depende do playback do Blender.
- **Efeitos reutilizáveis:** `src/effects/KiroImpactFX.gd` separa arco de pressão, explosão, poeira, fragmentos e clarão de acerto. Arcos e espículas usam MultiMesh; partículas cúbicas não têm rigid bodies/colliders nem lançam sombras.
- **Validação visual e de combate:** `tools/dev_tests/captura_kiro_remaster.tscn` executa os casts no Modo História e salva 12 imagens laterais/traseiras em `art_src/validation/kiro_remaster/`. O harness confirmou dano no Z em solo e no ar, dano do X em dois alvos e bloqueio do Z por uma parede estática. Terreno irregular ainda não foi coberto.

Esses números são o primeiro passe funcional e não substituem balanceamento em jogo.

### Integração futura e decisões abertas

- A hitbox do Z acompanha a trajetória 3D e a expansão dos anéis; um só acerto por alvo foi escolhido para esta implementação.
- A mira atual do Z aceita a direção 3D fornecida pelo controlador; limites de inclinação ainda não foram definidos.
- A autorização de Z aéreo não define suspensão, impulso ou cancelamento da queda. A relação do golpe com gravidade e velocidade do jogador permanece uma decisão de implementação.
- Para uso durante o voo F, resolver a ocupação das mãos: o protótipo atual segura o guarda-chuva na direita e também soca com a direita. Proposta a avaliar: socar com a mão livre durante F, preservando a pegada do guarda-chuva. A troca de braço ainda não está aprovada nem implementada.
- Este complemento altera o planejamento de Z; a possibilidade de X aéreo permanece em aberto.

### Critérios de revisão

- Conferir Z durante salto, queda e voo F, incluindo a transição entre preparação e disparo.
- Confirmar que o primeiro anel nasce junto ao punho e que seu diâmetro cresce ao avançar, sem depender de chão próximo.
- Conferir a trajetória contra alvos acima, abaixo e à frente, além do comportamento diante de obstáculos.
- Verificar que mover o jogador após o disparo não arrasta os anéis já emitidos.
- Conferir legibilidade dos anéis, pose aérea e continuidade da pegada do guarda-chuva quando combinados com F.

## Ações no Blender

- Integração do acabamento ao jogo: `src/effects/KiroImpactFX.gd` emite camadas de vento e soco no primeiro Z e sons de impacto e pé no solo no X. O pisão usa pulso curto de luz e uma dissipação mais rápida das espículas, além das partículas e ondas já existentes. Esses elementos são executados no cliente que recebe cada efeito, sem mudar a área de dano ou o momento de aplicação. A rodada de captura confirmou Z em solo/ar, X contra dois alvos e bloqueio do Z por parede; o som ainda precisa de audição e terreno irregular não foi testado nesta rodada.

- Explosão do X mais dinâmica: `remaster/0.1/kiro_kiro/kiro_kiro_cinematico_x_dinamico.blend`. Contato no quadro 64 com clarão breve, expansão rápida e desacelerada das ondas, partículas voxel com trajetórias e rotações variadas, pulso de luz e tremor curto da câmera. As bordas se dissipam por transparência; a onda principal mantém raio visual de 4,8 m. Prévia examinada em quadros; a revisão da reprodução com áudio segue pendente.

- Versão com sincronização e áudio: `remaster/0.1/kiro_kiro/kiro_kiro_cinematico_som.blend`. Na pose de extensão, a mão direita e as ondas avançam no sentido negativo de Y da cena; o nascimento das ondas foi deslocado para o quadro 10, junto à extensão do braço. O contato do X e seus efeitos foram deslocados para o quadro 64, quando o pé termina o movimento. As faixas combinam sons existentes de deslocamento, ataque, pressão e aterrissagem, incorporados ao `.blend`. Quadros foram revistos visualmente; mixagem e reprodução com áudio ainda precisam de audição.

- Versão de apresentação: `remaster/0.1/kiro_kiro/kiro_kiro_cinematico.blend`. Adiciona câmera animada, iluminação de estúdio, piso com juntas voxel, rastros no Z e marcadores de fases; reaproveita o rig, as poses, o guarda-chuva e o áudio da versão anterior. A avaliação foi feita por quadros renderizados de prévia no Blender; animação integral e mixagem ainda precisam de revisão em reprodução.

- A cena `remaster/0.1/kiro_kiro/kiro_kiro_remaster_godot.blend` usa as ações `kiro_Z_procedural_convertido` e `kiro_X_procedural_convertido`, amostradas a 30 fps a partir das poses e curvas de `src/anim/KiroPoses.gd`. As ações anteriores permanecem no arquivo. A sequência segue Z (quadros 1–50), X (51–94) e F (95–292).
- No sequenciador de vídeo há áudio incorporado ao arquivo: `gomu_jet_pistol.wav` no disparo do Z (quadro 7) e `gomu_gear3_impact.wav` no impacto do X (quadro 61). São sons existentes do projeto usados para a prévia no Blender; não alteram o áudio do jogo.
- As poses foram conferidas em quadros de prévia no Blender; a correspondência exata da interpolação entre motores e a mixagem auditiva ainda precisam de revisão em reprodução.

- `kiro_kiro_Z_soco_pesado`: preparação do braço, soco para a frente, transferência do corpo, retração e recuperação.
- `KiroSocoPesado_OndaImpacto`, `KiroSocoPesado_OndaConcentrica_A` e `KiroSocoPesado_OndaConcentrica_B`: camadas dourada, clara e âmbar que partem do punho e avançam em sequência.
- `kiro_kiro_X_pisao_mortal`: elevação da perna direita, pisão, compressão do corpo e recuperação.
- `KiroPisaoMortal_OndaSolo` e `KiroPisaoMortal_OndaSecundaria`: ondas horizontais concêntricas que se expandem do chão após o contato do pé.
- `kiro_kiro_F_abrir_e_voar_segurar`: abre o guarda-chuva e sobe até 30 m; a animação sustenta o pairar enquanto F continuar pressionado.
- `kiro_kiro_F_soltar_queda_impacto`: começa a 30 m, fecha o guarda-chuva, acelera a queda e termina no impacto/recuperação.
- `KiroUmbrella_Abrir_F` / `KiroUmbrella_Fechar_F`: ações da lona para abrir ao iniciar F e fechar quando F é solto.
- `KiroUmbrella_Intro_Stow_Open_Close` e `KiroUmbrella_Cage_Open_Close`: guardam o guarda-chuva fechado na cintura durante Z/X, levam-no acima da cabeça e abrem a copa no F; ao soltar, fecham durante a queda e voltam a guardá-lo após o pouso.
- Durante toda a subida, pairar e queda de F, a ponta do cabo acompanha a mão direita (`Hand_R`); a folga validada entre ponta do cabo e mão é 0 m nos quadros amostrados.
- `ImpactoKiro_Anel` e `ImpactoKiro_Particula_00..07`: elementos visuais da explosão pequena no pouso.
- `KiroUmbrella_Root` fica sobre a cabeça, no eixo do cabo e alinhado às mãos erguidas; lona amarela, cabo e varetas são peças separadas.
- O limite de 30 m está chaveado no deslocamento vertical do osso `Raiz` (eixo local Y, que corresponde ao Z vertical mundial neste rig).
- A timeline mestre `KiroKiro_Sequencia_Z_X_F` toca em ordem: Z (quadros 1–50), X (51–94), F abrindo/subindo (95–244) e F solto caindo/impactando (245–292). O marcador final está no quadro 293.

## Referências e limites da tradução

`docs/frutas/SKILLS_FRUTAS_DO_MOD_GERADO.md` descrevia Z como `10,000 Kill-o-Press`
e X como `Weight Manipulation`. Por decisão do dono, Z agora é **Soco Pesado** e
X é **Pisão Mortal** no remaster. O jogo substitui as teclas Z/X originais da
Kiro por estas ações próprias; os valores de custo, recarga e dano deste arquivo
são valores iniciais definidos para a integração. F continua sendo a técnica
aprovada para o remaster, mas permanece sem implementação de voo/queda no jogo.

