"""FERAS DO LOTE 7, AS GRANDES (24/12/2026): dragão milenar (Ilha Navio de Guerra, SÓ NO ANIME, East Blue) e tiranossauro (Little Garden, GRAND LINE: adaptação).
INTERPRETAÇÃO nossa: tamanho, cores, proporções e golpes; a busca de 24/12 não achou descrição da aparência do dragão, só que é ancião e já voava mal.

    blender -b --python tools/blender/feras_lote7.py -- [--so=dragao_milenar] [--previa]

Mesmo molde de `feras_raras.py`. Frente = -Y; arfagem negativa leva a perna para a frente e o focinho para cima.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import animais_dawn as D  # noqa: E402
import feras_raras as F  # noqa: E402

LADOS = (("e", 1), ("d", -1))


# ------------------------------------------------------------------------------------------------ dragão milenar
def esp_dragao_milenar():
    b = D.Bicho("dragao_milenar", 0.1)
    b.mat("escama", "#4f7a5b", "pelo", "#3f654a"); b.mat("dorso", "#2f4d3c", "pelo", "#243c2f"); b.mat("ventre", "#d8cfa4", "pelo", "#c0b588")
    b.mat("juba", "#e4e2d6", "penas", "#c6c3b4"); b.mat("membrana", "#a8644a", "pelo", "#8f523c"); b.mat("dedo", "#3a5a46"); b.mat("chifre", "#efe6cc"); b.mat("ponta", "#8f8266")
    b.mat("olho", "#ffd65a"); b.mat("preto", "#15130f"); b.mat("boca", "#7d1f26"); b.mat("dente", "#f6f0dc")
    b.osso("corpo", "root", (0, 1.2, 3.0))
    for y, w, h, z in ((-1.9, 2.2, 2.3, 3.35), (-0.9, 2.7, 2.7, 3.3), (0.3, 2.8, 2.6, 3.2), (1.5, 2.4, 2.2, 3.1), (2.4, 1.8, 1.7, 3.0)):
        b.caixa("corpo", (0, y, z), (w, 1.3, h), "escama")
        b.caixa("corpo", (0, y, z + h / 2 + 0.04), (w * 0.6, 1.24, 0.2), "dorso")
        b.caixa("corpo", (0, y, z - h / 2 + 0.1), (w * 0.72, 1.33, 0.32), "ventre")
    for k in range(6):                                                                   # crista do dorso, maior no meio
        b.caixa("corpo", (0, -1.7 + 0.8 * k, 4.75 - 0.1 * abs(k - 1.5) ** 1.6), (0.26, 0.5, 0.8 - 0.07 * abs(k - 2)), "juba")
    F.patas(b, {"pata_fe": (1.12, -1.4), "pata_fd": (-1.12, -1.4), "pata_te": (1.05, 1.9), "pata_td": (-1.05, 1.9)}, 2.25, 0.86, "escama", "dorso", garra="chifre")
    # pescoço longo em dois ossos, com juba de ancião
    b.osso("pescoco", "corpo", (0, -2.3, 3.8))
    for y, z, w in ((-2.55, 4.05, 1.5), (-2.95, 4.6, 1.32), (-3.25, 5.15, 1.18)):
        b.caixa("pescoco", (0, y, z), (w, 1.05, 0.85), "escama")
        b.caixa("pescoco", (0, y - 0.5, z - 0.08), (w * 0.66, 0.2, 0.7), "ventre")
        b.caixa("pescoco", (0, y + 0.58, z + 0.18), (0.5, 0.3, 0.72), "juba")
    b.osso("pescoco2", "pescoco", (0, -3.35, 5.45))
    for y, z, w in ((-3.55, 5.7, 1.1), (-3.8, 6.2, 1.04)):
        b.caixa("pescoco2", (0, y, z), (w, 0.98, 0.72), "escama")
        b.caixa("pescoco2", (0, y - 0.47, z - 0.06), (w * 0.62, 0.18, 0.6), "ventre")
        b.caixa("pescoco2", (0, y + 0.55, z + 0.14), (0.62, 0.34, 0.66), "juba")
    b.osso("cabeca", "pescoco2", (0, -3.95, 6.55))
    b.caixa("cabeca", (0, -4.2, 6.75), (1.36, 1.3, 1.02), "escama"); b.caixa("cabeca", (0, -4.15, 7.3), (0.94, 1.1, 0.16), "dorso")
    b.caixa("cabeca", (0, -5.1, 6.62), (1.0, 0.85, 0.66), "escama"); b.caixa("cabeca", (0, -5.75, 6.58), (0.82, 0.6, 0.54), "escama")
    b.caixa("cabeca", (0, -5.3, 7.0), (0.42, 1.2, 0.14), "dorso"); b.caixa("cabeca", (0, -5.2, 6.27), (0.74, 1.6, 0.06), "boca")
    for s in (1, -1):
        b.caixa("cabeca", (s * 0.26, -6.04, 6.74), (0.18, 0.12, 0.16), "preto")
        b.caixa("cabeca", (s * 0.69, -4.42, 6.92), (0.06, 0.42, 0.32), "preto"); b.caixa("cabeca", (s * 0.725, -4.48, 6.92), (0.05, 0.26, 0.22), "olho")
        b.caixa("cabeca", (s * 0.66, -4.4, 7.16), (0.24, 0.72, 0.16), "juba")               # sobrancelha branca
        for k, e in enumerate((0.36, 0.3, 0.24, 0.16)):                                   # chifre curva para trás
            b.caixa("cabeca", (s * (0.44 + 0.1 * k), -3.85 + 0.4 * k, 7.4 + 0.22 * k), (e, 0.5, e), "chifre" if k < 3 else "ponta")
        b.caixa("cabeca", (s * 0.62, -3.75, 6.5), (0.3, 0.55, 0.9), "juba")
        for k in range(3):                                                                # bigode comprido, em degraus
            b.caixa("cabeca", (s * (0.5 + 0.2 * k), -5.72 + 0.12 * k, 6.4 - 0.3 * k), (0.2, 0.16, 0.42), "juba")
        for y in (-5.95, -5.55, -5.15):
            b.caixa("cabeca", (s * 0.36, y, 6.2), (0.12, 0.14, 0.24), "dente")
    b.osso("mandibula", "cabeca", (0, -4.6, 6.25))
    b.caixa("mandibula", (0, -5.2, 6.02), (0.78, 1.5, 0.26), "ventre"); b.caixa("mandibula", (0, -5.25, 6.17), (0.5, 1.2, 0.05), "boca")
    b.caixa("mandibula", (0, -5.45, 5.72), (0.46, 0.5, 0.5), "juba"); b.caixa("mandibula", (0, -5.42, 5.36), (0.28, 0.32, 0.44), "juba")   # barba
    # asas de couro: braço, três dedos e a membrana em degraus; abertas no repouso
    for lado, s in LADOS:
        b.osso("umero_" + lado, "corpo", (s * 1.05, -1.2, 4.3))
        b.caixa("umero_" + lado, (s * 2.5, -1.2, 4.32), (3.1, 0.42, 0.42), "dedo")
        for k in range(5):
            b.caixa("umero_" + lado, (s * (1.35 + 0.62 * k), 0.05 + 0.1 * (k % 2), 4.26 - 0.02 * (k % 2)), (0.6, 2.2 + 0.22 * k, 0.1), "membrana")
        b.osso("ponta_" + lado, "umero_" + lado, (s * 4.05, -1.2, 4.32))
        b.caixa("ponta_" + lado, (s * 5.75, -1.1, 4.32), (3.4, 0.32, 0.32), "dedo"); b.caixa("ponta_" + lado, (s * 4.1, -1.6, 4.36), (0.24, 0.6, 0.24), "chifre")
        for k in range(6):
            b.caixa("ponta_" + lado, (s * (4.4 + 0.56 * k), 0.3 - 0.2 * k, 4.27 - 0.02 * (k % 2)), (0.54, 2.9 - 0.42 * k, 0.09), "membrana")
        for k in (0, 3):
            b.caixa("ponta_" + lado, (s * (4.4 + 0.56 * k), 0.35 - 0.2 * k, 4.36), (0.14, 3.0 - 0.42 * k, 0.12), "dedo")
    F.cauda(b, 2.9, 3.0, ((1.7, 0.6), (1.7, 0.55), (1.5, 0.35)), 1.15, "escama", "dorso")
    b.caixa("cauda3", (0, 7.95, 1.5), (0.5, 0.7, 0.9), "juba")
    return b


def clipes_dragao_milenar(c):
    P = D._pernas

    def asa(f, u=0.0, p=0.0, tras=0.0):                                                 # f 1 = fechada junto ao corpo, 0 = aberta; u/p = batida
        r = {}
        for lado, s in LADOS:
            r["umero_" + lado] = (-62 * f, s * (76 * f + tras), s * u)
            r["ponta_" + lado] = (0, s * 10 * f, s * p)
        return r
    cd = lambda a, h=0: {"cauda": (h, a), "cauda2": (h * 0.5, a * 0.9), "cauda3": (0, a * 0.8)}
    c.clipe("idle", 72, {0: {**asa(1), **cd(-14)}, 18: {**asa(0.98), "pescoco": (4, 8), "cabeca": (3, 8), "root_z": 0.05, **cd(4)}, 36: {**asa(0.94, 4), "mandibula": (10,), **cd(14)},
                         54: {**asa(0.98), "pescoco": (4, -8), "cabeca": (3, -10), "root_z": 0.05, **cd(-4)}, 72: {**asa(1), **cd(-14)}}, laco=True)
    c.clipe("walk", 36, {0: {**asa(1), **P(20, 1), "pescoco": (5, 3), **cd(14)}, 9: {**asa(0.98), "root_z": 0.08, "pescoco": (-1,)}, 18: {**asa(1), **P(20, -1), "pescoco": (5, -3), **cd(-14)},
                         27: {**asa(0.98), "root_z": 0.08, "pescoco": (-1,)}, 36: {**asa(1), **P(20, 1), "pescoco": (5, 3), **cd(14)}}, laco=True)
    gal = lambda f, z: {**asa(0.6, 14 * f), "pata_fe": (34 * f,), "pata_fd": (26 * f,), "pata_te": (-34 * f,), "pata_td": (-26 * f,), "corpo": (-4 * f,), "pescoco": (22,), "pescoco2": (14,), "cabeca": (-24,), "root_z": z, **cd(6 * f, -8)}
    c.clipe("run", 18, {0: gal(1, 0), 5: gal(0, 0.3), 9: gal(-1, 0), 14: gal(0, 0.3), 18: gal(1, 0)}, laco=True)
    # CAUDA: enrola para um lado e varre o corpo todo para o outro
    vira = {**asa(0.8, 10), "corpo": (0, -38), "pescoco": (0, 40), "cabeca": (0, 20), **cd(-26, -6), "pata_fe": (14,), "pata_td": (-12,)}
    c.clipe("cauda", 44, {0: asa(1), 12: vira, 19: {**vira, "corpo": (0, -44), "root_z": -0.15}, 24: {**asa(0.5, 26), "corpo": (0, 120, 4), "pescoco": (0, -30), **cd(34, 2)},
                          29: {**asa(0.5, 20), "corpo": (0, 190, 4), "pescoco": (0, -20), **cd(38, 2)}, 36: {**asa(0.8, 8), "corpo": (0, 300), **cd(10)}, 44: {**asa(1), "corpo": (0, 360)}}, impacto=26)
    # MERGULHO: agacha, sobe batendo as asas e cai com as quatro patas; o corpo voa, a área de acerto continua no chão
    baixo = {"root_z": -0.5, "pata_fe": (-18,), "pata_fd": (-18,), "pata_te": (20,), "pata_td": (20,), "pescoco": (16,)}
    solta = {"pata_fe": (38,), "pata_fd": (38,), "pata_te": (44,), "pata_td": (44,)}
    c.clipe("mergulho", 62, {0: asa(1), 9: {**asa(0.2, 40), **baixo}, 15: {**asa(0, 62, 22), **baixo}, 20: {**asa(0, -34, -20), "corpo": (-18,), "root_z": 2.2, **solta}, 26: {**asa(0, 46, 20), "corpo": (-10,), "root_z": 3.8, **solta},
                             31: {**asa(0, -30, -18), "corpo": (4,), "root_z": 4.8, **solta, "pescoco": (24,), "cabeca": (10,), "mandibula": (24,)}, 35: {**asa(0.25, 40, 10), "corpo": (18,), "root_z": 4.4, **solta, "pescoco": (30,), "mandibula": (30,)},
                             39: {**asa(0, 30, 14), "root_z": -0.4, "pata_fe": (-24,), "pata_fd": (-24,), "pata_te": (22,), "pata_td": (22,), "pescoco": (26,), "cabeca": (-10,), "mandibula": (32,)}, 48: {**asa(0.6, 6), "root_z": -0.3, "pescoco": (20,)}, 62: asa(1)}, impacto=39)
    # RAJADA: ergue-se nas patas de trás e joga as duas asas para a frente
    ergue = {"corpo": (-30,), "pata_te": (28,), "pata_td": (28,), "pata_fe": (-30,), "pata_fd": (-18,), "pescoco": (14,), "cabeca": (14,), "cauda": (24,), "cauda2": (8,)}
    c.clipe("rajada", 48, {0: asa(1), 12: {**asa(0.2, 36, 10), **ergue}, 22: {**asa(0, 60, 24, 16), **ergue, "corpo": (-34,)}, 28: {**asa(0, -18, -12, -56), "corpo": (-6,), "pata_te": (6,), "pata_td": (6,), "pescoco": (20,), "cabeca": (-14,), "mandibula": (30,), "root_y": -0.4},
                           36: {**asa(0.2, -10, -6, -40), "pescoco": (14,), "root_y": -0.3}, 48: asa(1)}, impacto=28)
    # RUGIDO: enche o peito, abre as asas e ruge para o alto
    c.clipe("rugido", 60, {0: asa(1), 14: {**asa(0.7, 12), "pescoco": (-16,), "cabeca": (26,), "root_z": -0.2, **cd(10, 8)}, 24: {**asa(0.5, 20), "pescoco": (-20,), "cabeca": (30,), "root_z": -0.25}, 31: {**asa(0, 26, 10), "pescoco": (22,), "pescoco2": (10,), "cabeca": (-22,), "mandibula": (40,), "root_y": -0.3, **cd(-14, 12)},
                           38: {**asa(0, 34, 14), "pescoco": (20, 8), "pescoco2": (10,), "cabeca": (-20, 6), "mandibula": (36,), "root_y": -0.3}, 46: {**asa(0, 26, 10), "pescoco": (22, -8), "cabeca": (-22, -6), "mandibula": (40,), "root_y": -0.3}, 60: asa(1)}, impacto=31)
    c.clipe("attack", 30, {0: asa(1), 10: {**asa(0.9), "pescoco": (-22,), "cabeca": (12,), "mandibula": (34,), "root_y": 0.3}, 15: {**asa(0.8, 8), "pescoco": (40,), "pescoco2": (22,), "cabeca": (-30,), "root_y": -0.5}, 30: asa(1)}, impacto=15)
    c.clipe("damage", 14, {0: asa(1), 4: {**asa(0.7, 20), "corpo": (-3, 4, 3), "pescoco": (-16, 14), "cabeca": (-8, 12), "mandibula": (28,), "root_y": 0.25}, 14: asa(1)})
    ofega = lambda a: {**asa(0.55, -14, -6), "root_z": -0.35, "pata_fe": (-16,), "pata_fd": (-16,), "pata_te": (16,), "pata_td": (16,), "pescoco": (34 + a,), "pescoco2": (18,), "cabeca": (-16,), "mandibula": (14 + 2 * a,)}
    c.clipe("ofegante", 40, {0: ofega(0), 20: ofega(6), 40: ofega(0)}, laco=True)               # ancião: cansa depois do voo
    cai = {**asa(0.8), "root": (0, 0, 84), "root_z": 1.5, "umero_d": (-60, -70, 10), "umero_e": (-40, 50, 30), "pescoco": (30,), "pescoco2": (16,), "cabeca": (10,), "mandibula": (22,), "pata_fe": (-22,), "pata_fd": (18,), "pata_te": (22,), "pata_td": (-14,), "cauda": (0, 14)}
    c.clipe("death", 60, {0: asa(1), 12: {**asa(0.2, 46, 16), "pescoco": (-24,), "cabeca": (-10,), "mandibula": (40,)}, 26: {**asa(0.5), **baixo, "root_z": -0.6, "pescoco": (40,)}, 42: cai, 48: {**cai, "root": (0, 0, 78)}, 60: cai})


# ------------------------------------------------------------------------------------------------ tiranossauro
def esp_tiranossauro():
    b = D.Bicho("tiranossauro", 0.11)
    b.mat("couro", "#8a5a36", "pelo", "#744a2b"); b.mat("dorso", "#4b2f20", "pelo", "#3a2418"); b.mat("claro", "#dcc196", "pelo", "#c5a97e"); b.mat("listra", "#5e2f1d")
    b.mat("garra", "#efe5cb"); b.mat("dente", "#faf4e2"); b.mat("olho", "#ffb02e"); b.mat("preto", "#15110d"); b.mat("boca", "#8d2430"); b.mat("lingua", "#c9565f")
    b.osso("corpo", "root", (0, 0.5, 4.3))                                              # gira no quadril: a cauda equilibra a cabeça
    for y, w, h, z in ((-2.3, 1.9, 2.0, 5.05), (-1.4, 2.4, 2.6, 4.85), (-0.3, 2.7, 2.9, 4.7), (0.8, 2.6, 2.7, 4.65), (1.7, 2.0, 2.1, 4.7)):
        b.caixa("corpo", (0, y, z), (w, 1.25, h), "couro")
        b.caixa("corpo", (0, y, z + h / 2 + 0.04), (w * 0.58, 1.2, 0.2), "dorso")
        b.caixa("corpo", (0, y, z - h / 2 + 0.1), (w * 0.72, 1.28, 0.34), "claro")
    for k in range(5):
        b.caixa("corpo", (0, -2.0 + 0.85 * k, 6.2 - 0.05 * k), (0.4, 0.46, 0.3), "listra")
        for s in (1, -1):
            b.caixa("corpo", (s * (1.12 + 0.12 * (2 - abs(k - 2))), -1.9 + 0.8 * k, 5.35), (0.14, 0.32, 1.0), "listra")
    for nome, x in (("perna_e", 1.2), ("perna_d", -1.2)):                                # coxa enorme, canela fina, três dedos
        b.osso(nome, "corpo", (x, 0.5, 4.1))
        b.caixa(nome, (x, 0.45, 3.45), (1.25, 1.9, 1.9), "couro"); b.caixa(nome, (x, 0.5, 2.4), (1.0, 1.3, 0.8), "couro")
        b.caixa(nome, (x, 0.65, 1.3), (0.72, 0.8, 1.9), "dorso")
        b.caixa(nome, (x, 0.1, 0.3), (1.05, 1.5, 0.44), "dorso")
        for k in (-1, 0, 1):
            b.caixa(nome, (x + 0.38 * k, -0.75, 0.22), (0.3, 0.7, 0.34), "couro"); b.caixa(nome, (x + 0.38 * k, -1.2, 0.15), (0.18, 0.34, 0.24), "garra")
    for lado, s in LADOS:                                                                # bracinhos
        b.osso("ombro_" + lado, "corpo", (s * 0.95, -2.3, 4.3))
        b.caixa("ombro_" + lado, (s * 1.0, -2.45, 4.0), (0.36, 0.42, 0.75), "couro")
        b.osso("garra_" + lado, "ombro_" + lado, (s * 1.0, -2.5, 3.7))
        b.caixa("garra_" + lado, (s * 1.0, -2.8, 3.62), (0.3, 0.66, 0.28), "couro")
        for k in (-1, 1):
            b.caixa("garra_" + lado, (s * 1.0 + 0.1 * k, -3.2, 3.55), (0.11, 0.28, 0.16), "garra")
    b.osso("pescoco", "corpo", (0, -2.6, 5.4))
    b.caixa("pescoco", (0, -2.95, 5.75), (1.7, 1.2, 1.6), "couro"); b.caixa("pescoco", (0, -3.3, 6.35), (1.56, 1.1, 1.2), "couro")
    b.caixa("pescoco", (0, -3.55, 5.55), (1.1, 0.3, 1.3), "claro"); b.caixa("pescoco", (0, -2.85, 6.75), (0.8, 1.1, 0.3), "dorso")
    b.osso("cabeca", "pescoco", (0, -3.5, 6.7))
    b.caixa("cabeca", (0, -4.0, 7.15), (1.95, 1.5, 1.4), "couro"); b.caixa("cabeca", (0, -5.1, 7.0), (1.55, 1.2, 1.1), "couro"); b.caixa("cabeca", (0, -6.0, 6.9), (1.32, 0.9, 0.95), "couro")
    b.caixa("cabeca", (0, -4.1, 7.88), (1.2, 1.3, 0.18), "dorso"); b.caixa("cabeca", (0, -5.4, 7.52), (0.7, 1.7, 0.18), "dorso"); b.caixa("cabeca", (0, -5.3, 6.42), (1.2, 2.2, 0.06), "boca")
    for s in (1, -1):
        b.caixa("cabeca", (s * 0.8, -4.55, 7.8), (0.42, 0.8, 0.32), "listra")                 # crista acima do olho
        b.caixa("cabeca", (s * 0.985, -4.5, 7.4), (0.06, 0.46, 0.36), "preto"); b.caixa("cabeca", (s * 1.02, -4.56, 7.4), (0.05, 0.26, 0.26), "olho")
        b.caixa("cabeca", (s * 0.4, -6.46, 7.15), (0.2, 0.08, 0.18), "preto")
        for k in range(5):
            b.caixa("cabeca", (s * 0.58, -6.25 + 0.44 * k, 6.27), (0.18, 0.22, 0.5 if k % 2 else 0.36), "dente")
    for x in (-0.3, 0.0, 0.3):
        b.caixa("cabeca", (x, -6.36, 6.28), (0.18, 0.16, 0.36), "dente")
    b.osso("mandibula", "cabeca", (0, -3.9, 6.45))
    b.caixa("mandibula", (0, -4.3, 6.2), (1.6, 1.0, 0.5), "couro"); b.caixa("mandibula", (0, -5.4, 6.0), (1.16, 1.6, 0.4), "claro"); b.caixa("mandibula", (0, -5.3, 6.22), (0.6, 1.5, 0.1), "lingua")
    for s in (1, -1):
        for k in range(4):
            b.caixa("mandibula", (s * 0.42, -6.05 + 0.44 * k, 6.3), (0.15, 0.18, 0.32), "dente")
    F.cauda(b, 2.2, 4.75, ((1.9, 0.25), (1.8, 0.3), (1.7, 0.3)), 1.5, "couro", "listra")
    return b


def clipes_tiranossauro(c):
    pe = lambda a, b=None: {"perna_e": (a,), "perna_d": (-a if b is None else b,)}
    cd = lambda a, h=0: {"cauda": (h, a), "cauda2": (h * 0.5, a * 0.9), "cauda3": (0, a * 0.8)}
    mao = lambda a: {"ombro_e": (a,), "ombro_d": (a,), "garra_e": (-a * 0.7,), "garra_d": (-a * 0.7,)}
    c.clipe("idle", 64, {0: cd(-12), 16: {"corpo": (2,), "cabeca": (4, 12), "root_z": 0.05, **cd(3), **mao(-10)}, 32: {"mandibula": (14,), **cd(12)}, 48: {"corpo": (2,), "cabeca": (4, -14), "root_z": 0.05, **cd(-3), **mao(-10)}, 64: cd(-12)}, laco=True)
    passo = lambda f: {**pe(24 * f), "corpo": (2, 3 * f, 3 * f), "pescoco": (3, -4 * f), "cabeca": (0, 0, -2 * f), **cd(-14 * f), **mao(8 * f)}
    c.clipe("walk", 34, {0: passo(1), 8: {"root_z": 0.12, "pescoco": (-3,)}, 17: passo(-1), 25: {"root_z": 0.12, "pescoco": (-3,)}, 34: passo(1)}, laco=True)
    corre = lambda f, z: {**pe(40 * f), "corpo": (12, 3 * f, 2 * f), "pescoco": (4,), "cabeca": (-16,), "mandibula": (26,), "root_z": z, **cd(-10 * f, -10), **mao(-24)}
    c.clipe("run", 16, {0: corre(1, 0), 4: corre(0, 0.32), 8: corre(-1, 0), 12: corre(0, 0.32), 16: corre(1, 0)}, laco=True)
    # MORDIDA: recolhe a cabeça de lado, escancara e fecha a boca na altura do jogador
    arma = {"corpo": (-12, 8), "pescoco": (-22, 14), "cabeca": (10, 8, 10), "mandibula": (42,), "root_y": 0.5, **pe(-8, 10), **cd(-14, 6), **mao(14)}
    c.clipe("mordida", 36, {0: {}, 11: arma, 15: {**arma, "mandibula": (48,), "corpo": (-14, 9)}, 20: {"corpo": (30, 0), "pescoco": (40,), "cabeca": (-22,), "mandibula": (0,), "root_y": -0.7, **pe(-26, 6), **cd(6, -18), **mao(-20)},
                            25: {"corpo": (27, -5), "pescoco": (38, -14), "cabeca": (-20, -10, -12), "root_y": -0.6, **pe(-24, 6), **cd(12, -16)}, 36: {}}, impacto=20)
    # GIRO DE CAUDA: arma para um lado e dá a volta inteira
    c.clipe("giro", 48, {0: {}, 12: {"corpo": (6, -34, -4), "pescoco": (0, 24), **cd(-28, -4), **pe(10), "root_z": -0.15}, 19: {"corpo": (8, -40, -5), "pescoco": (0, 28), **cd(-32, -4), **pe(12), "root_z": -0.2},
                         25: {"corpo": (8, 80, 6), "pescoco": (4, -20), **cd(34, -8), **pe(-14)}, 30: {"corpo": (8, 200, 6), "pescoco": (4, -24), **cd(38, -8), **pe(12)}, 36: {"corpo": (4, 310, 3), **cd(22, -4), **pe(-8)}, 48: {"corpo": (0, 360)}}, impacto=27)
    # INVESTIDA: abaixa a cabeça e raspa o pé
    mira = {"corpo": (14,), "pescoco": (10,), "cabeca": (-18,), "root_y": 0.5, **cd(0, -14), **mao(-20)}
    c.clipe("investida", 30, {0: {}, 7: mira, 12: {**mira, "perna_d": (26,)}, 16: {**mira, "perna_d": (-18,), "mandibula": (20,)}, 21: {**mira, "perna_d": (26,)}, 25: {**mira, "mandibula": (36,)}, 30: {**mira, "root_y": -0.3, "mandibula": (30,), **pe(-20, 16)}}, impacto=30)
    ruge = lambda a: {"corpo": (-6, a), "pescoco": (4, a), "cabeca": (-16, a, a), "mandibula": (46,), "root_y": -0.3, **cd(-2 * a, 10), **mao(-34), **pe(-10, 10)}
    c.clipe("rugido", 58, {0: {}, 12: {"corpo": (10,), "pescoco": (20,), "cabeca": (18,), "root_z": -0.2, **cd(12)}, 22: {"corpo": (12,), "pescoco": (24,), "cabeca": (20,), "root_z": -0.25, **cd(16)}, 29: ruge(0), 34: ruge(7), 39: ruge(-7), 44: ruge(6), 58: {}}, impacto=29)
    c.clipe("attack", 26, {0: {}, 9: {"corpo": (-8,), "pescoco": (-16,), "mandibula": (38,), "root_y": 0.3}, 14: {"corpo": (22,), "pescoco": (34,), "cabeca": (-16,), "root_y": -0.5, **pe(-16, 4)}, 26: {}}, impacto=14)
    c.clipe("damage", 14, {0: {}, 4: {"corpo": (-8, 5, 3), "pescoco": (-14, 14), "cabeca": (-8, 8), "mandibula": (30,), "root_y": 0.25, **mao(-20)}, 14: {}})
    ofega = lambda a: {"corpo": (14 + a,), "pescoco": (20,), "cabeca": (-8,), "mandibula": (18 + 2 * a,), "root_z": -0.2, **cd(0, -12), **pe(-10, 8)}
    c.clipe("ofegante", 36, {0: ofega(0), 18: ofega(5), 36: ofega(0)}, laco=True)
    cai = {"root": (0, 0, 86), "root_z": 1.3, "pescoco": (10,), "cabeca": (6,), "mandibula": (28,), "perna_e": (-30,), "perna_d": (16,), **cd(12), **mao(-20)}
    c.clipe("death", 56, {0: {}, 10: {"corpo": (-14,), "pescoco": (-18,), "cabeca": (-14,), "mandibula": (44,)}, 24: {"corpo": (16,), "pescoco": (18,), "root_z": -0.3, **pe(-24, 20), "root": (0, 0, 10)}, 38: cai, 44: {**cai, "root": (0, 0, 80)}, 56: cai})


F.ASSENTA = True
F.FERAS = {"dragao_milenar": (esp_dragao_milenar, clipes_dragao_milenar, 7.8), "tiranossauro": (esp_tiranossauro, clipes_tiranossauro, 7.6)}
F.GOLPES = {"dragao_milenar": [("anda", "walk", 0), ("corre", "run", 0), ("arma", "cauda", 19), ("cauda", "cauda", 26), ("bate asas", "mergulho", 15), ("no alto", "mergulho", 31), ("pousa", "mergulho", 39), ("ergue", "rajada", 22),
                               ("rajada", "rajada", 28), ("rugido", "rugido", 38), ("ofegante", "ofegante", 20), ("queda", "death", 60)],
            "tiranossauro": [("anda", "walk", 0), ("corre", "run", 0), ("arma", "mordida", 15), ("mordida", "mordida", 20), ("arma giro", "giro", 19), ("giro", "giro", 27), ("raspa", "investida", 21), ("puxa ar", "rugido", 22),
                             ("rugido", "rugido", 34), ("ofegante", "ofegante", 18), ("dor", "damage", 4), ("queda", "death", 56)]}

if __name__ == "__main__":
    F.principal()
