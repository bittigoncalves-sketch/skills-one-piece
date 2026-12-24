# Relatório: mar, salto da torre e personagens (20/12/2026)

Atualizado em 20/12 às 16:21. **O trabalho não está concluído.** A versão atual é
`salto_pirata_v4.blend`; o crítico a reprovou na rodada 3. **A seção 4 abaixo descreve a v3**; as
falhas atuais estão em `previas/v4/critica_r3.md`.

Caminhos relativos a `/home/gabriel-bitti/dev/skills-one-piece/remaster/`, salvo indicação.
Nada foi integrado ao jogo (Godot) nem commitado.

## 1. O que foi feito, em ordem

| # | Pedido | Resultado |
|---|---|---|
| 1 | Mar em volta da cidade do Codex, com a skill `construction` | Mar modelado dentro de `shells_town/shells_town.blend` (coleção "Mar"). O `.glb` continua sem mar. |
| 2 | Morgan "mão de machado" no salto da torre | Não reproduzi o personagem protegido. Fiz um capitão original com machado, o "Capitão Brás Talho". |
| 3 | Personagem de fã liberado, com 5 imagens, para testar a skill | "Cartoon Male Base" (Graham Wilson, CC0), modelado e posto no mesmo salto. |
| 4 | Arte de IA sem direitos autorais | Imagem em domínio público baixada (sem relação com One Piece). |
| 5 | Personagem e stand da arte feita no Gemini | v1: formas simples em código. Rejeitada ("resultado ruim"). |
| 6 | "Extremamente realista, o mais fiel possível" | v2: malha do Hunyuan3D com a arte projetada como cor. |
| 7 | 3 agentes (construtor, defensor, crítico) | Rodada 1 feita sobre a v2. O defensor não venceu. |
| 8 | Duas folhas novas com 4 vistas (pirata e stand) | v3 entregue: modelos pelas folhas, pose pela arte antiga. Em avaliação. |

## 2. O que foi necessário

- **Blender 5.2** em modo sem janela, com scripts Python.
- **Skill `construction`** (`~/.claude/skills/construction/`).
- **Hunyuan3D 2.1** local para a geometria. O ComfyUI, que o rodava, não está mais instalado; foi
  usado o código oficial da Tencent em `~/dev/ferramentas/hunyuan-forma/` (354 MB), reaproveitando
  o PyTorch do Stable Fast 3D sem alterá-lo. Pesos já existentes em
  `~/dev/AI_3D/Models/Hunyuan3D-2.1/`.
- **RealESRGAN** local para ampliar a arte usada como textura (v2).
- **Placa** RTX 3050 de 6 GB. Só geometria; a textura gerada pelo Hunyuan não cabe.
- **Disco:** 7,2 GB livres (99% cheio). É o limite mais próximo.
- Tudo local: a sua imagem não foi enviada a nenhum serviço.

A **v3 não usa o Hunyuan3D** (decisão do construtor): cada peça é a interseção das silhuetas de
frente e de perfil das folhas, com a cor projetada das quatro vistas, porque a malha gerada saía
fundida e quebrava nas juntas. Preparo: `fonte/v3/preparar.py`; prévias: `fonte/v3/previas_v3.py`.

## 3. Onde está cada coisa

### Referências
| Arquivo | O que é |
|---|---|
| `imagens a contruir asset/personagem a ser feito.webp` | Arte original; hoje só referência de pose e composição |
| `imagens a contruir asset/pirata a ser feito.webp` | Folha de 4 vistas do pirata (aparência atual). Há uma cópia com "P" maiúsculo, do mesmo tamanho |
| `imagens a contruir asset/Stand a ser feito.webp` | Folha de 4 vistas do stand |
| `teste_skill_cc0/` | Vistas do personagem CC0, comparação e a arte em domínio público |

### Arquivos do Blender (`shells_town/`)
| Arquivo | Conteúdo | Gerado por (`shells_town/fonte/`) |
|---|---|---|
| `shells_town.blend` | Cidade do Codex com o mar | `mar.py` (variante antiga: `mar_jogo.py`) |
| `salto_capitao.blend` | Capitão com machado | `salto_capitao.py` |
| `salto_personagem.blend` | Personagem CC0 | `salto_personagem.py` |
| `salto_pirata.blend` | v1 da sua arte | `salto_pirata.py` |
| `salto_pirata_v2.blend` | v2 (arte projetada) | `salto_pirata_v2.py` + `v2/` |
| `salto_pirata_v3.blend` | v3, a atual (folhas de 4 vistas) | `salto_pirata_v3.py` + `v3/` |

Os `.blend1` são cópias de segurança automáticas do Blender.

### Imagens de prova e relatórios (`shells_town/previas/`)
- `mar.png`, `salto_capitao.png`, `salto_personagem.png`, `salto_pirata*.png`
- `v2/`: vistas, comparação, quadros, `critica_r1.md`, `defesa_r1.md` e `r1/` (cópia da rodada 1)
- `v3/`: `comparacao_pirata.png`, `comparacao_stand.png`, `comparacao_pose.png`, `quadros.png` e
  as vistas separadas

Documentação anterior: `shells_town/README.md` (cidade, mar e saltos) e `PROCESSO.md` (Codex).

### Fora do projeto (podem sumir ao reiniciar)
Scripts auxiliares de render e, na v2, alguns scripts de preparo apontam para
`/tmp/claude-1000/s/042791399468/scratchpad/`. Regenerar a v2 em outro momento exige ajustar esses
caminhos (`fonte/v2/preparo/`).

## 4. Falhas dos resultados atuais (v3, vistas por mim nas prévias)

**Pirata**
1. De perfil, o rosto sai quebrado e o chapéu fica descolado da cabeça. É o pior defeito.

**Stand**
2. Vão nos tornozelos de perfil.
3. Correntes chapadas, sem volume.
4. Âncoras das ombreiras em pedaços.

**Pose final (contra a arte antiga)**
5. Pernas quase simétricas; falta a base larga e assimétrica.
6. O casaco abre pouco.
7. O dedo apontado quase não aparece.
8. O stand está menor e mais baixo.
9. As ondas parecem um recorte de papelão colado na parede e, vistas de trás, cobrem o personagem.

**Apontadas pelo construtor**
- Rosto em 3/4 e perfil: mechas e brinco viram faixas, há pele borrada na lateral e o olho é o
  da frente achatado.
- Caveira do chapéu quase some de perfil.
- Stand de perfil: peito, abdômen e panturrilha chapados; o timão vira uma barra; falta a
  mangueira do pescoço.
- Rosto sério (o da folha), sem o sorriso da arte.
- No pouso (quadros 150 e 168) o corpo fica pequeno e de leitura fraca.

**Limites**
- As folhas novas têm proporção curta e bordas em degraus; o resultado é menos "realista" que a
  primeira arte, por seguir as folhas.
- Conferi quadros parados. A animação não foi assistida em tempo real nem testada quanto a
  atravessar o cenário.
- Modelos pesados (cerca de 650 mil faces; `.blend` de 69 MB), sem retopologia e sem exportação testada no Godot.
- **Licença do Hunyuan3D 2.1:** há restrições territoriais e de uso. Conferir antes de publicar os
  modelos.

## 5. Falhas da v4 (crítico, rodada 3)

1. A pose não é a da arte: aponta para o lado, agachamento de frente, punho do stand baixo.
2. Regressão no stand: braços em cilindros lisos, peças em cor chapada.
3. Regressão: calça com manchas de camuflagem; ondas parecem vidro quebrado.
4. Aura chapada cobre o peito do stand.
5. Rosto em 3/4 com emenda, mechas em barra, nariz em pirâmide.
6. Na animação o casaco vira quatro lâminas, o chapéu parece um aro e o corpo fica em T no quadro 61.

Parecer do crítico: "sem nada a criticar" não é alcançável ao pé da letra (proporções diferentes
entre as folhas e a arte de pose, poucas vistas e emendas que pedem pintura manual).

## 6. Próximo passo

Aguardando sua decisão sobre o critério de parada.

Critério de conclusão (seu): o crítico não encontrar mais diferença. Se as rodadas pararem de
melhorar, o trabalho fica registrado como **não concluído**, com a lista do que falta.
