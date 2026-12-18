"""VEGETAÇÃO DA DAWN ISLAND (04/12/2026, docs/DAWN_VEGETACAO_PLANO.md fase V4). Caixas voxel a partir das folhas do Codex (lote G).

    blender -b --python tools/blender/plantas_dawn.py                        # todas -> GLB
    blender -b --python tools/blender/plantas_dawn.py -- --previa            # + prévias 3/4
    blender -b --python tools/blender/plantas_dawn.py -- --so=carvalho_grande,palmeira_coco

Referências: art_src/references/dawn_flora_codex/<id>_folha.png (+ LEIA-ME.md com as medidas). Azulejos 16×16 do Codex em
assets/textures/dawn_island/plantas/<id>/<material>.png (contrato de nomes: mensagem #473 ao Codex).

Saídas: mapas/modelos/dawn_planta_<id>.glb · art_src/blender/dawn_island/plantas/<id>.blend · manifesto.json ·
art_src/validation/dawn_island/plantas/<id>.png (com --previa).

OBJETOS no .glb (nomes lidos pelo jogo):
  Corpo        tudo que se vê.
  Coletavel    (opcional) a parte que some ao colher (amoras, o trevo de 4 folhas); sem ela, a planta inteira some.
  Colisao      (opcional) caixas de colisão — a `BibliotecaDeModelos` usa SÓ ela e não a mostra.

ESCALADA (árvores escaláveis, `escalavel` no registro): a colisão é o TRONCO (caixa do chão ao topo da copa) + a COPA como laje achatada
rente ao topo do tronco, com um CANAL de 1 m na face dos nós (a "escada"). Sobe-se pela face dos nós até a borda do tronco e sai em cima,
já sobre a laje. Nas outras faces a copa bloqueia por baixo (de propósito: os nós dizem por onde se sobe).
"""
import json
import math
import os
import random
import sys

import bpy
from mathutils import Vector

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
PASTA_GLB = os.path.join(RAIZ, "mapas", "modelos")
PASTA_BLEND = os.path.join(RAIZ, "art_src", "blender", "dawn_island", "plantas")
PASTA_TEX = os.path.join(RAIZ, "assets", "textures", "dawn_island", "plantas")
PASTA_PREVIA = os.path.join(RAIZ, "art_src", "validation", "dawn_island", "plantas")
MANIFESTO = os.path.join(PASTA_BLEND, "manifesto.json")
CANAL = 1.4           # m de fundo do canal da escada na laje da copa (diante da face dos nós)
CANAL_LARG = 1.6      # m de largura do canal (cápsula do jogador: 1,0 m)
LAJE = 0.5            # m de espessura da laje caminhável da copa


def limpar():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for bloco in (bpy.data.meshes, bpy.data.materials, bpy.data.images, bpy.data.cameras, bpy.data.lights):
        for item in list(bloco):
            bloco.remove(item)


def material(planta, nome, brilho=0.0):
    """brilho: força da emissão (usa o próprio azulejo) ou (força, outro_azulejo) — a emissão vem de OUTRO azulejo (o cogumelo-lume:
    cor do dia como base, `chapeu_noite` só como brilho; com o azulejo claro da noite como base, a luz do dia o estourava em branco)."""
    tile_brilho = None
    if isinstance(brilho, tuple):
        brilho, tile_brilho = brilho
    caminho = os.path.join(PASTA_TEX, planta, nome + ".png")
    m = bpy.data.materials.new(f"{planta}_{nome}")
    m.use_nodes = True
    nos = m.node_tree.nodes
    bsdf = next(n for n in nos if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Roughness"].default_value = 1.0
    if os.path.exists(caminho):
        tex = nos.new("ShaderNodeTexImage")
        tex.image = bpy.data.images.load(caminho)
        tex.image.pack()
        tex.interpolation = "Closest"
        tex.extension = "REPEAT"
        m.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
        if brilho > 0.0:
            fonte = tex
            outro = os.path.join(PASTA_TEX, planta, tile_brilho + ".png") if tile_brilho else ""
            if outro and os.path.exists(outro):
                fonte = nos.new("ShaderNodeTexImage")
                fonte.image = bpy.data.images.load(outro)
                fonte.image.pack()
                fonte.interpolation = "Closest"
                fonte.extension = "REPEAT"
            m.node_tree.links.new(fonte.outputs["Color"], bsdf.inputs["Emission Color"])
            bsdf.inputs["Emission Strength"].default_value = brilho
    else:
        print(f"  (aviso) sem azulejo {planta}/{nome}.png: cor lisa")
        bsdf.inputs["Base Color"].default_value = (0.8, 0.2, 0.8, 1.0)
    return m


class Planta:
    """Acumula caixas por grupo (Corpo, Coletavel, Colisao) e monta um objeto por grupo."""

    def __init__(self, id_, px, brilho=None):
        self.id = id_
        self.px = px                  # metros por pixel do azulejo
        self.caixas = []              # (grupo, centro, tamanho, material)
        self.brilho = brilho or {}    # material -> força de emissão
        self.frutas = []              # pontos Fruta_* (pomar)

    def caixa(self, centro, tamanho, mat, grupo="Corpo"):
        self.caixas.append((grupo, tuple(centro), tuple(tamanho), mat))

    def colisao(self, centro, tamanho):
        self.caixas.append(("Colisao", tuple(centro), tuple(tamanho), None))

    def montar(self):
        mats = {}
        grupos = {}
        tile = 16.0 * self.px
        for k, (grupo, centro, tamanho, nome_mat) in enumerate(self.caixas):
            if nome_mat is not None and nome_mat not in mats:
                mats[nome_mat] = material(self.id, nome_mat, self.brilho.get(nome_mat, 0.0))
            o = _caixa(f"{self.id}_{grupo}_{k}", centro, tamanho, mats.get(nome_mat), tile, k)
            grupos.setdefault(grupo, []).append(o)
        objs = []
        for grupo, lista in grupos.items():
            bpy.ops.object.select_all(action="DESELECT")
            for o in lista:
                o.select_set(True)
            bpy.context.view_layer.objects.active = lista[0]
            if len(lista) > 1:
                bpy.ops.object.join()
            o = bpy.context.view_layer.objects.active
            o.name = grupo
            o.data.name = f"{self.id}_{grupo}"
            objs.append(o)
        for i, p in enumerate(self.frutas):
            e = bpy.data.objects.new(f"Fruta_{i + 1}", None)
            e.location = p
            bpy.context.collection.objects.link(e)
            objs.append(e)
        return objs


def _caixa(nome, centro, tamanho, mat, tile, semente):
    mesh = bpy.data.meshes.new(nome)
    x, y, z = centro
    a, b, c = (v / 2 for v in tamanho)
    verts = [(x - a, y - b, z - c), (x + a, y - b, z - c), (x + a, y + b, z - c), (x - a, y + b, z - c),
             (x - a, y - b, z + c), (x + a, y - b, z + c), (x + a, y + b, z + c), (x - a, y + b, z + c)]
    faces = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    mesh.from_pydata(verts, [], faces)
    if mat is not None:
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
    return obj


# ------------------------------------------------------------------------------------------------ moldes
# Frente = −Y (o exportador leva a +Z do Godot). A ESCADA (nós salientes) fica na face da FRENTE.
def tronco(p, alt, larg, nos=True, base=0.0, no_cada=0.8):
    p.caixa((0, 0, base + alt / 2), (larg, larg, alt), "tronco")
    if nos:
        z = base + 0.6
        i = 0
        while z < base + alt - 0.3:
            dx = (0.18 if i % 2 == 0 else -0.18) * larg
            p.caixa((dx, -larg / 2 - 0.1, z), (0.34, 0.2, 0.2), "tronco_no")
            z += no_cada
            i += 1


def raizes(p, larg, alt=0.45):
    for sx, sy in ((1, 0), (-1, 0), (0, 1), (0.6, -0.6), (-0.6, -0.6)):
        p.caixa((sx * (larg / 2 + 0.2), sy * (larg / 2 + 0.2), alt / 2), (0.45, 0.45, alt), "raiz")


def copa_plana(p, z_topo, lado, espessura, rnd, larg_tronco, bordas=True):
    """Copa achatada: laje de folhas com o topo plano em z_topo, sombra por baixo, blocos de borda pendentes."""
    p.caixa((0, 0, z_topo - espessura / 2), (lado, lado, espessura), "folhas")
    p.caixa((0, 0, z_topo - espessura - 0.15), (lado - 0.8, lado - 0.8, 0.3), "folhas_sombra")
    if bordas:
        for k in range(10):
            ang = k / 10 * math.tau + rnd.uniform(-0.2, 0.2)
            r = lado / 2 - 0.3
            p.caixa((math.cos(ang) * r, math.sin(ang) * r, z_topo - espessura - 0.35), (0.8, 0.8, 0.7), "folhas")


def colisao_escalavel(p, z_topo, larg_tronco, lado):
    """Tronco até o topo + laje da copa em volta, com CANAL na face dos nós (−Y).
    O canal tem CANAL_LARG de largura (≥ a cápsula do jogador, raio 0,5 m — com a largura do tronco, 1,0 m, a cápsula
    raspava nas bordas e travava a cabeça na laje; medido no test_escalar_arvore 04/12/2026) e CANAL de fundo."""
    p.colisao((0, 0, z_topo / 2), (larg_tronco, larg_tronco, z_topo))
    h = larg_tronco / 2
    c = max(h, CANAL_LARG / 2)                      # meia largura do canal
    zc = z_topo - LAJE / 2
    m = lado / 2
    fundo = h + CANAL                               # onde o canal acaba (−Y)
    p.colisao((0, (h + m) / 2, zc), (lado, m - h, LAJE))                                     # trás (+Y)
    p.colisao(((h + m) / 2, 0, zc), (m - h, 2 * h, LAJE))                                    # +X do tronco
    p.colisao((-(h + m) / 2, 0, zc), (m - h, 2 * h, LAJE))                                   # −X do tronco
    if m > fundo:
        p.colisao((0, -(fundo + m) / 2, zc), (lado, m - fundo, LAJE))                       # frente além do canal
    for s in (1, -1):                                                                        # laterais do canal
        p.colisao((s * (c + m) / 2, -(h + CANAL / 2), zc), (m - c, CANAL, LAJE))


# ------------------------------------------------------------------------------------------------ espécies
def pl_carvalho_grande():
    p = Planta("carvalho_grande", 1 / 16)
    rnd = random.Random(11)
    topo, larg, lado = 11.4, 1.0, 5.4
    tronco(p, topo - 1.0, larg)
    raizes(p, larg)
    for sx in (-1, 1):                                    # galhos em Y que seguram a copa
        p.caixa((sx * 1.2, 0, topo - 2.3), (1.6, 0.5, 0.5), "galho")
        p.caixa((sx * 1.9, 0, topo - 1.7), (0.5, 0.5, 1.2), "galho")
    copa_plana(p, topo, lado, 1.6, rnd, larg)
    colisao_escalavel(p, topo, larg, lado)
    return p, {"escalavel": True, "altura": topo}


def pl_palmeira_coco():
    p = Planta("palmeira_coco", 1 / 16)
    topo, larg = 8.6, 0.6
    tronco(p, topo - 0.4, larg)
    raizes(p, larg, 0.3)
    p.caixa((0, 0, topo - 0.1), (1.6, 1.6, 0.6), "folhas")                  # coroa (onde se fica de pé)
    for k in range(6):                                                          # folhas em leque, pendendo
        ang = k / 6 * math.tau
        for d, dz in ((1.2, 0.0), (2.2, -0.35), (3.1, -0.8)):
            p.caixa((math.cos(ang) * d, math.sin(ang) * d, topo + dz - 0.2), (1.1, 1.1, 0.25), "folhas" if d < 2.5 else "folhas_sombra")
    for k in range(5):                                                          # cocos pendurados logo abaixo da coroa, para fora do tronco
        ang = k / 5 * math.tau + 0.4
        p.caixa((math.cos(ang) * 0.75, math.sin(ang) * 0.75, topo - 0.75), (0.45, 0.45, 0.45), "fruto", "Coletavel")
    colisao_escalavel(p, topo + 0.2, larg, 2.6)
    return p, {"escalavel": True, "altura": topo + 0.2}


def pl_laranjeira():
    p = Planta("laranjeira", 1 / 16)
    rnd = random.Random(7)
    topo, larg, lado = 5.6, 0.7, 4.6
    tronco(p, topo - 0.8, larg)
    raizes(p, larg, 0.35)
    for sx in (-1, 1):
        p.caixa((sx * 0.9, 0, 3.6), (1.2, 0.4, 0.4), "galho")
    copa_plana(p, topo, lado, 1.2, rnd, larg)
    for k in range(8):                                                          # pontos de laranja para o pomar
        ang = k / 8 * math.tau
        p.frutas.append((math.cos(ang) * (lado / 2 - 0.2), math.sin(ang) * (lado / 2 - 0.2), topo - 1.5))
    colisao_escalavel(p, topo, larg, lado)
    return p, {"escalavel": True, "altura": topo, "frutifera": True}


def pl_salgueiro():
    p = Planta("salgueiro", 1 / 16)
    rnd = random.Random(5)
    topo, larg, lado = 8.4, 1.0, 6.0
    tronco(p, topo - 0.8, larg)
    raizes(p, larg)
    copa_plana(p, topo, lado, 1.0, rnd, larg, bordas=False)
    for k in range(16):                                                         # cortina de ramos pendentes (salgueiro-chorão)
        ang = k / 16 * math.tau
        r = lado / 2 - 0.2
        comp = rnd.uniform(2.0, 3.6)
        p.caixa((math.cos(ang) * r, math.sin(ang) * r, topo - 1.0 - comp / 2), (0.35, 0.35, comp), "folhas")
    colisao_escalavel(p, topo, larg, lado)
    return p, {"escalavel": True, "altura": topo}


def _conifera(id_, topo, larg, camadas):
    p = Planta(id_, 1 / 16)
    tronco(p, topo - 0.5, larg, nos=False)
    raizes(p, larg)
    for i, (z, lado) in enumerate(camadas):
        p.caixa((0, 0, z), (lado, lado, 0.7), "folhas")
        p.caixa((0, 0, z - 0.45), (lado - 0.8, lado - 0.8, 0.25), "folhas_sombra")
    p.caixa((0, 0, topo), (0.6, 0.6, 0.9), "folhas")
    p.colisao((0, 0, topo / 2 - 1.0), (larg, larg, topo - 2.0))              # só o tronco: conífera não se escala
    return p, {"escalavel": False, "altura": topo}


def pl_pinheiro():
    return _conifera("pinheiro", 14.0, 0.8, [(6.2, 4.6), (7.8, 3.8), (9.3, 3.2), (10.7, 2.4), (12.0, 1.8), (13.1, 1.2)])


def pl_abeto():
    return _conifera("abeto", 13.0, 0.7, [(5.4, 4.2), (6.9, 3.6), (8.3, 3.0), (9.6, 2.4), (10.8, 1.8), (11.9, 1.2)])


def pl_arvore_seca():
    p = Planta("arvore_seca", 1 / 16)
    topo, larg = 7.6, 1.0
    tronco(p, topo, larg)
    raizes(p, larg)
    for z, ang, comp in ((3.6, 0.3, 1.6), (4.8, 2.4, 1.8), (5.9, 4.2, 1.4), (6.8, 1.2, 1.2)):
        dx, dy = math.cos(ang), math.sin(ang)
        p.caixa((dx * (larg / 2 + comp / 2), dy * (larg / 2 + comp / 2), z), (abs(dx) * comp + 0.3, abs(dy) * comp + 0.3, 0.3), "galho")
        p.caixa((dx * (larg / 2 + comp), dy * (larg / 2 + comp), z + 0.4), (0.3, 0.3, 0.8), "galho")
    p.colisao((0, 0, topo / 2), (larg, larg, topo))                           # o topo do tronco é um mirante de 1×1 m
    return p, {"escalavel": True, "altura": topo}


def pl_arvore_caida():
    p = Planta("arvore_caida", 1 / 16)
    p.caixa((0, 0, 0.5), (8.0, 1.0, 1.0), "tronco")
    p.caixa((-4.1, 0, 0.6), (0.4, 1.6, 1.4), "raiz")
    for x in (-2.0, 1.0, 2.8):
        p.caixa((x, 0.4, 1.05), (0.6, 0.5, 0.15), "folhas")                    # musgo
    p.caixa((3.6, 0.6, 1.2), (0.4, 0.4, 1.0), "galho")
    p.colisao((0, 0, 0.5), (8.0, 1.0, 1.0))                                    # ponte/obstáculo
    return p, {"escalavel": False, "altura": 1.0}


def pl_arvore_anciao():
    p = Planta("arvore_anciao", 1 / 16)
    rnd = random.Random(35)
    topo, larg, lado = 33.0, 4.5, 16.0
    tronco(p, topo - 2.0, larg, no_cada=0.8)
    for sx, sy in ((1, 0), (-1, 0), (0, 1), (0.7, -0.7), (-0.7, -0.7), (0.7, 0.7), (-0.7, 0.7)):
        p.caixa((sx * 3.0, sy * 3.0, 0.9), (2.0, 2.0, 1.8), "raiz")
    # galhos-plataforma em espiral (lados ±X e +Y: a frente −Y é a escada contínua até o topo)
    for i, z in enumerate((5.0, 9.5, 14.0, 18.5, 23.0, 27.5)):
        lado_p = [(1, 0), (0, 1), (-1, 0)][i % 3]
        cx, cy = lado_p[0] * (larg / 2 + 2.6), lado_p[1] * (larg / 2 + 2.6)
        tam = (5.2 if lado_p[0] else 6.0, 6.0 if lado_p[0] else 5.2, 0.6)
        p.caixa((cx, cy, z), tam, "plataforma")
        p.caixa((cx * 0.7, cy * 0.7, z - 0.6), (1.0, 1.0, 0.8), "galho")
        p.colisao((cx, cy, z), tam)
    copa_plana(p, topo, lado, 2.4, rnd, larg)
    p.caixa((2.5, 2.5, topo + 0.3), (1.6, 1.6, 0.6), "ninho")
    for k in range(3):
        p.caixa((2.2 + 0.35 * k, 2.5, topo + 0.65), (0.3, 0.3, 0.4), "ovo")
    p.caixa((-3.0, 2.0, topo + 0.45), (1.2, 0.8, 0.9), "bau")
    colisao_escalavel(p, topo, larg, lado)
    return p, {"escalavel": True, "altura": topo}


def pl_amoreira():
    p = Planta("amoreira", 0.5 / 16)
    rnd = random.Random(3)
    tronco(p, 1.0, 0.3, nos=False)
    raizes(p, 0.3, 0.15)
    for k in range(7):
        ang = k / 7 * math.tau
        r = rnd.uniform(0.5, 0.9)
        p.caixa((math.cos(ang) * r, math.sin(ang) * r, rnd.uniform(1.3, 2.2)), (0.9, 0.9, 0.8), "folhas")
    p.caixa((0, 0, 2.3), (1.4, 1.4, 1.0), "folhas")
    p.caixa((0, 0, 1.2), (1.6, 1.6, 0.4), "folhas_sombra")
    for k in range(12):
        ang = k / 12 * math.tau + rnd.uniform(-0.2, 0.2)
        r = rnd.uniform(0.95, 1.2)
        p.caixa((math.cos(ang) * r, math.sin(ang) * r, rnd.uniform(1.2, 2.5)), (0.22, 0.22, 0.22), "fruto", "Coletavel")
    return p, {"escalavel": False, "altura": 2.8}


def pl_arbusto_praia():
    p = Planta("arbusto_praia", 0.3 / 16)
    rnd = random.Random(9)
    p.caixa((0, 0, 0.15), (0.12, 0.12, 0.3), "caule")
    for k in range(9):
        ang = k / 9 * math.tau
        r = rnd.uniform(0.15, 0.4)
        p.caixa((math.cos(ang) * r, math.sin(ang) * r, rnd.uniform(0.3, 0.65)), (0.28, 0.28, 0.22), "folha")
    return p, {"escalavel": False, "altura": 0.8}


def pl_camomila():
    p = Planta("camomila", 0.15 / 16)
    rnd = random.Random(2)
    for k in range(5):
        ang = k / 5 * math.tau
        x, y = math.cos(ang) * 0.06, math.sin(ang) * 0.06
        h = rnd.uniform(0.25, 0.42)
        p.caixa((x, y, h / 2), (0.025, 0.025, h), "caule")
        p.caixa((x + 0.03, y, h * 0.5), (0.06, 0.03, 0.02), "folha")
        p.caixa((x, y, h + 0.01), (0.07, 0.07, 0.02), "flor")
    return p, {"escalavel": False, "altura": 0.45}


def _cogumelo(id_, alt_pe, larg_pe, larg_chapeu, alt_chapeu, mat_chapeu="chapeu", brilho=None, degrau=True):
    p = Planta(id_, 0.25 / 16, brilho)
    p.caixa((0, 0, alt_pe / 2), (larg_pe, larg_pe, alt_pe), "pe")
    p.caixa((0, 0, alt_pe + alt_chapeu / 2), (larg_chapeu, larg_chapeu, alt_chapeu), mat_chapeu)
    if degrau:
        p.caixa((0, 0, alt_pe + alt_chapeu + 0.035), (larg_chapeu * 0.6, larg_chapeu * 0.6, 0.07), mat_chapeu)
    for dx, dy in ((0.2, 0.1), (-0.15, -0.2), (0.05, -0.05)):
        p.caixa((dx * larg_chapeu, dy * larg_chapeu, alt_pe + alt_chapeu + (0.075 if degrau else 0.005)), (0.05, 0.05, 0.02), "pintas")
    return p, {"escalavel": False, "altura": alt_pe + alt_chapeu}


def pl_cogumelo_marrom():
    return _cogumelo("cogumelo_marrom", 0.16, 0.12, 0.42, 0.14)


def pl_cogumelo_vermelho():
    return _cogumelo("cogumelo_vermelho", 0.16, 0.13, 0.4, 0.24, degrau=False)


def pl_cogumelo_lume():
    # Só aparece à noite (`RegrasDaColeta`): exporta a versão ACESA, com emissão no chapéu e nas pintas.
    return _cogumelo("cogumelo_lume", 0.2, 0.1, 0.34, 0.12, "chapeu", {"chapeu": (0.7, "chapeu_noite"), "pintas": 0.8})


def pl_moita_trevo():
    p = Planta("moita_trevo", 0.1 / 16)
    rnd = random.Random(4)
    for k in range(14):
        ang = rnd.uniform(0, math.tau)
        r = rnd.uniform(0.02, 0.2)
        p.caixa((math.cos(ang) * r, math.sin(ang) * r, 0.03 + 0.004 * k), (0.06, 0.06, 0.03), "folha")
    p.caixa((0.02, 0, 0.08), (0.012, 0.012, 0.16), "caule", "Coletavel")
    for dx, dy in ((0.02, 0.02), (-0.02, 0.02), (0.02, -0.02), (-0.02, -0.02)):
        p.caixa((0.02 + dx, dy, 0.17), (0.035, 0.035, 0.012), "trevo4", "Coletavel")
    return p, {"escalavel": False, "altura": 0.2}


def pl_erva_cura():
    p = Planta("erva_cura", 0.15 / 16)
    for k in range(6):
        ang = k / 6 * math.tau
        p.caixa((math.cos(ang) * 0.08, math.sin(ang) * 0.08, 0.1), (0.07, 0.07, 0.2), "folha")
    p.caixa((0, 0, 0.17), (0.025, 0.025, 0.34), "caule")
    p.caixa((0, 0, 0.36), (0.07, 0.07, 0.05), "flor")
    return p, {"escalavel": False, "altura": 0.4}


def pl_samambaia():
    p = Planta("samambaia", 0.25 / 16)
    for k in range(7):
        ang = k / 7 * math.tau
        p.caixa((math.cos(ang) * 0.25, math.sin(ang) * 0.25, 0.3 + 0.012 * k), (0.12 + 0.3 * abs(math.cos(ang)), 0.12 + 0.3 * abs(math.sin(ang)), 0.06), "folha")
    p.caixa((0, 0, 0.15), (0.08, 0.08, 0.3), "caule")
    return p, {"escalavel": False, "altura": 0.45}


def pl_junco():
    p = Planta("junco", 0.25 / 16)
    rnd = random.Random(8)
    for k in range(7):
        x, y = rnd.uniform(-0.2, 0.2), rnd.uniform(-0.2, 0.2)
        h = rnd.uniform(0.9, 1.4)
        p.caixa((x, y, h / 2), (0.05, 0.05, h), "folha")
        if k % 2 == 0:
            p.caixa((x, y, h + 0.1), (0.07, 0.07, 0.22), "caule")
    return p, {"escalavel": False, "altura": 1.5}


def pl_lirio_dagua():
    p = Planta("lirio_dagua", 0.2 / 16)
    for k, (dx, dy) in enumerate(((0.2, 0.1), (-0.25, -0.05), (0.0, -0.25))):
        p.caixa((dx, dy, 0.01 + 0.006 * k), (0.3, 0.3, 0.02), "folha")
    p.caixa((0.02, 0.02, 0.06), (0.1, 0.1, 0.08), "flor")
    p.caixa((0.02, 0.02, 0.02), (0.04, 0.04, 0.04), "caule")
    return p, {"escalavel": False, "altura": 0.12}


def pl_colmeia():
    p = Planta("colmeia", 0.3 / 16)
    p.caixa((0, 0, 0.95), (0.8, 0.12, 0.12), "galho")
    p.caixa((0, 0, 0.82), (0.08, 0.08, 0.2), "galho")
    p.caixa((0, 0, 0.5), (0.4, 0.4, 0.45), "mel")
    p.caixa((0, 0, 0.27), (0.3, 0.3, 0.1), "mel")
    p.caixa((0, 0, 0.73), (0.3, 0.3, 0.06), "mel")
    return p, {"escalavel": False, "altura": 1.0}


def pl_ninho_ovos():
    p = Planta("ninho_ovos", 0.2 / 16)
    p.caixa((0, 0, 0.1), (0.8, 0.8, 0.2), "ninho")
    for sx, sy, tx, ty in ((0, 0.34, 0.8, 0.12), (0, -0.34, 0.8, 0.12), (0.34, 0, 0.12, 0.56), (-0.34, 0, 0.12, 0.56)):
        p.caixa((sx, sy, 0.25), (tx, ty, 0.1), "ninho")                   # borda em anel (antes: duas lajes coplanares)
    for dx, dy in ((0.12, 0.08), (-0.12, 0.05), (0.0, -0.13)):
        p.caixa((dx, dy, 0.3), (0.16, 0.16, 0.2), "ovo", "Coletavel")
    return p, {"escalavel": False, "altura": 0.45}


def pl_fogueira_cozinha():
    p = Planta("fogueira_cozinha", 0.25 / 16, {"brasa": 3.0})
    for k in range(8):
        ang = k / 8 * math.tau
        p.caixa((math.cos(ang) * 0.55, math.sin(ang) * 0.55, 0.1), (0.25, 0.25, 0.2), "pedra")
    p.caixa((0, 0, 0.08), (0.6, 0.6, 0.1), "brasa")
    p.caixa((0, 0, 0.2), (0.9, 0.15, 0.15), "lenha")
    p.caixa((0, 0, 0.3), (0.15, 0.9, 0.15), "lenha")
    p.caixa((0, 0, 0.62), (0.5, 0.5, 0.35), "panela")
    for sx in (-1, 1):
        p.caixa((sx * 0.7, 0, 0.5), (0.08, 0.08, 1.0), "lenha")
    p.caixa((0, 0, 1.0), (1.48, 0.08, 0.08), "lenha")
    p.colisao((0, 0, 0.15), (1.3, 1.3, 0.3))
    return p, {"escalavel": False, "altura": 1.05}


PLANTAS = {
    "carvalho_grande": pl_carvalho_grande, "palmeira_coco": pl_palmeira_coco, "laranjeira": pl_laranjeira, "salgueiro": pl_salgueiro,
    "pinheiro": pl_pinheiro, "abeto": pl_abeto, "arvore_seca": pl_arvore_seca, "arvore_caida": pl_arvore_caida,
    "arvore_anciao": pl_arvore_anciao, "amoreira": pl_amoreira, "arbusto_praia": pl_arbusto_praia, "camomila": pl_camomila,
    "cogumelo_marrom": pl_cogumelo_marrom, "cogumelo_vermelho": pl_cogumelo_vermelho, "cogumelo_lume": pl_cogumelo_lume,
    "moita_trevo": pl_moita_trevo, "erva_cura": pl_erva_cura, "samambaia": pl_samambaia, "junco": pl_junco,
    "lirio_dagua": pl_lirio_dagua, "colmeia": pl_colmeia, "ninho_ovos": pl_ninho_ovos, "fogueira_cozinha": pl_fogueira_cozinha,
}


def fotografar(objs, id_):
    os.makedirs(PASTA_PREVIA, exist_ok=True)
    cena = bpy.context.scene
    # Cycles na CPU (04/12/2026): o Workbench/EEVEE precisam da GPU e, com o driver NVIDIA descasado da biblioteca, o Blender
    # derruba o processo ao renderizar (o mesmo acontece com animais_dawn.py). A CPU é lenta mas não depende da placa.
    try:
        cena.render.engine = "CYCLES"
    except TypeError:
        pass
    cena.cycles.device = "CPU"
    cena.cycles.samples = 12
    cena.cycles.use_denoising = False
    try:
        cena.view_settings.view_transform = "Standard"     # o AgX padrão do Blender 5 desbota o que brilha em branco; o jogo não
    except TypeError:
        pass
    cena.render.resolution_x, cena.render.resolution_y = 480, 480
    mundo = bpy.data.worlds.new("ceu")
    mundo.use_nodes = True
    fundo = next(n for n in mundo.node_tree.nodes if n.type == "BACKGROUND")
    fundo.inputs["Color"].default_value = (0.75, 0.82, 0.9, 1.0)
    fundo.inputs["Strength"].default_value = 0.8
    cena.world = mundo
    sol = bpy.data.objects.new("sol", bpy.data.lights.new("sol", "SUN"))
    sol.data.energy = 3.5
    sol.rotation_euler = (0.8, 0.3, 0.6)
    bpy.context.collection.objects.link(sol)
    vis = [o for o in objs if o.type == "MESH" and o.name != "Colisao"]
    for o in objs:
        if o.name == "Colisao":
            o.hide_render = True
    pts = [o.matrix_world @ Vector(v) for o in vis for v in o.bound_box]
    tam = max(max(v[i] for v in pts) - min(v[i] for v in pts) for i in range(3))
    centro = sum(pts, Vector()) / len(pts)
    cam_d = bpy.data.cameras.new("cam")
    cam_d.type = "ORTHO"
    cam_d.ortho_scale = tam * 1.25
    cam = bpy.data.objects.new("cam", cam_d)
    bpy.context.collection.objects.link(cam)
    cena.camera = cam
    cam.location = centro + Vector((1.4, -2.0, 1.0)) * tam * 2
    cam.rotation_euler = (centro - cam.location).to_track_quat("-Z", "Y").to_euler()
    cena.render.filepath = os.path.join(PASTA_PREVIA, f"{id_}.png")
    bpy.ops.render.render(write_still=True)


def principal():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    so = next((a.split("=", 1)[1].split(",") for a in args if a.startswith("--so=")), None)
    previa = "--previa" in args
    os.makedirs(PASTA_BLEND, exist_ok=True)
    manifesto = json.load(open(MANIFESTO)) if os.path.exists(MANIFESTO) else {}
    for id_, fabrica in PLANTAS.items():
        if so and id_ not in so:
            continue
        limpar()
        p, ficha = fabrica()
        objs = p.montar()
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(PASTA_BLEND, f"{id_}.blend"))
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs:
            o.select_set(True)
        destino = os.path.join(PASTA_GLB, f"dawn_planta_{id_}.glb")
        bpy.ops.export_scene.gltf(filepath=destino, export_format="GLB", use_selection=True, export_yup=True, export_animations=False)
        n_col = sum(1 for c in p.caixas if c[0] == "Colisao")
        ficha.update({"glb": os.path.relpath(destino, RAIZ), "caixas": len(p.caixas), "colisao": n_col,
                      "coletavel": any(c[0] == "Coletavel" for c in p.caixas), "frutas": len(p.frutas)})
        manifesto[id_] = ficha
        print(f"OK {id_:18} {len(p.caixas):3} caixas  colisão {n_col}  -> {os.path.relpath(destino, RAIZ)}")
        if previa:
            fotografar(objs, id_)
    with open(MANIFESTO, "w") as f:
        json.dump(manifesto, f, indent=2, ensure_ascii=False)


if __name__ == "__main__":
    principal()
