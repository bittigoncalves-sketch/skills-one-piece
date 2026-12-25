Revisão de 17/12/2026 concluída sobre a base de 69 ossos e Espada 01. Oito clipes, cena de demonstração, vídeo e reimportação conferidos. A base original foi preservada.

## Revisão das pranchas

Oito ações no mesmo rig, frente em −Y, a 30 quadros/s. Para editar movimentos use esgrima.blend. Para ver o alvo, teleporte e efeitos, abra visualizar_esgrima.blend ou esgrima.mp4. O GLB mantém o corpo cinza e a espada da base, as 20 ações herdadas e as oito de esgrima. O deslocamento de 2,10 m do V fica no pai da demonstração. Assim o clipe local pode acompanhar um destino escolhido pelo jogo.

| Ação | Intervalo na prévia | Contato no alvo |
|---|---|---|
| Direita → esquerda | 1–30 | 15 |
| Esquerda → direita | 30–59 | 44 |
| Descendente | 59–88 | 73 |
| Ascendente | 88–117 | 102 |
| Z, uma onda | 117–165 | 154 |
| X, quatro ondas | 165–227 | 204, 211, 218, 225 |
| C, onda gigante | 227–290 | 274 |
| V, teleporte e quatro impactos | 290–362 | 313, 320, 329, 338 |

Gerar novamente substitui os arquivos do lote. A partir de esgrima_basica, rode os comandos em ordem.

```bash
blender -b --factory-startup -P fonte/animar.py -- glb
blender -b --factory-startup -P fonte/conferir.py
blender -b --factory-startup -P fonte/glb.py
bash fonte/video.sh
```

medidas.csv acompanha a geometria da cena. reimportacao.json guarda o primeiro e o último quadro e os erros máximos em metros de pega, Y da mão e Y da ponta no GLB. Os dois últimos são locais ao pai. A demonstração não executa lógica de cliques, danos, seleção ou imobilização.

## Demonstração portátil

`visualizar_esgrima.glb` tem uma animação contínua com o cenário, o alvo e os efeitos. No arquivo destinado ao jogo, `esgrima.glb`, o V está no lugar. Para gerar a demonstração depois de animar.py, execute em sequência.

```bash
blender -b --factory-startup -P fonte/demonstracao.py
python3 fonte/unir_cena.py
blender -b --factory-startup -P fonte/conferir_demo.py
```

A cópia de exportação reduz os efeitos inativos à escala 0,0001 para evitar matrizes nulas. A união mantém 788 canais sob a mesma linha do tempo. A conferência das 362 poses mede a posição do alvo, o deslocamento no V e o encaixe da espada. A iluminação do vídeo depende do renderizador de prévia. A versão anterior está em [esgrima_anterior.zip](../../esgrima_anterior.zip).

## Fio, postura e efeitos

[Vídeo normal](../esgrima.mp4) · [Um terço da velocidade](../esgrima_lenta.mp4) · [Quadros selecionados](../previa.png) · [Cópia anterior ao ajuste do fio](../../esgrima_antes_do_fio.zip)

A lâmina se orienta pelo movimento do terço externo. O código projeta a velocidade de um ponto a 61 cm da empunhadura no plano perpendicular ao eixo da espada e alinha o vetor do dorso ao gume com essa projeção. A rotação axial ocorre antes do contato e entre cortes alternados. O alvo da demonstração reage ao impacto. Nas técnicas à distância o contato da onda ocorre depois do lançamento.

Foram medidos 14 cortes, incluindo os lançamentos. A janela cobre dois quadros para cada lado do corte, ou um para X e V. O desvio máximo no GLB foi 0,028° na janela e 0,0198° no quadro central. Os valores são amostras a 30 quadros/s. A mão livre percorre de 48 a 56 cm entre seus extremos em relação ao ombro. O pé de apoio ficou fixo no espaço local. O avanço do outro pé foi de 5,4 ou 8,5 cm conforme o movimento.

O rastro afila a partir do dorso e usa posições anteriores da espada. O Z desenha uma onda inclinada, o X alterna quatro ondas com tamanhos diferentes e o C expande uma crista dourada junto ao solo. O V tem rastros violetas, vultos e um arco ascendente. As faixas animadas usam formas relativas com UV longitudinal e materiais visíveis dos dois lados.

A demonstração passou de 799 para 252 malhas no teste do Godot, sem medição de FPS. O arquivo de demonstração reúne cenário, personagem, alvo e efeitos para revisão. As 37 malhas com formas animadas incluem 14 rastros, seis ondas, 14 contatos e três arcos de ruptura. A comparação de 501 amostras dos extremos das malhas entre Blender e GLB ficou abaixo de 0,001 mm. O teste percorreu os clipes no Godot em projeto temporário. A importação registrou restrição na abertura do servidor TCP do editor. A execução local passou.

### Verificações

- [Medição anterior](fio_antes.json) · [Blender atualizado](fio_blender.json) · [GLB atualizado](fio_glb.json)
- [Amostras dos efeitos](vfx_glb.json) · [Resultado do Godot](godot_esgrima.log)
- Rode os três comandos abaixo depois da exportação. Para conferir o Godot, copie os dois GLBs e verificar_esgrima.gd para a raiz de um projeto temporário e execute `godot --headless --import` e `godot --headless --script verificar_esgrima.gd`.

```bash
blender -b --factory-startup -P fonte/conferir_fio.py
blender -b --factory-startup -P fonte/conferir_fio.py -- glb
blender -b --factory-startup -P fonte/conferir_vfx.py
```

## Revisão de ritmo, duas mãos e efeitos (17/12/2026)

Começada pelo Codex (parou por limite de uso) e conferida pelo Claude. Onde esta seção divergir do texto acima, ela vale.

- Ritmo 1,5× em todas as oito ações: a cena roda a 45 q/s (as 20 animações herdadas mantêm a duração; `ritmo.py` reajusta o relógio no GLB do jogo). Clipes: cortes 1–4 = 0,64 s; Z 1,07 s; X 1,38 s; C 1,40 s; V 1,60 s.
- Duas mãos no cabo no corte de cima e no C; o cabo foi prolongado só nesta cópia (pomo recuado), a espada original não mudou.
- `Sword Trail NNN` (preso à lâmina, some logo depois) e `Slash VFX NNN` (arco luminoso exagerado): 14 de cada.
- Conferido: `conferir.py`, `conferir_fio.py`, Godot (8 clipes, 51 efeitos com variação) e vídeo novo. Falta aprovação visual do dono e integrar ao jogo.

**No jogo (17/12/2026):** depois de regerar `esgrima.glb`, rodar `godot --headless --path . -s tools/bake_esgrima.gd`. Atenção: as ações atacam para +Z, as costas do esqueleto; o conversor espelha. Se o rig for refeito virado certo, tirar o espelhamento de lá.
