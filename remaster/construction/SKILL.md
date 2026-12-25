---
name: construction
description: "Modelar, reconstruir ou revisar objetos, personagens, veículos e cenários 3D editáveis no Blender (.blend). Usar para interpretar referências, refinar blocagens, comparar versões e testar encaixes e apoios. Excluir abertura simples, conversão sem remodelagem, interface, programação de golpes e imagem 2D isolada."
---

# Construction • modelagem no Blender

Aplique estas orientações somente à modelagem ou revisão solicitada. Ao terminar ou mudar de tarefa, encerre este fluxo. Se o pedido for analisar, preserve as fontes e limite a entrega ao diagnóstico e às provas. Herde o modelo e o esforço da sessão. Para dúvidas sobre ativação e escopo, veja [configuração no Claude Code](references/CLAUDE_CODE.md).

## Durante esta skill

- Suspenda os atalhos de acabamento por pressa ou economia de tokens. Economize nas repetições do relato. Preserve análise visual, modelagem, correções e prova do resultado. Se precisar continuar depois, registre o que já existe e a próxima correção.
- Cubos, voxel, low poly, Blockbench, teto de polígonos, decimação e texturas pequenas não são padrões de produção. Aplique restrições explícitas do pedido ou do destino. Se o orçamento for aberto, resolva a forma e meça antes de reduzir. Preserve a fonte detalhada e faça otimizações em uma derivação.
- No novo arquivo de autoria desative **Simplify** em Render Properties (`scene.render.use_simplify = False`). Em trabalho existente faça a comparação em cópia. Honre configurações que o usuário pediu para preservar. Não altere preferências do Blender, regras, hooks, modelo, esforço ou limites do Claude.
- Para conferir as referências sem a redução local de imagem, execute `python3 "${CLAUDE_SKILL_DIR}/scripts/referencia.py" "/caminho/da/imagem.png"` e abra com Read o caminho impresso. A cópia privada com `__full` conserva os bytes. Use apenas em imagens locais autorizadas. Se o visualizador ainda reduzir a imagem, examine recortes nativos das regiões críticas. Não defina variáveis globais.
- Use o [guia de construção](references/GUIA.md) desta pasta. Leia as seções de leitura visual, a técnica do objeto e os testes aplicáveis antes de fechar a forma. Para jogos, mantenha os requisitos artísticos e técnicos reais do projeto.

## Produção

1. **Confira o pedido e os arquivos.** Localize referências, versão do Blender, fonte editável, objeto principal, peças móveis, unidade, câmera, tamanho final e destino. Prossiga com hipóteses reversíveis documentadas. Proteja arquivos existentes e sessões com trabalho não salvo.
2. **Estude antes de gerar.** Abra as referências e anote as relações que identificam a peça, os vazios, materiais, seções e detalhes observáveis. Separe inferência de observação. Escolha um perfil, um detalhe de contato e uma vista que possa desmentir a primeira leitura. Se só houver texto, derive critérios visuais do uso e do estilo.
3. **Construa em camadas.** Use primitivas para proporção. Depois modele contornos, contraformas, espessura, junções e mudanças de seção. Se a referência exigir curvas e o resultado ainda for um arranjo de caixas, volte à malha. Adicionar chanfros uniformes, ruído ou subdivisão por si só não soluciona a forma.
4. **Faça uma prova intermediária.** Compare a silhueta sem pintura, o perfil mais difícil e uma vista oblíqua. Em peças assimétricas, examine os dois lados. Se a identidade sumir sem textura, resolva os volumes que deveriam mudar contorno, encaixe ou sombra antes de repetir peças. Preserve detalhes intencionalmente gráficos.
5. **Finalize.** Trabalhe normais, materiais, transições e detalhes funcionais à escala. Organize coleções, nomes, pivôs, modificadores e curvas editáveis. Empacote recursos permitidos ou documente dependências. Salve o .blend real. Exporte formatos adicionais somente se pedidos ou exigidos pelo projeto.
6. **Reabra e avalie.** Gere as vistas em uma pasta nova. Abra cada PNG, confira o alvo, os cortes e o JSON. Compare versões na mesma câmera. Confira separadamente a semelhança à referência, o enquadramento final e o funcionamento. Um acerto na pose não comprova o apoio. Se um recorte errar o alvo, repita a prova antes de concluir.

```bash
blender -b --factory-startup --disable-autoexec "/caminho/modelo.blend" --python-exit-code 1 --python "${CLAUDE_SKILL_DIR}/scripts/revisar.py" -- "/caminho/prova-01" --vistas frente tres_quartos perfil perfil_oposto costas --lado 1400
```

Para a prova de forma, acrescente `--neutro`. Isole com `--colecao "Nome"`. Na versão seguinte use `--enquadramento "/caminho/prova-01/revisao.json"` com as mesmas vistas. Se a execução falhar, corrija a causa ou faça verificações equivalentes no Blender.

**Apoios e movimento.** Delimite os trechos em que cada peça deve tocar a superfície. Meça cada apoio independentemente, incluindo os quadros entre poses. Para malhas sobre piso use [apoios.py](scripts/apoios.py) conforme a seção 6 do guia. Examine os extremos e intervalos apontados. Em outras articulações, confira pivô, deformação, interseção e folga durante o movimento. Compare com a versão anterior e repita os testes após corrigir. Não aprove um filme inteiro por amostragem.

**Entregue** o caminho do .blend, vistas úteis, diferenças concretas corrigidas, hipóteses e testes feitos. Só declare integração quando testada no destino. O [exemplo de perfil e curva](scripts/jarro.py) é opcional para estudo. Nunca o entregue no lugar da peça solicitada.

Pedido recebido para esta tarefa

$ARGUMENTS
