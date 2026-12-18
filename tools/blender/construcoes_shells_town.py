"""CONSTRUÇÕES PRÓPRIAS DE SHELLS TOWN (4ª ilha, arco do Capitão Morgan) — 04/12/2026. Caixas voxel, como as da Dawn.

    blender -b --python tools/blender/construcoes_shells_town.py [-- --previa] [--so=st_estatua_morgan,...]

Referências do Codex em art_src/references/shells_town_codex/:
  - estatua_morgan_tres_vistas.png (a 1ª folha; a "alternativa" virou um pirata de tricórnio e foi descartada);
  - cruz_de_execucao.png.
Mesmas convenções de `casas_vila.py`: X largura, Y profundidade (FRENTE em −Y → +Z no jogo, virada para a vila), Z acima;
origem no centro da base, chão em z = 0. Saída: mapas/modelos/<id>.glb (+ .blend em art_src/blender/shells_town/);
registrar com tools/mapa_ilha/registrar_construcoes_shells_town.gd.

A estátua exporta o CORPO como objeto próprio (`Corpo`, origem no topo do pedestal) para o jogo tombá-lo quando o Morgan cai
(`ArcoDoMorgan.derrubar_estatua`). Escala: 10,4 m no total (pedestal 2,7 + figura 7,7) — a folha sugere 15 m, mas o pátio fica
dentro do muro do quartel e 15 m tamparia a torre (as escalas da folha são indicativas, diz o LEIA-ME do Codex).
"""
import os
import sys

import bpy

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")) \
    if "__file__" in globals() else "/home/gabriel-bitti/dev/skills-one-piece"
os.environ["CASAS_VILA_NAO_EXECUTAR"] = "1"
os.environ["CONSTRUCOES_DAWN_NAO_EXECUTAR"] = "1"
# o da Dawn já carrega o casas_vila (Modelo, casca, móveis…) e traz telhado_frontal, toldos e janela_falsa
exec(open(os.path.join(RAIZ, "tools", "blender", "construcoes_dawn.py")).read(), globals())

TEX = os.path.join(RAIZ, "assets", "textures", "dawn_island")      # pedra e madeira da Dawn (mesmo East Blue)
PREVIAS = os.path.join(RAIZ, "art_src", "validation", "shells_town", "construcoes")
FONTES = os.path.join(RAIZ, "art_src", "blender", "shells_town")
PALETA.update({
    "madeira": ("madeira.png", (0.55, 0.34, 0.19, 1), 0.0),
    "madeira_escura": ("madeira.png", (0.36, 0.23, 0.13, 1), 0.0),
    "pedra": ("pedra.png", (0.62, 0.6, 0.56, 1), 0.0),
    "pedra_capa": ("", (0.7, 0.65, 0.56, 1), 0.0),                   # o sobretudo, liso, para destacar do corpo
    "pedra_estatua": ("pedra.png", (0.78, 0.72, 0.62, 1), 0.0),     # arenito claro da folha
    "pedra_sombra": ("", (0.45, 0.41, 0.35, 1), 0.0),               # vincos, cinto, olhos: sem textura, para o detalhe se ler
    "pedra_ferro": ("", (0.42, 0.42, 0.44, 1), 0.0),                 # a mandíbula de ferro
    "musgo": ("", (0.4, 0.5, 0.24, 1), 0.0),
    "corda": ("", (0.8, 0.66, 0.4, 1), 0.0),
    "ferro": ("", (0.3, 0.3, 0.32, 1), 0.0),
    "toldo_azul": ("", (0.2, 0.34, 0.6, 1), 0.0),
    "flor_branca": ("", (0.95, 0.94, 0.9, 1), 0.0),
    "brasa": ("", (0.95, 0.45, 0.12, 1), 0.0),
    "pedra_branca": ("../vila_inicial/reboco_claro.png", (0.97, 0.96, 0.93, 1), 0.0),   # a pedra.png escurecia o branco da folha
    "pedra_base": ("pedra.png", (0.62, 0.6, 0.57, 1), 0.0),
    "faixa_azul": ("", (0.18, 0.31, 0.6, 1), 0.0),
    "telha_azul_st": ("", (0.2, 0.35, 0.68, 1), 0.0),
    "bandeira": ("", (0.96, 0.96, 0.97, 1), 0.0),
})


# ------------------------------------------------------------------------------------------------ estátua do Morgan
PEDESTAL_TOPO = 2.7
PISO_Q = 0.3          # topo do embasamento do quartel = chão do térreo


def pedestal_morgan(m):
    """Pedestal em três degraus, placa com a gaivota da Marinha em relevo na frente, musgo nos cantos."""
    m.bloco(-2.9, 2.9, -2.9, 2.9, 0.0, 0.35, "pedra")
    m.bloco(-2.5, 2.5, -2.5, 2.5, 0.35, 0.7, "pedra")
    m.bloco(-2.1, 2.1, -2.1, 2.1, 0.7, 2.4, "pedra_estatua")
    m.bloco(-2.35, 2.35, -2.35, 2.35, 2.4, PEDESTAL_TOPO, "pedra")
    # placa da frente (−Y): moldura e gaivota estilizada (duas asas em arco + corpo)
    m.bloco(-1.5, 1.5, -2.18, -2.1, 0.95, 2.15, "pedra_sombra", col=False)
    m.bloco(-1.35, 1.35, -2.22, -2.18, 1.05, 2.05, "pedra_estatua", col=False)
    for lado in (-1, 1):
        for k, (dx, dz) in enumerate([(0.15, 1.7), (0.35, 1.8), (0.55, 1.82), (0.75, 1.76), (0.92, 1.64)]):
            x = lado * dx
            m.bloco(min(x, x + lado * 0.2), max(x, x + lado * 0.2), -2.27, -2.22, dz - 0.07, dz + 0.07, "pedra_sombra", col=False)
    m.bloco(-0.08, 0.08, -2.27, -2.22, 1.35, 1.75, "pedra_sombra", col=False)
    m.bloco(-0.9, 0.9, -2.27, -2.22, 1.2, 1.28, "pedra_sombra", col=False)      # faixa sob a gaivota (lugar do "MARINE")
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * 2.9 - (0.5 if sx > 0 else 0), sx * 2.9 + (0.5 if sx < 0 else 0), sy * 2.5, sy * 2.92, 0.33, 0.4, "musgo", col=False)


def corpo_morgan(mats):
    """A figura, de pé sobre z = 0 (= topo do pedestal). Altura ~7,7 m. Lado direito da estátua = −X (o machado)."""
    c = Modelo("Corpo", mats)
    p, s, f, a = "pedra_estatua", "pedra_sombra", "pedra_ferro", "pedra"
    # botas e pernas
    for lado in (-1, 1):
        x0, x1 = (0.25, 1.2) if lado > 0 else (-1.2, -0.25)
        c.bloco(x0 - 0.05, x1 + 0.05, -0.75, 0.45, 0.0, 0.75, s, col=False)        # bota
        c.bloco(x0, x1, -0.45, 0.4, 0.75, 1.7, p, col=False)                         # canela
        c.bloco(x0 - 0.05, x1 + 0.05, -0.5, 0.45, 1.7, 3.3, p, col=False)            # coxa (calça larga)
        c.bloco(x0 + 0.1, x1 - 0.1, -0.52, -0.5, 2.0, 3.1, s, col=False)              # vinco da calça
    # quadril, cinto e fivela
    c.bloco(-1.3, 1.3, -0.55, 0.5, 3.3, 3.75, p, col=False)
    c.bloco(-1.35, 1.35, -0.6, 0.55, 3.75, 4.05, s, col=False)
    c.bloco(-0.3, 0.3, -0.66, -0.6, 3.72, 4.08, a, col=False)
    # tronco com o paletó trespassado (botões em duas colunas)
    c.bloco(-1.3, 1.3, -0.6, 0.55, 4.05, 5.6, p, col=False)
    for x in (-0.45, 0.45):
        for z in (4.35, 4.75, 5.15):
            c.bloco(x - 0.09, x + 0.09, -0.66, -0.6, z - 0.09, z + 0.09, s, col=False)
    c.bloco(-0.5, 0.5, -0.64, -0.6, 5.2, 5.6, s, col=False)                         # gola em V
    # sobretudo aberto em leque: abas na frente (das dragonas até o joelho, alargando embaixo) e a capa larga atrás
    for lado in (-1, 1):
        for (xi, xo, z0, z1) in [(0.85, 1.45, 4.0, 5.6), (0.95, 1.65, 3.0, 4.0), (1.05, 1.85, 2.0, 3.0), (1.15, 2.05, 1.2, 2.0)]:
            x0, x1 = (xi, xo) if lado > 0 else (-xo, -xi)
            c.bloco(x0, x1, -0.78, 0.6, z0, z1, "pedra_capa", col=False)
        x0, x1 = (0.85, 1.0) if lado > 0 else (-1.0, -0.85)
        c.bloco(x0, x1, -0.82, -0.78, 1.2, 5.6, s, col=False)                      # orla da aba
    c.bloco(-2.0, 2.0, 0.55, 0.85, 1.0, 5.7, "pedra_capa", col=False)                 # costas da capa
    c.bloco(-1.2, 1.2, 0.85, 0.9, 3.6, 5.2, s, col=False)                            # relevo "MARINE" nas costas
    # dragonas grandes, com franjas caindo sobre o braço
    for lado in (-1, 1):
        x0, x1 = (1.05, 2.55) if lado > 0 else (-2.55, -1.05)
        c.bloco(x0, x1, -0.7, 0.7, 5.6, 6.0, "pedra_capa", col=False)
        for k in range(5):
            fx = x0 + 0.1 + k * (x1 - x0 - 0.2) / 4
            c.bloco(fx - 0.07, fx + 0.07, -0.66, 0.66, 5.05, 5.6, s, col=False)
    # braço esquerdo (+X): punho fechado ao lado do corpo
    c.bloco(1.85, 2.45, -0.4, 0.35, 3.9, 5.55, p, col=False)
    c.bloco(1.9, 2.5, -0.45, 0.3, 3.3, 3.9, s, col=False)                            # punho da manga
    c.bloco(1.92, 2.52, -0.42, 0.28, 2.7, 3.3, p, col=False)                         # mão fechada
    # braço direito (−X) termina no MACHADO (a mão do Morgan), lâmina em meia-lua, gume para fora
    c.bloco(-2.45, -1.85, -0.4, 0.35, 3.9, 5.55, p, col=False)
    c.bloco(-2.5, -1.9, -0.45, 0.3, 3.3, 3.9, s, col=False)
    c.bloco(-2.35, -2.05, -0.2, 0.1, 1.9, 3.3, f, col=False)                         # haste
    for (z0, z1, xx) in [(1.3, 3.7, 0.0), (1.4, 3.6, 0.4), (1.55, 3.45, 0.8), (1.75, 3.25, 1.15), (2.05, 2.95, 1.45)]:
        c.bloco(-2.75 - xx, -2.35 - xx, -0.14, 0.14, z0, z1, f, col=False)          # lâmina em meia-lua (degraus voxel)
    c.bloco(-4.3, -4.1, -0.16, 0.16, 2.1, 2.9, "pedra_capa", col=False)              # gume claro
    # cabeça grande e quadrada: mandíbula de ferro larga e saliente, testa franzida, cabelo curto e chato
    c.bloco(-0.3, 0.3, -0.3, 0.3, 6.0, 6.15, p, col=False)                           # pescoço
    c.bloco(-0.8, 0.8, -0.6, 0.6, 6.65, 7.65, p, col=False)                          # crânio
    c.bloco(-0.95, 0.95, -0.85, 0.5, 6.0, 6.7, f, col=False)                         # mandíbula de ferro
    for x in (-0.66, -0.33, 0.0, 0.33, 0.66):
        c.bloco(x - 0.09, x + 0.09, -0.9, -0.85, 6.25, 6.5, "ferro", col=False)      # dentes de metal
    c.bloco(-0.7, 0.7, -0.75, -0.6, 7.08, 7.28, p, col=False)                        # testa saliente (sobrancelha)
    c.bloco(-0.6, -0.15, -0.8, -0.75, 7.1, 7.22, s, col=False)
    c.bloco(0.15, 0.6, -0.8, -0.75, 7.1, 7.22, s, col=False)
    c.bloco(-0.5, -0.22, -0.64, -0.6, 6.82, 7.04, "ferro", col=False)                # olhos fundos
    c.bloco(0.22, 0.5, -0.64, -0.6, 6.82, 7.04, "ferro", col=False)
    c.bloco(-0.12, 0.12, -0.75, -0.6, 6.72, 7.0, p, col=False)                       # nariz
    c.bloco(-0.85, 0.85, -0.65, 0.65, 7.65, 7.85, s, col=False)                      # cabelo raspado
    obj = c.construir()
    obj.location = (0.0, 0.0, PEDESTAL_TOPO)
    return obj


def modelo_estatua_morgan(m):
    # Só o pedestal colide: a figura tomba no jogo, e uma colisão fixa dela viraria parede invisível depois da queda.
    pedestal_morgan(m)


# ------------------------------------------------------------------------------------------------ cruz de execução
def modelo_cruz(m):
    """3,4 m. Poste 0,3 m, trave de 2,6 m a 2,5 m de altura (os braços do Zoro), escoras com ferragens, base de pedra em 2 degraus,
    cordas: X no cruzamento, voltas nas pontas da trave com laços pendurados, voltas na cintura."""
    m.bloco(-0.85, 0.85, -0.55, 0.55, 0.0, 0.15, "pedra")
    m.bloco(-0.65, 0.65, -0.42, 0.42, 0.15, 0.3, "pedra")
    m.bloco(-0.15, 0.15, -0.15, 0.15, 0.3, 3.4, "madeira")
    m.bloco(-1.3, 1.3, -0.14, 0.14, 2.37, 2.63, "madeira", col=False)
    for lado in (-1, 1):                                                              # escoras em degraus, de cada lado
        for k in range(4):
            x = lado * (0.2 + k * 0.12)
            m.bloco(min(x, x + lado * 0.14), max(x, x + lado * 0.14), -0.08, 0.08, 0.3 + (3 - k) * 0.14, 0.44 + (3 - k) * 0.14,
                "madeira_escura", col=False)
        m.bloco(lado * 0.7 - 0.1, lado * 0.7 + 0.1, -0.12, 0.12, 0.3, 0.42, "ferro", col=False)       # ferragem no pé
    # corda no cruzamento (X) e voltas
    m.bloco(-0.2, 0.2, -0.19, -0.15, 2.33, 2.67, "corda", col=False)
    m.bloco(-0.2, 0.2, 0.15, 0.19, 2.33, 2.67, "corda", col=False)
    for lado in (-1, 1):
        x = lado * 1.05
        m.bloco(x - 0.13, x + 0.13, -0.18, 0.18, 2.33, 2.67, "corda", col=False)                     # volta na ponta
        m.bloco(x - 0.04, x + 0.04, -0.17, -0.13, 1.95, 2.33, "corda", col=False)                     # laço pendurado
        m.bloco(x - 0.12, x + 0.12, -0.17, -0.13, 1.88, 1.96, "corda", col=False)
    m.bloco(-0.2, 0.2, -0.2, 0.2, 1.35, 1.6, "corda", col=False)                                    # cintura
    m.bloco(0.05, 0.13, -0.24, -0.2, 1.05, 1.35, "corda", col=False)                                # ponta solta


# ------------------------------------------------------------------------------------------------ restaurante da mãe da Rika
def toalha_xadrez(m, x, y, lx, ly, z):
    """Toalha quadriculada azul e branca sobre a mesa (folha do interior)."""
    passo = 0.25
    nx, ny = int(lx / passo), int(ly / passo)
    for i in range(nx):
        for j in range(ny):
            x0 = x - lx / 2 + i * passo
            y0 = y - ly / 2 + j * passo
            m.bloco(x0, x0 + passo, y0, y0 + passo, z, z + 0.03, "tecido_azul" if (i + j) % 2 == 0 else "pano", col=False)


def floreira(m, x0, x1, y0, y1, z):
    m.bloco(x0, x1, y0, y1, z, z + 0.3, "madeira_escura", col=False)
    m.bloco(x0 + 0.05, x1 - 0.05, y0 + 0.05, y1 - 0.05, z + 0.3, z + 0.42, "musgo", col=False)
    k = 0
    x = x0 + 0.15
    while x < x1 - 0.1:
        m.bloco(x - 0.07, x + 0.07, (y0 + y1) / 2 - 0.07, (y0 + y1) / 2 + 0.07, z + 0.42, z + 0.56, ("flor_branca", "flor")[k % 2], col=False)
        x, k = x + 0.3, k + 1


def modelo_restaurante(m):
    """Restaurante da mãe da Rika (folhas S4 do Codex, 05/12/2026): a FACHADA vem de restaurante_da_mae_da_rika_tres_vistas.png
    (reboco com enxaimel sobre pedra, telhado vermelho, toldos listrados azuis, varanda com corda, lampiões, floreiras) e o SALÃO da planta de
    restaurante_da_mae_da_rika_interior.png (8 × 6 m: porta no centro da frente, 4 mesas de toalha xadrez, balcão no fundo, cozinha atrás à
    direita com cortina). As duas folhas não batiam; a reconciliação: a planta manda no térreo, a fachada no volume e no telhado."""
    w, d = 8.0, 6.0
    base_da_casa(m, w, d)
    topo = casca(m, w, d, PE + 0.3, janelas_frente=(-2.5, 2.5), porta_x=0.0, mat_parede="reboco")
    moldura_porta(m, d, 0.0)
    moldura_janelas(m, w, d, 0, (-2.5, 2.5))
    m.bloco(-w / 2 + ESP, w / 2 - ESP, -d / 2 + ESP, d / 2 - ESP, PISO + PE + 0.3, PISO + PE + 0.55, "madeira", col=False)  # forro
    # enxaimel da fachada: travessa na altura do peitoril e mãos-francesas nos cantos
    m.bloco(-w / 2, w / 2, -d / 2 - 0.06, -d / 2, PISO + 0.75, PISO + 0.9, "madeira_escura", col=False)
    cume = telhado_frontal(m, w, d, topo)
    janela_falsa(m, 0.0, -d / 2 - 0.02, topo + 1.15, "y-", 0.8, 0.8)
    floreira(m, -0.6, 0.6, -d / 2 - 0.4, -d / 2 - 0.05, topo + 0.95)
    chamine(m, w / 2 - 1.1, d / 2 - 1.0, PISO + PE, cume + 0.8)
    # toldos listrados (azul e branco) sobre as duas janelas da frente
    zt = PISO + JANELA_A[1] + 0.25
    for jx in (-2.5, 2.5):
        faixas_de_toldo(m, jx - 0.95, jx + 0.95, -d / 2 - 1.0, -d / 2 - 0.05, zt, zt + 0.18, cores=("toldo_azul", "pano"), largura=0.38)
        m.bloco(jx - 0.95, jx + 0.95, -d / 2 - 1.04, -d / 2 - 0.98, zt - 0.25, zt, "toldo_azul", col=False)          # sanefa
        floreira(m, jx - 0.7, jx + 0.7, -d / 2 - 0.35, -d / 2 - 0.05, PISO + JANELA_A[0] - 0.45)
    # lampiões dos dois lados da porta
    for sx in (-1, 1):
        x = sx * 1.2
        m.bloco(x - 0.05, x + 0.05, -d / 2 - 0.35, -d / 2, PISO + 2.15, PISO + 2.22, "ferro", col=False)
        m.bloco(x - 0.12, x + 0.12, -d / 2 - 0.47, -d / 2 - 0.23, PISO + 1.8, PISO + 2.15, "lampiao_luz" if "lampiao_luz" in PALETA else "latao", col=False)
    # varanda baixa: deck de tábuas, cerca de corda entre pilaretes, mesinha de cada lado
    yv0, yv1 = -d / 2 - 2.0, -d / 2 - 0.15
    m.bloco(-w / 2, w / 2, yv0, yv1, -0.9, 0.15, "piso")
    for x in (-w / 2 + 0.15, -1.4, 1.4, w / 2 - 0.15):
        m.bloco(x - 0.1, x + 0.1, yv0 + 0.05, yv0 + 0.25, 0.15, 1.05, "madeira_escura")
    for (xa, xb) in ((-w / 2 + 0.15, -1.4), (1.4, w / 2 - 0.15)):
        m.bloco(xa, xb, yv0 + 0.1, yv0 + 0.2, 0.75, 0.83, "corda", col=False)
        m.bloco(xa, xb, yv0 + 0.1, yv0 + 0.2, 0.45, 0.5, "corda", col=False)
        m.col.append((xa, xb, yv0 + 0.05, yv0 + 0.25, 0.15, 1.0))
    for sx in (-1, 1):
        mesa(m, sx * 2.7, yv0 + 1.0, 0.9, 0.7, 0.75)
        toalha_xadrez(m, sx * 2.7, yv0 + 1.0, 1.0, 0.75, 0.15 + 0.75)
        cadeira(m, sx * 2.7 - 0.75, yv0 + 1.0, (1, 0))
    # lateral e fundos: barril, caixotes, rede com boias, trepadeira
    barril(m, w / 2 + 0.5, d / 2 - 1.0)
    m.bloco(w / 2 + 0.15, w / 2 + 0.85, -0.6, 0.1, 0.15, 0.75, "madeira")
    m.bloco(w / 2 + 0.2, w / 2 + 0.8, -0.55, 0.05, 0.75, 1.3, "madeira")
    for k in range(6):
        z = 0.9 + k * 0.28
        m.bloco(w / 2 + 0.02, w / 2 + 0.06, 0.6 + (k % 2) * 0.2, 1.6 - (k % 2) * 0.2, z, z + 0.04, "corda", col=False)   # rede
    for (y, z) in ((0.75, 1.0), (1.45, 1.3)):
        m.bloco(w / 2 + 0.06, w / 2 + 0.2, y - 0.08, y + 0.08, z, z + 0.16, ("tecido", "pano")[int(z * 10) % 2], col=False)  # boias
    for k in range(7):
        m.bloco(-w / 2 - 0.08, -w / 2 - 0.02, 1.4 + (k % 2) * 0.15, 1.6 + (k % 2) * 0.15, 0.3 + k * 0.32, 0.6 + k * 0.32, "musgo", col=False)  # trepadeira
    # ---- salão (planta do Codex)
    yb = d / 2 - ESP - 1.3                                   # balcão no fundo
    m.bloco(-3.1, 1.0, yb - 0.3, yb + 0.3, PISO, PISO + 1.05, "madeira")
    m.bloco(-3.2, 1.1, yb - 0.4, yb + 0.4, PISO + 1.05, PISO + 1.15, "madeira_escura")
    estante(m, -1.4, d / 2 - ESP - 0.2, 2.8, "y-")
    for k in range(6):
        x = -2.5 + k * 0.45
        m.bloco(x - 0.12, x + 0.12, d / 2 - ESP - 0.4, d / 2 - ESP - 0.2, PISO + 1.55, PISO + 1.75, ("pano", "latao", "tecido_azul")[k % 3], col=False)
    # cozinha atrás à direita: divisória com vão de cortina, fogão de pedra com brasa e panela
    xk = 1.6
    m.bloco(xk - 0.08, xk + 0.08, yb - 0.5, d / 2 - ESP, PISO, PISO + PE, "reboco")
    m.bloco(xk + 0.08, w / 2 - ESP, yb - 0.58, yb - 0.5, PISO + 1.9, PISO + PE, "reboco")
    for k in range(4):
        x = xk + 0.25 + k * 0.45
        m.bloco(x, x + 0.4, yb - 0.6, yb - 0.56, PISO + 1.2, PISO + 1.9, "toldo_azul" if k % 2 == 0 else "pano", col=False)   # cortina
    m.bloco(w / 2 - ESP - 1.2, w / 2 - ESP, d / 2 - ESP - 0.9, d / 2 - ESP, PISO, PISO + 0.9, "pedra")
    m.bloco(w / 2 - ESP - 1.0, w / 2 - ESP - 0.2, d / 2 - ESP - 0.75, d / 2 - ESP - 0.15, PISO + 0.9, PISO + 0.95, "brasa", col=False)
    m.bloco(w / 2 - ESP - 0.8, w / 2 - ESP - 0.4, d / 2 - ESP - 0.65, d / 2 - ESP - 0.25, PISO + 0.95, PISO + 1.25, "ferro", col=False)
    # as 4 mesas de toalha xadrez, 2 cadeiras cada
    for (x, y) in ((-2.2, -1.5), (2.2, -1.5), (-2.2, 0.1), (0.0, -0.7)):
        mesa(m, x, y, 1.2, 0.9)
        toalha_xadrez(m, x, y, 1.25, 1.0, PISO + 0.85)
        cadeira(m, x - 0.95, y, (1, 0))
        cadeira(m, x + 0.95, y, (-1, 0))
    lampiao(m, -2.2, -1.5, PISO + 0.88)
    lampiao(m, 2.2, -1.5, PISO + 0.88)
    tapete(m, 0.0, -2.0, 1.4, 1.0, "tecido_azul")


# ------------------------------------------------------------------------------------------------ quartel da 153ª
def telhado_de_quatro_aguas(m, x0, x1, y0, y1, z, mat="telha_azul_st", passo=1.3, altura=0.5, beiral=0.6):
    """Telhado em degraus que encolhem dos quatro lados (voxel), com beiral."""
    x0, x1, y0, y1 = x0 - beiral, x1 + beiral, y0 - beiral, y1 + beiral
    n = 0
    while x1 - x0 > 1.0 and y1 - y0 > 1.0:
        m.bloco(x0, x1, y0, y1, z + n * altura, z + (n + 1) * altura, mat, col=(n == 0))
        x0, x1, y0, y1, n = x0 + passo, x1 - passo, y0 + passo, y1 - passo, n + 1
    return z + n * altura


def janelas_da_fachada(m, xs, y, zs, face="y-", larg=1.2, alt=2.0):
    for x in xs:
        for z in zs:
            janela_falsa(m, x, y, z, face, larg, alt)


def gaivota(m, cx, y, cz, escala, mat, face="y-"):
    """Emblema da Marinha em blocos: as duas asas em arco e o corpo (a "gaivota" do letreiro)."""
    e = escala
    s = -1 if face == "y-" else 1
    y0, y1 = sorted((y, y + s * 0.12))
    for lado in (-1, 1):
        for (dx, dz) in ((0.2, 0.55), (0.55, 0.75), (0.95, 0.8), (1.35, 0.7), (1.7, 0.45), (1.95, 0.15)):
            x = cx + lado * dx * e
            m.bloco(min(x, x + lado * 0.4 * e), max(x, x + lado * 0.4 * e), y0, y1, cz + (dz - 0.13) * e, cz + (dz + 0.13) * e, mat, col=False)
    m.bloco(cx - 0.15 * e, cx + 0.15 * e, y0, y1, cz - 0.6 * e, cz + 0.6 * e, mat, col=False)
    m.bloco(cx - 0.9 * e, cx + 0.9 * e, y0, y1, cz - 0.8 * e, cz - 0.62 * e, mat, col=False)


ZT = 4.9              # teto do térreo do quartel (andares de cima são sólidos)
HALL = 3.3            # meia-largura do salão central


def katana(m, x, y, z, comprimento, cabo, bainha, giro=False):
    """Espada voxel deitada ao longo de X (ponta para +X): bainha, guarda de latão e cabo. `giro` = ao longo de Y."""
    def b(x0, x1, y0, y1, z0, z1, mat):
        if giro:
            m.bloco(y0 + x, y1 + x, x0 - x + y, x1 - x + y, z0, z1, mat, col=False)
        else:
            m.bloco(x0, x1, y0, y1, z0, z1, mat, col=False)
    b(x + comprimento * 0.18, x + comprimento, y - 0.035, y + 0.035, z, z + 0.09, bainha)       # bainha
    b(x + comprimento * 0.14, x + comprimento * 0.18, y - 0.07, y + 0.07, z - 0.01, z + 0.11, "latao")   # guarda
    b(x, x + comprimento * 0.14, y - 0.03, y + 0.03, z, z + 0.09, cabo)                           # cabo


def interior_do_quartel(m, pb, fa):
    """TÉRREO OCO do quartel (09/12/2026, relatório de teste: "a base do Morgan deve haver celas interiores, a cabine do capitão, a sala onde estarão as espadas do Zoro").
    Salão de entrada na torre (vão aberto em arco) que segue como corredor central até o fundo; à OESTE 3 celas (portas de ferro) e a sala das espadas do Zoro;
    à LESTE a sala da guarda e a cabine do capitão. Teto em ZT (andares de cima sólidos). As portas de 2,4 m viram folhas articuladas (CasasInterativas, prefixo `st_`).
    Medidas em m, Blender (frente em −Y): hall x ±HALL, y −13,2…13,2; salas a partir de |x| = HALL + 0,4."""
    cy = -8.0
    z0, z1 = PISO_Q, ZT
    W = HALL
    # ---- casca do térreo do corpo principal (paredes de 0,8 m): fundo, lados e frente em dois trechos (o salão abre no meio)
    m.bloco(-16, 16, 13.2, 14, z0, z1, pb)
    m.bloco(-16, -15.2, -6, 14, z0, z1, pb)
    m.bloco(15.2, 16, -6, 14, z0, z1, pb)
    m.bloco(-16, -W, -6, -5.2, z0, z1, pb)
    m.bloco(W, 16, -6, -5.2, z0, z1, pb)
    # ---- salão da torre: paredes ao lado (x de ±W até a pedra da torre) só ATÉ a frente do corpo principal; frente com ARCO aberto (x ±1,8, 4,0 m de altura)
    m.bloco(-6, -W, cy - 4.5, -6, z0, z1, pb)
    m.bloco(W, 6, cy - 4.5, -6, z0, z1, pb)
    m.bloco(-4.5, -W, -14, cy - 4.5, z0, z1, pb)
    m.bloco(W, 4.5, -14, cy - 4.5, z0, z1, pb)
    parede(m, "x", -14, -13.2, -4.5, 4.5, z0, z1, pb, [(-1.8, 1.8, z0, z0 + 4.0)])
    # ---- paredes do corredor central (x = ±W…±(W+0,4)) com as portas de cada sala
    X1 = W + 0.4
    p = 1.4 / 2
    portas_oeste = [(-3.7 - p, -3.7 + p), (-0.55 - p, -0.55 + p), (2.5 - p, 2.5 + p), (8.7 - p, 8.7 + p)]      # 3 celas + sala das espadas
    portas_leste = [(-0.7 - p, -0.7 + p), (8.7 - p, 8.7 + p)]                                              # sala da guarda + cabine do capitão
    parede(m, "y", -X1, -W, -5.2, 13.2, z0, z1, "pedra", [(a, b, z0, z0 + 2.4) for (a, b) in portas_oeste])
    parede(m, "y", W, X1, -5.2, 13.2, z0, z1, "pedra", [(a, b, z0, z0 + 2.4) for (a, b) in portas_leste])
    # ---- divisórias: entre as celas (y = −2,1 e 1,0), e entre celas/guarda e as salas do norte (y = 4,0)
    for y in (-2.1, 1.0):
        m.bloco(-15.2, -X1, y - 0.15, y + 0.15, z0, z1, "pedra")
    m.bloco(-15.2, -X1, 3.8, 4.2, z0, z1, "pedra")
    m.bloco(X1, 15.2, 3.8, 4.2, z0, z1, pb)
    # ---- CELAS (oeste, x −15,2…−4,1): banco de pedra, balde e correntes na parede do fundo
    for (ya, yb) in ((-5.2, -2.25), (-1.95, 0.85), (1.15, 3.8)):
        ym = (ya + yb) / 2
        m.bloco(-15.2, -13.2, ym - 0.5, ym + 0.5, z0, z0 + 0.5, "pedra")                    # banco-cama
        m.bloco(-15.2, -14.9, ym - 0.45, ym + 0.45, z0 + 0.5, z0 + 0.58, "tecido", col=False)  # cobertor
        m.bloco(-7.0, -6.45, ym - 0.18, ym + 0.18, z0, z0 + 0.34, "ferro", col=False)        # balde
        for k in range(3):
            m.bloco(-15.17, -15.05, ym - 0.35 + k * 0.3, ym - 0.28 + k * 0.3, z0 + 1.7 - k * 0.2, z0 + 2.3, "ferro", col=False)   # correntes
        m.bloco(-15.15, -15.0, ym - 0.3, ym + 0.3, z0 + 2.4, z0 + 2.5, "ferro", col=False)
        m.bloco(-15.15, -15.0, ym - 0.3, ym - 0.2, z0 + 1.2, z0 + 2.5, "ferro", col=False)
        lampiao(m, -4.6, ym - 1.0, z0 + 2.4)
    # ---- SALA DAS ESPADAS DO ZORO (oeste, x −15,2…−4,1; y 4,2…13,2): mostruário no centro, três espadas e armeiros nas paredes
    cx_s, cy_s = -9.6, 8.7
    m.bloco(cx_s - 1.6, cx_s + 1.6, cy_s - 0.7, cy_s + 0.7, z0, z0 + 0.9, "madeira_escura")                    # mostruário
    m.bloco(cx_s - 1.7, cx_s + 1.7, cy_s - 0.8, cy_s + 0.8, z0 + 0.9, z0 + 1.0, "madeira")                       # tampo
    m.bloco(cx_s - 1.4, cx_s + 1.4, cy_s - 0.55, cy_s + 0.55, z0 + 1.0, z0 + 1.04, "tecido_azul", col=False)    # veludo
    katana(m, cx_s - 1.3, cy_s - 0.35, z0 + 1.06, 1.1, "bandeira", "bandeira")                                # Wado Ichimonji (cabo e bainha brancos)
    katana(m, cx_s - 1.3, cy_s, z0 + 1.06, 1.1, "ferro_escuro", "preto")                                     # Sandai Kitetsu (negra)
    katana(m, cx_s - 1.3, cy_s + 0.35, z0 + 1.06, 1.1, "tecido_azul", "ferro_escuro")                        # Shuusui
    m.objetos.append(("EspadasZoro", cx_s, cy_s, z0 + 1.1))                                                      # gancho: o jogo põe as espadas reais aqui
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(cx_s + sx * 1.75 - 0.08, cx_s + sx * 1.75 + 0.08, cy_s + sy * 0.85 - 0.08, cy_s + sy * 0.85 + 0.08, z0 + 1.0, z0 + 2.0, "ferro", col=False)   # grade
    m.bloco(cx_s - 1.8, cx_s + 1.8, cy_s - 0.9, cy_s + 0.9, z0 + 2.0, z0 + 2.06, "ferro", col=False)
    for k, y in enumerate((5.4, 7.0, 10.4, 12.0)):                                                                  # armeiros na parede do oeste: espadas e lanças
        m.bloco(-15.0, -14.7, y - 0.55, y + 0.55, z0 + 0.9, z0 + 2.2, "madeira_escura", col=False)
        katana(m, -14.7, y, z0 + 1.2 + (k % 2) * 0.4, 1.0, "madeira_escura", "ferro_escuro", giro=True)
    barril(m, -14.4, 12.3)
    barril(m, -14.4, 11.4)
    bau(m, -5.4, 12.3, 1.0)
    lampiao(m, -4.6, 5.0, z0 + 2.4)
    lampiao(m, -4.6, 12.3, z0 + 2.4)
    tapete(m, cx_s, cy_s - 2.6, 3.4, 1.4, "tecido_azul")
    # ---- SALA DA GUARDA (leste, x 4,1…15,2; y −5,2…3,8): mesa, bancos, arma de fogo em rack, pólvora e munição
    mesa(m, 9.0, -1.0, 2.4, 1.1)
    for dx in (-1.2, 0.0, 1.2):
        cadeira(m, 9.0 + dx, -2.0, (0, 1))
        cadeira(m, 9.0 + dx, 0.0, (0, -1))
    for k in range(3):
        m.bloco(14.6, 14.9, -4.2 + k * 1.2, -3.4 + k * 1.2, z0 + 0.8, z0 + 2.2, "madeira_escura", col=False)    # rack
        mosquete(m, 14.6, -3.8 + k * 1.2, z0 + 1.4, 1.2)
    barril_polvora(m, 5.4, 2.8, z0)
    barril_polvora(m, 6.3, 2.8, z0)
    caixa_municao(m, 14.4, 2.8, z0)
    lampiao(m, 5.0, -4.8, z0 + 2.4)
    lampiao(m, 5.0, 3.0, z0 + 2.4)
    # ---- CABINE DO CAPITÃO MORGAN (leste, x 4,1…15,2; y 4,2…13,2): escrivaninha grande, cadeira de capitão, estante de mapas, baú, tapete, bandeira
    mesa(m, 9.6, 11.3, 3.0, 1.3, 0.95)
    cadeira(m, 9.6, 12.4, (0, -1))
    cadeira(m, 8.4, 10.0, (0, 1))
    cadeira(m, 10.8, 10.0, (0, 1))
    estante(m, 14.9, 8.7, 3.2, "x-")
    estante(m, 5.2, 12.9, 2.0, "y-")
    bau(m, 14.3, 5.2, 1.1)
    tapete(m, 9.6, 8.2, 4.2, 3.0, "tecido_azul")
    m.bloco(6.2, 7.4, 13.05, 13.2, z0 + 1.6, z0 + 3.4, "bandeira", col=False)                                      # bandeira da Marinha na parede do fundo
    gaivota(m, 6.8, 13.04, z0 + 2.5, 0.35, "faixa_azul", face="y+")
    m.bloco(9.0, 10.2, 13.1, 13.2, z0 + 1.7, z0 + 2.7, "reboco" if False else "bandeira", col=False)               # mapa-múndi
    lampiao(m, 5.0, 5.0, z0 + 2.4)
    lampiao(m, 14.0, 12.4, z0 + 2.4)
    lampiao(m, 9.6, 11.3, z0 + 0.95)
    # ---- SALÃO E CORREDOR: tapete azul do portão ao fundo, lampiões, pilares de banner
    tapete(m, 0.0, -8.0, 2.4, 11.0, "tecido_azul")
    tapete(m, 0.0, 4.0, 2.4, 14.0, "tecido_azul")
    for y in (-11.5, -8.0, -4.0, 1.0, 6.0, 11.0):
        lampiao(m, W - 0.2, y, z0 + 2.2)
        lampiao(m, -W + 0.2, y, z0 + 2.2)
    for y in (-9.5, 2.5, 9.5):
        m.bloco(-W + 0.05, -W + 0.3, y - 0.4, y + 0.4, z0 + 1.2, z0 + 3.6, fa, col=False)                    # banner da Marinha
        m.bloco(W - 0.3, W - 0.05, y - 0.4, y + 0.4, z0 + 1.2, z0 + 3.6, fa, col=False)


def modelo_quartel(m):
    """Quartel da 153ª (folha S1, base_153_tres_vistas.png, 05/12/2026): pedra branca com faixas azuis e telhados azuis; torre central
    octogonal (letreiro com a gaivota, cúpula em degraus, bandeira), corpo de 3 andares, alas de 2 andares com arcadas para o pátio, entrada
    em arco na base da torre e uma torre de vigia de madeira. O MURO com torreões e o portão já vêm do gerador do mapa; a estátua do Morgan
    fica no PÁTIO (`st_estatua_morgan`, que tomba), não no telhado. Sem interior: colisão por volume. Frente em −Y (o pátio e o portão)."""
    pb, fa = "pedra_branca", "faixa_azul"
    # embasamento e escadaria da entrada
    m.bloco(-28.5, 28.5, -14.5, 15.5, -1.0, 0.3, "pedra_base")
    for k in range(3):
        m.bloco(-4.0 - k * 0.6, 4.0 + k * 0.6, -14.5 - (k + 1) * 0.6, -14.5 - k * 0.6, -1.0, 0.3 - k * 0.1, "pedra_base")
    # corpo principal: 3 andares
    m.bloco(-16, 16, -6, 14, ZT, 13.3, pb)                                  # andares de cima: sólidos; o TÉRREO é oco (interior_do_quartel)
    for z in (4.5, 8.8):
        m.bloco(-16.1, 16.1, -6.1, 14.1, z, z + 0.45, fa, col=False)
    m.bloco(-16.3, 16.3, -6.3, 14.3, 13.3, 13.9, fa, col=False)
    janelas_da_fachada(m, (-14.0, -10.5, 10.5, 14.0), -6.0, (1.6, 5.8, 10.1))
    janelas_da_fachada(m, (-12.0, -6.0, 0.0, 6.0, 12.0), 14.0, (1.6, 5.8, 10.1), "y+")
    telhado_de_quatro_aguas(m, -16, 16, -6, 14, 13.9)
    # alas laterais: 2 andares, arcada para o pátio
    for lado in (-1, 1):
        xa, xb = sorted((lado * 16, lado * 27.5))
        m.bloco(xa, xb, -2, 14, 0.3, 9.3, pb)
        m.bloco(xa - 0.1, xb + 0.1, -2.1, 14.1, 4.5, 4.9, fa, col=False)
        m.bloco(xa - 0.2, xb + 0.2, -2.3, 14.3, 9.3, 9.8, fa, col=False)
        telhado_de_quatro_aguas(m, xa, xb, -2, 14, 9.8)
        janelas_da_fachada(m, (xa + 3.0, xb - 3.0), -2.0, (5.6,), larg=1.1, alt=1.8)
        # arcada: pilares e arcos escuros (vão sombreado) no térreo, de frente para o pátio
        for k in range(4):
            x = xa + 1.6 + k * ((xb - xa) - 3.2) / 3
            m.bloco(x - 0.9, x + 0.9, -2.15, -1.95, 0.3, 3.2, "madeira_escura" if False else "ferro", col=False)
            m.bloco(x - 0.6, x + 0.6, -2.2, -1.95, 3.2, 3.6, "ferro", col=False)
        janela_falsa(m, lado * 27.5, 6.0, 5.6, "x-" if lado < 0 else "x+", 1.1, 1.8)
    # torre central octogonal (duas caixas cruzadas), saliente para a frente
    cy = -8.0
    m.bloco(-6, 6, cy - 4.5, cy + 4.5, ZT, 22.3, pb)                         # torre: sólida do 2º andar para cima; o térreo é o salão de entrada
    m.bloco(-4.5, 4.5, cy - 6, cy + 6, ZT, 22.3, pb)
    for z in (4.5, 8.8, 13.1):
        m.bloco(-6.1, 6.1, cy - 4.6, cy + 4.6, z, z + 0.45, fa, col=False)
        m.bloco(-4.6, 4.6, cy - 6.1, cy + 6.1, z, z + 0.45, fa, col=False)
    # letreiro: painel azul com a gaivota branca (o "MARINE" da folha vira o emblema: texto não se lê em voxel a 50 m)
    m.bloco(-3.6, 3.6, cy - 6.25, cy - 6.05, 14.2, 20.6, fa, col=False)
    gaivota(m, 0.0, cy - 6.25, 17.6, 1.5, "bandeira")
    # entrada em arco na base da torre: porta dupla de madeira e moldura
    # (09/12/2026) o vão da entrada agora é ABERTO (o térreo é oco): moldura de madeira em vez do painel que o tampava
    for sx in (-1, 1):
        m.bloco(sx * 2.0 - 0.25, sx * 2.0 + 0.25, cy - 6.3, cy - 6.0, 0.3, 4.9, "madeira_escura", col=False)
    m.bloco(-2.3, 2.3, cy - 6.3, cy - 6.0, 4.3, 4.9, "madeira_escura", col=False)
    for sx in (-1, 1):
        m.bloco(sx * 3.0 - 0.6, sx * 3.0 + 0.6, cy - 6.7, cy - 6.0, 0.3, 4.9, pb)                          # pilares
        m.bloco(sx * 3.0 - 0.25, sx * 3.0 + 0.25, cy - 6.8, cy - 6.6, 3.0, 3.6, "latao", col=False)       # lanternas
    janelas_da_fachada(m, (-2.2, 2.2), cy - 6.0, (5.8, 10.1), larg=1.1, alt=1.9)
    # coroamento: parapeito azul com ameias, cúpula azul em degraus, lanternim e mastro com a bandeira da Marinha
    m.bloco(-6.3, 6.3, cy - 4.8, cy + 4.8, 22.3, 23.0, fa)
    m.bloco(-4.8, 4.8, cy - 6.3, cy + 6.3, 22.3, 23.0, fa)
    for (w, h) in ((5.2, 1.2), (4.4, 1.1), (3.4, 1.0), (2.3, 0.9), (1.2, 0.8)):
        z0 = 23.0 + sum(hh for (ww, hh) in ((5.2, 1.2), (4.4, 1.1), (3.4, 1.0), (2.3, 0.9), (1.2, 0.8)) if ww > w)
        m.bloco(-w, w, cy - w, cy + w, z0, z0 + h, "telha_azul_st", col=False)
    zt = 23.0 + 5.0
    m.bloco(-0.12, 0.12, cy - 0.12, cy + 0.12, zt, zt + 5.5, "ferro", col=False)
    m.bloco(0.12, 2.9, cy - 0.05, cy + 0.05, zt + 3.7, zt + 5.3, "bandeira", col=False)
    gaivota(m, 1.5, cy - 0.06, zt + 4.5, 0.32, "faixa_azul")
    # torre de vigia de madeira no canto da frente da ala oeste (como na folha)
    tx, ty = -25.0, -5.5
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(tx + sx * 1.3 - 0.15, tx + sx * 1.3 + 0.15, ty + sy * 1.3 - 0.15, ty + sy * 1.3 + 0.15, 0.3, 11.0, "madeira_escura")
    for z in (3.5, 7.0):
        m.bloco(tx - 1.45, tx + 1.45, ty - 1.45, ty + 1.45, z, z + 0.15, "madeira", col=False)
    m.bloco(tx - 1.7, tx + 1.7, ty - 1.7, ty + 1.7, 11.0, 11.3, "madeira")
    m.bloco(tx - 1.7, tx + 1.7, ty - 1.75, ty - 1.6, 11.3, 12.2, "madeira", col=False)
    telhado_de_quatro_aguas(m, tx - 1.5, tx + 1.5, ty - 1.5, ty + 1.5, 13.4, "madeira_escura", 0.5, 0.35, 0.4)
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(tx + sx * 1.5 - 0.08, tx + sx * 1.5 + 0.08, ty + sy * 1.5 - 0.08, ty + sy * 1.5 + 0.08, 11.3, 13.4, "madeira_escura", col=False)

    interior_do_quartel(m, pb, fa)


def banco_alto(m, x, y):
    """Banqueta de bar: assento redondo (quadrado em voxel) e pernas finas com apoio de pé."""
    z = PISO
    m.bloco(x - 0.22, x + 0.22, y - 0.22, y + 0.22, z + 0.62, z + 0.72, "madeira", col=False)
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(x + sx * 0.15 - 0.03, x + sx * 0.15 + 0.03, y + sy * 0.15 - 0.03, y + sy * 0.15 + 0.03, z, z + 0.62, "madeira_escura", col=False)
    m.bloco(x - 0.17, x + 0.17, y - 0.17, y + 0.17, z + 0.25, z + 0.29, "madeira_escura", col=False)
    m.bloco(x - 0.2, x + 0.2, y - 0.2, y + 0.2, z, z + 0.72, "madeira_escura", col=True)               # presença p/ colisão (uma caixa só)


def modelo_bar(m):
    """BAR DE SHELLS TOWN (09/12/2026, relatório de teste: "bar na ilha de Shells Town onde ocorre a prisão do Zoro em cutscene"). Casa de 11 × 8 m, uma porta na frente (−Y)
    e duas janelas; salão com BALCÃO de madeira ao fundo (prateleira de garrafas, barris, torneiras), banquetas, 3 mesas e a MESA DO ZORO no canto da frente — onde ele toma
    saquê quando a Marinha chega. Pontos de cena (empties no GLB, achados por nome pelo jogo): `PontoZoro_0` (o assento do Zoro), `PontoHelmeppo_0` (junto à porta),
    `PontoMarinheiro_0..2`. Placa pendurada ao lado da porta (caneca de latão), barris e banco na calçada."""
    w, d = 11.0, 8.0
    base_da_casa(m, w, d)
    topo = casca(m, w, d, PE + 0.5, janelas_frente=(-3.6, 3.6), porta_x=0.0, mat_parede="reboco")
    moldura_porta(m, d, 0.0)
    moldura_janelas(m, w, d, 0, (-3.6, 3.6))
    m.bloco(-w / 2 + ESP, w / 2 - ESP, -d / 2 + ESP, d / 2 - ESP, PISO + PE + 0.5, PISO + PE + 0.75, "madeira", col=False)   # forro
    m.bloco(-w / 2, w / 2, -d / 2 - 0.06, -d / 2, PISO + 0.75, PISO + 0.9, "madeira_escura", col=False)                           # enxaimel
    cume = telhado_frontal(m, w, d, topo)
    chamine(m, w / 2 - 1.2, d / 2 - 1.0, PISO + PE + 0.5, cume + 0.8)
    # ---- fachada: placa pendurada com caneca, toldos, barris e banco na calçada
    m.bloco(2.2, 2.35, -d / 2 - 1.15, -d / 2, PISO + 2.75, PISO + 2.85, "ferro", col=False)                                       # braço da placa
    m.bloco(2.05, 2.5, -d / 2 - 1.05, -d / 2 - 0.25, PISO + 1.75, PISO + 2.75, "madeira_escura", col=False)                       # placa
    m.bloco(2.0, 2.55, -d / 2 - 0.85, -d / 2 - 0.45, PISO + 2.0, PISO + 2.45, "latao", col=False)                                  # caneca
    m.bloco(2.0, 2.55, -d / 2 - 0.95, -d / 2 - 0.85, PISO + 2.3, PISO + 2.4, "latao", col=False)                                   # asa
    zt = PISO + JANELA_A[1] + 0.25
    for jx in (-3.6, 3.6):
        faixas_de_toldo(m, jx - 0.95, jx + 0.95, -d / 2 - 1.0, -d / 2 - 0.05, zt, zt + 0.18, cores=("toldo_azul", "pano"), largura=0.38)
        floreira(m, jx - 0.7, jx + 0.7, -d / 2 - 0.35, -d / 2 - 0.05, PISO + JANELA_A[0] - 0.45)
    barril(m, -1.7, -d / 2 - 0.55)
    barril(m, 1.7, -d / 2 - 0.55)
    m.bloco(-4.6, -2.6, -d / 2 - 1.0, -d / 2 - 0.5, PISO, PISO + 0.45, "madeira")                                                  # banco de fora
    # ---- salão: balcão ao fundo com passagem para o atendente (x 2,2…5,3), tampo e torneiras
    yb = d / 2 - ESP - 1.4
    m.bloco(-5.3, 2.2, yb - 0.3, yb + 0.3, PISO, PISO + 1.05, "madeira")
    m.bloco(-5.4, 2.3, yb - 0.4, yb + 0.4, PISO + 1.05, PISO + 1.15, "madeira_escura")
    m.bloco(2.2, 2.8, yb - 0.3, yb + 1.0, PISO, PISO + 1.05, "madeira")                                                            # ponta do balcão (L)
    m.bloco(2.1, 2.9, yb - 0.4, yb + 1.1, PISO + 1.05, PISO + 1.15, "madeira_escura")
    for tx in (-3.8, -2.6, -1.4):
        m.bloco(tx - 0.05, tx + 0.05, yb - 0.1, yb + 0.1, PISO + 1.15, PISO + 1.45, "latao", col=False)                           # torneiras
        m.bloco(tx - 0.05, tx + 0.18, yb - 0.1, yb + 0.1, PISO + 1.4, PISO + 1.46, "latao", col=False)
    for k in range(4):
        m.bloco(-0.7 + k * 0.35 - 0.1, -0.7 + k * 0.35 + 0.1, yb - 0.1, yb + 0.1, PISO + 1.15, PISO + 1.4, ("vidro" if "vidro" in PALETA else "latao"), col=False)  # canecas
    # atrás do balcão: prateleiras de garrafas na parede do fundo e barris
    estante(m, -2.2, d / 2 - ESP - 0.2, 6.0, "y-")
    for k in range(14):
        x = -4.9 + k * 0.5
        m.bloco(x - 0.08, x + 0.08, d / 2 - ESP - 0.45, d / 2 - ESP - 0.25, PISO + 1.6, PISO + 1.95, ("verde", "latao", "tecido_azul", "brasa")[k % 4], col=False)
        m.bloco(x - 0.08, x + 0.08, d / 2 - ESP - 0.45, d / 2 - ESP - 0.25, PISO + 1.1, PISO + 1.4, ("tecido_azul", "latao", "verde")[k % 3], col=False)
    barril(m, 3.4, d / 2 - ESP - 0.5)
    barril(m, 4.3, d / 2 - ESP - 0.5)
    barril(m, 4.7, d / 2 - ESP - 1.4)
    # banquetas diante do balcão
    for k in range(5):
        banco_alto(m, -4.3 + k * 1.3, yb - 0.95)
    # ---- mesas: duas no meio, uma à direita e a do Zoro no canto da frente (esquerda)
    for (x, y) in ((-0.2, -0.6), (3.3, -1.0)):
        mesa(m, x, y, 1.3, 1.0)
        toalha_xadrez(m, x, y, 1.35, 1.05, PISO + 0.85)
        cadeira(m, x - 1.0, y, (1, 0))
        cadeira(m, x + 1.0, y, (-1, 0))
        lampiao(m, x, y, PISO + 0.88)
    zx, zy = -3.6, -2.3
    mesa(m, zx, zy, 1.5, 1.0)
    toalha_xadrez(m, zx, zy, 1.55, 1.05, PISO + 0.85)
    for k, dx in enumerate((-0.45, 0.0, 0.45)):                                             # garrafas e copos do Zoro: a mesa já estava posta
        m.bloco(zx + dx - 0.07, zx + dx + 0.07, zy - 0.07, zy + 0.07, PISO + 0.85, PISO + 1.1, ("verde", "latao", "verde")[k], col=False)
    cadeira(m, zx, zy + 0.95, (0, -1))                                                     # assento do Zoro: de costas para a parede, olhando a porta
    cadeira(m, zx, zy - 0.95, (0, 1))
    m.objetos.append(("PontoZoro", zx, zy + 0.95, PISO + 0.5))
    m.objetos.append(("PontoHelmeppo", 0.0, -d / 2 + 1.1, PISO))
    for k, px in enumerate((-1.3, 1.3, 0.0)):
        m.objetos.append(("PontoMarinheiro", px, -d / 2 + (1.0 if k < 2 else 1.9), PISO))
    lampiao(m, zx, zy, PISO + 0.88)
    # cartaz de PROCURADO e lampiões na parede da direita
    m.bloco(w / 2 - ESP - 0.06, w / 2 - ESP, 0.4, 1.2, PISO + 1.4, PISO + 2.2, "pano", col=False)
    for y in (-2.6, 0.0, 2.4):
        lampiao(m, w / 2 - ESP - 0.2, y, PISO + 1.9)
        lampiao(m, -w / 2 + ESP + 0.2, y, PISO + 1.9)
    tapete(m, 0.0, -1.4, 2.4, 1.6, "tecido_azul")


MODELOS = {
    "st_estatua_morgan": ("Estátua do Capitão Morgan (voxel)", modelo_estatua_morgan),
    "st_cruz_execucao": ("Cruz de execução da 153ª (voxel)", modelo_cruz),
    "st_restaurante": ("Restaurante da mãe da Rika (voxel)", modelo_restaurante),
    "st_quartel_153": ("Quartel da 153ª da Marinha (voxel)", modelo_quartel),
    "st_bar": ("Bar de Shells Town (voxel)", modelo_bar),
}
CORTES = {"st_restaurante": 3.2, "st_quartel_153": 4.5, "st_bar": 3.4}          # abaixo do forro, para a prévia de dentro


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
        extras = pecas_moveis(m, mats)                       # portas/janelas articuladas (CasasInterativas: prefixo st_)
        if id_ == "st_estatua_morgan":
            extras.append(corpo_morgan(mats))
        exportar(id_, obj, col, extras)
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(FONTES, id_ + ".blend"))
        print("ST_CONSTRUCAO", id_, "caixas:", len(m.verts) // 8, "colisao:", len(m.col), "dims:", tuple(round(v, 2) for v in obj.dimensions),
              "extras:", [(e.name, tuple(round(v, 2) for v in e.dimensions)) for e in extras])
        if previa:
            fotografar(id_)
            if id_ in CORTES:
                limpar()
                m2 = Modelo(id_, materiais())
                m2.corte = CORTES[id_]
                fn(m2)
                m2.construir()
                fotografar(id_ + "_dentro")


def fotografar(id_):
    """Duas vistas (3/4 frente e 3/4 costas) de todos os objetos visíveis."""
    import mathutils
    scene = bpy.context.scene
    try:
        scene.render.engine = "BLENDER_WORKBENCH"
    except TypeError:
        pass
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "TEXTURE"
    scene.render.resolution_x = 800
    scene.render.resolution_y = 800
    visiveis = [o for o in scene.objects if o.type == "MESH" and not o.hide_render and o.name != "Colisao"]
    pts = [o.matrix_world @ mathutils.Vector(c) for o in visiveis for c in o.bound_box]
    lo = mathutils.Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = mathutils.Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    centro = (lo + hi) / 2
    dims = max(hi - lo)
    cam_data = bpy.data.cameras.new("cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = dims * 1.25
    cam = bpy.data.objects.new("cam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    for nome, d in (("frente", (0.8, -1.3, 0.45)), ("costas", (-0.8, 1.3, 0.45)), ("cima", (0.0, -0.05, 1.8))):
        cam.location = centro + mathutils.Vector(d) * dims
        cam.rotation_euler = (centro - cam.location).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = os.path.join(PREVIAS, "%s_%s.png" % (id_, nome))
        bpy.ops.render.render(write_still=True)


_args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
_so = next((a.split("=", 1)[1].split(",") for a in _args if a.startswith("--so=")), None)
gerar(_so, previa="--previa" in _args)
