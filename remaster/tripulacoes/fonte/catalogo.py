"""Índice e verificação de integridade das entregas do lote."""
import json,re
from pathlib import Path
from lotes import lotes,imagens,nomes
from PIL import Image
root=Path(__file__).resolve().parents[1]
intro="""# Tripulações e personagens

50 personagens em pose T. No Blender, selecione uma peça para editá-la ou o grupo pai para mover um conjunto. A frente aponta para −Y e a origem fica no chão entre os pés. Cada GLB mantém a hierarquia das peças e incorpora os chanfros. Todos os modelos são estáticos, sem armadura.

Os números seguem a prancha original, da esquerda para a direita. A primeira linha vai de 01 a 03 e a segunda de 04 a 06. Robin e Morgan têm nomes próprios. As costas e os volumes ocultos foram interpretados a partir das vistas frontais. O machado do Morgan está no grupo Antebraço.R. As capas, cabelos e chapéus podem ser selecionados em separado.

"""
total=0
for i,folder in enumerate(lotes):
    base=root/folder
    names=nomes(i)
    metrics=json.loads((base/'medidas.json').read_text())
    assert set(names)==set(metrics)
    title=imagens[i][0].upper()+imagens[i][1:]
    if i==1:title='Nico Robin e Morgan'
    if i==3:title='Marinheiros capitães'
    intro+=f'## {title}\n\n![{title}]({folder}/frente.png)\n\n[Perspectiva]({folder}/perspectiva.png) · [Costas]({folder}/costas.png) · [Medidas]({folder}/medidas.json)\n\n'
    intro+='| Personagem | Editável | Exportado | Peças | Triângulos |\n|---|---|---|---:|---:|\n'
    for n in names:
        value=metrics[n]
        total+=value['malhas']
        intro+=f"| {n.replace('_',' ').title()} | [Blender]({folder}/{n}.blend) | [GLB]({folder}/{n}.glb) | {value['malhas']} | {value['triangulos']} |\n"
    intro+='\n'
intro+='''## Reprodução

Os scripts em fonte usam Blender 5.2. Para regenerar o lote, execute na pasta tripulacoes os comandos abaixo. O primeiro substitui os arquivos individuais. Preserve cópias das edições manuais antes de executar. As vistas auxiliares usam Python com Pillow e g++.

```bash
bash fonte/executar.sh modelar
bash fonte/executar.sh conferir frente 0 1 2 3 4 5 6 7 8
bash fonte/executar.sh encaixes
python3 -B fonte/vistas.py
python3 -B fonte/catalogo.py
```

A conferência frontal reabre cada Blender e reimporta os GLBs. O teste de encaixe usa proximidade entre caixas delimitadoras e pode deixar passar interseções internas. A pasta remaster está fora da importação automática do Godot.
'''
links=re.findall(r'\]\(([^)]+)\)',intro)
for link in links:
    path=root/link
    assert path.stat().st_size>0
    if path.suffix=='.png': Image.open(path).verify()
print(total,'peças',len(links),'links')
(root/'LEIA.md').write_text(intro)
