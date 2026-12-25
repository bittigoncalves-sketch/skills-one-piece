"""CABO GÊMEO (10ª parada) — 11/12/2026. Caixas voxel; kit de `construcoes_orange_town.py`.

    blender -b --python tools/blender/construcoes_cabo.py [-- --previa] [--so=cg_farol,...]

Folhas do Codex em art_src/references/reverse_codex/ (farol, Laboon, Reverse Mountain). FRENTE em −Y → +Z no jogo.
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

PREVIAS = os.path.join(RAIZ, "art_src", "validation", "cabo_gemeo", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "cabo_gemeo")
PALETA.update({
    "caiado": ("", (0.72, 0.68, 0.58, 1), 0.0),
    "caiado2": ("", (0.58, 0.55, 0.48, 1), 0.0),
    "azul_f": ("", (0.025, 0.09, 0.35, 1), 0.0),
    "telha_f": ("", (0.4, 0.035, 0.03, 1), 0.0),
    "telha_f2": ("", (0.52, 0.065, 0.04, 1), 0.0),
    "luz_f": ("", (1.0, 0.7, 0.2, 1), 3.0),
    "ferro": ("", (0.025, 0.03, 0.045, 1), 0.0),
    "viga": ("", (0.12, 0.05, 0.018, 1), 0.0),
    "reboco": ("", (0.62, 0.45, 0.2, 1), 0.0),
    "vidro": ("", (0.03, 0.08, 0.17, 1), 0.0),
    "ouro_f": ("", (0.8, 0.5, 0.06, 1), 0.0),
    "lona": ("", (0.82, 0.76, 0.6, 1), 0.0),
    "baleia": ("", (0.012, 0.03, 0.095, 1), 0.0),
    "baleia2": ("", (0.022, 0.048, 0.13, 1), 0.0),
    "barriga": ("", (0.25, 0.34, 0.47, 1), 0.0),
    "cicatriz": ("", (0.4, 0.22, 0.17, 1), 0.0),
    "boca": ("", (0.22, 0.025, 0.04, 1), 0.0),
    "dente": ("", (0.86, 0.82, 0.7, 1), 0.0),
    "olho_b": ("", (0.88, 0.86, 0.8, 1), 0.0),
    "olho_p": ("", (0.005, 0.005, 0.008, 1), 0.0),
    "palha_f": ("", (0.9, 0.6, 0.03, 1), 0.0),
    "fita": ("", (0.55, 0.02, 0.015, 1), 0.0),
    "rocha_v": ("", (0.25, 0.055, 0.025, 1), 0.0),
    "rocha_v2": ("", (0.34, 0.09, 0.035, 1), 0.0),
    "rocha_c": ("", (0.55, 0.26, 0.09, 1), 0.0),
    "musgo": ("", (0.05, 0.2, 0.035, 1), 0.0),
    "canal": ("", (0.015, 0.3, 0.72, 1), 0.15),
    "espuma": ("", (0.7, 0.85, 0.9, 1), 0.3),
    "cais_p": ("", (0.33, 0.32, 0.3, 1), 0.0),
})


def cilindro(m, r, z0, z1, mat, col=True, cx=0.0, cy=0.0):
    """Torre redonda em voxel: três caixas cruzadas aproximam o octógono."""
    for fx, fy in ((1.0, 0.42), (0.82, 0.82), (0.42, 1.0)):
        m.bloco(cx - r * fx, cx + r * fx, cy - r * fy, cy + r * fy, z0, z1, mat, col=col)


def modelo_farol(m):
    """Farol branco com a faixa de ondas azul, lanterna acesa, telhado vermelho e a casa do Crocus à direita (+X)."""
    cx = -4.0
    cilindro(m, 5.4, 0.0, 0.8, "caiado2", cx=cx)
    z, i = 0.8, 0
    while z < 17.0:
        r = 4.8 - (z / 17.0) * 1.4
        cor = "azul_f" if 8.0 <= z < 10.6 else ("caiado" if i % 3 else "caiado2")
        cilindro(m, r, z, z + 1.0, cor, col=(i % 3 == 0), cx=cx)
        z += 1.0
        i += 1
    for k in range(5):                                           # ondas brancas na faixa
        x = cx - 2.9 + k * 1.3
        r = 4.8 - 9.3 / 17.0 * 1.4
        for dx, dz, w in ((0.0, 8.5, 1.0), (0.35, 9.0, 0.8), (0.75, 9.5, 0.45), (0.5, 9.9, 0.45)):
            m.bloco(x + dx - 0.2, x + dx - 0.2 + w * 0.6, -r - 0.12, -r + 0.05, dz, dz + 0.4, "caiado", col=False)
    for z in (3.8, 12.2):                                        # janelinhas
        r = 4.8 - (z / 17.0) * 1.4
        m.bloco(cx - 0.55, cx + 0.55, -r - 0.12, -r + 0.1, z, z + 1.5, "viga", col=False)
        m.bloco(cx - 0.38, cx + 0.38, -r - 0.18, -r + 0.1, z + 0.15, z + 1.3, "vidro", col=False)
    m.bloco(cx - 1.2, cx + 1.2, -5.15, -4.6, 0.8, 3.5, "caiado2", col=False)               # porta
    m.bloco(cx - 0.8, cx + 0.8, -5.25, -5.0, 0.8, 3.0, "viga", col=False)
    for s in (-1, 1):
        m.bloco(cx + s * 1.6 - 0.18, cx + s * 1.6 + 0.18, -5.2, -4.8, 2.2, 2.75, "luz_f", col=False)
    cilindro(m, 4.6, 17.0, 17.7, "caiado2", cx=cx)               # galeria
    for k in range(16):
        a = k * math.tau / 16
        x, y = cx + math.cos(a) * 4.3, math.sin(a) * 4.3
        m.bloco(x - 0.1, x + 0.1, y - 0.1, y + 0.1, 17.7, 18.9, "ferro", col=False)
        a2 = (k + 0.5) * math.tau / 16
        x2, y2 = cx + math.cos(a2) * 4.3, math.sin(a2) * 4.3
        m.bloco(min(x, x2) - 0.1, max(x, x2) + 0.1, min(y, y2) - 0.1, max(y, y2) + 0.1, 18.75, 18.9, "ferro", col=False)
    cilindro(m, 2.5, 17.7, 21.2, "luz_f", col=False, cx=cx)      # lanterna
    for k in range(8):
        a = k * math.tau / 8
        x, y = cx + math.cos(a) * 2.55, math.sin(a) * 2.55
        m.bloco(x - 0.12, x + 0.12, y - 0.12, y + 0.12, 17.7, 21.2, "ferro", col=False)
    for i, r in enumerate((3.5, 3.0, 2.3, 1.5, 0.7)):
        cilindro(m, r, 21.2 + i * 0.55, 21.8 + i * 0.55, "telha_f" if i % 2 == 0 else "telha_f2", col=False, cx=cx)
    m.bloco(cx - 0.08, cx + 0.08, -0.08, 0.08, 24.0, 26.2, "ouro_f", col=False)            # cata-vento em baleia
    m.bloco(cx - 0.9, cx + 0.9, -0.05, 0.05, 24.7, 24.85, "ouro_f", col=False)
    m.bloco(cx - 0.8, cx + 0.6, -0.15, 0.15, 25.7, 26.5, "azul_f", col=False)
    m.bloco(cx + 0.6, cx + 1.2, -0.1, 0.1, 26.0, 26.9, "azul_f", col=False)
    # a casa
    x0, x1, y0, y1 = 0.2, 9.4, -3.6, 3.4
    m.bloco(x0, x1, y0, y1, 0.0, 0.5, "caiado2")
    m.bloco(x0, x1, y0, y1, 0.5, 3.8, "reboco")
    for x in (x0 + 0.15, 4.8, x1 - 0.15):
        for y in (y0, y1):
            m.bloco(x - 0.15, x + 0.15, y - 0.08, y + 0.08, 0.5, 3.8, "viga", col=False)
    n = 0
    while True:
        sd = (y1 - y0) + 1.2 - n * 1.0
        if sd < 0.6:
            break
        k, x = 0, x0 - 0.2
        cy = (y0 + y1) / 2
        while x < x1 + 0.5 - 1e-6:
            e = min(x + 0.65, x1 + 0.5)
            for s in (-1, 1):
                a, b = sorted((cy + s * sd / 2, cy + s * max(sd / 2 - 0.7, 0.0)))
                m.bloco(x, e, a, b, 3.8 + n * 0.45, 4.25 + n * 0.45 - (0.0 if (k + n) % 2 else 0.05),
                        "telha_f" if (k + n) % 2 else "telha_f2", col=(n < 2))
            x, k = e, k + 1
        m.bloco(x1 - 0.25, x1, cy - max(sd / 2 - 0.7, 0.2), cy + max(sd / 2 - 0.7, 0.2), 3.8 + n * 0.45, 4.25 + n * 0.45, "reboco", col=False)
        n += 1
    m.bloco(7.0, 8.0, 1.0, 2.0, 4.5, 7.8, "caiado2", col=False)
    m.bloco(6.9, 8.1, 0.9, 2.1, 7.8, 8.1, "caiado", col=False)
    m.bloco(6.4, 7.6, y0 - 0.12, y0, 0.5, 2.8, "viga", col=False)                          # porta e vigia redonda
    for fx, fz in ((0.65, 0.35), (0.5, 0.5), (0.35, 0.65)):
        m.bloco(3.0 - fx, 3.0 + fx, y0 - 0.1, y0, 2.2 - fz, 2.2 + fz, "ouro_f", col=False)
    m.bloco(2.65, 3.35, y0 - 0.16, y0 - 0.05, 1.85, 2.55, "vidro", col=False)
    for y in (y0 - 1.7, y1 + 0.2):
        for x in (x1 + 0.2, x1 + 2.0):
            m.bloco(x - 0.1, x + 0.1, y - 0.1, y + 0.1, 0.0, 3.0, "viga", col=False)
    m.bloco(x1, x1 + 2.2, y0 - 1.8, y1 + 0.3, 2.9, 3.05, "lona", col=False)                # toldo de lona
    for bx, by in ((x1 + 0.8, y0 + 0.4), (x1 + 1.5, y0 + 1.5)):
        m.bloco(bx - 0.4, bx + 0.4, by - 0.4, by + 0.4, 0.0, 0.95, "madeira")


# ------------------------------------------------------------------ Laboon
VOX = 1.25
C_Y = 24.0                       # meio comprimento (nariz em −Y)
C_Z = 11.0                       # centro do corpo acima da base


def _secao(y):
    """(meia largura, meia altura de cima, meia altura de baixo, centro z) da baleia na posição y; None fora do corpo."""
    t = (y + C_Y) / (2 * C_Y)    # 0 no nariz, 1 na raiz da cauda
    if t < 0.0 or t > 1.0:
        return None
    if t < 0.34:                 # cabeça: quase uma esfera achatada na frente
        k = math.sqrt(max(0.0, 1.0 - ((0.34 - t) / 0.36) ** 2))
        k = 0.45 + 0.55 * k
        return (11.5 * k, 12.5 * k, 10.5 * k, C_Z)
    u = (t - 0.34) / 0.66        # corpo afinando até a cauda, que sobe
    k = 1.0 - u ** 1.5 * 0.84
    return (11.5 * k, 12.5 * k, 10.5 * k, C_Z + 7.0 * u ** 2.2)


def _dentro(x, y, z):
    s = _secao(y)
    if s is None:
        return False
    a, cima, baixo, zc = s
    h = cima if z >= zc else baixo
    return abs(x / a) ** 2.3 + abs((z - zc) / h) ** 2.3 <= 1.0


def _cor_da_baleia(x, y, z):
    s = _secao(y)
    a, cima, baixo, zc = s
    t = (y + C_Y) / (2 * C_Y)
    if t < 0.3 and zc - 5.6 <= z <= zc - 2.4:          # boca aberta
        return "boca"
    if t < 0.31 and (zc - 2.4 < z <= zc - 1.0 or zc - 7.0 <= z < zc - 5.6):
        return "dente" if int(math.floor((x + y * 0.7) / VOX)) % 2 == 0 else "caiado"
    if z < zc - 5.6:
        return "barriga"
    if t < 0.42 and z > zc + 1.5:                      # cicatrizes: duas famílias de riscos cruzados na testa
        d1 = (x + (z - zc) * 0.9 + y * 0.3) % 8.5
        d2 = (x - (z - zc) * 0.9 - y * 0.25) % 9.5
        if d1 < 1.1 or d2 < 1.0:
            return "cicatriz"
    return "baleia" if (int(math.floor(y / (VOX * 2))) + int(math.floor(z / (VOX * 2)))) % 2 else "baleia2"


def modelo_laboon(m, pintada=False):
    nx, ny, nz = int(12.5 / VOX) + 1, int(C_Y / VOX) + 1, int(30.0 / VOX)
    celulas = {}
    for ix in range(-nx, nx + 1):
        for iy in range(-ny, ny + 1):
            for iz in range(0, nz):
                x, y, z = ix * VOX, iy * VOX, iz * VOX
                if not _dentro(x, y, z):
                    continue
                casca = any(not _dentro(x + dx * VOX, y + dy * VOX, z + dz * VOX)
                            for dx, dy, dz in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)))
                if casca:
                    celulas[(ix, iy, iz)] = _cor_da_baleia(x, y, z)
    for (ix, iz) in sorted({(k[0], k[2]) for k in celulas}):          # junta fileiras de mesma cor ao longo de Y
        ys = sorted(k[1] for k in celulas if k[0] == ix and k[2] == iz)
        i = 0
        while i < len(ys):
            j = i
            cor = celulas[(ix, ys[i], iz)]
            while j + 1 < len(ys) and ys[j + 1] == ys[j] + 1 and celulas[(ix, ys[j + 1], iz)] == cor:
                j += 1
            m.bloco(ix * VOX - VOX / 2, ix * VOX + VOX / 2, ys[i] * VOX - VOX / 2, ys[j] * VOX + VOX / 2,
                    iz * VOX - VOX / 2, iz * VOX + VOX / 2, cor, col=False)
            i = j + 1
    # olhos
    for s in (-1, 1):
        y = -C_Y + 17.0
        a = _secao(y)[0]
        x = s * a * 0.98
        m.bloco(x - 0.7, x + 0.7, y - 1.3, y + 1.3, C_Z - 0.6, C_Z + 2.0, "olho_b", col=False)
        m.bloco(x + s * 0.2 - 0.7, x + s * 0.2 + 0.7, y - 0.6, y + 0.6, C_Z + 0.1, C_Z + 1.3, "olho_p", col=False)
        for k in range(6):                                              # nadadeiras
            x0 = s * (9.5 + k * 1.3)
            m.bloco(x0 - 0.8, x0 + 0.8, -6.0 + k * 0.9, 1.0 + k * 0.6, C_Z - 5.5 - k * 0.7, C_Z - 4.2 - k * 0.7, "baleia", col=False)
    # cauda: pedúnculo e dois lobos
    base_z = C_Z + 7.0
    m.bloco(-1.8, 1.8, C_Y - 1.0, C_Y + 3.0, base_z - 1.6, base_z + 2.4, "baleia", col=False)
    for s in (-1, 1):
        for k in range(7):
            x = s * (1.0 + k * 1.5)
            m.bloco(x - 0.9, x + 0.9, C_Y + 1.5 + k * 0.5, C_Y + 6.5 - k * 0.05, base_z + 1.0 + k * 0.85, base_z + 2.4 + k * 0.85,
                    "baleia" if k % 2 else "baleia2", col=False)
    if pintada:
        _bandeira_na_testa(m)


def _frente(x, z):
    """y da superfície mais à frente da cabeça em (x, z), ou None."""
    y = -C_Y - VOX
    while y < 0.0:
        if _dentro(x, y, z):
            return y
        y += VOX / 3
    return None


def _bandeira_na_testa(m):
    """A bandeira do Chapéu de Palha, torta como o Luffy pintou: ossos, caveira, chapéu com a fita."""
    passo = 0.75
    zc = C_Z + 4.6
    for i in range(-13, 14):
        for k in range(-12, 13):
            u, v = i * passo, k * passo
            cor = None
            if (abs(v - u * 0.72) < 0.9 or abs(v + u * 0.72) < 0.9) and 3.6 < abs(u) < 8.6:
                cor = "dente"
            if u * u / 22.0 + v * v / 20.0 <= 1.0 or (abs(u) < 2.8 and -6.0 < v < -2.5):
                cor = "dente"
            if (abs(abs(u) - 1.8) < 1.1 and -0.4 < v < 1.8) or (abs(u) < 0.5 and -2.2 < v < -1.0):
                cor = "olho_p"
            if abs(u) < 2.6 and abs(v + 4.2) < 0.5 and int(i) % 2 == 0:
                cor = "olho_p"
            if 2.6 < v <= 3.7 and abs(u) < 6.6:
                cor = "palha_f"
            if 3.7 < v <= 4.8 and abs(u) < 4.2:
                cor = "fita"
            if 4.8 < v and u * u / 18.0 + (v - 4.8) ** 2 / 9.0 <= 1.0:
                cor = "palha_f"
            if cor is None:
                continue
            y = _frente(u, zc + v)
            if y is not None:
                m.bloco(u - passo / 2, u + passo / 2, y - VOX, y - VOX / 4, zc + v - passo / 2, zc + v + passo / 2, cor, col=False)


def modelo_montanha(m):
    """A Red Line com o canal da Reverse Mountain no meio: 220 m de paredão, 78 m de altura."""
    rng = random.Random(1051)
    larg = 5.0
    for i in range(-22, 22):
        x0 = i * larg
        u = abs(x0 + larg / 2) / 110.0
        if abs(x0 + larg / 2) < 9.0:
            continue                                             # o vão do canal
        alto = 74.0 * (1.0 - u ** 2.2 * 0.62) + rng.uniform(-7.0, 5.0)
        for camada, (recuo, fr) in enumerate(((-14.0, 0.35), (-8.0, 0.62), (-1.0, 0.85), (6.0, 1.0))):
            h = alto * fr + rng.uniform(-3.0, 3.0)
            prof = 8.0 + rng.uniform(-1.5, 1.5)
            y0 = recuo + rng.uniform(-2.0, 2.0)
            m.bloco(x0, x0 + larg, y0, y0 + prof, -4.0, h * 0.55, "rocha_v" if rng.random() < 0.55 else "rocha_v2", col=(camada == 0))
            m.bloco(x0, x0 + larg, y0 + 0.4, y0 + prof, h * 0.55, h * 0.6, "rocha_c", col=False)
            m.bloco(x0, x0 + larg, y0 + 0.8, y0 + prof, h * 0.6, h, "rocha_v2" if rng.random() < 0.55 else "rocha_v", col=False)
            if rng.random() < 0.35:
                m.bloco(x0 + 0.8, x0 + larg - 0.8, y0 + 1.0, y0 + 4.5, h, h + 1.2, "musgo", col=False)
    # o canal: degraus de água subindo para o fundo, muros e arcos de pedra, espuma na base
    n = 26
    for k in range(n):
        t = k / n
        y0 = -17.0 + t * 30.0
        z = -1.0 + t * 78.0
        meia = 8.5 - t * 4.0
        m.bloco(-meia, meia, y0, y0 + 30.0 / n + 0.2, -4.0 if k == 0 else z - 4.0, z + 3.2, "canal", col=False)
        for s in (-1, 1):
            m.bloco(s * (meia + 0.9) - 1.1, s * (meia + 0.9) + 1.1, y0, y0 + 30.0 / n + 0.2, z - 2.0, z + 5.0, "cais_p", col=False)
            if k % 5 == 2:
                m.bloco(s * (meia + 1.0) - 1.5, s * (meia + 1.0) + 1.5, y0 - 0.6, y0 + 1.8, z - 2.0, z + 9.0, "cais_p", col=False)
        for r in range(2):                                        # riscos de espuma subindo
            x = rng.uniform(-meia + 1.0, meia - 1.0)
            m.bloco(x - 0.25, x + 0.25, y0 - 0.1, y0 + 1.0, z + 3.2, z + 3.45, "espuma", col=False)
    for _ in range(40):
        x, y = rng.uniform(-10.0, 10.0), rng.uniform(-21.0, -16.0)
        m.bloco(x - 0.8, x + 0.8, y - 0.8, y + 0.8, -1.0, rng.uniform(0.2, 1.8), "espuma", col=False)


MODELOS = {
    "cg_farol": modelo_farol,
    "cg_laboon": modelo_laboon,
    "cg_laboon_pintada": lambda m: modelo_laboon(m, True),
    "cg_montanha": modelo_montanha,
}
RUINAS = {}

_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
