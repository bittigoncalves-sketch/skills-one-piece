"""Reabre um .blend em segundo plano e produz evidências sem salvar a cena."""
import argparse
from collections import Counter
from itertools import product
import json
import math
from pathlib import Path
import sys

import bpy
from mathutils import Vector


def ler_opcoes():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("saida", type=Path, help="Pasta nova para o relatório e as vistas")
    parser.add_argument("--vistas", nargs="+", choices=ANGULOS, default=[])
    parser.add_argument("--lado", type=int, default=1200)
    parser.add_argument("--amostras", type=int, default=8)
    parser.add_argument("--neutro", action="store_true", help="Substitui os materiais na prova")
    parser.add_argument("--quadro", type=int)
    parser.add_argument("--colecao", help="Limita a análise às peças desta coleção e subcoleções")
    parser.add_argument("--excluir-prefixo", action="append", default=[],
                        help="Omite um grupo pelo início do nome. Repetível, por exemplo para efeitos.")
    parser.add_argument("--enquadramento", type=Path, help="Reutiliza as câmeras de um revisao.json anterior")
    op = parser.parse_args(sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else [])
    if op.lado < 64 or op.amostras < 1:
        parser.error("Use lado >= 64 e amostras >= 1.")
    if op.enquadramento and not op.vistas:
        parser.error("Indique as vistas que devem repetir a câmera.")
    return op


ANGULOS = {"frente": (0, 0), "perfil": (90, 0), "costas": (180, 0),
           "perfil_oposto": (-90, 0), "tres_quartos_oposto": (-33, 19),
           "tres_quartos": (33, 19), "topo": (0, 90), "baixo": (0, -90)}


def sinais(malha):
    """Indício conservador de caixas em ilhas desconectadas, inclusive rotacionadas."""
    # Componentes pelas arestas, sem alterar ou soldar a malha original.
    pais = list(range(len(malha.vertices)))
    def raiz(i):
        while pais[i] != i:
            pais[i] = pais[pais[i]]
            i = pais[i]
        return i
    for e in malha.edges:
        a, b = e.vertices
        pais[raiz(a)] = raiz(b)
    tamanhos = Counter(raiz(i) for i in range(len(pais)))
    candidatos = {r: [] for r, n in tamanhos.items() if n == 8}
    usos = Counter()
    degeneradas = 0
    ativos = set()
    for p in malha.polygons:
        r = raiz(p.vertices[0])
        ativos.add(r)
        usos.update(p.edge_keys)
        if p.area == 0:
            degeneradas += 1
        if r in candidatos:
            candidatos[r].append(p)
    caixas = 0
    for faces in candidatos.values():
        if len(faces) not in (6, 12) or any(len(p.vertices) != (4 if len(faces)==6 else 3) for p in faces):
            continue
        eixos = []
        for p in faces:
            if not any(abs(n.dot(p.normal)) > .99999 for n in eixos):
                eixos.append(p.normal.copy())
        if len(eixos) == 3 and all(abs(eixos[i].dot(eixos[j])) < .0001 for i,j in [(0,1),(0,2),(1,2)]):
            caixas += 1
    return {"ilhas_com_faces":len(ativos), "caixas_provaveis":caixas,
            "arestas_abertas":sum(n==1 for n in usos.values()),
            "arestas_mais_de_duas_faces":sum(n>2 for n in usos.values()),
            "faces_area_zero":degeneradas, "triangulos":len(malha.loop_triangles),
            "uv":len(malha.uv_layers), "cores":len(malha.color_attributes)}


def examinar(cena, op):
    rel = {"arquivo":bpy.data.filepath, "blender":bpy.app.version_string,
           "cena":cena.name, "quadro":cena.frame_current, "colecao":op.colecao,
           "simplificar_original":bool(cena.render.use_simplify), "pecas":[],
           "erros":[], "avisos":[], "provas":[]}
    # O desligamento vale só para esta execução. A fonte nunca é salva.
    cena.render.use_simplify = False
    if op.colecao or op.excluir_prefixo:
        grupo = bpy.data.collections.get(op.colecao) if op.colecao else cena.collection
        if grupo is None:
            raise ValueError("Coleção ausente: "+op.colecao)
        incluidos = {ob for ob in grupo.all_objects if not ob.name.startswith(tuple(op.excluir_prefixo))}
        rel["prefixos_excluidos"] = op.excluir_prefixo
        # Uma chave em hide_render pode reexibir objetos alheios durante o render.
        # Preserve as dependências animadas, ocultando também as coleções externas.
        for col in cena.collection.children_recursive:
            if not any(ob in incluidos for ob in col.all_objects):
                col.hide_render = True
        for ob in cena.objects:
            if ob not in incluidos:
                ob.hide_render = True
                ob.visible_camera = False
                ob.visible_shadow = False
    grafo = bpy.context.evaluated_depsgraph_get()
    cantos = []
    cache = {}
    for inst in grafo.object_instances:
        ob = inst.object
        if (op.colecao or op.excluir_prefixo) and ob.original not in incluidos:
            continue
        if ob.hide_render or ob.type not in {"MESH","CURVE","SURFACE","FONT","META"}:
            continue
        # Blender pode listar a curva e também sua conversão em malha sob a própria
        # curva. to_mesh já contou essa superfície. Preserve as demais instâncias.
        if (inst.is_instance and inst.parent and ob.type == "MESH"
                and ob.original.type in {"CURVE", "SURFACE", "FONT", "META"}
                and inst.parent.original == ob.original):
            continue
        chave = ob.as_pointer()
        if chave not in cache:
            m = ob.to_mesh()
            try:
                if not m or not m.polygons:
                    cache[chave] = None
                else:
                    if any(not math.isfinite(c) for v in m.vertices for c in v.co):
                        rel["erros"].append(ob.name+" tem coordenadas inválidas")
                    # Algumas curvas retornam uma caixa sentinela sem relação com a forma.
                    # Obtenha os extremos da geometria avaliada antes de liberar a malha.
                    limites = [(min(v.co[k] for v in m.vertices),max(v.co[k] for v in m.vertices))
                               for k in range(3)]
                    cache[chave] = sinais(m), list(product(*limites))
            finally:
                ob.to_mesh_clear()
        info = cache[chave]
        if info is None:
            rel["avisos"].append(ob.name+" sem faces avaliadas")
            continue
        matriz = inst.matrix_world.copy()
        if not all(math.isfinite(v) for linha in matriz for v in linha):
            rel["erros"].append(ob.name+" tem transformação inválida")
            continue
        info, caixa = info
        cantos.extend(matriz @ Vector(p) for p in caixa)
        rel["pecas"].append(dict(info, nome=ob.name, tipo=ob.type,
            materiais=[s.material.name if s.material else None for s in ob.material_slots],
            modificadores=[m.type for m in ob.modifiers],
            determinante=matriz.to_3x3().determinant()))
    if not cantos:
        rel["erros"].append("Nenhuma superfície visível avaliada. Confira a cena e a coleção.")
    else:
        rel["dimensoes_estimadas"] = [max(v)-min(v) for v in zip(*cantos)]
    rel["totais"] = {k:sum(p[k] for p in rel["pecas"]) for k in
                     ("triangulos","ilhas_com_faces","caixas_provaveis","faces_area_zero",
                      "arestas_abertas","arestas_mais_de_duas_faces")}
    t = rel["totais"]
    if t["caixas_provaveis"]:
        rel["avisos"].append("Inspecione o contorno e a função dos volumes retangulares.")
    if t["ilhas_com_faces"] and t["caixas_provaveis"] == t["ilhas_com_faces"]:
        rel["avisos"].append("Somente caixas prováveis. Confronte a blocagem com o briefing antes de concluir.")
    if t["faces_area_zero"] or t["arestas_abertas"] or t["arestas_mais_de_duas_faces"]:
        rel["avisos"].append("Examine bordas e faces suspeitas. Superfícies abertas podem ser intencionais.")
    for im in bpy.data.images:
        if im.source == "FILE" and im.filepath and not im.packed_file:
            if not Path(bpy.path.abspath(im.filepath, library=im.library)).is_file():
                rel["avisos"].append("Verifique a imagem externa "+im.name)
    return rel, cantos


def renderizar(cena, cantos, rel, op):
    anterior = {}
    if op.enquadramento:
        anterior = json.loads(op.enquadramento.read_text(encoding="utf-8")).get("cameras", {})
        if not all(nome in anterior for nome in op.vistas):
            raise ValueError("O relatório anterior precisa conter todas as câmeras solicitadas.")
        rel["enquadramento_de"] = str(op.enquadramento.resolve())
    rel["cameras"] = {}
    rel["lado_px"] = op.lado
    rel["neutro"] = op.neutro
    # Estúdio temporário. Preserva materiais por padrão e retira a luz da cena original.
    for ob in cena.objects:
        if ob.type == "LIGHT":
            ob.hide_render = True
    cena.render.engine = "CYCLES"
    cena.cycles.samples = op.amostras
    cena.cycles.use_denoising = True
    cena.render.use_compositing = False
    cena.render.use_sequencer = False
    cena.render.use_border = False
    cena.render.film_transparent = False
    cena.render.resolution_x = cena.render.resolution_y = op.lado
    cena.render.resolution_percentage = 100
    cena.render.pixel_aspect_x = cena.render.pixel_aspect_y = 1
    cena.render.image_settings.file_format = "PNG"
    cena.render.image_settings.color_mode = "RGB"
    cena.render.use_multiview = False
    cena.world = bpy.data.worlds.new("Construction studio")
    fundo = cena.world.node_tree.nodes.get("Background") if cena.world.node_tree else None
    if fundo:
        fundo.inputs[0].default_value = (.16,.19,.24,1)
    else:
        cena.world.color = (.16,.19,.24)
    if op.neutro:
        argila = bpy.data.materials.new("Argila de inspeção")
        argila.diffuse_color = (.56,.58,.61,1)
        bpy.context.view_layer.material_override = argila
    cam = bpy.data.objects.new("Revisão", bpy.data.cameras.new("Ortográfica"))
    cena.collection.objects.link(cam)
    cena.camera = cam
    # Impede que um corte da animação troque a câmera de inspeção durante o render.
    for marcador in cena.timeline_markers:
        if marcador.camera:
            marcador.camera = None
    cam.data.type = "ORTHO"
    cam.data.dof.use_dof = False
    for ang, energia in [((-.46,.68,-.85),2.7), ((.67,-.48,-.31),1.25)]:
        luz = bpy.data.objects.new("Estúdio",bpy.data.lights.new("Sol","SUN"))
        cena.collection.objects.link(luz)
        luz.data.energy = energia
        luz.data.angle = .25
        luz.rotation_euler = Vector(ang).to_track_quat("-Z","Y").to_euler()
    for nome in op.vistas:
        a,b = map(math.radians, ANGULOS[nome])
        d = Vector((math.sin(a)*math.cos(b),-math.cos(a)*math.cos(b),math.sin(b)))
        giro = (-d).to_track_quat("-Z","Y") if abs(b)<1.57 else Vector((0,0,-1 if b>0 else 1)).to_track_quat("-Z","Y")
        coords = [giro.inverted() @ v for v in cantos]
        limites = [(min(xs),max(xs)) for xs in zip(*coords)]
        alvo = giro @ Vector([(lo+hi)/2 for lo,hi in limites])
        span = max(.0001,max(hi-lo for lo,hi in limites))
        if op.enquadramento:
            alvo = Vector(anterior[nome]["centro"])
            span = float(anterior[nome]["extensao"])
            escala = float(anterior[nome]["escala"])
            if len(alvo) != 3 or not all(map(math.isfinite, (*alvo, span, escala))) or min(span, escala) <= 0:
                raise ValueError("Enquadramento inválido em "+nome)
            # A caixa é conservadora. Não recentralizar em silêncio se a nova peça crescer.
            deslocados = [giro.inverted() @ (v-alvo) for v in cantos]
            if any(max(abs(v.x),abs(v.y)) > escala/2 or not span*.0001 <= span*3-v.z <= span*8
                   for v in deslocados):
                rel["avisos"].append(nome+" pode sofrer corte. Confira a imagem e refaça ambas as provas se necessário.")
        else:
            escala = max(.0001, max(hi-lo for lo,hi in limites[:2])*1.14)
        rel["cameras"][nome] = {"centro":list(alvo), "extensao":span, "escala":escala}
        cam.location = alvo+d*(span*3)
        cam.rotation_euler = giro.to_euler()
        cam.data.clip_start = max(1e-6,span*.0001)
        cam.data.clip_end = span*8
        cam.data.ortho_scale = escala
        alvo_png = op.saida/(nome+"__full.png")
        cena.render.filepath = str(alvo_png.resolve())
        bpy.ops.render.render(write_still=True)
        if not alvo_png.is_file():
            raise RuntimeError("Render ausente: "+str(alvo_png))
        rel["provas"].append(alvo_png.name)


def main():
    if not bpy.app.background or not bpy.data.filepath:
        raise RuntimeError("Abra o arquivo com blender -b ... antes do script.")
    op = ler_opcoes()
    op.saida.mkdir(parents=True,exist_ok=False)
    cena = bpy.context.scene
    if op.quadro is not None:
        cena.frame_set(op.quadro)
    rel, cantos = examinar(cena, op)
    arquivo = op.saida/"revisao.json"
    def gravar():
        arquivo.write_text(json.dumps(rel,ensure_ascii=False,indent=2,allow_nan=False)+"\n",encoding="utf-8")
    gravar()
    if rel["erros"]:
        raise RuntimeError(str(rel["erros"]))
    if op.vistas:
        renderizar(cena,cantos,rel,op)
        gravar()
    print("CONSTRUCTION",rel["totais"],"avisos",len(rel["avisos"]),arquivo,flush=True)

if __name__=="__main__":
    main()
