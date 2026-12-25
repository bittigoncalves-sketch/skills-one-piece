"""Põe o mar do jogo (de remaster/mar/mar_do_jogo.blend) em volta de Shells Town e salva o .blend.
    blender -b --factory-startup --python-exit-code 1 --python fonte/mar.py
Rodar de novo depois de `modelar.py`, que recria a cidade sem o mar. Pode rodar várias vezes: troca o mar anterior."""
import bpy
from pathlib import Path

# Etapa posterior à exportação e às prévias da ilha. O GLB permanece sem água.
# O script salva no caminho do próprio arquivo de trabalho. Preserve edições manuais.
RAIZ = Path(__file__).resolve().parents[1]
CIDADE = RAIZ / 'shells_town.blend'
FONTE = RAIZ.parent / 'mar' / 'mar_do_jogo.blend'
NOME = 'Mar do jogo'

if Path(bpy.data.filepath) != CIDADE:
    bpy.ops.wm.open_mainfile(filepath=str(CIDADE))
cena = bpy.context.scene

# remove o mar de uma rodada anterior
for dados in (bpy.data.objects, bpy.data.meshes, bpy.data.node_groups, bpy.data.materials):
    for item in [i for i in dados if i.name == NOME or (i.name == 'Mar' and dados != bpy.data.objects)]:
        dados.remove(item)
if 'Mar' in bpy.data.collections:
    bpy.data.collections.remove(bpy.data.collections['Mar'])

# A biblioteca contém também navios. A montagem usa somente o grupo de nós
# do mar e suas dependências, incorporados localmente com link=False.
with bpy.data.libraries.load(str(FONTE), link=False) as (origem, destino):
    destino.node_groups = [NOME]
grupo = destino.node_groups[0]

colecao = bpy.data.collections.new('Mar')
cena.collection.children.link(colecao)
mar = bpy.data.objects.new(NOME, bpy.data.meshes.new('Mar'))
colecao.objects.link(mar)
mod = mar.modifiers.new(NOME, 'NODES')
mod.node_group = grupo

# contorno da ilha na linha d'água (medido em patamar_00): x -98..119, y -58..104
# O retângulo aproxima a costa e orienta o raso. O centro não coincide com a
# origem do mundo porque a ponta leste se prolonga mais que a costa oeste.
valores = {
    'Lado do mar (m)': 1000.0,
    'Vértices por lado': 451,
    'Ilha: ligada': True,
    'Ilha: centro': (10.5, 23.0, 0.0),
    'Ilha: tamanho X': 212.0,
    'Ilha: tamanho Y': 158.0,
}
# Resolvo o identificador pelo nome de cada entrada. Altura, velocidade e
# largura do raso permanecem nos valores herdados do grupo de origem.
chaves = {s.name: s.identifier for s in grupo.interface.items_tree
          if s.item_type == 'SOCKET' and s.in_out == 'INPUT'}
for nome, valor in valores.items():
    getattr(mod.properties.inputs, chaves[nome]).value = valor    # API do Blender 5.2
mar.update_tag()

cena.render.fps = 30                      # o mar anima em 30 q/s: Espaço para ver
cena.frame_start, cena.frame_end = 1, 900
cena.view_settings.view_transform = 'Standard'   # cores do jogo, como nas prévias
bpy.ops.wm.save_as_mainfile(filepath=str(CIDADE), compress=True)
