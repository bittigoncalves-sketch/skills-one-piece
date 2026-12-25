# Shells Town

Abra [shells_town.blend](shells_town.blend) para editar a ilha montada ou use
[shells_town.glb](shells_town.glb) para importar a cena. A pasta [pecas](pecas/)
contém 34 modelos avulsos em ambos os formatos.

## Entender como a cidade foi feita

- [Processo de construção](PROCESSO.md) mostra as referências ao lado dos renders,
  explica a leitura das imagens e registra datas, ferramentas, parâmetros,
  decisões, ajustes e limites dos testes.
- [Inventário dos 34 modelos](INVENTARIO.md) reúne medidas externas, quantidades,
  arquivos individuais e a posição de cada modelo na lista de montagem.
- [Registro das etapas](fonte/etapa.md) resume as verificações da exportação
  e a inclusão posterior da água no arquivo de trabalho.

![Shells Town vista do mar](previas/frente.png)

## Mar

![Shells Town com o mar modelado](previas/mar.png)

O [Blender da cidade](shells_town.blend) tem na coleção **Mar** um mar modelado a partir das três referências:
água em faixas com espuma no contorno real da costa, traços no plano médio, ondas em degraus em três anéis mais
o primeiro plano, e a esteira do batel. Espaço anima o sobe e desce das ondas. Cada onda é um objeto que pode
ser movido, girado ou duplicado. Cores, alturas e posições estão em [mar.py](fonte/mar.py); rodá-lo de novo
**substitui** a coleção Mar. [mar_jogo.py](fonte/mar_jogo.py) troca pelo mar do jogo (shader do oceano).
O [GLB](shells_town.glb) continua sem água.

## Localizar uma peça

As pranchas mostram o nome de cada arquivo. A escala de enquadramento varia por peça.

- [Nove casas e sobrados e três árvores](previas/casas_e_arvores.png)
- [Torres, edifícios militares, muralhas, batel e acessórios](previas/fortaleza_e_costa.png)
- [Oito patamares e escadarias laterais](previas/terreno_e_escadas.png)

Veja também a [perspectiva](previas/perspectiva.png), a [planta](previas/planta.png),
o [casario](previas/casario.png), a [fortaleza](previas/quartel.png) e as
[costas da ilha](previas/costas.png).

## Editar no Blender

1. No Outliner, abra a coleção correspondente, como **Casario** ou **Vegetação**.
   Selecione o objeto pai com o nome da peça para mover tudo junto. Por exemplo,
   mover a raiz de uma casa leva consigo porta, cobertura, paredes e esquadrias.
2. Expanda o pai para editar só uma parte. As cópias usam a mesma malha.
   Para remodelar só uma cópia, faça uma cópia independente dos dados da malha
   pelo contador de usuários ao lado do nome da malha.
3. As cores estão no atributo de cor **Cor**. Use a visualização de material
   ou a vista sólida com a cor de vértice. No GLB as cores ficam em `COLOR_0`.
   A cena dispensa texturas externas e não tem UVs para pintura.
4. Uma unidade corresponde a um metro. No Blender o mar fica em Z = 0 e a frente
   da cidade aponta para −Y. A exportação usa Y para cima. Os patamares preservam
   o mesmo eixo horizontal da ilha para que possam ser empilhados. As escadas
   começam no primeiro degrau e sobem 5,5 m em 10,65 m de avanço. Na orla,
   três módulos foram redimensionados para alcançar o nível do mar.

## Origem e limites

As três imagens da pasta vizinha `imagens a contruir asset` orientam o perfil da
ilha, a distribuição em terraços e os detalhes das fachadas. Profundidade, medidas,
costas e partes ocultas foram interpretadas. O batel faz parte da montagem.
Céu, mar e iluminação das prévias são elementos de apresentação.

Os edifícios são exteriores estáticos. Não há interiores jogáveis, colisões, navegação
ou integração à campanha. A pasta remaster fica fora da importação automática.
O teste isolado de importação não mede o desempenho durante a partida.

## Validação e reprodução

A cidade exportada contém 457 raízes, incluindo 66 moradias, 136 árvores e 24 escadarias.
São 135 malhas distintas, 952 objetos de malha e 461.500 triângulos contando as
repetições. [Medidas por arquivo](fonte/medidas.json) e [transformações](fonte/montagem.json)
registram a montagem. Cada transformação lista nome, X, Y, Z, rotação em radianos e escala.

**Para reproduzir sem sobrescrever o trabalho atual**, abra um terminal Bash
nesta pasta e prepare uma cópia temporária. Os scripts usam caminhos relativos à
própria localização. Os comandos seguintes na mesma sessão trabalham na cópia.

```bash
destino=$(mktemp -d)
mkdir -p "$destino/shells_town/pecas" "$destino/shells_town/previas" "$destino/mar"
cp -R fonte "$destino/shells_town/"
cp ../mar/mar_do_jogo.blend "$destino/mar/"
cd "$destino/shells_town" || exit 1
```

Use o Blender 5.2 em segundo plano. O gerador substitui a montagem e os modelos
avulsos na pasta em que está instalado. A verificação de pares exige a mesma
hierarquia no Blender e no GLB. O teste de apoio trata as raízes como elementos
da ilha. As prévias criam seu próprio oceano. Por isso, **execute essas etapas
antes de acrescentar o mar animado**. O catálogo lê as peças independentes.

```bash
blender -b --factory-startup --python-exit-code 1 --python fonte/modelar.py
blender -b --factory-startup --python-exit-code 1 --python fonte/verificar.py
blender -b --factory-startup --python-exit-code 1 --python fonte/apoio.py
blender -b --factory-startup --python-exit-code 1 --python fonte/previas.py -- todas
blender -b --factory-startup --python-exit-code 1 --python fonte/catalogo.py
blender -b --factory-startup --python-exit-code 1 --python fonte/mar.py   # mar modelado; rode sempre depois de modelar.py
```

A comparação dos 35 pares verifica nomes, vínculos, contagens de triângulos e
atributos exportados. O teste de apoio verifica os centros das peças terrestres
exceto escadas, rochedos e terreno, além da base de casas, quartéis, guaritas e
bastiões. Também verifica interseções entre moradias e entre moradias e escadas.

Para testar os GLBs no Godot 4.6.3, continue na mesma cópia. Os comandos criam
um projeto vazio para [conferir.gd](fonte/conferir.gd). Substitua `godot` pelo
caminho do executável se ele não estiver no PATH.

```bash
mkdir -p "$destino/godot"
printf 'config_version=5\n' > "$destino/godot/project.godot"
cp fonte/conferir.gd "$destino/godot/"
godot --headless --path "$destino/godot" --script res://conferir.gd -- "$PWD"
```

O teste instancia cada GLB em memória e confere a quantidade de malhas, as
transformações e o uso da cor de vértice pelo material. [Registro da execução](fonte/godot.txt).

## Salto do Capitão Brás Talho

[salto_capitao.blend](salto_capitao.blend) é uma cópia da cidade com um personagem original de braço-machado e a
animação de 8 s (240 quadros, 30 q/s): torre (1), salto (58), impacto (130), rosto erguido (188). Gerado por
[salto_capitao.py](fonte/salto_capitao.py), que sobrescreve esse arquivo. [Quadros](previas/salto_capitao.png).

## Salto com o personagem base (CC0)

[salto_personagem.blend](salto_personagem.blend) repete o salto com o "Cartoon Male Base" de Graham Wilson (CC0),
reconstruído das vistas em [referências](../teste_skill_cc0/referencias/). [Comparação](../teste_skill_cc0/comparacao__full.png)
e [quadros](previas/salto_personagem.png). Gerado por [salto_personagem.py](fonte/salto_personagem.py).

## Salto do Capitão do Leme e o guardião

[salto_pirata.blend](salto_pirata.blend): capitão pirata e guardião espiritual modelados da arte
`../imagens a contruir asset/personagem a ser feito.webp`, com o mesmo salto e pouso; 285 quadros, guardião no 208.
[Comparação com a arte](previas/salto_pirata_comparacao.png) e [quadros](previas/salto_pirata.png).
Gerado por [salto_pirata.py](fonte/salto_pirata.py). Costas e perfis foram inferidos (a arte só mostra a frente).
