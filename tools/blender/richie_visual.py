# -*- coding: utf-8 -*-
"""
RICHIE, o leão do Mohji (Orange Town), malha, juntas e clipes próprios (23/12/2026). Saída: mapas/modelos/pi_richie_ref.glb

    blender -b -P tools/blender/richie_visual.py

Conferido em https://daddyjim.com/one-piece/character/Richie (texto): leão grande, pelo castanho-dourado e juba ROSA (mangá). O resto é interpretação nossa.
Quadrúpede: não usa o rig humano. Nós: corpo > cabeca > mandibula; corpo > coxa/canela/pata (fe, fd, te, td); corpo > cauda1..3.
Os clipes têm os nomes que `golpes_de_chefe.gd` e o andar pedem (Patada = punch_right, Mordida = headbutt_1, Bote = kick_flying).
"""
import math
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import chefe_voxel as V  # noqa: E402
from chefe_voxel import CM, H, Chefe, Euler, bpy  # noqa: E402

PALETA = {
    "Pelo": "c98a3a", "Pelo luz": "e0a653", "Pelo sombra": "9c6526", "Barriga": "ecc98a", "Juba": "e6739f", "Juba luz": "f79cbc", "Juba sombra": "b94c78",
    "Focinho": "f2d9a8", "Nariz": "4a2a2c", "Olho": "fff6d8", "Íris": "d8352e", "Pupila": "18100f", "Boca": "7a1f2c", "Língua": "e2566a", "Dente": "fffbee", "Garra": "f3ead2",
}
JUBA = ["Juba", "Juba", "Juba luz", "Juba sombra"]
c = Chefe("richie", PALETA)
cx, bastao = c.caixa, c.bastao

corpo = c.grupo("corpo", (0, 0, 102))
cx(corpo, "Pelo", (0, -30, 103), (58, 58, 62), 3.0)                              # peito
cx(corpo, "Pelo", (0, 20, 105), (51, 58, 52), 2.6)
cx(corpo, "Pelo", (0, 48, 105), (54, 38, 54), 3.0)                               # garupa
cx(corpo, "Barriga", (0, 0, 77), (38, 96, 9), 1.6)
cx(corpo, "Pelo sombra", (0, 14, 131), (12, 92, 4), 1.2)                          # risca do dorso
for s in (-1, 1):
    for k in range(4):
        cx(corpo, "Pelo luz", (s * 26.0, 4 + k * 9, 106), (1.6, 4, 24 - k * 3), 0.4)  # costelas

cabeca = c.grupo("cabeca", (0, -56, 124), corpo)
cx(cabeca, "Pelo", (0, -58, 126), (36, 26, 36), 2.0)                             # pescoço
cx(cabeca, "Pelo", (0, -84, 146), (40, 36, 34), 2.4)
cx(cabeca, "Focinho", (0, -108, 141), (25, 20, 14), 2.0, topo=(0.9, 1))
cx(cabeca, "Nariz", (0, -118.4, 147), (12, 4, 6), 1.0, topo=(1.25, 1))
cx(cabeca, "Nariz", (0, -118.6, 141), (1.6, 1.4, 7), 0)
cx(cabeca, "Pelo luz", (0, -103, 150), (14, 16, 6), 1.2)
cx(cabeca, "Boca", (0, -104, 133.6), (21, 24, 2), 0)
for s in (-1, 1):
    cx(cabeca, "Olho", (s * 11.6, -102.4, 153), (9.5, 1.4, 6), 0)
    cx(cabeca, "Íris", (s * 10.6, -103.0, 153), (4.8, 1.2, 5.4), 0)
    cx(cabeca, "Pupila", (s * 10.4, -103.5, 153), (1.8, 1, 5), 0)
    cx(cabeca, "Pelo sombra", (s * 12, -103.4, 158), (13, 4, 4), 0.8, (0, s * -16, 0))
    cx(cabeca, "Pelo", (s * 17, -78, 168), (11, 6, 12), 1.4, (0, s * 18, 0))        # orelhas, à frente da juba
    cx(cabeca, "Juba luz", (s * 17, -81.4, 167.4), (6, 1.4, 7), 0.4, (0, s * 18, 0))
    cx(cabeca, "Dente", (s * 9, -114, 130.5), (3.4, 3.4, 8), 0, (180, 0, 0), topo=(0.2, 0.2))   # presas
    for k in range(3):
        cx(cabeca, "Nariz", (s * 12.8, -106 - k * 4, 141 - (k % 2) * 3), (0.8, 1.4, 1.4), 0)
    for k in range(2):
        cx(cabeca, "Dente", (s * (2.4 + k * 2.6), -115, 132.6), (2.2, 2, 3), 0)
u = c.rng.uniform
for anel, (y, r, comp, n) in enumerate(((-75, 24, 25, 16), (-63, 26, 28, 18), (-50, 25, 27, 18))):      # juba: três coroas de mechas
    for i in range(n):
        a = 2 * math.pi * (i + anel * 0.5) / n
        x, z = math.cos(a), math.sin(a)
        rr = r + u(-1.5, 1.5)
        ini = (x * rr * 0.8, y, 143 + z * rr * 0.75)
        fim = (x * (rr + comp * 0.62), y + 8 + u(-3, 3), 143 + z * (rr + comp * (0.42 if z > 0 else 0.95)))
        bastao(cabeca, c.rng.choice(JUBA), ini, fim, 10.5 + u(-1, 1.5), 1.2)
cx(cabeca, "Juba", (0, -60, 143), (46, 24, 44), 3.0)
for i in range(5):                                                             # topete caindo na testa
    cx(cabeca, JUBA[(i + 1) % 4], ((i - 2) * 7, -99, 166 - abs(i - 2) * 1.5), (7.6, 9, 11), 1.2, (22, (i - 2) * 9, 0))

mand = c.grupo("mandibula", (0, -90, 133), cabeca)
cx(mand, "Focinho", (0, -103.5, 128.5), (21, 25, 7), 1.4)
cx(mand, "Língua", (0, -104, 132.6), (11, 20, 1.8), 0.5)
cx(mand, "Juba", (0, -106, 121), (13, 11, 11), 1.6, topo=(1.3, 1.2))               # cavanhaque
for s in (-1, 1):
    cx(mand, "Dente", (s * 7.6, -113.4, 134), (2.8, 2.8, 6), 0, topo=(0.2, 0.2))

PERNAS = {}
for nome, s, y, frente in (("fe", 1, -40, True), ("fd", -1, -40, True), ("te", 1, 50, False), ("td", -1, 50, False)):
    x = s * (21 if frente else 19.5)
    coxa = c.grupo("coxa_" + nome, (x, y, 100), corpo)
    cx(coxa, "Pelo", (x, y, 92), (25 if frente else 26, 31 if frente else 42, 40), 2.8)
    cx(coxa, "Pelo", (x, y, 66), (21.5, 25, 34), 2.0, topo=(1.12, 1.25))
    canela = c.grupo("canela_" + nome, (x, y, 54), coxa)
    cx(canela, "Pelo", (x, y, 54), (20.5, 23, 16), 2.0)                             # joelho
    cx(canela, "Pelo", (x, y, 34), (19, 20.5, 38), 1.6, topo=(1.08, 1.1))
    cx(canela, "Pelo sombra", (x, y + 10, 34), (9, 2, 28), 0.6)
    pata = c.grupo("pata_" + nome, (x, y, 14), canela)
    cx(pata, "Pelo luz", (x, y - 5, 8), (25, 32, 16), 2.4, topo=(0.9, 0.84), desl=(0, 2))
    for k in range(4):
        cx(pata, "Pelo luz", (x - 9 + k * 6, y - 21, 6), (5.7, 9, 9.6), 1.0)
        cx(pata, "Garra", (x - 9 + k * 6, y - 27, 3.4), (2.0, 5, 3), 0, topo=(0.7, 0.5))
    PERNAS[nome] = y

pai, pontos = corpo, [(0, 63, 120), (0, 82, 110), (0, 97, 96), (0, 108, 86)]
for k in range(3):
    pai = c.grupo("cauda%d" % (k + 1), pontos[k], pai)
    bastao(pai, "Pelo", pontos[k], pontos[k + 1], 7.5 - k, 1.0)
    cx(pai, "Pelo", pontos[k], (7.6 - k,) * 3, 1.0)
cx(pai, "Juba", (0, 110, 84), (14, 16, 15), 2.6)
cx(pai, "Juba sombra", (0, 117, 79), (9, 10, 10), 1.8)

# ------------------------------------------------------------------ clipes: ângulos em graus por nó (x = para trás/para baixo do focinho, y = rolar, z = virar)
FPS = 24
sen, cos = math.sin, math.cos


def suave(pontos, t):
    """Curva por pontos (tempo, valor) com entrada e saída macias."""
    for (a, va), (b, vb) in zip(pontos, pontos[1:]):
        if t <= b:
            f = max(0.0, (t - a) / (b - a))
            return va + (vb - va) * f * f * (3 - 2 * f)
    return pontos[-1][1]


def pernas(p, fases, passo, dobra, f):
    for n, d in fases.items():
        a = 2 * math.pi * (f + d)
        p["coxa_" + n], p["canela_" + n] = passo * sen(a), dobra * max(0.0, -cos(a)) + 4


def idle(t, d):
    a = 2 * math.pi * t / d
    p = {"cabeca": (2.5 * sen(a), 0, 5 * sen(a / 1 + 1)), "mandibula": 3 + 2 * sen(a), "corpo": 0.6 * sen(a), "cauda1": (6 * sen(a), 0, 16 * sen(2 * a)), "cauda2": (0, 0, 18 * sen(2 * a - 0.8)), "cauda3": (-14, 0, 20 * sen(2 * a - 1.6))}
    for n in PERNAS:
        p["coxa_" + n], p["canela_" + n] = -3, 6
    return p


def walk(t, d):
    f = t / d
    p = {"cabeca": 4 * sen(4 * math.pi * f), "mandibula": 4, "corpo": (0, 2.5 * sen(2 * math.pi * f), 2.5 * sen(2 * math.pi * f)), "cauda1": (0, 0, 14 * sen(2 * math.pi * f)), "cauda2": (0, 0, 16 * sen(2 * math.pi * f - 0.8)), "cauda3": (-10, 0, 16 * sen(2 * math.pi * f - 1.6))}
    pernas(p, {"fe": 0, "td": 0.08, "fd": 0.5, "te": 0.58}, 25, 48, f)
    return p


def sprint(t, d):
    f = t / d
    p = {"corpo": 7 * sen(2 * math.pi * f), "cabeca": -8 * sen(2 * math.pi * f), "mandibula": 12, "cauda1": 24 + 10 * sen(2 * math.pi * f), "cauda2": 10, "cauda3": 10}
    pernas(p, {"fe": 0, "fd": 0.12, "te": 0.5, "td": 0.62}, 36, 74, f)
    return p


def patada(lado):
    def g(t, d):
        o, s = ("fd", 1) if lado == "d" else ("fe", -1)
        k = suave([(0, 0.25), (0.08, 1), (0.2, 1), (d, 0)], t)                    # senta nas traseiras
        gira = suave([(0, 0), (0.07, 1), (0.2, -1), (0.34, -0.4), (d, 0)], t)
        p = idle(0, 1)
        p.update({"corpo": (-20 * k, 0, 16 * gira * s), "cabeca": (14 * k, 0, 10 * gira * s), "mandibula": 26 * k, "cauda1": 20 * k})
        p["coxa_" + o] = (suave([(0, -40), (0.08, -112), (0.2, -62), (d, -3)], t), 0, 26 * gira * s)
        p["canela_" + o] = suave([(0, 40), (0.08, 62), (0.2, 8), (d, 6)], t)
        p["pata_" + o] = suave([(0, 0), (0.08, -40), (0.2, 34), (d, 0)], t)
        for n in ("te", "td"):
            p["coxa_" + n], p["canela_" + n] = -3 + 6 * k, 6 + 14 * k
        return p
    return g


def mordida(t, d):
    a = suave([(0, 0.3), (0.12, 1), (0.2, 0), (0.34, 0.5), (0.44, 0), (d, 0)], t)      # boca: abre, fecha, puxa
    k = suave([(0, 0), (0.12, 0.4), (0.2, 1), (0.36, 0.9), (d, 0)], t)
    p = idle(0, 1)
    p.update({"corpo": 9 * k, "cabeca": (-22 * a + 16 * k, 0, 14 * sen(t * 30) * k * (1 if t > 0.24 else 0)), "mandibula": 46 * a, "cauda1": 26 * k, "_frente": 34 * k})
    for n in PERNAS:
        p["coxa_" + n], p["canela_" + n] = (16 * k if n[0] == "f" else 20 * k), 6 + 12 * k
    return p


def bote(t, d):
    k = suave([(0, 0.3), (0.1, 1), (0.36, 1), (0.5, 0), (d, 0)], t)                    # esticado no ar
    q = suave([(0, 0), (0.42, 0), (0.52, 1), (d, 0)], t)                                # amortece
    p = idle(0, 1)
    p.update({"corpo": suave([(0, -14), (0.12, -16), (0.36, 10), (0.5, 4), (d, 0)], t), "cabeca": -10 * k, "mandibula": 40 * k, "cauda1": 34 * k, "cauda2": 10 * k, "_salto": 62 * k})
    for n in PERNAS:
        f = n[0] == "f"
        p["coxa_" + n] = -3 + (-74 if f else 58) * k + (-12 if f else -14) * q
        p["canela_" + n] = 6 + (18 if f else 16) * k + 34 * q
        p["pata_" + n] = (-24 if f else 40) * k if k > 0.02 else None
    return p


def agacha(fundo):
    def g(t, d):
        k = suave([(0, 0), (d * 0.6, 1), (d, 1)], t)
        p = idle(0, 1)
        p.update({"corpo": -5 * k, "cabeca": 16 * k, "mandibula": 20 * k, "cauda1": (30 * k, 0, 20 * sen(20 * t))})
        for n in PERNAS:
            p["coxa_" + n], p["canela_" + n] = -3 - fundo * k, 6 + fundo * 2 * k
        return p
    return g


def morte(t, d):
    k = suave([(0, 0), (0.65, 1), (d, 1)], t)
    p = idle(0, 1)
    p.update({"corpo": (0, 88 * k, 0), "cabeca": (12 * k, 0, 0), "mandibula": 24 * k, "cauda1": -20 * k, "_chao": -70 * k})
    for i, n in enumerate(PERNAS):
        p["coxa_" + n], p["canela_" + n], p["pata_" + n] = -3 + (-16 + i * 9) * k, 6 + 22 * k, 0
    return p


CLIPES = [("idle_loop", idle, 3.0), ("walk_loop", walk, 0.9), ("sprint_loop", sprint, 0.62), ("punch_right", patada("d"), 0.55), ("punch_left", patada("e"), 0.55),
          ("kick_right", patada("d"), 0.55), ("kick_left", patada("e"), 0.55), ("headbutt_1", mordida, 0.65), ("kick_flying", bote, 0.75),
          ("backstep", agacha(22), 0.35), ("guard", agacha(16), 0.5), ("death", morte, 1.0)]


def tri(v):
    return v if isinstance(v, tuple) else (v, 0, 0)


def quat(v):
    q = Euler([math.radians(a) for a in v], "XYZ").to_quaternion()
    return (q.x, q.z, -q.y, q.w)                                                 # eixos do Blender → glTF


def quadro(p):
    """Completa a pose: pata paralela ao chão quando ninguém a manda, e o corpo na altura em que a sola mais baixa toca o chão."""
    inc = math.radians(tri(p["corpo"])[0])
    baixo = 1e9
    for n, y in PERNAS.items():
        a = inc + math.radians(tri(p["coxa_" + n])[0])
        b = a + math.radians(p["canela_" + n])
        if p.get("pata_" + n) is None:
            p["pata_" + n] = -math.degrees(b)
        z = y * sen(inc) - 2 * cos(inc) - 46 * cos(a) - 40 * cos(b)
        baixo = min(baixo, z - 14)
    sobe = p["_chao"] if "_chao" in p else -102 - baixo + p.get("_salto", 0)
    return (0.0, (102 + sobe) * CM, p.get("_frente", 0) * CM)                      # frente no arquivo exportado = +Z


for g in c.grupos:
    if g["bm"].verts:
        o = bpy.data.objects.new(g["nome"] + "_malha", c._malha(g))
        bpy.context.scene.collection.objects.link(o)
        o.parent = g["obj"]
bpy.context.view_layer.update()
destino = os.path.join(V.RAIZ, "mapas", "modelos", "pi_richie_ref.glb")
cru = os.path.join(bpy.app.tempdir, "richie.glb")
bpy.ops.export_scene.gltf(filepath=cru, export_format="GLB", export_animations=False)
doc, buf = H.ler(cru)
buf = bytearray(buf)
no = {n["name"]: i for i, n in enumerate(doc["nodes"])}
# o elenco olha para −Z: o giro fica num nó por dentro da raiz (quem gira a raiz não o desfaz)
doc["nodes"].append({"name": "raiz", "children": [no["richie"]]})
doc["nodes"][no["richie"]]["rotation"] = [0, 1, 0, 0]
doc["nodes"][no["richie"]]["scale"] = [1.098] * 3                                   # 2,00 m, a altura da ficha
doc["scenes"][0]["nodes"] = [len(doc["nodes"]) - 1]


def acessor(vals, tipo):
    buf.extend(b"\0" * (-len(buf) % 4))
    plano = [x for v in vals for x in (v if isinstance(v, tuple) else (v,))]
    doc["bufferViews"].append({"buffer": 0, "byteOffset": len(buf), "byteLength": len(plano) * 4})
    buf.extend(struct.pack("<%df" % len(plano), *plano))
    a = {"bufferView": len(doc["bufferViews"]) - 1, "componentType": 5126, "count": len(vals), "type": tipo}
    if tipo == "SCALAR":
        a["min"], a["max"] = [min(vals)], [max(vals)]
    doc["accessors"].append(a)
    return len(doc["accessors"]) - 1


doc["animations"] = []
NOS = ["corpo", "cabeca", "mandibula", "cauda1", "cauda2", "cauda3"] + [j + n for n in PERNAS for j in ("coxa_", "canela_", "pata_")]
for nome, f, dura in CLIPES:
    n = max(2, round(dura * FPS))
    tempos = [dura * k / n for k in range(n + 1)]
    poses = [f(t, dura) for t in tempos]
    lugar = [quadro(p) for p in poses]
    ent, amostras, canais = acessor(tempos, "SCALAR"), [], []
    for alvo, caminho, vals, tipo in [("corpo", "translation", lugar, "VEC3")] + [(x, "rotation", [quat(tri(p.get(x, 0))) for p in poses], "VEC4") for x in NOS]:
        amostras.append({"input": ent, "output": acessor(vals, tipo), "interpolation": "LINEAR"})
        canais.append({"sampler": len(amostras) - 1, "target": {"node": no[alvo], "path": caminho}})
    doc["animations"].append({"name": nome, "samplers": amostras, "channels": canais})
H.escrever(destino, doc, buf)
print("CHEFE pi_richie_ref.glb: %d triângulos, %d superfícies, %d clipes, %.2f MB" % (sum(doc["accessors"][p["indices"]]["count"] // 3 for m in doc["meshes"] for p in m["primitives"]),
      sum(len(m["primitives"]) for m in doc["meshes"]), len(doc["animations"]), os.path.getsize(destino) / 1e6))
