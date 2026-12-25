"""CONSTRUÇÕES PRÓPRIAS DA VILA SYRUP (6ª ilha, arco do Kuro) — 10/12/2026. Caixas voxel; kit de `construcoes_orange_town.py`.

    blender -b --python tools/blender/construcoes_syrup.py [-- --previa] [--so=sy_mansao_kaya,...]

Referências do Codex em art_src/references/syrup_village_codex/ (S1 mansão, S2 casas). Réguas só ilustrativas (LEIA-ME).
Convenções de `casas_vila.py`: FRENTE em −Y → +Z no jogo; origem no centro da base. Saída: mapas/modelos/<id>.glb;
registrar com tools/mapa_ilha/registrar_construcoes_syrup.gd.
"""
import os
import random
import sys

import bpy

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")) \
    if "__file__" in globals() else "/home/gabriel-bitti/dev/skills-one-piece"
os.environ["CONSTRUCOES_OT_NAO_EXECUTAR"] = "1"
exec(open(os.path.join(RAIZ, "tools", "blender", "construcoes_orange_town.py")).read(), globals())

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "syrup_village", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "syrup_village")
PALETA.update({
    "verde_t": ("", (0.07, 0.24, 0.04, 1), 0.0),
    "verde_t2": ("", (0.13, 0.34, 0.06, 1), 0.0),
    "azul_t": ("", (0.03, 0.11, 0.38, 1), 0.0),
    "azul_t2": ("", (0.06, 0.2, 0.55, 1), 0.0),
    "teal_t": ("", (0.025, 0.2, 0.21, 1), 0.0),
    "teal_t2": ("", (0.05, 0.3, 0.3, 1), 0.0),
    "pedra_mansao": ("", (0.74, 0.62, 0.42, 1), 0.0),
    "branco": ("", (0.85, 0.84, 0.8, 1), 0.0),
    "grade_ferro": ("", (0.02, 0.022, 0.028, 1), 0.0),
    "sebe": ("", (0.05, 0.2, 0.03, 1), 0.0),
    "sebe2": ("", (0.1, 0.3, 0.04, 1), 0.0),
    "boia_vermelha": ("", (0.7, 0.06, 0.04, 1), 0.0),
    "boia_azul": ("", (0.05, 0.2, 0.6, 1), 0.0),
})

VERDE = ("verde_t", "verde_t2")
AZUL = ("azul_t", "azul_t2")
TEAL = ("teal_t", "teal_t2")


def moita(m, x, y, z, r, semente):
    rng = random.Random(semente)
    for k in range(int(10 + r * 14)):
        a, b, c = x + rng.uniform(-r, r), y + rng.uniform(-r, r), z + rng.uniform(0, r * 1.2)
        t = rng.uniform(0.18, 0.34)
        m.bloco(a - t, a + t, b - t, b + t, c - t * 0.5, c + t, ("sebe", "sebe2")[k % 2], col=False)


def enxaimel(m, w, d, z0, z1, passo=1.9):
    """Montantes, travessas e mãos-francesas de madeira nas quatro faces."""
    for sy, y in ((-1, -d / 2), (1, d / 2)):
        yy = sorted((y, y + sy * 0.08))
        n = max(2, int(w / passo))
        for i in range(1, n):
            x = -w / 2 + i * w / n
            m.bloco(x - 0.08, x + 0.08, yy[0], yy[1], z0, z1, "madeira", col=False)
        for sx in (-1, 1):
            linha_de_blocos(m, (sx * (w / 2 - 0.2), y + sy * 0.05, z0 + 0.2), (sx * (w / 2 - 1.1), y + sy * 0.05, z1 - 0.2), 0.15, "madeira", 0.12)
        m.bloco(-w / 2, w / 2, yy[0], yy[1], z1 - 0.15, z1, "madeira", col=False)
    for sx, x in ((-1, -w / 2), (1, w / 2)):
        xx = sorted((x, x + sx * 0.08))
        for y in (-d / 4, d / 4):
            m.bloco(xx[0], xx[1], y - 0.08, y + 0.08, z0, z1, "madeira", col=False)
        m.bloco(xx[0], xx[1], -d / 2, d / 2, z1 - 0.15, z1, "madeira", col=False)


def _lados_s(m, w, d, alturas, fundo=(-1.7, 1.7)):
    for z in alturas:
        for sx, face in ((-1, "x-"), (1, "x+")):
            janela(m, sx * w / 2, 0.5, z, face)
        for x in fundo:
            janela(m, x, d / 2, z, "y+")


# ------------------------------------------------------------------------------------------------ casas
def casa_verde(m):
    w, d = 7.0, 6.0
    topo = corpo_da_casa(m, w, d, 3.2)
    enxaimel(m, w, d, 0.15, topo - 0.2)
    telhado_laranja(m, w, d, topo, cores=VERDE)
    chamine(m, -w / 2 + 1.3, 0.6, topo, topo + 3.2)
    porta_fechada(m, d, 0.0)
    for k, h in enumerate((1.1, 0.85)):
        m.bloco(-h, h, -d / 2 - 0.85 + k * 0.4, -d / 2, 2.85 + k * 0.22, 3.07 + k * 0.22, VERDE[k], col=False)
    for x in (-2.2, 2.2):
        janela(m, x, -d / 2, 1.2, "y-", True)
    janela(m, 0.0, -d / 2, topo + 0.4, "y-")
    _lados_s(m, w, d, (1.2,), (0.0,))
    barril(m, w / 2 + 0.2, -d / 2 + 0.3)
    for sx in (-1, 1):
        moita(m, sx * (w / 2 + 0.1), -d / 2 - 0.2, 0.0, 0.45, 3 + sx)


def casa_azul(m):
    w, d = 7.6, 6.2
    topo = corpo_da_casa(m, w, d, 6.0)
    enxaimel(m, w, d, 0.15, PISO + 3.0)
    enxaimel(m, w, d, PISO + 3.2, topo - 0.2)
    telhado_laranja(m, w, d, topo, cores=AZUL)
    chamine(m, w / 2 - 1.4, 0.6, topo, topo + 3.4)
    porta_fechada(m, d, 0.0)
    f = -d / 2
    for k, h in enumerate((1.0, 0.75)):
        m.bloco(-h, h, f - 0.8 + k * 0.35, f, 2.85 + k * 0.2, 3.05 + k * 0.2, AZUL[k], col=False)
    m.bloco(-w / 2, w / 2, f - 0.7, f, 3.4, 3.6, "madeira", col=False)                  # sacada
    for i in range(14):
        x = -w / 2 + 0.1 + i * (w - 0.2) / 13
        m.bloco(x - 0.06, x + 0.06, f - 0.68, f - 0.56, 3.6, 4.3, "madeira", col=False)
    m.bloco(-w / 2, w / 2, f - 0.72, f - 0.52, 4.3, 4.45, "madeira_escura", col=False)
    for x in (-2.4, 2.4):
        janela(m, x, f, 1.2, "y-", True)
    for x in (-2.4, 0.0, 2.4):
        janela(m, x, f, 4.4, "y-")
    janela(m, 0.0, f, topo + 0.4, "y-")
    _lados_s(m, w, d, (1.2, 4.4))
    m.bloco(-w / 2 - 1.1, -w / 2, f + 0.2, f + 0.34, 3.2, 3.34, "madeira_escura", col=False)    # boia pendurada
    for i in range(8):
        a = i * math.pi / 4
        x, z = -w / 2 - 0.8 + math.cos(a) * 0.36, 2.55 + math.sin(a) * 0.36
        m.bloco(x - 0.13, x + 0.13, f + 0.18, f + 0.36, z - 0.13, z + 0.13, ("branco", "boia_vermelha")[(i // 2) % 2], col=False)
    barril(m, w / 2 + 0.2, f + 0.3)


def casa_pescador(m):
    """Casa de palafita: deck, escada, rede e boias, telhado em remendos verde/azul."""
    w, d, h = 6.6, 5.4, 1.3
    f = -d / 2
    for x in (-w / 2 + 0.2, 0.0, w / 2 - 0.2):
        for y in (f - 1.7, f + 0.2, d / 2 - 0.2):
            m.bloco(x - 0.18, x + 0.18, y - 0.18, y + 0.18, -0.6, h, "madeira_escura")
    m.bloco(-w / 2 - 0.3, w / 2 + 0.3, f - 2.0, d / 2 + 0.2, h, h + 0.25, "madeira")
    z1 = h + 0.25 + 2.9
    parede(m, "x", f, f + ESP, -w / 2, w / 2, h + 0.25, z1, "reboco")
    parede(m, "x", d / 2 - ESP, d / 2, -w / 2, w / 2, h + 0.25, z1, "reboco")
    for a, b in ((-w / 2, -w / 2 + ESP), (w / 2 - ESP, w / 2)):
        parede(m, "y", a, b, f + ESP, d / 2 - ESP, h + 0.25, z1, "reboco")
    enxaimel(m, w, d, h + 0.25, z1)
    for x in (-w / 2, w / 2):
        for y in (f, d / 2):
            m.bloco(x - 0.2, x + 0.2, y - 0.2, y + 0.2, h, z1, "madeira_escura", col=False)
    telhado_laranja(m, w, d, z1, cores=("verde_t", "teal_t2"))
    chamine(m, -w / 2 + 1.1, 0.4, z1, z1 + 2.8)
    m.bloco(-w / 2 - 0.5, w / 2 + 0.5, f - 1.9, f, z1 - 0.25, z1, "teal_t", col=False)        # alpendre
    m.bloco(-w / 2 - 0.4, w / 2 + 0.4, f - 1.9, f - 1.0, z1 - 0.4, z1 - 0.25, "azul_t2", col=False)
    for x in (-w / 2, -1.0, 1.0, w / 2):
        m.bloco(x - 0.12, x + 0.12, f - 1.8, f - 1.56, h, z1 - 0.25, "madeira_escura")
    for xa, xb in ((-w / 2, -1.0), (1.0, w / 2)):                                           # guarda-corpo
        m.bloco(xa, xb, f - 1.75, f - 1.61, h + 1.0, h + 1.14, "madeira", col=False)
        for i in range(6):
            x = xa + 0.2 + i * (xb - xa - 0.4) / 5
            m.bloco(x - 0.05, x + 0.05, f - 1.72, f - 1.64, h + 0.25, h + 1.0, "madeira", col=False)
        m.col.append((xa, xb, f - 1.8, f - 1.6, h + 0.25, h + 1.1))
    for k in range(6):                                                                       # escada (degraus de 25 cm)
        z = h + 0.25 - (k + 1) * 0.26
        y = f - 2.0 - k * 0.32
        m.bloco(-0.9, 0.9, y - 0.32, y, z - 0.1, z, "madeira")
    porta = f
    m.bloco(-0.6, 0.6, porta - 0.07, porta, h + 0.25, h + 2.45, "porta", col=False)
    m.bloco(-0.75, 0.75, porta - 0.12, porta, h + 2.45, h + 2.65, "madeira_escura", col=False)
    janela(m, -2.2, f, h + 1.2, "y-")
    janela(m, 0.0, f, z1 + 0.35, "y-")
    for i in range(9):                                                                       # rede
        linha_de_blocos(m, (0.9 + i * 0.25, f - 0.1, h + 2.5), (0.9 + i * 0.25 - 0.6, f - 0.1, h + 1.3), 0.06, "corda", 0.07)
    for x, cor in ((2.3, "boia_vermelha"), (2.8, "boia_azul")):
        m.bloco(x - 0.03, x + 0.03, f - 1.7, f - 1.64, h + 2.1, z1 - 0.25, "corda", col=False)
        m.bloco(x - 0.18, x + 0.18, f - 1.85, f - 1.5, h + 1.6, h + 2.1, cor, col=False)
        m.bloco(x - 0.19, x + 0.19, f - 1.86, f - 1.49, h + 1.8, h + 1.9, "branco", col=False)
    for sx, face in ((-1, "x-"), (1, "x+")):
        janela(m, sx * w / 2, 0.4, h + 1.2, face)
    janela(m, 0.0, d / 2, h + 1.2, "y+")


# ------------------------------------------------------------------------------------------------ mansão da Kaya
def telhado_x(m, x0, x1, y0, y1, z, cores=TEAL, passo=0.5, altura=0.45, beiral=0.6):
    """Duas águas com a cumeeira ao longo de X (empenas nas laterais)."""
    n = 0
    while True:
        a, b = y0 - beiral + n * passo, y1 + beiral - n * passo
        if b - a < 0.6:
            break
        z0, z1 = z + n * altura, z + (n + 1) * altura
        faixa = passo * 2 + 0.1
        lados = [(a, b)] if b - a <= faixa * 2 + 0.2 else [(a, a + faixa), (b - faixa, b)]
        for ya, yb in lados:
            x, k = x0 - beiral, 0
            while x < x1 + beiral - 1e-6:
                e = min(x + 0.6, x1 + beiral)
                m.bloco(x, e, ya, yb, z0, z1, cores[(k + n) % 2], col=False)
                x, k = e, k + 1
        if len(lados) == 2:
            for xa, xb in ((x0, x0 + ESP), (x1 - ESP, x1)):
                m.bloco(xa, xb, a + faixa, b - faixa, z0, z1, "reboco", col=False)
        n += 1
    return z + n * altura


def coluna(m, x, y, z0, z1):
    m.bloco(x - 0.34, x + 0.34, y - 0.34, y + 0.34, z0, z0 + 0.3, "pedra_mansao")
    m.bloco(x - 0.22, x + 0.22, y - 0.22, y + 0.22, z0 + 0.3, z1 - 0.3, "branco")
    m.bloco(x - 0.34, x + 0.34, y - 0.34, y + 0.34, z1 - 0.3, z1, "pedra_mansao", col=False)


def janela_nobre(m, x, y, z, face):
    janela(m, x, y, z, face)
    s = -1 if face[1] == "-" else 1
    if face[0] == "y":
        for sx in (-1, 1):                                       # venezianas brancas e verga
            m.bloco(x + sx * 0.68 - 0.18, x + sx * 0.68 + 0.18, min(y, y + s * 0.14), max(y, y + s * 0.14), z, z + 1.05, "branco", col=False)
        m.bloco(x - 0.6, x + 0.6, min(y, y + s * 0.2), max(y, y + s * 0.2), z + 1.05, z + 1.3, "pedra_mansao", col=False)
        m.bloco(x - 0.35, x + 0.35, min(y, y + s * 0.2), max(y, y + s * 0.2), z + 1.3, z + 1.45, "pedra_mansao", col=False)


def modelo_mansao(m):
    w, d = 24.0, 11.0
    f = -d / 2
    topo = corpo_da_casa(m, w, d, 7.2)
    enxaimel(m, w, d, 0.15, PISO + 3.4, 3.4)
    enxaimel(m, w, d, PISO + 3.6, topo - 0.2, 3.4)
    for x in (-w / 2, -4.6, 4.6, w / 2):                           # pilastras de pedra
        for y in (f - 0.1, d / 2 + 0.1):
            m.bloco(x - 0.35, x + 0.35, y - 0.12, y + 0.12, 0.15, topo, "pedra_mansao", col=False)
    cume = telhado_x(m, -w / 2, w / 2, f, d / 2, topo)
    for zz in (1.2, 4.7):
        for x in (-10.2, -7.7, -5.9):
            janela_nobre(m, x, f, zz, "y-")
            janela_nobre(m, -x, f, zz, "y-")
        for x in (-10.0, -7.0, -2.2, 2.2, 7.0, 10.0):
            janela_nobre(m, x, d / 2, zz, "y+")
        for y in (-2.4, 2.4):
            for sx, face in ((-1, "x-"), (1, "x+")):
                janela(m, sx * w / 2, y, zz, face)
    # corpo central saliente com empena própria
    cw, avanco = 9.0, 1.3
    m.bloco(-cw / 2, cw / 2, f - avanco, f, -0.9, 0.3, "pedra")
    parede(m, "x", f - avanco, f - avanco + ESP, -cw / 2, cw / 2, 0.3, topo - 0.2, "reboco")
    for x in (-cw / 2, cw / 2):
        parede(m, "y", x - 0.2, x + 0.2, f - avanco, f, 0.3, topo - 0.2, "reboco")
        m.bloco(x - 0.3, x + 0.3, f - avanco - 0.12, f - avanco + 0.12, 0.3, topo, "pedra_mansao", col=False)
    # empena do corpo central (telhado atravessado, até a cumeeira)
    n = 0
    while cw + 1.2 - n * 1.0 > 0.5:
        sw = cw + 1.2 - n * 1.0
        z0, z1 = topo - 0.2 + n * 0.45, topo - 0.2 + (n + 1) * 0.45
        for a, b in ((-sw / 2, min(0.0, -sw / 2 + 1.1)), (max(0.0, sw / 2 - 1.1), sw / 2)):
            y, k = f - avanco - 0.6, 0
            while y < 0.5:
                m.bloco(a, b, y, y + 0.6, z0, z1, TEAL[(k + n) % 2], col=False)
                y, k = y + 0.6, k + 1
        if sw > 2.4:
            m.bloco(-sw / 2 + 1.1, sw / 2 - 1.1, f - avanco, f - avanco + ESP, z0, z1, "reboco", col=False)
        n += 1
    janela_nobre(m, 0.0, f - avanco, topo + 0.4, "y-")
    # porta dupla e janelões
    ya = f - avanco
    for sx in (-1, 1):
        m.bloco(*sorted((sx * 0.04, sx * 1.1)), ya - 0.1, ya, 0.3, 3.0, "porta", col=False)
        m.bloco(sx * 0.2 - 0.06, sx * 0.2 + 0.06, ya - 0.16, ya - 0.1, 1.4, 1.6, "latao", col=False)
        janela_nobre(m, sx * 3.1, ya, 1.2, "y-")
        janela_nobre(m, sx * 3.1, ya, 4.7, "y-")
    janela_falsa(m, 0.0, ya, 3.9, "y-", 2.2, 1.9)
    # pórtico: colunas, sacada com balaústres, escadaria e vasos
    yp = ya - 2.6
    m.bloco(-5.0, 5.0, yp - 0.4, ya, -0.9, 0.3, "pedra_mansao")
    for x in (-4.5, -2.1, 2.1, 4.5):
        coluna(m, x, yp, 0.3, 3.4)
    m.bloco(-5.0, 5.0, yp - 0.4, ya, 3.4, 3.8, "pedra_mansao")
    for x in (-4.5, -2.1, 2.1, 4.5):
        coluna(m, x, yp, 3.8, 6.6) if abs(x) < 3 else m.bloco(x - 0.2, x + 0.2, yp - 0.2, yp + 0.2, 3.8, 4.9, "pedra_mansao", col=False)
    for i in range(25):
        x = -4.8 + i * 0.4
        m.bloco(x - 0.07, x + 0.07, yp - 0.3, yp - 0.15, 3.8, 4.55, "branco", col=False)
    m.bloco(-5.0, 5.0, yp - 0.38, yp - 0.08, 4.55, 4.75, "pedra_mansao", col=False)
    m.bloco(-2.6, 2.6, yp - 0.4, ya, 6.6, 7.0, "pedra_mansao", col=False)
    for k in range(2):
        m.bloco(-2.2 - k * 0.3, 2.2 + k * 0.3, yp - 0.9 - k * 0.5, yp - 0.4 - k * 0.5, -0.9, 0.2 - k * 0.2, "pedra_mansao")
    for sx in (-1, 1):
        m.bloco(sx * 3.2 - 0.35, sx * 3.2 + 0.35, yp - 1.1, yp - 0.4, 0.0, 0.8, "branco", col=False)
        moita(m, sx * 3.2, yp - 0.75, 0.85, 0.35, 11 + sx)
        for k in range(4):
            m.bloco(sx * 3.2 - 0.3 + k * 0.17, sx * 3.2 - 0.18 + k * 0.17, yp - 0.9, yp - 0.6, 1.2, 1.35, "flor_rosa", col=False)
    # trapeiras, chaminé lateral, sebes e árvores podadas
    for sx in (-1, 1):
        x = sx * 8.0
        m.bloco(x - 1.0, x + 1.0, f + 0.3, f + 2.2, topo + 0.4, topo + 1.9, "reboco", col=False)
        janela_falsa(m, x, f + 0.3, topo + 0.65, "y-", 0.9, 1.0)
        for k, h in enumerate((1.3, 0.9, 0.5, 0.15)):
            m.bloco(x - h, x + h, f + 0.05, f + 2.6, topo + 1.9 + k * 0.3, topo + 2.2 + k * 0.3, TEAL[k % 2], col=False)
    m.bloco(w / 2 - 0.3, w / 2 + 0.9, -0.8, 0.8, 0.0, cume + 1.4, "pedra_mansao")
    m.bloco(w / 2 - 0.45, w / 2 + 1.05, -0.95, 0.95, cume + 1.4, cume + 1.7, "pedra", col=False)
    for y in (-0.5, 0.5):
        m.bloco(w / 2 + 0.05, w / 2 + 0.55, y - 0.25, y + 0.25, cume + 1.7, cume + 2.4, "telha_lar", col=False)
    for sx in (-1, 1):
        for i in range(7):
            moita(m, sx * (5.8 + i * 0.95), f - 0.7, 0.0, 0.42, 20 + i * sx)
        x = sx * 13.6
        m.bloco(x - 0.22, x + 0.22, f - 0.9, f - 0.46, 0.0, 2.4, "madeira_escura")
        moita(m, x, f - 0.68, 2.9, 1.25, 40 + sx)


# ------------------------------------------------------------------------------------------------ portão e cerca
def pilar(m, x, alto):
    m.bloco(x - 0.55, x + 0.55, -0.55, 0.55, -0.6, 0.35, "pedra_mansao")
    m.bloco(x - 0.45, x + 0.45, -0.45, 0.45, 0.35, alto, "pedra_mansao")
    m.bloco(x - 0.6, x + 0.6, -0.6, 0.6, alto, alto + 0.25, "branco", col=False)
    m.bloco(x - 0.25, x + 0.25, -0.25, 0.25, alto + 0.25, alto + 0.75, "pedra_mansao", col=False)


def grade(m, x0, x1, z0, alto, col=True):
    x = x0 + 0.2
    while x < x1 - 0.1:
        m.bloco(x - 0.06, x + 0.06, -0.06, 0.06, z0, alto, "grade_ferro", col=False)
        m.bloco(x - 0.09, x + 0.09, -0.09, 0.09, alto, alto + 0.14, "grade_ferro", col=False)
        x += 0.42
    for z in (z0 + 0.25, alto - 0.3):
        m.bloco(x0, x1, -0.08, 0.08, z, z + 0.12, "grade_ferro", col=False)
    if col:
        m.col.append((x0, x1, -0.15, 0.15, 0.0, alto))


def modelo_cerca(m):
    """Módulo de 8 m: pilar numa ponta, mureta de pedra e grade."""
    pilar(m, -4.0, 2.2)
    m.bloco(-3.55, 4.0, -0.3, 0.3, -0.6, 0.55, "pedra_mansao")
    grade(m, -3.55, 4.0, 0.55, 1.9)


def modelo_portao(m):
    """Portão de 5 m ABERTO (folhas viradas para dentro, +Y), com lampiões; vão livre de 4,6 m."""
    for sx in (-1, 1):
        pilar(m, sx * 2.9, 3.4)
        m.bloco(sx * 2.9 - 0.16, sx * 2.9 + 0.16, -0.62, -0.45, 2.1, 2.65, "lampada", col=False)
        x = sx * 2.35
        for i in range(6):
            y = 0.35 + i * 0.4
            alto = 2.9 - abs(i - 5) * 0.14
            m.bloco(x - 0.06, x + 0.06, y - 0.06, y + 0.06, 0.15, alto, "grade_ferro", col=False)
        for z in (0.35, 2.0):
            m.bloco(x - 0.08, x + 0.08, 0.3, 2.4, z, z + 0.12, "grade_ferro", col=False)
        m.bloco(sx * 2.35 - 0.14, sx * 2.35 + 0.14, 0.3, 0.55, 1.0, 1.4, "latao", col=False)


MODELOS = {
    "sy_mansao_kaya": modelo_mansao,
    "sy_portao": modelo_portao,
    "sy_cerca": modelo_cerca,
    "sy_casa_verde": casa_verde,
    "sy_casa_azul": casa_azul,
    "sy_casa_pescador": casa_pescador,
}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
