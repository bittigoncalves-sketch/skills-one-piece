"""FERAS DO LOTE 3 (24/12/2026): komainu (Vila Shimotsuki), besouro-hércules (Acampamento Pirata) e Leão Gordo (Acampamento Bandido).

    blender -b --python tools/blender/feras_lote3.py -- [--so=komainu] [--previa]

Mesmo molde e mesmas saídas de `feras_raras.py`. Na obra: Komachiyo é um komainu de Wano; o hércules aparece como inseto comum em Jaya; o Leão Gordo é do
filme Strong World. INTERPRETAÇÃO nossa: cores, tamanho, enfeites e golpes. Fontes: docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md §3.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import animais_dawn as D  # noqa: E402
import feras_raras as F  # noqa: E402

P = D._pernas


# ------------------------------------------------------------------------------------------------ komainu
def _cacho(b, osso, x, y, z, lado, mat, miolo, frente=-1):
    """Cacho de estátua: cubo com um degrau e um miolo saltados para a frente."""
    b.caixa(osso, (x, y, z), (lado, lado, lado), mat)
    b.caixa(osso, (x + lado * 0.08, y + frente * lado * 0.52, z - lado * 0.06), (lado * 0.62, lado * 0.2, lado * 0.62), miolo)
    b.caixa(osso, (x - lado * 0.04, y + frente * lado * 0.64, z + lado * 0.04), (lado * 0.26, lado * 0.16, lado * 0.26), mat)


def esp_komainu():
    b = D.Bicho("komainu", 0.09)
    b.mat("pelo", "#efe3cb", "pelo"); b.mat("sombra", "#cdb894", "pelo"); b.mat("juba", "#2f7f78", "pelo"); b.mat("miolo", "#58b3a4", "pelo")
    b.mat("garra", "#4a3b30"); b.mat("dente", "#fbf6e6"); b.mat("nariz", "#2a1c1e"); b.mat("olho", "#ffc933"); b.mat("boca", "#8b2230"); b.mat("lingua", "#d9626c")
    b.mat("corda", "#c23a2c", "pelo"); b.mat("ouro", "#e0ac34"); b.mat("papel", "#fbfaf4")
    b.osso("corpo", "root", (0, 0.95, 2.3))
    b.caixa("corpo", (0, 1.1, 2.3), (1.9, 2.3, 1.55), "pelo")            # garupa estreita, peito largo: silhueta de cão de guarda
    b.caixa("corpo", (0, -0.75, 2.55), (2.6, 2.1, 2.1), "pelo")
    b.caixa("corpo", (0, -1.86, 2.35), (1.8, 0.2, 1.6), "sombra")
    b.caixa("corpo", (0, 0.3, 1.5), (1.6, 3.4, 0.14), "sombra")
    for k, y in enumerate((-0.6, 0.2, 1.0, 1.75)):                       # crista de cachos no dorso
        _cacho(b, "corpo", 0, y, 3.62 - 0.17 * k, 0.72 - 0.06 * k, "juba", "miolo", 1)
    F.patas(b, {"pata_fe": (0.92, -1.2), "pata_fd": (-0.92, -1.2), "pata_te": (0.74, 1.75), "pata_td": (-0.74, 1.75)}, 1.7, 0.84, "pelo", "sombra")
    for nome, x, y in (("pata_fe", 0.92, -1.2), ("pata_fd", -0.92, -1.2), ("pata_te", 0.74, 1.75), ("pata_td", -0.74, 1.75)):
        sx = 1 if x > 0 else -1
        _cacho(b, nome, x + sx * 0.42, y + 0.36, 1.42, 0.5, "juba", "miolo", 1)                # tufos atrás dos cotovelos
        _cacho(b, nome, x + sx * 0.36, y + 0.42, 0.98, 0.36, "juba", "miolo", 1)
    # corda sagrada com guizo e tiras de papel
    b.caixa("corpo", (0, -1.55, 3.35), (2.2, 0.42, 0.42), "corda")
    for sx in (1, -1):
        b.caixa("corpo", (sx * 1.2, -1.55, 2.75), (0.42, 0.42, 1.3), "corda")
        b.caixa("corpo", (sx * 0.75, -1.95, 2.02), (0.95, 0.4, 0.4), "corda")
        b.caixa("corpo", (sx * 0.86, -2.17, 1.66), (0.26, 0.06, 0.4), "papel")
        b.caixa("corpo", (sx * 0.74, -2.18, 1.36), (0.26, 0.06, 0.34), "papel")
    b.osso("guizo", "corpo", (0, -2.05, 1.98))
    b.caixa("guizo", (0, -2.2, 1.72), (0.58, 0.5, 0.52), "ouro")
    b.caixa("guizo", (0, -2.2, 1.6), (0.64, 0.56, 0.1), "corda")
    b.caixa("guizo", (0, -2.46, 1.52), (0.12, 0.06, 0.2), "nariz")
    # cabeça quadrada
    b.osso("cabeca", "corpo", (0, -1.7, 3.35))
    y, z = -2.45, 3.6
    b.caixa("cabeca", (0, y, z), (1.75, 1.25, 1.4), "pelo")
    b.caixa("cabeca", (0, y - 0.85, z - 0.14), (1.35, 0.62, 0.62), "pelo")                    # focinho largo e curto
    b.caixa("cabeca", (0, y - 1.18, z + 0.1), (0.66, 0.14, 0.3), "nariz")
    b.caixa("cabeca", (0, y - 0.8, z - 0.47), (1.15, 0.6, 0.05), "boca")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.44, y - 1.17, z - 0.22), (0.42, 0.1, 0.34), "sombra")       # bochechas do focinho
        b.caixa("cabeca", (sx * 0.5, y - 0.65, z + 0.3), (0.44, 0.08, 0.34), "nariz")
        b.caixa("cabeca", (sx * 0.5, y - 0.7, z + 0.29), (0.32, 0.06, 0.24), "olho")
        b.caixa("cabeca", (sx * 0.45, y - 0.74, z + 0.28), (0.1, 0.04, 0.16), "nariz")
        _cacho(b, "cabeca", sx * 0.52, y - 0.56, z + 0.62, 0.42, "juba", "miolo")             # sobrancelhas em cacho
        b.caixa("cabeca", (sx * 0.24, y - 0.68, z + 0.5), (0.24, 0.16, 0.16), "juba")
        b.caixa("cabeca", (sx * 0.5, y - 1.0, z - 0.62), (0.18, 0.18, 0.42), "dente")
        b.caixa("cabeca", (sx * 0.2, y - 1.06, z - 0.5), (0.14, 0.1, 0.14), "dente")
        b.caixa("cabeca", (sx * 0.98, y + 0.1, z + 0.45), (0.3, 0.5, 0.7), "sombra")          # orelha caída
    b.osso("mandibula", "cabeca", (0, y - 0.4, z - 0.52))
    b.caixa("mandibula", (0, y - 0.76, z - 0.72), (1.2, 0.8, 0.26), "pelo")
    b.caixa("mandibula", (0, y - 0.78, z - 0.57), (0.7, 0.62, 0.06), "lingua")
    _cacho(b, "mandibula", 0, y - 0.86, z - 1.0, 0.42, "juba", "miolo")                       # barbicha
    for sx in (1, -1):
        b.caixa("mandibula", (sx * 0.34, y - 1.08, z - 0.46), (0.15, 0.14, 0.32), "dente")
    # juba em dois anéis de cachos; as laterais têm osso próprio e balançam
    for lado_nome, sx in (("juba_e", 1), ("juba_d", -1)):
        b.osso(lado_nome, "cabeca", (sx * 0.7, y + 0.65, z + 0.2))
    for raio, yy, tam, n in ((1.22, y + 0.35, 0.62, 10), (1.5, y + 0.85, 0.74, 11)):
        for k in range(n):
            a = -0.62 + (math.pi + 1.24) * k / (n - 1)
            x, zz = math.cos(a) * raio, z + 0.05 + math.sin(a) * raio * 0.92
            _cacho(b, "cabeca" if abs(x) < 0.45 else ("juba_e" if x > 0 else "juba_d"), x, yy, zz, tam, "juba", "miolo")
    b.caixa("cabeca", (0, y + 0.8, z), (2.1, 1.1, 2.0), "juba")                               # enche o vão entre os anéis e o peito
    # cauda em labareda, erguida
    b.osso("cauda", "corpo", (0, 2.15, 2.85)); b.osso("cauda2", "cauda", (0, 2.6, 3.4)); b.osso("cauda3", "cauda2", (0, 2.75, 4.1))
    b.caixa("cauda", (0, 2.4, 3.1), (0.55, 0.6, 0.7), "juba")
    _cacho(b, "cauda2", 0, 2.75, 3.75, 0.95, "juba", "miolo", 1)
    for sx in (1, -1):
        _cacho(b, "cauda2", sx * 0.58, 2.7, 3.55, 0.55, "juba", "miolo", 1)
        _cacho(b, "cauda3", sx * 0.4, 2.8, 4.3, 0.5, "juba", "miolo", 1)
    b.caixa("cauda3", (0, 2.85, 4.5), (0.6, 0.55, 0.7), "juba")
    b.caixa("cauda3", (0, 2.8, 4.95), (0.32, 0.32, 0.4), "miolo")
    return b


def clipes_komainu(c):
    jb = lambda a: {"juba_e": (0, a), "juba_d": (0, a)}
    cd = lambda a: {"cauda": (0, a * 0.6, a * 0.5), "cauda2": (0, a * 0.5, a * 0.6), "cauda3": (0, 0, a * 0.8)}
    gz = lambda a: {"guizo": (a,)}
    c.clipe("idle", 56, {0: {**cd(-14), **gz(4)}, 14: {"cabeca": (3, 9), "mandibula": (8,), "root_z": 0.03, **cd(6), **gz(-4)}, 28: {**cd(14), **gz(4)},
                         42: {"cabeca": (3, -9), "mandibula": (8,), "root_z": 0.03, **cd(-6), **gz(-4)}, 56: {**cd(-14), **gz(4)}}, laco=True)
    c.clipe("walk", 28, {0: {**P(22, 1), "corpo": (0, 2, 1.5), **cd(12), **gz(10)}, 7: {"root_z": 0.07, "cabeca": (-3,), **gz(-8)}, 14: {**P(22, -1), "corpo": (0, -2, -1.5), **cd(-12), **gz(10)},
                         21: {"root_z": 0.07, "cabeca": (-3,), **gz(-8)}, 28: {**P(22, 1), "corpo": (0, 2, 1.5), **cd(12), **gz(10)}}, laco=True)
    abre = {"pata_fe": (36,), "pata_fd": (28,), "pata_te": (-34,), "pata_td": (-26,), "corpo": (-5,), "cabeca": (6,), "mandibula": (14,), "cauda": (20,), **gz(-30)}
    junta = {"pata_fe": (-36,), "pata_fd": (-28,), "pata_te": (36,), "pata_td": (30,), "corpo": (6,), "cabeca": (-4,), "mandibula": (6,), "cauda": (-6,), **gz(20)}
    c.clipe("run", 16, {0: abre, 4: {"root_z": 0.28}, 8: junta, 12: {"root_z": 0.2}, 16: abre}, laco=True)
    c.clipe("attack", 26, {0: {}, 9: {"cabeca": (-26, 8), "mandibula": (42,), "root_y": 0.4, "corpo": (-4,), "pata_fe": (12,), "pata_fd": (12,), **jb(10)},
                           14: {"cabeca": (22,), "mandibula": (0,), "root_y": -0.8, "corpo": (6,), "pata_fe": (-26,), "pata_fd": (-18,), "pata_te": (18,), "pata_td": (18,), **jb(-8), **gz(-30)},
                           19: {"cabeca": (12, -16), "mandibula": (4,), "root_y": -0.5}, 26: {}}, impacto=14)
    # BOTE: agacha como cão que vai brincar, salta alto e cai com as duas patas
    baixo = {"corpo": (12,), "pata_fe": (-46,), "pata_fd": (-46,), "pata_te": (-10,), "pata_td": (-10,), "root_z": -0.35, "root_y": 0.5, "cabeca": (-16,), "cauda": (16,)}
    c.clipe("bote", 40, {0: {}, 9: baixo, 17: {**baixo, "cabeca": (-20, 6), **cd(12)},
                         22: {"root_z": 2.4, "corpo": (-26,), "pata_fe": (-50, 0, 14), "pata_fd": (-50, 0, -14), "pata_te": (40,), "pata_td": (40,), "mandibula": (36,), **gz(-40)},
                         26: {"root_z": 0.0, "corpo": (10,), "pata_fe": (-22,), "pata_fd": (-22,), "pata_te": (14,), "pata_td": (14,), "cabeca": (14,), **jb(14)},
                         31: {"root_z": -0.2, "corpo": (6,), "pata_fe": (-14,), "pata_fd": (-14,)}, 40: {}}, impacto=26)
    # JUBA: enrola o corpo e se sacode; os cachos chicoteiam em volta
    s = lambda g: {"corpo": (0, g, g * 0.5), "cabeca": (6, g * 1.4, g), **jb(-g * 1.8), **cd(g * 1.6), **gz(g)}
    c.clipe("juba", 46, {0: {}, 10: {"root_z": -0.3, "cabeca": (24,), "pata_fe": (-16,), "pata_fd": (-16,), "pata_te": (16,), "pata_td": (16,), **jb(6)}, 18: {"root_z": -0.35, **s(-16)},
                         22: s(24), 26: s(-24), 30: s(20), 34: s(-14), 46: {}}, impacto=22)
    c.clipe("damage", 12, {0: {}, 3: {"corpo": (-6, 5), "cabeca": (-16, 14), "mandibula": (24,), "root_y": 0.25, **jb(-14)}, 12: {}})
    cai = {"root": (0, 0, 88), "root_z": 1.25, "cabeca": (18,), "mandibula": (20,), "pata_fe": (-28,), "pata_te": (26,), "pata_fd": (-10,), "pata_td": (12,)}
    c.clipe("death", 44, {0: {}, 10: {"corpo": (-12,), "cabeca": (-28,), "mandibula": (36,), "pata_te": (12,), "pata_td": (12,)},
                          22: {"root": (0, 0, 30), "root_z": 0.3, "cabeca": (10,)}, 34: cai, 44: cai})


# ------------------------------------------------------------------------------------------------ besouro-hércules
def esp_besouro_hercules():
    b = D.Bicho("besouro_hercules", 0.08)
    b.mat("elitro", "#a9a03c", "pelo", "#8b832c"); b.mat("pinta", "#1c1a17"); b.mat("negro", "#23201f", "pelo", "#34302d"); b.mat("brilho", "#4a4643"); b.mat("junta", "#5a3a22")
    b.mat("cerda", "#c98a3c", "la"); b.mat("asa", "#d9c79a"); b.mat("nervura", "#a88c50"); b.mat("olho", "#d0402c"); b.mat("garra", "#120f0e")
    b.osso("corpo", "root", (0, 0.2, 2.0))
    b.caixa("corpo", (0, 1.0, 1.75), (2.9, 3.6, 0.8), "negro")                                  # abdome em anéis
    for k in range(4):
        b.caixa("corpo", (0, 0.1 + k * 0.75, 1.32), (2.5 - 0.18 * k, 0.5, 0.16), "junta")
    b.caixa("corpo", (0, 1.1, 2.3), (2.5, 3.2, 0.5), "negro")
    for lado, sx in (("e", 1), ("d", -1)):                                                      # élitros com ombro, curva e pintas
        o = f"elitro_{lado}"
        b.osso(o, "corpo", (sx * 0.5, -0.55, 2.7))
        b.caixa(o, (sx * 0.8, 1.05, 2.62), (1.6, 3.5, 0.7), "elitro")
        b.caixa(o, (sx * 0.72, 1.0, 3.08), (1.36, 3.0, 0.36), "elitro")
        b.caixa(o, (sx * 0.56, 0.9, 3.34), (0.96, 2.3, 0.2), "elitro")
        b.caixa(o, (sx * 0.62, 2.95, 2.45), (1.15, 0.4, 0.5), "elitro")
        b.caixa(o, (sx * 1.62, 1.0, 2.34), (0.12, 3.3, 0.24), "pinta")
        for x, yy, zz, t in ((1.0, 0.0, 3.27, 0.42), (0.55, 1.0, 3.45, 0.5), (1.1, 1.5, 3.27, 0.36), (0.6, 2.1, 3.27, 0.34), (0.95, 2.4, 2.98, 0.4)):
            b.caixa(o, (sx * x, yy, zz), (t, t * 1.2, 0.06), "pinta")
        for yy, zz, t in ((0.2, 2.7, 0.36), (1.3, 2.62, 0.46), (2.2, 2.72, 0.3)):
            b.caixa(o, (sx * 1.61, yy, zz), (0.05, t * 1.2, t), "pinta")
        m = f"membrana_{lado}"                                                                   # asa dobrada por baixo
        b.osso(m, "corpo", (sx * 0.45, -0.4, 2.56))
        b.caixa(m, (sx * 0.7, 1.35, 2.56), (1.1, 3.4, 0.05), "asa")
        for k in range(3):
            b.caixa(m, (sx * (0.35 + 0.35 * k), 1.3, 2.6), (0.06, 3.2 - 0.3 * k, 0.05), "nervura")
    b.osso("torax", "corpo", (0, -0.6, 2.3))
    b.caixa("torax", (0, -1.25, 2.3), (2.7, 1.4, 1.5), "negro")
    b.caixa("torax", (0, -1.2, 3.1), (2.1, 1.2, 0.3), "negro")
    b.caixa("torax", (0, -1.0, 3.3), (1.2, 0.8, 0.16), "brilho")
    b.caixa("torax", (0, -0.52, 2.25), (2.4, 0.14, 1.3), "cerda")
    # chifre de cima: arco comprido, com cerdas por baixo e dois dentes
    for k, (yy, zz, e, comp) in enumerate(((-2.1, 3.42, 0.62, 0.8), (-2.75, 3.72, 0.54, 0.75), (-3.4, 3.86, 0.47, 0.75), (-4.05, 3.84, 0.4, 0.7), (-4.62, 3.68, 0.33, 0.6), (-5.05, 3.44, 0.26, 0.42))):
        b.caixa("torax", (0, yy, zz), (e, comp, e), "negro")
        if k < 4:
            b.caixa("torax", (0, yy, zz - e * 0.58), (e * 0.55, comp * 0.92, e * 0.3), "cerda")
    for sx in (1, -1):
        b.caixa("torax", (sx * 0.42, -2.75, 3.66), (0.34, 0.26, 0.24), "negro")
        b.caixa("torax", (sx * 0.2, -1.95, 3.6), (0.1, 0.9, 0.1), "brilho")
    b.caixa("torax", (0, -4.0, 3.52), (0.2, 0.26, 0.3), "negro")
    # cabeça com o chifre de baixo, que ergue
    b.osso("cabeca", "torax", (0, -1.9, 1.95))
    b.caixa("cabeca", (0, -2.3, 1.95), (1.35, 0.95, 0.95), "negro")
    b.caixa("cabeca", (0, -2.85, 1.7), (0.9, 0.4, 0.4), "junta")
    for yy, zz, e, comp in ((-2.95, 2.2, 0.46, 0.6), (-3.45, 2.3, 0.4, 0.6), (-3.95, 2.52, 0.34, 0.55), (-4.35, 2.82, 0.28, 0.42), (-4.55, 3.08, 0.2, 0.3)):
        b.caixa("cabeca", (0, yy, zz), (e, comp, e), "negro")
    b.caixa("cabeca", (0, -3.55, 2.6), (0.2, 0.24, 0.26), "negro")
    for lado, sx in (("e", 1), ("d", -1)):
        b.caixa("cabeca", (sx * 0.72, -2.4, 2.1), (0.2, 0.4, 0.36), "olho")
        b.caixa("cabeca", (sx * 0.8, -2.52, 2.18), (0.08, 0.1, 0.1), "asa")
        b.osso(f"antena_{lado}", "cabeca", (sx * 0.5, -2.75, 1.75))
        b.caixa(f"antena_{lado}", (sx * 0.8, -2.9, 1.72), (0.6, 0.1, 0.1), "junta")
        b.caixa(f"antena_{lado}", (sx * 1.16, -3.0, 1.72), (0.24, 0.34, 0.16), "cerda")
    # seis patas: a do meio tem a canela em osso próprio; as outras quatro o jogo corta
    for nome, sx, yy, fora in (("pata_fe", 1, -1.3, 2.0), ("pata_fd", -1, -1.3, 2.0), ("pata_me", 1, 0.45, 2.25), ("pata_md", -1, 0.45, 2.25), ("pata_te", 1, 2.1, 2.05), ("pata_td", -1, 2.1, 2.05)):
        b.osso(nome, "corpo", (sx * 1.15, yy, 1.75))
        baixo = nome
        b.caixa(nome, (sx * (1.15 + fora) / 2, yy, 1.62), (fora - 0.85, 0.46, 0.5), "negro")
        b.caixa(nome, (sx * fora, yy, 1.5), (0.5, 0.5, 0.56), "junta")
        if nome[5] == "m":
            baixo = "tibia_" + nome[5:]
            b.osso(baixo, nome, (sx * fora, yy, 1.4))
        b.caixa(baixo, (sx * (fora + 0.06), yy, 0.85), (0.38, 0.4, 1.0), "negro")
        for k in range(2):
            b.caixa(baixo, (sx * (fora + 0.3), yy, 1.05 - 0.42 * k), (0.2, 0.14, 0.14), "garra")
        b.caixa(baixo, (sx * (fora + 0.1), yy, 0.28), (0.26, 0.28, 0.34), "junta")
        for d in (-1, 1):
            b.caixa(baixo, (sx * (fora + 0.2), yy + d * 0.18, 0.07), (0.42, 0.14, 0.14), "garra")
    return b


def clipes_besouro_hercules(c):
    def trip(a, f):                                                                              # passo de inseto: três patas de cada vez
        g = {}
        for n, s in (("pata_fe", 1), ("pata_td", 0), ("pata_md", 1), ("pata_te", 1), ("pata_fd", -1), ("pata_me", -1)):
            s = {"pata_fe": 1, "pata_te": 1, "pata_md": 1}.get(n, -1) * f
            g[n] = (0, a * s * (1 if n.endswith("e") else -1), (-8 if n.endswith("e") else 8) * max(0, s))
        g["tibia_me"], g["tibia_md"] = (0, 0, -8 * f), (0, 0, -8 * f)
        return g
    an = lambda a: {"antena_e": (0, a, a * 0.6), "antena_d": (0, a, a * 0.6)}
    el = lambda a: {"elitro_e": (a * 0.6, -a), "elitro_d": (a * 0.6, a)}
    asa = lambda a, z=0.0: {"membrana_e": (z, -a), "membrana_d": (z, a)}
    c.clipe("idle", 60, {0: an(-12), 15: {"torax": (-3,), "cabeca": (-6,), **an(14), **el(2)}, 30: {"root_z": 0.03, **an(-6)}, 45: {"torax": (2,), "cabeca": (4,), **an(12), **el(2)}, 60: an(-12)}, laco=True)
    c.clipe("walk", 24, {0: {**trip(16, 1), "corpo": (0, 0, 1), **an(8)}, 6: {"root_z": 0.05}, 12: {**trip(16, -1), "corpo": (0, 0, -1), **an(-8)}, 18: {"root_z": 0.05}, 24: {**trip(16, 1), "corpo": (0, 0, 1), **an(8)}}, laco=True)
    corre = lambda f: {**trip(26, f), "corpo": (3, 0, 2 * f), "torax": (6,), "cabeca": (4,), **an(-20)}
    c.clipe("run", 12, {0: corre(1), 3: {"root_z": 0.1, "corpo": (3,), "torax": (6,)}, 6: corre(-1), 9: {"root_z": 0.1, "corpo": (3,), "torax": (6,)}, 12: corre(1)}, laco=True)
    # CHIFRE: baixa a lança e raspa o chão
    lanca = {"torax": (10,), "cabeca": (6,), "corpo": (4,), "root_y": 0.4}
    c.clipe("chifre", 28, {0: {}, 8: lanca, 13: {**lanca, "pata_fd": (0, 24), "pata_fe": (0, 20), **el(8)}, 18: {**lanca, "pata_fd": (0, -20), "pata_fe": (0, -24)},
                           23: {**lanca, "pata_fd": (0, 24), "pata_fe": (0, 20), **el(8)}, 28: {**lanca, "root_y": 0.6}}, impacto=28)
    # ARREMESSO: enfia o chifre de baixo e joga para o alto
    c.clipe("arremesso", 34, {0: {}, 11: {"torax": (16,), "cabeca": (18,), "corpo": (6,), "root_y": 0.5, "root_z": -0.3}, 15: {"torax": (12,), "cabeca": (14,), "corpo": (6,), "root_y": -0.5, "root_z": -0.3},
                              18: {"torax": (-20,), "cabeca": (-34,), "corpo": (-12,), "root_y": -0.7, "root_z": 0.15, **el(12)}, 24: {"torax": (-16,), "cabeca": (-26,), "corpo": (-9,), "root_y": -0.5}, 34: {}}, impacto=18)
    # CARAPAÇA: assenta, fecha tudo; depois abre os élitros e as asas estouram o vento
    fecha = {"root_z": -0.75, "torax": (8,), "cabeca": (16,), **{n: (0, 0, 24 if n.endswith("e") else -24) for n in ("pata_fe", "pata_fd", "pata_me", "pata_md", "pata_te", "pata_td")}}
    c.clipe("carapaca", 40, {0: {}, 9: fecha, 20: {**fecha, "root_z": -0.8}, 31: fecha, 40: {**fecha, **el(10)}}, impacto=40)
    bate = lambda z: {"root_z": 0.25, "corpo": (-6,), **el(62), **asa(58, z)}
    c.clipe("asas", 30, {0: {**fecha, **el(10)}, 3: bate(24), 6: bate(-6), 9: bate(24), 12: bate(-6), 15: bate(24), 18: bate(-4), 24: {**el(24), **asa(10)}, 30: {}})
    c.clipe("attack", 34, {0: {}, 11: {"torax": (16,), "cabeca": (18,), "root_y": 0.4}, 18: {"torax": (-20,), "cabeca": (-34,), "root_y": -0.6}, 34: {}}, impacto=18)
    c.clipe("damage", 12, {0: {}, 3: {"corpo": (-5, 4), "torax": (-8,), "cabeca": (-12,), "root_y": 0.2, **el(18), **an(30)}, 12: {}})
    c.clipe("atordoado", 40, {0: {"torax": (8, 6), "cabeca": (10, 8), **an(20)}, 20: {"torax": (9, -6), "cabeca": (10, -8), "corpo": (0, 0, 2), **an(-20)}, 40: {"torax": (8, 6), "cabeca": (10, 8), **an(20)}}, laco=True)
    enc = {n: (0, 0, 34 if n.endswith("e") else -34) for n in ("pata_fe", "pata_fd", "pata_me", "pata_md", "pata_te", "pata_td")}
    cai = {"root": (0, 0, 180), "root_z": 3.6, **enc, "cabeca": (-10,)}                          # de costas, patas recolhidas
    c.clipe("death", 50, {0: {}, 10: {"corpo": (-10,), "torax": (-10,), **el(30)}, 24: {"root": (0, 0, 90), "root_z": 2.4, **el(14)}, 36: cai, 42: {**cai, "root": (0, 0, 174)}, 50: cai})


# ------------------------------------------------------------------------------------------------ leão gordo
def esp_leao_gordo():
    b = D.Bicho("leao_gordo", 0.1)
    b.mat("pelo", "#e3ab4c", "pelo"); b.mat("barriga", "#f4dcab", "pelo"); b.mat("juba", "#8a3f1d", "pelo"); b.mat("juba2", "#b45a26", "pelo"); b.mat("garra", "#f3ead6")
    b.mat("nariz", "#3a1d1a"); b.mat("olho", "#fdf8e8"); b.mat("boca", "#7d1f26"); b.mat("lingua", "#d9626c"); b.mat("rosa", "#d98f7c")
    cz = 2.75                                                                                    # centro da bola: o corpo rola em volta dele
    b.osso("corpo", "root", (0, 0, cz))
    for t in ((4.5, 3.2, 3.2), (3.3, 4.5, 3.2), (3.3, 3.2, 4.4), (4.05, 4.05, 2.5), (4.05, 2.4, 3.95), (2.4, 4.05, 3.95)):    # bola em degraus
        b.caixa("corpo", (0, 0.1, cz), t, "pelo")
    b.caixa("corpo", (0, 0.0, cz - 1.75), (2.7, 2.7, 1.0), "barriga")
    b.caixa("corpo", (0, -1.95, cz - 0.7), (2.5, 0.7, 1.6), "barriga")
    b.caixa("corpo", (0, -2.02, cz - 1.0), (0.24, 0.62, 0.24), "rosa")                           # umbigo aparece quando ele se ergue
    # juba até o fim das costas
    for k, (yy, zz, w, h) in enumerate(((-1.35, 4.95, 2.6, 0.7), (-0.6, 5.12, 2.3, 0.62), (0.2, 5.1, 2.0, 0.56), (0.95, 4.92, 1.75, 0.6), (1.6, 4.5, 1.5, 0.8), (2.1, 3.85, 1.25, 0.9))):
        m = "juba" if k % 2 == 0 else "juba2"
        b.caixa("corpo", (0, yy, zz), (w, 0.9, h), m)
        for sx in (1, -1):
            b.caixa("corpo", (sx * (w * 0.5 + 0.12), yy, zz - 0.36 - 0.12 * (k % 2)), (0.36, 0.62, 0.8), "juba2" if k % 2 == 0 else "juba")
    # pernas curtas
    for nome, x, yy in (("pata_fe", 1.35, -1.25), ("pata_fd", -1.35, -1.25), ("pata_te", 1.35, 1.35), ("pata_td", -1.35, 1.35)):
        b.osso(nome, "corpo", (x, yy, 1.15))
        b.caixa(nome, (x, yy, 0.78), (1.1, 1.1, 0.95), "pelo")
        b.caixa(nome, (x, yy - 0.14, 0.24), (1.24, 1.4, 0.48), "barriga")
        for k in (-1, 0, 1):
            b.caixa(nome, (x + k * 0.38, yy - 0.9, 0.14), (0.2, 0.26, 0.24), "garra")
    # cabeça larga dentro da juba
    b.osso("cabeca", "corpo", (0, -1.7, 3.3))
    y, z = -2.6, 3.45
    b.caixa("cabeca", (0, y + 0.75, z), (3.5, 0.75, 3.0), "juba")
    b.caixa("cabeca", (0, y + 0.72, z), (2.7, 0.7, 3.7), "juba")
    b.caixa("cabeca", (0, y + 0.42, z), (2.9, 0.5, 2.5), "juba2")
    for sx in (1, -1):                                                                           # pontas da juba
        for k in range(4):
            b.caixa("cabeca", (sx * (1.86 + 0.1 * (k % 2)), y + 0.75, z + 1.0 - k * 0.72), (0.4, 0.5, 0.46), "juba2" if k % 2 else "juba")
        b.caixa("cabeca", (sx * 0.75, y + 0.72, z - 1.95), (0.6, 0.5, 0.5), "juba2")
    b.caixa("cabeca", (0, y + 0.72, z - 2.05), (0.6, 0.5, 0.6), "juba")
    b.caixa("cabeca", (0, y - 0.1, z), (2.2, 1.0, 1.75), "pelo")
    b.caixa("cabeca", (0, y - 0.72, z - 0.28), (1.35, 0.5, 0.7), "barriga")
    b.caixa("cabeca", (0, y - 1.0, z + 0.02), (0.56, 0.14, 0.28), "nariz")
    b.caixa("cabeca", (0, y - 0.62, z - 0.65), (1.1, 0.5, 0.05), "boca")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 1.0, y - 0.35, z - 0.42), (0.62, 0.7, 0.8), "pelo")               # bochechas caídas
        b.caixa("cabeca", (sx * 0.58, y - 0.61, z + 0.36), (0.46, 0.06, 0.4), "olho")
        b.caixa("cabeca", (sx * 0.48, y - 0.65, z + 0.32), (0.18, 0.05, 0.24), "nariz")
        b.caixa("cabeca", (sx * 0.6, y - 0.64, z + 0.64), (0.62, 0.16, 0.18), "juba")
        b.caixa("cabeca", (sx * 0.3, y - 0.65, z + 0.56), (0.2, 0.14, 0.16), "juba")
        b.caixa("cabeca", (sx * 0.95, y + 0.25, z + 1.1), (0.62, 0.36, 0.56), "pelo")
        b.caixa("cabeca", (sx * 0.95, y + 0.05, z + 1.08), (0.36, 0.08, 0.32), "rosa")
        b.caixa("cabeca", (sx * 0.42, y - 0.92, z - 0.74), (0.18, 0.16, 0.36), "garra")
        for k in range(2):
            b.caixa("cabeca", (sx * 0.98, y - 0.78, z - 0.2 - 0.2 * k), (0.7, 0.05, 0.05), "nariz")   # bigodes
    b.osso("mandibula", "cabeca", (0, y - 0.25, z - 0.66))
    b.caixa("mandibula", (0, y - 0.6, z - 0.88), (1.25, 0.7, 0.3), "barriga")
    b.caixa("mandibula", (0, y - 0.6, z - 0.71), (0.75, 0.55, 0.06), "lingua")
    b.caixa("mandibula", (0, y - 0.5, z - 1.12), (0.7, 0.4, 0.3), "juba")
    F.cauda(b, 2.35, 2.7, ((0.6, 0.25), (0.6, -0.1), (0.5, -0.3)), 0.32, "pelo", "pelo")
    b.caixa("cauda3", (0, 4.2, 3.0), (0.62, 0.66, 0.62), "juba")
    return b


def clipes_leao_gordo(c):
    cd = lambda a: {"cauda": (0, a), "cauda2": (0, a), "cauda3": (0, a)}
    c.clipe("idle", 64, {0: cd(-20), 16: {"cabeca": (4, 6), "corpo": (0, 0, 1.2), "mandibula": (10,), "root_z": 0.05, **cd(8)}, 32: {**cd(20)},
                         48: {"cabeca": (4, -6), "corpo": (0, 0, -1.2), "root_z": 0.05, **cd(-8)}, 64: cd(-20)}, laco=True)
    c.clipe("walk", 28, {0: {**P(26, 1), "corpo": (0, 3, 5), "cabeca": (0, -3, -4), **cd(16)}, 7: {"root_z": 0.1}, 14: {**P(26, -1), "corpo": (0, -3, -5), "cabeca": (0, 3, 4), **cd(-16)},
                         21: {"root_z": 0.1}, 28: {**P(26, 1), "corpo": (0, 3, 5), "cabeca": (0, -3, -4), **cd(16)}}, laco=True)
    tr = lambda f: {**P(40, f), "corpo": (3, 0, 5 * f), "cabeca": (-4, 0, -4 * f), "mandibula": (18,), **cd(14 * f)}
    c.clipe("run", 14, {0: tr(1), 4: {"root_z": 0.35, "mandibula": (18,)}, 7: tr(-1), 11: {"root_z": 0.35, "mandibula": (18,)}, 14: tr(1)}, laco=True)
    # recolhido: patas, cabeça e cauda encolhem para dentro da bola
    bola = {"root_z": -0.48, "cabeca@": (0, 0.75, -0.2), "cabeca": (22,), "cauda@": (0, -1.2, 0), **{n + "@": (0, 0, 0.62) for n in ("pata_fe", "pata_fd", "pata_te", "pata_td")}}
    c.clipe("rolar", 28, {0: {}, 8: {"corpo": (-14,), "cabeca": (-10,), "root_y": 0.6, "pata_fe": (-20,), "pata_fd": (-20,)}, 16: {**bola, "corpo": (-20,), "root_y": 0.6}, 22: {**bola, "corpo": (-34,), "root_y": 0.7},
                          28: {**bola, "corpo": (0,)}}, impacto=28)
    c.clipe("giro", 36, {k * 3: {**bola, "corpo": (90 * k,)} for k in range(13)})                 # três voltas para a frente
    # BARRIGADA: agacha, sobe de braços abertos e cai de barriga
    ab = {"pata_fe": (-40, 0, 50), "pata_fd": (-40, 0, -50), "pata_te": (40, 0, 50), "pata_td": (40, 0, -50)}
    chato = {"root_z": -0.55, "corpo": (6,), **{n + "@": (0, 0, 0.45) for n in ("pata_fe", "pata_fd", "pata_te", "pata_td")}, **ab, "cabeca": (-14,), "mandibula": (30,)}
    c.clipe("barrigada", 50, {0: {}, 10: {"root_z": -0.5, **{n + "@": (0, 0, 0.45) for n in ("pata_fe", "pata_fd", "pata_te", "pata_td")}, "cabeca": (14,)},
                              18: {"root_z": 3.2, "corpo": (-24,), **ab, "cabeca": (-16,), "mandibula": (34,), **cd(20)}, 23: {"root_z": 3.6, "corpo": (0,), **ab, "cabeca": (-20,), "mandibula": (34,)},
                              28: chato, 33: {**chato, "root_z": -0.35}, 38: chato, 50: {}}, impacto=28)
    r = {"corpo": (-14,), "pata_te": (14,), "pata_td": (14,), "pata_fe": (4,), "pata_fd": (4,), "mandibula": (46,)}
    c.clipe("rugido", 46, {0: {}, 12: {"corpo": (-20,), "cabeca": (-22,), "root_y": 0.4, "pata_te": (20,), "pata_td": (20,)}, 20: {**r, "corpo": (2,), "cabeca": (4, 6), "root_y": -0.4},
                           24: {**r, "corpo": (2,), "cabeca": (4, -6), "root_y": -0.4}, 28: {**r, "corpo": (2,), "cabeca": (4, 6), "root_y": -0.4}, 32: {**r, "corpo": (2,), "cabeca": (4, -4), "root_y": -0.3}, 46: {}}, impacto=20)
    c.clipe("attack", 26, {0: {}, 9: {"cabeca": (-20,), "mandibula": (40,), "root_y": 0.3}, 14: {"cabeca": (16,), "mandibula": (0,), "root_y": -0.6}, 26: {}}, impacto=14)
    c.clipe("damage", 14, {0: {}, 4: {"corpo": (-5, 4, 6), "cabeca": (-12, 12), "mandibula": (26,), "root_y": 0.2}, 9: {"corpo": (2, -2, -4)}, 14: {}})
    c.clipe("atordoado", 40, {0: {"cabeca": (10, 10, 8), "corpo": (0, 0, 4), "mandibula": (20,)}, 20: {"cabeca": (12, -10, -8), "corpo": (0, 0, -4), "mandibula": (20,)}, 40: {"cabeca": (10, 10, 8), "corpo": (0, 0, 4), "mandibula": (20,)}}, laco=True)
    cai = {"corpo": (0, 0, 176), "root_z": -0.35, "cabeca": (-16,), "mandibula": (26,), "pata_fe": (14, 0, 10), "pata_fd": (-10, 0, -8), "pata_te": (-12,), "pata_td": (10,)}
    c.clipe("death", 52, {0: {}, 10: {"corpo": (-14,), "cabeca": (-22,), "mandibula": (40,)}, 26: {"corpo": (0, 0, 90), "root_z": 0.1}, 38: cai, 44: {**cai, "corpo": (0, 0, 166)}, 52: cai})


F.FERAS = {"komainu": (esp_komainu, clipes_komainu, 5.0), "besouro_hercules": (esp_besouro_hercules, clipes_besouro_hercules, 4.4), "leao_gordo": (esp_leao_gordo, clipes_leao_gordo, 5.2)}
F.GOLPES = {"komainu": [("corrida", "run", 0), ("mordida", "attack", 9), ("agacha", "bote", 17), ("bote", "bote", 22), ("juba", "juba", 22), ("queda", "death", 44)],
            "besouro_hercules": [("corrida", "run", 0), ("chifre", "chifre", 13), ("arremesso", "arremesso", 18), ("fecha", "carapaca", 20), ("asas", "asas", 3), ("queda", "death", 50)],
            "leao_gordo": [("corrida", "run", 0), ("bola", "rolar", 28), ("giro", "giro", 5), ("salto", "barrigada", 23), ("rugido", "rugido", 20), ("queda", "death", 52)]}

if __name__ == "__main__":
    F.principal()
