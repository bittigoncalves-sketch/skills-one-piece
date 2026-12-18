# Mercado, fauna e bandos

Em 17/12/2026 as quatro ações de clique e Z, X, C e V foram revisadas antes da modelagem deste lote. [Índice com os arquivos e dimensões](../../comentarios/esgrima_mercado_fauna_e_bandos.md).

## Conteúdo e edição

São sete lojistas com seus expositores, sete barracas, Doll, três integrantes do bando de Krieg, quatro do bando de Kuro, três javalis, quatro macacos, um tigre, um cervo e duas poses da gaivota. As duas poses são modelos independentes. O código usa centímetros antes da conversão e escala por personagem. Os acessórios estão incluídos nas medidas. Os braços e pernas são peças rígidas. A hierarquia auxilia a edição, sem vinculação ao esqueleto da esgrima.

- `modelar.py` define as seções da geometria, materiais, pivôs e exportação.
- `fauna.py`, `pessoas.py` e `barracas.py` descrevem as peças. Os objetos de balcão compartilham funções com os expositores.
- `conferir.py` compara os arquivos e alimenta o renderizador `estudio.cpp`. As vistas usam os triângulos do GLB e iluminação de estúdio.
- `medidas/` guarda o tamanho em metros, a altura mínima, os nós e os triângulos de cada exportação.
- `catalogo.py` compõe a prévia e o índice. Para recriá-los, mantenha na pasta de referências as mesmas 20 imagens.

## Reprodução

A partir desta pasta, no Blender 5.2 em segundo plano. Gere em cópia se houver alterações manuais. Os comandos substituem as saídas, inclusive o catálogo. Em modelar.py e conferir.py, é possível passar o nome de uma pasta ou o nome de um modelo sem a extensão depois de `--` para filtrar.

```bash
mkdir -p /tmp/ficha
blender -b --factory-startup --python-exit-code 1 -P modelar.py --
g++ -std=c++17 -O3 -fopenmp estudio.cpp -o /tmp/ficha/estudio
OMP_NUM_THREADS=4 blender -b --factory-startup --python-exit-code 1 -P conferir.py --
python3 catalogo.py
```

O teste do Godot está em [verificar.gd](verificar.gd) e o resultado em [godot.log](godot.log). Para repetir, use um projeto de teste vazio, com os 33 GLBs desta pasta, os dois GLBs da esgrima e o script na raiz. Execute `godot --headless --import` e depois `godot --headless --script verificar.gd`. A separação preserva o .gdignore do remaster.

Os 35 arquivos foram instanciados no Godot 4.6.3. A primeira demonstração tinha 799 malhas. A [revisão da esgrima](../../personagem_base_de_esgrima/esgrima_basica/fonte/etapa.md) tem 252 e serve para revisão. Para uso do personagem, escolha esgrima.glb. As decisões de integração, colisão e desempenho em combate permanecem fora desta entrega.
