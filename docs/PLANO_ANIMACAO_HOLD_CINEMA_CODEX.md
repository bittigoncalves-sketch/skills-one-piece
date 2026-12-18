# Animação, segurar e cinema — consulta ao Codex (13/12/2026)

Plano recebido (consulta somente leitura). O que foi feito de forma diferente está em `docs/frutas/GOLPES_PROPRIOS.md`.

---

Recomendo executar em quatro fatias: **auditoria → animação corporal → segurar Zoans → acabamento visual**. Texturas ficam com você; Yami permanece congelada. Os números abaixo são propostas de implementação, não resultados medidos.

**A) Auditoria automática e animação**

Criar `tools/dev_tests/test_animacao_todas_frutas.gd`, aproveitando a montagem real do Modo História de [test_zoan_golpes_nas_formas.gd](/home/gabriel-bitti/dev/skills-one-piece/tools/dev_tests/test_zoan_golpes_nas_formas.gd:26).

1. Enumerar **fruta × controlador efetivamente equipado × forma × ataque disponível**, incluindo clique, combos, teclas adicionais e transformações. Cruzar catálogo com ações expostas pelos controladores; não usar somente `AkumaRegras.FRUTAS`.
2. Disparar pela entrada real do jogador/controlador; medir a 60 Hz desde o acionamento até recuperação. Executar toque de 80 ms, sustentação e cancelamento, parado e andando.
3. Comparar com execução sem ataque nas mesmas condições. Medir transformações **locais** das juntas, descontando locomoção e deslocamento da raiz. Critério inicial: movimento adicional ≥5° em uma junta principal e ≥2° em uma secundária; exceções precisam de critério específico, nunca exclusão silenciosa.
4. Nas Zoans, medir também peças visíveis depois de `FormaZoan._seguir()`. O rig usa nós, não `Skeleton3D`; mover o humano oculto sozinho não basta.
5. Emitir resultado por caso: acionamento aceito, primeiro movimento, amplitude, contato, recuperação, peças visíveis e limpeza. Ação rejeitada não conta como animação aprovada.

Para corrigir lacunas:

- Nativas próprias: `golpes/frutas/*.gd` → `AkumaGolpe.pose()` → `AkumaPoses`.
- Nativas genéricas: conectar animação aos eventos reais de `akuma_efeito.gd`.
- Ushi, Phoenix, demais controladores e `Melee`: adaptadores nas entradas existentes; preservar suas animações próprias.
- Evoluir [AkumaPoses.amostra()](/home/gabriel-bitti/dev/skills-one-piece/src/anim/AkumaPoses.gd:70) com pose de continuidade após contato, assimetria e contrapeso. Hoje a curva mantém o contato e retorna ao neutro.
- Ajustar antecipação ao tempo de acerto existente; recuperação de referência: 120–250 ms. Não atrasar dano para acomodar animação.
- Corrigir propriedade da pose por `cast_id`/geração: o timer de [golpe_base.gd:145](/home/gabriel-bitti/dev/skills-one-piece/src/combat/akumas/golpes/golpe_base.gd:145) verifica apenas o nome e pode remover uma nova execução da mesma pose.

**B) Segurar Zoans: contrato explícito**

Não tratar `segurar=true` como sinônimo de carga: já existem rajadas e canais. Acrescentar política por ação: `repetir`, `carregar`, `manter`, `alternar`.

| Golpe | Política proposta |
|---|---|
| Leopard V | Carregar; teto atual 0,70 s |
| Pachy X | Carregar; teto atual 0,75 s |
| Seiryu N | Carregar; teto atual 1,40 s |
| Sabertiger X | Manter sequência atual: até seis ataques em 0,18/0,34/0,50/0,66/0,82/0,98 s |
| Seiryu V | Manter sopro: preparo atual 0,70 s, até seis tiques separados por 0,20 s |
| Pteranodon X | Manter até três batidas em 0,45/0,75/1,05 s |
| Demais ataques discretos das Zoans | Repetir execução completa quando recuperação, recarga e energia permitirem |
| Transformação, voo e outros alternadores | Uma transição por pressão; segurar mantém estado, sem alternância repetida |

Isso cobre também Ushi, Buda, Phoenix, lobos, Braquio e Batto por seus controladores reais. Não criar carga nova indiscriminadamente: **repetição preserva exatamente o primeiro ataque no pressionamento**.

- **Carga:** preservar o toque atual. Proposta conservadora: dano, alcance, área e empurrão ×1,00 adicionais; conservar curvas já existentes. Intensidade visual ×`(1 + 0,35q)`, com `q` normalizado até o teto. Bônus de dano seria balanceamento separado.
- **Repetição:** custo integral por execução, intervalo `max(recarga restante, recuperação restante)`; nunca acumular ataques para disparar juntos.
- **Manutenção:** preservar orçamento de dano, custo e quantidade máxima atuais; toque mantém o primeiro golpe/tique previsto, soltura impede os seguintes.
- **Pose sustentada:** preparação → sustentação com respiração/contrapeso → soltura → recuperação; sem retorno ao neutro enquanto carrega. Efeito preso à mão/boca/arma, com pulso de prontidão.
- **Fim:** carga dispara no teto; canal encerra no limite; repetição termina ao soltar. Morte, stun incapacitante, troca de fruta/forma e desconexão cancelam sem disparo residual.

Encaixar em `akuma_nativa.gd` (`_iniciar_golpe`, `soltar`, `_physics_process`, `aplicar_remoto`) e na entrada de [controlador.gd:527](/home/gabriel-bitti/dev/skills-one-piece/src/combat/frutas_do_mod/controlador.gd:527), com adaptadores próprios para Ushi/Phoenix/Buda.

**Rede:** servidor calcula duração, custo e repetição; cliente envia pressão/soltura com identificador sequencial. Replicar início, fase, soltura/cancelamento e instante do servidor. Ignorar eventos duplicados/antigos; réplicas continuam sem dano. Não confiar na carga informada pelo cliente.

**C) Acabamento “cinema” reutilizável**

Criar `src/combat/apresentacao/apresentacao_de_golpe.gd`, opt-in por fruta, recebendo eventos `preparo`, `emissao`, `contato_confirmado`, `fim`. Yami não adere.

- **Rastro:** reutilizar a técnica de `epic_fight/rastro_de_arma.gd`; fita entre dois pontos reais, 8–12 amostras, duração 100–180 ms, somente durante a trajetória ativa.
- **Impacto:** flash localizado de 40–70 ms; hit-stop visual de 25–45 ms em contato forte confirmado. Avaliar `ProceduralAnimator.trigger_hitstop()` antes de reutilizar; não congelar física, recargas ou relógio de dano.
- **Câmera:** tremor amortecido de 80–150 ms, FOV transitório até 2°; limitar soma dos efeitos e oferecer intensidade zero.
- **Partículas/luzes:** materiais compartilhados, pooling e emissão curta; paleta por fruta. Uma luz por impacto próximo, máximo duas simultâneas, sem sombras.
- **Shader/pós:** emissão e dissolução na malha do efeito; bloom moderado no ambiente existente. Evitar pós-processamento de tela inteira por golpe.

Orçamento inicial para **oito usuários simultâneos**, sujeito a medição: 16 fitas, 512 partículas vivas, duas luzes; incremento p95 ≤1 ms CPU e ≤2 ms GPU no hardware registrado. Degradar detalhes distantes primeiro, preservando trajetória e contato.

**D) Entregas e aceite**

1. **Inventário e baseline:** 100% das ações expostas têm caso de teste; faltas ficam explicitadas. Congelar geometria, filtros e janelas de dano recentes.
2. **Animações:** 100% dos ataques aceitos apresentam movimento adicional; contato corporal sincronizado em ±1 tick; nenhuma pose residual após recuperação/cancelamento.
3. **Segurar:** toque mantém dano, custo, trajetória e tempo originais; testar soltura precoce, teto, energia insuficiente e interrupções. Host + dois clientes, incluindo latência simulada de 150 ms: zero dano/custo duplicado.
4. **Acabamento:** comparar captura anterior/posterior na câmera real e em perfil, velocidade normal e 0,25×; verificar apoio, joelhos, interseções, alvo legível e identidade de cada fruta. Medir custo no mesmo cenário/hardware.

**Limite da consulta:** inspeção estática, somente leitura; nenhum teste foi executado. Headless comprova cobertura e movimento, mas aprovação de “belo e impecável” exige capturas e avaliação visual em jogo.
