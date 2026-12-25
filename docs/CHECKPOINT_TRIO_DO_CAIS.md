# Checkpoint — trio do cais (16/12/2026)

**Pedido do dono:** em TODO cais de TODA ilha ficam o Barba Negra, o vendedor de barcos e o recrutador (100 moedas por recruta, pirata ou marinheiro).

**Onde mora:** `src/historia/npcs/npcs_do_cais.gd` (regra em código, não em peças do JSON: 17 ilhas são geradas e regerar apaga edição). Ligado em `npcs_da_ilha.gd:50`. Recrutador: `loja_do_recrutador.gd` + `mapas/modelos/npc_recrutador.glb`. Barco comprado atraca no cais mais perto (`navios/comando.gd`).

**Ajustes de 16/12 (medidos no mapa real, não estimados):**
- `DISTANCIA_DO_PIER`: `wp_` 58 m e `lgd_` 68 m (a terra só começa a ~46/~57 m do píer; antes só há fundo de mar), `bt_` 24 m (Baratie: o navio é a ilha).
- `CAIS_MANUAIS.macacos_vila_cais.y = 1,5` (a peça é uma cabana alta; estimar pelo topo errava 3,2 m, acima da tolerância de 3 m).
- `CHAO_CAMINHAVEL = ["bt_navio"]`: a caixa do navio não conta como parede.
- **Gatilho:** ilha nova que falhar "todo o trio tem chão" em `test_npcs_do_cais_no_mapa` ganha uma linha em `DISTANCIA_DO_PIER`.

**Validação (headless, Godot 4.6.3):** `test_npcs_do_cais` OK, `test_npcs_do_cais_no_mapa` OK (29 ilhas, chão e colisão), `test_comercio_macacos` OK, `test_streaming_de_ilhas` 19/19, `test_recruta_visivel` OK, `test_recrutar_mine_piece` 40/40.
Corrigidos nos testes: comércio dos Macacos escolhia a cópia do cais (agora ignora `Cais_*`) e esperava carta a 40 (hoje 4; lê da loja).

**Aberto, sem relação com o cais:**
- `test_status_recrutamento`: "botão direito consome exatamente um pão" — o pão é consumido, mas a fome fica em 100,0 (teste espera >100; a sede passa). Provável teto da fome; decidir se o teste ou a regra muda.
- `test_compila`: 11 scripts (aposentados/A11, tools/anim_editor/studio, RenderSkyProcedure); nenhum desta frente.
- Não verificado: aparência no jogo (fileira de frente para o mar, nomes/E/bússola) e custo de 3 NPCs por ilha (`Cronometro` NpcDaIlha.process).
- Little Garden: `lgd_construcao_cais_0` parece estar sobre a água (grade de raios mostra −1,0 abaixo de 48,8 m). Achado lateral, não corrigido.
- Não commitado.
