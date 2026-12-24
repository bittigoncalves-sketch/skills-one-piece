"""FERAS DO LOTE 6, QUENTE E MATA (24/12/2026): escorpião gigante (deserto de Alabasta) e louva-a-deus gigante (selva de Jaya). Os dois são da GRAND LINE na
obra; no East Blue é ADAPTAÇÃO nossa. INTERPRETAÇÃO nossa: tamanho, cores, proporções e golpes. Fontes: docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md §3.

    blender -b --python tools/blender/feras_lote6.py -- [--so=escorpiao] [--previa]

Mesmo molde de `feras_raras.py`. As patas são `femur_*` → `tibia_*` (joelho próprio) e os braços `ombro_*` → `garra_*`/`foice_*`: `articulacoes.gd` não corta nada.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import animais_dawn as D  # noqa: E402
import feras_raras as F  # noqa: E402

LADOS = (("e", 1), ("d", -1))


def _pata(b, nome, sx, x0, y, z0, x1, z1, x2, grossura, cor, junta, pe, dy=0.0):
    """Pata de artrópode em degraus: fêmur sobe e abre até o joelho (x1, z1), tíbia desce até a ponta (x2, 0). `dy` = quanto a ponta foge em y."""
    b.osso("femur_" + nome, "corpo", (sx * x0, y, z0))
    for k in range(3):
        f = (k + 0.5) / 3
        b.caixa("femur_" + nome, (sx * (x0 + (x1 - x0) * f), y + dy * 0.4 * f, z0 + (z1 - z0) * f), ((x1 - x0) / 3 + 0.16, grossura, grossura * 1.15), cor)
    yj = y + dy * 0.4
    b.osso("tibia_" + nome, "femur_" + nome, (sx * x1, yj, z1))
    b.caixa("tibia_" + nome, (sx * x1, yj, z1), (grossura * 1.25, grossura * 1.25, grossura * 1.25), junta)
    for k in range(4):
        f = (k + 0.5) / 4
        g = grossura * (0.95 - 0.5 * f)
        b.caixa("tibia_" + nome, (sx * (x1 + (x2 - x1) * f), yj + dy * 0.6 * f, z1 * (1 - f)), (max(g, (x2 - x1) / 4 + 0.08), g, z1 / 4 + 0.08), cor if k < 3 else pe)


def esp_escorpiao():
    b = D.Bicho("escorpiao", 0.1)
    b.mat("casca", "#8a4a22", "manchas", "#6b3517"); b.mat("placa", "#a9612c", "manchas", "#8a4a22"); b.mat("ventre", "#d9a860"); b.mat("pata", "#c07f38"); b.mat("junta", "#5c2c14")
    b.mat("pinca", "#6e2f16", "manchas", "#532210"); b.mat("dente", "#e8cf9a"); b.mat("ferrao", "#231418"); b.mat("veneno", "#a63ad0"); b.mat("olho", "#140d10"); b.mat("brilho", "#e8402c")
    b.osso("corpo", "root", (0, 0.4, 1.5))
    b.caixa("corpo", (0, -1.25, 1.55), (2.7, 1.5, 1.05), "casca"); b.caixa("corpo", (0, -0.3, 1.6), (3.1, 0.9, 1.2), "casca")
    b.caixa("corpo", (0, -1.0, 2.13), (1.9, 1.6, 0.24), "placa")
    for k, (y, w, h) in enumerate(((0.45, 3.2, 1.25), (1.05, 3.1, 1.2), (1.65, 2.8, 1.1), (2.2, 2.4, 1.0), (2.7, 1.9, 0.9))):              # anéis do abdome: placas que se sobrepõem
        b.caixa("corpo", (0, y, 1.55), (w, 0.66, h), "casca"); b.caixa("corpo", (0, y - 0.08, 1.6 + h / 2), (w * 0.82, 0.5, 0.22), "placa")
        b.caixa("corpo", (0, y, 0.93 + 0.05 * k), (w * 0.7, 0.6, 0.16), "ventre")
        for sx in (1, -1):
            b.caixa("corpo", (sx * (w / 2 + 0.04), y + 0.12, 1.5), (0.22, 0.34, 0.4), "placa")
    b.caixa("corpo", (0, -1.0, 0.98), (1.9, 1.7, 0.16), "ventre")
    for sx in (1, -1):                                                                              # olhos do meio no alto, três de cada lado, quelíceras
        b.caixa("corpo", (sx * 0.26, -1.35, 2.36), (0.3, 0.34, 0.3), "olho"); b.caixa("corpo", (sx * 0.28, -1.53, 2.4), (0.14, 0.06, 0.12), "brilho")
        for i in range(3):
            b.caixa("corpo", (sx * (0.72 + 0.24 * i), -2.02 + 0.07 * i, 1.86), (0.16, 0.12, 0.16), "olho")
        b.caixa("corpo", (sx * 0.32, -2.2, 1.35), (0.46, 0.6, 0.46), "placa"); b.caixa("corpo", (sx * 0.26, -2.56, 1.22), (0.18, 0.26, 0.3), "ferrao")
    for s, sx in LADOS:
        for i, (y, dy, x2) in enumerate(((-1.2, -1.1, 3.3), (-0.55, -0.35, 3.8), (0.15, 0.5, 3.9), (0.8, 1.4, 3.6))):
            _pata(b, f"{s}{i}", sx, 1.3, y, 1.4, 2.6, 2.35, x2, 0.42, "pata", "junta", "ferrao", dy)
        # pinça: ombro abre para fora, antebraço aponta para a frente, mão enorme com um dedo móvel
        b.osso("ombro_" + s, "corpo", (sx * 1.15, -1.7, 1.5))
        b.caixa("ombro_" + s, (sx * 1.55, -1.95, 1.5), (0.9, 0.6, 0.6), "pata"); b.caixa("ombro_" + s, (sx * 2.15, -2.3, 1.55), (0.85, 0.66, 0.68), "pata")
        b.osso("garra_" + s, "ombro_" + s, (sx * 2.45, -2.5, 1.55))
        b.caixa("garra_" + s, (sx * 2.45, -2.55, 1.55), (0.8, 0.7, 0.8), "junta"); b.caixa("garra_" + s, (sx * 2.45, -3.2, 1.6), (0.95, 0.9, 0.9), "pinca")
        b.caixa("garra_" + s, (sx * 2.45, -4.1, 1.62), (1.6, 1.3, 1.3), "pinca"); b.caixa("garra_" + s, (sx * 2.45, -4.05, 2.3), (1.1, 1.0, 0.2), "placa")
        b.caixa("garra_" + s, (sx * 2.95, -5.05, 1.62), (0.6, 0.9, 0.9), "pinca"); b.caixa("garra_" + s, (sx * 2.85, -5.75, 1.6), (0.42, 0.7, 0.6), "pinca"); b.caixa("garra_" + s, (sx * 2.66, -6.15, 1.58), (0.34, 0.34, 0.4), "ferrao")
        for y in (-4.85, -5.3, -5.75):
            b.caixa("garra_" + s, (sx * 2.6, y, 1.6), (0.18, 0.22, 0.26), "dente")
        b.osso("dedo_" + s, "garra_" + s, (sx * 1.95, -4.6, 1.62))
        b.caixa("dedo_" + s, (sx * 1.88, -5.0, 1.62), (0.46, 0.9, 0.74), "casca"); b.caixa("dedo_" + s, (sx * 1.98, -5.62, 1.6), (0.34, 0.6, 0.52), "casca"); b.caixa("dedo_" + s, (sx * 2.14, -5.98, 1.58), (0.28, 0.3, 0.34), "ferrao")
    pai = "corpo"                                                                                   # cauda em arco sobre as costas, cinco gomos e o ferrão
    pts = ((2.95, 1.7), (3.7, 2.3), (4.05, 3.25), (3.8, 4.25), (3.1, 5.0), (2.15, 5.3), (1.25, 5.05))
    for k in range(5):
        (y0, z0), (y1, z1) = pts[k], pts[k + 1]
        nome = f"cauda{k + 1}"
        b.osso(nome, pai, (0, y0, z0)); pai = nome
        w = 1.15 - 0.1 * k
        b.caixa(nome, (0, y0 + (y1 - y0) * 0.5, z0 + (z1 - z0) * 0.5), (w, max(abs(y1 - y0), 0.62) + 0.14, max(abs(z1 - z0), 0.62) + 0.14), "casca")
        b.caixa(nome, (0, y1, z1), (w * 1.12, 0.5, 0.5), "placa")
    b.osso("ferrao", pai, (0, 2.15, 5.3))
    b.caixa("ferrao", (0, 1.6, 5.3), (1.15, 1.0, 1.05), "casca"); b.caixa("ferrao", (0, 1.5, 5.78), (0.7, 0.6, 0.2), "veneno")
    b.caixa("ferrao", (0, 1.0, 5.0), (0.62, 0.5, 0.7), "ferrao"); b.caixa("ferrao", (0, 0.76, 4.55), (0.38, 0.38, 0.6), "ferrao"); b.caixa("ferrao", (0, 0.7, 4.16), (0.2, 0.22, 0.34), "veneno")
    return F.separar_planos(b)


def _gira(s, f):                                                    # pata para a FRENTE com f > 0
    return -f if s == "e" else f


def _sobe(s, a):
    return a if s == "e" else -a


def _marcha(n, passo, alto):
    """Quatro poses de uma marcha em dois grupos alternados (metade das patas sempre no chão)."""
    def pose(fa, fb, la, lb):
        p = {}
        for s, _ in LADOS:
            for i in range(n):
                a = (i + (s == "d")) % 2 == 0
                f, l = (fa, la) if a else (fb, lb)
                p[f"femur_{s}{i}"] = (0, _gira(s, passo * f), _sobe(s, alto * l))
                p[f"tibia_{s}{i}"] = (0, 0, _sobe(s, -alto * 0.9 * l))
        return p
    return pose(1, -1, 0, 0), pose(0, 0, 0, 1), pose(-1, 1, 0, 0), pose(0, 0, 1, 0)


def clipes_escorpiao(c):
    par = lambda n, a, g=0.0, r=0.0: {n + "_e": (a, g, r), n + "_d": (a, -g, -r)}
    cauda = lambda *a: {f"cauda{k + 1}": (v,) for k, v in enumerate(a)}
    c.clipe("idle", 64, {0: {}, 16: {**cauda(-4, -4, 4, 4), "ferrao": (8,), **par("dedo", 0, -16), "corpo": (1,), "root_z": -0.06}, 32: {"cauda2": (0, 5), "cauda3": (0, 6), "ferrao": (-6,), **par("ombro", 0, 5)},
                         48: {**cauda(-4, -4, 4, 4), "dedo_e": (0, -20), "root_z": -0.06}, 64: {}}, laco=True)
    for nome, dur, passo, alto, inc in (("walk", 24, 15, 20, 0.0), ("run", 12, 22, 28, 2.0)):
        p = _marcha(4, passo, alto)
        q = dur // 4
        lado = lambda g: {"corpo": (inc, 0, g), "cauda1": (0, -2 * g), "cauda2": (0, -3 * g), "cauda3": (0, -3 * g), **(par("ombro", -8, 6) if inc else {})}
        c.clipe(nome, dur, {0: {**p[0], **lado(1.5)}, q: {**p[1], **lado(0), "root_z": 0.06}, 2 * q: {**p[2], **lado(-1.5)}, 3 * q: {**p[3], **lado(0), "root_z": 0.06}, dur: {**p[0], **lado(1.5)}}, laco=True)
    # PINÇAS: a direita varre para dentro e fecha, a esquerda vem logo atrás (dois contatos)
    c.clipe("pincas", 40, {0: {}, 9: {"ombro_d": (-10, -46), "garra_d": (-8, -30), "dedo_d": (0, 34), "ombro_e": (0, 10), "corpo": (0, -12), **cauda(-6, -4)},
                           14: {"ombro_d": (4, 26), "garra_d": (0, 34), "dedo_d": (0, -6), "ombro_e": (-10, 40), "garra_e": (-8, 26), "dedo_e": (0, -34), "corpo": (3, 14), "root_y": -0.5},
                           23: {"ombro_d": (0, 6), "ombro_e": (-10, 48), "garra_e": (-8, 30), "dedo_e": (0, -36), "corpo": (0, 14), "root_y": -0.5},
                           28: {"ombro_e": (4, -26), "garra_e": (0, -34), "dedo_e": (0, 6), "corpo": (3, -14), "root_y": -0.8}, 33: {"ombro_e": (4, -22), "garra_e": (0, -28), "corpo": (2, -10), "root_y": -0.7}, 40: {}}, impacto=14)
    # FERRÃO: a cauda recolhe para trás, treme e chicoteia por cima da cabeça
    arma = {**cauda(-22, -16, -12, -8, -10), "ferrao": (-26,), "corpo": (-5,), **par("ombro", -10, 26), **par("dedo", 0, -24), "root_y": 0.4}
    bate = {**cauda(72, 19, -21, -23, -22), "ferrao": (-30,), "corpo": (12,), **par("ombro", -8, 40), "root_y": -1.2, "root_z": 0.1}         # ângulos resolvidos: o ferrão cai ~4 m à frente
    c.clipe("ferroada", 42, {0: {}, 12: arma, 17: {**arma, "cauda3": (-12, 5)}, 20: {**arma, "cauda3": (-12, -5)}, 25: bate, 32: bate, 42: {}}, impacto=25)
    # EMERGIR: cava girando as patas, some na areia, passa por baixo e irrompe com as pinças abertas
    cava = _marcha(4, 26, 30)
    c.clipe("emerge", 62, {0: {}, 5: {**cava[1], "root_z": -0.4, "corpo": (-4,)}, 9: {**cava[3], "root_z": -1.6, "corpo": (6, 0, 3)}, 13: {**cava[1], "root_z": -3.4, "corpo": (4, 0, -3), **cauda(10, 10, 8)},
                           18: {**cava[3], "root_z": -7.0, **cauda(14, 14, 10)}, 36: {"root_z": -7.0, "corpo": (-34,), **par("ombro", -30, 10)},
                           40: {"root_z": 1.3, "corpo": (-36,), **par("ombro", -34, 34), **par("garra", -12, 14), **par("dedo", 0, -38), **cauda(-14, -10), **{f"femur_{s}{i}": (0, 0, _sobe(s, -22)) for s, _ in LADOS for i in range(4)}},
                           45: {"root_z": 0.7, "corpo": (-20,), **par("ombro", -24, 30), **par("dedo", 0, -30)}, 50: {"root_z": -0.12, "corpo": (5,), **par("ombro", 4, 12)}, 62: {}}, impacto=40)
    c.clipe("attack", 26, {0: {}, 8: {"ombro_d": (-8, -36), "dedo_d": (0, 30), "corpo": (0, -8)}, 13: {"ombro_d": (4, 22), "garra_d": (0, 26), "corpo": (2, 10), "root_y": -0.3}, 26: {}}, impacto=13)
    c.clipe("damage", 14, {0: {}, 4: {"corpo": (-7, 5, 4), **par("ombro", -14, 26), **par("dedo", 0, -30), **cauda(-10, -10, 10, 12), "root_y": 0.3}, 14: {}})
    # MORTE: vira de barriga para cima e as patas encolhem
    enc = {**{f"femur_{s}{i}": (0, 0, _sobe(s, 34)) for s, _ in LADOS for i in range(4)}, **{f"tibia_{s}{i}": (0, 0, _sobe(s, -58)) for s, _ in LADOS for i in range(4)}, **cauda(-50, -31, -34, -29, -29), "ferrao": (-30,), **par("ombro", 0, -14), **par("garra", 0, -20)}
    c.clipe("death", 54, {0: {}, 9: {"corpo": (-14,), **par("ombro", -30, 30), "root_z": 0.3, **cauda(-14, -10, 8, 10)}, 22: {"root": (0, 0, 80), "root_z": 2.6, **cauda(-26, -24, -14)}, 32: {"root": (0, 0, 176), "root_z": 0.6, **enc},
                          36: {"root": (0, 0, 184), "root_z": 0.7, **enc}, 54: {"root": (0, 0, 180), "root_z": 0.0, **enc}})


def esp_louva_a_deus():
    b = D.Bicho("louva_a_deus", 0.09)
    b.mat("verde", "#5f9a35", "manchas", "#4b7f28"); b.mat("claro", "#96c456", "manchas", "#7fae44"); b.mat("folha", "#3f7430", "manchas", "#305c25"); b.mat("junta", "#35591f")
    b.mat("lamina", "#d8dcae"); b.mat("espinho", "#7a3b22"); b.mat("olho", "#e6b42c"); b.mat("pupila", "#1a1410"); b.mat("boca", "#6a2a20"); b.mat("rosa", "#d6779a")
    b.osso("corpo", "root", (0, 0.8, 2.4))
    b.caixa("corpo", (0, 0.75, 2.45), (1.25, 1.1, 1.05), "verde")
    b.osso("abdome", "corpo", (0, 1.25, 2.45))
    for k, (y, z, w, h) in enumerate(((1.6, 2.45, 1.35, 1.1), (2.25, 2.4, 1.5, 1.15), (2.9, 2.3, 1.4, 1.05), (3.5, 2.18, 1.15, 0.9), (4.0, 2.05, 0.8, 0.66))):
        b.caixa("abdome", (0, y, z), (w, 0.7, h), "claro" if k % 2 else "verde"); b.caixa("abdome", (0, y, z - h / 2 - 0.03), (w * 0.6, 0.5, 0.12), "claro")
    for sx in (1, -1):
        b.caixa("abdome", (sx * 0.24, 4.5, 2.05), (0.12, 0.5, 0.12), "junta")
        s = "e" if sx > 0 else "d"
        b.osso("elitro_" + s, "corpo", (sx * 0.4, 0.8, 3.0))                                        # asa dura dobrada como folha; abre na ameaça
        for k, (y, w, z) in enumerate(((1.2, 0.62, 3.12), (2.0, 0.74, 3.16), (2.8, 0.74, 3.08), (3.6, 0.6, 2.92), (4.25, 0.36, 2.76))):
            b.caixa("elitro_" + s, (sx * (0.36 + 0.02 * k), y, z), (w, 0.88, 0.14), "folha")
        b.caixa("elitro_" + s, (sx * 0.36, 2.4, 3.27), (0.1, 2.9, 0.08), "claro"); b.caixa("elitro_" + s, (sx * 0.42, 2.2, 3.0), (0.6, 2.2, 0.1), "rosa")
    b.osso("torax", "corpo", (0, 0.45, 2.7))
    for y, z, w in ((0.25, 2.95, 0.95), (-0.02, 3.4, 0.82), (-0.28, 3.85, 0.82), (-0.5, 4.28, 0.98)):
        b.caixa("torax", (0, y, z), (w, 0.72, 0.56), "verde"); b.caixa("torax", (0, y - 0.37, z), (w * 0.55, 0.1, 0.44), "claro")
    b.osso("cabeca", "torax", (0, -0.6, 4.62))
    b.caixa("cabeca", (0, -0.72, 4.95), (1.35, 0.72, 0.56), "verde"); b.caixa("cabeca", (0, -0.82, 4.55), (0.8, 0.6, 0.4), "claro"); b.caixa("cabeca", (0, -0.9, 4.25), (0.46, 0.46, 0.3), "boca")
    b.caixa("cabeca", (0, -1.06, 5.02), (0.34, 0.1, 0.24), "claro")
    for s, sx in LADOS:
        b.caixa("cabeca", (sx * 0.82, -0.78, 5.08), (0.56, 0.7, 0.72), "olho"); b.caixa("cabeca", (sx * 0.86, -1.15, 5.06), (0.16, 0.08, 0.2), "pupila")
        b.osso("antena_" + s, "cabeca", (sx * 0.2, -0.9, 5.25))
        for k in range(4):
            b.caixa("antena_" + s, (sx * (0.24 + 0.14 * k), -1.0 - 0.2 * k, 5.4 + 0.24 * k), (0.1, 0.16, 0.3), "junta")
        for i, (y, dy) in enumerate(((0.55, -1.0), (1.05, 1.3))):
            _pata(b, f"{s}{i}", sx, 0.55, y, 2.3, 1.65, 3.05, 2.45, 0.32, "verde", "junta", "junta", dy)
        # foice: ombro → fêmur largo com espinhos → lâmina dobrada contra ele (posição de reza)
        x = sx * 0.72
        b.osso("ombro_" + s, "torax", (sx * 0.5, -0.7, 4.2))
        b.caixa("ombro_" + s, (x, -0.95, 3.95), (0.4, 0.5, 0.56), "verde"); b.caixa("ombro_" + s, (x, -1.2, 3.5), (0.36, 0.44, 0.6), "verde")
        b.osso("foice_" + s, "ombro_" + s, (x, -1.3, 3.25))
        b.caixa("foice_" + s, (x, -1.35, 3.25), (0.46, 0.46, 0.42), "junta")
        for k in range(4):
            b.caixa("foice_" + s, (x, -1.55 - 0.24 * k, 3.5 + 0.36 * k), (0.44, 0.6, 0.46), "claro" if k % 2 else "verde")
            b.caixa("foice_" + s, (x, -1.86 - 0.24 * k, 3.36 + 0.36 * k), (0.12, 0.24, 0.14), "espinho")
        b.osso("lamina_" + s, "foice_" + s, (x, -2.4, 4.85))
        b.caixa("lamina_" + s, (x, -2.42, 4.85), (0.42, 0.44, 0.42), "junta")
        for k in range(6):
            b.caixa("lamina_" + s, (x, -2.72 - 0.05 * k, 4.6 - 0.42 * k), (0.2 - 0.015 * k, 0.5 - 0.055 * k, 0.5), "lamina")
            if k < 5:
                b.caixa("lamina_" + s, (x, -2.46 + 0.0 * k, 4.42 - 0.42 * k), (0.1, 0.14, 0.12), "espinho")
    return F.separar_planos(b)


def clipes_louva_a_deus(c):
    def braco(s, om, fo, la, g=0.0, r=0.0):
        k = 1 if s == "e" else -1
        return {"ombro_" + s: (om, k * g, k * r), "foice_" + s: (fo,), "lamina_" + s: (la,)}
    dois = lambda *a, **k: {**braco("e", *a, **k), **braco("d", *a, **k)}
    abre = lambda a: {"elitro_e": (-a * 0.5, a, 0), "elitro_d": (-a * 0.5, -a, 0)}
    c.clipe("idle", 64, {0: {"corpo": (0, 0, 2)}, 16: {"cabeca": (0, 26, 0), "antena_e": (12,), "root_y": 0.06}, 32: {"corpo": (0, 0, -2), "cabeca": (0, 26, 6), **dois(4, -4, 6), "antena_d": (12,)}, 48: {"cabeca": (0, -26, 0), "abdome": (-3,), "root_y": 0.06},
                         64: {"corpo": (0, 0, 2)}}, laco=True)
    for nome, dur, passo, alto, inc in (("walk", 28, 16, 18, 0), ("run", 14, 26, 26, 8)):
        p = _marcha(2, passo, alto)
        q = dur // 4
        t = lambda g, z: {"torax": (inc, 0, g), "cabeca": (-inc, 0, -g), "abdome": (0, -2 * g), "root_z": z}
        c.clipe(nome, dur, {0: {**p[0], **t(2, 0)}, q: {**p[1], **t(0, 0.07)}, 2 * q: {**p[2], **t(-2, 0)}, 3 * q: {**p[3], **t(0, 0.07)}, dur: {**p[0], **t(2, 0)}}, laco=True)
    # FOICE DUPLA: a direita corta de fora para dentro, a esquerda volta
    c.clipe("foices", 40, {0: {}, 9: {**braco("d", -62, 10, -60, g=38, r=16), **braco("e", 10, 6, 0), "torax": (-6, -24), "cabeca": (0, 20)},
                           14: {**braco("d", -34, 46, -96, g=-34), "torax": (18, 26), "cabeca": (-10, -20), "root_y": -0.5},
                           23: {**braco("e", -62, 10, -60, g=38, r=16), **braco("d", 0, 10, -10), "torax": (-4, 26), "cabeca": (0, -20), "root_y": -0.5},
                           28: {**braco("e", -34, 46, -96, g=-34), "torax": (18, -26), "cabeca": (-10, 20), "root_y": -0.9}, 33: {**braco("e", -30, 40, -80, g=-28), "torax": (14, -20), "root_y": -0.8}, 40: {}}, impacto=14)
    # BOTE: recolhe balançando como folha, dispara o corpo e fecha as duas lâminas na presa
    rec = {**dois(34, -18, 6), "torax": (-22,), "cabeca": (20,), "root_y": 0.6, "abdome": (6,)}
    c.clipe("bote", 40, {0: {}, 8: rec, 12: {**rec, "corpo": (0, 0, 4)}, 17: {**rec, "corpo": (0, 0, -4)}, 21: {**dois(-30, 44, -78), "torax": (42,), "cabeca": (-34,), "root_y": -0.7}, 24: {**dois(-26, 40, -14, g=-8), "torax": (44,), "cabeca": (-30,), "root_y": -0.7},
                         31: {**dois(-30, 34, -6, g=-8), "torax": (36,), "cabeca": (-16,), "root_y": -0.5}, 40: {}}, impacto=21)
    # CORTE EM X: ergue o tronco, abre as asas, cruza as foices no alto e desce as duas de uma vez
    alto = {**dois(-118, 26, -58, g=26), "torax": (-20,), "cabeca": (16,), **abre(38), "abdome": (-10,)}
    c.clipe("corte_x", 52, {0: {}, 11: {**dois(-70, 10, -30, g=30), "torax": (-14,), **abre(24)}, 20: alto, 27: {**alto, "torax": (-24,), **abre(46)}, 32: {**dois(-30, 44, -84, g=-42), "torax": (36,), "cabeca": (-28,), "root_y": -0.6, **abre(12)},
                            40: {**dois(-26, 40, -76, g=-40), "torax": (32,), "cabeca": (-24,), "root_y": -0.6, **abre(8)}, 52: {}}, impacto=32)
    c.clipe("attack", 26, {0: {}, 8: {**braco("d", -56, 10, -50, g=30), "torax": (-4, -18)}, 13: {**braco("d", -34, 44, -90, g=-28), "torax": (14, 20), "root_y": -0.3}, 26: {}}, impacto=13)
    c.clipe("damage", 14, {0: {}, 4: {"torax": (-20, 12), "cabeca": (-10, 24), **dois(-20, 0, -30, g=20), **abre(18), "root_y": 0.3}, 14: {}})
    enc = {**{f"femur_{s}{i}": (0, 0, _sobe(s, 20)) for s, _ in LADOS for i in range(2)}, **{f"tibia_{s}{i}": (0, 0, _sobe(s, -50)) for s, _ in LADOS for i in range(2)}}
    cai = {"root": (0, 0, 88), "root_z": 0.9, **enc, "torax": (30,), "cabeca": (20, 0, 10), **dois(20, 10, 0), "abdome": (10,), "elitro_e": (0, 26), "elitro_d": (0, -8)}
    c.clipe("death", 54, {0: {}, 10: {"torax": (-28,), "cabeca": (-20,), **dois(-80, 0, -60, g=24), **abre(40)}, 24: {"torax": (24,), "cabeca": (16,), "root": (0, 0, 12), **enc}, 38: cai, 43: {**cai, "root": (0, 0, 82)}, 54: cai})


F.ASSENTA = True
F.ENTERRA = ("emerge",)
F.FERAS = {"escorpiao": (esp_escorpiao, clipes_escorpiao, 5.9), "louva_a_deus": (esp_louva_a_deus, clipes_louva_a_deus, 5.8)}
F.GOLPES = {"escorpiao": [("anda", "walk", 6), ("corre", "run", 3), ("arma pinça", "pincas", 9), ("fecha pinça", "pincas", 14), ("arma ferrão", "ferroada", 18), ("ferrão", "ferroada", 27), ("cava", "emerge", 11), ("irrompe", "emerge", 41), ("dor", "damage", 4), ("queda", "death", 54)],
            "louva_a_deus": [("anda", "walk", 7), ("corre", "run", 3), ("arma", "foices", 9), ("corta", "foices", 14), ("recolhe", "bote", 14), ("bote", "bote", 21), ("agarra", "bote", 26), ("asas", "corte_x", 26), ("x", "corte_x", 33), ("queda", "death", 54)]}

if __name__ == "__main__":
    F.principal()
