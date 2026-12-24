# Construction no Claude Code

Instalação pessoal concluída em 20/12/2026 em `~/.claude/skills/construction/`. A [cópia do projeto](SKILL.md) acompanha o [guia](references/GUIA.md), o [jarro editável](jarro.blend) e o [pacote portátil](construction.zip). O pacote contém a pasta construction, com a skill e o exemplo. A revisão dos personagens fica separada dele.

## Uso

No Claude Code, escreva `/construction` seguido do pedido, dos caminhos das imagens, do destino do .blend e das restrições artísticas reais. A descrição também permite que o Claude selecione a skill em pedidos de modelagem. Os critérios de acabamento se aplicam à tarefa em que ela é usada.

## Evidências locais

- O validador de SKILL.md passou. O Claude Code 2.1.353 listou construction com origem pessoal tanto neste projeto como em uma pasta de teste externa. Essa consulta de descoberta não enviou uma tarefa de geração ao Claude.
- As configurações e os hooks conferidos mantiveram os mesmos hashes. A cópia temporária de referência com sufixo `__full` manteve os bytes e passou pela exceção do redutor local. O arquivo de origem continuou sujeito ao tratamento habitual. O visualizador ainda pode ajustar a exibição.
- No Blender 5.2.0 LTS, a revisão recusou uma cena vazia e detectou o cubo de controle. Na torre de Shells Town indicou 879 possíveis caixas entre 1.891 ilhas com faces. A silhueta circular da torre mostra por que o número isolado não decide qualidade.
- O jarro apresentou 33.816 triângulos avaliados e zero caixas prováveis. As 56 arestas abertas ficam na conversão temporária da alça em curva. Para impressão ainda seria necessário conferir o fechamento e a união das partes. A cópia com Simplify ligado e subdivisão limitada a zero voltou a mostrar os 33.816 triângulos durante a revisão e conservou o hash do arquivo original.
- O [teste dos personagens](REVISAO_PERSONAGENS.md) mostra problemas de contato entre quadros que a análise de geometria estática sozinha não detecta.

## Limites

O revisor desliga Simplify na sessão de análise. A criação de arquivos novos e a decisão de não encurtar etapas para poupar tempo ou tokens dependem de o Claude seguir as instruções. Modelo, esforço, limites do serviço, permissões e preferências permanentes ficaram intactos. A qualidade de cada entrega depende da comparação visual com a referência e dos testes no uso pretendido.

## Atualização de 20/12/2026 após a análise dos personagens

**Instalação confirmada.** O Claude Code 2.1.353 listou a nova descrição de `construction` com origem `user` aqui e em uma pasta externa. A cópia instalada coincide com os arquivos da distribuição. O ZIP inclui ainda o jarro. O [diff da atualização](verificacao/atualizacao/construction.diff) preserva o histórico das alterações.

**Configuração encontrada.** O arquivo de usuário indica o alias `sonnet`, esforço geral `xhigh` e uma preferência específica `high` para Opus 5.5. Isso não mede o esforço de uma conversa aberta. A [documentação de modelo e esforço](https://code.claude.com/docs/en/model-config#adjust-effort-level) distingue a preferência por modelo, as opções da sessão e a variável de ambiente. Por escolha do usuário, a skill omite os campos de modelo e esforço. Consulte o [guia de configuração](references/CLAUDE_CODE.md).

O hook de leitura instalado pode reduzir imagens PNG, WebP e JPEG a 1.024 px no maior lado a partir de 150.000 bytes. O caminho com `__full` conserva a referência na etapa local. O hook do projeto sobre construir skills de jogo injeta orientação sobre golpes e efeitos. Não foi encontrada uma chave que force cubos nos arquivos de configuração verificados. Os arquivos de configuração, instruções pessoais e hooks conferidos mantiveram seus hashes.

### O que os novos testes detectam

Em Blender 5.2.0 LTS, o teste de apoios examinou 735 quadros de cinco arquivos, duas peças por quadro, com as malhas rígidas de origem. A tolerância de 1 cm foi usada nesta experiência para sinalizar trechos a inspecionar. A fase de voo de um pé e a compressão programada no impacto podem ser intencionais. A tabela destaca a recuperação e o último quadro.

| Cena | Pior penetração na recuperação | Segunda sola ou bota no fim |
|---|---:|---:|
| [Base](verificacao/atualizacao/base.json) | −40,47 cm no 217 | −0,15 cm |
| [Pirata v4](verificacao/atualizacao/v4.json) | −15,78 cm no 183 | +0,10 cm |
| [Pirata v5](verificacao/atualizacao/v5.json) | −15,78 cm no 183 | +10,23 cm |
| [Pirata v6](verificacao/atualizacao/v6.json) | −15,78 cm no 183 | +10,23 cm |
| [Pirata v7](verificacao/atualizacao/v7.json) | −15,78 cm no 183 | +10,23 cm |
| [v7 com modificadores](verificacao/atualizacao/v7-avaliada.json) | −16,41 cm no 183 | +9,50 cm |

As [assinaturas das cenas](verificacao/atualizacao/cenas.sha256) permaneceram iguais. Na cópia instalada, os 88 quadros de 198 a 285 da v7 confirmaram apoio direito dentro da tolerância e folga esquerda contínua. Com `--exigir` nos quadros 198 a 210, a malha avaliada da direita passou e a da esquerda produziu os relatórios e sinalizou falha. O script também recusou intervalo invertido e nome de objeto inexistente.

Em processos de teste isolados, o áudio do Blender travou na saída normal depois da escrita dos resultados. O executor de teste encerrou o processo após a execução do script e preservou os códigos de erro. A instalação não contém esse encerramento forçado. Nenhuma janela de trabalho foi modificada.

### Provas com câmera fixa

| Guardião v6 | Guardião v7 |
|---|---|
| ![Perfil v6](verificacao/atualizacao/g6_perfil__full.png) | ![Perfil v7](verificacao/atualizacao/g7_perfil__full.png) |
| ![Outro perfil v6](verificacao/atualizacao/g6_perfil_oposto__full.png) | ![Outro perfil v7](verificacao/atualizacao/g7_perfil_oposto__full.png) |

Mesmo quadro 285, mesmas câmeras, material neutro, coleções do guardião e exclusão de nomes iniciados por Aura. A canela da v7 fica mais alinhada ao joelho e as chamas se concentram na bota. O topo do capacete continua plano. Os primeiros renders exibiam mãos do pirata, pedras e ondas indevidas por causa de chaves de visibilidade. Após a correção, as quatro vistas foram abertas e conferidas novamente.

A repetição de duas vistas do jarro com as câmeras salvas produziu pixels idênticos. Ao enquadrar um cubo maior com a câmera do jarro, o revisor sinalizou possível corte. A seleção de tarefa foi conferida manualmente com os casos do guia, incluindo reconstrução, abertura simples e objeto intencionalmente retangular. A descoberta local e os testes do Blender não demonstram como o Claude responderá a cada pedido futuro. Não houve nova geração paga, reprodução em tempo real ou teste no jogo.
