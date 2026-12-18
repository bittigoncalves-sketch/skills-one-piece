"""CONSTRUÇÕES PRÓPRIAS DE ORANGE TOWN (5ª ilha, arco do Buggy) — 10/12/2026. Caixas voxel, como as da Dawn e de Shells Town.

    blender -b --python tools/blender/construcoes_orange_town.py [-- --previa] [--so=ot_circo_buggy,...]

Referências do Codex em art_src/references/orange_town_codex/ (LEIA-ME.md lá). Mesmas convenções de `casas_vila.py`: X largura,
Y profundidade (FRENTE em −Y → +Z no jogo), Z acima; origem no centro da base, chão em z = 0. Saída: mapas/modelos/<id>.glb
(+ .blend em art_src/blender/orange_town/); registrar com tools/mapa_ilha/registrar_construcoes_orange_town.gd.

Escalas: as folhas são indicativas (diz o LEIA-ME). O circo tem 33 m de diâmetro e 21 m de altura (a folha sugere 43 × 25): o
picadeiro já cabe a luta do Buggy e a tenda não engole a ilha. É OCO e entra-se pela frente.
"""
import math
import os
import sys

import bpy

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")) \
    if "__file__" in globals() else "/home/gabriel-bitti/dev/skills-one-piece"
os.environ["CASAS_VILA_NAO_EXECUTAR"] = "1"
os.environ["CONSTRUCOES_DAWN_NAO_EXECUTAR"] = "1"
exec(open(os.path.join(RAIZ, "tools", "blender", "construcoes_dawn.py")).read(), globals())

TEX = os.path.join(RAIZ, "assets", "textures", "dawn_island")
PREVIAS = os.path.join(RAIZ, "art_src", "validation", "orange_town", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "orange_town")
PALETA.update({
    "lona_vermelha": ("", (0.62, 0.05, 0.04, 1), 0.0),
    "lona_creme": ("", (0.86, 0.74, 0.5, 1), 0.0),
    "ouro": ("", (0.85, 0.52, 0.05, 1), 0.0),
    "azul_circo": ("", (0.03, 0.14, 0.56, 1), 0.0),
    "azul_claro": ("", (0.07, 0.28, 0.78, 1), 0.0),
    "osso": ("", (0.88, 0.84, 0.72, 1), 0.0),
    "nariz": ("", (0.8, 0.02, 0.02, 1), 0.0),
    "tinta": ("", (0.03, 0.025, 0.03, 1), 0.0),
    "areia_picadeiro": ("", (0.55, 0.3, 0.12, 1), 0.0),
    "telha_lar": ("", (0.72, 0.17, 0.025, 1), 0.0),
    "telha_lar2": ("", (0.85, 0.27, 0.04, 1), 0.0),
    "pedra_quina": ("", (0.3, 0.31, 0.36, 1), 0.0),
    "pedra_quina2": ("", (0.42, 0.43, 0.48, 1), 0.0),
    "madeira_roda": ("", (0.16, 0.07, 0.025, 1), 0.0),
    "madeira_roda2": ("", (0.3, 0.14, 0.045, 1), 0.0),
    "ferro_canhao": ("", (0.035, 0.035, 0.045, 1), 0.0),
    "ferro_canhao2": ("", (0.075, 0.075, 0.09, 1), 0.0),
    "toldo_amarelo": ("", (0.9, 0.55, 0.05, 1), 0.0),
    "folha_hera": ("", (0.08, 0.28, 0.04, 1), 0.0),
    "flor_rosa": ("", (0.85, 0.22, 0.35, 1), 0.0),
    "flor_amarela": ("", (0.95, 0.7, 0.05, 1), 0.0),
    "racao": ("", (0.5, 0.3, 0.1, 1), 0.0),
})


# ------------------------------------------------------------------------------------------------ ferramentas
def desenho(m, linhas, cores, x, z, px, y0, y1):
    """Pixel art voxel numa face de frente: `linhas` de cima para baixo, 1 letra = 1 pixel de lado `px`, centrado em x, base em z."""
    larg = len(linhas[0]) * px
    for i, linha in enumerate(linhas):
        zi = z + (len(linhas) - 1 - i) * px
        for j, c in enumerate(linha):
            if c != ".":
                m.bloco(x - larg / 2 + j * px, x - larg / 2 + (j + 1) * px, y0, y1, zi, zi + px, cores[c], col=False)


def disco(m, r0, r1, z0, z1, mat, cel=0.8, col=False, filtro=None):
    """Anel (r0..r1) de células quadradas; une as vizinhas de mesmo material na mesma fileira. `mat` pode ser f(x, y)."""
    n = int(math.ceil(r1 / cel))
    for j in range(-n, n + 1):
        y = j * cel
        corrida = None                                      # (x0, x1, material)
        for i in range(-n, n + 2):
            x = i * cel
            r = math.hypot(x, y)
            mm = None
            if i <= n and r0 <= r < r1 and (filtro is None or filtro(x, y)):
                mm = mat(x, y) if callable(mat) else mat
            if corrida and corrida[2] != mm:
                m.bloco(corrida[0], corrida[1], y - cel / 2, y + cel / 2, z0, z1, corrida[2], col=col)
                corrida = None
            if mm:
                corrida = (corrida[0], x + cel / 2, mm) if corrida else (x - cel / 2, x + cel / 2, mm)


def gomos(x, y, n=24, cores=("lona_vermelha", "lona_creme")):
    return cores[int((math.atan2(y, x) + math.pi) / (2 * math.pi / n)) % 2]


def linha_de_blocos(m, a, b, lado, mat, passo=None):
    """Haste/corda inclinada em degraus de voxel, de `a` a `b`."""
    passo = passo or lado * 0.8
    d = math.dist(a, b)
    for k in range(int(d / passo) + 1):
        t = min(1.0, k * passo / d)
        p = [a[i] + (b[i] - a[i]) * t for i in range(3)]
        m.bloco(p[0] - lado / 2, p[0] + lado / 2, p[1] - lado / 2, p[1] + lado / 2, p[2] - lado / 2, p[2] + lado / 2, mat(k) if callable(mat) else mat, col=False)


def bandeira(m, x, y, z, comp=2.4, mat="lona_vermelha"):
    m.bloco(x - 0.1, x + 0.1, y - 0.1, y + 0.1, z, z + 2.2, "madeira_escura", col=False)
    m.bloco(x - 0.2, x + 0.2, y - 0.2, y + 0.2, z + 2.2, z + 2.5, "ouro", col=False)
    for k in range(4):                                                      # pano ondulado
        dz = (0.0, 0.12, 0.0, -0.12)[k]
        x0 = x + 0.1 + k * comp / 4
        m.bloco(x0, x0 + comp / 4, y - 0.06, y + 0.06, z + 1.1 + dz + k * 0.08, z + 2.1 + dz - k * 0.08, mat, col=False)


CAVEIRA = [
    "......ooooooooo......",
    "....oowwwwwwwwwoo....",
    "...owwwwwwwwwwwwwo...",
    "..owwwwwwwwwwwwwwwo..",
    "..owwkwkwwwwwkwkwwo..",
    "..owwwkwwwwwwwkwwwo..",
    "..owwkwkwrrrwkwkwwo..",
    "..owwwwwrrrrrwwwwwo..",
    "..owwwwwrrrrrwwwwwo..",
    "...owwwwwrrrwwwwwo...",
    "...okwkwkwkwkwkwko...",
    "....okkkkkkkkkkko....",
    "....okwkwkwkwkwko....",
    ".....oowwwwwwwoo.....",
]
CORES_CAVEIRA = {"o": "tinta", "w": "osso", "k": "tinta", "r": "nariz"}


# ------------------------------------------------------------------------------------------------ circo do Buggy
R_CIRCO = 16.0
ENTRADA = 4.4             # meia largura do vão de entrada


def _fora_da_entrada(x, y):
    return not (y < 0 and abs(x) < ENTRADA)


def modelo_circo(m):
    R = R_CIRCO
    # picadeiro (só visual: o chão é a placa) com a rosa dos ventos
    disco(m, 6.0, 6.8, 0.0, 0.18, "lona_vermelha", 0.4)
    disco(m, 0.0, 6.0, 0.0, 0.07, "areia_picadeiro", 0.8)
    for k in range(8):
        a = k * math.pi / 4
        c = 3.8 if k % 2 == 0 else 2.4
        linha_de_blocos(m, (0, 0, 0.09), (math.cos(a) * c, math.sin(a) * c, 0.09), 0.45, "lona_vermelha", 0.25)
    # arquibancada nas laterais e no fundo (3 degraus)
    atras = lambda x, y: y > -6.0 or abs(x) > 10.0
    for k, (r0, r1) in enumerate(((12.2, 13.3), (13.3, 14.4), (14.4, 15.4))):
        disco(m, r0, r1, 0.0, 0.45 * (k + 1), "madeira" if k % 2 == 0 else "madeira_escura", 0.8, col=True,
              filtro=lambda x, y: atras(x, y) and _fora_da_entrada(x, y) and abs(x) > 1.0)
    # parede de lona listrada
    disco(m, R - 0.8, R, 0.0, 9.0, gomos, 0.8, col=True, filtro=_fora_da_entrada)
    disco(m, R - 0.8, R, 6.8, 9.0, gomos, 0.8, filtro=lambda x, y: not _fora_da_entrada(x, y))
    disco(m, R - 0.9, R + 0.2, 0.0, 0.4, "madeira_escura", 0.8, filtro=_fora_da_entrada)
    # festão azul com franja dourada no alto da parede
    n = 220
    for i in range(n):
        a = -math.pi + 2 * math.pi * i / n
        x, y = math.cos(a) * (R + 0.15), math.sin(a) * (R + 0.15)
        if y < 0 and abs(x) < 7.0:
            continue
        cai = abs(math.sin(a * 14)) * 1.1
        z = 8.7 - cai
        m.bloco(x - 0.3, x + 0.3, y - 0.3, y + 0.3, z - 0.5, z + 0.35, "azul_circo" if i % 4 < 2 else "azul_claro", col=False)
        m.bloco(x - 0.28, x + 0.28, y - 0.28, y + 0.28, z - 0.8, z - 0.5, "ouro", col=False)
    # estacas e cordas em volta
    for k in range(16):
        a = -math.pi + (k + 0.5) * math.pi / 8
        c, s = math.cos(a), math.sin(a)
        if s < 0 and abs(c * R) < 9.0:
            continue
        linha_de_blocos(m, (c * (R + 3.0), s * (R + 3.0), 0.2), (c * (R + 0.3), s * (R + 0.3), 9.2), 0.3, "madeira_escura", 0.28)
        m.bloco(c * (R + 3.0) - 0.4, c * (R + 3.0) + 0.4, s * (R + 3.0) - 0.4, s * (R + 3.0) + 0.4, 0.0, 0.6, "madeira", col=True)
        m.bloco(c * (R + 0.2) - 0.35, c * (R + 0.2) + 0.35, s * (R + 0.2) - 0.35, s * (R + 0.2) + 0.35, 9.0, 9.9, "ouro", col=False)
    # telhado côncavo em anéis
    camadas, alt = 15, 0.7
    raio = lambda k: 1.6 + (R + 0.9 - 1.6) * (1 - k / camadas) ** 1.45
    for k in range(camadas):
        disco(m, max(0.0, raio(k + 1) - 0.9), raio(k), 9.0 + k * alt, 9.0 + (k + 1) * alt, gomos, 0.8)
    topo = 9.0 + camadas * alt
    # coroa azul e dourada, ponteira e bandeira
    disco(m, 1.4, 2.4, topo - 0.3, topo + 1.1, lambda x, y: gomos(x, y, 16, ("azul_circo", "azul_claro")), 0.5)
    disco(m, 1.4, 2.7, topo + 1.1, topo + 1.4, "ouro", 0.5)
    disco(m, 1.4, 2.7, topo - 0.5, topo - 0.3, "ouro", 0.5)
    disco(m, 0.0, 1.4, topo + 0.4, topo + 1.6, "lona_vermelha", 0.5)
    disco(m, 0.0, 0.7, topo + 1.6, topo + 2.4, "lona_creme", 0.5)
    bandeira(m, 0.0, 0.0, topo + 2.4, 3.6)
    # mastros internos e lampiões
    for sx in (-1, 1):
        m.bloco(sx * 8.0 - 0.3, sx * 8.0 + 0.3, 3.0, 3.6, 0.0, 12.0, "lona_vermelha")
        m.bloco(sx * 8.0 - 0.5, sx * 8.0 + 0.5, 2.8, 3.8, 0.0, 0.8, "ouro", col=False)
        m.bloco(sx * 8.0 - 0.4, sx * 8.0 + 0.4, 2.9, 3.7, 6.0, 6.7, "lampada", col=False)
    for k in range(12):
        a = k * math.pi / 6
        x, y = math.cos(a) * 6.4, math.sin(a) * 6.4
        m.bloco(x - 0.18, x + 0.18, y - 0.18, y + 0.18, 0.15, 0.5, "lampada", col=False)
    # torreões laterais com cone e bandeira, e as bandeirolas até a coroa
    for sx in (-1, 1):
        tx, ty = sx * 13.4, -10.6
        for i in range(-1, 2):
            for j in range(-1, 2):
                m.bloco(tx + i * 0.8 - 0.4, tx + i * 0.8 + 0.4, ty + j * 0.8 - 0.4, ty + j * 0.8 + 0.4, 0.0, 12.4,
                        ("lona_vermelha", "lona_creme")[(i + j) % 2])
        m.bloco(tx - 1.5, tx + 1.5, ty - 1.5, ty + 1.5, 12.4, 12.9, "ouro", col=False)
        for k in range(5):
            h = 1.5 - k * 0.3
            m.bloco(tx - h, tx + h, ty - h, ty + h, 12.9 + k * 0.5, 13.4 + k * 0.5, ("lona_vermelha", "lona_creme")[k % 2], col=False)
        bandeira(m, tx, ty, 15.4, 2.0)
        a, b = (tx, ty, 15.6), (0.0, -1.5, topo + 0.8)
        linha_de_blocos(m, a, b, 0.1, "corda", 0.1)
        for k in range(1, 16):
            t = k / 16
            p = [a[i] + (b[i] - a[i]) * t for i in range(3)]
            cor = ("lona_vermelha", "toldo_amarelo", "azul_claro")[k % 3]
            m.bloco(p[0] - 0.4, p[0] + 0.4, p[1] - 0.06, p[1] + 0.06, p[2] - 0.45, p[2] - 0.1, cor, col=False)
            m.bloco(p[0] - 0.2, p[0] + 0.2, p[1] - 0.06, p[1] + 0.06, p[2] - 0.75, p[2] - 0.45, cor, col=False)
    _fachada_do_circo(m)


def _fachada_do_circo(m):
    f = -R_CIRCO                                            # plano da frente
    # pilares em losango, vergas douradas com lâmpadas, cortinas
    for sx in (-1, 1):
        x = sx * (ENTRADA + 0.8)
        for k in range(12):
            m.bloco(x - 0.8, x + 0.8, f - 1.6, f + 0.2, k * 0.55, (k + 1) * 0.55, "lona_creme")
            larg = (0.25, 0.55, 0.25)[k % 3]
            m.bloco(x - larg, x + larg, f - 1.68, f - 1.6, k * 0.55, (k + 1) * 0.55, "lona_vermelha", col=False)
        m.bloco(x - 1.0, x + 1.0, f - 1.75, f + 0.2, 6.6, 7.2, "ouro")
        # cortina presa de lado
        for k in range(10):
            larg = 1.5 - 0.9 * math.sin(math.pi * min(1.0, k / 9.0 * 1.15))
            xa, xb = sorted((sx * ENTRADA, sx * (ENTRADA - larg)))
            m.bloco(xa, xb, f - 0.9, f - 0.4, k * 0.62, (k + 1) * 0.62, "lona_vermelha", col=False)
        m.bloco(sx * (ENTRADA - 0.75) - 0.35, sx * (ENTRADA - 0.75) + 0.35, f - 1.0, f - 0.9, 2.2, 2.6, "ouro", col=False)
    # arco
    for k in range(-14, 15):
        x = k * 0.4
        z = 6.2 + math.cos(k / 14 * math.pi / 2) * 1.3
        m.bloco(x - 0.2, x + 0.2, f - 1.5, f - 0.3, z, z + 0.8, "ouro", col=False)
        if k % 2 == 0:
            m.bloco(x - 0.14, x + 0.14, f - 1.65, f - 1.5, z + 0.25, z + 0.55, "lampada", col=False)
    # pano de fundo do letreiro, ossos cruzados, tufos azuis, caveira e chapéu
    m.bloco(-6.4, 6.4, f - 0.5, f + 0.1, 7.4, 9.2, "lona_vermelha", col=False)
    for sx in (-1, 1):
        linha_de_blocos(m, (-sx * 6.2, f - 0.9, 8.4), (sx * 6.2, f - 0.9, 15.2), 0.7, "osso", 0.45)
        for p in ((sx * 6.2, 15.2), (sx * 6.6, 14.6), (sx * 5.7, 15.7)):
            m.bloco(p[0] - 0.45, p[0] + 0.45, f - 1.35, f - 0.55, p[1] - 0.45, p[1] + 0.45, "osso", col=False)
        for (dx, dz, r) in ((5.0, 9.6, 1.1), (5.9, 10.6, 0.9), (4.4, 11.0, 0.8), (5.6, 8.8, 0.8)):
            m.bloco(sx * dx - r, sx * dx + r, f - 1.7 + (r - 1.1), f - 0.5, dz - r, dz + r, "azul_claro" if r < 1.0 else "azul_circo", col=False)
    desenho(m, CAVEIRA, CORES_CAVEIRA, 0.0, 7.9, 0.4, f - 1.9, f - 1.2)
    m.bloco(-0.6, 0.6, f - 2.3, f - 1.9, 9.5, 10.7, "nariz", col=False)                     # nariz em relevo
    for k, meia in enumerate((5.2, 4.6, 3.4, 2.4, 1.4)):                                       # chapéu listrado com aba
        z = 13.1 + k * 0.55
        x = -meia
        i = 0
        while x < meia - 1e-6:
            e = min(x + 0.8, meia)
            m.bloco(x, e, f - 2.0 + k * 0.1, f - 0.8, z, z + 0.55, "tinta" if k == 0 else ("lona_vermelha", "lona_creme")[i % 2], col=False)
            x, i = e, i + 1
    m.bloco(-5.3, 5.3, f - 2.15, f - 2.0, 13.1, 13.4, "ouro", col=False)
    # barris e caixotes ao lado da entrada
    for sx in (-1, 1):
        barril(m, sx * 7.4, f - 1.2)
        m.bloco(sx * 8.8 - 0.6, sx * 8.8 + 0.6, f - 1.7, f - 0.5, 0.0, 1.2, "madeira")
        m.bloco(sx * 8.8 - 0.65, sx * 8.8 + 0.65, f - 1.75, f - 0.45, 0.52, 0.68, "madeira_escura", col=False)


# ------------------------------------------------------------------------------------------------ canhão da Buggy Ball
CANO_PIVO = (0.0, 0.55, 2.25)
CANO_ELEVACAO = 18.0


def _disco_yz(m, x0, x1, cy, cz, r0, r1, mat, cel=0.18, col=False):
    n = int(r1 / cel) + 1
    for i in range(-n, n + 1):
        for k in range(-n, n + 1):
            y, z = i * cel, k * cel
            if r0 <= math.hypot(y, z) < r1:
                m.bloco(x0, x1, cy + y - cel / 2, cy + y + cel / 2, cz + z - cel / 2, cz + z + cel / 2, mat, col=col)


def _roda(m, sx, cy, cz, r):
    x0, x1 = sorted((sx * 1.3, sx * 1.62))
    _disco_yz(m, x0, x1, cy, cz, r - 0.28, r, "madeira_roda")
    _disco_yz(m, x0 + 0.05, x1 - 0.05, cy, cz, r - 0.45, r - 0.28, "ouro")
    for k in range(8):
        a = k * math.pi / 4
        linha_de_blocos(m, ((x0 + x1) / 2, cy, cz), ((x0 + x1) / 2, cy + math.cos(a) * (r - 0.3), cz + math.sin(a) * (r - 0.3)), 0.2, "madeira_roda2", 0.14)
    xa, xb = sorted((sx * 1.55, sx * 1.8))
    m.bloco(xa, xb, cy - 0.28, cy + 0.28, cz - 0.28, cz + 0.28, "ferro_canhao2", col=False)
    m.bloco(*sorted((sx * 1.75, sx * 1.9)), cy - 0.14, cy + 0.14, cz - 0.14, cz + 0.14, "ouro", col=False)
    m.col.append((x0, x1, cy - r * 0.9, cy + r * 0.9, 0.0, cz + r * 0.9))


def cano_canhao(mats):
    c = Modelo("Cano", mats)
    y0, y1 = -2.5, 1.0                                     # boca em −Y; origem no munhão
    def oct(ya, yb, r, mat):
        c.bloco(-r, r, ya, yb, -r * 0.42, r * 0.42, mat, col=False)
        c.bloco(-r * 0.78, r * 0.78, ya, yb, -r * 0.78, r * 0.78, mat, col=False)
        c.bloco(-r * 0.42, r * 0.42, ya, yb, -r, r, mat, col=False)
    oct(y0 + 0.3, y1, 0.74, "ferro_canhao")
    oct(y1, y1 + 0.45, 0.6, "ferro_canhao2")
    oct(y1 + 0.45, y1 + 0.7, 0.28, "ouro")
    for y in (y0, -1.3, 0.1, y1 - 0.15):
        oct(y, y + 0.22, 0.84, "ferro_canhao2" if y == y0 else "ouro")
    oct(y0 - 0.12, y0, 0.86, "ferro_canhao2")
    oct(y0 - 0.14, y0 - 0.12, 0.52, "tinta")              # a boca
    for lado in (-1, 1):                                   # bandeirolas pintadas no cano
        for k in range(6):
            y = -1.0 + k * 0.17
            cor = ("lona_vermelha", "lona_creme")[k % 2]
            xa, xb = sorted((lado * 0.74, lado * 0.77))
            c.bloco(xa, xb, y, y + 0.16, 0.12, 0.3, cor, col=False)
            c.bloco(xa, xb, y + 0.04, y + 0.12, -0.04, 0.12, cor, col=False)
    obj = c.construir()
    obj.location = CANO_PIVO
    obj.rotation_euler = (-math.radians(CANO_ELEVACAO), 0.0, 0.0)
    return obj


def modelo_canhao(m):
    # chassi em degraus, aparado de dourado
    for lado in (-1, 1):
        x0, x1 = sorted((lado * 0.8, lado * 1.15))
        for ya, yb, zt in ((-1.9, -1.3, 0.75), (-1.3, -0.7, 1.15), (-0.7, 0.0, 1.55), (0.0, 1.6, 1.85)):
            m.bloco(x0, x1, ya, yb, 0.25, zt, "lona_vermelha")
            m.bloco(x0 - 0.04, x1 + 0.04, ya, yb, zt, zt + 0.14, "ouro", col=False)
        xa, xb = sorted((lado * 1.15, lado * 1.2))
        for k in range(14):                                # festão azul no flanco
            y = -1.3 + k * 0.2
            z = 1.1 - abs(math.sin(k * math.pi / 4.5)) * 0.28
            m.bloco(xa, xb, y, y + 0.2, z - 0.1, z + 0.12, "azul_claro", col=False)
            m.bloco(xa, xb, y, y + 0.2, z - 0.2, z - 0.1, "ouro", col=False)
        m.bloco(xa, xb, -2.25, -1.9, 0.0, 0.5, "madeira_roda2", col=False)
    m.bloco(-0.8, 0.8, -1.9, 1.6, 0.25, 0.75, "madeira_roda2")
    m.bloco(-1.2, 1.2, -2.3, -1.9, 0.0, 0.45, "madeira_roda")
    # painel listrado e festão na frente
    for k in range(8):
        x = -0.8 + k * 0.2
        m.bloco(x, x + 0.2, -1.95, -1.9, 0.45, 1.05, ("lona_vermelha", "lona_creme")[k % 2], col=False)
    m.bloco(-0.9, 0.9, -2.0, -1.9, 1.05, 1.2, "ouro", col=False)
    # eixo e rodas
    m.bloco(-1.75, 1.75, 0.45, 0.65, 0.95, 1.15, "ferro_canhao2", col=False)
    for sx in (-1, 1):
        _roda(m, sx, 0.55, 1.15, 1.15)
    # tendinha atrás do cano, com bandeirinhas azuis
    for k in range(10):
        x = -1.0 + k * 0.2
        m.bloco(x, x + 0.2, 1.4, 2.0, 0.75, 2.45, ("lona_vermelha", "azul_claro", "lona_creme")[k % 3])
    m.bloco(-1.15, 1.15, 1.3, 2.1, 2.45, 2.65, "ouro", col=False)
    for k, h in enumerate((1.05, 0.82, 0.58, 0.34, 0.14)):
        m.bloco(-h, h, 1.7 - h * 0.45, 1.7 + h * 0.45, 2.65 + k * 0.18, 2.83 + k * 0.18, ("lona_vermelha", "lona_creme")[k % 2], col=False)
    m.bloco(-0.1, 0.1, 1.6, 1.8, 3.55, 3.85, "ouro", col=False)
    for sx in (-1, 1):
        m.bloco(sx * 1.1 - 0.04, sx * 1.1 + 0.04, 1.66, 1.74, 2.65, 3.4, "madeira_escura", col=False)
        m.bloco(*sorted((sx * 1.1, sx * 1.55)), 1.68, 1.72, 3.05, 3.35, "azul_claro", col=False)
    # caveira nos dois flancos (pixel art no plano YZ)
    caveira = ["o.wwwww.o", ".owwwwwo.", ".wkwwwkw.", ".wwwrwww.", "..wkwkw..", ".owwwwwo.", "o.......o"]
    for lado in (-1, 1):
        for i, linha in enumerate(caveira):
            for j, ch in enumerate(linha):
                if ch != ".":
                    y = -0.75 + j * 0.11
                    z = 0.35 + (len(caveira) - 1 - i) * 0.11
                    xa, xb = sorted((lado * 1.2, lado * 1.25))
                    m.bloco(xa, xb, y, y + 0.11, z, z + 0.11, {"o": "osso", "w": "osso", "k": "tinta", "r": "nariz"}[ch], col=False)
    m.col.append((-0.9, 0.9, -2.0, 1.2, 1.4, 3.0))


# ------------------------------------------------------------------------------------------------ casas de telha laranja
class Ruina(Modelo):
    """Modelo com buracos: cada caixa é recortada pelos volumes de `buracos` (visual e colisão), em até 6 pedaços."""

    def __init__(self, nome, mats, buracos):
        super().__init__(nome, mats)
        self.buracos = buracos

    def bloco(self, x0, x1, y0, y1, z0, z1, mat, col=True, _de=0):
        for n in range(_de, len(self.buracos)):
            a0, a1, b0, b1, c0, c1 = self.buracos[n]
            if x1 <= a0 or x0 >= a1 or y1 <= b0 or y0 >= b1 or z1 <= c0 or z0 >= c1:
                continue
            ix0, ix1, iy0, iy1 = max(x0, a0), min(x1, a1), max(y0, b0), min(y1, b1)
            for p in ((x0, a0, y0, y1, z0, z1), (a1, x1, y0, y1, z0, z1), (ix0, ix1, y0, b0, z0, z1), (ix0, ix1, b1, y1, z0, z1),
                      (ix0, ix1, iy0, iy1, z0, c0), (ix0, ix1, iy0, iy1, c1, z1)):
                if p[1] - p[0] > 1e-4 and p[3] - p[2] > 1e-4 and p[5] - p[4] > 1e-4:
                    self.bloco(*p, mat, col, n + 1)
            return
        super().bloco(x0, x1, y0, y1, z0, z1, mat, col)


def telhado_laranja(m, w, d, z, passo=0.45, altura=0.45, beiral=0.55, cores=("telha_lar", "telha_lar2")):
    """Duas águas (cumeeira em Y, oitão na frente) com telhas de dois tons em xadrez."""
    n = 0
    while True:
        sw = w + beiral * 2 - n * passo * 2
        if sw < 0.7:
            break
        z0, z1 = z + n * altura, z + (n + 1) * altura
        faixa = passo * 2 + 0.1
        lados = [(-sw / 2, sw / 2)] if sw <= faixa * 2 + 0.2 else [(-sw / 2, -sw / 2 + faixa), (sw / 2 - faixa, sw / 2)]
        for a, b in lados:
            y, k = -d / 2 - beiral, 0
            while y < d / 2 + beiral - 1e-6:
                e = min(y + 0.5, d / 2 + beiral)
                m.bloco(a, b, y, e, z0, z1 - (0.0 if (k + n) % 2 else 0.06), cores[(k + n) % 2], col=(n < 2))
                y, k = e, k + 1
        if len(lados) == 2:
            ow = sw / 2 - faixa
            for y0, y1 in ((-d / 2, -d / 2 + ESP), (d / 2 - ESP, d / 2)):
                m.bloco(-ow, ow, y0, y1, z0, z1, "reboco", col=False)
            for y0, y1 in ((-d / 2 - 0.07, -d / 2), (d / 2, d / 2 + 0.07)):
                m.bloco(-0.11, 0.11, y0, y1, z0, z1, "madeira_escura", col=False)
                if n == 2:
                    m.bloco(-ow, ow, y0, y1, z0, z0 + 0.18, "madeira_escura", col=False)
        n += 1
    m.bloco(-0.22, 0.22, -d / 2 - beiral, d / 2 + beiral, z + n * altura, z + n * altura + 0.2, cores[0], col=False)
    return z + n * altura


def quinas(m, w, d, z0, z1):
    """Pedras de canto alternadas."""
    z, k = z0, 0
    while z < z1 - 1e-6:
        e = min(z + 0.45, z1)
        larg = 0.65 if k % 2 == 0 else 0.4
        for sx in (-1, 1):
            for sy in (-1, 1):
                x = sorted((sx * (w / 2 + 0.07), sx * (w / 2 - larg)))
                y = sorted((sy * (d / 2 + 0.07), sy * (d / 2 - (1.05 - larg))))
                m.bloco(x[0], x[1], y[0], y[1], z, e - 0.04, ("pedra_quina", "pedra_quina2")[k % 2], col=False)
        z, k = e, k + 1


def porta_fechada(m, d, x=0.0, arco=False):
    f = -d / 2
    m.bloco(x - 0.62, x + 0.62, f - 0.07, f, PISO, PISO + 2.3, "porta", col=False)
    mold = "pedra_quina2" if arco else "madeira_escura"
    for s in (-1, 1):
        m.bloco(x + s * 0.75 - 0.14, x + s * 0.75 + 0.14, f - 0.14, f, PISO, PISO + 2.3, mold, col=False)
    m.bloco(x - 0.9, x + 0.9, f - 0.14, f, PISO + 2.3, PISO + 2.6, mold, col=False)
    if arco:
        m.bloco(x - 0.55, x + 0.55, f - 0.14, f, PISO + 2.6, PISO + 2.85, mold, col=False)
    m.bloco(x + 0.3, x + 0.42, f - 0.12, f - 0.07, PISO + 1.05, PISO + 1.2, "latao", col=False)
    m.bloco(x - 1.0, x + 1.0, f - 0.8, f - 0.15, -0.4, 0.15, "pedra")


def floreira(m, x0, x1, y0, y1, z):
    m.bloco(x0, x1, y0, y1, z, z + 0.3, "madeira", col=False)
    x, k = x0 + 0.05, 0
    while x < x1 - 0.15:
        m.bloco(x, x + 0.18, y0 + 0.05, y1 - 0.05, z + 0.3, z + 0.44 + (k % 2) * 0.08, ("folha_hera", "flor_amarela", "folha_hera", "flor_rosa")[k % 4], col=False)
        x, k = x + 0.2, k + 1


def janela(m, x, y, z, face, flores=False):
    janela_falsa(m, x, y, z, face, 0.8, 1.05)
    s = -1 if face[1] == "-" else 1
    if face[0] == "y":                                          # cruzeta e floreira
        m.bloco(x - 0.04, x + 0.04, min(y, y + s * 0.1), max(y, y + s * 0.1), z, z + 1.05, "madeira_escura", col=False)
        m.bloco(x - 0.4, x + 0.4, min(y, y + s * 0.1), max(y, y + s * 0.1), z + 0.5, z + 0.58, "madeira_escura", col=False)
        if flores:
            m.bloco(x - 0.55, x + 0.55, min(y, y + s * 0.38), max(y, y + s * 0.38), z - 0.38, z - 0.12, "madeira", col=False)
            for k in range(6):
                xx = x - 0.5 + k * 0.19
                m.bloco(xx, xx + 0.16, min(y + s * 0.12, y + s * 0.34), max(y + s * 0.12, y + s * 0.34), z - 0.12, z + 0.02 + (k % 2) * 0.07,
                        ("folha_hera", "flor_amarela")[k % 2], col=False)
    else:
        m.bloco(min(x, x + s * 0.1), max(x, x + s * 0.1), y - 0.04, y + 0.04, z, z + 1.05, "madeira_escura", col=False)


def corpo_da_casa(m, w, d, h):
    """Casa fechada (cenário): embasamento de pedra, paredes de reboco ocas, quinas, cinta de madeira. Devolve o topo."""
    m.bloco(-w / 2 - 0.15, w / 2 + 0.15, -d / 2 - 0.15, d / 2 + 0.15, -0.9, 0.15, "pedra")
    m.bloco(-w / 2 + ESP, w / 2 - ESP, -d / 2 + ESP, d / 2 - ESP, 0.15, PISO, "piso")
    z1 = PISO + h
    parede(m, "x", -d / 2, -d / 2 + ESP, -w / 2, w / 2, 0.0, z1, "reboco")
    parede(m, "x", d / 2 - ESP, d / 2, -w / 2, w / 2, 0.0, z1, "reboco")
    for a, b in ((-w / 2, -w / 2 + ESP), (w / 2 - ESP, w / 2)):
        parede(m, "y", a, b, -d / 2 + ESP, d / 2 - ESP, 0.0, z1, "reboco")
    quinas(m, w, d, 0.15, z1)
    m.bloco(-w / 2 - 0.1, w / 2 + 0.1, -d / 2 - 0.1, d / 2 + 0.1, z1, z1 + 0.2, "madeira_escura")
    if h > 4.0:                                                  # cinta entre os andares, só nas faces
        for y0, y1 in ((-d / 2 - 0.08, -d / 2), (d / 2, d / 2 + 0.08)):
            m.bloco(-w / 2, w / 2, y0, y1, PISO + 3.0, PISO + 3.2, "madeira_escura", col=False)
        for x0, x1 in ((-w / 2 - 0.08, -w / 2), (w / 2, w / 2 + 0.08)):
            m.bloco(x0, x1, -d / 2, d / 2, PISO + 3.0, PISO + 3.2, "madeira_escura", col=False)
    return z1 + 0.2


def _lados(m, w, d, alturas):
    for z in alturas:
        for sx, face in ((-1, "x-"), (1, "x+")):
            janela(m, sx * w / 2, 0.8, z, face)
        for x in (-1.7, 1.7):
            janela(m, x, d / 2, z, "y+")


def casa_a(m):
    """Casa com venda: toldo vermelho e branco, 2 andares."""
    w, d = 7.4, 6.4
    topo = corpo_da_casa(m, w, d, 5.4)
    telhado_laranja(m, w, d, topo)
    chamine(m, -w / 2 + 1.3, 0.8, topo, topo + 3.4)
    porta_fechada(m, d, 1.6)
    janela_falsa(m, -1.5, -d / 2, 1.2, "y-", 2.4, 1.4)
    for x in (-2.1, -1.5, -0.9):
        m.bloco(x - 0.04, x + 0.04, -d / 2 - 0.1, -d / 2, 1.2, 2.6, "madeira_escura", col=False)
    faixas_de_toldo(m, -3.2, 2.7, -d / 2 - 1.1, -d / 2, 2.95, 3.12, cores=("lona_vermelha", "lona_creme"), largura=0.5)
    faixas_de_toldo(m, -3.2, 2.7, -d / 2 - 1.16, -d / 2 - 1.06, 2.7, 2.95, cores=("lona_vermelha", "lona_creme"), largura=0.5)
    for x in (-1.7, 1.7):
        janela(m, x, -d / 2, 4.1, "y-", True)
    janela(m, 0.0, -d / 2, topo + 0.25, "y-")
    _lados(m, w, d, (1.2, 4.1))
    barril(m, -w / 2 + 0.1, -d / 2 - 0.55)
    m.bloco(w / 2 - 0.9, w / 2 - 0.1, -d / 2 - 0.9, -d / 2 - 0.15, 0.0, 0.75, "madeira")


def casa_b(m):
    """Sobrado alto: porta em arco de pedra, duas trapeiras no telhado."""
    w, d = 7.0, 6.2
    topo = corpo_da_casa(m, w, d, 6.2)
    telhado_laranja(m, w, d, topo)
    chamine(m, -w / 2 + 1.2, 0.6, topo, topo + 3.6)
    porta_fechada(m, d, 0.0, True)
    for x in (-2.2, 2.2):
        janela(m, x, -d / 2, 1.2, "y-", True)
        janela(m, x * 0.7, -d / 2, 4.2, "y-")
    for sx in (-1, 1):                                            # trapeiras
        x = sx * 1.45
        m.bloco(x - 0.55, x + 0.55, -d / 2 - 0.4, -d / 2 + 0.5, topo + 0.45, topo + 1.55, "reboco", col=False)
        janela_falsa(m, x, -d / 2 - 0.4, topo + 0.6, "y-", 0.6, 0.8)
        for k, h in enumerate((0.75, 0.5, 0.25)):
            m.bloco(x - h, x + h, -d / 2 - 0.55, -d / 2 + 0.7, topo + 1.55 + k * 0.25, topo + 1.8 + k * 0.25, ("telha_lar", "telha_lar2")[k % 2], col=False)
    _lados(m, w, d, (1.2, 4.2))
    m.bloco(-w / 2 - 0.9, -w / 2, -d / 2 + 0.2, -d / 2 + 0.3, 3.6, 3.7, "ferro", col=False)      # varal com panos
    for k in range(3):
        m.bloco(-w / 2 - 0.85 + k * 0.3, -w / 2 - 0.65 + k * 0.3, -d / 2 + 0.22, -d / 2 + 0.28, 2.7, 3.6, ("azul_claro", "lona_creme")[k % 2], col=False)
    barril(m, w / 2 + 0.3, -d / 2 + 0.4)


def casa_c(m):
    """Casa térrea de enxaimel com alpendre."""
    w, d = 7.6, 6.0
    topo = corpo_da_casa(m, w, d, 3.4)
    telhado_laranja(m, w, d, topo)
    chamine(m, -w / 2 + 1.3, 0.4, topo, topo + 3.2)
    porta_fechada(m, d, 0.0)
    for k, h in enumerate((1.3, 1.0)):
        m.bloco(-h, h, -d / 2 - 0.9 + k * 0.4, -d / 2, 3.0 + k * 0.22, 3.22 + k * 0.22, ("telha_lar", "telha_lar2")[k], col=False)
    for x in (-2.4, 2.4):
        janela(m, x, -d / 2, 1.2, "y-", True)
    janela(m, 0.0, -d / 2, topo + 0.5, "y-")
    for x in (-3.6, -1.25, 1.25, 3.6):
        m.bloco(x - 0.1, x + 0.1, -d / 2 - 0.07, -d / 2, 0.15, topo, "madeira_escura", col=False)
    _lados(m, w, d, (1.2,))
    barril(m, -w / 2 + 0.2, -d / 2 - 0.55)
    m.bloco(w / 2 - 0.9, w / 2 - 0.1, -d / 2 - 0.9, -d / 2 - 0.15, 0.0, 0.7, "madeira")


def _entulho(m, w, d, cx, semente):
    """Monte de pedras e telhas caídas diante do buraco, e vigas partidas lá dentro."""
    import random
    rng = random.Random(semente)
    for k in range(46):
        r = rng.uniform(0.16, 0.42)
        x = cx + rng.gauss(0.0, 1.1)
        y = -d / 2 - abs(rng.gauss(0.25, 0.6))
        alto = max(0.0, 0.5 - abs(x - cx) * 0.22) * rng.random()
        mat = ("pedra_quina", "pedra_quina2", "reboco", "telha_lar", "madeira_escura")[rng.randrange(5)]
        m.bloco(x - r, x + r, y - r, y + r, alto, alto + r * rng.uniform(0.8, 1.5), mat, col=False)
    m.col.append((cx - 1.4, cx + 1.4, -d / 2 - 1.0, -d / 2, 0.0, 0.4))
    for (a, b) in (((cx - 1.9, -d / 2 + 0.6, 3.5), (cx + 1.2, -d / 2 + 1.4, 2.3)), ((cx - 0.6, -d / 2 + 2.0, 5.4), (cx + 1.8, -d / 2 + 0.7, 3.9))):
        linha_de_blocos(m, a, b, 0.24, "madeira_escura", 0.18)


def _buracos(cx, cz, d, w):
    """Buraco de bala de canhão (irregular) na frente e um rombo no telhado de trás."""
    f = -d / 2
    furos = [(cx - 1.3, cx + 1.3, f - 1.3, f + ESP + 0.2, cz - 0.7, cz + 0.7), (cx - 0.8, cx + 0.8, f - 1.3, f + ESP + 0.2, cz - 1.4, cz + 1.4),
             (cx - 1.7, cx - 0.9, f - 1.3, f + ESP + 0.2, cz - 0.2, cz + 0.5), (cx + 0.9, cx + 1.65, f - 1.3, f + ESP + 0.2, cz - 0.9, cz + 0.1)]
    telhado = [(cx - 0.4, w, f - 1.3, f + 2.2, cz + 2.0, 20.0), (cx + 0.3, w, f + 2.2, f + 3.0, cz + 2.45, 20.0), (-w, cx - 0.4, d / 2 - 1.6, d, cz + 2.6, 20.0)]
    return furos + telhado


# ------------------------------------------------------------------------------------------------ loja de ração do Chouchou
def modelo_loja(m):
    w, d = 6.4, 5.6
    topo = corpo_da_casa(m, w, d, 3.1)
    f = -d / 2
    telhado_laranja(m, w, d, topo, 0.4, 0.4)
    chamine(m, w / 2 - 1.1, 0.8, topo, topo + 3.0)
    porta_fechada(m, d, 1.75, True)
    # vitrine com sacos de ração
    janela_falsa(m, -1.3, f, 0.85, "y-", 2.5, 1.7)
    for linha, z in enumerate((1.0, 1.6)):
        for k in range(4):
            x = -2.25 + k * 0.64
            m.bloco(x - 0.24, x + 0.24, f - 0.14, f - 0.07, z, z + 0.46, ("racao", "lona_creme", "toldo_amarelo", "lona_vermelha")[(k + linha) % 4], col=False)
            m.bloco(x - 0.08, x + 0.08, f - 0.16, f - 0.14, z + 0.16, z + 0.3, "tinta", col=False)
    for x in (-1.94, -0.66):
        m.bloco(x - 0.03, x + 0.03, f - 0.18, f - 0.07, 0.85, 2.55, "madeira_escura", col=False)
    floreira(m, -2.6, 0.0, f - 0.5, f - 0.1, 0.38)
    faixas_de_toldo(m, -2.8, 0.3, f - 1.0, f, 2.85, 3.02, cores=("toldo_amarelo", "lona_creme"), largura=0.44)
    faixas_de_toldo(m, -2.8, 0.3, f - 1.06, f - 0.96, 2.62, 2.85, cores=("toldo_amarelo", "lona_creme"), largura=0.44)
    # placa com tigela e osso
    m.bloco(0.75, 2.85, f - 0.22, f - 0.08, 2.95, 4.25, "madeira", col=False)
    desenho(m, [
        "oooooooooooooooo",
        "o......cccc....o",
        "o....cccccccc..o",
        "o..rrrrrrrrrrr.o",
        "o..rrbwwwwbrrr.o",
        "o...rrrrrrrrr..o",
        "o....rrrrrrr...o",
        "oooooooooooooooo",
    ], {"o": "ouro", "c": "racao", "r": "nariz", "w": "osso", "b": "osso"}, 1.8, 3.05, 0.13, f - 0.3, f - 0.22)
    # quadro de giz com a pata
    m.bloco(-3.35, -2.35, f - 1.15, f - 1.0, 0.0, 1.15, "madeira_escura", col=False)
    desenho(m, [".w.w.", "w...w", ".www.", "wwwww", ".w.w."], {"w": "osso"}, -2.85, 0.35, 0.13, f - 1.18, f - 1.15)
    janela(m, -0.1, f, topo + 0.45, "y-", True)
    # lampião, flores, barril e hera
    m.bloco(2.75, 2.85, f - 0.3, f, 2.3, 2.38, "ferro", col=False)
    m.bloco(2.68, 2.92, f - 0.42, f - 0.18, 1.95, 2.3, "lampada", col=False)
    barril(m, w / 2 + 0.1, f - 0.55)
    for k in range(7):
        m.bloco(w / 2 - 0.2 + (k % 3) * 0.2, w / 2 + (k % 3) * 0.2, f - 0.7 + (k % 2) * 0.2, f - 0.5 + (k % 2) * 0.2, 1.0, 1.15 + (k % 2) * 0.1,
                ("flor_amarela", "folha_hera", "flor_rosa")[k % 3], col=False)
    import random
    rng = random.Random(7)
    for k in range(60):                                          # hera subindo pelo canto esquerdo
        z = rng.uniform(0.3, 3.9)
        x = -w / 2 - 0.1 + abs(rng.gauss(0.0, 0.2 + z * 0.07))
        r = rng.uniform(0.07, 0.14)
        m.bloco(x - r, x + r, f - 0.14, f - 0.06, z - r, z + r, "folha_hera", col=False)
    for sx, face in ((-1, "x-"), (1, "x+")):
        janela(m, sx * w / 2, 0.3, 1.2, face)
    for x in (-1.5, 1.5):
        janela(m, x, d / 2, 1.2, "y+", True)
    janela(m, 0.0, d / 2, topo + 0.45, "y+")


MODELOS = {
    "ot_circo_buggy": modelo_circo,
    "ot_canhao_buggy": modelo_canhao,
    "ot_loja_chouchou": modelo_loja,
    "ot_casa_toldo": casa_a,
    "ot_casa_sobrado": casa_b,
    "ot_casa_enxaimel": casa_c,
    "ot_ruina_toldo": casa_a,
    "ot_ruina_sobrado": casa_b,
    "ot_ruina_enxaimel": casa_c,
}
RUINAS = {"ot_ruina_toldo": (0.9, 4.2, 7.4, 6.4), "ot_ruina_sobrado": (-0.3, 4.4, 7.0, 6.2), "ot_ruina_enxaimel": (1.3, 2.3, 7.6, 6.0)}  # cx, cz, w, d


def fotografar(id_):
    import mathutils
    scene = bpy.context.scene
    try:
        scene.render.engine = "BLENDER_WORKBENCH"
    except TypeError:
        pass
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "TEXTURE"
    scene.render.resolution_x = scene.render.resolution_y = 800
    visiveis = [o for o in scene.objects if o.type == "MESH" and not o.hide_render and o.name != "Colisao"]
    bpy.context.view_layer.update()
    pts = [o.matrix_world @ mathutils.Vector(c) for o in visiveis for c in o.bound_box]
    lo = mathutils.Vector([min(p[i] for p in pts) for i in range(3)])
    hi = mathutils.Vector([max(p[i] for p in pts) for i in range(3)])
    centro = (lo + hi) / 2
    dims = max(hi - lo)
    cam_data = bpy.data.cameras.new("cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = dims * 1.3
    cam_data.clip_end = 1000.0
    cam = bpy.data.objects.new("cam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    for nome, v in (("frente", (0.7, -1.3, 0.4)), ("costas", (-0.9, 1.2, 0.5))):
        cam.location = centro + mathutils.Vector(v) * dims
        cam.rotation_euler = (centro - cam.location).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = os.path.join(PREVIAS, "%s_%s.png" % (id_, nome))
        bpy.ops.render.render(write_still=True)


def gerar(ids=None, previa=False):
    os.makedirs(PREVIAS, exist_ok=True)
    os.makedirs(FONTES, exist_ok=True)
    for id_, fn in MODELOS.items():
        if ids and id_ not in ids:
            continue
        limpar()
        mats = materiais()
        if id_ in RUINAS:
            cx, cz, w, d = RUINAS[id_]
            m = Ruina(id_, mats, _buracos(cx, cz, d, w))
            fn(m)
            livre = Modelo.bloco                             # o entulho cai FORA do recorte
            m.bloco = lambda *a, **k: livre(m, *a, **k)
            _entulho(m, w, d, cx, len(id_))
        else:
            m = Modelo(id_, mats)
            fn(m)
        obj = m.construir()
        col = m.construir_colisao()
        col.hide_render = True
        extras = [cano_canhao(mats)] if id_ == "ot_canhao_buggy" else []
        exportar(id_, obj, col, extras)
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(FONTES, id_ + ".blend"))
        print("OT_CONSTRUCAO", id_, "caixas:", len(m.verts) // 8, "colisao:", len(m.col), "dims:", tuple(round(v, 2) for v in obj.dimensions))
        if previa:
            fotografar(id_)


_args = [] if os.environ.get("CONSTRUCOES_OT_NAO_EXECUTAR") else (sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
if not os.environ.get("CONSTRUCOES_OT_NAO_EXECUTAR"):
    gerar(_so, previa="--previa" in _args)
