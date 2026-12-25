"""ARLONG PARK e VILA COCOYASI (8ª parada) — 10/12/2026. Caixas voxel; kit de `construcoes_orange_town.py`.

    blender -b --python tools/blender/construcoes_arlong.py [-- --previa] [--so=al_torre,...]

Referências do Codex em art_src/references/arlong_codex/ (A1 parque, A2 casa/moinho/laranjal). Escala de jogo: a folha do parque
mostra 200 m; a praça tem 58 × 52 m. Peças simétricas e com a base em z = 0 (o gerador põe a CAIXA ENVOLVENTE no ponto).
Convenções de `casas_vila.py`: FRENTE em −Y → +Z no jogo.
"""
import math
import os
import random
import sys

import bpy

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")) \
    if "__file__" in globals() else "/home/gabriel-bitti/dev/skills-one-piece"
os.environ["CONSTRUCOES_OT_NAO_EXECUTAR"] = "1"
exec(open(os.path.join(RAIZ, "tools", "blender", "construcoes_orange_town.py")).read(), globals())

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "arlong_park", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "arlong_park")
PALETA.update({
    "tv": ("", (0.45, 0.035, 0.025, 1), 0.0),
    "tv2": ("", (0.62, 0.07, 0.04, 1), 0.0),
    "parede_p": ("", (0.82, 0.6, 0.2, 1), 0.0),
    "parede_m": ("", (0.82, 0.74, 0.62, 1), 0.0),
    "pedra_c": ("", (0.17, 0.18, 0.2, 1), 0.0),
    "pedra_c2": ("", (0.27, 0.28, 0.3, 1), 0.0),
    "onda": ("", (0.07, 0.22, 0.55, 1), 0.0),
    "azul_tubarao": ("", (0.09, 0.2, 0.4, 1), 0.0),
    "branco": ("", (0.88, 0.87, 0.83, 1), 0.0),
    "preto": ("", (0.012, 0.012, 0.016, 1), 0.0),
    "agua_pisc": ("", (0.01, 0.42, 0.62, 1), 0.0),
    "agua_pisc2": ("", (0.02, 0.52, 0.72, 1), 0.0),
    "palha": ("", (0.72, 0.5, 0.13, 1), 0.0),
    "palha2": ("", (0.55, 0.36, 0.08, 1), 0.0),
    "tronco": ("", (0.2, 0.09, 0.03, 1), 0.0),
    "folha": ("", (0.04, 0.2, 0.025, 1), 0.0),
    "folha2": ("", (0.09, 0.33, 0.04, 1), 0.0),
    "laranja_f": ("", (0.95, 0.32, 0.01, 1), 0.0),
    "azul_casa": ("", (0.03, 0.14, 0.24, 1), 0.0),
    "azul_casa2": ("", (0.05, 0.22, 0.34, 1), 0.0),
    "verde_j": ("", (0.04, 0.19, 0.08, 1), 0.0),
    "flor_v": ("", (0.75, 0.04, 0.06, 1), 0.0),
    "flor_r": ("", (0.8, 0.25, 0.4, 1), 0.0),
})


def beiral_chines(m, mx, my, z, cx=0.0, cy=0.0):
    """Telhado de pagode: aba larga de dois tons, degraus subindo e as quatro pontas levantadas."""
    for i in range(3):
        e = i * 0.9
        m.bloco(cx - mx + e, cx + mx - e, cy - my + e, cy + my - e, z + i * 0.38, z + (i + 1) * 0.38, "tv" if i % 2 == 0 else "tv2", col=(i == 0))
    x = -mx
    while x < mx - 0.4:                                      # canaletas das telhas
        for s in (-1, 1):
            m.bloco(cx + x, cx + x + 0.35, cy + s * my - 0.12, cy + s * my + 0.12, z - 0.08, z + 0.42, "tv2", col=False)
        x += 0.9
    y = -my
    while y < my - 0.4:
        for s in (-1, 1):
            m.bloco(cx + s * mx - 0.12, cx + s * mx + 0.12, cy + y, cy + y + 0.35, z - 0.08, z + 0.42, "tv2", col=False)
        y += 0.9
    for sx in (-1, 1):
        for sy in (-1, 1):
            for k in range(3):
                x0, y0 = cx + sx * (mx + k * 0.3), cy + sy * (my + k * 0.3)
                m.bloco(x0 - 0.35, x0 + 0.35, y0 - 0.35, y0 + 0.35, z + k * 0.32, z + 0.45 + k * 0.32, "ouro" if k == 2 else "tv", col=False)


def janelinhas(m, mx, my, z, passo=2.0):
    for eixo, meia, fora in (("x", mx, my), ("y", my, mx)):
        n = max(1, int((meia * 2 - 1.2) / passo))
        for i in range(n):
            u = -meia + (i + 0.5) * meia * 2 / n
            for s in (-1, 1):
                if eixo == "x":
                    m.bloco(u - 0.55, u + 0.55, s * fora - 0.1, s * fora + 0.1, z, z + 1.15, "madeira_escura", col=False)
                    m.bloco(u - 0.35, u + 0.35, s * fora - 0.14, s * fora + 0.14, z + 0.15, z + 0.95, "janela", col=False) if "janela" in PALETA else None
                else:
                    m.bloco(s * fora - 0.1, s * fora + 0.1, u - 0.55, u + 0.55, z, z + 1.15, "madeira_escura", col=False)


def modelo_torre(m):
    """A torre do Arlong: base de pedra, cinco andares com beirais vermelhos e a barbatana no topo."""
    m.bloco(-10.5, 10.5, -8.0, 8.0, 0.0, 0.8, "pedra_c2")
    for i in range(4):                                       # escadaria da frente
        m.bloco(-3.5, 3.5, -8.0 - (4 - i) * 0.5, -8.0, 0.0, (i + 1) * 0.2, "pedra_c2")
    z = 0.8
    for mx, my, alt in ((9.0, 6.8, 4.2), (7.4, 5.6, 3.2), (6.0, 4.6, 2.8), (4.6, 3.6, 2.6), (3.2, 2.6, 2.4)):
        m.bloco(-mx, mx, -my, my, z, z + alt, "parede_p")
        for sx in (-1, 1):
            for sy in (-1, 1):
                m.bloco(sx * mx - 0.28, sx * mx + 0.28, sy * my - 0.28, sy * my + 0.28, z, z + alt, "tv", col=False)
        m.bloco(-mx - 0.1, mx + 0.1, -my - 0.1, my + 0.1, z + alt - 0.45, z + alt - 0.2, "tv", col=False)
        janelinhas(m, mx, my, z + 0.9)
        z += alt
        beiral_chines(m, mx + 1.5, my + 1.5, z)
        z += 1.1
    # porta grande da frente
    m.bloco(-2.2, 2.2, -6.95, -6.75, 0.8, 4.2, "madeira_escura", col=False)
    for s in (-1, 1):
        m.bloco(s * 1.05 - 0.9, s * 1.05 + 0.9, -7.05, -6.9, 0.8, 3.7, "tv", col=False)
        m.bloco(s * 0.35 - 0.14, s * 0.35 + 0.14, -7.15, -7.05, 2.1, 2.4, "ouro", col=False)
    # barbatana dorsal azul
    for i in range(8):
        m.bloco(-0.35, 0.35, -2.2 + i * 0.42, 1.6 + i * 0.1, z + i * 0.5, z + (i + 1) * 0.5, "azul_tubarao", col=False)


def muro(m, x0, x1, alt=4.2):
    m.bloco(x0, x1, -0.7, 0.7, 0.0, 1.2, "pedra_c")
    m.bloco(x0, x1, -0.55, 0.55, 1.2, alt - 0.35, "parede_m")
    m.bloco(x0, x1, -0.8, 0.8, alt - 0.35, alt, "tv")
    x = x0 + 0.3
    while x < x1 - 0.2:                                      # balaustrada vermelha
        m.bloco(x - 0.1, x + 0.1, -0.1, 0.1, alt, alt + 0.65, "tv2", col=False)
        x += 0.8
    m.bloco(x0, x1, -0.14, 0.14, alt + 0.65, alt + 0.82, "tv", col=False)
    w = x0 + 0.2                                             # as ondas pintadas, nos dois lados
    while w < x1 - 1.2:
        for s in (-1, 1):
            y0, y1 = sorted((s * 0.55, s * 0.66))
            for dx, dz, lw, lh in ((0.0, 1.35, 1.9, 0.35), (0.4, 1.7, 1.0, 0.35), (0.7, 2.05, 0.8, 0.3), (1.3, 1.85, 0.35, 0.3)):
                if w + dx + lw <= x1:
                    m.bloco(w + dx, w + dx + lw, y0, y1, dz, dz + lh, "onda", col=False)
        w += 2.4


def modelo_muralha(m):
    muro(m, -4.0, 4.0)
    for s in (-1, 1):
        m.bloco(s * 3.85 - 0.25, s * 3.85 + 0.25, -0.9, 0.9, 0.0, 4.6, "pedra_c2")


def modelo_torreao(m):
    m.bloco(-2.2, 2.2, -2.2, 2.2, 0.0, 1.4, "pedra_c")
    m.bloco(-1.9, 1.9, -1.9, 1.9, 1.4, 6.2, "parede_m")
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * 1.9 - 0.25, sx * 1.9 + 0.25, sy * 1.9 - 0.25, sy * 1.9 + 0.25, 0.0, 6.2, "pedra_c2", col=False)
    m.bloco(-2.3, 2.3, -2.3, 2.3, 6.2, 6.6, "tv")
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * 1.6 - 0.18, sx * 1.6 + 0.18, sy * 1.6 - 0.18, sy * 1.6 + 0.18, 6.6, 8.6, "tv2", col=False)
    beiral_chines(m, 2.6, 2.6, 8.6)
    m.bloco(-0.3, 0.3, -0.3, 0.3, 9.7, 10.5, "ouro", col=False)


def modelo_portao(m):
    """A boca de tubarão: vão de 7 m entre pilares de pedra, arco azul com dentes e a barbatana. Muro curto dos lados."""
    for s in (-1, 1):
        m.bloco(s * 4.6 - 1.1, s * 4.6 + 1.1, -1.4, 1.4, 0.0, 5.6, "azul_tubarao")
        m.bloco(s * 4.6 - 1.25, s * 4.6 + 1.25, -1.55, 1.55, 0.0, 1.0, "pedra_c")
        m.bloco(min(s * 5.7, s * 7.0), max(s * 5.7, s * 7.0), -0.7, 0.7, 0.0, 4.2, "parede_m")
        for k in range(3):                                   # olhos
            m.bloco(s * 3.4 - 0.45, s * 3.4 + 0.45, -1.6 - k * 0.02, 1.6 + k * 0.02, 7.0, 7.9, "branco", col=False)
        m.bloco(s * 3.4 - 0.2, s * 3.4 + 0.2, -1.75, 1.75, 7.2, 7.65, "preto", col=False)
    for i, (w, z0, z1) in enumerate(((5.7, 5.4, 6.4), (5.0, 6.4, 7.4), (4.0, 7.4, 8.4), (2.8, 8.4, 9.2), (1.5, 9.2, 9.8))):
        m.bloco(-w, w, -1.35, 1.35, z0, z1, "azul_tubarao", col=False)
        m.bloco(-w + 0.4, w - 0.4, -1.45, 1.45, z0, z0 + 0.18, "onda", col=False)
    m.bloco(-4.2, 4.2, -1.5, 1.5, 5.0, 5.45, "branco", col=False)          # gengiva
    for k in range(9):                                       # dentes de cima e dos lados
        x = -3.4 + k * 0.85
        m.bloco(x - 0.28, x + 0.28, -1.45, 1.45, 4.55, 5.0, "branco", col=False)
        m.bloco(x - 0.14, x + 0.14, -1.42, 1.42, 4.15, 4.55, "branco", col=False)
    for s in (-1, 1):
        for z in (1.4, 2.6, 3.8):
            m.bloco(min(s * 3.0, s * 3.5), max(s * 3.0, s * 3.5), -1.45, 1.45, z, z + 0.55, "branco", col=False)
    for i in range(6):                                       # barbatana
        m.bloco(-0.4, 0.4, -0.9 + i * 0.22, 0.9, 9.8 + i * 0.45, 10.25 + i * 0.45, "azul_tubarao", col=False)


def modelo_piscina(m):
    """18 × 14 m: espelho d'água, raias e borda baixa. Só a borda colide. O espelho fica 0,4 m acima da base porque o chão em
    meio-blocos passa até 0,15 m dela (com 0,2 m a água sumia sob a grama)."""
    m.bloco(-9.0, 9.0, -7.0, 7.0, 0.0, 0.4, "agua_pisc", col=False)
    x = -7.5
    while x < 8.0:
        m.bloco(x - 0.12, x + 0.12, -6.4, 6.4, 0.4, 0.415, "agua_pisc2", col=False)
        x += 3.0
    for s in (-1, 1):
        m.bloco(-9.6, 9.6, s * 7.3 - 0.35, s * 7.3 + 0.35, 0.0, 0.55, "parede_m")
        m.bloco(s * 9.3 - 0.35, s * 9.3 + 0.35, -7.0, 7.0, 0.0, 0.55, "parede_m")


def modelo_quiosque(m):
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * 1.9 - 0.18, sx * 1.9 + 0.18, sy * 1.9 - 0.18, sy * 1.9 + 0.18, 0.0, 2.8, "tronco")
    for i in range(5):
        e = 2.8 - i * 0.55
        m.bloco(-e, e, -e, e, 2.8 + i * 0.35, 3.15 + i * 0.35, "palha" if i % 2 == 0 else "palha2", col=(i == 0))
    m.bloco(-0.9, 0.9, -0.9, 0.9, 0.85, 1.0, "madeira", col=False)
    m.bloco(-0.15, 0.15, -0.15, 0.15, 0.0, 0.85, "madeira_escura", col=False)


def modelo_palmeira(m):
    for k in range(12):
        d = (k / 12.0) ** 2 * 0.9
        m.bloco(d - 0.32, d + 0.32, -0.32, 0.32, k * 0.55, k * 0.55 + 0.5, "tronco", col=k < 5)
    tx, tz = 0.9, 6.6
    for a in range(7):
        ang = a * math.tau / 7
        for r in range(1, 8):
            x, y = tx + math.cos(ang) * r * 0.45, math.sin(ang) * r * 0.45
            z = tz + 0.55 - max(0, r - 3) * 0.28
            m.bloco(x - 0.34, x + 0.34, y - 0.34, y + 0.34, z, z + 0.22, "folha" if r % 2 else "folha2", col=False)
    m.bloco(tx - 0.4, tx + 0.4, -0.4, 0.4, tz - 0.15, tz + 0.55, "folha", col=False)
    m.bloco(-1.4, -1.0, -0.2, 0.2, 0.0, 0.1, "folha", col=False)       # contrapeso da caixa (centra o tronco)


def modelo_laranjeira(m):
    rng = random.Random(11)
    m.bloco(-0.25, 0.25, -0.25, 0.25, 0.0, 1.5, "tronco")
    for _ in range(70):
        x, y, z = rng.uniform(-1.25, 1.25), rng.uniform(-1.25, 1.25), rng.uniform(1.3, 3.2)
        if (x * x + y * y) / 1.9 + (z - 2.2) ** 2 / 1.1 > 1.0:
            continue
        m.bloco(x - 0.3, x + 0.3, y - 0.3, y + 0.3, z - 0.28, z + 0.28, "folha" if rng.random() < 0.5 else "folha2", col=False)
    for k in range(14):
        a, z = k * 2.4, 1.6 + (k % 5) * 0.34
        r = 1.35 - abs(z - 2.2) * 0.3
        m.bloco(math.cos(a) * r - 0.14, math.cos(a) * r + 0.14, math.sin(a) * r - 0.14, math.sin(a) * r + 0.14, z - 0.14, z + 0.14, "laranja_f", col=False)


def modelo_moinho(m):
    for i in range(4):
        r = 3.4 - i * 0.35
        z = i * 2.4
        m.bloco(-r, r, -r + 0.6, r - 0.6, z, z + 2.4, "parede_m")
        m.bloco(-r + 0.6, r - 0.6, -r, r, z, z + 2.4, "parede_m")
        m.bloco(-r - 0.08, r + 0.08, -r + 0.55, r - 0.55, z + 2.15, z + 2.4, "madeira", col=False)
        m.bloco(-r + 0.55, r - 0.55, -r - 0.08, r + 0.08, z + 2.15, z + 2.4, "madeira", col=False)
        if i:
            m.bloco(-0.4, 0.4, -r - 0.1, -r + 0.1, z + 0.7, z + 1.7, "verde_j", col=False)
    m.bloco(-3.7, 3.7, -3.7, 3.7, 0.0, 0.8, "pedra_c2")
    for i in range(5):
        r = 2.7 - i * 0.55
        m.bloco(-r, r, -r, r, 9.6 + i * 0.45, 10.05 + i * 0.45, "tv" if i % 2 == 0 else "tv2")
    m.bloco(-0.65, 0.65, -3.55, -3.25, 0.8, 2.8, "madeira_escura", col=False)
    for i in range(3):                                       # alpendre da porta
        m.bloco(-1.3 + i * 0.35, 1.3 - i * 0.35, -4.3, -3.3, 2.9 + i * 0.25, 3.15 + i * 0.25, "tv", col=False)
    zc, yv = 7.6, -3.9
    m.bloco(-0.35, 0.35, yv, -2.4, zc - 0.35, zc + 0.35, "madeira_escura", col=False)
    for ang in (45, 135, 225, 315):                          # as quatro pás em treliça
        c, s = math.cos(math.radians(ang)), math.sin(math.radians(ang))
        for k in range(2, 20):
            r = k * 0.3
            m.bloco(c * r - 0.14, c * r + 0.14, yv - 0.1, yv + 0.05, zc + s * r - 0.14, zc + s * r + 0.14, "madeira", col=False)
            if k > 5:
                for q in (0.3, 0.6, 0.9, 1.2):
                    x, z = c * r - s * q, zc + s * r + c * q
                    mm = "madeira" if q > 1.1 or k % 4 == 0 else "parede_m"
                    m.bloco(x - 0.16, x + 0.16, yv - 0.04, yv + 0.02, z - 0.16, z + 0.16, mm, col=False)
    m.bloco(-0.5, 0.5, yv - 0.2, yv, zc - 0.5, zc + 0.5, "madeira_escura", col=False)


def modelo_casa_bellemere(m):
    w, d = 9.0, 7.0
    m.bloco(-w / 2 - 0.2, w / 2 + 0.2, -d / 2 - 0.2, d / 2 + 0.2, 0.0, 0.5, "pedra_c2")
    m.bloco(-w / 2, w / 2, -d / 2, d / 2, 0.5, 3.4, "parede_m")
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * w / 2 - 0.18, sx * w / 2 + 0.18, sy * d / 2 - 0.18, sy * d / 2 + 0.18, 0.5, 3.4, "madeira", col=False)
    telhado_laranja(m, w, d, 3.4, 0.5, 0.42, 0.6, cores=("azul_casa", "azul_casa2"))
    for k in range(6):                                       # oitão
        e = k * 0.72
        if w / 2 - e < 0.4:
            break
        for s in (-1, 1):
            m.bloco(-w / 2 + e, w / 2 - e, s * d / 2 - 0.12, s * d / 2 + 0.05 * s, 3.4 + k * 0.42, 3.82 + k * 0.42, "parede_m", col=False)
    m.bloco(2.2, 3.0, 1.0, 1.9, 4.0, 6.6, "parede_m", col=False)       # chaminé
    m.bloco(2.1, 3.1, 0.9, 2.0, 6.6, 6.9, "tv", col=False)
    f = -d / 2
    m.bloco(-0.65, 0.65, f - 0.12, f, 0.5, 2.8, "madeira_escura", col=False)
    for x in (-2.8, 2.8):
        m.bloco(x - 0.6, x + 0.6, f - 0.1, f, 1.4, 2.6, "madeira_escura", col=False)
        for s in (-1, 1):
            m.bloco(x + s * 0.85 - 0.22, x + s * 0.85 + 0.22, f - 0.14, f, 1.35, 2.65, "verde_j", col=False)
        m.bloco(x - 0.7, x + 0.7, f - 0.35, f, 1.05, 1.32, "madeira", col=False)
        for k in range(5):
            m.bloco(x - 0.65 + k * 0.28, x - 0.45 + k * 0.28, f - 0.3, f - 0.08, 1.32, 1.52, ("flor_v", "flor_r")[k % 2], col=False)
    # varanda
    m.bloco(-w / 2, w / 2, f - 2.0, f, 0.0, 0.5, "madeira")
    for x in (-4.3, -1.5, 1.5, 4.3):
        m.bloco(x - 0.13, x + 0.13, f - 1.95, f - 1.7, 0.5, 2.9, "madeira", col=False)
    for i in range(3):
        m.bloco(-w / 2 - 0.3, w / 2 + 0.3, f - 2.3 + i * 0.75, f, 2.9 + i * 0.22, 3.12 + i * 0.22, "azul_casa" if i % 2 == 0 else "azul_casa2", col=False)
    for x in (-3.6, -2.4, 2.4, 3.6):
        m.bloco(x - 0.07, x + 0.07, f - 1.95, f - 1.85, 0.5, 1.3, "madeira", col=False)
    for s in (-1, 1):
        m.bloco(min(s * 1.5, s * 4.3), max(s * 1.5, s * 4.3), f - 1.95, f - 1.85, 1.25, 1.4, "madeira", col=False)
    for i in range(2):
        m.bloco(-1.2, 1.2, f - 2.9 + i * 0.45, f - 2.0, 0.0, 0.18 + i * 0.16, "madeira")


MODELOS = {
    "al_torre": modelo_torre,
    "al_portao": modelo_portao,
    "al_muralha": modelo_muralha,
    "al_torreao": modelo_torreao,
    "al_piscina": modelo_piscina,
    "al_quiosque": modelo_quiosque,
    "al_palmeira": modelo_palmeira,
    "al_laranjeira": modelo_laranjeira,
    "al_moinho": modelo_moinho,
    "al_casa_bellemere": modelo_casa_bellemere,
}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
