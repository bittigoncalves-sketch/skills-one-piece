# Shells Town • 20/12/2026
Cidade montada e 34 modelos avulsos em Blender e GLB. Vista marítima baseada
nas três imagens do pedido. Profundidade e costas inferidas. Entrega local em
`remaster/shells_town`, sem mudanças na campanha ou nas referências.

Ajustados apoio dos bastiões, da casa do cais e das árvores, trajetos das ruas
e variação das fachadas. Validados 35 pares, 35 importações no Godot 4.6.3 e
apoio dos elementos conforme o escopo do README. Nenhuma interseção detectada
entre moradias ou entre elas e escadas. Prévias em `previas/` e scripts em
`fonte/`. O GLB corresponde à versão sem mar.

## Arquivo de trabalho e documentação

Às 13h37, a montagem em Blender recebeu a coleção Mar. A versão com água
tem 458 raízes, incluindo o objeto adicional Mar do jogo. O GLB conserva 457.
O [guia de construção](../PROCESSO.md) registra como as imagens foram lidas,
quais parâmetros geraram a cidade e por que o mar entra por último.
O [inventário](../INVENTARIO.md) detalha as 34 peças.

Na revisão documental, a montagem foi reproduzida em uma pasta temporária
com os scripts comentados. Os arquivos de transformações e medidas ficaram
idênticos aos originais, assim como os 35 GLBs, byte por byte. A comparação dos 35 pares, os testes de apoio e
interseção e as 35 importações passaram novamente. A adição do mar à cópia
produziu as mesmas contagens de objetos das versões originais. A revisão das
prévias usou as imagens já renderizadas. As instruções estão no
[README](../README.md#validação-e-reprodução).
