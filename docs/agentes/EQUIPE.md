# Equipe de agentes (22/12/2026, pedido do dono)

| Agente | Área | Território |
|---|---|---|
| estudo-geral | Estudo e delegação de conhecimento | docs/agentes/CONHECIMENTO.md |
| construtor-de-agentes | Criar/revisar agentes | .claude/agents/ |
| validador-de-tarefa | Portão de qualidade | docs/agentes/VALIDACAO.md (só lê o resto) |
| animador-npc | Ritmo, peso e expressão dos NPCs | src/anim/vida_do_npc.gd, animadores |
| engenheiro-de-combate | Paralisia, piscada, reação | src/combat/, take_damage |
| artista-vfx-stand | Stand e frutas na loja | akumas, bake, perfil_de_frutas |
| narrativa-consequencias | Consequências de missão | docs/PLANO_CONSEQUENCIAS.md |
| especialista-chefes | Golpes de chefes fiéis | golpes_de_chefe.gd, executor, arcos |
| testador-qa | Testes e regressão | tools/dev_tests/ |
| desempenho-e-rede | Custo e co-op | tools/dev_tests/, docs/ |
| articulador-de-criaturas | Articulações de todas as criaturas | src/anim/articulacoes.gd |
| agente-chefe (superior) | Cobra relatórios, barra especulação | docs/agentes/AUDITORIA.md (só lê o resto) |

Fluxo: estudo-geral → implementadores (um dono por arquivo) → testador-qa e desempenho-e-rede → agente-chefe (afirmação sem prova volta ao autor) → validador-de-tarefa (reprovou: volta ao dono).
Relatórios em `docs/agentes/relatorios/<nome>.md`; afirmação sem evidência = NÃO VERIFICADO.
Regras comuns: `docs/agentes/REGRAS.md`. Testes: `tools/dev_tests/testar.sh` (fila única, teto de RAM, resultado guardado); antes x depois: `copia_de_base.sh`.

Depois das tarefas de 22/12: ciclo contínuo em `docs/agentes/CICLO_DE_MELHORIAS.md`.
