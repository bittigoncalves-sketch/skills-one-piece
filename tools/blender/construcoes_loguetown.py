"""LOGUETOWN (9ª parada) — 11/12/2026. Caixas voxel; kit de `construcoes_orange_town.py`.

    blender -b --python tools/blender/construcoes_loguetown.py [-- --previa] [--so=lg_cadafalso,...]

Folhas do Codex em art_src/references/loguetown_codex/ (L1 praça/cadafalso, L2 casas, loja, bar, QG). FRENTE em −Y → +Z no jogo.
As cinco fachadas saem de um molde só (`sobrado`): o que muda é cor do telhado, toldo e a placa.
"""
import math
import os
import sys

import bpy

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")) \
    if "__file__" in globals() else "/home/gabriel-bitti/dev/skills-one-piece"
os.environ["CONSTRUCOES_OT_NAO_EXECUTAR"] = "1"
exec(open(os.path.join(RAIZ, "tools", "blender", "construcoes_orange_town.py")).read(), globals())

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "loguetown", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "loguetown")
PALETA.update({
    "reboco": ("", (0.72, 0.62, 0.46, 1), 0.0),
    "pedra_l": ("", (0.5, 0.45, 0.37, 1), 0.0),
    "pedra_e": ("", (0.2, 0.2, 0.21, 1), 0.0),
    "viga": ("", (0.12, 0.05, 0.018, 1), 0.0),
    "tab": ("", (0.28, 0.12, 0.035, 1), 0.0),
    "t_azul": ("", (0.04, 0.09, 0.27, 1), 0.0),
    "t_azul2": ("", (0.065, 0.14, 0.36, 1), 0.0),
    "t_verm": ("", (0.42, 0.045, 0.03, 1), 0.0),
    "t_verm2": ("", (0.55, 0.08, 0.04, 1), 0.0),
    "t_verde": ("", (0.035, 0.23, 0.12, 1), 0.0),
    "t_verde2": ("", (0.06, 0.32, 0.17, 1), 0.0),
    "vidro": ("", (0.03, 0.08, 0.17, 1), 0.0),
    "luz": ("", (1.0, 0.55, 0.1, 1), 2.5),
    "toldo_a": ("", (0.05, 0.12, 0.4, 1), 0.0),
    "toldo_v": ("", (0.55, 0.03, 0.03, 1), 0.0),
    "branco_l": ("", (0.85, 0.83, 0.76, 1), 0.0),
    "ferro": ("", (0.035, 0.037, 0.045, 1), 0.0),
    "aco": ("", (0.55, 0.57, 0.62, 1), 0.0),
    "agua_f": ("", (0.05, 0.45, 0.75, 1), 0.2),
    "marinha": ("", (0.03, 0.085, 0.27, 1), 0.0),
    "cimento": ("", (0.62, 0.6, 0.55, 1), 0.0),
})
RNG_PEDRA = 0.0


def janela_l(m, x, y, z, nx=0, ny=-1, acesa=False, w=1.1, h=1.35):
    """Janela na face (nx, ny): moldura de madeira, vidro (ou luz), cruz e peitoril de pedra."""
    def b(du, w2, z0, z1, fora, mat):
        if ny:
            a, c = sorted((y + ny * fora, y - ny * 0.02))
            m.bloco(x + du - w2, x + du + w2, a, c, z0, z1, mat, col=False)
        else:
            a, c = sorted((x + nx * fora, x - nx * 0.02))
            m.bloco(a, c, y + du - w2, y + du + w2, z0, z1, mat, col=False)
    b(0, w / 2, z, z + h, 0.08, "viga")
    b(0, w / 2 - 0.12, z + 0.12, z + h - 0.12, 0.1, "luz" if acesa else "vidro")
    b(0, 0.04, z + 0.12, z + h - 0.12, 0.13, "viga")
    b(0, w / 2 - 0.12, z + h * 0.55, z + h * 0.55 + 0.07, 0.13, "viga")
    b(0, w / 2 + 0.1, z - 0.14, z, 0.2, "pedra_l")
    b(0, w / 2 - 0.15, z + h, z + h + 0.14, 0.14, "pedra_l")


def alvenaria(m, w, d, z0, z1):
    """Térreo de pedra: corpo e blocos salientes em amarração, nas quatro faces."""
    m.bloco(-w / 2, w / 2, -d / 2, d / 2, z0, z1, "pedra_l")
    fiada = 0
    z = z0 + 0.1
    while z < z1 - 0.3:
        for eixo, meia, fora in (("x", w / 2, d / 2), ("y", d / 2, w / 2)):
            u = -meia + (0.2 if fiada % 2 else 0.9)
            while u < meia - 0.7:
                for s in (-1, 1):
                    a, b = sorted((s * (fora + 0.04), s * (fora - 0.05)))
                    if eixo == "x":
                        m.bloco(u, u + 0.65, a, b, z, z + 0.34, "pedra_e" if fiada < 2 else "reboco", col=False)
                    else:
                        m.bloco(a, b, u, u + 0.65, z, z + 0.34, "pedra_e" if fiada < 2 else "reboco", col=False)
                u += 1.5
        z += 0.42
        fiada += 1


def enxaimel(m, w, d, z0, z1):
    m.bloco(-w / 2, w / 2, -d / 2, d / 2, z0, z1, "reboco")
    m.bloco(-w / 2 - 0.14, w / 2 + 0.14, -d / 2 - 0.14, d / 2 + 0.14, z0, z0 + 0.22, "viga", col=False)
    for k in range(4):
        x = -w / 2 + k * w / 3
        for s in (-1, 1):
            m.bloco(x - 0.11, x + 0.11, s * d / 2 - 0.08, s * d / 2 + 0.08, z0, z1, "viga", col=False)
    for k in range(3):
        y = -d / 2 + k * d / 2
        for s in (-1, 1):
            m.bloco(s * w / 2 - 0.08, s * w / 2 + 0.08, y - 0.11, y + 0.11, z0, z1, "viga", col=False)
    n = 8                                                       # mãos francesas em degraus nos panos das pontas
    for s in (-1, 1):
        for i in range(n):
            x = s * (w / 2 - 0.2 - i * (w / 3 - 0.4) / n)
            z = z0 + 0.25 + i * (z1 - z0 - 0.4) / n
            for f in (-1, 1):
                m.bloco(x - 0.1, x + 0.1, f * d / 2 - 0.07, f * d / 2 + 0.07, z, z + (z1 - z0) / n + 0.05, "viga", col=False)


def toldo(m, x0, x1, y, z, cor):
    k, x = 0, x0
    while x < x1 - 0.05:
        e = min(x + 0.55, x1)
        for i in range(3):
            m.bloco(x, e, y - 0.35 * (i + 1), y - 0.35 * i, z - i * 0.2, z - i * 0.2 + 0.16, cor if k % 2 == 0 else "branco_l", col=False)
        x, k = e, k + 1


def placa(m, x, y, z, desenho):
    m.bloco(x - 1.15, x + 1.15, y - 0.2, y, z, z + 1.0, "tab", col=False)
    m.bloco(x - 1.25, x + 1.25, y - 0.18, y, z + 1.0, z + 1.12, "ouro", col=False)
    f = y - 0.26
    if desenho == "espadas":
        for k in range(8):
            for s in (-1, 1):
                u = x + s * (-0.42 + k * 0.12)
                m.bloco(u - 0.07, u + 0.07, f, y - 0.2, z + 0.12 + k * 0.1, z + 0.26 + k * 0.1, "aco" if k > 1 else "ouro", col=False)
    elif desenho == "garrafa":
        m.bloco(x - 0.2, x + 0.2, f, y - 0.2, z + 0.12, z + 0.6, "branco_l", col=False)
        m.bloco(x - 0.08, x + 0.08, f, y - 0.2, z + 0.6, z + 0.9, "branco_l", col=False)
    else:
        for u in (-0.45, 0.45):
            m.bloco(x + u - 0.35, x + u + 0.35, f, y - 0.2, z + 0.3, z + 0.72, "branco_l", col=False)


def barril(m, x, y, z=0.0):
    m.bloco(x - 0.4, x + 0.4, y - 0.4, y + 0.4, z, z + 0.95, "tab")
    for h in (0.16, 0.68):
        m.bloco(x - 0.44, x + 0.44, y - 0.44, y + 0.44, z + h, z + h + 0.1, "ferro", col=False)


def sobrado(m, w=9.0, d=7.0, andares=2, telha="t_azul", pano="toldo_a", desenho="", acesa=False):
    """Térreo de pedra, andares de enxaimel, telhado de duas águas, mansarda e chaminé."""
    m.bloco(-w / 2 - 0.25, w / 2 + 0.25, -d / 2 - 0.25, d / 2 + 0.25, 0.0, 0.35, "pedra_e")
    alvenaria(m, w, d, 0.35, 3.55)
    z = 3.55
    f = -d / 2
    for a in range(andares):
        enxaimel(m, w, d, z, z + 3.0)
        for x in (-w / 3, 0.0, w / 3):
            janela_l(m, x, f, z + 0.95, acesa=acesa)
            janela_l(m, x, -f, z + 0.95, ny=1, acesa=acesa)
        for s in (-1, 1):
            janela_l(m, s * w / 2, 0.9 * s, z + 0.95, nx=s, ny=0, acesa=acesa)
        z += 3.0
    m.bloco(-w / 2 - 0.2, w / 2 + 0.2, -d / 2 - 0.2, d / 2 + 0.2, z, z + 0.25, "viga")
    # telhado: cumeeira em X (paralela à rua), degraus de dois tons
    n = 0
    while True:
        sd = d + 1.2 - n * 0.9
        if sd < 0.5:
            break
        z0 = z + 0.25 + n * 0.42
        for s in (-1, 1):
            x = -w / 2 - 0.35
            k = 0
            while x < w / 2 + 0.35 - 1e-6:
                e = min(x + 0.6, w / 2 + 0.35)
                a, b = sorted((s * sd / 2, s * max(sd / 2 - 0.65, 0.0)))
                m.bloco(x, e, a, b, z0, z0 + 0.44 - (0.0 if (k + n) % 2 else 0.05), telha if (k + n) % 2 else telha + "2", col=(n < 2))
                x, k = e, k + 1
        for s in (-1, 1):                                        # empena de pedra em degraus
            m.bloco(s * w / 2 - 0.2, s * w / 2 + 0.2, -max(sd / 2 - 0.65, 0.25), max(sd / 2 - 0.65, 0.25), z0, z0 + 0.42, "reboco", col=False)
        n += 1
    m.bloco(-1.0, 1.0, f - 0.35, f + 1.2, z + 0.25, z + 1.9, "reboco", col=False)          # mansarda
    janela_l(m, 0.0, f - 0.35, z + 0.5, acesa=acesa, w=1.0, h=1.1)
    for i in range(3):
        m.bloco(-1.3 + i * 0.4, 1.3 - i * 0.4, f - 0.55, f + 1.4, z + 1.9 + i * 0.3, z + 2.2 + i * 0.3, telha, col=False)
    topo = z + 0.25 + n * 0.42
    m.bloco(w / 2 - 1.5, w / 2 - 0.7, 0.4, 1.2, z + 0.5, topo + 0.8, "pedra_l", col=False)
    m.bloco(w / 2 - 1.6, w / 2 - 0.6, 0.3, 1.3, topo + 0.8, topo + 1.05, "t_verm", col=False)
    # térreo: porta, vitrine, toldo, placa e carga na calçada
    m.bloco(w / 2 - 2.4, w / 2 - 0.9, f - 0.1, f, 0.35, 2.75, "viga", col=False)
    m.bloco(w / 2 - 2.25, w / 2 - 1.05, f - 0.14, f, 0.45, 2.6, "tab", col=False)
    m.bloco(w / 2 - 1.3, w / 2 - 1.15, f - 0.2, f - 0.12, 1.4, 1.6, "ouro", col=False)
    m.bloco(-w / 2 + 0.7, w / 2 - 3.0, f - 0.08, f, 0.9, 2.6, "viga", col=False)
    m.bloco(-w / 2 + 0.85, w / 2 - 3.15, f - 0.1, f, 1.05, 2.45, "luz" if acesa else "vidro", col=False)
    if desenho == "espadas":
        for i in range(5):                                       # espadas na vitrine
            x = -w / 2 + 1.3 + i * (w - 4.4) / 4
            m.bloco(x - 0.04, x + 0.04, f - 0.14, f - 0.1, 1.4, 2.35, "aco", col=False)
            m.bloco(x - 0.14, x + 0.14, f - 0.15, f - 0.1, 1.32, 1.4, "ouro", col=False)
            m.bloco(x - 0.05, x + 0.05, f - 0.15, f - 0.1, 1.12, 1.32, "viga", col=False)
    toldo(m, -w / 2 + 0.3, w / 2 - 0.3, f, 3.2, pano)
    if desenho:
        placa(m, 0.0, f, 3.62, desenho)
    for x in (w / 2 - 0.5,):
        m.bloco(x - 0.16, x + 0.16, f - 0.45, f - 0.12, 2.1, 2.55, "luz", col=False)
        m.bloco(x - 0.2, x + 0.2, f - 0.5, f - 0.08, 2.55, 2.68, "ferro", col=False)
    barril(m, -w / 2 + 0.45, f - 0.65)
    m.bloco(w / 2 - 0.65, w / 2 + 0.15, f - 1.0, f - 0.2, 0.0, 0.75, "madeira")


def modelo_casa_azul(m):
    sobrado(m, 9.0, 7.0, 2, "t_azul", "toldo_a", "livro")


def modelo_casa_vermelha(m):
    sobrado(m, 9.6, 7.0, 1, "t_verm", "toldo_v", "livro")


def modelo_casa_verde(m):
    sobrado(m, 8.4, 7.4, 2, "t_verde", "toldo_a", "livro")


def modelo_loja_espadas(m):
    sobrado(m, 8.0, 7.0, 1, "t_azul", "toldo_a", "espadas", acesa=True)


def modelo_bar_roger(m):
    sobrado(m, 9.4, 7.6, 3, "t_verm", "toldo_v", "garrafa", acesa=True)


def modelo_cadafalso(m):
    """A torre de execução: quatro colunas em sapatas, cruzetas, plataforma a 9 m, escada para a frente e o pórtico no alto."""
    alt = 9.0
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * 3.2, sy * 3.2
            m.bloco(x - 0.8, x + 0.8, y - 0.8, y + 0.8, 0.0, 0.9, "pedra_l")
            m.bloco(x - 0.42, x + 0.42, y - 0.42, y + 0.42, 0.9, alt, "viga")
            for z in (4.7, 8.4):
                m.bloco(x - 0.5, x + 0.5, y - 0.5, y + 0.5, z, z + 0.35, "ferro", col=False)
    for z in (4.6,):
        for s in (-1, 1):
            m.bloco(-3.2, 3.2, s * 3.2 - 0.22, s * 3.2 + 0.22, z, z + 0.45, "viga", col=False)
            m.bloco(s * 3.2 - 0.22, s * 3.2 + 0.22, -3.2, 3.2, z, z + 0.45, "viga", col=False)
    n = 18                                                       # cruzetas em degraus: costas e lados
    for base, topo in ((0.9, 4.6), (5.05, 8.6)):
        for i in range(n):
            u = -2.9 + i * 5.8 / (n - 1)
            for z in (base + i * (topo - base) / n, topo - (i + 1) * (topo - base) / n):
                m.bloco(u - 0.2, u + 0.2, 3.08, 3.34, z, z + 0.34, "tab", col=False)
                for s in (-1, 1):
                    m.bloco(s * 3.2 - 0.13, s * 3.2 + 0.13, u - 0.2, u + 0.2, z, z + 0.34, "tab", col=False)
    m.bloco(-4.3, 4.3, -4.3, 4.3, alt, alt + 0.4, "tab")
    k, x = 0, -4.3
    while x < 4.25:                                              # tábuas
        m.bloco(x, x + 0.7, -4.3, 4.3, alt + 0.4, alt + 0.42, "madeira" if k % 2 else "tab", col=False)
        x, k = x + 0.72, k + 1
    topo = alt + 0.4
    for s in (-1, 1):
        for i in range(8):
            u = -4.1 + i * 8.2 / 7
            m.bloco(s * 4.1 - 0.13, s * 4.1 + 0.13, u - 0.13, u + 0.13, topo, topo + 1.2, "viga", col=False)
            m.bloco(u - 0.13, u + 0.13, 3.97, 4.23, topo, topo + 1.2, "viga", col=False)
            if abs(u) > 1.5:
                m.bloco(u - 0.13, u + 0.13, -4.23, -3.97, topo, topo + 1.2, "viga", col=False)
        m.bloco(s * 4.1 - 0.17, s * 4.1 + 0.17, -4.3, 4.3, topo + 1.2, topo + 1.45, "viga")
        m.bloco(min(s * 1.5, s * 4.3), max(s * 1.5, s * 4.3), -4.3, -3.9, topo + 1.2, topo + 1.45, "viga")
        m.bloco(s * 2.0 - 0.22, s * 2.0 + 0.22, 1.2, 1.64, topo, topo + 3.9, "viga")      # pórtico
    m.bloco(-4.3, 4.3, 3.9, 4.3, topo + 1.2, topo + 1.45, "viga")
    m.bloco(-2.5, 2.5, 1.15, 1.7, topo + 3.9, topo + 4.35, "viga")
    degraus = 32                                                 # escada: sobe de −Y até a borda da plataforma
    passo = topo / degraus
    for i in range(degraus):
        y0 = -4.3 - (degraus - i) * 0.36
        m.bloco(-1.3, 1.3, y0, y0 + 0.42, max(0.0, i * passo - 0.12), (i + 1) * passo, "madeira" if i % 2 else "tab")
        for s in (-1, 1):
            m.bloco(s * 1.45 - 0.12, s * 1.45 + 0.12, y0, y0 + 0.42, max(0.0, i * passo - 0.45), (i + 1) * passo + 0.08, "viga", col=False)
            m.bloco(s * 1.45 - 0.09, s * 1.45 + 0.09, y0, y0 + 0.42, (i + 1) * passo + 0.95, (i + 1) * passo + 1.12, "viga", col=False)
            if i % 4 == 0:
                m.bloco(s * 1.45 - 0.09, s * 1.45 + 0.09, y0 + 0.12, y0 + 0.3, (i + 1) * passo, (i + 1) * passo + 1.0, "viga", col=False)


def modelo_fonte(m):
    def anel(r, z0, z1, e, mat, col=True):
        for s in (-1, 1):
            m.bloco(-r * 0.7, r * 0.7, s * r - e, s * r + e, z0, z1, mat, col=col)
            m.bloco(s * r - e, s * r + e, -r * 0.7, r * 0.7, z0, z1, mat, col=col)
            for t in (-1, 1):
                m.bloco(s * r * 0.82 - e * 1.4, s * r * 0.82 + e * 1.4, t * r * 0.82 - e * 1.4, t * r * 0.82 + e * 1.4, z0, z1, mat, col=col)
    anel(3.0, 0.0, 0.75, 0.3, "pedra_l")
    m.bloco(-2.8, 2.8, -2.4, 2.4, 0.0, 0.5, "agua_f", col=False)
    m.bloco(-2.4, 2.4, -2.8, 2.8, 0.0, 0.5, "agua_f", col=False)
    m.bloco(-0.55, 0.55, -0.55, 0.55, 0.0, 2.2, "pedra_l")
    anel(1.25, 1.7, 2.05, 0.18, "pedra_l", False)
    m.bloco(-1.15, 1.15, -1.15, 1.15, 1.65, 1.9, "agua_f", col=False)
    m.bloco(-0.3, 0.3, -0.3, 0.3, 2.2, 3.3, "pedra_l", col=False)
    m.bloco(-0.65, 0.65, -0.65, 0.65, 3.0, 3.2, "pedra_l", col=False)
    m.bloco(-0.18, 0.18, -0.18, 0.18, 3.3, 3.9, "agua_f", col=False)
    for s in (-1, 1):
        for k in range(5):
            z = 3.15 - k * k * 0.1
            u = s * (0.55 + k * 0.17)
            m.bloco(u - 0.09, u + 0.09, -0.09, 0.09, z - 0.3, z, "agua_f", col=False)
            m.bloco(-0.09, 0.09, u - 0.09, u + 0.09, z - 0.3, z, "agua_f", col=False)


def modelo_poste(m):
    m.bloco(-0.28, 0.28, -0.28, 0.28, 0.0, 0.35, "ferro")
    m.bloco(-0.1, 0.1, -0.1, 0.1, 0.35, 3.4, "ferro")
    m.bloco(-0.55, 0.55, -0.07, 0.07, 3.05, 3.18, "ferro", col=False)
    m.bloco(-0.28, 0.28, -0.28, 0.28, 3.4, 3.95, "luz", col=False)
    m.bloco(-0.36, 0.36, -0.36, 0.36, 3.95, 4.1, "ferro", col=False)
    m.bloco(-0.12, 0.12, -0.12, 0.12, 4.1, 4.3, "ferro", col=False)


def modelo_corrente(m):
    for x in (-3.0, 0.0, 3.0):
        m.bloco(x - 0.18, x + 0.18, -0.18, 0.18, 0.0, 0.95, "ferro")
        m.bloco(x - 0.24, x + 0.24, -0.24, 0.24, 0.95, 1.12, "ferro", col=False)
    for i in range(30):
        x = -3.0 + (i + 0.5) * 0.2
        t = ((x + 3.0) % 3.0) / 3.0
        z = 0.82 - 0.9 * t * (1 - t)
        m.bloco(x - 0.1, x + 0.1, -0.05, 0.05, z - 0.05, z + 0.05, "ferro", col=False)


def modelo_arco(m):
    """O portal do norte da praça: dois corpos, arco de passagem e a cúpula azul."""
    for s in (-1, 1):
        a, b = sorted((s * 4.0, s * 8.5))
        m.bloco(a, b, -2.5, 2.5, 0.0, 9.0, "reboco")
        m.bloco(a, b, -2.65, 2.65, 0.0, 0.8, "pedra_e", col=False)
        for z in (2.0, 5.6):
            for x in (s * 5.2, s * 7.2):
                janela_l(m, x, -2.5, z)
                janela_l(m, x, 2.5, z, ny=1)
    m.bloco(-4.0, 4.0, -2.5, 2.5, 6.8, 9.0, "reboco")
    for i, (x, z) in enumerate(((3.4, 4.4), (2.8, 5.4), (2.0, 6.1), (1.0, 6.5))):
        for s in (-1, 1):
            a, b = sorted((s * x, s * 4.0))
            m.bloco(a, b, -2.5, 2.5, z, 6.8, "reboco", col=False)
            for f in (-1, 1):
                a2, b2 = sorted((s * x, s * (x + 0.55)))
                m.bloco(a2, b2, f * 2.6 - 0.15, f * 2.6 + 0.15, z - 0.2, z + 0.5, "pedra_l", col=False)
    m.bloco(-8.8, 8.8, -2.8, 2.8, 9.0, 9.4, "pedra_l")
    m.bloco(-8.7, 8.7, -2.7, 2.7, 9.4, 9.9, "t_azul", col=False)
    m.bloco(-2.4, 2.4, -2.2, 2.2, 9.9, 12.2, "reboco", col=False)
    for x in (-1.3, 0.0, 1.3):
        janela_l(m, x, -2.2, 10.4, w=0.8, h=1.2)
    for i, r in enumerate((2.7, 2.5, 2.1, 1.5, 0.8)):
        m.bloco(-r, r, -r, r, 12.2 + i * 0.45, 12.65 + i * 0.45, "t_azul" if i % 2 else "t_azul2", col=False)
    m.bloco(-0.15, 0.15, -0.15, 0.15, 14.45, 15.6, "ouro", col=False)


def modelo_qg_marinha(m):
    """QG: base de pedra, dois andares, alas com torres, portão, estandartes azuis, canhões e a torre de vigia."""
    m.bloco(-17.0, 17.0, -7.0, 7.0, 0.0, 2.0, "pedra_e")
    m.bloco(-16.0, 16.0, -6.5, 6.5, 2.0, 10.0, "cimento")
    for z in (5.9, 9.4):
        m.bloco(-16.15, 16.15, -6.65, 6.65, z, z + 0.55, "marinha", col=False)
    for s in (-1, 1):
        for k in range(4):
            x = s * (5.8 + k * 2.2)
            for z in (2.8, 7.1):
                janela_l(m, x, -6.5, z)
                janela_l(m, x, 6.5, z, ny=1)
        for y in (-3.0, 0.0, 3.0):
            for z in (2.8, 7.1):
                janela_l(m, s * 16.0, y, z, nx=s, ny=0)
        a, b = sorted((s * 13.6, s * 17.4))                       # torres das alas
        m.bloco(a, b, -7.6, -4.4, 0.0, 12.0, "cimento")
        m.bloco(a - 0.2, b + 0.2, -7.8, -4.2, 12.0, 12.5, "pedra_l")
        c = (a + b) / 2
        for sx in (-1, 1):
            for sy in (-1, 1):
                m.bloco(c + sx * 1.2 - 0.14, c + sx * 1.2 + 0.14, -6.0 + sy * 1.2 - 0.14, -6.0 + sy * 1.2 + 0.14, 12.5, 14.2, "viga", col=False)
        for i, r in enumerate((1.9, 1.45, 0.9, 0.4)):
            m.bloco(c - r, c + r, -6.0 - r, -6.0 + r, 14.2 + i * 0.4, 14.6 + i * 0.4, "marinha", col=False)
        m.bloco(c - 0.06, c + 0.06, -6.06, -5.94, 15.8, 17.6, "viga", col=False)
        m.bloco(c, c + 1.4, -6.03, -5.97, 16.7, 17.5, "branco_l", col=False)
        m.bloco(c - 1.2, c + 1.2, -7.75, -7.6, 4.2, 10.8, "marinha", col=False)          # estandarte
        m.bloco(c - 0.8, c + 0.8, -7.75, -7.6, 3.6, 4.2, "marinha", col=False)
        m.bloco(c - 0.75, c + 0.75, -7.82, -7.75, 7.8, 8.1, "branco_l", col=False)
        m.bloco(c - 0.15, c + 0.15, -7.82, -7.75, 7.1, 8.8, "branco_l", col=False)
        x = s * 9.0                                               # canhões no terraço
        m.bloco(x - 0.7, x + 0.7, -5.6, -4.4, 10.0, 10.5, "viga", col=False)
        m.bloco(x - 0.35, x + 0.35, -7.2, -4.6, 10.5, 11.2, "ferro", col=False)
    x = -15.9
    while x < 15.6:                                               # ameias
        for y in (-6.5, 6.5):
            m.bloco(x, x + 0.9, y - 0.35, y + 0.35, 10.0, 10.9, "cimento", col=False)
        x += 1.8
    # portão em arco com o emblema da gaivota
    m.bloco(-4.2, 4.2, -7.4, -6.5, 0.0, 11.0, "cimento")
    m.bloco(-2.4, 2.4, -7.55, -7.4, 0.0, 4.6, "ferro", col=False)
    for i, w in enumerate((2.1, 1.6, 0.9)):
        m.bloco(-w, w, -7.55, -7.4, 4.6 + i * 0.35, 4.95 + i * 0.35, "ferro", col=False)
    for k in range(-3, 4):
        m.bloco(k * 0.6 - 0.05, k * 0.6 + 0.05, -7.62, -7.55, 0.1, 4.5, "viga", col=False)
    m.bloco(-3.2, 3.2, -7.5, -7.4, 6.2, 10.2, "branco_l", col=False)
    for s in (-1, 1):                                             # gaivota
        for u, z, w in ((0.35, 8.1, 0.7), (0.9, 8.6, 0.8), (1.55, 8.4, 0.8), (2.1, 7.9, 0.5)):
            a, b = sorted((s * (u - 0.35), s * (u - 0.35 + w)))
            m.bloco(a, b, -7.58, -7.5, z, z + 0.4, "marinha", col=False)
    m.bloco(-1.5, 1.5, -7.58, -7.5, 7.0, 7.35, "marinha", col=False)
    m.bloco(-0.3, 0.3, -7.58, -7.5, 6.7, 7.9, "marinha", col=False)
    m.bloco(-4.0, 4.0, -3.5, 3.5, 10.0, 13.0, "cimento")          # torre de vigia central
    m.bloco(-4.2, 4.2, -3.7, 3.7, 13.0, 13.4, "viga", col=False)
    m.bloco(-2.8, 2.8, -2.8, 2.8, 13.4, 15.6, "vidro", col=False)
    for k in (-2.8, -1.4, 0.0, 1.4, 2.8):
        for s in (-1, 1):
            m.bloco(k - 0.12, k + 0.12, s * 2.8 - 0.12, s * 2.8 + 0.12, 13.4, 15.6, "viga", col=False)
            m.bloco(s * 2.8 - 0.12, s * 2.8 + 0.12, k - 0.12, k + 0.12, 13.4, 15.6, "viga", col=False)
    for i, r in enumerate((3.8, 3.2, 2.4, 1.5, 0.6)):
        m.bloco(-r, r, -r, r, 15.6 + i * 0.45, 16.05 + i * 0.45, "marinha" if i % 2 == 0 else "t_azul2", col=False)
    m.bloco(-0.08, 0.08, -0.08, 0.08, 17.85, 20.6, "viga", col=False)
    m.bloco(0.0, 2.4, -0.04, 0.04, 19.3, 20.5, "branco_l", col=False)
    m.bloco(0.5, 1.9, -0.07, 0.07, 19.85, 20.05, "marinha", col=False)


MODELOS = {
    "lg_casa_azul": modelo_casa_azul,
    "lg_casa_vermelha": modelo_casa_vermelha,
    "lg_casa_verde": modelo_casa_verde,
    "lg_loja_espadas": modelo_loja_espadas,
    "lg_bar_roger": modelo_bar_roger,
    "lg_cadafalso": modelo_cadafalso,
    "lg_fonte": modelo_fonte,
    "lg_poste": modelo_poste,
    "lg_corrente": modelo_corrente,
    "lg_arco": modelo_arco,
    "lg_qg_marinha": modelo_qg_marinha,
}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
