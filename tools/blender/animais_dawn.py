"""ANIMAIS DA DAWN ISLAND (03/12/2026, pedido do dono: "animais quadrados no estilo do Minecraft"). Caixas, esqueleto e clipes.

    blender -b --python tools/blender/animais_dawn.py                       # todos -> GLB
    blender -b --python tools/blender/animais_dawn.py -- --previa           # também as prévias (3/4, repouso e passo)
    blender -b --python tools/blender/animais_dawn.py -- --so=urso,vaca     # só alguns

Espécies (decisão do dono, 03/12): feras do Colubo (urso, tigre, javali, crocodilo), fazenda da Foosha (vaca, ovelha, porco, galinha) e bichos
da vila (cachorro, gato, gaivota). As FICHAS de jogo (vida, dano, comportamento) ficam no registro do Godot (tools/mapa_ilha/registrar_animais_dawn.gd).

Saídas: mapas/modelos/dawn_animal_<id>.glb · art_src/blender/dawn_island/animais/<id>.blend · manifesto.json (clipes, impacto do ataque) ·
art_src/validation/dawn_island/animais/<id>.png (com --previa).

ESTILO: cada parte é uma caixa (como os mobs do Minecraft). Textura = AZULEJO de pixel 16×16 que se REPETE com densidade constante (`px` m por
pixel, por espécie): a pelagem tem o mesmo tamanho de pixel na cabeça e no tronco. Olhos, focinho, chifres e presas são caixas próprias.
Azulejo do Codex (opcional): assets/textures/dawn_island/animais/<id>/<material>.png (16×16, tileável); sem ele, um provisório com o padrão do
material (liso, listras, manchas, lã, escamas, penas) é gerado aqui.

ESQUELETO: todos os ossos VERTICAIS e com giro 0 — os eixos do osso são os do mundo (X = lado esquerdo do bicho, Y do osso = cima, Z do osso = −Y
= frente). Assim a chave de um clipe é (arfagem, guinada, rolagem) em graus no mundo: arfagem + leva a pata para TRÁS e a cabeça para BAIXO;
guinada + vira para a esquerda (+X); rolagem + ergue o lado esquerdo (+X). Origem no chão; frente −Y (o exportador a leva a +Z).
Clipes com os nomes que o `AnimadorDeAnimal` procura: idle, walk, run, attack, damage, death (+ fly e gliding nas aves).
"""
import json
import math
import os
import random
import sys

import bpy
from mathutils import Euler, Vector

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
PASTA_GLB = os.path.join(RAIZ, "mapas", "modelos")
PASTA_BLEND = os.path.join(RAIZ, "art_src", "blender", "dawn_island", "animais")
PASTA_TEX_CODEX = os.path.join(RAIZ, "assets", "textures", "dawn_island", "animais")
PASTA_TEX_PROV = os.path.join(PASTA_BLEND, "azulejos")
PASTA_PREVIA = os.path.join(RAIZ, "art_src", "validation", "dawn_island", "animais")
MANIFESTO = os.path.join(PASTA_BLEND, "manifesto.json")
FPS = 24


# ------------------------------------------------------------------------------------------------ azulejos (textura)
def _rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def azulejo(especie, mat, cor, padrao, cor2=None):
    """Caminho do azulejo 16×16: o do Codex, se existir; senão um provisório com o padrão pedido."""
    codex = os.path.join(PASTA_TEX_CODEX, especie, f"{mat}.png")
    if os.path.exists(codex):
        return codex
    rnd = random.Random(f"{especie}:{mat}")
    base = _rgb(cor)
    seg = _rgb(cor2) if cor2 else tuple(max(0, v - 70) for v in base)
    px = {}

    def ruido(c, k=10):
        d = rnd.randint(-k, k)
        return tuple(max(0, min(255, v + d)) for v in c)

    for y in range(16):
        for x in range(16):
            c = base
            if padrao == "listras":                       # tigre: faixas escuras irregulares
                if (x + (y // 4) % 2) % 5 in (0, 1) and rnd.random() < 0.85:
                    c = seg
            elif padrao == "manchas":                     # vaca: manchas grandes
                cx, cy = (x // 8) * 8 + 4 + ((y // 8) % 2) * 2, (y // 8) * 8 + 4
                if (x - cx) ** 2 + (y - cy) ** 2 < 7 + rnd.randint(0, 5) and (x // 8 + y // 8) % 2 == 0:
                    c = seg
            elif padrao == "la":                          # ovelha: tufos 2×2
                if ((x // 2) + (y // 2)) % 3 == 0:
                    c = tuple(min(255, v + 18) for v in base)
                elif ((x // 2) * 3 + (y // 2)) % 5 == 0:
                    c = tuple(max(0, v - 22) for v in base)
            elif padrao == "escamas":                     # crocodilo: losangos escuros
                if (x + y) % 4 == 0 or (x - y) % 4 == 0:
                    c = seg
            elif padrao == "penas":                       # aves: linhas de pena
                if y % 4 == 3 and rnd.random() < 0.8:
                    c = seg
            elif padrao == "pelo":                        # pelagem: fios mais escuros
                if rnd.random() < 0.18:
                    c = tuple(max(0, v - 28) for v in base)
            px[x, y] = ruido(c, 6 if padrao == "liso" else 9)
    os.makedirs(PASTA_TEX_PROV, exist_ok=True)
    caminho = os.path.join(PASTA_TEX_PROV, f"{especie}_{mat}.png")
    img = bpy.data.images.new(f"azulejo_{especie}_{mat}", 16, 16, alpha=False)
    plano = []
    for y in range(16):                  # o Blender guarda de BAIXO para cima
        for x in range(16):
            r, g, bl = px[x, 15 - y]
            plano += [r / 255.0, g / 255.0, bl / 255.0, 1.0]
    img.pixels = plano
    img.filepath_raw = caminho
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)
    return caminho


# ------------------------------------------------------------------------------------------------ cena e materiais
def limpar():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for bloco in (bpy.data.meshes, bpy.data.armatures, bpy.data.actions, bpy.data.materials, bpy.data.images, bpy.data.cameras,
                  bpy.data.lights):
        for item in list(bloco):
            bloco.remove(item)


def material(nome, caminho):
    m = bpy.data.materials.new(nome)
    m.use_nodes = True
    nos = m.node_tree.nodes
    bsdf = next(n for n in nos if n.type == "BSDF_PRINCIPLED")
    tex = nos.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(caminho)
    tex.image.pack()
    tex.interpolation = "Closest"
    tex.extension = "REPEAT"
    m.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 1.0
    return m


class Bicho:
    """Acumula ossos e caixas de uma espécie e monta malha + esqueleto."""

    def __init__(self, id_, px):
        self.id = id_
        self.px = px                      # metros por pixel do azulejo
        self.ossos = {"root": (None, (0.0, 0.0, 0.0))}
        self.caixas = []                  # (osso, centro, tamanho, material)
        self.mats = {}                    # nome -> (cor, padrão, cor2)

    def mat(self, nome, cor, padrao="liso", cor2=None):
        self.mats[nome] = (cor, padrao, cor2)

    def osso(self, nome, pai, cabeca):
        self.ossos[nome] = (pai, tuple(cabeca))

    def caixa(self, osso, centro, tamanho, mat):
        self.caixas.append((osso, tuple(centro), tuple(tamanho), mat))

    # ---------------------------------------------------------- construção no Blender
    def montar(self):
        mats = {n: material(f"{self.id}_{n}", azulejo(self.id, n, *v)) for n, v in self.mats.items()}
        arm = bpy.data.armatures.new(f"{self.id}_esqueleto")
        rig = bpy.data.objects.new(f"{self.id}_rig", arm)
        bpy.context.collection.objects.link(rig)
        bpy.context.view_layer.objects.active = rig
        bpy.ops.object.mode_set(mode="EDIT")
        for nome, (pai, cab) in self.ossos.items():
            b = arm.edit_bones.new(nome)
            b.head = Vector(cab)
            b.tail = Vector(cab) + Vector((0.0, 0.0, 0.12))
            b.roll = 0.0
        for nome, (pai, cab) in self.ossos.items():
            if pai:
                arm.edit_bones[nome].parent = arm.edit_bones[pai]
        bpy.ops.object.mode_set(mode="OBJECT")
        objs = []
        tile = 16.0 * self.px
        for k, (osso, centro, tamanho, nome_mat) in enumerate(self.caixas):
            objs.append(self._caixa(f"{self.id}_{k}", centro, tamanho, mats[nome_mat], osso, tile, k))
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        bpy.ops.object.join()
        corpo = bpy.context.view_layer.objects.active
        corpo.name = f"{self.id}_corpo"
        mod = corpo.modifiers.new("Esqueleto", "ARMATURE")
        mod.object = rig
        corpo.parent = rig
        return rig, corpo

    @staticmethod
    def _caixa(nome, centro, tamanho, mat, osso, tile, semente):
        mesh = bpy.data.meshes.new(nome)
        x, y, z = centro
        a, b, c = (v / 2 for v in tamanho)
        verts = [(x - a, y - b, z - c), (x + a, y - b, z - c), (x + a, y + b, z - c), (x - a, y + b, z - c),
                 (x - a, y - b, z + c), (x + a, y - b, z + c), (x + a, y + b, z + c), (x - a, y + b, z + c)]
        faces = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
        mesh.from_pydata(verts, [], faces)
        uv = mesh.uv_layers.new(name="UVMap")
        rnd = random.Random(semente)
        desloca = (rnd.randint(0, 15) / 16.0, rnd.randint(0, 15) / 16.0)
        for poly in mesh.polygons:
            n = poly.normal
            eixo = max(range(3), key=lambda i: abs(n[i]))
            ua, ub = [(1, 2), (0, 2), (0, 1)][eixo]
            for li in poly.loop_indices:
                v = mesh.vertices[mesh.loops[li].vertex_index].co
                uv.data[li].uv = (v[ua] / tile + desloca[0], v[ub] / tile + desloca[1])
        mesh.materials.append(mat)
        obj = bpy.data.objects.new(nome, mesh)
        bpy.context.collection.objects.link(obj)
        grupo = obj.vertex_groups.new(name=osso)
        grupo.add(list(range(8)), 1.0, "REPLACE")
        return obj


# ------------------------------------------------------------------------------------------------ moldes de corpo
def quadrupede(b, comp, larg, alt_corpo, perna, esp_perna, cabeca, cab_frente=0.15, cab_alt=0.35, cauda=None,
               mat_corpo="pelo", mat_perna=None, mat_cabeca=None, abre=0.0):
    """Corpo em caixa, quatro pernas nos cantos, cabeça à frente e cauda. Devolve a altura do lombo e o centro da cabeça (para os enfeites)."""
    mat_perna = mat_perna or mat_corpo
    mat_cabeca = mat_cabeca or mat_corpo
    z0 = perna                                       # base do tronco
    zc = z0 + alt_corpo / 2
    b.osso("corpo", "root", (0, 0, zc))
    b.caixa("corpo", (0, 0, zc), (larg, comp, alt_corpo), mat_corpo)
    for nome, sx, sy in (("pata_fe", 1, -1), ("pata_fd", -1, -1), ("pata_te", 1, 1), ("pata_td", -1, 1)):
        x = sx * (larg / 2 - esp_perna / 2 + abre)
        y = sy * (comp / 2 - esp_perna / 2 - 0.02)
        b.osso(nome, "corpo", (x, y, z0))
        b.caixa(nome, (x, y, perna / 2), (esp_perna, esp_perna, perna + 0.02), mat_perna)
    jy = -comp / 2
    jz = z0 + alt_corpo * cab_alt * 2
    b.osso("cabeca", "corpo", (0, jy, jz))
    cw, cd, ch = cabeca
    centro_cab = (0, jy - cd / 2 + cab_frente, jz + ch * 0.2)
    b.caixa("cabeca", centro_cab, (cw, cd, ch), mat_cabeca)
    if cauda:
        cl, cs, angulo = cauda                       # comprimento, espessura, inclinação (graus; 0 = reta para trás)
        b.osso("cauda", "corpo", (0, comp / 2, z0 + alt_corpo * 0.75))
        r = math.radians(angulo)
        b.caixa("cauda", (0, comp / 2 + math.cos(r) * cl / 2, z0 + alt_corpo * 0.75 - math.sin(r) * cl / 2),
                (cs, cl * math.cos(r) + cs * abs(math.sin(r)), cs + cl * abs(math.sin(r))), mat_corpo)
    return z0 + alt_corpo, centro_cab


def olhos(b, centro_cab, cabeca, sep, alt=0.15, tam=None, mat="olho"):
    """Dois olhos na FRENTE da cabeça (pixel de Minecraft): caixa escura um fio para fora da face."""
    cw, cd, ch = cabeca
    t = tam or b.px * 2
    for sx in (1, -1):
        b.caixa("cabeca", (sx * sep, centro_cab[1] - cd / 2 - 0.006, centro_cab[2] + ch * alt), (t, 0.014, t), mat)


def ave(b, comp, larg, alt_corpo, perna, cabeca, bico, asa, cauda, mat_corpo="penas", mat_asa=None, pescoco=0.0):
    mat_asa = mat_asa or mat_corpo
    z0 = perna
    zc = z0 + alt_corpo / 2
    b.osso("corpo", "root", (0, 0, zc))
    b.caixa("corpo", (0, 0, zc), (larg, comp, alt_corpo), mat_corpo)
    for nome, sx in (("perna_e", 1), ("perna_d", -1)):
        x = sx * larg * 0.22
        b.osso(nome, "corpo", (x, 0.02, z0))
        b.caixa(nome, (x, 0.02, perna / 2), (b.px * 1.5, b.px * 1.5, perna + 0.01), "pe")
        b.caixa(nome, (x, -b.px * 1.5, b.px * 0.5), (b.px * 3, b.px * 4, b.px), "pe")
    cw, cd, ch = cabeca
    jy, jz = -comp / 2 + cd * 0.3, z0 + alt_corpo * 0.85
    b.osso("cabeca", "corpo", (0, jy, jz))
    centro_cab = (0, jy - cd * 0.25, jz + ch / 2 + pescoco)
    if pescoco > 0:
        b.caixa("cabeca", (0, jy, jz + pescoco / 2), (cw * 0.6, cd * 0.6, pescoco + 0.02), mat_corpo)
    b.caixa("cabeca", centro_cab, (cw, cd, ch), mat_corpo)
    bl, ba = bico
    b.caixa("cabeca", (0, centro_cab[1] - cd / 2 - bl / 2, centro_cab[2] - ch * 0.1), (ba, bl, ba * 0.8), "bico")
    al, ac, ae = asa                                 # envergadura de cada asa, comprimento (Y), espessura
    for nome, sx in (("asa_e", 1), ("asa_d", -1)):
        b.osso(nome, "corpo", (sx * larg / 2, -comp * 0.1, zc + alt_corpo * 0.3))
        b.caixa(nome, (sx * (larg / 2 + al / 2 - 0.01), comp * 0.05, zc + alt_corpo * 0.3), (al, ac, ae), mat_asa)
    cl, cw2 = cauda
    b.osso("cauda", "corpo", (0, comp / 2, zc + alt_corpo * 0.1))
    b.caixa("cauda", (0, comp / 2 + cl / 2, zc + alt_corpo * 0.15), (cw2, cl, b.px * 1.5), mat_asa)
    return centro_cab


# ------------------------------------------------------------------------------------------------ as espécies
def esp_urso():
    b = Bicho("urso", 0.05)
    b.mat("pelo", "#5a3a22", "pelo"); b.mat("focinho", "#a07850"); b.mat("olho", "#141010"); b.mat("unha", "#e8dcc8")
    cab = (0.62, 0.55, 0.55)
    lombo, cc = quadrupede(b, 1.7, 1.0, 0.9, 0.72, 0.36, cab, cab_frente=0.12, cab_alt=0.45, cauda=(0.18, 0.18, 30))
    b.caixa("corpo", (0, -0.45, lombo + 0.08), (0.9, 0.5, 0.18), "pelo")              # corcova dos ombros
    b.caixa("cabeca", (0, cc[1] - 0.36, cc[2] - 0.1), (0.32, 0.2, 0.24), "focinho")
    b.caixa("cabeca", (0, cc[1] - 0.47, cc[2] - 0.02), (0.12, 0.02, 0.08), "olho")      # nariz
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.24, cc[1] + 0.05, cc[2] + 0.33), (0.14, 0.1, 0.14), "pelo")   # orelhas
    b.caixa("corpo", (0, -0.86, lombo - 0.45), (0.56, 0.04, 0.5), "focinho")            # peito claro (folha do Codex, 04/12)
    olhos(b, cc, cab, 0.16, 0.18, 0.08)
    for nome in ("pata_fe", "pata_fd"):
        x, y, _ = b.ossos[nome][1]
        b.caixa(nome, (x, y - 0.19, 0.04), (0.3, 0.04, 0.06), "unha")
    return b


def esp_tigre():
    b = Bicho("tigre", 0.04)
    b.mat("pelo", "#e0822a", "listras", "#1e1410"); b.mat("barriga", "#f2e6d0"); b.mat("olho", "#20302a"); b.mat("nariz", "#c86070")
    cab = (0.46, 0.42, 0.4)
    lombo, cc = quadrupede(b, 1.6, 0.6, 0.55, 0.62, 0.22, cab, cab_frente=0.1, cab_alt=0.55, cauda=(0.95, 0.12, 20))
    b.caixa("cabeca", (0, cc[1] - 0.25, cc[2] - 0.08), (0.28, 0.14, 0.2), "barriga")
    b.caixa("cabeca", (0, cc[1] - 0.33, cc[2] - 0.01), (0.08, 0.02, 0.06), "nariz")
    b.caixa("corpo", (0, 0, lombo - 0.56), (0.5, 1.3, 0.04), "barriga")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.17, cc[1] + 0.06, cc[2] + 0.24), (0.1, 0.06, 0.1), "pelo")
    for sx in (1, -1):                                                                          # bochechas brancas (folha 04/12)
        b.caixa("cabeca", (sx * 0.2, cc[1] - 0.12, cc[2] - 0.08), (0.08, 0.18, 0.16), "barriga")
    b.caixa("corpo", (0, -0.81, lombo - 0.3), (0.4, 0.04, 0.36), "barriga")                     # peito
    for k in range(3):                                                                          # anéis pretos na cauda
        b.caixa("cauda", (0, 0.8 + 0.2 + k * 0.26, lombo - 0.28 - k * 0.09), (0.14, 0.06, 0.14), "nariz_listra")
    b.mat("nariz_listra", "#1e1410")
    olhos(b, cc, cab, 0.12, 0.18, 0.07)
    return b


def esp_javali():
    b = Bicho("javali", 0.035)
    b.mat("pelo", "#4a3a30", "pelo"); b.mat("crina", "#2a201a", "pelo"); b.mat("focinho", "#b07a6a"); b.mat("presa", "#f0e8d4")
    b.mat("olho", "#120c0a")
    cab = (0.44, 0.48, 0.42)
    lombo, cc = quadrupede(b, 1.15, 0.62, 0.6, 0.36, 0.2, cab, cab_frente=0.12, cab_alt=0.4, cauda=(0.22, 0.06, 60))
    b.caixa("corpo", (0, -0.1, lombo + 0.06), (0.16, 0.9, 0.12), "crina")
    b.caixa("corpo", (0, -0.25, lombo + 0.14), (0.4, 0.5, 0.12), "crina")                        # corcova da crina (folha 04/12)
    b.caixa("corpo", (0, 0.0, 0.36 + 0.01), (0.5, 0.9, 0.03), "focinho")                         # barriga clara
    b.caixa("cabeca", (0, cc[1] - 0.31, cc[2] - 0.08), (0.24, 0.14, 0.2), "focinho")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.15, cc[1] - 0.34, cc[2] - 0.0), (0.07, 0.07, 0.22), "presa")
        b.caixa("cabeca", (sx * 0.19, cc[1] - 0.3, cc[2] + 0.12), (0.06, 0.1, 0.06), "presa")
        b.caixa("cabeca", (sx * 0.16, cc[1] + 0.1, cc[2] + 0.25), (0.1, 0.06, 0.1), "crina")
    olhos(b, cc, cab, 0.13, 0.22, 0.06)
    return b


def esp_crocodilo():
    b = Bicho("crocodilo", 0.04)
    b.mat("pele", "#4a6a34", "escamas", "#2c401e"); b.mat("barriga", "#c8c08a"); b.mat("dente", "#f4efe0"); b.mat("olho", "#d8c020")
    cab = (0.52, 0.5, 0.3)
    lombo, cc = quadrupede(b, 1.9, 0.78, 0.36, 0.22, 0.2, cab, cab_frente=0.1, cab_alt=0.5, cauda=(1.6, 0.3, 6), mat_corpo="pele",
                           abre=0.1)
    b.caixa("cabeca", (0, cc[1] - 0.48, cc[2] - 0.05), (0.38, 0.55, 0.18), "pele")         # focinho comprido
    b.caixa("cabeca", (0, cc[1] - 0.48, cc[2] - 0.15), (0.34, 0.52, 0.04), "barriga")
    for k in range(4):
        for sx in (1, -1):
            b.caixa("cabeca", (sx * 0.16, cc[1] - 0.28 - k * 0.12, cc[2] - 0.16), (0.03, 0.03, 0.05), "dente")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.17, cc[1] - 0.05, cc[2] + 0.17), (0.1, 0.1, 0.08), "olho")
    for k in range(5):                                                                    # escudos do dorso (duas fileiras, folha 04/12)
        for sx in (1, -1):
            b.caixa("corpo", (sx * 0.14, -0.7 + k * 0.35, lombo + 0.04), (0.1, 0.16, 0.08), "pele")
    for k in range(5):                                                                    # crista da cauda, diminuindo
        h = 0.1 - k * 0.015
        b.caixa("cauda", (0, 1.05 + k * 0.3, lombo - 0.15 + h / 2 - k * 0.02), (0.08, 0.14, h), "pele")
    return b


def esp_vaca():
    b = Bicho("vaca", 0.0625)
    b.mat("couro", "#f2f0ea", "manchas", "#2a2422"); b.mat("focinho", "#d8a0a0"); b.mat("chifre", "#e8e0c8"); b.mat("olho", "#141414")
    b.mat("ubere", "#e8a8b0")
    cab = (0.5, 0.38, 0.5)
    lombo, cc = quadrupede(b, 1.35, 0.85, 0.8, 0.72, 0.28, cab, cab_frente=0.1, cab_alt=0.5, cauda=(0.5, 0.08, 75), mat_corpo="couro")
    b.caixa("cabeca", (0, cc[1] - 0.22, cc[2] - 0.12), (0.4, 0.08, 0.24), "focinho")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.29, cc[1] + 0.02, cc[2] + 0.22), (0.08, 0.08, 0.14), "chifre")
    b.caixa("corpo", (0, 0.32, 0.66), (0.3, 0.3, 0.14), "ubere")
    olhos(b, cc, cab, 0.15, 0.12, 0.08)
    return b


def esp_ovelha():
    b = Bicho("ovelha", 0.0625)
    b.mat("la", "#eceae2", "la"); b.mat("pele", "#c8a890"); b.mat("olho", "#141414")
    cab = (0.38, 0.4, 0.38)
    lombo, cc = quadrupede(b, 1.0, 0.68, 0.64, 0.48, 0.2, cab, cab_frente=0.12, cab_alt=0.5, mat_corpo="la", mat_perna="pele",
                           mat_cabeca="pele")
    b.caixa("corpo", (0, 0, 0.48 + 0.32), (0.82, 1.12, 0.76), "la")                     # lã por cima do tronco
    b.caixa("cabeca", (0, cc[1] + 0.06, cc[2] + 0.12), (0.42, 0.3, 0.2), "la")
    olhos(b, cc, cab, 0.11, 0.1, 0.07)
    return b


def esp_porco():
    b = Bicho("porco", 0.0625)
    b.mat("pele", "#f0a8a8", "liso"); b.mat("focinho", "#e07c88"); b.mat("olho", "#141414")
    cab = (0.48, 0.44, 0.48)
    lombo, cc = quadrupede(b, 1.0, 0.62, 0.55, 0.34, 0.22, cab, cab_frente=0.12, cab_alt=0.45, cauda=(0.12, 0.05, 40), mat_corpo="pele")
    b.caixa("cabeca", (0, cc[1] - 0.25, cc[2] - 0.08), (0.24, 0.06, 0.18), "focinho")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.05, cc[1] - 0.285, cc[2] - 0.08), (0.04, 0.012, 0.06), "olho")    # narinas
        b.caixa("cabeca", (sx * 0.27, cc[1] - 0.06, cc[2] + 0.1), (0.06, 0.18, 0.2), "pele")         # orelhas caídas (folha 04/12)
    b.mat("casco", "#8a4a4a")
    for nome in ("pata_fe", "pata_fd", "pata_te", "pata_td"):
        x, y, _ = b.ossos[nome][1]
        b.caixa(nome, (x, y, 0.03), (0.23, 0.23, 0.06), "casco")
    b.caixa("cauda", (0, 0.58, 0.7), (0.04, 0.08, 0.04), "pele")                               # rabinho enrolado
    olhos(b, cc, cab, 0.14, 0.15, 0.07)
    return b


def esp_galinha():
    b = Bicho("galinha", 0.03)
    b.mat("penas", "#f4f2ec", "penas", "#d8d4c8"); b.mat("bico", "#e8a020"); b.mat("pe", "#e8a020"); b.mat("crista", "#d42a20")
    b.mat("olho", "#141414")
    cc = ave(b, 0.42, 0.3, 0.3, 0.24, (0.2, 0.18, 0.26), (0.08, 0.08), (0.04, 0.3, 0.2), (0.16, 0.18), pescoco=0.06)
    b.caixa("cabeca", (0, cc[1] - 0.02, cc[2] + 0.16), (0.04, 0.14, 0.08), "crista")
    b.caixa("cabeca", (0, cc[1] - 0.12, cc[2] - 0.1), (0.05, 0.03, 0.08), "crista")      # barbela
    olhos(b, cc, (0.2, 0.18, 0.26), 0.07, 0.15, 0.04)
    return b


def esp_cachorro():
    b = Bicho("cachorro", 0.03)
    b.mat("pelo", "#c89058", "pelo"); b.mat("claro", "#f0e0c4"); b.mat("nariz", "#1c1414"); b.mat("olho", "#1c1414")
    cab = (0.3, 0.28, 0.28)
    lombo, cc = quadrupede(b, 0.72, 0.32, 0.32, 0.36, 0.12, cab, cab_frente=0.06, cab_alt=0.6, cauda=(0.3, 0.07, -35))
    b.caixa("cabeca", (0, cc[1] - 0.19, cc[2] - 0.06), (0.16, 0.12, 0.13), "claro")
    b.caixa("cabeca", (0, cc[1] - 0.255, cc[2] - 0.01), (0.06, 0.012, 0.05), "nariz")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.14, cc[1] + 0.04, cc[2] + 0.06), (0.04, 0.1, 0.16), "pelo")   # orelhas caídas
    b.mat("coleira", "#c42a26"); b.mat("plaquinha", "#e8c040")
    b.caixa("cabeca", (0, cc[1] + 0.12, cc[2] - 0.12), (0.26, 0.06, 0.05), "coleira")         # coleira + plaquinha (folha 04/12)
    b.caixa("cabeca", (0, cc[1] - 0.01, cc[2] - 0.17), (0.04, 0.012, 0.04), "plaquinha")
    olhos(b, cc, cab, 0.08, 0.15, 0.045)
    return b


def esp_gato():
    b = Bicho("gato", 0.02)
    b.mat("pelo", "#8a8a8e", "listras", "#4a4a50"); b.mat("claro", "#ecebe6"); b.mat("nariz", "#e08898"); b.mat("olho", "#4a9a3a")
    cab = (0.22, 0.2, 0.2)
    lombo, cc = quadrupede(b, 0.5, 0.2, 0.2, 0.24, 0.08, cab, cab_frente=0.04, cab_alt=0.65, cauda=(0.32, 0.05, -90))
    b.caixa("cauda", (0, 0.25, 0.24 + 0.15 + 0.32 + 0.02), (0.055, 0.055, 0.06), "claro")      # ponta creme da cauda em pé
    b.caixa("cabeca", (0, cc[1] - 0.115, cc[2] - 0.05), (0.1, 0.04, 0.07), "claro")
    b.caixa("cabeca", (0, cc[1] - 0.136, cc[2] - 0.02), (0.03, 0.008, 0.025), "nariz")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.07, cc[1] + 0.02, cc[2] + 0.13), (0.05, 0.03, 0.07), "pelo")   # orelhas pontudas
    b.mat("orelha", "#e8a0a8")
    for sx in (1, -1):                                                                          # folha do Codex 04/12
        b.caixa("cabeca", (sx * 0.07, cc[1] - 0.016, cc[2] + 0.13), (0.03, 0.006, 0.045), "orelha")
    b.caixa("corpo", (0, -0.25, 0.24 + 0.08), (0.16, 0.012, 0.14), "claro")                   # peito
    for nome in ("pata_fe", "pata_fd", "pata_te", "pata_td"):                                    # patinhas creme
        x, y, _ = b.ossos[nome][1]
        b.caixa(nome, (x, y, 0.025), (0.085, 0.085, 0.05), "claro")
    olhos(b, cc, cab, 0.055, 0.12, 0.035)
    return b


def esp_gaivota():
    b = Bicho("gaivota", 0.025)
    b.mat("penas", "#f6f6f4", "penas", "#e0e0dc"); b.mat("asa", "#a8b0b8", "penas", "#30343a"); b.mat("bico", "#f0c020"); b.mat("pe", "#e89a3a")
    b.mat("olho", "#141414")
    cc = ave(b, 0.46, 0.2, 0.18, 0.12, (0.14, 0.16, 0.14), (0.1, 0.04), (0.5, 0.22, 0.03), (0.16, 0.14), mat_asa="asa")
    olhos(b, cc, (0.14, 0.16, 0.14), 0.05, 0.15, 0.03)
    return b


# ------------------------------------------------------------------------------------------------ espécies novas (04/12/2026)
# Plano: docs/DAWN_FAUNA_E_EVENTOS_PLANO.md §2. Medidas provisórias até as folhas do Codex (lote F, art_src/references/dawn_fauna_codex/).
def _orelhas(b, cc, cab, sep, tam, mat, frente=0.0, sobe=0.0):
    cw, cd, ch = cab
    for sx in (1, -1):
        b.caixa("cabeca", (sx * sep, cc[1] + frente, cc[2] + ch / 2 + tam[2] / 2 + sobe), tam, mat)


def _lobo(b, k, escuro=False):
    """Lobo comum (k = 1) ou alfa (k maior, juba e cicatriz)."""
    cab = (0.34 * k, 0.32 * k, 0.32 * k)
    lombo, cc = quadrupede(b, 1.1 * k, 0.42 * k, 0.42 * k, 0.52 * k, 0.13 * k, cab, cab_frente=0.07 * k, cab_alt=0.62,
                           cauda=(0.5 * k, 0.13 * k, 35))
    b.caixa("corpo", (0, 0.05 * k, lombo - 0.44 * k), (0.34 * k, 0.8 * k, 0.04 * k), "barriga")
    b.caixa("cabeca", (0, cc[1] - 0.24 * k, cc[2] - 0.07 * k), (0.18 * k, 0.18 * k, 0.15 * k), "pelo")       # focinho
    b.caixa("cabeca", (0, cc[1] - 0.27 * k, cc[2] - 0.11 * k), (0.15 * k, 0.12 * k, 0.05 * k), "barriga")   # queixo
    b.caixa("cabeca", (0, cc[1] - 0.335 * k, cc[2] - 0.01 * k), (0.07 * k, 0.012, 0.05 * k), "nariz")
    _orelhas(b, cc, cab, 0.11 * k, (0.08 * k, 0.05 * k, 0.12 * k), "pelo", frente=0.06 * k)
    for nome in ("pata_fe", "pata_fd", "pata_te", "pata_td"):                                    # "meias" claras (folha 04/12)
        x, y, _ = b.ossos[nome][1]
        b.caixa(nome, (x, y, 0.09 * k), (0.135 * k, 0.135 * k, 0.18 * k), "barriga")
    olhos(b, cc, cab, 0.08 * k, 0.16, 0.045 * k)
    if escuro:
        b.mat("dente", "#f2ecdc")
        for sx in (1, -1):                                                                      # rosnado: presas à mostra
            b.caixa("cabeca", (sx * 0.05 * k, cc[1] - 0.33 * k, cc[2] - 0.13 * k), (0.025 * k, 0.02, 0.05 * k), "dente")
        b.caixa("corpo", (0, -0.25 * k, lombo + 0.05 * k), (0.46 * k, 0.5 * k, 0.16 * k), "pelo")        # corcunda dos ombros
        b.caixa("corpo", (0, -0.42 * k, lombo - 0.12 * k), (0.52 * k, 0.32 * k, 0.5 * k), "pelo")         # juba do pescoço
        b.caixa("cabeca", (0.08 * k, cc[1] - cab[1] / 2 - 0.008, cc[2] + 0.02 * k), (0.03 * k, 0.014, 0.16 * k), "cicatriz")
    return b


def esp_lobo():
    b = Bicho("lobo", 0.03)
    b.mat("pelo", "#7c7c80", "pelo"); b.mat("barriga", "#d8d4cc"); b.mat("nariz", "#141414"); b.mat("olho", "#e0b020")
    return _lobo(b, 1.0)


def esp_lobo_alfa():
    b = Bicho("lobo_alfa", 0.042)
    b.mat("pelo", "#3a3c44", "pelo"); b.mat("barriga", "#8a8a90"); b.mat("nariz", "#0c0c0c"); b.mat("olho", "#f04020")
    b.mat("cicatriz", "#c89090")
    return _lobo(b, 1.55, escuro=True)


def esp_cervo():
    b = Bicho("cervo", 0.03)
    b.mat("pelo", "#9a5a32", "pelo"); b.mat("barriga", "#efe2c8"); b.mat("galhada", "#d8c8a0"); b.mat("nariz", "#141414")
    b.mat("olho", "#141414")
    cab = (0.24, 0.34, 0.24)
    lombo, cc = quadrupede(b, 1.1, 0.4, 0.44, 0.78, 0.1, cab, cab_frente=-0.02, cab_alt=1.25, cauda=(0.14, 0.1, 50))
    # O pescoço liga o lombo à BASE da cabeça: a caixa anterior acabava 22 cm
    # abaixo dela, deixando a cabeça flutuando mesmo no repouso.
    base_cabeca = cc[2] - cab[2] * 0.5
    base_pescoco = lombo - 0.08
    topo_pescoco = base_cabeca + 0.06
    b.caixa("cabeca", (0, -0.55, (base_pescoco + topo_pescoco) / 2),
            (0.18, 0.25, topo_pescoco - base_pescoco), "pelo")
    b.caixa("corpo", (0, 0.04, lombo - 0.46), (0.32, 0.8, 0.04), "barriga")
    for k, (dx, dy) in enumerate(((0.1, 0.06), (-0.1, -0.06), (0.06, 0.12))):                       # pintas claras no lombo
        b.caixa("corpo", (dx, dy, lombo + 0.005), (0.06, 0.06, 0.012), "barriga")
    b.caixa("cabeca", (0, cc[1] - 0.17, cc[2] - 0.075), (0.07, 0.012, 0.05), "nariz")
    _orelhas(b, cc, cab, 0.15, (0.1, 0.04, 0.06), "pelo", frente=0.08, sobe=-0.06)
    for sx in (1, -1):                                                                          # galhada: haste, dois galhos, ponta
        x0 = sx * 0.07
        b.caixa("cabeca", (x0, cc[1] + 0.06, cc[2] + 0.24), (0.04, 0.04, 0.26), "galhada")
        b.caixa("cabeca", (x0 + sx * 0.08, cc[1] + 0.06, cc[2] + 0.34), (0.16, 0.035, 0.035), "galhada")
        b.caixa("cabeca", (x0 + sx * 0.15, cc[1] + 0.06, cc[2] + 0.42), (0.035, 0.035, 0.16), "galhada")
        b.caixa("cabeca", (x0, cc[1] + 0.02, cc[2] + 0.43), (0.035, 0.1, 0.035), "galhada")
    b.mat("casco", "#2a2420")
    for nome in ("pata_fe", "pata_fd", "pata_te", "pata_td"):                                    # cascos escuros (folha 04/12)
        x, y, _ = b.ossos[nome][1]
        b.caixa(nome, (x, y, 0.03), (0.11, 0.11, 0.06), "casco")
    for sx in (1, -1):                                                                          # mais duas pontas na galhada
        b.caixa("cabeca", (sx * 0.2, cc[1] + 0.06, cc[2] + 0.52), (0.035, 0.035, 0.1), "galhada")
        b.caixa("cabeca", (sx * 0.12, cc[1] + 0.1, cc[2] + 0.36), (0.035, 0.08, 0.035), "galhada")
    olhos(b, cc, cab, 0.08, 0.2, 0.04)
    return b


def esp_cabra():
    b = Bicho("cabra", 0.03)
    b.mat("pelo", "#ece6d6", "pelo"); b.mat("chifre", "#8a7a60"); b.mat("casco", "#3a3028"); b.mat("olho", "#c8a020")
    cab = (0.24, 0.3, 0.26)
    lombo, cc = quadrupede(b, 0.85, 0.4, 0.42, 0.42, 0.11, cab, cab_frente=0.06, cab_alt=0.85, cauda=(0.1, 0.07, -40))
    # Ponte de pelo entre os ombros e a cabeça, presa ao mesmo osso da cabeça.
    base_cabeca = cc[2] - cab[2] * 0.5
    base_pescoco = lombo - 0.09
    topo_pescoco = base_cabeca + 0.06
    b.caixa("cabeca", (0, -0.425, (base_pescoco + topo_pescoco) / 2),
            (0.22, 0.26, topo_pescoco - base_pescoco), "pelo")
    for nome in ("pata_fe", "pata_fd", "pata_te", "pata_td"):
        x, y, _ = b.ossos[nome][1]
        b.caixa(nome, (x, y, 0.035), (0.12, 0.12, 0.07), "casco")
    b.caixa("cabeca", (0, cc[1] - 0.1, cc[2] - 0.2), (0.06, 0.05, 0.14), "pelo")                  # barbicha
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.08, cc[1] + 0.04, cc[2] + 0.2), (0.05, 0.06, 0.16), "chifre")       # chifre curvo para trás
        b.caixa("cabeca", (sx * 0.08, cc[1] + 0.13, cc[2] + 0.27), (0.05, 0.14, 0.05), "chifre")
        b.caixa("cabeca", (sx * 0.08, cc[1] + 0.2, cc[2] + 0.21), (0.05, 0.05, 0.1), "chifre")
        b.caixa("cabeca", (sx * 0.15, cc[1] + 0.06, cc[2] + 0.06), (0.1, 0.04, 0.05), "pelo")         # orelhas para o lado
    olhos(b, cc, cab, 0.08, 0.16, 0.04)
    return b


def esp_rato():
    b = Bicho("rato", 0.01)
    b.mat("pelo", "#6e6458", "pelo"); b.mat("cauda", "#d89a9a"); b.mat("orelha", "#d8a0a0"); b.mat("olho", "#0c0c0c")
    cab = (0.1, 0.12, 0.09)
    lombo, cc = quadrupede(b, 0.24, 0.12, 0.1, 0.05, 0.04, cab, cab_frente=0.02, cab_alt=0.5)
    b.caixa("cabeca", (0, cc[1] - 0.075, cc[2] - 0.02), (0.05, 0.04, 0.04), "pelo")
    b.caixa("cabeca", (0, cc[1] - 0.097, cc[2] - 0.01), (0.02, 0.006, 0.016), "cauda")              # focinho rosado
    _orelhas(b, cc, cab, 0.045, (0.05, 0.012, 0.05), "orelha", frente=0.03, sobe=-0.01)
    b.osso("cauda", "corpo", (0, 0.12, 0.08))
    b.caixa("cauda", (0, 0.12 + 0.15, 0.06), (0.018, 0.3, 0.018), "cauda")
    olhos(b, cc, cab, 0.03, 0.18, 0.018)
    return b


def esp_javali_rei():
    """Chefe do evento E1 (Caçada ao Javali-Rei): ~3 m, presas enormes, crina eriçada em espinhos, cicatrizes."""
    b = Bicho("javali_rei", 0.08)
    b.mat("pelo", "#3e2e24", "pelo"); b.mat("crina", "#1a1410", "pelo"); b.mat("focinho", "#a06a5a"); b.mat("presa", "#f4ecd8")
    b.mat("cicatriz", "#b07068"); b.mat("olho", "#e03018")
    cab = (1.0, 1.05, 0.95)
    lombo, cc = quadrupede(b, 2.6, 1.45, 1.35, 0.8, 0.46, cab, cab_frente=0.25, cab_alt=0.42, cauda=(0.45, 0.14, 60))
    b.caixa("corpo", (0, -0.55, lombo + 0.14), (1.2, 1.1, 0.3), "pelo")                           # corcova
    for k in range(6):                                                                          # crina em espinhos
        alt = 0.42 - abs(k - 2) * 0.06
        b.caixa("corpo", (0, -1.0 + k * 0.36, lombo + 0.28 + alt / 2), (0.2, 0.18, alt), "crina")
    b.caixa("cabeca", (0, cc[1] - 0.66, cc[2] - 0.18), (0.56, 0.32, 0.46), "focinho")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.12, cc[1] - 0.83, cc[2] - 0.12), (0.09, 0.02, 0.1), "olho")       # narinas
        b.caixa("cabeca", (sx * 0.36, cc[1] - 0.8, cc[2] - 0.1), (0.17, 0.17, 0.5), "presa")       # presa: sobe e curva para fora/trás
        b.caixa("cabeca", (sx * 0.46, cc[1] - 0.72, cc[2] + 0.2), (0.16, 0.34, 0.16), "presa")
        b.caixa("cabeca", (sx * 0.54, cc[1] - 0.56, cc[2] + 0.34), (0.13, 0.13, 0.22), "presa")
        b.caixa("cabeca", (sx * 0.38, cc[1] + 0.22, cc[2] + 0.55), (0.22, 0.14, 0.22), "crina")    # orelhas
        for d in range(5):                                                                      # cicatriz em X no flanco (folha 04/12)
            b.caixa("corpo", (sx * 0.727, 0.1 + (d - 2) * 0.1, lombo - 0.6 + (d - 2) * 0.1), (0.014, 0.1, 0.1), "cicatriz")
            b.caixa("corpo", (sx * 0.727, 0.1 + (d - 2) * 0.1, lombo - 0.6 - (d - 2) * 0.1), (0.014, 0.1, 0.1), "cicatriz")
    b.caixa("cabeca", (-0.3, cc[1] - cab[1] / 2 - 0.008, cc[2] + 0.16), (0.07, 0.014, 0.42), "cicatriz")   # risco no olho direito
    b.mat("casco", "#1a1412")
    for nome in ("pata_fe", "pata_fd", "pata_te", "pata_td"):
        x, y, _ = b.ossos[nome][1]
        b.caixa(nome, (x, y, 0.07), (0.5, 0.5, 0.14), "casco")
    b.caixa("cauda", (0, 1.3 + 0.36, lombo - 0.62), (0.22, 0.16, 0.26), "crina")                 # tufo da cauda
    olhos(b, cc, cab, 0.27, 0.16, 0.14)
    return b


def saltador(b, comp, larg, alt, cabeca, pata_t, pata_f, mat_corpo="pelo"):
    """Coelho e sapo: traseiras grandes dobradas (pata_te/td), dianteiras curtas (pata_fe/fd), cabeça à frente."""
    pz = pata_t[2]
    zc = pz + alt / 2 - 0.01
    b.osso("corpo", "root", (0, 0, zc))
    b.caixa("corpo", (0, 0, zc), (larg, comp, alt), mat_corpo)
    for nome, sx in (("pata_te", 1), ("pata_td", -1)):                      # coxa + pé comprido no chão
        x = sx * (larg / 2 - pata_t[0] / 2 + 0.01)
        b.osso(nome, "corpo", (x, comp * 0.25, zc))
        b.caixa(nome, (x, comp * 0.25, zc - 0.01), (pata_t[0], comp * 0.45, alt * 0.85), mat_corpo)
        b.caixa(nome, (x, comp * 0.18, pz / 2), (pata_t[0], pata_t[1], pz), mat_corpo)
    for nome, sx in (("pata_fe", 1), ("pata_fd", -1)):
        x = sx * (larg / 2 - pata_f[0] / 2 - 0.01)
        b.osso(nome, "corpo", (x, -comp * 0.35, pz + pata_f[2]))
        b.caixa(nome, (x, -comp * 0.38, (pz + pata_f[2]) / 2), (pata_f[0], pata_f[1], pz + pata_f[2]), mat_corpo)
    cw, cd, ch = cabeca
    jy, jz = -comp / 2, zc + alt * 0.25
    b.osso("cabeca", "corpo", (0, jy, jz))
    cc = (0, jy - cd / 2 + 0.03, jz + ch * 0.25)
    b.caixa("cabeca", cc, cabeca, mat_corpo)
    return zc + alt / 2, cc


def esp_coelho():
    b = Bicho("coelho", 0.016)
    b.mat("pelo", "#a08060", "pelo"); b.mat("barriga", "#f2ece0"); b.mat("nariz", "#e08898"); b.mat("olho", "#141010")
    cab = (0.16, 0.16, 0.15)
    lombo, cc = saltador(b, 0.34, 0.2, 0.2, cab, (0.06, 0.18, 0.04), (0.05, 0.05, 0.05))
    b.caixa("corpo", (0, -0.02, lombo - 0.19), (0.14, 0.24, 0.03), "barriga")
    b.osso("cauda", "corpo", (0, 0.17, lombo - 0.06))
    b.caixa("cauda", (0, 0.19, lombo - 0.06), (0.08, 0.06, 0.08), "barriga")
    b.caixa("cabeca", (0, cc[1] - 0.085, cc[2] - 0.03), (0.07, 0.02, 0.05), "barriga")
    b.caixa("cabeca", (0, cc[1] - 0.096, cc[2] - 0.01), (0.03, 0.006, 0.02), "nariz")
    for sx in (1, -1):                                                                          # orelhas compridas, ponta para trás
        b.caixa("cabeca", (sx * 0.045, cc[1] + 0.03, cc[2] + 0.17), (0.045, 0.025, 0.2), "pelo")
        b.caixa("cabeca", (sx * 0.045, cc[1] + 0.017, cc[2] + 0.17), (0.025, 0.006, 0.15), "nariz")
    olhos(b, cc, cab, 0.06, 0.15, 0.032)
    return b


def esp_sapo():
    b = Bicho("sapo", 0.012)
    b.mat("pele", "#5a7a34", "manchas", "#3a5420"); b.mat("barriga", "#d8cc7a"); b.mat("olho", "#e8d040")
    cab = (0.22, 0.12, 0.08)
    lombo, cc = saltador(b, 0.22, 0.2, 0.11, cab, (0.06, 0.14, 0.03), (0.045, 0.045, 0.09), mat_corpo="pele")
    b.caixa("corpo", (0, 0, lombo - 0.095), (0.17, 0.2, 0.012), "barriga")
    b.caixa("cabeca", (0, cc[1] - 0.005, cc[2] - 0.045), (0.2, 0.1, 0.02), "barriga")                 # papo
    for sx in (1, -1):                                                                          # olhos saltados no alto
        b.caixa("cabeca", (sx * 0.07, cc[1] + 0.01, cc[2] + 0.055), (0.06, 0.06, 0.05), "pele")
        b.caixa("cabeca", (sx * 0.07, cc[1] - 0.023, cc[2] + 0.06), (0.04, 0.012, 0.03), "olho")
        b.caixa("cabeca", (sx * 0.07, cc[1] - 0.03, cc[2] + 0.06), (0.014, 0.006, 0.026), "olho_preto")
    b.mat("olho_preto", "#0c0c0c")
    return b


def esp_serpente():
    """Cobra do Colubo: cadeia de 7 gomos (seg0 = frente) que ondula pela guinada; cabeça em seg0."""
    b = Bicho("serpente", 0.025)
    b.mat("escamas", "#5e6a2a", "escamas", "#363e16"); b.mat("barriga", "#d0c888"); b.mat("lingua", "#c42a30"); b.mat("olho", "#e0c020")
    n, passo = 7, 0.4
    grossura = [0.3, 0.34, 0.34, 0.3, 0.25, 0.18, 0.11]
    z = 0.11
    for i in range(n):
        y = -1.1 + i * passo
        nome = "corpo" if i == 0 else f"seg{i}"
        b.osso(nome, "root" if i == 0 else ("corpo" if i == 1 else f"seg{i - 1}"), (0, y, z))
        g = grossura[i]
        b.caixa(nome, (0, y + passo / 2, g / 2), (g, passo + 0.02, g), "escamas")
        b.caixa(nome, (0, y + passo / 2, 0.006), (g * 0.8, passo, 0.012), "barriga")
    b.osso("cabeca", "corpo", (0, -1.1, z))
    cc = (0, -1.1 - 0.16, 0.13)
    cab = (0.36, 0.36, 0.22)
    b.caixa("cabeca", cc, cab, "escamas")
    b.caixa("cabeca", (0, cc[1] - 0.02, 0.03), (0.3, 0.32, 0.05), "barriga")
    b.caixa("cabeca", (0, cc[1] - 0.25, 0.07), (0.03, 0.14, 0.01), "lingua")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.17, cc[1] - 0.06, cc[2] + 0.07), (0.05, 0.08, 0.05), "olho")
    return b


def esp_caranguejo():
    """Caranguejo da praia: casca chata, 3 patas por lado (rolagem levanta), duas pinças à frente, olhos em haste."""
    b = Bicho("caranguejo", 0.02)
    b.mat("casca", "#d0502a", "manchas", "#a83a1c"); b.mat("pata", "#e07a40"); b.mat("olho", "#141414")
    zc = 0.2
    b.osso("corpo", "root", (0, 0, zc))
    b.caixa("corpo", (0, 0, zc), (0.46, 0.32, 0.14), "casca")
    b.caixa("corpo", (0, 0, zc + 0.08), (0.36, 0.24, 0.04), "casca")
    for i, y in enumerate((-0.07, 0.02, 0.11)):
        for sx, lado in ((1, "e"), (-1, "d")):
            nome = f"perna_{lado}{i}"
            b.osso(nome, "corpo", (sx * 0.22, y, zc))
            b.caixa(nome, (sx * 0.3, y, zc + 0.02), (0.16, 0.035, 0.035), "pata")
            b.caixa(nome, (sx * 0.39, y, zc / 2 + 0.01), (0.035, 0.035, zc), "pata")
    for sx, lado in ((1, "e"), (-1, "d")):
        nome = f"pinca_{lado}"
        b.osso(nome, "corpo", (sx * 0.16, -0.15, zc))
        b.caixa(nome, (sx * 0.2, -0.24, zc), (0.06, 0.16, 0.06), "pata")
        b.caixa(nome, (sx * 0.22, -0.38, zc + 0.02), (0.12, 0.14, 0.1), "casca")
        b.caixa(nome, (sx * 0.19, -0.46, zc + 0.05), (0.05, 0.08, 0.04), "casca")
        b.caixa("corpo", (sx * 0.08, -0.13, zc + 0.17), (0.03, 0.03, 0.2), "pata")               # hastes altas (folha 04/12)
        b.caixa("corpo", (sx * 0.08, -0.13, zc + 0.29), (0.06, 0.06, 0.06), "casca")
        b.caixa("corpo", (sx * 0.08, -0.161, zc + 0.295), (0.03, 0.006, 0.035), "olho")
    b.mat("barriga", "#e8c890")
    b.caixa("corpo", (0, -0.005, zc - 0.075), (0.38, 0.26, 0.02), "barriga")
    return b


def esp_corvo():
    b = Bicho("corvo", 0.02)
    b.mat("penas", "#1e2028", "penas", "#2e3448"); b.mat("bico", "#2a2a2e"); b.mat("pe", "#3a3a3e"); b.mat("olho", "#d8d8d0")
    cc = ave(b, 0.36, 0.16, 0.18, 0.12, (0.14, 0.15, 0.14), (0.13, 0.065), (0.4, 0.2, 0.03), (0.2, 0.12))
    olhos(b, cc, (0.13, 0.15, 0.13), 0.045, 0.18, 0.025)
    return b


ESPECIES_NOVAS = {"lobo": (esp_lobo, "quadrupede"), "lobo_alfa": (esp_lobo_alfa, "quadrupede"), "cervo": (esp_cervo, "quadrupede"),
                  "cabra": (esp_cabra, "quadrupede"), "rato": (esp_rato, "quadrupede"), "javali_rei": (esp_javali_rei, "quadrupede"),
                  "coelho": (esp_coelho, "saltador"), "sapo": (esp_sapo, "saltador"), "serpente": (esp_serpente, "serpente"),
                  "caranguejo": (esp_caranguejo, "caranguejo"), "corvo": (esp_corvo, "ave")}


ESPECIES = {"urso": (esp_urso, "quadrupede"), "tigre": (esp_tigre, "quadrupede"), "javali": (esp_javali, "quadrupede"),
            "crocodilo": (esp_crocodilo, "quadrupede"), "vaca": (esp_vaca, "quadrupede"), "ovelha": (esp_ovelha, "quadrupede"),
            "porco": (esp_porco, "quadrupede"), "galinha": (esp_galinha, "ave"), "cachorro": (esp_cachorro, "quadrupede"),
            "gato": (esp_gato, "quadrupede"), "gaivota": (esp_gaivota, "ave"), **ESPECIES_NOVAS}


# ------------------------------------------------------------------------------------------------ clipes
class Clipes:
    """Chaves por quadro: {osso: (arfagem, guinada, rolagem) graus no mundo, 'root_z': m (sobe), 'root_y': m (+ = para trás)}."""

    def __init__(self, rig):
        self.rig = rig
        self.manifesto = {}
        for pb in rig.pose.bones:
            pb.rotation_mode = "QUATERNION"

    def clipe(self, nome, quadros, chaves, laco=False, impacto=None):
        acao = bpy.data.actions.new(nome)
        acao.use_fake_user = True
        self.rig.animation_data_create()
        self.rig.animation_data.action = acao
        for q in sorted(chaves):
            for pb in self.rig.pose.bones:
                pb.rotation_quaternion = (1, 0, 0, 0)
                pb.location = (0, 0, 0)
            for osso, v in chaves[q].items():
                if osso == "root_z":
                    loc = self.rig.pose.bones["root"].location
                    self.rig.pose.bones["root"].location = (loc[0], float(v), loc[2])     # Y do osso = cima
                    continue
                if osso == "root_y":
                    loc = self.rig.pose.bones["root"].location
                    self.rig.pose.bones["root"].location = (loc[0], loc[1], -float(v))    # Z do osso = −Y do mundo
                    continue
                if osso.endswith("@"):                                          # "osso@": desloca em metros do mundo (x, y, z), p. ex. recolher no casco
                    pb = self.rig.pose.bones.get(osso[:-1])
                    if pb is not None:
                        pb.location = (float(v[0]), float(v[2]), -float(v[1]))
                    continue
                if osso not in self.rig.pose.bones:
                    continue
                v = tuple(v) + (0.0,) * (3 - len(v))
                e = Euler((math.radians(v[0]), math.radians(v[1]), math.radians(v[2])), "XYZ")
                self.rig.pose.bones[osso].rotation_quaternion = e.to_quaternion()
            for pb in self.rig.pose.bones:
                pb.keyframe_insert("rotation_quaternion", frame=q)
                pb.keyframe_insert("location", frame=q)
        self.manifesto[nome] = {"quadros": quadros, "duracao": quadros / FPS, "laco": laco,
                                "impacto": (impacto / FPS if impacto is not None else None)}
        self.rig.animation_data.action = None


def _pernas(a, fase):
    """Passo diagonal do quadrúpede: FE e TD juntas, FD e TE opostas. `fase` ∈ {+1, −1}."""
    return {"pata_fe": (a * fase,), "pata_td": (a * fase,), "pata_fd": (-a * fase,), "pata_te": (-a * fase,)}


def clipes_quadrupede(c, larg, pesado):
    v = 0.6 if pesado else 1.0                     # bicho pesado: passo mais curto
    c.clipe("idle", 48, {0: {}, 24: {"corpo": (1.5,), "cabeca": (5, 10), "cauda": (0, 18), "root_z": 0.01}, 48: {}}, laco=True)
    c.clipe("walk", 24, {0: {**_pernas(24 * v, 1), "cabeca": (2,)}, 6: {"root_z": 0.02, "cabeca": (-2,)},
                         12: {**_pernas(24 * v, -1), "cabeca": (2,)}, 18: {"root_z": 0.02, "cabeca": (-2,)},
                         24: {**_pernas(24 * v, 1), "cabeca": (2,)}}, laco=True)
    c.clipe("run", 16, {0: {"pata_fe": (40 * v,), "pata_fd": (30 * v,), "pata_te": (-40 * v,), "pata_td": (-30 * v,), "corpo": (-5,)},
                        4: {"root_z": 0.07, "cauda": (-15,)},
                        8: {"pata_fe": (-40 * v,), "pata_fd": (-30 * v,), "pata_te": (40 * v,), "pata_td": (30 * v,), "corpo": (5,)},
                        12: {"root_z": 0.07, "cauda": (-15,)},
                        16: {"pata_fe": (40 * v,), "pata_fd": (30 * v,), "pata_te": (-40 * v,), "pata_td": (-30 * v,), "corpo": (-5,)}},
            laco=True)
    c.clipe("attack", 20, {0: {}, 6: {"cabeca": (-22,), "root_y": 0.15, "pata_fe": (12,), "pata_fd": (12,)},
                           10: {"cabeca": (28,), "root_y": -0.35, "pata_fe": (-28,), "pata_fd": (-28,), "corpo": (4,)},
                           14: {"cabeca": (12,), "root_y": -0.2}, 20: {}}, impacto=10)
    c.clipe("damage", 10, {0: {}, 3: {"corpo": (-8,), "cabeca": (-18,), "root_y": 0.12}, 10: {}})
    c.clipe("death", 30, {0: {}, 10: {"root": (0, 0, 35), "root_z": 0.05, "cabeca": (15,)},
                          22: {"root": (0, 0, 90), "root_z": larg / 2, "cabeca": (25,), "pata_fe": (-25,), "pata_te": (25,)},
                          30: {"root": (0, 0, 90), "root_z": larg / 2, "cabeca": (25,), "pata_fe": (-25,), "pata_te": (25,)}})


def clipes_ave(c, larg):
    c.clipe("idle", 48, {0: {}, 12: {"cabeca": (0, 25)}, 30: {"cabeca": (0, -20), "cauda": (-10,)}, 48: {}}, laco=True)
    c.clipe("walk", 16, {0: {"perna_e": (30,), "perna_d": (-30,), "corpo": (0, 0, 4), "cabeca": (10,)},
                         8: {"perna_e": (-30,), "perna_d": (30,), "corpo": (0, 0, -4), "cabeca": (-6,)},
                         16: {"perna_e": (30,), "perna_d": (-30,), "corpo": (0, 0, 4), "cabeca": (10,)}}, laco=True)
    c.clipe("run", 10, {0: {"perna_e": (45,), "perna_d": (-45,), "asa_e": (0, 0, 25), "asa_d": (0, 0, -25), "corpo": (8,)},
                        5: {"perna_e": (-45,), "perna_d": (45,), "asa_e": (0, 0, 10), "asa_d": (0, 0, -10), "corpo": (8,), "root_z": 0.03},
                        10: {"perna_e": (45,), "perna_d": (-45,), "asa_e": (0, 0, 25), "asa_d": (0, 0, -25), "corpo": (8,)}}, laco=True)
    c.clipe("attack", 14, {0: {}, 3: {"cabeca": (-20,)}, 6: {"cabeca": (55,), "corpo": (12,)}, 14: {}}, impacto=6)
    c.clipe("damage", 8, {0: {}, 2: {"corpo": (-10,), "asa_e": (0, 0, 40), "asa_d": (0, 0, -40), "root_y": 0.08}, 8: {}})
    c.clipe("death", 24, {0: {}, 10: {"root": (0, 0, 40)}, 18: {"root": (0, 0, 90), "root_z": larg / 2, "asa_e": (0, 0, 30)},
                          24: {"root": (0, 0, 90), "root_z": larg / 2, "asa_e": (0, 0, 30)}})
    asas = lambda a: {"asa_e": (0, 0, a), "asa_d": (0, 0, -a)}
    c.clipe("fly", 12, {0: {**asas(55), "perna_e": (70,), "perna_d": (70,)}, 6: {**asas(-35), "perna_e": (70,), "perna_d": (70,)},
                        12: {**asas(55), "perna_e": (70,), "perna_d": (70,)}}, laco=True)
    c.clipe("gliding", 48, {0: {**asas(6), "perna_e": (70,), "perna_d": (70,), "cauda": (0, 8)},
                            24: {**asas(-4), "perna_e": (70,), "perna_d": (70,), "cauda": (0, -8), "root_z": 0.04},
                            48: {**asas(6), "perna_e": (70,), "perna_d": (70,), "cauda": (0, 8)}}, laco=True)


def clipes_saltador(c, larg):
    """Coelho/sapo: o passo é um PULO (agacha, estica as traseiras no ar, pousa)."""
    def pulo(alt, q):
        return {0: {"pata_te": (-15,), "pata_td": (-15,), "corpo": (6,)},
                q // 4: {"pata_te": (55,), "pata_td": (55,), "pata_fe": (-35,), "pata_fd": (-35,), "corpo": (-14,), "root_z": alt * 0.8},
                q // 2: {"pata_te": (30,), "pata_td": (30,), "pata_fe": (-10,), "pata_fd": (-10,), "corpo": (0,), "root_z": alt},
                3 * q // 4: {"pata_fe": (20,), "pata_fd": (20,), "corpo": (10,), "root_z": alt * 0.35},
                q: {"pata_te": (-15,), "pata_td": (-15,), "corpo": (6,)}}
    c.clipe("idle", 48, {0: {}, 10: {"cabeca": (-6,)}, 14: {"cabeca": (2,)}, 30: {"cabeca": (0, 15)}, 48: {}}, laco=True)
    c.clipe("walk", 16, pulo(larg * 0.45, 16), laco=True)
    c.clipe("run", 12, pulo(larg * 0.9, 12), laco=True)
    c.clipe("attack", 14, {0: {}, 4: {"corpo": (12,), "cabeca": (10,)}, 7: {"corpo": (-10,), "root_y": -0.08, "cabeca": (-15,)}, 14: {}},
            impacto=7)
    c.clipe("damage", 8, {0: {}, 2: {"corpo": (-14,), "root_y": 0.06, "root_z": larg * 0.2}, 8: {}})
    c.clipe("death", 20, {0: {}, 8: {"root": (0, 0, 60), "root_z": larg * 0.3}, 14: {"root": (0, 0, 90), "root_z": larg / 2},
                          20: {"root": (0, 0, 90), "root_z": larg / 2, "pata_te": (40,), "pata_td": (40,)}})


def clipes_serpente(c, larg):
    """Ondulação: cada gomo gira na guinada com atraso de fase (a onda corre da cabeça para a cauda)."""
    gomos = ["corpo"] + [f"seg{i}" for i in range(1, 7)]

    def onda(a, quadros, passos=8):
        ch = {}
        for k in range(passos + 1):
            t = k / passos
            ch[round(t * quadros)] = {g: (0, a * math.sin(2 * math.pi * t - i * 0.9) * (0.6 if i == 0 else 1.0)) for i, g in enumerate(gomos)}
        return ch
    idle = onda(5, 48)
    for q in idle:
        idle[q]["cabeca"] = (-8 if q in (12, 18, 24) else 0, 0)
    c.clipe("idle", 48, idle, laco=True)
    c.clipe("walk", 24, onda(22, 24), laco=True)
    c.clipe("run", 14, onda(30, 14), laco=True)
    c.clipe("attack", 18, {0: {}, 5: {"cabeca": (-45,), "corpo": (-20,), "seg1": (25,), "root_y": 0.15},
                           9: {"cabeca": (10,), "corpo": (8,), "seg1": (-6,), "root_y": -0.45},
                           13: {"cabeca": (0,), "root_y": -0.25}, 18: {}}, impacto=9)
    c.clipe("damage", 8, {0: {}, 2: {"corpo": (0, 25), "seg2": (0, -30), "seg4": (0, 25), "cabeca": (-20,)}, 8: {}})
    c.clipe("death", 28, {0: {}, 10: {"root": (0, 0, 60), "seg2": (0, 30), "seg4": (0, -30)},
                          20: {"root": (0, 0, 175), "root_z": larg, "seg2": (0, 20), "seg4": (0, -20)},
                          28: {"root": (0, 0, 175), "root_z": larg, "seg2": (0, 20), "seg4": (0, -20)}})


def clipes_caranguejo(c, larg):
    """Patas em trinca alternada (e0, d1, e2 contra d0, e1, d2) levantando pela rolagem; pinças abrem e fecham."""
    a_ = ["perna_e0", "perna_d1", "perna_e2"]
    b_ = ["perna_d0", "perna_e1", "perna_d2"]

    def lev(grupo, ang):
        return {n: (0, 0, ang if "_e" in n else -ang) for n in grupo}
    pinca = lambda ang: {"pinca_e": (0, ang), "pinca_d": (0, -ang)}
    c.clipe("idle", 40, {0: pinca(0), 10: pinca(18), 16: pinca(0), 26: {**pinca(12), "corpo": (0, 0, 3)}, 40: pinca(0)}, laco=True)
    c.clipe("walk", 12, {0: {**lev(a_, 22), "corpo": (0, 0, 3)}, 6: {**lev(b_, 22), "corpo": (0, 0, -3)}, 12: {**lev(a_, 22), "corpo": (0, 0, 3)}},
            laco=True)
    c.clipe("run", 8, {0: lev(a_, 30), 4: lev(b_, 30), 8: lev(a_, 30)}, laco=True)
    c.clipe("attack", 14, {0: {}, 4: {"pinca_e": (-40, 25), "pinca_d": (-40, -25)}, 8: {"pinca_e": (20, -10), "pinca_d": (20, 10),
                                                                                         "root_y": -0.08}, 14: {}}, impacto=8)
    c.clipe("damage", 8, {0: {}, 2: {"corpo": (-12,), "root_y": 0.06, **pinca(30)}, 8: {}})
    c.clipe("death", 20, {0: {}, 10: {"root": (0, 0, 90), "root_z": 0.12}, 20: {"root": (0, 0, 180), "root_z": 0.22, **lev(a_ + b_, 40)}})


def clipe_uivo(c):
    """Lobo: senta a traseira, ergue a cabeça e uiva (o evento da Matilha toca este clipe direto no AnimationPlayer)."""
    c.clipe("howl", 48, {0: {}, 8: {"corpo": (-18,), "cabeca": (-55,), "pata_te": (-30,), "pata_td": (-30,), "root_z": -0.05},
                         36: {"corpo": (-18,), "cabeca": (-62,), "pata_te": (-30,), "pata_td": (-30,), "root_z": -0.05}, 48: {}})


# ------------------------------------------------------------------------------------------------ prévia
def fotografar(rig, corpo, id_, clipes):
    os.makedirs(PASTA_PREVIA, exist_ok=True)
    cena = bpy.context.scene
    # Cycles na CPU (04/12/2026): Workbench/EEVEE usam a GPU e o driver NVIDIA descasado derrubava o Blender (docs/erros.md).
    try:
        cena.render.engine = "CYCLES"
    except TypeError:
        pass
    cena.cycles.device = "CPU"
    cena.cycles.samples = 12
    cena.cycles.use_denoising = False
    try:
        cena.view_settings.view_transform = "Standard"
    except TypeError:
        pass
    cena.render.resolution_x, cena.render.resolution_y = 540, 360
    cena.render.film_transparent = False
    if bpy.data.objects.get("sol") is None:               # céu claro + sol (a cena limpa pode manter um mundo vazio, escuro)
        cena.world = cena.world or bpy.data.worlds.new("mundo")
        cena.world.use_nodes = True
        fundo = next(n for n in cena.world.node_tree.nodes if n.type == "BACKGROUND")
        fundo.inputs["Color"].default_value = (0.75, 0.82, 0.9, 1.0)
        fundo.inputs["Strength"].default_value = 0.8
        sol = bpy.data.objects.new("sol", bpy.data.lights.new("sol", "SUN"))
        sol.data.energy = 3.5
        sol.rotation_euler = (0.8, 0.3, 0.6)
        bpy.context.collection.objects.link(sol)
    caixa = [corpo.matrix_world @ Vector(v) for v in corpo.bound_box]
    tam = max(max(v[i] for v in caixa) - min(v[i] for v in caixa) for i in range(3))
    centro = sum(caixa, Vector()) / 8
    cam_d = bpy.data.cameras.new("cam")
    cam_d.type = "ORTHO"
    cam_d.ortho_scale = tam * 1.6
    cam = bpy.data.objects.new("cam", cam_d)
    bpy.context.collection.objects.link(cam)
    cena.camera = cam
    cam.location = centro + Vector((-1.6, -2.0, 1.1)) * tam * 2
    cam.rotation_euler = (centro - cam.location).to_track_quat("-Z", "Y").to_euler()
    for nome, quadro in (("repouso", None), ("walk", 6)):
        if quadro is None:
            rig.animation_data.action = None
            for pb in rig.pose.bones:
                pb.rotation_quaternion = (1, 0, 0, 0)
                pb.location = (0, 0, 0)
        else:
            rig.animation_data.action = bpy.data.actions[nome]
            cena.frame_set(quadro)
        cena.render.filepath = os.path.join(PASTA_PREVIA, f"{id_}_{nome}.png")
        bpy.ops.render.render(write_still=True)
    rig.animation_data.action = None


# ------------------------------------------------------------------------------------------------ principal
def principal(especies=None, prefixo="dawn_animal_", pesados=("urso", "crocodilo", "vaca", "javali_rei")):
    """`especies`/`prefixo`/`pesados` (04/12/2026): o mesmo gerador serve a outras ilhas (tools/blender/animais_ilhas.py troca também as
    pastas PASTA_* e MANIFESTO deste módulo antes de chamar)."""
    especies = especies or ESPECIES
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    so = next((a.split("=", 1)[1].split(",") for a in args if a.startswith("--so=")), None)
    previa = "--previa" in args
    os.makedirs(PASTA_BLEND, exist_ok=True)
    manifesto = json.load(open(MANIFESTO)) if os.path.exists(MANIFESTO) else {}
    for id_, (fabrica, tipo) in especies.items():
        if so and id_ not in so:
            continue
        limpar()
        b = fabrica()
        rig, corpo = b.montar()
        larg = max(c[2][0] for c in b.caixas if c[0] == "corpo")
        c = Clipes(rig)
        if tipo == "ave":
            clipes_ave(c, larg)
        elif tipo == "saltador":
            clipes_saltador(c, larg)
        elif tipo == "serpente":
            clipes_serpente(c, larg)
        elif tipo == "caranguejo":
            clipes_caranguejo(c, larg)
        else:
            clipes_quadrupede(c, larg, id_ in pesados)
        if id_ in ("lobo", "lobo_alfa"):
            clipe_uivo(c)
        bpy.context.scene.render.fps = FPS
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(PASTA_BLEND, f"{id_}.blend"))
        bpy.ops.object.select_all(action="DESELECT")
        rig.select_set(True)
        corpo.select_set(True)
        destino = os.path.join(PASTA_GLB, f"{prefixo}{id_}.glb")
        bpy.ops.export_scene.gltf(filepath=destino, export_format="GLB", use_selection=True, export_animations=True,
                                  export_animation_mode="ACTIONS", export_skins=True, export_yup=True, export_force_sampling=True,
                                  export_frame_range=False)
        manifesto[id_] = {"tipo": tipo, "glb": os.path.relpath(destino, RAIZ), "caixas": len(b.caixas), "clipes": c.manifesto}
        print(f"OK {id_:10} {len(b.caixas):3} caixas  {len(c.manifesto)} clipes -> {os.path.relpath(destino, RAIZ)}")
        if previa:
            fotografar(rig, corpo, id_, c.manifesto)
    with open(MANIFESTO, "w") as f:
        json.dump(manifesto, f, indent=2, ensure_ascii=False)


if __name__ == "__main__":
    principal()
