# -*- coding: utf-8 -*-
"""
PEÇAS REPETIDAS do elenco voxel (23/12/2026): corpo vestido, chapéu de palha, cabelo curto e espada na cintura. Usa `Chefe` (chefe_voxel.py); não roda sozinho.
Cada personagem chama o que serve e desenha por cima o que é só dele. As cores são NOMES da paleta do personagem.
"""
from mathutils import Vector


def perna(c, q, s, cor, sombra, sapato, sola, larg=20, barra=12, x=12.4):
    """Calça comprida e sapato fechado. `barra`: altura em que a calça termina."""
    p = c.grupo("Coxa", (s * (x - 0.4), 0, 96), q)
    c.caixa(p, cor, (s * x, 0, 74), (larg + 1, 23, 44), 1.2, topo=(1.0, 1.04))
    c.caixa(p, cor, (s * x, 0, (52 + barra) / 2), (larg, 21.5, 52 - barra), 1.2, topo=(1.04, 1.04))
    c.caixa(p, sombra, (s * x, 0, barra + 1), (larg + 1, 22.5, 2.6), 0)
    c.caixa(p, sombra, (s * x, -11.4, 58), (1.3, 1.2, 44), 0)                         # vinco
    if sapato:
        c.caixa(p, sapato, (s * x, 0, 8), (17.5, 20, 12), 1.0)
        c.caixa(p, sapato, (s * x, -9, 6), (17, 25, 8), 1.4, topo=(0.86, 0.72), desl=(0, 3))
        c.caixa(p, sola, (s * x, -5, 1.4), (18.5, 35, 2.8), 0)
    return p


def pe_descalco(c, p, s, pele, luz, tira, sola, x=12.4):
    """Pé com sandália de tira."""
    c.caixa(p, pele, (s * x, -4.6, 6.6), (15, 28, 6.6), 1.0, topo=(0.9, 0.72), desl=(0, 3))
    for k in range(4):
        c.caixa(p, luz, (s * x + (k - 1.5) * 3.7, -20, 5.2), (3.3, 5, 3.6), 0)
    c.caixa(p, sola, (s * x, -5, 1.7), (18.5, 36, 3.4), 0.4)
    c.caixa(p, tira, (s * x, -11.5, 8.2), (16.6, 4, 5.4), 0.6, (-14, 0, 0))
    c.caixa(p, tira, (s * x, 1, 10), (16.6, 17.5, 2.6), 0)


def cabelo_curto(c, h, cor, luz, frente=True, alto=5):
    """Casca de cabelo rente: topo, nuca e costeletas."""
    c.caixa(h, cor, (0, 1.2, 194.5 + alto / 2), (32, 29.5, alto + 2), 1.2)
    c.caixa(h, cor, (0, 13.6, 184), (31.6, 5, 25), 1.0)
    for s in (-1, 1):
        c.caixa(h, cor, (s * 15.4, 5, 190), (3.4, 18, 13), 0.8)
        c.caixa(h, cor, (s * 15.4, -6, 187), (2.6, 5, 10), 0)
    if frente:
        c.caixa(h, luz, (0, -13.6, 195), (29, 3.6, 4), 0.6)


def chapeu_de_palha(c, h, cz=199.4, a=-5):
    """O MESMO chapéu do Shanks (shanks_visual.py): foi dele antes de ser do Luffy. Paleta: Palha, Palha luz, Palha sombra, Fita."""
    cx = c.caixa
    for tam in ((58, 32), (53, 45), (45, 53), (32, 58)):
        cx(h, "Palha", (0, 1, cz), (tam[0], tam[1], 2.4), 0.5, (a, 0, 0))
    for r in (24.5, 28.0):
        for s in (-1, 1):
            cx(h, "Palha sombra", (s * r, 1, cz + 1.3), (1.1, 26, 0.9), 0, (a, 0, 0))
            cx(h, "Palha sombra", (0, 1 + s * r, cz + 1.3 - s * r * 0.087), (26, 1.1, 0.9), 0, (a, 0, 0))
            for d in (-1, 1):
                c.bastao(h, "Palha sombra", (s * 13, 1 + d * r, cz + 1.4 - d * r * 0.087), (s * r, 1 + d * 13, cz + 1.4 - d * 13 * 0.087), 1.0, 0)
    cx(h, "Fita", (0, 1.6, cz + 3.8), (34.5, 34.5, 5.6), 1.0, (a, 0, 0))
    cx(h, "Palha", (0, 2.0, cz + 8.8), (33, 33, 6), 1.4, (a, 0, 0), topo=(0.93, 0.93))
    cx(h, "Palha luz", (0, 2.4, cz + 12.6), (26, 26, 3.4), 1.0, (a, 0, 0), topo=(0.8, 0.8))
    for s in (-1, 1):
        for k in range(3):
            cx(h, "Palha sombra", ((k - 1) * 8.5, 2 + s * 16.2, cz + 8.8 - s * 1.4), (1.1, 1.0, 5), 0, (a, 0, 0))
            cx(h, "Palha sombra", (s * 16.2, 2 + (k - 1) * 8.5, cz + 9), (1.0, 1.1, 5), 0, (a, 0, 0))


def nakiri(c, t, lado=1):
    """O facão largo de caçador de recompensas, sem bainha, pendurado na cintura por um laço de pano; vai para a mão nos clipes de espada.
    Paleta: Aço, Aço luz, Aço escuro, Ouro, Cabo, Laço."""
    onde, giro = Vector((lado * 27, -9, 108)), (52, 0, 180 - lado * 5)
    g = c.guardada(onde, giro)
    v = c.arma["giro"] @ Vector((0, -1, 0))
    c.bastao(t, "Laço", onde + v * 6 + Vector((-lado * 6, 0, 3)), onde + v * 13 + Vector((-lado * 1, 0, 0)), 5, 0)
    c.bastao(g, "Cabo", (0, 12, 0), (0, -7, 0), 4.4, 0.6)
    for k in range(3):
        c.caixa(g, "Laço", (0, 8 - k * 5, 0), (4.9, 1.2, 4.9), 0)
    c.caixa(g, "Ouro", (0, 13.4, 0), (5.6, 3.4, 5.6), 0.8)
    c.caixa(g, "Ouro", (0, -8, 0), (11, 2.4, 11), 1.6)                                # guarda redonda
    c.caixa(g, "Aço", (0, -35, -1), (1.8, 52, 8.4), 0.4)
    c.caixa(g, "Aço", (0, -58, -1.6), (1.8, 12, 11), 0)
    c.caixa(g, "Aço luz", (0, -37, -6.0), (0.9, 56, 2.2), 0)
    c.caixa(g, "Aço escuro", (0, -35, 2.8), (2.2, 50, 1.4), 0)


# 海 (Johnny) e 賊 (Yosaku): lado a lado, os dois rostos escrevem 海賊, "pirata"
UMI = ["#..#.....", ".#.######", "..#......", "#..#####.", ".#.#.#.#.", "..#######", ".#.#.#.#.", "#..#####.", "#......#."]
ZOKU = ["###..#.#.", "#.#..#..#", "########.", "#.#..#...", "###.###.#", "#.#.#.#.#", "###.#.#.#", ".#..###.#", "#.#....##"]


def no_lado(c, g, cor, linhas, face_x, cy, cz, pixel, lado):
    """Bitmap em relevo na face de FORA do braço (`lado` ±1), lido por quem olha daquele lado."""
    larg, alt = max(map(len, linhas)), len(linhas)
    for j, linha in enumerate(linhas):
        i = 0
        while i < len(linha):
            fim = i
            while fim < len(linha) and linha[fim] == "#":
                fim += 1
            if fim > i:
                c.caixa(g, cor, (lado * face_x, cy + lado * ((i + fim) / 2 - larg / 2) * pixel, cz + (alt / 2 - j - 0.5) * pixel), (0.9, (fim - i) * pixel, pixel), 0)
            i = max(fim, i + 1)


# ---------------------------------------------------------------- raros da Grand Line e do Novo Mundo (23/12/2026)
def redondo(c, g, cor, z, alt, w, d, chanfro=1.0, y=0):
    """Fatia de corpo redondo (barriga): três caixas em degrau nos cantos. `w`, `d`: meia largura e meia profundidade."""
    k = min(w, d) * 0.42
    for a in (0, k / 2, k):
        c.caixa(g, cor, (0, y, z), ((w - k + a) * 2, (d - a) * 2, alt), chanfro)


def saia_na_perna(c, p, s, cor, barra, z_topo, z_fim, larg, fundo, abre=1.2, meio=52):
    """Metade de vestido ou saia presa à coxa: parada, as duas metades leem como uma saia só; andando, a perna não atravessa o pano.
    Comprida, sai em duas peças que se encontram em `meio`, onde o jogo dobra o joelho."""
    f = lambda z: 1 + (abre - 1) * (z_topo - z) / (z_topo - z_fim)
    cortes = [z_topo, meio, z_fim] if z_fim < meio - 8 else [z_topo, z_fim]
    for a, b in zip(cortes, cortes[1:]):
        w, d = larg * f(b), fundo * f(b)
        c.caixa(p, cor, (s * w / 2, 0, (a + b) / 2), (w, d, a - b), 1.0, topo=(f(a) / f(b),) * 2, desl=(-s * (w - larg * f(a)) / 2, 0))
    w, d = larg * f(z_fim), fundo * f(z_fim)
    c.caixa(p, barra, (s * (w / 2 + 0.3), 0, z_fim + 1.6), (w + 1, d + 1.4, 3.6), 0.5)


def miolo_da_saia(c, q, cor, z_topo, z_fim, larg=20, fundo=16):
    """Pano parado entre as duas metades: em pé a saia não abre fresta no meio; andando ele cai entre as pernas."""
    c.caixa(q, cor, (0, 0, (z_topo + z_fim) / 2), (larg, fundo, z_topo - z_fim), 0.8, topo=(0.5, 0.8))


def olhos_grandes(c, h, iris, cilios="Pupila", z=182.5, olho="Olho", brilho=True):
    """Olho grande com cílios, por cima do rosto comum (sem sobrancelha)."""
    for s in (-1, 1):
        c.caixa(h, olho, (s * 7.4, -15.6, z), (9.4, 1.2, 7.4), 0)
        c.caixa(h, iris, (s * 6.9, -16.2, z - 0.2), (5.6, 0.9, 6.8), 0)
        c.caixa(h, "Pupila", (s * 6.9, -16.7, z - 0.4), (3.0, 0.7, 4.2), 0)
        if brilho:
            c.caixa(h, olho, (s * 6.9 - 1.4, -17.1, z + 1.8), (1.6, 0.5, 1.8), 0)
        c.caixa(h, cilios, (s * 7.6, -16.2, z + 4.2), (10.8, 2.0, 1.5), 0, (0, s * -5, 0))
        c.caixa(h, cilios, (s * 12.9, -15.8, z + 3.6), (3.2, 1.6, 1.4), 0, (0, s * -38, 0))


# 正義, "justiça": a escrita das costas do casaco (a mesma do Smoker, smoker_visual.py)
SEI = [".#########.", ".....#.....", ".....#.....", "..#..#.....", "..#..#####.", "..#..#.....", "..#..#.....", "..#..#.....", "###########"]
GI = ["...#.....#...", "....#...#....", ".###########.", "......#......", "..#########..", "......#......", "#############", "...##.#..#...",
      ".##.#.#...#..", "#############", "....#.#..#...", "..###..##..#.", "....#..##..#.", "..##.##..##.."]


def casaco_nos_ombros(c, t, cor, sombra, dragona, franja, letra="Letra", w=62, fim=72, ombro=29, y=17):
    """Casaco de oficial da Marinha pousado nos ombros, mangas vazias soltas atrás. Vai só até o meio da coxa e abre para trás."""
    alt = 158 - fim
    c.caixa(t, cor, (0, y + 8, fim + alt / 2), (w, 4.6, alt), 1.0, topo=(0.92, 1), desl=(0, -9))
    c.caixa(t, sombra, (0, y + 13, fim + 1.4), (w + 0.8, 5, 2.8), 0)
    f = lambda z: y + 8 - 9 * (z - fim) / alt + 2.3                                             # face de trás na altura z (`desl` só empurra o topo)
    for linhas, z, px in ((SEI, 134, 2.0), (GI, 107, 1.9)):
        c.desenho(t, letra, linhas, (0, f(z) + 0.6, z), px, 2.6)
    for s in (-1, 1):
        c.caixa(t, cor, (s * (w / 2 - 1), y - 1, fim + alt / 2 + 4), (4.4, 18, alt - 8), 0.9, topo=(1, 0.8), desl=(-s * 2, -6))
        c.caixa(t, cor, (s * ombro, 2, 158), (25, 31, 5.4), 1.2, (0, s * 11, 0))
        c.caixa(t, cor, (s * (ombro + 13), 6, 143), (6, 19, 28), 1.4, (0, s * -5, 0), topo=(1, 1.1))      # manga vazia
        c.caixa(t, cor, (s * 14.5, 3, 163), (4.4, 22, 9), 0.9, (0, s * 16, 0))                 # gola
        if dragona:
            c.caixa(t, dragona, (s * (ombro + 2), 0, 162), (20, 21, 3.4), 0.7, (0, s * 11, 0))
            c.caixa(t, franja, (s * (ombro + 2), 0, 164), (13, 14, 1.4), 0, (0, s * 11, 0))
            for k in range(5):
                c.caixa(t, dragona, (s * (ombro + 13.4), -8 + k * 4, 156.4), (2.6, 3, 7), 0, (0, s * 6, 0))
    c.caixa(t, cor, (0, 14, 163), (29, 4.4, 9), 0.9)


def espiral(c, g, cores, x, y, z0, z1, r0, r1, passo=6.4):
    """Cacho em parafuso: cubos girados um em relação ao outro, afinando."""
    n = max(2, round((z0 - z1) / passo))
    for i in range(n):
        k = i / (n - 1)
        r = r0 + (r1 - r0) * k
        c.caixa(g, cores[i % len(cores)], (x, y, z0 - (z0 - z1) * k), (r, r, passo * 1.15), 0.7, (0, 8 if i % 2 else -8, i * 31))
