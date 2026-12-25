"""FERAS DO LOTE 5, O FRIO (24/12/2026): White Walkie (hipopótamo lanudo de Drum, chefe da tundra) e Lapahn (coelho enorme e feroz de Drum, chefe do
deserto congelado). Os dois são da GRAND LINE na obra; no East Blue é ADAPTAÇÃO nossa.

    blender -b --python tools/blender/feras_lote5.py -- [--so=lapahn] [--previa]

Mesmo molde e mesmas saídas de `feras_raras.py`. Na obra (fontes: docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md §3): pelo branco e pernas que se estendem; coelhos
gigantes que provocam avalanche. INTERPRETAÇÃO nossa: tamanho, cores do focinho e das unhas, olhos, proporções e golpes.
White Walkie: a perna é `coxa_*` (presa ao corpo) → `haste_*` (coluna escondida no corpo, desce para ESTICAR) → `canela_*` (joelho próprio), por isso
`articulacoes.gd` não corta nada nele. Lapahn: `perna_*` e `braco_*` ganham joelho e cotovelo lá.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import animais_dawn as D  # noqa: E402
import feras_raras as F  # noqa: E402

LADOS = ("fe", "fd", "te", "td")


def esp_white_walkie():
    b = D.Bicho("white_walkie", 0.1)
    b.mat("pelo", "#dde3ea", "pelo", "#b9c5d2"); b.mat("franja", "#c6d1dd", "pelo", "#a3b2c3"); b.mat("pele", "#8d8a96", "pelo", "#74717e"); b.mat("focinho", "#a9a0a8")
    b.mat("ruga", "#6b6875"); b.mat("boca", "#b8505a"); b.mat("lingua", "#d9828a"); b.mat("dente", "#f3ead0"); b.mat("unha", "#4c4852"); b.mat("olho", "#16131a"); b.mat("brilho", "#ffffff")
    b.osso("corpo", "root", (0, 0.4, 2.9))
    for y, w, h, z in ((-1.9, 2.9, 2.3, 3.0), (-0.9, 3.4, 2.7, 3.05), (0.3, 3.6, 2.9, 3.1), (1.5, 3.4, 2.7, 3.0), (2.5, 2.7, 2.2, 2.9)):
        b.caixa("corpo", (0, y, z), (w, 1.3, h), "pelo")
        b.caixa("corpo", (0, y, z + h / 2 + 0.04), (w * 0.66, 1.1, 0.2), "franja")
    for k in range(9):                                                                           # franja de lã: mechas de comprimentos diferentes
        y, cai = -2.2 + 0.6 * k, (0.75, 0.5, 0.95, 0.6, 1.05, 0.7, 0.9, 0.5, 0.7)[k]
        for sx in (1, -1):
            b.caixa("corpo", (sx * (1.66 - 0.05 * abs(k - 4)), y, 2.0 - cai / 2 + 0.3), (0.3, 0.52, cai + 0.5), "franja" if k % 2 else "pelo")
    for k, x in enumerate((-1.0, -0.35, 0.35, 1.0)):                                              # topete da nuca
        b.caixa("corpo", (x, -2.2, 4.2 + 0.12 * (k % 2)), (0.5, 0.7, 0.5), "franja" if k % 2 else "pelo")
    for nome, x, y in (("fe", 0.94, -1.5), ("fd", -0.94, -1.5), ("te", 0.86, 1.8), ("td", -0.86, 1.8)):
        b.osso("coxa_" + nome, "corpo", (x, y, 2.0))
        b.caixa("coxa_" + nome, (x, y, 1.55), (1.3, 1.35, 1.1), "pelo"); b.caixa("coxa_" + nome, (x, y, 1.02), (1.38, 1.43, 0.3), "franja")
        b.osso("haste_" + nome, "coxa_" + nome, (x, y, 1.9))
        b.caixa("haste_" + nome, (x, y, 2.25), (0.78, 0.8, 2.7), "pele")
        for z in (1.35, 1.85, 2.35, 2.85, 3.35):                                                  # rugas: só aparecem quando a perna estica
            b.caixa("haste_" + nome, (x, y, z), (0.86, 0.88, 0.12), "ruga")
        b.osso("canela_" + nome, "haste_" + nome, (x, y - 0.3, 0.98))
        b.caixa("canela_" + nome, (x, y, 0.62), (0.96, 1.0, 0.86), "pele"); b.caixa("canela_" + nome, (x, y - 0.1, 0.17), (1.22, 1.34, 0.34), "pele")
        for i in (-1, 0, 1):
            b.caixa("canela_" + nome, (x + i * 0.38, y - 0.8, 0.15), (0.28, 0.2, 0.26), "unha")
    # cabeça de hipopótamo: testa estreita, focinho muito largo, olhos e orelhas no alto
    b.osso("pescoco", "corpo", (0, -2.3, 3.1)); b.caixa("pescoco", (0, -2.7, 3.05), (2.2, 0.9, 1.9), "pelo")
    b.osso("cabeca", "pescoco", (0, -3.0, 3.1))
    b.caixa("cabeca", (0, -3.45, 3.35), (1.75, 1.2, 1.4), "pelo"); b.caixa("cabeca", (0, -4.15, 3.15), (1.55, 0.7, 0.95), "focinho")
    b.caixa("cabeca", (0, -4.85, 3.08), (2.3, 1.1, 0.92), "focinho"); b.caixa("cabeca", (0, -4.5, 2.58), (1.9, 1.7, 0.1), "boca")
    b.caixa("cabeca", (0, -3.5, 4.12), (1.2, 0.9, 0.28), "franja"); b.caixa("cabeca", (0, -3.98, 3.98), (0.8, 0.3, 0.34), "franja")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.62, -5.0, 3.6), (0.52, 0.56, 0.22), "focinho"); b.caixa("cabeca", (sx * 0.62, -5.12, 3.72), (0.22, 0.24, 0.06), "olho")
        b.caixa("cabeca", (sx * 0.62, -4.08, 3.78), (0.46, 0.4, 0.42), "focinho"); b.caixa("cabeca", (sx * 0.66, -4.29, 3.82), (0.26, 0.06, 0.26), "olho"); b.caixa("cabeca", (sx * 0.72, -4.33, 3.88), (0.08, 0.04, 0.08), "brilho")
        b.caixa("cabeca", (sx * 0.66, -4.26, 4.02), (0.46, 0.1, 0.1), "pelo")
        b.caixa("cabeca", (sx * 0.98, -3.35, 4.02), (0.38, 0.26, 0.44), "pelo"); b.caixa("cabeca", (sx * 0.98, -3.5, 4.0), (0.2, 0.06, 0.26), "boca")
        b.caixa("cabeca", (sx * 0.8, -5.1, 2.5), (0.26, 0.26, 0.34), "dente")
    b.osso("mandibula", "cabeca", (0, -3.6, 2.5))
    b.caixa("mandibula", (0, -4.55, 2.26), (2.05, 1.6, 0.46), "focinho"); b.caixa("mandibula", (0, -4.45, 2.51), (1.6, 1.3, 0.08), "lingua"); b.caixa("mandibula", (0, -3.85, 2.2), (1.5, 0.6, 0.5), "franja")
    for sx in (1, -1):
        b.caixa("mandibula", (sx * 0.84, -5.2, 2.72), (0.26, 0.26, 0.56), "dente"); b.caixa("mandibula", (sx * 0.34, -5.24, 2.58), (0.2, 0.2, 0.3), "dente")
    b.osso("cauda", "corpo", (0, 3.1, 3.3)); b.caixa("cauda", (0, 3.35, 3.1), (0.34, 0.5, 0.5), "pelo"); b.caixa("cauda", (0, 3.55, 2.72), (0.46, 0.42, 0.5), "franja")
    return F.separar_planos(b)


def _estica(m, so=LADOS):
    """Haste desce `m` metros nas pernas pedidas (o corpo sobe junto com `root_z`, se for o caso)."""
    return {"haste_%s@" % n: (0, 0, -m) for n in so}


def clipes_white_walkie(c):
    def anda(a, f):
        return {"coxa_fe": (a * f,), "coxa_td": (a * f,), "coxa_fd": (-a * f,), "coxa_te": (-a * f,)}
    dobra = lambda a, *n: {"canela_" + k: (a,) for k in n}
    c.clipe("idle", 72, {0: {"cauda": (0, -16)}, 18: {"pescoco": (4, 7), "corpo": (0.6,), "root_z": 0.05, "cauda": (0, 16)}, 36: {"cabeca": (3,), "mandibula": (16,), "cauda": (0, -16)},
                         54: {"pescoco": (4, -7), "root_z": 0.05, "cauda": (0, 16)}, 72: {"cauda": (0, -16)}}, laco=True)
    c.clipe("walk", 36, {0: {**anda(17, 1), "corpo": (0, 1.5, 2), "pescoco": (3,)}, 9: {**dobra(38, "fe", "td"), "root_z": 0.08, "pescoco": (-1,)}, 18: {**anda(17, -1), "corpo": (0, -1.5, -2), "pescoco": (3,)},
                         27: {**dobra(38, "fd", "te"), "root_z": 0.08, "pescoco": (-1,)}, 36: {**anda(17, 1), "corpo": (0, 1.5, 2), "pescoco": (3,)}}, laco=True)
    # CORRIDA: em pernas esticadas, com passada longa
    S = 1.7
    alto = {**_estica(S), "root_z": S * 0.94, "pescoco": (12,)}
    c.clipe("run", 18, {0: {**alto, **anda(24, 1), "corpo": (2, 0, 2)}, 4: {**alto, **dobra(52, "fe", "td"), "root_z": S + 0.1}, 9: {**alto, **anda(24, -1), "corpo": (2, 0, -2)}, 13: {**alto, **dobra(52, "fd", "te"), "root_z": S + 0.1},
                        18: {**alto, **anda(24, 1), "corpo": (2, 0, 2)}}, laco=True)
    # DISPARADA (preparo): agacha, estica as quatro pernas de uma vez e baixa a cabeça
    c.clipe("ergue", 30, {0: {}, 8: {"root_z": -0.22, "pescoco": (8,), "mandibula": (8,)}, 18: {**_estica(S), "root_z": S + 0.12, "pescoco": (-10,), "mandibula": (34,)}, 24: {**_estica(S), "root_z": S, "pescoco": (10,), "mandibula": (20,)},
                          30: {**alto, "root_z": S, "root_y": 0.3}}, impacto=30)
    # PISADA ESTICADA: a perna da frente sobe dobrada, estica 3 m à frente e desaba
    ar = {"coxa_fe": (-88,), "haste_fe@": (0, 0, -0.6), "canela_fe": (54,), "corpo": (-7, -4, -3), "pescoco": (4, 8), "root_y": 0.3, "mandibula": (12,)}
    c.clipe("pisada", 44, {0: {}, 9: {"coxa_fe": (-46,), "canela_fe": (62,), "corpo": (-4, -3, -3), "root_y": 0.25}, 18: ar, 24: {**ar, "haste_fe@": (0, 0, -1.0), "coxa_fe": (-94,)},
                           29: {"coxa_fe": (-78,), "haste_fe@": (0, 0, -2.7), "canela_fe": (74,), "corpo": (4, 3, 2), "pescoco": (-16, -20), "cabeca": (0, -10), "mandibula": (22,), "root_y": -0.25},
                           35: {"coxa_fe": (-78,), "haste_fe@": (0, 0, -2.7), "canela_fe": (74,), "corpo": (3, 3, 2), "pescoco": (-16, -20), "cabeca": (0, -10), "mandibula": (22,), "root_y": -0.25}, 44: {}}, impacto=29)
    # MORDIDA: a boca abre inteira, recua e fecha
    c.clipe("mordida", 32, {0: {}, 10: {"pescoco": (-14,), "cabeca": (-24,), "mandibula": (62,), "root_y": 0.45, "corpo": (-2,)}, 14: {"pescoco": (-16,), "cabeca": (-26,), "mandibula": (66,), "root_y": 0.5, "corpo": (-2,)},
                            18: {"pescoco": (12,), "cabeca": (10,), "mandibula": (0,), "root_y": -0.8, "corpo": (3,), "coxa_fe": (-16,), "coxa_fd": (-16,)}, 23: {"pescoco": (10, 9), "cabeca": (8, 8), "root_y": -0.6}, 32: {}}, impacto=18)
    # GARRADA: a pata direita sobe para fora e varre a frente inteira
    c.clipe("garrada", 40, {0: {}, 11: {"coxa_fd": (-64, 52), "haste_fd@": (0, 0, -0.9), "canela_fd": (34,), "corpo": (-3, 12, 4), "pescoco": (-6, 12), "mandibula": (24,), "root_y": 0.3}, 14: {"coxa_fd": (-70, 58), "haste_fd@": (0, 0, -1.2), "canela_fd": (28,), "corpo": (-3, 14, 4), "pescoco": (-6, 14), "mandibula": (30,), "root_y": 0.35},
                            18: {"coxa_fd": (-70, -10), "haste_fd@": (0, 0, -2.1), "canela_fd": (22,), "corpo": (3, -8, -3), "pescoco": (6, -8), "mandibula": (40,), "root_y": -0.4}, 23: {"coxa_fd": (-64, -50), "haste_fd@": (0, 0, -1.8), "canela_fd": (26,), "corpo": (3, -14, -4), "pescoco": (6, -16), "root_y": -0.3}, 40: {}}, impacto=18)
    # TREMOR: estica as quatro pernas, sobe e desaba com o corpo inteiro
    chapa = {"root_z": -0.35, "corpo": (3,), "pescoco": (10,), "mandibula": (34,), "coxa_fe": (-26,), "coxa_fd": (-26,), "coxa_te": (24,), "coxa_td": (24,)}
    c.clipe("tremor", 50, {0: {}, 7: {"root_z": -0.25, "pescoco": (8,)}, 17: {**_estica(1.9), "root_z": 2.0, "pescoco": (-16,), "mandibula": (40,)}, 22: {**_estica(1.9), "root_z": 1.95, "pescoco": (-18,), "mandibula": (44,)}, 27: chapa, 36: chapa, 50: {}}, impacto=27)
    # RUGIDO: enche o peito para trás e solta para a frente, balançando a cabeça
    solta = lambda y: {"pescoco": (6, y), "cabeca": (-10, y), "mandibula": (68,), "root_y": -0.35, "corpo": (2,), "coxa_fe": (-10,), "coxa_fd": (-10,)}
    c.clipe("rugido", 50, {0: {}, 14: {"pescoco": (-20,), "cabeca": (-14,), "mandibula": (12,), "corpo": (-4,), "root_y": 0.45}, 18: {"pescoco": (-22,), "cabeca": (-16,), "mandibula": (16,), "corpo": (-4,), "root_y": 0.5}, 22: solta(0), 27: solta(8), 32: solta(-8), 37: solta(5), 50: {}}, impacto=22)
    # FÚRIA DO INVERNO: empina nas pernas de trás com as duas patas no alto e cai com tudo
    empina = {"corpo": (-36,), "coxa_te": (36,), "coxa_td": (36,), "coxa_fe": (-58, 30), "coxa_fd": (-58, -30), "canela_fe": (20,), "canela_fd": (20,), "haste_fe@": (0, 0, -2.5), "haste_fd@": (0, 0, -2.5), "pescoco": (18,), "mandibula": (56,), "root_z": 0.9, "root_y": 0.7}
    c.clipe("inverno", 62, {0: {}, 9: {"root_z": -0.2, "corpo": (4,), "pescoco": (10,)}, 22: empina, 28: {**empina, "pescoco": (14, 10)}, 34: {**empina, "corpo": (-39,), "pescoco": (16, -8), "mandibula": (64,)}, 38: chapa, 47: chapa, 62: {}}, impacto=38)
    c.clipe("attack", 26, {0: {}, 9: {"cabeca": (-22,), "mandibula": (44,), "root_y": 0.25}, 13: {"cabeca": (12,), "root_y": -0.5}, 26: {}}, impacto=13)
    c.clipe("damage", 14, {0: {}, 4: {"corpo": (-3, 4, 3), "pescoco": (-10, 10), "mandibula": (30,), "root_y": 0.2}, 14: {}})
    cai = {"root": (0, 0, 84), "root_z": 1.7, "pescoco": (12,), "mandibula": (26,), "coxa_fe": (-18,), "coxa_fd": (16,), "coxa_te": (20,), "coxa_td": (-12,), **dobra(28, *LADOS)}
    c.clipe("death", 56, {0: {}, 10: {**_estica(0.9), "root_z": 0.9, "pescoco": (-20,), "mandibula": (46,)}, 22: {"root_z": -0.25, "corpo": (4,), "pescoco": (12,)}, 40: cai, 46: {**cai, "root": (0, 0, 78)}, 56: cai})


def esp_lapahn():
    b = D.Bicho("lapahn", 0.09)
    b.mat("pelo", "#dbe2ec", "pelo", "#b4c1d3"); b.mat("sombra", "#b9c6d8", "pelo", "#9aabc2"); b.mat("barriga", "#f8fafc", "pelo", "#e2e8ef"); b.mat("rosa", "#d98a96"); b.mat("nariz", "#5a3a46")
    b.mat("olho", "#e0322e"); b.mat("preto", "#17131a"); b.mat("dente", "#fff6dc"); b.mat("garra", "#3a3640"); b.mat("boca", "#7a1f2a")
    b.osso("corpo", "root", (0, 0.1, 1.7))
    b.caixa("corpo", (0, 0.1, 1.95), (1.9, 1.5, 1.0), "pelo"); b.caixa("corpo", (0, 0.0, 2.75), (2.3, 1.6, 1.0), "pelo"); b.caixa("corpo", (0, -0.05, 3.45), (2.7, 1.55, 0.8), "pelo")
    b.caixa("corpo", (0, -0.72, 2.3), (1.3, 0.2, 1.5), "barriga"); b.caixa("corpo", (0, -0.82, 3.35), (1.9, 0.16, 0.7), "barriga")
    b.caixa("corpo", (0, 0.72, 3.0), (1.7, 0.3, 1.5), "sombra")
    for x in (-0.75, 0.0, 0.75):
        b.caixa("corpo", (x, -0.72, 2.92), (0.42, 0.3, 0.36), "pelo")                               # mechas do peito
        b.caixa("corpo", (x * 1.3, 0.1, 3.92), (0.55, 0.9, 0.24), "sombra")
    b.osso("cauda", "corpo", (0, 0.85, 1.75)); b.caixa("cauda", (0, 1.15, 1.8), (0.8, 0.7, 0.8), "barriga")
    for s, sx in (("e", 1), ("d", -1)):
        x = sx * 0.68
        b.osso("perna_" + s, "corpo", (x, 0.15, 1.65))
        b.caixa("perna_" + s, (x, 0.1, 1.25), (0.95, 1.2, 0.95), "pelo"); b.caixa("perna_" + s, (x, 0.15, 0.6), (0.68, 0.76, 0.7), "sombra"); b.caixa("perna_" + s, (x, -0.3, 0.16), (0.84, 1.75, 0.32), "pelo")
        for i in (-1, 0, 1):
            b.caixa("perna_" + s, (x + i * 0.27, -1.26, 0.13), (0.16, 0.3, 0.2), "garra")
        x = sx * 1.62
        b.osso("braco_" + s, "corpo", (sx * 1.4, -0.05, 3.55))
        b.caixa("braco_" + s, (x, -0.05, 3.45), (0.95, 1.05, 0.9), "sombra"); b.caixa("braco_" + s, (x, -0.05, 2.75), (0.74, 0.8, 0.9), "pelo"); b.caixa("braco_" + s, (x, -0.1, 1.95), (0.9, 0.95, 0.95), "pelo")
        b.caixa("braco_" + s, (x, -0.15, 1.4), (0.98, 1.05, 0.4), "sombra")
        for i in (-1, 0, 1):                                                                      # garras curvas em dois gomos
            b.caixa("braco_" + s, (x + i * 0.32, -0.5, 1.08), (0.18, 0.22, 0.4), "garra"); b.caixa("braco_" + s, (x + i * 0.32, -0.62, 0.84), (0.13, 0.18, 0.24), "garra")
    b.osso("cabeca", "corpo", (0, -0.2, 3.85))
    b.caixa("cabeca", (0, -0.4, 4.4), (1.5, 1.3, 1.1), "pelo"); b.caixa("cabeca", (0, -1.12, 4.22), (0.98, 0.5, 0.6), "barriga"); b.caixa("cabeca", (0, -1.4, 4.42), (0.36, 0.12, 0.2), "nariz")
    b.caixa("cabeca", (0, -1.1, 3.9), (0.8, 0.44, 0.06), "boca")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.8, -0.35, 4.15), (0.22, 0.8, 0.6), "sombra")
        b.caixa("cabeca", (sx * 0.46, -1.06, 4.62), (0.36, 0.06, 0.26), "preto"); b.caixa("cabeca", (sx * 0.43, -1.1, 4.6), (0.18, 0.05, 0.16), "olho")
        b.caixa("cabeca", (sx * 0.56, -1.08, 4.83), (0.32, 0.14, 0.12), "sombra"); b.caixa("cabeca", (sx * 0.3, -1.08, 4.75), (0.26, 0.14, 0.12), "sombra")   # cenho em dois degraus
        b.caixa("cabeca", (sx * 0.13, -1.34, 3.86), (0.22, 0.12, 0.42), "dente"); b.caixa("cabeca", (sx * 0.4, -1.28, 3.88), (0.14, 0.14, 0.26), "dente")
        s = "e" if sx > 0 else "d"
        b.osso("orelha_" + s, "cabeca", (sx * 0.42, -0.2, 4.9))
        for k, (w, h, z) in enumerate(((0.46, 0.7, 5.2), (0.52, 0.7, 5.8), (0.38, 0.5, 6.3))):
            b.caixa("orelha_" + s, (sx * (0.46 + 0.07 * k), -0.12 + 0.12 * k, z), (w, 0.26, h), "pelo" if k < 2 else "sombra")
            b.caixa("orelha_" + s, (sx * (0.46 + 0.07 * k), -0.27 + 0.12 * k, z), (w * 0.52, 0.06, h * 0.9), "rosa")
    b.osso("mandibula", "cabeca", (0, -0.75, 3.92))
    b.caixa("mandibula", (0, -1.02, 3.78), (0.84, 0.62, 0.24), "pelo")
    for x in (-0.28, 0.28):
        b.caixa("mandibula", (x, -1.26, 3.95), (0.13, 0.12, 0.22), "dente")
    return F.separar_planos(b)


def clipes_lapahn(c):
    ore = lambda a, d=0.0: {"orelha_e": (a, 0, d), "orelha_d": (a, 0, -d)}
    bra = lambda a, r=8.0: {"braco_e": (a, 0, r), "braco_d": (a, 0, -r)}
    per = lambda a: {"perna_e": (a,), "perna_d": (a,)}
    base = {**bra(-10), "corpo": (6,), "cabeca": (-6,), **per(-6)}                                      # curvado para a frente, braços soltos
    c.clipe("idle", 60, {0: base, 15: {**base, "corpo": (8,), "root_z": -0.05, **ore(6)}, 24: {**base, "cabeca": (-6, 16), "orelha_e": (22, 0, 8)}, 30: {**base, "cabeca": (-6, 16)}, 45: {**base, "corpo": (8,), "cabeca": (-6, -14), "root_z": -0.05, **ore(-6)},
                         60: base}, laco=True)
    def passo(f, a, ba, inc):
        return {"perna_e": (a * f - inc,), "perna_d": (-a * f - inc,), "braco_e": (-ba * f - 8, 0, 8), "braco_d": (ba * f - 8, 0, -8), "corpo": (inc, 4 * f, 2 * f), "cabeca": (-inc, -4 * f)}
    c.clipe("walk", 30, {0: passo(1, 24, 22, 8), 7: {**base, "root_z": 0.08}, 15: passo(-1, 24, 22, 8), 22: {**base, "root_z": 0.08}, 30: passo(1, 24, 22, 8)}, laco=True)
    # CORRIDA de coelho: salta de quatro
    abre = {**per(34), **bra(-104, 6), "corpo": (34,), "cabeca": (-30,), **ore(34), "root_z": 0.5}
    junta = {**per(-74), **bra(-6, 6), "corpo": (30,), "cabeca": (-24,), **ore(10), "root_z": 0.02}
    c.clipe("run", 16, {0: junta, 4: {**abre, "root_z": 0.35}, 8: abre, 12: {**bra(-70, 6), **per(-30), "corpo": (42,), "cabeca": (-32,), **ore(24), "root_z": 0.1}, 16: junta}, laco=True)
    # GARRAS: rasga com a direita e volta com a esquerda (dois contatos)
    c.clipe("garras", 40, {0: base, 9: {"corpo": (-6, -26), "braco_d": (-150, 0, -30), "braco_e": (14, 0, 10), "cabeca": (0, 18), "mandibula": (26,), "perna_d": (16,), "perna_e": (-10,)}, 14: {"corpo": (18, 26), "braco_d": (-34, 0, 38), "braco_e": (26, 0, 14), "cabeca": (-8, -14), "mandibula": (12,), "root_y": -0.5, "perna_e": (-24,), "perna_d": (16,)},
                           23: {"corpo": (-4, 28), "braco_e": (-150, 0, 30), "braco_d": (14, 0, -10), "cabeca": (0, -18), "mandibula": (30,), "root_y": -0.5, "perna_e": (12,), "perna_d": (-10,)}, 28: {"corpo": (20, -26), "braco_e": (-34, 0, -38), "braco_d": (26, 0, -14), "cabeca": (-8, 14), "root_y": -1.0, "perna_d": (-24,), "perna_e": (16,)}, 40: base}, impacto=14)
    # SALTO ESMAGADOR: agacha até o chão, voa com as orelhas para trás e cai de pés juntos
    agacha = {**per(-58), "corpo": (36,), "cabeca": (-26,), **bra(34, 12), **ore(20), "root_z": -0.55}
    voa = {**per(-46), "corpo": (-10,), "cabeca": (10,), **bra(-160, 22), **ore(46), "mandibula": (34,)}
    cai_em_pe = {**per(-50), "corpo": (34,), "cabeca": (-20,), **bra(-34, 20), **ore(-24)}
    c.clipe("esmaga", 48, {0: base, 9: agacha, 20: {**agacha, "mandibula": (16,)}, 23: {**per(34), "corpo": (8,), **bra(-40, 14), **ore(50), "root_z": 0.9}, 28: {**voa, "root_z": 2.7}, 31: {**voa, "corpo": (6,), "root_z": 2.0},
                           34: cai_em_pe, 39: cai_em_pe, 48: base}, impacto=34)
    # AVALANCHE: três pulos no lugar, cada um mais alto, e os dois punhos no chão
    pula = lambda z: {**per(24), "corpo": (-6,), **bra(-150, 14), **ore(-20), "root_z": z, "mandibula": (30,)}
    soco = {**per(-52), "corpo": (48,), "cabeca": (-34,), **bra(-72, 2), **ore(28), "root_z": -0.5, "root_y": -0.4, "mandibula": (36,)}
    c.clipe("avalanche", 58, {0: base, 6: pula(0.5), 11: agacha, 17: pula(0.9), 23: agacha, 31: pula(1.6), 34: pula(1.6), 39: soco, 47: soco, 58: base}, impacto=39)
    r = {**per(4), "corpo": (-14,), **bra(-30, 40), "mandibula": (40,)}
    c.clipe("rugido", 50, {0: base, 10: {**base, "corpo": (20,), "cabeca": (10,)}, 19: {**r, "cabeca": (-24, 8), **ore(-16, 14)}, 25: {**r, "cabeca": (-22, -8), **ore(-10, 10)}, 31: {**r, "cabeca": (-24, 8), **ore(-16, 14)}, 38: {**r, "cabeca": (-22, -6)}, 50: base}, impacto=19)
    # BOMBARDEIO: ergue os dois braços para o céu e puxa o gelo para baixo
    alto = lambda y: {**per(6), "corpo": (-12, y), "cabeca": (-26, -y), **bra(-172, 26), **ore(-18), "mandibula": (36,), "root_z": 0.12}
    puxa = {**per(-30), "corpo": (28,), "cabeca": (-22,), **bra(-40, 20), **ore(24), "root_z": -0.25, "mandibula": (30,)}
    c.clipe("chama", 48, {0: base, 7: {**base, "corpo": (18,), "root_z": -0.2}, 15: alto(0), 20: alto(6), 25: alto(-6), 30: puxa, 37: puxa, 48: base}, impacto=30)
    # PRISÃO DE GELO: crava o punho direito no chão e segura
    crava = {**per(-48), "corpo": (44, 14), "cabeca": (-34, -10), "braco_d": (-70, 0, 6), "braco_e": (30, 0, 26), **ore(26, 6), "root_z": -0.45, "root_y": -0.3, "mandibula": (18,)}
    c.clipe("crava", 48, {0: base, 10: {**per(4), "corpo": (-10, -22), "cabeca": (0, 14), "braco_d": (-168, 0, -10), "braco_e": (-20, 0, 24), "root_z": 0.1, "mandibula": (24,)}, 16: {**per(6), "corpo": (-12, -24), "cabeca": (0, 16), "braco_d": (-176, 0, -10), "braco_e": (-20, 0, 24), "root_z": 0.14, "mandibula": (30,)},
                          22: crava, 36: crava, 48: base}, impacto=22)
    # NEVASCA: encolhe abraçado, treme, e abre tudo de uma vez
    fecha = lambda y: {**per(-46), "corpo": (40, y), "cabeca": (18, -y), "braco_e": (-58, 0, -34), "braco_d": (-58, 0, 34), **ore(40), "root_z": -0.4}
    explode = {**per(10), "corpo": (-18,), "cabeca": (-24,), **bra(-96, 74), **ore(-24, 18), "mandibula": (46,), "root_z": 0.2}
    c.clipe("nevasca", 74, {0: base, 10: fecha(0), 16: fecha(5), 22: fecha(-5), 28: fecha(6), 34: fecha(-6), 39: fecha(7), 43: fecha(-7), 48: explode, 60: explode, 74: base}, impacto=48)
    c.clipe("attack", 26, {0: base, 8: {"corpo": (-6, -20), "braco_d": (-140, 0, -20), "cabeca": (0, 14)}, 13: {"corpo": (16, 22), "braco_d": (-30, 0, 30), "root_y": -0.4, "cabeca": (-8,)}, 26: base}, impacto=13)
    c.clipe("damage", 14, {0: base, 4: {"corpo": (-12, 8), "cabeca": (-16, 12), **bra(-30, 24), **ore(-30), "mandibula": (26,), "root_y": 0.25}, 14: base})
    cai = {"root": (-84,), "root_z": 0.95, "root_y": 1.2, **bra(-24, 48), "perna_e": (-16,), "perna_d": (10,), "cabeca": (-6, 14), "mandibula": (24,), **ore(-14, 16)}
    c.clipe("death", 50, {0: base, 10: {"corpo": (-10,), **bra(-60, 30), "cabeca": (-24,), "mandibula": (40,)}, 20: {**per(-40), "corpo": (20,), "root_z": -0.4, "cabeca": (14,), **ore(30)}, 34: cai, 39: {**cai, "root": (-78,)}, 50: cai})


F.ASSENTA = True
F.FERAS = {"white_walkie": (esp_white_walkie, clipes_white_walkie, 5.5), "lapahn": (esp_lapahn, clipes_lapahn, 5.6)}
F.GOLPES = {"white_walkie": [("anda", "walk", 9), ("corre alto", "run", 0), ("ergue", "ergue", 22), ("pata no ar", "pisada", 20), ("pisada", "pisada", 30), ("boca aberta", "mordida", 14), ("garra arma", "garrada", 14), ("garrada", "garrada", 19), ("sobe", "tremor", 20), ("tremor", "tremor", 29), ("rugido", "rugido", 27), ("empina", "inverno", 28), ("queda", "death", 56)],
            "lapahn": [("anda", "walk", 0), ("corre", "run", 8), ("arma", "garras", 9), ("rasga", "garras", 15), ("agacha", "esmaga", 14), ("no ar", "esmaga", 28), ("cai", "esmaga", 35), ("punhos", "avalanche", 41), ("rugido", "rugido", 25), ("chama", "chama", 20), ("puxa", "chama", 32), ("crava", "crava", 26), ("encolhe", "nevasca", 28), ("abre", "nevasca", 52), ("queda", "death", 50)]}

if __name__ == "__main__":
    F.principal()
