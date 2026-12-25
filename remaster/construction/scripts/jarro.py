"""Exemplo didático. Cria um jarro oco com bico modelado e alça Bézier em um arquivo novo."""
from pathlib import Path
from math import cos, sin, pi, exp
import sys
import bpy

def esmalte(nome, cor, rugosidade, metal=0):
    mat = bpy.data.materials.new(nome)
    mat.use_nodes = True
    mat.diffuse_color = (*cor, 1)
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = mat.diffuse_color
    bsdf.inputs["Roughness"].default_value = rugosidade
    bsdf.inputs["Metallic"].default_value = metal
    return mat

def criar(destino):
    if not bpy.app.background or bpy.data.filepath:
        raise RuntimeError("Execute apenas em uma sessão nova do Blender em segundo plano.")
    if destino.suffix.lower() != ".blend" or destino.exists() or destino.is_symlink():
        raise ValueError("Escolha um caminho .blend novo.")
    destino.parent.mkdir(exist_ok=True, parents=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    cena = bpy.context.scene
    cena.render.use_simplify = False
    cena.unit_settings.system = "METRIC"
    col = bpy.data.collections.new("Jarro • cerâmica")
    cena.collection.children.link(col)
    def objeto(nome, dados):
        o = bpy.data.objects.new(nome,dados)
        col.objects.link(o)
        return o
    raiz = objeto("Jarro",None)
    raiz.empty_display_size = .035
    azul = esmalte("Esmalte • petróleo",(.017,.147,.164),.24)
    mel = esmalte("Filete • mel",(.71,.35,.077),.28,.53)
    claro = esmalte("Porcelana • marfim",(.88,.74,.53),.32)
    # Corte radial de baixo para cima pelo exterior, volta pelo interior e fecha no fundo.
    # Cada nó tem raio e altura em centímetros e o material do trecho seguinte.
    perfil = [(4,0,1),(5.3,0,1),(5.5,.2,1),(5.6,.6,1),(5.4,1,0),
              (5.05,1.25,0),(5.1,1.7,0),(6.8,3.2,0),(8,5.7,0),
              (8.42,8.7,0),(8.15,11.2,0),(7.55,13.6,0),(6.98,15,0),
              (6.74,15.5,1),(6.63,15.73,0),(6.55,15.9,1),(6.5,16,0),
              (6.1,16.8,0),(5.01,18.75,0),(4.47,20.6,0),(4.38,22.5,0),
              (4.68,24.4,0),(5.39,25.7,1),(5.65,26,1),(5.65,26.23,1),
              (5.47,26.39,1),(5.22,26.35,2),(5.05,26.08,2),(4.3,24.72,2),
              (3.87,22.5,2),(3.96,20.5,2),(4.51,18.6,2),(5.7,16.4,2),
              (6.52,14.8,2),(7.67,11.1,2),(7.89,8.7,2),(7.5,5.9,2),
              (6.39,3.57,2),(4.8,2.35,2),(3.3,2.03,2),(1.2,2.03,2)]
    n = 96
    verts, faces, indices = [], [], []
    for j,(r,z,mat) in enumerate(perfil):
        for i in range(n):
            a = i * 2*pi/n
            # O bico cresce apenas na frente do último terço do gargalo (+X).
            bico = max(0, (z-22)/4.4)**2 * exp(10*(cos(a)-1))
            # Caneluras desaparecem antes dos filetes e da base. A cavidade mantém a espessura.
            relevo = sin(pi*max(0,min(1,(z-1.7)/13.3)))**2
            raio = r + .16*cos(20*a)*relevo
            verts.append(((raio*cos(a)+2.94*bico)/100,raio*sin(a)/100,(z+.89*bico)/100))
            if j:
                k = (j-1)*n
                u, v = k+i, k+(i+1)%n
                faces.append((u,v,v+n,u+n))
                indices.append(perfil[j-1][2])
    ultimo = n*(len(perfil)-1)
    faces.extend((tuple(reversed(range(n))),tuple(range(ultimo,ultimo+n))))
    indices.extend([0,2])
    malha = bpy.data.meshes.new("Parede e cavidade")
    malha.from_pydata(verts,[],faces)
    if malha.validate():
        raise ValueError("Rever a construção dos anéis.")
    malha.update()
    for m in (azul,mel,claro):
        malha.materials.append(m)
    for p,idx in zip(malha.polygons,indices):
        p.material_index = idx
        p.use_smooth = True
    corpo = objeto("Corpo • bico • interior",malha)
    corpo.parent = raiz
    sub = corpo.modifiers.new("Continuidade do esmalte","SUBSURF")
    sub.levels = sub.render_levels = 1
    # A alça varia de seção e mergulha na parede nas duas pontas.
    curva = bpy.data.curves.new("Traçado da alça","CURVE")
    curva.dimensions = "3D"
    curva.resolution_u = 16
    curva.bevel_depth = .0083
    curva.bevel_resolution = 5
    curva.use_fill_caps = True
    trilha = curva.splines.new("BEZIER")
    pontos = [(-4.2,22,1.28),(-6.4,22.45,1.06),(-10.6,21.6,.94),
              (-11.9,19,.89),(-11.35,16.6,.93),(-8.65,13.0,1.01),(-7.71,12.0,1.35)]
    trilha.bezier_points.add(len(pontos)-1)
    for p,(x,z,r) in zip(trilha.bezier_points,pontos):
        p.co = (x/100,0,z/100)
        p.radius = r
        p.handle_left_type = p.handle_right_type = "AUTO"
    curva.materials.append(azul)
    alca = objeto("Alça • curva editável",curva)
    alca.parent = raiz
    for tela in bpy.data.screens:
        for area in tela.areas:
            if area.type == "VIEW_3D":
                espaco = area.spaces.active
                espaco.region_3d.view_location = (0,0,.13)
                espaco.region_3d.view_distance = .55
                espaco.shading.color_type = "MATERIAL"
                espaco.overlay.show_overlays = False
    bpy.ops.wm.save_as_mainfile(filepath=str(destino),compress=True)

if __name__=="__main__":
    criar(Path(sys.argv[sys.argv.index("--")+1]).absolute())
