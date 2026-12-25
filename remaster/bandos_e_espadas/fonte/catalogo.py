"""Gerar índice com as medidas das malhas reimportadas e verificar arquivos."""
from pathlib import Path
from lotes import nomes,lotes,imagens
import json,re
from PIL import Image
root=Path(__file__).resolve().parents[1]
titles=['Espadas','Bando do Buggy','Koby, Usopp e Sanji','Bando do Arlong','Secundários do Arlong','Secundários do Buggy']
text="""# Bandos e espadas

17 personagens em pose T e seis espadas, todos com peças editáveis e sem esqueleto. Use o Outliner do Blender para selecionar um grupo e mover as peças juntas. A frente dos modelos aponta para −Y. A origem dos personagens está no chão. Nas espadas, o grupo Espada tem o pivô na empunhadura e a origem do arquivo fica na base do pomo.

A ordem é a de cada prancha de Downloads, da esquerda para a direita e de cima para baixo. Os três secundários do Buggy não tinham nomes na prancha e receberam números. As seis espadas seguem a imagem, sem bainhas. As costas e a profundidade são interpretações das vistas disponíveis.

"""
total=0
for i,folder in enumerate(lotes):
    d=root/folder
    metrics=json.loads((d/'medidas.json').read_text())
    assert set(metrics)==set(nomes(i))
    text+=f'## {titles[i]}\n\nReferência em Downloads — `{imagens[i]}.png`\n\n![{titles[i]}]({folder}/frente.png)\n\n[Perspectiva]({folder}/perspectiva.png) · [Costas]({folder}/costas.png) · [Medidas]({folder}/medidas.json)\n\n'
    text+='| Modelo | Fonte | Exportação | Peças | Triângulos |\n|---|---|---|---:|---:|\n'
    for n in nomes(i):
        v=metrics[n]
        total+=v['malhas']
        text+=f"| {n.replace('_',' ').title()} | [Blender]({folder}/{n}.blend) | [GLB]({folder}/{n}.glb) | {v['malhas']} | {v['triangulos']} |\n"
        for view in ['frente.png','perspectiva.png','costas.png','medidas.json']:
            assert (d/view).stat().st_mtime >= (d/(n+'.glb')).stat().st_mtime,(n,view)
    text+='\n'
text+='''## Regeneração

Os comandos abaixo usam Blender 5.2, Python com Pillow e g++. O primeiro substitui os arquivos editáveis e GLBs. Preserve alterações manuais antes de executá-lo.

```bash
bash fonte/executar.sh modelar
bash fonte/executar.sh conferir frente 0 1 2 3 4 5
bash fonte/executar.sh encaixes
python3 -B fonte/vistas.py
python3 -B fonte/catalogo.py
```

O teste de encaixe mede a proximidade das caixas delimitadoras. A conferência reabre cada fonte, compara a hierarquia e renderiza os GLBs reimportados. O lote fica separado do jogo.
'''
links=re.findall(r'\]\(([^)]+)\)',text)
for link in links:
    p=root/link
    assert p.stat().st_size
    if p.suffix=='.png':Image.open(p).verify()
(root/'LEIA.md').write_text(text)
print(len(links),'links e',total,'peças')
