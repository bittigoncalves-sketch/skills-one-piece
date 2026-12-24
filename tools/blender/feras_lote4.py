"""FERAS DO LOTE 4 (24/12/2026): o pássaro gigante que levou o Luffy no bico até Orange Town (mangá cap. 8), chefe da mini ilha do ninho, e o
tricerátops de Little Garden (anime ep. 70: o Zoro encontra um), chefe da ilha de pedra.

    blender -b --python tools/blender/feras_lote4.py -- [--so=passaro_gigante] [--previa]

Mesmo molde e mesmas saídas de `feras_raras.py`. Na obra: um pássaro grande que prende o Luffy no bico; o nome "Pinky" vem de resumo do wiki.
INTERPRETAÇÃO nossa: o rosa (pelo nome), tamanho, crista, penas e golpes. Fontes: docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md §3.
As asas são `umero_*` + `ponta_*` (não `asa_*`): a dobra já está desenhada aqui e `articulacoes.gd` não corta de novo. As pernas (`perna_*`) ganham joelho lá.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import animais_dawn as D  # noqa: E402
import feras_raras as F  # noqa: E402


def esp_passaro_gigante():
    b = D.Bicho("passaro_gigante", 0.09)
    b.mat("pena", "#e8799c", "penas", "#c9557c"); b.mat("claro", "#f8dfe2", "penas", "#e9bfc8"); b.mat("escura", "#8e2f55", "penas", "#6d2142")
    b.mat("bico", "#f2b134"); b.mat("bico2", "#c97a1e"); b.mat("boca", "#7d1f26"); b.mat("lingua", "#d3606a")
    b.mat("olho", "#fff3c4"); b.mat("preto", "#1b1418"); b.mat("pe", "#d98a2b"); b.mat("garra", "#3a2a26")
    # corpo em gota: peito cheio, garupa fina
    b.osso("corpo", "root", (0, 0.2, 1.7))
    for y, w, h, z in ((-1.25, 1.5, 1.45, 2.55), (-0.7, 2.05, 1.95, 2.45), (0.1, 2.2, 2.05, 2.4), (0.9, 1.85, 1.65, 2.45), (1.55, 1.3, 1.15, 2.5)):
        b.caixa("corpo", (0, y, z), (w, 0.85, h), "pena")
        b.caixa("corpo", (0, y, z - h / 2 + 0.1), (w * 0.72, 0.87, 0.34), "claro")
    b.caixa("corpo", (0, -1.7, 2.4), (1.05, 0.14, 1.05), "claro")
    for k, (y, w) in enumerate(((-0.9, 1.3), (-0.2, 1.5), (0.5, 1.4), (1.15, 1.0))):        # escamas de pena no dorso
        b.caixa("corpo", (0, y, 3.44 - 0.09 * k), (w, 0.5, 0.12), "escura")
    # pernas: coxa emplumada, canela, dedos com garra
    for nome, x in (("perna_e", 0.58), ("perna_d", -0.58)):
        b.osso(nome, "corpo", (x, 0.25, 1.62))
        b.caixa(nome, (x, 0.25, 1.36), (0.74, 0.86, 0.72), "pena")
        b.caixa(nome, (x, 0.25, 0.98), (0.5, 0.56, 0.24), "claro")
        b.caixa(nome, (x, 0.25, 0.5), (0.3, 0.32, 0.92), "pe")
        for z in (0.36, 0.6, 0.84):
            b.caixa(nome, (x, 0.25, z), (0.35, 0.37, 0.07), "bico2")
        for dx in (-0.27, 0.0, 0.27):
            b.caixa(nome, (x + dx, -0.17, 0.1), (0.2, 0.74, 0.2), "pe")
            b.caixa(nome, (x + dx, -0.62, 0.08), (0.13, 0.24, 0.15), "garra")
        b.caixa(nome, (x, 0.62, 0.1), (0.2, 0.5, 0.2), "pe"); b.caixa(nome, (x, 0.93, 0.08), (0.12, 0.2, 0.14), "garra")
    # pescoço em dois ossos e cabeça com o bico enorme
    b.osso("pescoco", "corpo", (0, -1.2, 2.95))
    b.caixa("pescoco", (0, -1.5, 3.2), (1.15, 0.95, 0.8), "pena"); b.caixa("pescoco", (0, -1.72, 3.6), (0.98, 0.86, 0.6), "pena")
    b.caixa("pescoco", (0, -1.98, 3.1), (0.8, 0.12, 0.75), "claro")
    b.caixa("pescoco", (0, -1.76, 3.42), (1.22, 1.05, 0.16), "claro")                            # colar
    b.osso("cabeca", "pescoco", (0, -1.75, 3.8))
    b.caixa("cabeca", (0, -1.95, 4.15), (1.24, 1.2, 0.98), "pena"); b.caixa("cabeca", (0, -1.95, 4.68), (0.92, 0.9, 0.14), "pena")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.6, -2.12, 4.22), (0.1, 0.56, 0.5), "claro")
        b.caixa("cabeca", (sx * 0.655, -2.16, 4.24), (0.06, 0.36, 0.34), "olho")
        b.caixa("cabeca", (sx * 0.69, -2.22, 4.24), (0.04, 0.17, 0.22), "preto")
        b.caixa("cabeca", (sx * 0.66, -2.14, 4.47), (0.12, 0.56, 0.11), "escura")              # sobrancelha
    for y, z, h, c in ((-2.1, 5.0, 0.62, -0.0), (-1.75, 5.02, 0.72, 0.0), (-1.4, 4.86, 0.6, 0.0)):   # crista em três penas
        b.caixa("cabeca", (0, y, z), (0.2, 0.26, h), "escura"); b.caixa("cabeca", (0, y + 0.1, z + h / 2 - 0.02), (0.26, 0.32, 0.2), "bico")
    b.caixa("cabeca", (0, -2.85, 4.12), (0.86, 0.75, 0.5), "bico"); b.caixa("cabeca", (0, -3.45, 4.1), (0.7, 0.6, 0.42), "bico")
    b.caixa("cabeca", (0, -3.88, 4.02), (0.5, 0.36, 0.42), "bico"); b.caixa("cabeca", (0, -4.0, 3.78), (0.32, 0.24, 0.28), "bico2")
    b.caixa("cabeca", (0, -3.1, 3.86), (0.6, 1.2, 0.05), "boca")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.4, -2.75, 4.25), (0.1, 0.2, 0.1), "bico2")
    b.osso("mandibula", "cabeca", (0, -2.45, 3.82))
    b.caixa("mandibula", (0, -2.85, 3.72), (0.74, 0.8, 0.22), "bico2"); b.caixa("mandibula", (0, -3.42, 3.73), (0.54, 0.6, 0.18), "bico2")
    b.caixa("mandibula", (0, -3.05, 3.845), (0.36, 0.9, 0.05), "lingua")
    # asas abertas no repouso: 12 m de ponta a ponta
    for lado, s in (("e", 1), ("d", -1)):
        b.osso("umero_" + lado, "corpo", (s * 0.95, -0.95, 3.0))
        b.caixa("umero_" + lado, (s * 2.1, -0.85, 3.0), (2.4, 0.5, 0.34), "pena")
        b.caixa("umero_" + lado, (s * 2.05, -0.2, 3.0), (2.3, 0.95, 0.2), "claro")
        for k in range(4):
            b.caixa("umero_" + lado, (s * (1.2 + 0.6 * k), 0.5 + 0.06 * (k % 2), 2.97 - 0.02 * (k % 2)), (0.56, 0.9 + 0.12 * k, 0.12), "escura")
        b.osso("ponta_" + lado, "umero_" + lado, (s * 3.25, -0.9, 3.0))
        b.caixa("ponta_" + lado, (s * 4.2, -0.8, 3.0), (2.0, 0.42, 0.28), "pena")
        b.caixa("ponta_" + lado, (s * 4.1, -0.25, 3.0), (1.8, 0.8, 0.16), "claro")
        for k in range(5):                                                                       # rêmiges: a de fora é a mais fina e avança
            b.caixa("ponta_" + lado, (s * (3.5 + 0.5 * k), 0.42 - 0.13 * k, 2.98 - 0.02 * (k % 2)), (0.45, 1.35 - 0.12 * k, 0.1), "escura")
        b.caixa("ponta_" + lado, (s * 5.65, -0.62, 3.0), (0.9, 0.3, 0.12), "escura")
    # cauda em leque
    b.osso("cauda", "corpo", (0, 1.8, 2.65))
    for dx, comp, m in ((0, 1.9, "escura"), (0.42, 1.65, "pena"), (-0.42, 1.65, "pena"), (0.82, 1.3, "escura"), (-0.82, 1.3, "escura")):
        b.caixa("cauda", (dx, 1.8 + comp / 2, 2.62 - abs(dx) * 0.08), (0.4, comp, 0.13), m)
        b.caixa("cauda", (dx, 1.8 + comp - 0.12, 2.62 - abs(dx) * 0.08), (0.42, 0.24, 0.15), "claro")
    return b


def clipes_passaro_gigante(c):
    # asa: `f` 1 = fechada junto ao corpo (pena para baixo, ponta para trás), 0 = aberta; `u` = batida do úmero (+ sobe), `p` = da ponta
    def asa(f, u=0.0, p=0.0, tras=0.0):
        r = {}
        for lado, s in (("e", 1), ("d", -1)):
            r["umero_" + lado] = (-78 * f, s * (80 * f + tras), s * u)
            r["ponta_" + lado] = (0, s * 7 * f, s * p)
        return r
    pe = lambda a: {"perna_e": (a,), "perna_d": (-a,)}
    c.clipe("idle", 64, {0: asa(1), 14: {**asa(0.97), "cabeca": (4, 22), "pescoco": (-3,), "root_z": 0.03, "cauda": (-6,)}, 30: {**asa(1), "cabeca": (-4, -18, 8)},
                         42: {**asa(0.86, 8), "corpo": (-3,), "cauda": (10,)}, 48: {**asa(0.97), "mandibula": (14,)}, 64: asa(1)}, laco=True)
    c.clipe("walk", 28, {0: {**asa(1), **pe(28), "corpo": (0, 0, 4), "pescoco": (10,), "cabeca": (-8,)}, 7: {**asa(0.98), "root_z": 0.08, "pescoco": (-8,), "cabeca": (8,)},
                         14: {**asa(1), **pe(-28), "corpo": (0, 0, -4), "pescoco": (10,), "cabeca": (-8,)}, 21: {**asa(0.98), "root_z": 0.08, "pescoco": (-8,), "cabeca": (8,)},
                         28: {**asa(1), **pe(28), "corpo": (0, 0, 4), "pescoco": (10,), "cabeca": (-8,)}}, laco=True)
    corre = lambda f, u: {**asa(0.45, u, u * 0.5), **pe(44 * f), "corpo": (8, 0, 3 * f), "pescoco": (14,), "cabeca": (-18,), "cauda": (-10,)}
    c.clipe("run", 16, {0: corre(1, 26), 4: {**corre(0, -6), "root_z": 0.28}, 8: corre(-1, 26), 12: {**corre(0, -6), "root_z": 0.28}, 16: corre(1, 26)}, laco=True)
    # BICADA: recolhe o pescoço, abre o bico e fecha no chão
    c.clipe("bicada", 30, {0: asa(1), 10: {**asa(0.7, 14), "corpo": (-14,), "pescoco": (-28,), "cabeca": (10,), "mandibula": (34,), "root_y": 0.5},
                           14: {**asa(0.6, 18), "corpo": (-16,), "pescoco": (-32,), "cabeca": (12,), "mandibula": (40,), "root_y": 0.55},
                           18: {**asa(0.5, 26), "corpo": (24,), "pescoco": (42,), "cabeca": (14,), "mandibula": (0,), "root_y": -0.7, "cauda": (-18,)},
                           23: {**asa(0.8, 10), "corpo": (16,), "pescoco": (26,), "cabeca": (4,), "root_y": -0.5}, 30: asa(1)}, impacto=18)
    # VENDAVAL: ergue-se com as asas no alto e as fecha para a frente duas vezes
    alto = {**asa(0, 58, 24, -8), "corpo": (-20,), "pescoco": (4,), "cabeca": (14,), "root_z": 0.1, "cauda": (18,)}
    varre = {**asa(0, -22, -14, -46), "corpo": (6,), "pescoco": (-8,), "cabeca": (2,), "mandibula": (30,), "cauda": (-12,)}
    c.clipe("vendaval", 28, {0: asa(1), 9: {**asa(0.2, 34), "corpo": (-10,)}, 17: alto, 23: {**alto, "root_z": 0.25}, 28: varre}, impacto=28)
    c.clipe("batidas", 32, {0: varre, 9: alto, 14: varre, 18: {**varre, "corpo": (2,)}, 32: asa(1)})
    # RASANTE: agacha, bate as asas e passa rente ao chão; só o desenho sobe, a área de acerto fica ao alcance
    baixo = {"corpo": (14,), "root_z": -0.45, "perna_e": (26,), "perna_d": (26,)}
    c.clipe("decola", 32, {0: asa(1), 9: {**asa(0.3, 40), **baixo}, 17: {**asa(0, 60, 20), **baixo, "root_y": 0.4}, 25: {**asa(0, 64, 24), **baixo, "root_y": 0.6, "mandibula": (20,)},
                           32: {**asa(0, -26, -14), "corpo": (22,), "pescoco": (16,), "cabeca": (-24,), "root_z": 0.5, "perna_e": (-50,), "perna_d": (-50,)}}, impacto=32)
    voa = lambda u, p, z: {**asa(0, u, p, 10), "corpo": (26,), "pescoco": (18,), "cabeca": (-34,), "mandibula": (24,), "perna_e": (-62,), "perna_d": (-62,), "cauda": (-14,), "root_z": z}
    c.clipe("rasante", 16, {0: voa(-26, -14, 0.5), 4: voa(8, -20, 0.62), 8: voa(38, 16, 0.55), 12: voa(4, 18, 0.62), 16: voa(-26, -14, 0.5)}, laco=True)
    # cansado depois do rasante: asas caídas e abertas no chão, bico aberto
    ofega = lambda a, m: {**asa(0.5, -20, -6), "corpo": (10 + a,), "pescoco": (24 + a,), "cabeca": (6,), "mandibula": (m,), "root_z": -0.2, "perna_e": (12,), "perna_d": (-8,)}
    c.clipe("ofegante", 32, {0: ofega(0, 24), 8: ofega(5, 12), 16: ofega(0, 26), 24: ofega(5, 12), 32: ofega(0, 24)}, laco=True)
    c.clipe("attack", 26, {0: asa(1), 9: {**asa(0.8, 10), "pescoco": (-26,), "cabeca": (10,), "mandibula": (34,)}, 14: {**asa(0.7, 14), "corpo": (18,), "pescoco": (36,), "root_y": -0.5}, 26: asa(1)}, impacto=14)
    c.clipe("damage", 12, {0: asa(1), 3: {**asa(0.5, 34, 10), "corpo": (-12, 5), "pescoco": (-18,), "cabeca": (-10, 14), "mandibula": (32,), "root_y": 0.25}, 12: asa(1)})
    tomba = {"root": (0, 0, 88), "root_z": 0.95, "pescoco": (24,), "cabeca": (20,), "mandibula": (22,), "perna_e": (-24,), "perna_d": (30,)}
    fim = {**asa(0.75), "umero_d": (-60, -58, 6), "umero_e": (-50, 50, 26)}
    c.clipe("death", 50, {0: asa(1), 9: {**asa(0, 52, 20), "corpo": (-18,), "pescoco": (-24,), "mandibula": (40,), "root_z": 0.3}, 18: {**asa(0, 10, -10), "corpo": (-6,), "root": (0, 0, 20)},
                          32: {**fim, **tomba}, 38: {**fim, **tomba, "root": (0, 0, 82)}, 50: {**fim, **tomba}})


# ------------------------------------------------------------------------------------------------ tricerátops
def esp_triceratops():
    b = D.Bicho("triceratops", 0.1)
    b.mat("couro", "#7d8a5a", "pelo", "#66734a"); b.mat("dorso", "#4f5a3c", "pelo", "#3d472f"); b.mat("claro", "#cdbf94", "pelo", "#b5a67c")
    b.mat("gola", "#b5573a", "pelo", "#94432c"); b.mat("mancha", "#efc25a"); b.mat("chifre", "#ece2c8"); b.mat("ponta", "#8d8068")
    b.mat("olho", "#ffcf3a"); b.mat("preto", "#17140f"); b.mat("bico", "#5b5340"); b.mat("boca", "#7d1f26")
    b.osso("corpo", "root", (0, 0.9, 2.5))
    for y, w, h, z in ((-1.7, 2.5, 2.1, 2.55), (-0.7, 3.0, 2.6, 2.7), (0.5, 3.2, 2.8, 2.8), (1.6, 2.9, 2.5, 2.7), (2.5, 2.2, 1.9, 2.55)):
        b.caixa("corpo", (0, y, z), (w, 1.25, h), "couro")
        b.caixa("corpo", (0, y, z + h / 2 + 0.05), (w * 0.62, 1.2, 0.18), "dorso")
        b.caixa("corpo", (0, y, z - h / 2 + 0.08), (w * 0.78, 1.27, 0.24), "claro")
    for k in range(6):                                                                           # placas do dorso, escalonadas
        for sx in (1, -1):
            b.caixa("corpo", (sx * 0.62, -1.3 + 0.72 * k, 4.2 - 0.05 * abs(k - 2.5) ** 2), (0.34, 0.4, 0.26), "ponta")
            b.caixa("corpo", (sx * 1.56, -0.7 + 0.6 * k, 3.35 - 0.09 * abs(k - 2)), (0.12, 0.34, 0.5), "dorso")
    F.patas(b, {"pata_fe": (0.98, -1.35), "pata_fd": (-0.98, -1.35), "pata_te": (0.95, 2.0), "pata_td": (-0.95, 2.0)}, 1.75, 0.92, "couro", "dorso", garra="ponta")
    # cabeça: gola óssea, dois chifres longos na testa e um no focinho, bico de papagaio
    b.osso("pescoco", "corpo", (0, -2.1, 2.7))
    b.caixa("pescoco", (0, -2.45, 2.72), (1.8, 0.95, 1.6), "couro")
    b.osso("cabeca", "pescoco", (0, -2.8, 2.8))
    for w, h, z, e in ((3.9, 1.5, 3.7, 0.24), (3.1, 2.5, 3.75, 0.28), (2.0, 3.0, 3.75, 0.32)):       # espessuras diferentes: no mesmo plano as faces brigam (preto)
        b.caixa("cabeca", (0, -2.78, z), (w, e, h), "gola")
    b.caixa("cabeca", (0, -2.97, 3.75), (2.3, 0.08, 1.9), "couro")
    for x, z in ((1.3, 4.05), (0.62, 4.72), (1.5, 3.4)):
        for sx in (1, -1):
            b.caixa("cabeca", (sx * x, -2.99, z), (0.36, 0.1, 0.36), "mancha")
    for x, z in ((0.0, 5.32), (0.72, 5.24), (1.32, 4.98), (1.78, 4.5), (2.05, 3.95), (2.05, 3.35)):      # espinhos na borda da gola
        for sx in ((1, -1) if x else (1,)):
            b.caixa("cabeca", (sx * x, -2.8, z), (0.32, 0.36, 0.34), "chifre")
    b.caixa("cabeca", (0, -3.4, 2.95), (1.6, 1.0, 1.35), "couro"); b.caixa("cabeca", (0, -4.1, 2.75), (1.2, 0.8, 0.98), "couro")
    b.caixa("cabeca", (0, -4.65, 2.62), (0.8, 0.5, 0.78), "bico"); b.caixa("cabeca", (0, -4.92, 2.4), (0.5, 0.24, 0.5), "bico")
    b.caixa("cabeca", (0, -4.2, 2.3), (0.86, 1.0, 0.06), "boca")
    b.caixa("cabeca", (0, -4.42, 3.32), (0.4, 0.44, 0.4), "chifre"); b.caixa("cabeca", (0, -4.52, 3.64), (0.26, 0.28, 0.34), "ponta")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.81, -3.55, 3.08), (0.06, 0.34, 0.26), "preto"); b.caixa("cabeca", (sx * 0.84, -3.58, 3.08), (0.04, 0.2, 0.18), "olho")
        b.caixa("cabeca", (sx * 0.8, -3.55, 3.3), (0.14, 0.52, 0.14), "dorso")
        b.caixa("cabeca", (sx * 0.8, -3.3, 2.5), (0.4, 0.5, 0.4), "gola")
        for k, e in enumerate((0.42, 0.37, 0.31, 0.24, 0.16)):                                      # chifre da testa curva para a frente e sobe
            b.caixa("cabeca", (sx * (0.52 + 0.05 * k), -3.65 - 0.44 * k, 3.72 + 0.2 * k), (e, 0.5, e), "chifre" if k < 3 else "ponta")
    b.osso("mandibula", "cabeca", (0, -3.5, 2.4))
    b.caixa("mandibula", (0, -4.05, 2.18), (0.92, 1.2, 0.26), "claro"); b.caixa("mandibula", (0, -4.68, 2.2), (0.5, 0.3, 0.26), "bico")
    F.cauda(b, 3.0, 2.7, ((1.0, 0.45), (1.0, 0.5), (0.9, 0.3)), 0.95, "couro", "dorso")
    return b


def clipes_triceratops(c):
    P = D._pernas
    cd = lambda a: {"cauda": (4, a), "cauda2": (0, a * 0.8), "cauda3": (0, a * 0.7)}
    c.clipe("idle", 68, {0: cd(-14), 17: {"pescoco": (4, 6), "corpo": (0.8,), "root_z": 0.04, **cd(4)}, 34: {"mandibula": (12,), **cd(14)}, 51: {"pescoco": (4, -7), "cabeca": (0, 0, 5), "root_z": 0.04, **cd(-4)}, 68: cd(-14)}, laco=True)
    c.clipe("walk", 34, {0: {**P(18, 1), "corpo": (0, 1.5, 1.5), "pescoco": (4,), **cd(12)}, 8: {"root_z": 0.07, "pescoco": (-1,)}, 17: {**P(18, -1), "corpo": (0, -1.5, -1.5), "pescoco": (4,), **cd(-12)},
                         26: {"root_z": 0.07, "pescoco": (-1,)}, 34: {**P(18, 1), "corpo": (0, 1.5, 1.5), "pescoco": (4,), **cd(12)}}, laco=True)
    gal = lambda f, z: {"pata_fe": (36 * f,), "pata_fd": (28 * f,), "pata_te": (-36 * f,), "pata_td": (-28 * f,), "corpo": (-3 * f,), "pescoco": (16,), "cabeca": (12,), "root_z": z, "cauda": (-14, 6 * f), "cauda2": (-4,)}
    c.clipe("run", 14, {0: gal(1, 0), 4: gal(0, 0.2), 7: gal(-1, 0), 11: gal(0, 0.2), 14: gal(1, 0)}, laco=True)
    # INVESTIDA: baixa os três chifres e raspa a pata no chão três vezes
    mira = {"pescoco": (16,), "cabeca": (12,), "corpo": (2,), "root_y": 0.45, "cauda": (-16,)}
    c.clipe("investida", 30, {0: {}, 7: mira, 11: {**mira, "pata_fd": (34,)}, 15: {**mira, "pata_fd": (-24,)}, 18: {**mira, "pata_fd": (34,)}, 21: {**mira, "pata_fd": (-24,)}, 25: {**mira, "pata_fd": (30,)}, 30: {**mira, "root_y": 0.65}}, impacto=30)
    # CHIFRADA: enfia por baixo e rasga da direita para a esquerda, subindo
    c.clipe("chifrada", 34, {0: {}, 10: {"pescoco": (14, -30), "cabeca": (14, -14, -14), "corpo": (3, -6), "root_y": 0.35, "pata_fe": (12,)}, 14: {"pescoco": (16, -34), "cabeca": (14, -16, -16), "corpo": (3, -7), "root_y": 0.4, "pata_fe": (12,)},
                             18: {"pescoco": (-6, 0), "cabeca": (-12, 0), "corpo": (-3,), "root_y": -0.6}, 22: {"pescoco": (-16, 30), "cabeca": (-16, 14, 14), "corpo": (-5, 6), "root_y": -0.5}, 34: {}}, impacto=18)
    # PISÃO: ergue-se nas patas de trás e desaba; o chão racha
    ergue = {"corpo": (-34,), "pata_te": (32,), "pata_td": (32,), "pata_fe": (-34,), "pata_fd": (-20,), "pescoco": (10,), "cabeca": (6,), "mandibula": (26,), "root_z": 0.15, "cauda": (26,)}
    c.clipe("pisao", 44, {0: {}, 8: {"corpo": (4,), "root_z": -0.2, "pata_fe": (10,), "pata_fd": (10,)}, 18: ergue, 24: {**ergue, "corpo": (-38,), "pata_fe": (-20,), "pata_fd": (-34,)}, 29: {"corpo": (5,), "root_z": -0.28, "pescoco": (10,), "cauda": (-10,)},
                          35: {"corpo": (2,), "root_z": -0.12}, 44: {}}, impacto=29)
    c.clipe("attack", 28, {0: {}, 9: {"pescoco": (18,), "root_y": 0.3}, 14: {"pescoco": (-22,), "cabeca": (-14,), "root_y": -0.5}, 28: {}}, impacto=14)
    c.clipe("damage", 14, {0: {}, 4: {"corpo": (-3, 4, 3), "pescoco": (-12, 12), "cabeca": (-8, 6), "mandibula": (26,), "root_y": 0.2}, 14: {}})
    tonto = lambda f: {"pescoco": (12, 14 * f), "cabeca": (6, 8 * f, 10 * f), "corpo": (0, 0, 2 * f), "mandibula": (16,), "pata_fe": (8 * f,)}
    c.clipe("atordoado", 40, {0: tonto(1), 20: tonto(-1), 40: tonto(1)}, laco=True)
    cai = {"root": (0, 0, 86), "root_z": 1.55, "pescoco": (14,), "cabeca": (8,), "mandibula": (24,), "pata_fe": (-20,), "pata_fd": (18,), "pata_te": (22,), "pata_td": (-14,), "cauda": (8, 14)}
    c.clipe("death", 54, {0: {}, 10: {"corpo": (-8,), "pescoco": (-20,), "mandibula": (36,)}, 22: {"corpo": (5,), "root_z": -0.3, "pata_fe": (-40,), "pata_fd": (-40,), "pescoco": (12,)}, 38: cai, 44: {**cai, "root": (0, 0, 80)}, 54: cai})


F.FERAS = {"passaro_gigante": (esp_passaro_gigante, clipes_passaro_gigante, 5.3), "triceratops": (esp_triceratops, clipes_triceratops, 6.0)}
F.GOLPES = {"passaro_gigante": [("corrida", "run", 0), ("arma", "bicada", 14), ("bicada", "bicada", 18), ("asas no alto", "vendaval", 23), ("vendaval", "batidas", 14), ("agacha", "decola", 17),
                                ("rasante", "rasante", 8), ("ofegante", "ofegante", 16), ("queda", "death", 50)],
            "triceratops": [("corrida", "run", 0), ("raspa", "investida", 11), ("arma", "chifrada", 14), ("chifrada", "chifrada", 22), ("ergue", "pisao", 24), ("queda", "death", 54)]}

if __name__ == "__main__":
    F.principal()
