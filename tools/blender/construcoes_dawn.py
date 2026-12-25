"""CONSTRUÇÕES PRÓPRIAS DA VILA FOOSHA (DAWN ISLAND) — 03/12/2026. Caixas voxel, colisão própria, portas/janelas articuladas.

    blender -b --python tools/blender/construcoes_dawn.py [-- --previa] [--so=dawn_moinho,...]

Referências do Codex (lote A) em art_src/references/dawn_island_codex/: foosha_moinho_tres_vistas.png,
foosha_partys_bar_tres_vistas.png + _interior.png, foosha_casas_variantes.png (4ª = casa do prefeito), foosha_cais_e_bote.png.
Texturas do Codex em assets/textures/dawn_island/ (madeira, telha, pedra, pano_moinho); reboco/piso/porta vêm da vila inicial.
Reaproveita o construtor de `casas_vila.py` (Modelo, parede, casca, móveis, peças móveis, exportar) — mesmas convenções:
X largura, Y profundidade (FRENTE/porta em −Y → +Z no jogo), Z acima; origem no centro da base, chão externo em z = 0.
Saída: mapas/modelos/<id>.glb (+ .blend em art_src/blender/dawn_island/); registrar com tools/mapa_ilha/registrar_construcoes_dawn.gd.
O moinho exporta as PÁS como objeto próprio (`Helice`, origem no eixo) para o jogo poder girá-las.
"""
import math
import os
import sys

import bpy

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")) \
    if "__file__" in globals() else "/home/gabriel-bitti/dev/skills-one-piece"
os.environ["CASAS_VILA_NAO_EXECUTAR"] = "1"
exec(open(os.path.join(RAIZ, "tools", "blender", "casas_vila.py")).read(), globals())

# Texturas da Dawn Island (Codex); as que a Dawn não tem continuam as da vila inicial.
TEX = os.path.join(RAIZ, "assets", "textures", "dawn_island")
PREVIAS = os.path.join(RAIZ, "art_src", "validation", "dawn_island", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "dawn_island")
_VI = "../vila_inicial/"
PALETA.update({
    "madeira": ("madeira.png", (0.6, 0.39, 0.22, 1), 0.0),
    "madeira_escura": ("madeira.png", (0.36, 0.23, 0.13, 1), 0.0),
    "pedra": ("pedra.png", (0.66, 0.63, 0.57, 1), 0.0),
    "telha": ("telha.png", (0.75, 0.38, 0.27, 1), 0.0),
    "reboco": (_VI + "reboco_claro.png", (0.9, 0.84, 0.7, 1), 0.0),
    "piso": (_VI + "piso_de_tabua.png", (0.62, 0.45, 0.27, 1), 0.0),
    "porta": (_VI + "porta_madeira.png", (0.52, 0.34, 0.18, 1), 0.0),
    "veneziana": (_VI + "veneziana.png", (0.32, 0.21, 0.12, 1), 0.0),
    "tampa_bau": (_VI + "bau_tampa.png", (0.52, 0.34, 0.18, 1), 0.0),
    "placa": ("placa_partys_bar.png", (0.85, 0.72, 0.45, 1), 0.0),   # letreiro do Codex, 128×32 (4:1)
    "pano": ("pano_moinho.png", (0.9, 0.86, 0.76, 1), 0.0),
    "pedra_clara": ("pedra.png", (0.86, 0.82, 0.72, 1), 0.0),  # torre do moinho: a pedra clara do Codex
    "telha_azul": ("", (0.24, 0.38, 0.62, 1), 0.0),         # a textura de telha da Dawn é vermelha
    "musgo": ("", (0.36, 0.52, 0.22, 1), 0.0),
    "telha_gasta": ("", (0.55, 0.3, 0.24, 1), 0.0),            # remendos do telhado da Dadan
    "casca": ("", (0.4, 0.27, 0.16, 1), 0.0),                   # tronco e galhos
    "folhas": ("", (0.38, 0.64, 0.22, 1), 0.0),
    "folhas_escuras": ("", (0.27, 0.5, 0.17, 1), 0.0),
    "corda": ("", (0.8, 0.68, 0.42, 1), 0.0),
    "copo_vermelho": ("", (0.8, 0.25, 0.2, 1), 0.0),
    "copo_azul": ("", (0.25, 0.4, 0.75, 1), 0.0),
    "copo_amarelo": ("", (0.92, 0.72, 0.2, 1), 0.0),
    "musgo_escuro": ("", (0.26, 0.4, 0.17, 1), 0.0),
    "vidro": ("", (0.32, 0.45, 0.62, 1), 0.0),
    "peixe_vermelho": ("", (0.86, 0.42, 0.36, 1), 0.0),
    "peixe_azul": ("", (0.5, 0.62, 0.78, 1), 0.0),
    "gelo": ("", (0.85, 0.92, 0.96, 1), 0.0),
    "flor": ("", (0.95, 0.9, 0.95, 1), 0.0),
})


def faixas_de_toldo(m, x0, x1, y0, y1, z0, z1, cores=("tecido", "pano"), largura=0.6, eixo="x"):
    """Toldo listrado: faixas alternadas ao longo de `eixo`. Só visual."""
    a0, a1 = (x0, x1) if eixo == "x" else (y0, y1)
    k, s = 0, a0
    while s < a1 - 1e-6:
        e = min(s + largura, a1)
        if eixo == "x":
            m.bloco(s, e, y0, y1, z0, z1, cores[k % 2], col=False)
        else:
            m.bloco(x0, x1, s, e, z0, z1, cores[k % 2], col=False)
        s, k = e, k + 1


def telhado_frontal(m, w, d, z, mat="telha", passo=0.5, altura=0.45, beiral=0.6, oitao="reboco"):
    """Telhado de duas águas com a CUMEEIRA ao longo de Y (o oitão fica na frente, como no Partys Bar). Preenche o oitão."""
    n = 0
    faixa = passo * 2 + 0.15            # largura da telha em cada degrau: só a CASCA do telhado; o oitão aparece por dentro
    while True:
        sw = w + beiral * 2 - n * passo * 2
        if sw < 0.8:
            break
        z0, z1 = z + n * altura, z + (n + 1) * altura
        if sw <= faixa * 2 + 0.3:
            m.bloco(-sw / 2, sw / 2, -d / 2 - beiral, d / 2 + beiral, z0, z1, mat, col=False)
        else:
            for sx in (-1, 1):
                a, b = sorted((sx * sw / 2, sx * (sw / 2 - faixa)))
                m.bloco(a, b, -d / 2 - beiral, d / 2 + beiral, z0, z1, mat, col=(n < 2))
            ow = sw - faixa * 2 + 0.1
            if oitao:
                for y0, y1 in ((-d / 2 - 0.02, -d / 2 + ESP), (d / 2 - ESP, d / 2 + 0.02)):
                    m.bloco(-ow / 2, ow / 2, y0, y1, z0, z1, oitao, col=False)
                # enxaimel do oitão: viga central e travessa
                m.bloco(-0.12, 0.12, -d / 2 - 0.08, -d / 2 - 0.02, z0, z1, "madeira_escura", col=False)
            m.bloco(-ow / 2, ow / 2, -d / 2 + ESP, d / 2 - ESP, z0, z0 + 0.05, "madeira", col=False) if n == 0 else None
        n += 1
    m.bloco(-0.25, 0.25, -d / 2 - beiral, d / 2 + beiral, z + n * altura, z + n * altura + 0.25, "madeira_escura", col=False)
    return z + n * altura


def janela_falsa(m, x, y, z, face, larg=0.9, alt=1.1):
    """Janela só visual (vidro + moldura + venezianas abertas) numa face: 'y-', 'y+', 'x-', 'x+'."""
    e = 0.06
    if face[0] == "y":
        s = -1 if face[1] == "-" else 1
        yy = y + s * e
        m.bloco(x - larg / 2, x + larg / 2, min(y, yy), max(y, yy), z, z + alt, "vidro", col=False)
        m.bloco(x - larg / 2 - 0.12, x + larg / 2 + 0.12, min(y, yy + s * e), max(y, yy + s * e), z - 0.12, z, "madeira_escura", col=False)
        for sx in (-1, 1):
            m.bloco(x + sx * (larg / 2 + 0.05) - 0.25 * (sx < 0) , x + sx * (larg / 2 + 0.05) + 0.25 * (sx > 0), min(y, yy + s * e), max(y, yy + s * e), z, z + alt, "madeira_escura", col=False)
    else:
        s = -1 if face[1] == "-" else 1
        xx = x + s * e
        m.bloco(min(x, xx), max(x, xx), y - larg / 2, y + larg / 2, z, z + alt, "vidro", col=False)
        m.bloco(min(x, xx + s * e), max(x, xx + s * e), y - larg / 2 - 0.12, y + larg / 2 + 0.12, z - 0.12, z, "madeira_escura", col=False)


# ------------------------------------------------------------------------------------------------ moinho
def _faixa_da_torre(m, w, z0, z1, aberturas_frente=(), aberturas_lado=()):
    parede(m, "x", -w / 2, -w / 2 + ESP + 0.2, -w / 2, w / 2, z0, z1, "pedra_clara", aberturas_frente)
    parede(m, "x", w / 2 - ESP - 0.2, w / 2, -w / 2, w / 2, z0, z1, "pedra_clara")
    for s in (-1, 1):
        x0, x1 = (-w / 2, -w / 2 + ESP + 0.2) if s < 0 else (w / 2 - ESP - 0.2, w / 2)
        parede(m, "y", x0, x1, -w / 2 + ESP + 0.2, w / 2 - ESP - 0.2, z0, z1, "pedra_clara", aberturas_lado)


HUB_MOINHO = (0.0, -6.6, 11.6)      # eixo das pás: à frente da varanda (que vai até y = −5,2) para as pás não a cortarem


def modelo_moinho(m):
    """Moinho da praça (marco do cap. 1): torre de pedra caiada em faixas que afinam, varanda de madeira a 6 m,
    telhado de musgo em degraus e as pás na frente (objeto `Helice`, ver `helice_moinho`). ~17 m até a cruz."""
    zb, zt = PISO + JANELA_A[0], PISO + JANELA_A[1]
    m.bloco(-4.6, 4.6, -4.6, 4.6, -0.9, 0.15, "pedra")                                   # embasamento
    m.bloco(-3.6, 3.6, -3.6, 3.6, 0.15, PISO, "piso")
    m.bloco(-1.1, 1.1, -5.35, -4.6, -0.9, 0.15, "pedra")                                  # degrau
    faixas = [(8.4, 0.0, 3.4), (7.8, 3.4, 6.2), (7.2, 6.2, 9.4), (6.4, 9.4, 13.0)]
    for i, (w, z0, z1) in enumerate(faixas):
        if i == 0:
            _faixa_da_torre(m, w, z0, z1, [(-PORTA_L / 2, PORTA_L / 2, PISO, PISO + PORTA_A)], [(-0.6, 0.6, zb, zt)])
            m.bloco(-w / 2 + 0.6, w / 2 - 0.6, -w / 2 + 0.6, w / 2 - 0.6, z1 - 0.25, z1, "madeira", col=False)      # forro do térreo
        else:
            _faixa_da_torre(m, w, z0, z1)
        m.bloco(-w / 2 - 0.12, w / 2 + 0.12, -w / 2 - 0.12, w / 2 + 0.12, z1 - 0.2, z1, "pedra", col=False)       # cinta entre faixas
    moldura_porta(m, 8.4, 0.0)
    for (z, w, faces) in ((7.6, 7.2, ("y-", "y+")), (10.6, 6.4, ("x-", "x+")), (8.2, 7.2, ("x-", "x+"))):
        for f in faces:
            if f[0] == "y":
                janela_falsa(m, 0.0 if f == "y+" else 2.0, (w / 2) * (1 if f[1] == "+" else -1), z, f, 0.8, 0.9)
            else:
                janela_falsa(m, (w / 2) * (1 if f[1] == "+" else -1), 0.0, z, f, 0.8, 0.9)
    # varanda a 6 m: tábua em volta, mãos-francesas e guarda-corpo
    zv = 6.2
    lv = 7.8 + 2.6
    for s in (-1, 1):
        m.bloco(-lv / 2, lv / 2, s * 7.8 / 2 + (0 if s > 0 else -1.3), s * 7.8 / 2 + (1.3 if s > 0 else 0), zv - 0.25, zv, "madeira")
        m.bloco(s * 7.8 / 2 + (0 if s > 0 else -1.3), s * 7.8 / 2 + (1.3 if s > 0 else 0), -7.8 / 2, 7.8 / 2, zv - 0.25, zv, "madeira")
    for s in (-1, 1):
        for t in (-1, 1):
            for u in (-3.0, 0.0, 3.0):
                if t < 0 and s < 0 and abs(u) < 0.1:
                    continue                                          # as pás passam na frente: sem mão-francesa no meio da frente
                m.bloco(u - 0.15, u + 0.15, s * (7.8 / 2 + 0.2) - 0.15, s * (7.8 / 2 + 0.2) + 0.15, zv - 1.2, zv - 0.25, "madeira_escura", col=False)
    for (eixo, fix) in (("x", -lv / 2), ("x", lv / 2), ("y", -lv / 2), ("y", lv / 2)):
        for k in range(9):
            u = -lv / 2 + 0.15 + k * (lv - 0.3) / 8
            if eixo == "x":
                m.bloco(u - 0.08, u + 0.08, fix - 0.08, fix + 0.08, zv, zv + 1.0, "madeira_escura", col=False)
            else:
                m.bloco(fix - 0.08, fix + 0.08, u - 0.08, u + 0.08, zv, zv + 1.0, "madeira_escura", col=False)
        if eixo == "x":
            m.bloco(-lv / 2, lv / 2, fix - 0.1, fix + 0.1, zv + 0.95, zv + 1.15, "madeira")
        else:
            m.bloco(fix - 0.1, fix + 0.1, -lv / 2, lv / 2, zv + 0.95, zv + 1.15, "madeira")
    # telhado cônico de musgo em degraus + cruz
    z = 13.0
    w = 8.0
    k = 0
    while w > 0.8:
        m.bloco(-w / 2, w / 2, -w / 2, w / 2, z, z + 0.6, "musgo" if k % 2 == 0 else "musgo_escuro", col=(k < 2))
        z += 0.6
        w -= 1.25
        k += 1
    m.bloco(-0.12, 0.12, -0.12, 0.12, z, z + 1.4, "madeira_escura", col=False)
    m.bloco(-0.5, 0.5, -0.1, 0.1, z + 0.85, z + 1.05, "madeira_escura", col=False)
    # eixo das pás saindo da frente
    yf = -6.4 / 2
    m.bloco(-0.5, 0.5, yf - 0.9, yf, HUB_MOINHO[2] - 0.5, HUB_MOINHO[2] + 0.5, "madeira_escura")
    m.bloco(-0.22, 0.22, HUB_MOINHO[1] + 0.3, yf - 0.9, HUB_MOINHO[2] - 0.22, HUB_MOINHO[2] + 0.22, "madeira_escura", col=False)
    # vasos de flor e lampião da porta
    for s in (-1, 1):
        m.bloco(s * 1.6 - 0.35, s * 1.6 + 0.35, -4.9, -4.2, 0.15, 0.75, "madeira", col=False)
        m.bloco(s * 1.6 - 0.4, s * 1.6 + 0.4, -4.95, -4.15, 0.75, 1.05, "verde", col=False)
    # dentro: a mó (duas pedras redondas em degraus sobre um eixo), sacos de farinha e um caixote
    for (r, z0, z1, mat) in ((1.5, PISO, PISO + 0.5, "pedra"), (1.2, PISO + 0.5, PISO + 0.9, "pedra"), (0.25, PISO + 0.9, PISO + 2.6, "madeira_escura")):
        m.bloco(-r, r, 0.4 - r * 0.7, 0.4 + r * 0.7, z0, z1, mat)
        m.bloco(-r * 0.7, r * 0.7, 0.4 - r, 0.4 + r, z0, z1, mat)
    for (x, y) in ((-2.4, 2.2), (-1.7, 2.5), (-2.5, 1.4), (2.3, 2.3)):
        m.bloco(x - 0.35, x + 0.35, y - 0.3, y + 0.3, PISO, PISO + 0.7, "pano")
        m.bloco(x - 0.15, x + 0.15, y - 0.1, y + 0.1, PISO + 0.7, PISO + 0.85, "pano", col=False)
    m.bloco(2.0, 2.9, -2.6, -1.7, PISO, PISO + 0.8, "madeira")
    m.objetos.append(("Lampiao", 1.4, -4.4, PISO + 2.2))
    m.bloco(1.25, 1.55, -4.55, -4.25, PISO + 1.9, PISO + 2.4, "lampada", col=False)


def helice_moinho(mats):
    """As 4 pás (pano cru em grade de madeira) num objeto próprio, origem no eixo, giradas 45° como na folha."""
    h = Modelo("Helice", mats)
    comp, larg = 6.8, 1.7
    h.bloco(-0.45, 0.45, -0.3, 0.3, -0.45, 0.45, "madeira_escura", col=False)
    for ang in range(4):
        # pá ao longo de +X; as outras saem girando os pontos em torno de Y (no plano X-Z)
        partes = [(0.3, comp, -0.12, 0.12, -0.14, 0.14, "madeira_escura"),      # vara
                  (1.4, comp, -0.05, 0.05, 0.14, 0.14 + larg, "pano")]          # pano a um lado da vara
        for k in range(5):
            x = 1.4 + k * (comp - 1.4) / 4
            partes.append((x - 0.08, x + 0.08, -0.1, 0.1, 0.14, 0.14 + larg, "madeira"))
        partes.append((1.4, comp, -0.1, 0.1, 0.14 + larg - 0.12, 0.14 + larg, "madeira"))
        for (x0, x1, y0, y1, z0, z1, mat) in partes:
            c, s = math.cos(ang * math.pi / 2), math.sin(ang * math.pi / 2)
            pts = [(x0 * c - z0 * s, x0 * s + z0 * c), (x1 * c - z1 * s, x1 * s + z1 * c)]
            xa, xb = sorted((pts[0][0], pts[1][0]))
            za, zb = sorted((pts[0][1], pts[1][1]))
            h.bloco(xa, xb, y0, y1, za, zb, mat, col=False)
    obj = h.construir()
    obj.location = HUB_MOINHO
    obj.rotation_euler = (0.0, math.radians(45.0), 0.0)
    # Giro aplicado nos vértices (a origem fica no eixo): a loja mede a caixa sem girar — antes media 19,5 m de largura.
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)
    return obj


# ------------------------------------------------------------------------------------------------ Partys Bar
def modelo_partys_bar(m):
    """Bar da Makino: térreo de madeira, oitão caiado na frente, telhado vermelho, varanda com toldo listrado e placa;
    dentro, balcão no fundo com banquetas, prateleiras, barris e duas mesas."""
    w, d = 9.0, 7.0
    base_da_casa(m, w, d)
    topo = casca(m, w, d, PE + 0.3, janelas_frente=(-2.7, 2.7), porta_x=0.0, mat_parede="madeira")
    moldura_porta(m, d, 0.0)
    moldura_janelas(m, w, d, 0, (-2.7, 2.7))
    m.bloco(-w / 2 + ESP, w / 2 - ESP, -d / 2 + ESP, d / 2 - ESP, PISO + PE + 0.3, PISO + PE + 0.55, "madeira", col=False)  # forro
    cume = telhado_frontal(m, w, d, topo)
    janela_falsa(m, 0.0, -d / 2 - 0.02, topo + 1.25, "y-", 0.7, 0.7)
    chamine(m, w / 2 - 1.3, d / 2 - 1.0, PISO + PE, cume + 0.6)
    # varanda: deck, pilares, guarda-corpo dos lados, degraus no meio
    yv0, yv1 = -d / 2 - 2.4, -d / 2
    m.bloco(-w / 2, w / 2, yv0, yv1, -0.9, PISO, "piso")
    m.bloco(-1.4, 1.4, yv0 - 0.6, yv0, -0.9, 0.12, "madeira")
    for x in (-w / 2 + 0.2, -1.6, 1.6, w / 2 - 0.2):
        m.bloco(x - 0.15, x + 0.15, yv0 + 0.05, yv0 + 0.35, PISO, PISO + 2.75, "madeira_escura")
    for (xa, xb) in ((-w / 2 + 0.2, -1.6), (1.6, w / 2 - 0.2)):
        m.bloco(xa, xb, yv0 + 0.1, yv0 + 0.3, PISO + 0.85, PISO + 1.0, "madeira")
        for k in range(int((xb - xa) / 0.45)):
            x = xa + 0.25 + k * 0.45
            m.bloco(x - 0.05, x + 0.05, yv0 + 0.15, yv0 + 0.25, PISO, PISO + 0.85, "madeira", col=False)
        m.col.append((xa, xb, yv0 + 0.1, yv0 + 0.3, PISO, PISO + 1.0))          # guarda-corpo: colisão cheia, visual vazado
    # toldo listrado (vermelho e cru) em duas águas curtas, caindo para a frente
    faixas_de_toldo(m, -w / 2 - 0.3, w / 2 + 0.3, yv0 - 0.3, yv0 + 1.3, PISO + 2.75, PISO + 2.95)
    faixas_de_toldo(m, -w / 2 - 0.3, w / 2 + 0.3, yv0 + 1.3, yv1, PISO + 2.95, PISO + 3.15)
    m.bloco(-w / 2 - 0.3, w / 2 + 0.3, yv0 - 0.32, yv0 - 0.28, PISO + 2.45, PISO + 2.75, "tecido", col=False)   # sanefa
    # placa "Partys Bar": moldura escura + painel 2,8 × 0,7 m (4:1, a proporção da textura) com o letreiro inteiro uma vez
    z0p = PISO + 3.3
    m.bloco(-1.55, 1.55, -d / 2 - 0.25, -d / 2 - 0.05, z0p - 0.12, z0p + 0.82, "madeira_escura", col=False)
    m.uv_norm = (1, 0, -1.4, 1.4, 2, z0p, z0p + 0.7)
    m.bloco(-1.4, 1.4, -d / 2 - 0.3, -d / 2 - 0.2, z0p, z0p + 0.7, "placa", col=False)
    m.uv_norm = None
    # barris na varanda e nos fundos
    for (x, y) in ((w / 2 - 0.7, yv0 + 1.0), (w / 2 - 1.5, yv0 + 1.0), (-w / 2 + 0.7, d / 2 + 0.6), (-w / 2 + 1.5, d / 2 + 0.6)):
        m.bloco(x - 0.35, x + 0.35, y - 0.35, y + 0.35, PISO if y < 0 else 0.15, (PISO if y < 0 else 0.15) + 0.9, "madeira_escura")
        m.bloco(x - 0.37, x + 0.37, y - 0.37, y + 0.37, (PISO if y < 0 else 0.15) + 0.6, (PISO if y < 0 else 0.15) + 0.68, "ferro", col=False)
    # interior: balcão em L no fundo, prateleiras com garrafas, banquetas, mesas
    yb = d / 2 - ESP - 1.6
    m.bloco(-3.4, 1.8, yb - 0.3, yb + 0.3, PISO, PISO + 1.05, "madeira")
    m.bloco(-3.5, 1.9, yb - 0.4, yb + 0.4, PISO + 1.05, PISO + 1.15, "madeira_escura")
    m.bloco(1.5, 1.9, yb + 0.3, d / 2 - ESP, PISO, PISO + 1.05, "madeira")
    estante(m, -1.0, d / 2 - ESP - 0.2, 3.6, "y-")
    for k in range(7):
        x = -2.4 + k * 0.45
        m.bloco(x - 0.08, x + 0.08, d / 2 - ESP - 0.35, d / 2 - ESP - 0.2, PISO + 1.55, PISO + 1.9, ("vidro", "verde", "latao")[k % 3], col=False)
    for x in (-2.6, -1.4, -0.2, 1.0):
        cadeira(m, x, yb - 0.9, (0, 1))
    mesa(m, -2.6, -0.9, 1.4, 1.0)
    cadeira(m, -3.4, -0.9, (1, 0))
    cadeira(m, -1.8, -0.9, (-1, 0))
    mesa(m, 2.6, -0.6, 1.2, 1.2)
    cadeira(m, 2.6, 0.3, (0, -1))
    cadeira(m, 2.6, -1.5, (0, 1))
    barril(m, w / 2 - ESP - 0.5, d / 2 - ESP - 0.5)
    barril(m, w / 2 - ESP - 1.3, d / 2 - ESP - 0.5)
    lampiao(m, -2.6, -0.9, PISO + 0.85)
    lampiao(m, 2.6, -0.6, PISO + 0.85)
    tapete(m, 0.0, -1.6, 1.6, 2.4)


# ------------------------------------------------------------------------------------------------ casa do prefeito
def modelo_casa_prefeito(m):
    """Casa do prefeito Woop Slap (4ª fachada da folha): reboco com enxaimel, telhado azul, mansarda com janela redonda,
    escadinha e jardim cercado na frente."""
    w, d = 9.6, 7.0
    base_da_casa(m, w, d)
    topo = casca(m, w, d, PE + 0.2, janelas_frente=(-2.8, 2.8), porta_x=0.0)
    moldura_porta(m, d, 0.0)
    moldura_janelas(m, w, d, 0, (-2.8, 2.8))
    m.bloco(-w / 2 + ESP, w / 2 - ESP, -d / 2 + ESP, d / 2 - ESP, PISO + PE + 0.2, PISO + PE + 0.45, "madeira", col=False)
    telhado(m, w, d, topo, mat="telha_azul")
    # mansarda (oitão pequeno sobre a porta) com janela "redonda" em degraus
    m.bloco(-1.6, 1.6, -d / 2 - 0.9, -d / 2 + 1.2, topo, topo + 1.6, "reboco", col=False)
    for n in range(4):
        sw = 4.0 - n * 0.95
        m.bloco(-sw / 2, sw / 2, -d / 2 - 1.2, -d / 2 + 1.2, topo + 1.6 + n * 0.4, topo + 2.0 + n * 0.4, "telha_azul", col=False)
    m.bloco(-0.45, 0.45, -d / 2 - 0.95, -d / 2 - 0.88, topo + 0.5, topo + 1.3, "vidro", col=False)
    m.bloco(-0.3, 0.3, -d / 2 - 0.95, -d / 2 - 0.88, topo + 1.3, topo + 1.45, "vidro", col=False)
    # pequeno telhado sobre a porta
    m.bloco(-1.3, 1.3, -d / 2 - 1.0, -d / 2, PISO + PORTA_A + 0.35, PISO + PORTA_A + 0.55, "telha_azul", col=False)
    chamine(m, w / 2 - 1.4, d / 2 - 0.6, PISO + PE, topo + 3.0)
    # jardim cercado: cerca baixa na frente com portão aberto, canteiros de flor e arbustos
    yc = -d / 2 - 3.2
    for (xa, xb) in ((-w / 2 - 0.4, -1.0), (1.0, w / 2 + 0.4)):
        m.bloco(xa, xb, yc - 0.06, yc + 0.06, 0.55, 0.7, "madeira")
        k = 0
        x = xa + 0.1
        while x < xb:
            m.bloco(x - 0.07, x + 0.07, yc - 0.07, yc + 0.07, 0.0, 0.95, "madeira", col=(k % 3 == 0))
            x += 0.35
            k += 1
    for s in (-1, 1):
        m.bloco(s * w / 2 + (0.4 if s > 0 else -0.4) - 0.06, s * w / 2 + (0.4 if s > 0 else -0.4) + 0.06, yc, -d / 2, 0.55, 0.7, "madeira", col=False)
        for dx in (1.6, 3.0):
            x = s * dx
            m.bloco(x - 0.5, x + 0.5, yc + 0.5, yc + 1.4, 0.0, 0.35, "verde", col=False)
            m.bloco(x - 0.4, x + 0.4, yc + 0.6, yc + 1.3, 0.35, 0.5, "flor" if dx < 2 else "tecido", col=False)
        m.bloco(s * (w / 2 - 0.2) - 0.45, s * (w / 2 - 0.2) + 0.45, yc + 0.4, yc + 1.3, 0.0, 1.5, "verde", col=False)
    # interior: escritório do prefeito
    mesa(m, -2.6, 0.6, 1.6, 0.9)
    cadeira(m, -2.6, 1.4, (0, -1))
    estante(m, -w / 2 + ESP + 0.2, 1.0, 1.8, "x+")
    lareira(m, 2.4, d / 2 - ESP, 1, 1.8)
    cama(m, w / 2 - 1.0, -0.3)
    bau(m, w / 2 - 0.8, -2.0)
    tapete(m, 0.0, -0.6, 2.2, 2.6, "tecido_azul")
    lampiao(m, -2.6, 0.6, PISO + 0.85)


# ------------------------------------------------------------------------------------------------ banca do Gyoru
def modelo_banca_gyoru(m):
    """Banca de peixe do Gyoru (4 × 2,5 m, 2,8 m): balcão com caixas de peixe no gelo, toldo listrado azul e cru,
    placa com peixe, barril e caixotes."""
    w, d = 4.0, 2.5
    m.bloco(-w / 2, w / 2, -d / 2, d / 2, -0.6, 0.1, "madeira")                                   # estrado
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * (w / 2 - 0.15) - 0.12, sx * (w / 2 - 0.15) + 0.12, sy * (d / 2 - 0.15) - 0.12, sy * (d / 2 - 0.15) + 0.12,
                    0.1, 2.6 if sy < 0 else 2.9, "madeira_escura")
    m.bloco(-w / 2 + 0.2, w / 2 - 0.2, -d / 2 + 0.2, 0.2, 0.1, 0.95, "madeira")                   # balcão
    m.bloco(-w / 2 + 0.25, w / 2 - 0.25, -d / 2 + 0.15, -d / 2 + 0.22, 0.25, 0.8, "pano", col=False)   # pano pendurado
    m.bloco(-0.5, 0.5, -d / 2 + 0.12, -d / 2 + 0.16, 0.45, 0.6, "tecido_azul", col=False)
    for (x, peixe) in ((-1.1, "peixe_vermelho"), (0.0, "peixe_azul"), (1.1, "peixe_vermelho")):
        m.bloco(x - 0.5, x + 0.5, -d / 2 + 0.25, 0.15, 0.95, 1.15, "madeira_escura", col=False)
        m.bloco(x - 0.45, x + 0.45, -d / 2 + 0.3, 0.1, 1.1, 1.18, "gelo", col=False)
        for k in range(3):
            m.bloco(x - 0.38 + k * 0.27, x - 0.2 + k * 0.27, -d / 2 + 0.35, 0.05, 1.18, 1.28, peixe, col=False)
    # toldo inclinado para a frente, listrado azul e cru (faixas ao longo de X)
    faixas_de_toldo(m, -w / 2 - 0.25, w / 2 + 0.25, -d / 2 - 0.4, 0.3, 2.6, 2.75, ("tecido_azul", "pano"), 0.5)
    faixas_de_toldo(m, -w / 2 - 0.25, w / 2 + 0.25, 0.3, d / 2 + 0.2, 2.75, 2.9, ("tecido_azul", "pano"), 0.5)
    # placa com peixe
    m.bloco(w / 2 + 0.1, w / 2 + 0.16, -d / 2 - 0.1, -d / 2 + 0.8, 1.7, 2.3, "tecido_azul", col=False)
    m.bloco(w / 2 + 0.16, w / 2 + 0.2, -d / 2 + 0.05, -d / 2 + 0.65, 1.9, 2.1, "pano", col=False)
    # barril e caixotes
    m.bloco(-w / 2 - 0.8, -w / 2 - 0.1, -0.3, 0.4, 0.0, 0.9, "madeira_escura")
    m.bloco(-w / 2 - 0.82, -w / 2 - 0.08, -0.32, 0.42, 0.6, 0.68, "ferro", col=False)
    m.bloco(w / 2 - 0.1, w / 2 + 0.6, -d / 2 - 0.2, -d / 2 + 0.5, 0.0, 0.7, "madeira")
    m.bloco(-w / 2 - 0.7, -w / 2 + 0.0, -d / 2 - 0.4, -d / 2 + 0.3, 0.0, 0.6, "madeira")


def modelo_amarra_cavalo(m):
    """Amarradouro do cavalo da Makino, ao lado do Partys Bar (03/12/2026, pedido do dono: "um local para amarrar o cavalo ao lado do
    estabelecimento"). 3,2 × 1,6 m: dois mourões com a TRAVE (corda enrolada no meio = onde o cavalo fica preso), bebedouro de tábuas
    com água na frente e um fardo de feno. Sem colisão na trave alta: o cavalo encosta no bebedouro, não no poste."""
    w = 3.2
    for sx in (-1, 1):
        x = sx * (w / 2 - 0.15)
        m.bloco(x - 0.13, x + 0.13, 0.3, 0.56, -0.5, 1.25, "madeira_escura")                      # mourão (enterrado 0,5 m)
        m.bloco(x - 0.16, x + 0.16, 0.27, 0.59, 1.25, 1.33, "madeira_escura", col=False)        # cabeça do mourão
    m.bloco(-w / 2, w / 2, 0.34, 0.52, 1.02, 1.18, "madeira", col=False)                          # trave
    m.bloco(-0.28, 0.28, 0.31, 0.55, 0.99, 1.21, "corda", col=False)                             # corda enrolada
    m.bloco(-0.05, 0.05, 0.25, 0.31, 0.55, 1.0, "corda", col=False)                              # ponta da corda caída
    # bebedouro (à frente da trave, lado de quem chega pela estrada)
    m.bloco(-1.1, 1.1, -0.65, 0.05, 0.0, 0.55, "madeira")
    m.bloco(-1.0, 1.0, -0.55, -0.05, 0.12, 0.47, "agua", col=False)
    for sx in (-1, 1):
        m.bloco(sx * 1.1 - 0.06, sx * 1.1 + 0.06, -0.7, 0.1, 0.0, 0.6, "madeira_escura", col=False)
    # fardo de feno amarrado, ao lado
    m.bloco(1.75, 2.55, -0.5, 0.2, 0.0, 0.55, "palha")
    m.bloco(1.73, 2.57, -0.18, -0.12, -0.01, 0.56, "corda", col=False)


# ------------------------------------------------------------------------------------------------ Monte Colubo (lote B)
def paliçada(m, x0, x1, y, altura=1.6):
    """Estacas pontudas lado a lado (a ponta é um bloco menor), com travessa amarrada."""
    x = x0
    k = 0
    while x < x1 - 0.1:
        h = altura + (0.25 if k % 3 == 1 else 0.0) - (0.15 if k % 4 == 3 else 0.0)
        m.bloco(x, x + 0.26, y - 0.13, y + 0.13, 0.0, h, "madeira", col=False)
        m.bloco(x + 0.06, x + 0.2, y - 0.07, y + 0.07, h, h + 0.22, "madeira", col=False)
        x += 0.3
        k += 1
    m.bloco(x0, x1, y - 0.18, y + 0.18, altura * 0.55, altura * 0.55 + 0.14, "madeira_escura", col=False)
    m.col.append((x0, x1, y - 0.15, y + 0.15, 0.0, altura))


def modelo_casa_dadan(m):
    """Esconderijo da Curly Dadan na encosta do Colubo: casa de tábuas remendadas sobre pedra, porta dupla, janelas com toldinho,
    telhado de duas águas remendado, chaminé, puxado lateral com pano e paliçada pontuda. Dentro: mesa do bando, camas, barris, baú."""
    w, d = 8.4, 6.6
    base_da_casa(m, w, d)
    topo = casca(m, w, d, PE, janelas_frente=(-2.7, 2.7), porta_x=0.0, mat_parede="madeira")
    moldura_porta(m, d, 0.0)
    moldura_janelas(m, w, d, 0, (-2.7, 2.7))
    m.bloco(-0.04, 0.04, -d / 2 - 0.14, -d / 2 - 0.1, PISO, PISO + PORTA_A, "madeira_escura", col=False)      # junta da porta dupla
    for jx in (-2.7, 2.7):                                                                                     # toldinho sobre as janelas
        m.bloco(jx - 0.8, jx + 0.8, -d / 2 - 0.6, -d / 2, PISO + JANELA_A[1] + 0.2, PISO + JANELA_A[1] + 0.35, "telha_gasta", col=False)
    m.bloco(-w / 2 + ESP, w / 2 - ESP, -d / 2 + ESP, d / 2 - ESP, PISO + PE, PISO + PE + 0.25, "madeira", col=False)
    cume = telhado_frontal(m, w, d, topo, mat="telha", oitao="madeira")
    for (x, y, z) in ((-2.6, -1.0, topo + 0.45), (2.2, 1.5, topo + 0.9), (-1.2, 2.0, topo + 1.35), (2.9, -2.4, topo + 0.45)):
        m.bloco(x - 0.6, x + 0.6, y - 0.5, y + 0.5, z, z + 0.48, "telha_gasta", col=False)                  # remendos
    janela_falsa(m, 0.0, -d / 2 - 0.02, topo + 0.9, "y-", 0.7, 0.6)
    chamine(m, -w / 2 + 1.2, d / 2 - 0.9, PISO + PE, cume + 0.8)
    # puxado lateral (oeste): esteios, cobertura em tábua inclinada, pano pendurado
    for y in (-d / 2 + 0.3, d / 2 - 0.3):
        m.bloco(-w / 2 - 2.1, -w / 2 - 1.8, y - 0.15, y + 0.15, 0.0, 2.4, "madeira_escura")
    m.bloco(-w / 2 - 2.4, -w / 2 - 1.1, -d / 2, d / 2, 2.4, 2.6, "madeira", col=False)
    m.bloco(-w / 2 - 1.1, -w / 2, -d / 2, d / 2, 2.6, 2.8, "madeira", col=False)
    m.bloco(-w / 2 - 2.3, -w / 2 - 2.2, -d / 2 + 0.6, -d / 2 + 2.0, 1.3, 2.4, "pano", col=False)
    m.bloco(-w / 2 - 1.6, -w / 2 - 0.9, -0.6, 0.6, 0.0, 0.8, "madeira")                                        # lenha
    # paliçada na frente, com o caminho livre no meio
    yp = -d / 2 - 2.0
    paliçada(m, -w / 2 - 1.2, -1.6, yp)
    paliçada(m, 1.6, w / 2 + 1.2, yp)
    m.bloco(-w / 2 - 0.9, -w / 2 - 0.2, yp + 0.4, yp + 1.1, 0.0, 0.9, "madeira_escura")                          # barril
    m.bloco(-w / 2 - 0.92, -w / 2 - 0.18, yp + 0.38, yp + 1.12, 0.6, 0.68, "ferro", col=False)
    m.bloco(w / 2 - 0.4, w / 2 + 0.4, yp + 0.4, yp + 1.2, 0.0, 0.7, "madeira")                                   # caixote
    # dentro: mesa comprida do bando, camas no fundo, barris, baú do saque, lareira
    mesa(m, 0.8, -0.6, 2.4, 1.0)
    for dx in (-0.4, 0.8, 2.0):
        cadeira(m, dx, 0.2, (0, -1))
        cadeira(m, dx, -1.4, (0, 1))
    for x in (-w / 2 + 1.0, -w / 2 + 2.1):
        cama(m, x, d / 2 - 1.5, "tecido" if x < -2.5 else "tecido_azul")
    barril(m, w / 2 - ESP - 0.5, d / 2 - ESP - 0.5)
    barril(m, w / 2 - ESP - 0.5, d / 2 - ESP - 1.3)
    bau(m, w / 2 - ESP - 0.6, -0.9)
    tapete(m, 0.8, -0.6, 3.2, 2.0)
    lampiao(m, 0.8, -0.6, PISO + 0.85)


def modelo_casa_arvore(m):
    """Casa na árvore dos três irmãos (Ace, Sabo, Luffy): tronco largo com raízes, plataforma a 4,5 m com guarda-corpo,
    cabana de tábuas de duas águas, escada de corda (`Escada_b/_t`: E sobe e desce), copa em blocos e a bandeira dos três copos."""
    import random
    rnd = random.Random(585)                       # cap. 585, "Brothers' Sake Cups"
    ty = 1.3                                       # o tronco fica atrás da cabana
    zp = 4.5                                       # topo da plataforma
    # raízes e tronco
    m.bloco(-2.0, 2.0, ty - 1.3, ty + 1.3, -0.6, 0.8, "casca")
    m.bloco(-1.4, 1.4, ty - 2.0, ty + 2.0, -0.6, 0.6, "casca")
    m.bloco(-1.2, 1.2, ty - 1.1, ty + 1.1, 0.8, 9.0, "casca")
    # galhos (degraus diagonais) até a copa
    for (dx, dy) in ((1, 0), (-1, 0), (0.6, 1), (-0.7, -0.4)):
        for k in range(5):
            x, y, z = dx * (1.0 + k * 0.75), ty + dy * (0.4 + k * 0.5), 6.6 + k * 0.6
            m.bloco(x - 0.45, x + 0.45, y - 0.45, y + 0.45, z, z + 0.8, "casca", col=False)
    # copa: tufos cúbicos em volta de 3 centros
    for (cx, cy, cz, r) in ((0.0, ty, 11.0, 3.4), (-3.4, ty - 0.4, 9.6, 2.4), (3.6, ty + 0.4, 9.8, 2.5), (0.5, ty + 2.6, 9.4, 2.2)):
        for _ in range(int(r * 9)):
            a, e = rnd.uniform(0, math.tau), rnd.uniform(-0.6, 1.0)
            dist = r * rnd.uniform(0.2, 1.0)
            x, y, z = cx + math.cos(a) * dist, cy + math.sin(a) * dist, cz + e * r * 0.55
            t = rnd.uniform(0.9, 1.6)
            m.bloco(x - t / 2, x + t / 2, y - t / 2, y + t / 2, z - t / 2, z + t / 2, "folhas" if rnd.random() < 0.65 else "folhas_escuras", col=False)
    # plataforma com mãos-francesas
    px0, px1, py0, py1 = -3.6, 3.6, -3.4, 3.2
    m.bloco(px0, px1, py0, py1, zp - 0.3, zp, "madeira")
    for x in (px0 + 0.3, px1 - 0.3):
        for y in (py0 + 0.3, py1 - 0.3):
            m.bloco(x - 0.15, x + 0.15, y - 0.15, y + 0.15, zp - 1.4, zp - 0.3, "madeira_escura", col=False)
    for (x0, x1, y0, y1) in ((-1.2, -0.9, ty - 1.2, py0), (0.9, 1.2, ty - 1.2, py0)):
        m.bloco(x0, x1, y0, y1, zp - 1.0, zp - 0.3, "madeira_escura", col=False)
    # guarda-corpo, com a abertura da escada na frente (x 0,8..1,8)
    for (eixo, fix, a0, a1) in (("x", py0 + 0.1, px0, 0.8), ("x", py0 + 0.1, 1.8, px1), ("x", py1 - 0.1, px0, px1),
                                ("y", px0 + 0.1, py0, py1), ("y", px1 - 0.1, py0, py1)):
        n = max(2, int((a1 - a0) / 0.9))
        for k in range(n + 1):
            u = a0 + k * (a1 - a0) / n
            if eixo == "x":
                m.bloco(u - 0.09, u + 0.09, fix - 0.09, fix + 0.09, zp, zp + 1.0, "madeira_escura", col=False)
            else:
                m.bloco(fix - 0.09, fix + 0.09, u - 0.09, u + 0.09, zp, zp + 1.0, "madeira_escura", col=False)
        if eixo == "x":
            m.bloco(a0, a1, fix - 0.11, fix + 0.11, zp + 0.9, zp + 1.08, "madeira")
        else:
            m.bloco(fix - 0.11, fix + 0.11, a0, a1, zp + 0.9, zp + 1.08, "madeira")
    # cabana (2,8 × 2,6 m) na frente do tronco, porta para a frente
    cw, cy0, cy1 = 3.2, -2.8, ty - 1.15
    zt = zp + 2.6
    parede(m, "x", cy0, cy0 + 0.25, -cw / 2, cw / 2, zp, zt, "madeira", [(-0.6, 0.6, zp, zp + PORTA_A)])
    parede(m, "x", cy1 - 0.25, cy1, -cw / 2, cw / 2, zp, zt, "madeira")
    for sx in (-1, 1):
        x0, x1 = (-cw / 2, -cw / 2 + 0.25) if sx < 0 else (cw / 2 - 0.25, cw / 2)
        parede(m, "y", x0, x1, cy0 + 0.25, cy1 - 0.25, zp, zt, "madeira", [(cy0 + 0.9, cy0 + 1.8, zp + 1.0, zp + 1.9)])
    for k in range(5):                                            # telhado de duas águas em degraus (cumeeira em Y)
        sw = cw + 1.0 - k * 0.75
        m.bloco(-sw / 2, sw / 2, cy0 - 0.4, cy1 + 0.2, zt + k * 0.32, zt + (k + 1) * 0.32, "madeira", col=(k == 0))
    m.bloco(-0.5, 0.5, cy0 + 0.3, cy0 + 1.0, zp, zp + 0.7, "madeira", col=False)          # caixote de dentro
    m.bloco(-cw / 2 - 0.2, -cw / 2 + 0.6, py0 + 0.3, py0 + 1.1, zp, zp + 0.9, "madeira_escura")   # barril na plataforma
    # escada de corda pendurada na frente, da plataforma até o chão
    ex = 1.3
    for sx in (-1, 1):
        m.bloco(ex + sx * 0.35 - 0.05, ex + sx * 0.35 + 0.05, py0 - 0.1, py0, 0.0, zp, "corda", col=False)
    z = 0.35
    while z < zp - 0.1:
        m.bloco(ex - 0.4, ex + 0.4, py0 - 0.12, py0 + 0.02, z, z + 0.08, "madeira", col=False)
        z += 0.42
    m.objetos.append(("Escada_b", ex, py0 - 0.7, 0.0))
    m.objetos.append(("Escada_t", ex, py0 + 0.9, zp))
    # mastro e bandeira dos três copos
    m.bloco(1.1, 1.3, cy1 - 0.5, cy1 - 0.3, zt, zt + 3.8, "madeira_escura", col=False)
    m.bloco(1.3, 1.35, cy1 - 0.5, cy1 - 0.3, zt + 2.6, zt + 3.7, "pano", col=False)
    m.bloco(1.3, 3.0, cy1 - 0.44, cy1 - 0.36, zt + 2.6, zt + 3.7, "pano", col=False)
    for k, mat in enumerate(("copo_azul", "copo_vermelho", "copo_amarelo")):
        x = 1.55 + k * 0.5
        m.bloco(x, x + 0.32, cy1 - 0.47, cy1 - 0.33, zt + 2.95, zt + 3.3, mat, col=False)


MODELOS = {
    "dawn_moinho": ("Moinho da Foosha (voxel)", modelo_moinho),
    "dawn_partys_bar": ("Partys Bar (voxel)", modelo_partys_bar),
    "dawn_casa_prefeito": ("Casa do prefeito (voxel)", modelo_casa_prefeito),
    "dawn_banca_gyoru": ("Banca de peixe do Gyoru (voxel)", modelo_banca_gyoru),
    "dawn_casa_dadan": ("Esconderijo da Dadan (voxel)", modelo_casa_dadan),
    "dawn_casa_arvore": ("Casa na árvore dos irmãos (voxel)", modelo_casa_arvore),
    "dawn_amarra_cavalo": ("Amarradouro do cavalo (voxel)", modelo_amarra_cavalo),
}
CORTES = {"dawn_partys_bar": 3.2, "dawn_casa_prefeito": 3.1, "dawn_moinho": 3.0, "dawn_casa_dadan": 3.0}   # abaixo do forro


def gerar(ids=None, previa=False):
    os.makedirs(PREVIAS, exist_ok=True)
    os.makedirs(FONTES, exist_ok=True)
    for id_, (_, fn) in MODELOS.items():
        if ids and id_ not in ids:
            continue
        limpar()
        mats = materiais()
        m = Modelo(id_, mats)
        fn(m)
        obj = m.construir()
        col = m.construir_colisao()
        col.hide_render = True
        extras = pecas_moveis(m, mats)
        if id_ == "dawn_moinho":
            extras.append(helice_moinho(mats))
        exportar(id_, obj, col, extras)
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(FONTES, id_ + ".blend"))
        print("DAWN_CONSTRUCAO", id_, "caixas:", len(m.verts) // 8, "colisao:", len(m.col), "portas:", len(m.portas),
              "janelas:", len(m.janelas), "cadeiras:", len(m.cadeiras), "dims:", tuple(round(v, 2) for v in obj.dimensions))
        if previa:
            for e in extras:
                e.select_set(False)
            fotografar_tudo(id_, "fora")
            if id_ in CORTES:
                limpar()
                mats = materiais()
                m2 = Modelo(id_, mats)
                m2.corte = CORTES[id_]
                fn(m2)
                m2.construir()
                fotografar_tudo(id_, "dentro")


def fotografar_tudo(id_, sufixo):
    """Como `fotografar` da vila, mas enquadra TODOS os objetos visíveis (o moinho tem as pás separadas)."""
    import mathutils
    scene = bpy.context.scene
    try:
        scene.render.engine = "BLENDER_WORKBENCH"
    except TypeError:
        pass
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "TEXTURE"
    scene.render.resolution_x = 900
    scene.render.resolution_y = 900
    visiveis = [o for o in bpy.context.scene.objects if o.type == "MESH" and not o.hide_render and o.name != "Colisao"]
    pts = [o.matrix_world @ mathutils.Vector(c) for o in visiveis for c in o.bound_box]
    lo = mathutils.Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = mathutils.Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    centro = (lo + hi) / 2
    dims = max(hi - lo)
    cam_data = bpy.data.cameras.new("cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = dims * 1.35
    cam = bpy.data.objects.new("cam", cam_data)
    bpy.context.collection.objects.link(cam)
    scene.camera = cam
    cam.location = centro + mathutils.Vector((dims * 0.9, -dims * 1.3, dims * (1.1 if sufixo == "dentro" else 0.55)))
    cam.rotation_euler = (centro - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = os.path.join(PREVIAS, "%s_%s.png" % (id_, sufixo))
    bpy.ops.render.render(write_still=True)


# CONSTRUCOES_DAWN_NAO_EXECUTAR=1: só as definições (telhado_frontal, toldos…), para outros geradores reaproveitarem (Shells Town, 05/12/2026).
if os.environ.get("CONSTRUCOES_DAWN_NAO_EXECUTAR") != "1":
    _args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    _so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
    gerar(_so, previa="--previa" in _args)
