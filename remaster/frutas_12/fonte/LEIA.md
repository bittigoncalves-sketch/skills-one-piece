# Fonte das frutas

Use o diretório desta ficha como pasta de trabalho. O gerador lê `../../corpo_original/corpo_original.blend`. A variável BASE permite apontar para outra cópia da base. O lote grava novamente os arquivos das frutas selecionadas em `../../0.1`. Preserve alterações manuais antes de regenerar.

Em Linux com Blender 5.2, Python 3, g++, ffmpeg e ffprobe disponíveis, execute os comandos abaixo. Para uma única fruta, passe apenas seu nome curto a lote.sh. A opção adicional `rapido` pula os MP4 e mantém as prévias em PNG.

```bash
mkdir -p /tmp/fr12
g++ -O3 -ffast-math -fopenmp -std=c++17 estudio.cpp -o /tmp/fr12/estudio
bash lote.sh atsu bara batto gasu mochi noro numa ori oto shiro susu yuki
blender -b --factory-startup -noaudio -t 3 --python-exit-code 1 -P costas.py
python3 -B relatorio.py
python3 -B indice.py
blender -b --factory-startup -noaudio -t 3 --python conferir.py
```

O Blender mantém corpo e efeitos sincronizados na linha do tempo. O GLB reúne uma animação independente por marcador. A escala de repouso entre 0,0001 e 0,00039 mantém a trilha durante a troca de animação. A prévia usa o rasterizador adaptado do treino de katana. Refaça a miniatura de conjunto em remaster com os 12 PNGs de fruta se mudar os modelos.

Para testar no Godot 4.6.3, crie um projeto temporário vazio e passe os caminhos absolutos das pastas das frutas depois de `--`. Exemplo para a Atsu, com o executável godot disponível no PATH.

```bash
teste=$(mktemp -d)
echo 'config_version=5' > "$teste/project.godot"
XDG_DATA_HOME="$teste/dados" godot --headless --path "$teste" -s "$PWD/verificar.gd" -- "$(realpath ../../0.1/atsu_atsu)"
```

## Comentários das técnicas

Cada Blender tem o texto interno **00 · Guia de técnicas** e uma ficha numerada por movimento. Abra a área de trabalho Scripting e escolha o texto pelo seletor do Editor de Texto. O arquivo continua legível mesmo sem a galeria. Os dois F da Shiro aparecem com os respectivos estágios.

O arquivo `tecnicas.py` reúne função, movimento, proposta de integração e teste de cada ação. As chaves seguem `previa` em `clipes.json`. Em `efeitos.py` os comentários antes dos blocos explicam a função de cada índice. `fichas.py` formata os mesmos textos nos arquivos editáveis e na galeria.

Depois de alterar os textos, `python3 -B indice.py` atualiza a galeria, o índice Markdown, os 12 guias em `comentarios` e os 12 arquivos `LEIA.md` nas pastas das frutas. Esse comando preserva os arquivos binários. A geração pelo Blender incorpora as fichas na cena antes de salvar. O verificador compara os textos após reabrir cada arquivo.

## Câmera por trás

Para refazer só esse ângulo, compile o estúdio e execute a partir de `costas.py` no bloco acima. Para uma fruta, acrescente `-- shiro`, por exemplo. Cada processo recebe um quadro de cada vez. O script lê as cenas existentes e grava MP4, capa PNG e medições JSON em `previas/costas`. Ele preserva as cenas e as prévias de estúdio.

O arquivo `visao.py` guarda as observações visuais de cada ação. A câmera de referência está em `costas.py`. O rasterizador em `estudio.cpp` usa perspectiva quando o terceiro valor da câmera indica o campo de visão com sinal negativo. O script `relatorio.py` lê a contagem de pixels por quadro e publica [a comparação](../../comentarios/visao_terceira_pessoa.md). A inspeção visual considera também o brilho, o fundo e a silhueta. Se mudar a animação ou o enquadramento, reveja essas observações e os destaques do relatório.

A galeria local abre por trás. Os controles **Por trás** e **Estúdio** alternam os vídeos. A seção **Como funciona e o que se vê por trás** reúne o nome da ação no GLB, os quadros, a execução, a observação da câmera e as propostas para o jogo.
