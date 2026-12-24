# Configuração da construction no Claude Code

A instalação pessoal fica em `~/.claude/skills/construction/SKILL.md`. Para iniciar o fluxo em qualquer projeto local, escreva `/construction` e descreva o arquivo, a referência, o resultado esperado e o que deve ser preservado. A descrição permite seleção automática em pedidos compatíveis. Digitar o comando torna a intenção explícita.

## O que vale durante o uso

| Objetivo | Mecanismo disponível | Escolha desta instalação |
|---|---|---|
| Herdar o raciocínio da sessão | O campo `effort` da skill pede um nível pelo restante do turno. A variável `CLAUDE_CODE_EFFORT_LEVEL` prevalece. A disponibilidade varia com o modelo e as políticas. | Campo omitido. O nível da sessão continua valendo. |
| Manter o modelo | O campo `model` pode selecionar um modelo no turno de uma chamada manual. A ativação automática pode manter o modelo da sessão. | Campo omitido. Nenhuma troca solicitada. |
| Conservar as permissões | `allowed-tools` pode pré-autorizar ferramentas e `disallowed-tools` pode restringi-las. | Nenhuma autorização adicional. Os scripts usam o fluxo normal de ferramentas. |
| Evitar mudanças que sobrevivam à tarefa | Um hook declarado na skill pode permanecer registrado depois do turno, até encerrar ou sair da conversa. | Sem hooks novos. O revisor roda em processo próprio, com Simplify desligado em memória. |
| Manter a referência íntegra | O redutor local reconhece arquivos com `__full` no nome. | Cópia privada por imagem. Em outro computador, confira o comportamento do visualizador e as regras locais. |
| Evitar blocagens genéricas | Instruções de autoria, provas neutras, teste de encaixe e comparação de versões. | A qualidade é julgada pelo resultado. Não há um seletor documentado de “low poly” do Claude Code. |

## Como verificar ou mudar cada escopo

1. **Sessão atual.** Consulte `/status` para fontes de configuração e `/effort status` para o esforço. O valor encontrado em um arquivo pessoal pode diferir do valor em uso. Confira `/hooks` se uma imagem ou comando estiver sofrendo transformação inesperada.
2. **Uma skill.** Para manter a herança, deixe o cabeçalho apenas com `name` e `description`. Em uma skill de teste separada, `effort: high` seria um exemplo de ajuste temporário. Para tornar a ativação exclusivamente manual existe `disable-model-invocation: true`. Essas opções são extensões do Claude Code e não foram aplicadas à construction. Use `/reload-skills` se uma edição não aparecer.
3. **Um projeto.** O arquivo `.claude/settings.local.json` na raiz do projeto guarda preferências individuais daquele projeto. O arquivo `.claude/settings.json` pode ser compartilhado. Ambos têm escopo maior que um uso da skill.
4. **Todos os projetos locais.** Preferências em `~/.claude/settings.json` podem influenciar outras tarefas. Não grave mudanças globais para ajustar uma única modelagem. Mantenha compactação, limites, esforço, modelo e permissões existentes.

A escolha do nível e o consumo real são independentes da comprovação visual. Se uma revisão estiver incompleta, registre o modelo examinado, as vistas que faltam e o próximo teste. Ao retomar, confirme que a versão no disco ainda corresponde à prova anterior.

## Documentação oficial da Anthropic

Consultada em 20/12/2026 para Claude Code local 2.1.353. As páginas oficiais acompanham a versão corrente.

- [Skills e campos do cabeçalho](https://code.claude.com/docs/en/skills#frontmatter-reference) explica seleção, argumento da tarefa e parâmetros temporários.
- [Modelo e esforço](https://code.claude.com/docs/en/model-config#adjust-effort-level) descreve precedência, níveis suportados e preferências por modelo.
- [Arquivos de configuração](https://code.claude.com/docs/en/settings) distingue os escopos pessoal, de projeto e gerenciado.
- [Duração dos hooks de skills](https://code.claude.com/docs/en/hooks#hooks-in-skills-and-agents) esclarece por que uma alteração de turno não deve depender de um hook persistente.
