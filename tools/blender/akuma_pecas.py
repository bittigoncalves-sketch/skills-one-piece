"""Peças parciais dos golpes das frutas (13/12/2026, docs/PLANO_MECANICAS_FRUTAS_CODEX.md). Low-poly, cor lisa por material.

Uso:  blender -b -P tools/blender/akuma_pecas.py -- [pasta_de_saida] [previa.png]
Convenção: no Blender a peça aponta para +Y e o alto é +Z (no Godot isso vira -Z, a frente). A origem é o ponto de encaixe (cotovelo, punho, boca, base).
"""
import math
import os
import sys

import bpy
import bmesh
from mathutils import Vector

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SAIDA = ARGS[0] if ARGS else os.path.join(RAIZ, "assets", "akumas_vfx")
PREVIA = ARGS[1] if len(ARGS) > 1 else ""

_mats = {}


def mat(hexa):
    if hexa not in _mats:
        m = bpy.data.materials.new("m_" + hexa)
        m.use_nodes = True
        rgb = [int(hexa[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
        lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in rgb]
        b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        b.inputs["Base Color"].default_value = (*lin, 1.0)
        b.inputs["Roughness"].default_value = 0.85
        m.use_backface_culling = False
        _mats[hexa] = m
    return _mats[hexa]


class Peca:
    def __init__(self, nome):
        self.nome = nome
        self.bm = bmesh.new()
        self.cores = []

    def _indice(self, cor):
        if cor not in self.cores:
            self.cores.append(cor)
        return self.cores.index(cor)

    def malha(self, verts, faces, cor):
        vs = [self.bm.verts.new(v) for v in verts]
        for f in faces:
            face = self.bm.faces.new([vs[i] for i in f])
            face.material_index = self._indice(cor)

    def anel(self, centro, eixo, rx, rz, lados):
        eixo = Vector(eixo).normalized()
        lado = eixo.orthogonal().normalized()
        if abs(eixo.z) < 0.99:
            lado = eixo.cross(Vector((0, 0, 1))).normalized()
        cima = lado.cross(eixo).normalized()
        return [Vector(centro) + lado * math.cos(math.tau * i / lados) * rx + cima * math.sin(math.tau * i / lados) * rz for i in range(lados)]

    def tubo(self, pontos, raios, cor, lados=8, tampas=True):
        """Tubo facetado por uma linha de pontos; `raios` = [(rx, rz)] em cada ponto. Raio 0 na ponta fecha em bico."""
        verts, n = [], len(pontos)
        for i, p in enumerate(pontos):
            a = Vector(pontos[max(i - 1, 0)])
            b = Vector(pontos[min(i + 1, n - 1)])
            rx, rz = raios[i]
            verts += self.anel(p, b - a, max(rx, 0.002), max(rz, 0.002), lados)
        faces = []
        for i in range(n - 1):
            for k in range(lados):
                k2 = (k + 1) % lados
                faces.append([i * lados + k, i * lados + k2, (i + 1) * lados + k2, (i + 1) * lados + k])
        if tampas:
            faces.append(list(range(lados))[::-1])
            faces.append(list(range((n - 1) * lados, n * lados)))
        self.malha(verts, faces, cor)

    def cone(self, base, ponta, r, cor, lados=6):
        base, ponta = Vector(base), Vector(ponta)
        self.tubo([base, ponta], [(r, r), (0, 0)], cor, lados)

    def garra(self, base, rumo, comprimento, r, cor, curva=(0, 0, -1)):
        base, rumo, curva = Vector(base), Vector(rumo).normalized(), Vector(curva).normalized()
        meio = base + rumo * comprimento * 0.6 + curva * comprimento * 0.1
        ponta = base + rumo * comprimento + curva * comprimento * 0.45
        self.tubo([base, meio, ponta], [(r, r), (r * 0.65, r * 0.65), (0, 0)], cor, 5)

    def esfera(self, centro, rx, ry, rz, cor, lados=10, aneis=6):
        c = Vector(centro)
        pontos, raios = [], []
        for i in range(aneis + 1):
            a = -math.pi / 2 + math.pi * i / aneis
            pontos.append(c + Vector((0, math.sin(a) * ry, 0)))
            raios.append((math.cos(a) * rx, math.cos(a) * rz))
        self.tubo(pontos, raios, cor, lados, tampas=False)

    def caixa(self, centro, tam, cor):
        c, t = Vector(centro), Vector(tam) * 0.5
        v = [c + Vector((sx * t.x, sy * t.y, sz * t.z)) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
        self.malha(v, [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]], cor)

    def leque(self, pontos, cor):
        """Membrana: triângulos a partir do primeiro ponto."""
        faces = [[0, i, i + 1] for i in range(1, len(pontos) - 1)]
        for afasta, f in ((0.006, faces), (-0.006, [x[::-1] for x in faces])):      # as duas faces, senão um lado fica sem luz
            self.malha([Vector(p) + Vector((0, afasta, 0)) for p in pontos], f, cor)

    def salvar(self):
        malha = bpy.data.meshes.new(self.nome)
        self.bm.to_mesh(malha)
        self.bm.free()
        for cor in self.cores:
            malha.materials.append(mat(cor))
        obj = bpy.data.objects.new(self.nome, malha)
        bpy.context.scene.collection.objects.link(obj)
        return obj


# ------------------------------------------------------------------ peças
def imu_ponta():
    p = Peca("imu_ponta")     # ponta triangular 0,8 (comprimento) x 0,5 (largura), base na origem
    p.malha([(-0.25, 0, 0), (0.25, 0, 0), (0, 0.8, 0), (0, 0.22, 0.09), (0, 0.22, -0.09)],
            [[0, 2, 3], [2, 1, 3], [1, 0, 3], [2, 0, 4], [1, 2, 4], [0, 1, 4]], "140812")
    p.tubo([(-0.25, 0, 0), (0, 0.8, 0), (0.25, 0, 0)], [(0.018, 0.018)] * 3, "c23346", 4)
    return p.salvar()


def kanabo():
    p = Peca("kanabo")         # 1,8 m, cabeça de 0,35 m de diâmetro com espinhos; origem na empunhadura
    p.tubo([(0, -0.25, 0), (0, 0.5, 0)], [(0.055, 0.055), (0.06, 0.06)], "3a2a22")
    p.esfera((0, -0.27, 0), 0.08, 0.06, 0.08, "c9a24a", 8, 4)
    p.tubo([(0, 0.5, 0), (0, 0.62, 0), (0, 1.45, 0), (0, 1.55, 0)], [(0.08, 0.08), (0.14, 0.14), (0.175, 0.175), (0.11, 0.11)], "26222b", 8)
    p.tubo([(0, 0.58, 0), (0, 0.66, 0)], [(0.15, 0.15)] * 2, "c9a24a", 8)
    for k in range(5):
        y = 0.75 + k * 0.17
        r = 0.145 + k * 0.007
        for i in range(6):
            a = math.tau * (i + (k % 2) * 0.5) / 6
            d = Vector((math.cos(a), 0, math.sin(a)))
            p.cone(Vector((0, y, 0)) + d * r * 0.93, Vector((0, y, 0)) + d * (r + 0.1), 0.04, "d8d4c4", 5)
    return p.salvar()


def braquio_pod():
    p = Peca("braquio_pod")      # lançador 0,55 (fundo) x 0,35 x 0,40
    p.caixa((0, 0, 0), (0.35, 0.55, 0.40), "4a4f55")
    p.caixa((0, -0.1, 0.22), (0.3, 0.3, 0.06), "a76b48")
    for x in (-0.08, 0.08):
        for z in (-0.09, 0.09):
            p.tubo([(x, 0.26, z), (x, 0.3, z)], [(0.065, 0.065)] * 2, "a76b48", 8)
            p.cone((x, 0.27, z), (x, 0.38, z), 0.045, "d8d4c4")
    return p.salvar()


def braquio_missil():
    p = Peca("braquio_missil")   # 0,6 x 0,18
    p.tubo([(0, -0.3, 0), (0, 0.12, 0)], [(0.09, 0.09)] * 2, "6d7650")
    p.cone((0, 0.12, 0), (0, 0.3, 0), 0.09, "d98e5c", 8)
    for a in range(4):
        d = Vector((math.cos(math.pi / 2 * a), 0, math.sin(math.pi / 2 * a)))
        p.malha([d * 0.08 + Vector((0, -0.14, 0)), d * 0.17 + Vector((0, -0.3, 0)), d * 0.08 + Vector((0, -0.3, 0))], [[0, 1, 2]], "4a4f55")
    return p.salvar()


PECAS = [imu_ponta, kanabo, braquio_pod, braquio_missil]


def exportar(obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.gltf(filepath=os.path.join(SAIDA, obj.name + ".glb"), export_format="GLB", use_selection=True, export_yup=True, export_apply=True)


def previa(objetos):
    """Folha de conferência: cada peça numa célula, vista de três quartos."""
    cena = bpy.context.scene
    colunas = 5
    for i, o in enumerate(objetos):
        caixa = [Vector(c) for c in o.bound_box]
        centro = sum(caixa, Vector()) / 8
        tam = max((caixa[6] - caixa[0]).length, 0.001)
        escala = 2.2 / tam
        o.scale = (escala,) * 3
        o.rotation_euler = (0, 0, math.radians(55))
        alvo = Vector(((i % colunas) * 2.6, 0, -(i // colunas) * 2.6))
        o.location = alvo - o.rotation_euler.to_matrix() @ (centro * escala)
    linhas = (len(objetos) + colunas - 1) // colunas
    cam = bpy.data.cameras.new("cam")
    cam.type = "ORTHO"
    cam.ortho_scale = colunas * 2.6
    c = bpy.data.objects.new("cam", cam)
    cena.collection.objects.link(c)
    c.location = ((colunas - 1) * 1.3, -20, -(linhas - 1) * 1.3 + 7.3)
    c.rotation_euler = (math.radians(70), 0, 0)
    cena.camera = c
    for ang in ((45, 0, 30), (60, 0, -55)):
        luz = bpy.data.lights.new("sol", "SUN")
        luz.energy = 3.0
        o = bpy.data.objects.new("sol", luz)
        o.rotation_euler = [math.radians(a) for a in ang]
        cena.collection.objects.link(o)
    mundo = bpy.data.worlds.new("fundo")
    mundo.use_nodes = True
    next(n for n in mundo.node_tree.nodes if n.type == "BACKGROUND").inputs[0].default_value = (0.18, 0.2, 0.24, 1)
    cena.world = mundo
    cena.render.resolution_x = 1400
    cena.render.resolution_y = int(1400 * linhas / colunas)
    cena.render.filepath = PREVIA
    bpy.ops.render.render(write_still=True)


bpy.ops.wm.read_factory_settings(use_empty=True)
os.makedirs(SAIDA, exist_ok=True)
objetos = [f() for f in PECAS]
for obj in objetos:
    exportar(obj)
    print("PECA", obj.name, len(obj.data.polygons), "faces")
if PREVIA:
    previa(objetos)
