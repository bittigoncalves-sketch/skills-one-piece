# Dano e Buraco Negro da Yami — 07/12/2026

Pedido: aumentar o som de dano, acrescentar tremor na câmera, impedir inimigos de escapar do Buraco Negro e mostrar espaguetificação seguida de explosão e liberação.

## Implementação

- `src/effects/AudioFX.gd` reforça o corpo do som de dano por compressão e usa 0 dB no emissor local; `Player.gd` pede ao `CameraRig` tremor de impacto proporcional ao dano recebido. Uma amostra WAV foi regenerada em `art_src/validation/correcao_gameplay_dawn/som_dano_pah.wav`; escuta no mix real ainda necessária.
- A Yami do Modo História usa `AkumaNativa` / `AkumaEfeito`. O C mantinha apenas uma velocidade que as IAs podiam sobrescrever. O campo agora usa o controlador de movimento já compartilhado com o vendaval (`captura_vento.gd`), pausa o processo do corpo e seus descendentes sem desligar a colisão, puxa com colisão para o horizonte e solta sobreviventes com impulso. `yami_captura.gd` mantém posse por campo para dois campos simultâneos, e `yami_espaguete.gd` deforma somente a raiz visual e devolve a base ao terminar ou cancelar.
- A arena também tem `YamiFX.BlackHoleController` próprio: foi ligado ao mesmo controle e deformação, preservando a imunidade a dano que a versão antiga da arena já tinha enquanto o alvo está preso. O fim agora mostra explosão e libera os alvos que aquela instância capturou.
- No fim do C nativo, partículas e esfera marcam o estouro, sobreviventes são arremessados e fragmentos visuais das cores dos blocos sugados saem do núcleo; os blocos reais permanecem sob a reposição por distância da grade. `AkumaVisual.estouro` inicializa a emissão de partículas após posicionar o sistema.
- O convidado usa `EspelhoDeEntidades.alvos_visuais_de_combate` para alongar os fantoches de inimigos/animais, sem aplicar dano ou movimento no cliente. Jogadores adversários mantêm o puxão existente, pois seu movimento pertence ao próprio cliente; a imobilização nova é para inimigos/NPCs atacáveis.

## Validação

- `test_yami_buraco_negro.gd`: 0 falhas para IA que força fuga, urso Dawn, pirata Mine Piece, inimigo com corpo estático, visual, dano, fim natural do flash, explosão, soltura, campos sobrepostos, cancelamento, alvo invisível e alvo removido; versão da arena testada também, inclusive bloco engolido e fragmento ejetado.
- `test_dano_fauna_dawn.gd`: impacto no Player real pede tremor e emissor local usa ganho novo, sem alterar a correção do dano.
- Prova ENet local `run_net_historia_yami_buraco.sh`: convidado lançou C, servidor capturou e liberou inimigo, aplicou dano e ejetou fragmentos, e convidado viu seu fantoche alongado. Logs também incluem os dois erros conhecidos do Morgan no host e avisos de recursos no encerramento.
- `art_src/validation/yami_buraco_negro/`: capturas Forward+ em mapa-base do Modo História com urso e pirata, inclusive a deformação e o estouro. Após a aproximação final da órbita, as imagens foram repetidas; manter a árvore visual em processamento permite que o flash vermelho do dano termine mesmo com a IA presa.
- `test_akumas_nativas.gd`: a rodada completa passou os cenários Mori e Riki, mas Yami C puxava 0,9 m e falhou o limite existente; órbita corrigida e a repetição focada em Yami passou 36/36. `test_harpia_vendaval.gd` passou com fixture atualizada para habilitar pets antigos apenas no teste, dar ao teste o caranguejo que não é mais inicial, e usar morte absoluta para testar a limpeza de um chefe protegido por dez barras. Os logs preservam erros anteriores do Morgan e recursos no encerramento.

## Próximo passo

Revisar sons com escuta humana e fazer playtest audiovisual. O co-op foi exercitado contra inimigo espelhado, não contra outro jogador; jogadores adversários mantêm a sucção anterior. Não alterar mudanças pré-existentes do workspace.
