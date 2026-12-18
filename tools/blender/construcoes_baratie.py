"""O RESTAURANTE-NAVIO BARATIE (7ª parada, arco do Don Krieg) — 10/12/2026. Caixas voxel; kit de `construcoes_orange_town.py`.

    blender -b --python tools/blender/construcoes_baratie.py [-- --previa]

Referências do Codex em art_src/references/baratie_codex/: o casco e as cores são da B1, as plataformas-nadadeiras da B3 (LEIA-ME).
Escala de jogo (a folha tem 110 m): casco de 60 m + cabeça, convés de 26 m de largura, duas plataformas de 22 × 28 m.

Coordenadas: X = leste do jogo, Y = NORTE do jogo (a cabeça de peixe aponta para o sul, −Y). Z = 0 é o FUNDO (−1,5 no mundo);
o topo do convés fica em DK (2,28 no mundo). O platô de terreno de `gerar_ilha_baratie.gd` mora escondido sob o convés.
"""
import math
import os
import sys

import bpy

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")) \
    if "__file__" in globals() else "/home/gabriel-bitti/dev/skills-one-piece"
os.environ["CONSTRUCOES_OT_NAO_EXECUTAR"] = "1"
exec(open(os.path.join(RAIZ, "tools", "blender", "construcoes_orange_town.py")).read(), globals())

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "baratie", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "baratie")
PALETA.update({
    "casco": ("madeira.png", (0.4, 0.17, 0.07, 1), 0.0),
    "casco2": ("madeira.png", (0.3, 0.11, 0.05, 1), 0.0),
    "convés": ("madeira.png", (0.62, 0.4, 0.2, 1), 0.0),
    "creme": ("", (0.9, 0.78, 0.52, 1), 0.0),
    "creme2": ("", (0.82, 0.68, 0.42, 1), 0.0),
    "azul_b": ("", (0.03, 0.12, 0.42, 1), 0.0),
    "vermelho_b": ("", (0.55, 0.03, 0.02, 1), 0.0),
    "branco_b": ("", (0.88, 0.87, 0.83, 1), 0.0),
    "preto_b": ("", (0.012, 0.012, 0.016, 1), 0.0),
    "amarelo_b": ("", (0.85, 0.52, 0.04, 1), 0.0),
    "porta_b": ("madeira.png", (0.05, 0.2, 0.08, 1), 0.0),
    "vidro_b": ("", (0.55, 0.36, 0.08, 1), 0.0),
})

DK = 3.78                          # topo do convés (Z do modelo)


def meia_largura(y):
    """Meia largura do casco ao longo do navio (y de −30, proa, a 30, popa)."""
    if y > 20.0:
        return 13.0 - 5.0 * min(1.0, (y - 20.0) / 10.0) ** 1.6
    if y < -22.0:
        return 13.0 - 2.5 * min(1.0, (-22.0 - y) / 8.0)
    return 13.0


def casco(m):
    y = -30.0
    while y < 30.0:
        w = meia_largura(y + 0.5)
        for z0, z1, enc, mat in ((0.0, 0.9, 3.4, "casco2"), (0.9, 1.8, 2.0, "casco"), (1.8, 2.7, 0.9, "casco2"), (2.7, 3.3, 0.2, "casco")):
            m.bloco(-w + enc, w - enc, y, y + 1.0, z0, z1, mat, col=False)
        m.bloco(-w - 0.15, w + 0.15, y, y + 1.0, 2.75, 3.05, "creme", col=False)
        m.bloco(-w - 0.2, w + 0.2, y, y + 1.0, 3.05, 3.3, "azul_b", col=False)
        m.bloco(-w, w, y, y + 1.0, 3.3, DK, "convés" if int(y) % 3 else "casco")
        y += 1.0
    for y in range(-24, 28, 6):                               # vigias
        for s in (-1, 1):
            x = s * (meia_largura(y) - 0.75)
            m.bloco(x - 0.2, x + 0.2, y - 0.55, y + 0.55, 1.95, 2.6, "ouro", col=False)
            m.bloco(x - 0.26, x + 0.26, y - 0.3, y + 0.3, 2.1, 2.45, "preto_b", col=False)


def guarda_corpo(m, pontos_, vaos=()):
    """Balaustrada baixa (com colisão) seguindo os pontos; `vaos` = funções (x, y) onde não há."""
    for a, b in zip(pontos_, pontos_[1:]):
        d = math.dist(a, b)
        for k in range(int(d)):
            t0, t1 = k / d, min(1.0, (k + 1) / d)
            x0, y0 = a[0] + (b[0] - a[0]) * t0, a[1] + (b[1] - a[1]) * t0
            x1, y1 = a[0] + (b[0] - a[0]) * t1, a[1] + (b[1] - a[1]) * t1
            xm, ym = (x0 + x1) / 2, (y0 + y1) / 2
            if any(v(xm, ym) for v in vaos):
                continue
            bx = (min(x0, x1) - 0.12, max(x0, x1) + 0.12)
            by = (min(y0, y1) - 0.12, max(y0, y1) + 0.12)
            m.bloco(*bx, *by, DK + 0.75, DK + 0.95, "madeira_escura", col=True)
            m.bloco(x0 - 0.12, x0 + 0.12, y0 - 0.12, y0 + 0.12, DK, DK + 0.8, "madeira", col=False)
            if k % 6 == 0:
                m.bloco(x0 - 0.18, x0 + 0.18, y0 - 0.18, y0 + 0.18, DK + 0.95, DK + 1.35, "lampada", col=False)


def conves(m):
    escada = lambda x, y: x > 0 and -19.0 < y < -14.0
    ponte = lambda x, y: abs(y) < 5.5
    lado = [(meia_largura(y) - 0.3, y) for y in range(-30, 31, 2)]
    guarda_corpo(m, lado, (escada, ponte))
    guarda_corpo(m, [(-x, y) for x, y in lado], (ponte,))
    guarda_corpo(m, [(-meia_largura(30) + 0.3, 29.7), (meia_largura(30) - 0.3, 29.7)])
    # escada de embarque a boreste: desce até o píer (0,6 no mundo = z 2,1)
    for i in range(7):
        z = DK - i * 0.28
        y = -15.0 - i * 0.7
        m.bloco(12.8, 16.4, y - 0.75, y, z - 0.5, z, "convés")
        m.bloco(16.3, 16.6, y - 0.75, y, z, z + 0.9, "madeira_escura", col=True)


def octogono(m, cx, z0, z1, mat, folga=0.0, col=True):
    for j in range(-14, 14):
        y = j + 0.5
        meia = 11.0 - max(0.0, abs(y) - 8.0)
        m.bloco(cx - meia - folga, cx + meia + folga, j - folga * (j == -14), j + 1 + folga * (j == 13), z0, z1, mat, col=col)


def plataformas(m):
    for s in (-1, 1):
        cx = s * 25.0
        octogono(m, cx, 2.9, 3.2, "vermelho_b", 0.35, col=False)
        octogono(m, cx, 3.2, 3.42, "creme", 0.25, col=False)
        octogono(m, cx, 3.3, DK, "convés")
        octogono(m, cx, 0.0, 2.9, "casco2", 0.15, col=False)    # saiote até a água (esconde o platô de terreno)
        m.bloco(min(s * 11.0, s * 15.0), max(s * 11.0, s * 15.0), -4.6, 4.6, 0.0, 3.3, "casco2", col=False)
        for k in range(48):                                   # o círculo branco do ringue
            a = k * math.pi / 24
            x, y = cx + math.cos(a) * 5.0, math.sin(a) * 5.0
            m.bloco(x - 0.35, x + 0.35, y - 0.35, y + 0.35, DK, DK + 0.02, "branco_b", col=False)
        for y in (-9.0, 9.0):
            m.bloco(cx - 9.5, cx + 9.5, y - 0.08, y + 0.08, DK, DK + 0.015, "madeira_escura", col=False)
        # braço articulado e passadiço
        m.bloco(min(s * 11.5, s * 14.5), max(s * 11.5, s * 14.5), -5.0, 5.0, 3.3, DK, "casco")
        for y in (-4.0, 4.0):
            m.bloco(min(s * 11.5, s * 15.0), max(s * 11.5, s * 15.0), y - 0.7, y + 0.7, 2.1, 3.3, "pedra", col=False)
            m.bloco(s * 12.8 - 0.4, s * 12.8 + 0.4, y - 0.9, y + 0.9, 2.4, 3.0, "grade_ferro_b", col=False)
        for dx in (-7.0, 7.0):                                # flutuadores
            for y in (-8.0, 8.0):
                m.bloco(cx + dx - 1.4, cx + dx + 1.4, y - 1.4, y + 1.4, 0.0, 2.9, "casco2", col=False)
        fora = [(cx - s * 11.0, 13.7), (cx + s * 7.8, 13.7), (cx + s * 10.7, 8.0), (cx + s * 10.7, -8.0), (cx + s * 7.8, -13.7), (cx - s * 11.0, -13.7)]
        guarda_corpo(m, fora)
        guarda_corpo(m, [(cx - s * 10.7, 13.5), (cx - s * 10.7, 5.5)])
        guarda_corpo(m, [(cx - s * 10.7, -5.5), (cx - s * 10.7, -13.5)])


def andar(m, w, y0, y1, z0, z1, mat="creme"):
    """Um andar do restaurante com os cantos chanfrados, friso, janelas em arco, toldos e o terraço de cima."""
    m.bloco(-w + 1.0, w - 1.0, y0, y1, z0, z1, mat)
    m.bloco(-w, w, y0 + 1.0, y1 - 1.0, z0, z1, mat)
    m.bloco(-w - 0.1, w + 0.1, y0 + 0.9, y1 - 0.9, z0, z0 + 0.35, "azul_b", col=False)
    m.bloco(-w + 0.9, w - 0.9, y0 - 0.1, y1 + 0.1, z0, z0 + 0.35, "azul_b", col=False)
    zj = z0 + 1.1
    alt = z1 - z0 - 2.2
    ys = [y0 + 2.8 + i * 3.2 for i in range(int((y1 - y0 - 4.0) / 3.2) + 1)]
    for s in (-1, 1):
        for y in ys:
            m.bloco(s * w - 0.14, s * w + 0.14, y - 0.75, y + 0.75, zj, zj + alt, "madeira_escura", col=False)
            m.bloco(s * w - 0.2, s * w + 0.2, y - 0.5, y + 0.5, zj + 0.2, zj + alt - 0.2, "vidro_b", col=False)
            m.bloco(s * w - 0.2, s * w + 0.2, y - 0.3, y + 0.3, zj + alt - 0.2, zj + alt + 0.1, "vidro_b", col=False)
            for k in range(6):                                # toldo listrado
                mm = "vermelho_b" if k % 2 == 0 else "branco_b"
                m.bloco(min(s * w, s * (w + 1.1)), max(s * w, s * (w + 1.1)), y - 0.96 + k * 0.32, y - 0.64 + k * 0.32, z1 - 0.75, z1 - 0.55, mm, col=False)
    for y, f in ((y0, -1), (y1, 1)):
        for x in (-w + 2.4, -w + 4.6, w - 4.6, w - 2.4):
            if abs(x) < 2.2:
                continue
            m.bloco(x - 0.7, x + 0.7, y - 0.14, y + 0.14, zj, zj + alt, "madeira_escura", col=False)
            m.bloco(x - 0.45, x + 0.45, y - 0.2, y + 0.2, zj + 0.2, zj + alt - 0.2, "vidro_b", col=False)
    # terraço: piso que avança e balaustrada (só visual; não se sobe)
    m.bloco(-w - 0.9, w + 0.9, y0 + 0.4, y1 - 0.4, z1, z1 + 0.3, "convés")
    m.bloco(-w + 0.4, w - 0.4, y0 - 0.9, y1 + 0.9, z1, z1 + 0.28, "convés")
    for s in (-1, 1):
        y = y0 + 0.5
        while y <= y1 - 0.5:
            m.bloco(s * (w + 0.75) - 0.09, s * (w + 0.75) + 0.09, y - 0.09, y + 0.09, z1 + 0.3, z1 + 1.1, "madeira", col=False)
            y += 1.1
        m.bloco(s * (w + 0.75) - 0.13, s * (w + 0.75) + 0.13, y0 + 0.4, y1 - 0.4, z1 + 1.05, z1 + 1.25, "madeira_escura", col=False)
    for y in (y0 - 0.75, y1 + 0.75):
        x = -w + 0.5
        while x <= w - 0.5:
            m.bloco(x - 0.09, x + 0.09, y - 0.09, y + 0.09, z1 + 0.28, z1 + 1.08, "madeira", col=False)
            x += 1.1
        m.bloco(-w + 0.4, w - 0.4, y - 0.13, y + 0.13, z1 + 1.03, z1 + 1.23, "madeira_escura", col=False)
    for s in (-1, 1):
        for y in (y0 + 0.5, y1 - 0.5):
            m.bloco(s * (w + 0.7) - 0.22, s * (w + 0.7) + 0.22, y - 0.22, y + 0.22, z1 + 1.25, z1 + 1.75, "lampada", col=False)


def restaurante(m):
    andar(m, 8.5, -6.0, 22.0, DK, 9.2)
    andar(m, 6.6, -3.0, 19.0, 9.5, 14.0)
    andar(m, 4.6, 1.0, 15.0, 14.3, 17.8)
    # a porta verde dupla, de frente para o convés de proa
    f = -6.0
    m.bloco(-2.1, 2.1, f - 0.2, f, DK, DK + 3.9, "madeira_escura", col=False)
    for s in (-1, 1):
        m.bloco(s * 0.9 - 0.8, s * 0.9 + 0.8, f - 0.28, f - 0.2, DK, DK + 3.4, "porta_b", col=False)
        m.bloco(s * 0.9 - 0.3, s * 0.9 + 0.3, f - 0.34, f - 0.28, DK + 2.1, DK + 2.7, "ouro", col=False)
        m.bloco(s * 2.6 - 0.25, s * 2.6 + 0.25, f - 0.4, f - 0.1, DK + 2.4, DK + 3.1, "lampada", col=False)
    for k in range(12):
        mm = "vermelho_b" if k % 2 == 0 else "branco_b"
        x = -2.7 + k * 0.45
        m.bloco(x, x + 0.45, f - 1.5, f, DK + 4.1, DK + 4.4, mm, col=False)
    # cúpula azul, garfo e faca cruzados e o chapéu de cozinheiro
    for i, (r, z) in enumerate(((4.0, 17.8), (3.4, 18.5), (2.5, 19.2))):
        disco(m, 0.0, r, z, z + 0.75, "azul_b", 0.8, col=False) if False else None
        m.bloco(-r, r, 8.0 - r * 0.7, 8.0 + r * 0.7, z, z + 0.7, "azul_b", col=False)
        m.bloco(-r * 0.7, r * 0.7, 8.0 - r, 8.0 + r, z, z + 0.7, "azul_b", col=False)
    m.bloco(-1.9, 1.9, 6.1, 9.9, 19.9, 22.9, "azul_b", col=False)
    for s in (-1, 1):
        linha_de_blocos(m, (-1.2 * s, 5.95, 20.3), (1.2 * s, 5.95, 22.4), 0.35, "ouro", 0.2)
    m.bloco(-2.1, 2.1, 5.9, 10.1, 22.9, 23.5, "branco_b", col=False)
    m.bloco(-1.8, 1.8, 6.2, 9.8, 23.5, 25.3, "branco_b", col=False)
    for dx, dy in ((-1.4, -1.4), (1.4, -1.4), (-1.4, 1.4), (1.4, 1.4), (0, 0), (0, -1.8), (0, 1.8), (-1.8, 0), (1.8, 0)):
        m.bloco(dx - 1.2, dx + 1.2, 8 + dy - 1.2, 8 + dy + 1.2, 25.0, 26.6 + 0.4 * (dx == 0 and dy == 0), "branco_b", col=False)
    # chaminés na popa, com a fumaça em blocos
    for s in (-1, 1):
        x = s * 3.2
        m.bloco(x - 1.2, x + 1.2, 23.6, 26.0, DK, 15.0, "vermelho_b")
        for z in (8.0, 12.0, 14.4):
            m.bloco(x - 1.35, x + 1.35, 23.45, 26.15, z, z + 0.6, "creme", col=False)
        for k in range(4):
            r = 0.7 + k * 0.28
            m.bloco(x - r + k * 0.5, x + r + k * 0.5, 24.8 - r + k * 0.7, 24.8 + r + k * 0.7, 15.4 + k * 1.2, 15.4 + k * 1.2 + r * 1.4, "branco_b", col=False)


def mastros(m):
    for s in (-1, 1):
        x = s * 10.4
        for y, alto in ((-3.0, 18.5), (19.0, 16.0)):
            m.bloco(x - 0.3, x + 0.3, y - 0.3, y + 0.3, DK, alto + 1.0, "madeira")
            for z, w in ((alto - 0.5, 3.4), (alto - 5.5, 2.8)):
                m.bloco(x - w, x + w, y - 0.18, y + 0.18, z, z + 0.3, "madeira_escura", col=False)
                n = int(w * 2 / 0.7)
                for k in range(n):
                    xx = x - w + 0.1 + k * (2 * w - 0.2) / n
                    mm = "amarelo_b" if k % 2 == 0 else "branco_b"
                    m.bloco(xx, xx + (2 * w - 0.2) / n, y - 0.24, y - 0.06, z - 2.2 - 0.18 * (k % 2), z, mm, col=False)
            bandeira(m, x, y, alto + 1.0, 2.0, "amarelo_b")


def cabeca_de_peixe(m):
    """A proa: queixo ao nível do convés, a boca aberta para o sul (dá para entrar nela) e o céu da boca com os olhos."""
    for i, (w, y0, y1) in enumerate(((9.0, -33.0, -30.0), (8.2, -36.0, -33.0), (6.8, -39.0, -36.0), (5.0, -41.0, -39.0))):
        m.bloco(-w, w, y0, y1, 0.9 + i * 0.25, 3.3, "creme" if i % 2 == 0 else "creme2", col=False)
        m.bloco(-w, w, y0, y1, 3.3, DK, "vermelho_b")                                       # língua / chão da boca
        for s in (-1, 1):                                                                   # lábio de baixo
            m.bloco(s * w - 0.45, s * w + 0.45, y0, y1, DK, DK + 0.55 + i * 0.12, "vermelho_b")
            m.bloco(s * w - 0.5, s * w + 0.5, y0, y1, 3.0, 3.35, "azul_b", col=False)
    m.bloco(-5.4, 5.4, -41.6, -40.6, DK, DK + 1.2, "vermelho_b")
    # bochechas
    for s in (-1, 1):
        m.bloco(min(s * 8.0, s * 10.4), max(s * 8.0, s * 10.4), -32.0, -29.0, DK, 10.6, "creme")
        m.bloco(s * 10.4 - 0.2, s * 10.4 + 0.2, -32.0, -29.0, DK, 10.6, "azul_b", col=False)
    # céu da boca: sobe e avança (maxilar de cima)
    for i, (w, y0, y1, z0, z1) in enumerate(((10.4, -32.0, -28.0, 10.0, 14.6), (9.0, -35.5, -32.0, 10.2, 14.4),
                                             (7.4, -38.5, -35.5, 11.0, 14.2), (5.4, -41.0, -38.5, 11.8, 14.0))):
        m.bloco(-w, w, y0, y1, z0 + 0.7, z1, "creme" if i % 2 == 0 else "creme2")
        m.bloco(-w - 0.1, w + 0.1, y0, y1, z0, z0 + 0.7, "vermelho_b", col=False)
        m.bloco(-w * 0.75, w * 0.75, y0, y1, z1, z1 + 0.7, "creme", col=False)
        m.bloco(-w * 0.4, w * 0.4, y0, y1, z1 + 0.7, z1 + 1.2, "creme2", col=False)
    for s in (-1, 1):                                                                       # olhos, saltados para fora
        x = s * 9.3
        m.bloco(x - 0.8, x + 0.8, -35.4, -32.2, 11.2, 14.8, "branco_b", col=False)
        m.bloco(x + s * 0.7 - 0.25, x + s * 0.7 + 0.25, -34.8, -33.0, 12.0, 14.0, "preto_b", col=False)
        m.bloco(min(s * 8.4, s * 10.2), max(s * 8.4, s * 10.2), -35.6, -32.0, 14.8, 15.4, "azul_b", col=False)
        for k in range(2):                                                                  # dentes
            xx = s * (2.0 + k * 2.4)
            m.bloco(xx - 0.5, xx + 0.5, -40.6, -39.8, 11.0, 11.9, "branco_b", col=False)
        for i, (y0, y1, z) in enumerate(((-35.0, -32.0, 7.4), (-37.5, -35.0, 6.0), (-39.0, -37.5, 5.0))):     # canto da boca
            w = (8.6, 7.2, 5.6)[i]
            m.bloco(s * w - 0.7, s * w + 0.7, y0, y1, DK, z, "creme")
            m.bloco(s * w - 0.8, s * w + 0.8, y0, y1, z, z + 0.5, "vermelho_b", col=False)
            m.bloco(min(s * w, s * (w + 1.0)), max(s * w, s * (w + 1.0)), -32.0, -31.0, DK + i * 1.9, DK + i * 1.9 + 1.4, "azul_b", col=False)  # guelra
    # a testa arredonda e liga a cabeça ao restaurante
    for w, y0, y1, z0, z1 in ((8.6, -31.0, -27.0, 14.6, 15.8), (6.4, -33.0, -27.5, 15.8, 16.6), (4.0, -32.0, -28.0, 16.6, 17.2)):
        m.bloco(-w, w, y0, y1, z0, z1, "creme", col=False)
        m.bloco(-w - 0.1, w + 0.1, y1 - 0.8, y1, z0, z1, "azul_b", col=False)


def caudas(m):
    for i in range(9):                                                                      # cauda na popa
        meia = 1.2 + i * 0.75
        y = 30.0 + i * 0.9
        for s in (-1, 1):
            m.bloco(-0.7, 0.7, y, y + 0.9, 4.4 + s * (meia - 1.0) - 0.9, 4.4 + s * (meia - 1.0) + 0.9, "creme" if i % 3 else "azul_b", col=False)
        m.bloco(-0.6, 0.6, y, y + 0.9, 3.0, 5.8, "creme2", col=False) if i < 4 else None
    for s in (-1, 1):                                                                       # nadadeiras laterais da proa
        for i in range(7):
            x = s * (12.8 + i * 0.8)
            y = -26.0 + i * 0.8
            m.bloco(x - 0.45, x + 0.45, y, y + 5.0 - i * 0.55, 1.5 - i * 0.05, 2.1, "azul_b" if i == 6 else "creme", col=False)


def modelo_baratie(m):
    casco(m)
    conves(m)
    plataformas(m)
    restaurante(m)
    mastros(m)
    cabeca_de_peixe(m)
    caudas(m)
    # mesas na calçada do convés de proa
    for x in (-8.0, 8.0):
        for y in (-12.0, -22.0):
            m.bloco(x - 0.15, x + 0.15, y - 0.15, y + 0.15, DK, DK + 0.75, "madeira_escura", col=False)
            m.bloco(x - 0.9, x + 0.9, y - 0.9, y + 0.9, DK + 0.75, DK + 0.88, "branco_b", col=False)
            m.bloco(x - 0.95, x + 0.95, y - 0.95, y + 0.95, DK + 0.62, DK + 0.75, "vermelho_b", col=False)


PALETA["grade_ferro_b"] = ("", (0.03, 0.032, 0.04, 1), 0.0)
MODELOS = {"bt_baratie": modelo_baratie}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
gerar(None, previa="--previa" in _args)
