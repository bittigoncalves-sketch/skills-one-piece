"""FAUNA VOXEL DA 1ª E DA 2ª ILHA (04/12/2026, docs/FAUNA_ILHAS_1_E_2_PLANO.md fase H3) — Blender headless.

    blender -b --python tools/blender/animais_ilhas.py -- --previa            # todas + prévias
    blender -b --python tools/blender/animais_ilhas.py -- --so=macaco,raposa  # só algumas

Mesmo gerador da Dawn (`animais_dawn.py`: caixas, esqueleto, clipes, exportação) com outras pastas e as 12 espécies do lote H do Codex
(folhas em art_src/references/fauna_ilhas_1_2_codex/, azulejos 16×16 em assets/textures/fauna_ilhas_1_2/<id>/<material>.png).
Novo aqui: o molde BÍPEDE (macaco e macaco-alfa ficam em pé nas folhas) e os clipes dele. O gorila anda nos nós dos dedos (quadrúpede).

Saídas: mapas/modelos/fauna_<id>.glb · art_src/blender/fauna_ilhas/<id>.blend · manifesto.json · art_src/validation/fauna_ilhas/<id>_*.png.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import animais_dawn as D  # noqa: E402

D.PASTA_BLEND = os.path.join(D.RAIZ, "art_src", "blender", "fauna_ilhas")
D.PASTA_TEX_CODEX = os.path.join(D.RAIZ, "assets", "textures", "fauna_ilhas_1_2")
D.PASTA_TEX_PROV = os.path.join(D.PASTA_BLEND, "azulejos")
D.PASTA_PREVIA = os.path.join(D.RAIZ, "art_src", "validation", "fauna_ilhas")
D.MANIFESTO = os.path.join(D.PASTA_BLEND, "manifesto.json")
Bicho, quadrupede, olhos, ave, _orelhas = D.Bicho, D.quadrupede, D.olhos, D.ave, D._orelhas


# ------------------------------------------------------------------------------------------------ molde bípede (primata em pé)
def bipede(b, perna, esp_perna, tronco, braco, cabeca, mat_corpo="pelo", mat_cabeca=None, cauda=None):
    """Pernas no quadril, tronco em pé, braços nos ombros (pendurados), cabeça em cima e cauda opcional (lista de gomos que sobem
    em curva). Ossos: corpo, perna_e/d, braco_e/d, cabeca, cauda — os clipes `clipes_bipede` usam esses nomes. Devolve o centro da cabeça."""
    mat_cabeca = mat_cabeca or mat_corpo
    tl, tp, ta = tronco                                 # largura, profundidade, altura
    b.osso("corpo", "root", (0, 0, perna))
    b.caixa("corpo", (0, 0, perna + ta / 2), (tl, tp, ta), mat_corpo)
    for nome, sx in (("perna_e", 1), ("perna_d", -1)):
        x = sx * (tl / 2 - esp_perna / 2)
        b.osso(nome, "corpo", (x, 0, perna))
        b.caixa(nome, (x, 0, perna / 2), (esp_perna, esp_perna * 1.1, perna + 0.01), mat_corpo)
    bc, be = braco                                      # comprimento, espessura
    zo = perna + ta - be / 2
    for nome, sx in (("braco_e", 1), ("braco_d", -1)):
        x = sx * (tl / 2 + be / 2)
        b.osso(nome, "corpo", (x, 0, zo))
        b.caixa(nome, (x, 0, zo - bc / 2 + be / 2), (be, be, bc), mat_corpo)
    cw, cd, ch = cabeca
    b.osso("cabeca", "corpo", (0, 0, perna + ta))
    cc = (0, -0.01, perna + ta + ch / 2)
    b.caixa("cabeca", cc, (cw, cd, ch), mat_cabeca)
    if cauda:
        b.osso("cauda", "corpo", (0, tp / 2, perna + 0.02))
        for centro, tam in cauda:
            b.caixa("cauda", centro, tam, mat_corpo)
    return cc


def clipes_bipede(c, larg):
    pernas = lambda a: {"perna_e": (a,), "perna_d": (-a,), "braco_e": (-a * 0.8,), "braco_d": (a * 0.8,)}
    c.clipe("idle", 48, {0: {}, 16: {"cabeca": (0, 18), "cauda": (0, 15), "braco_e": (-4,), "root_z": 0.005},
                         32: {"cabeca": (0, -14), "cauda": (0, -12), "braco_d": (-4,)}, 48: {}}, laco=True)
    c.clipe("walk", 16, {0: {**pernas(26), "corpo": (0, 0, 3)}, 4: {"root_z": 0.015}, 8: {**pernas(-26), "corpo": (0, 0, -3)},
                         12: {"root_z": 0.015}, 16: {**pernas(26), "corpo": (0, 0, 3)}}, laco=True)
    c.clipe("run", 10, {0: {**pernas(45), "corpo": (10,)}, 3: {"root_z": 0.05, "corpo": (10,)}, 5: {**pernas(-45), "corpo": (10,)},
                        8: {"root_z": 0.05, "corpo": (10,)}, 10: {**pernas(45), "corpo": (10,)}}, laco=True)
    # golpe: ergue os dois braços (para a frente e para cima) e desce batendo
    c.clipe("attack", 18, {0: {}, 6: {"braco_e": (-150,), "braco_d": (-150,), "corpo": (-8,), "root_y": 0.06},
                           10: {"braco_e": (-30,), "braco_d": (-30,), "corpo": (14,), "root_y": -0.12, "cabeca": (10,)},
                           18: {}}, impacto=10)
    c.clipe("damage", 8, {0: {}, 2: {"corpo": (-12,), "cabeca": (-15,), "braco_e": (20,), "braco_d": (20,), "root_y": 0.08}, 8: {}})
    c.clipe("death", 26, {0: {}, 10: {"root": (-35, 0, 0), "braco_e": (-40,), "braco_d": (-40,)},
                          20: {"root": (-90, 0, 0), "root_z": larg * 0.3, "braco_e": (-90,), "braco_d": (-90,)},
                          26: {"root": (-90, 0, 0), "root_z": larg * 0.3, "braco_e": (-90,), "braco_d": (-90,)}})


def _cauda_curva(y0, z0, comp, esp, gomos=5):
    """Cauda que sai para trás e sobe em curva (macaco): gomos em arco."""
    r = []
    for k in range(gomos):
        a = math.radians(10 + k * 22)
        r.append(((0, y0 + math.cos(a) * comp * (k + 0.5) / gomos, z0 + math.sin(a) * comp * (k + 0.5) / gomos * 0.9),
                  (esp, comp / gomos + esp * 0.5, esp)))
    return r


# ------------------------------------------------------------------------------------------------ espécies do lote H
def _macaco(id_, k, alfa=False):
    b = Bicho(id_, 0.0125 * k)
    b.mat("pelo", "#7a4a26", "pelo"); b.mat("claro", "#d8b48a"); b.mat("rosto", "#e8b898"); b.mat("olho", "#141414"); b.mat("unha", "#3a2a20")
    if alfa:
        b.mat("costas", "#c8c8c8", "pelo"); b.mat("pintura", "#e8e0d0"); b.mat("rosto", "#c83a30")
    perna, tronco, braco, cab = 0.22 * k, (0.22 * k, 0.16 * k, 0.24 * k), (0.27 * k, 0.07 * k), (0.2 * k, 0.18 * k, 0.19 * k)
    cc = bipede(b, perna, 0.08 * k, tronco, braco, cab, cauda=_cauda_curva(0.08 * k, 0.24 * k, 0.5 * k, 0.045 * k))
    b.caixa("corpo", (0, -0.081 * k, 0.33 * k), (0.15 * k, 0.012 * k, 0.17 * k), "claro")                 # barriga clara
    b.caixa("cabeca", (0, cc[1] - 0.091 * k, cc[2] - 0.02 * k), (0.15 * k, 0.012 * k, 0.13 * k), "rosto")  # máscara do rosto
    b.caixa("cabeca", (0, cc[1] - 0.11 * k, cc[2] - 0.05 * k), (0.09 * k, 0.04 * k, 0.06 * k), "claro")   # focinho
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.115 * k, cc[1], cc[2] + 0.0), (0.04 * k, 0.05 * k, 0.07 * k), "claro")  # orelhas de lado
    olhos(b, cc, cab, 0.04 * k, 0.15, 0.025 * k)
    for nome in ("braco_e", "braco_d"):                                                               # mãos escuras
        x, y, z = b.ossos[nome][1]
        b.caixa(nome, (x, y, z - 0.27 * k + 0.02 * k), (0.075 * k, 0.075 * k, 0.04 * k), "unha")
    if alfa:
        b.caixa("corpo", (0, 0.02 * k, 0.43 * k), (0.32 * k, 0.24 * k, 0.12 * k), "costas")                # juba prateada nos ombros
        b.caixa("cabeca", (0, cc[1] + 0.03 * k, cc[2] + 0.04 * k), (0.28 * k, 0.2 * k, 0.24 * k), "costas")
        b.caixa("cabeca", (0, cc[1] - 0.075 * k, cc[2] - 0.0), (0.2 * k, 0.012 * k, 0.16 * k), "rosto")   # rosto vermelho por cima
        for sx in (1, -1):                                                                              # pintura de guerra
            b.caixa("cabeca", (sx * 0.05 * k, cc[1] - 0.083 * k, cc[2] + 0.04 * k), (0.03 * k, 0.006 * k, 0.07 * k), "pintura")
        b.caixa("corpo", (0, -0.084 * k, 0.4 * k), (0.12 * k, 0.006 * k, 0.03 * k), "pintura")
    return b


def esp_macaco():
    return _macaco("macaco", 1.0)


def esp_macaco_alfa():
    return _macaco("macaco_alfa", 1.7, alfa=True)


def esp_gorila_montanhas():
    b = Bicho("gorila_montanhas", 0.05)
    b.mat("pelo", "#2a2a2e", "pelo"); b.mat("costas", "#a8a8ac", "pelo"); b.mat("rosto", "#3a3634"); b.mat("focinho", "#4a4440")
    b.mat("mao", "#1e1e20"); b.mat("unha", "#5a5450"); b.mat("olho", "#6a4020")
    cab = (0.5, 0.45, 0.52)
    lombo, cc = quadrupede(b, 1.15, 1.0, 0.95, 0.72, 0.34, cab, cab_frente=0.18, cab_alt=0.7, mat_corpo="pelo")
    b.caixa("corpo", (0, -0.3, lombo + 0.16), (1.1, 0.6, 0.34), "pelo")                 # ombros enormes (corcova da frente)
    b.caixa("corpo", (0, 0.25, lombo + 0.02), (0.8, 0.55, 0.1), "costas")              # costas prateadas
    b.caixa("cabeca", (0, cc[1] - 0.2, cc[2] - 0.06), (0.36, 0.1, 0.3), "rosto")       # rosto
    b.caixa("cabeca", (0, cc[1] - 0.26, cc[2] - 0.12), (0.26, 0.08, 0.14), "focinho")
    b.caixa("cabeca", (0, cc[1] - 0.22, cc[2] + 0.1), (0.42, 0.12, 0.08), "pelo")      # arco das sobrancelhas
    b.caixa("cabeca", (0, cc[1] + 0.06, cc[2] + 0.3), (0.3, 0.3, 0.14), "pelo")        # crista da cabeça
    olhos(b, cc, cab, 0.11, 0.08, 0.06)
    for nome in ("pata_fe", "pata_fd"):                                                # braços mais grossos, punhos
        x, y, _ = b.ossos[nome][1]
        b.caixa(nome, (x, y, 0.45), (0.42, 0.42, 0.5), "pelo")
        b.caixa(nome, (x, y - 0.04, 0.06), (0.4, 0.44, 0.12), "mao")
    return b


def esp_raposa():
    b = Bicho("raposa", 0.02)
    b.mat("pelo", "#d8641e", "pelo"); b.mat("claro", "#f4ece0"); b.mat("nariz", "#141414"); b.mat("olho", "#141414"); b.mat("pata", "#2a1e1a")
    cab = (0.2, 0.22, 0.18)
    lombo, cc = quadrupede(b, 0.62, 0.22, 0.2, 0.3, 0.07, cab, cab_frente=0.06, cab_alt=1.0, cauda=(0.55, 0.15, 22))
    b.caixa("cabeca", (0, cc[1] - 0.15, cc[2] - 0.04), (0.1, 0.12, 0.08), "claro")      # focinho fino
    b.caixa("cabeca", (0, cc[1] - 0.215, cc[2] - 0.02), (0.04, 0.012, 0.03), "nariz")
    b.caixa("corpo", (0, -0.32, lombo - 0.12), (0.16, 0.03, 0.14), "claro")             # peito branco
    for sx in (1, -1):                                                                   # orelhas altas, ponta escura
        b.caixa("cabeca", (sx * 0.06, cc[1] + 0.03, cc[2] + 0.12), (0.06, 0.03, 0.08), "pelo")
        b.caixa("cabeca", (sx * 0.06, cc[1] + 0.03, cc[2] + 0.17), (0.06, 0.03, 0.025), "pata")
    cy, cz = b.ossos["cauda"][1][1], b.ossos["cauda"][1][2]
    b.caixa("cauda", (0, cy + 0.5, cz - 0.2), (0.16, 0.12, 0.14), "claro")              # ponta branca da cauda
    for nome in ("pata_fe", "pata_fd", "pata_te", "pata_td"):                            # "meias" escuras
        x, y, _ = b.ossos[nome][1]
        b.caixa(nome, (x, y, 0.07), (0.075, 0.075, 0.14), "pata")
    olhos(b, cc, cab, 0.05, 0.2, 0.025)
    return b


def esp_alce():
    b = Bicho("alce", 0.05)
    b.mat("pelo", "#4a3020", "pelo"); b.mat("focinho", "#6a4a34"); b.mat("galhada", "#c8b890"); b.mat("casco", "#2a2420"); b.mat("olho", "#141414")
    cab = (0.34, 0.62, 0.4)
    lombo, cc = quadrupede(b, 1.9, 0.7, 0.85, 1.15, 0.18, cab, cab_frente=0.0, cab_alt=1.0, cauda=(0.12, 0.12, 50))
    b.caixa("corpo", (0, -0.55, lombo + 0.12), (0.6, 0.6, 0.26), "pelo")               # cernelha alta
    b.caixa("cabeca", (0, -0.95, lombo + 0.0), (0.3, 0.3, 0.6), "pelo")                # pescoço
    b.caixa("cabeca", (0, cc[1] - 0.3, cc[2] - 0.08), (0.3, 0.2, 0.28), "focinho")     # focinho largo caído
    b.caixa("cabeca", (0, cc[1] + 0.05, cc[2] - 0.38), (0.08, 0.1, 0.24), "pelo")      # barbela
    for sx in (1, -1):                                                                 # galhada em pá, larga
        b.caixa("cabeca", (sx * 0.22, cc[1] + 0.15, cc[2] + 0.22), (0.18, 0.08, 0.08), "galhada")
        b.caixa("cabeca", (sx * 0.55, cc[1] + 0.15, cc[2] + 0.32), (0.55, 0.32, 0.06), "galhada")
        for k in range(4):
            b.caixa("cabeca", (sx * (0.4 + k * 0.13), cc[1] + 0.15, cc[2] + 0.42), (0.05, 0.05, 0.16), "galhada")
    for nome in ("pata_fe", "pata_fd", "pata_te", "pata_td"):
        x, y, _ = b.ossos[nome][1]
        b.caixa(nome, (x, y, 0.05), (0.2, 0.2, 0.1), "casco")
    olhos(b, cc, cab, 0.13, 0.25, 0.05)
    return b


def _bovino(b, k, corcova, mat_corcova, chifre_largo):
    cab = (0.5 * k, 0.5 * k, 0.5 * k)
    lombo, cc = quadrupede(b, 1.7 * k, 0.85 * k, 0.85 * k, 0.75 * k, 0.24 * k, cab, cab_frente=0.1, cab_alt=0.5, cauda=(0.5, 0.08, 75))
    b.caixa("corpo", (0, -0.45 * k, lombo + corcova / 2 - 0.05), (0.79 * k, 0.75 * k, corcova), mat_corcova)   # mais estreita que o corpo: sem faces coplanares
    b.caixa("cabeca", (0, cc[1] - 0.24 * k, cc[2] - 0.12 * k), (0.34 * k, 0.12 * k, 0.24 * k), "focinho")
    for sx in (1, -1):
        if chifre_largo:                                                               # búfalo: chifres para o lado e para cima
            b.caixa("cabeca", (sx * 0.4 * k, cc[1], cc[2] + 0.18 * k), (0.34 * k, 0.12 * k, 0.12 * k), "chifre")
            b.caixa("cabeca", (sx * 0.58 * k, cc[1], cc[2] + 0.32 * k), (0.1 * k, 0.1 * k, 0.24 * k), "chifre")
        else:                                                                          # bisão: chifres curtos
            b.caixa("cabeca", (sx * 0.3 * k, cc[1], cc[2] + 0.2 * k), (0.12 * k, 0.08 * k, 0.08 * k), "chifre")
            b.caixa("cabeca", (sx * 0.34 * k, cc[1], cc[2] + 0.27 * k), (0.06 * k, 0.06 * k, 0.1 * k), "chifre")
    for nome in ("pata_fe", "pata_fd", "pata_te", "pata_td"):
        x, y, _ = b.ossos[nome][1]
        b.caixa(nome, (x, y, 0.05), (0.26 * k, 0.26 * k, 0.1), "casco")
    olhos(b, cc, cab, 0.15 * k, 0.15, 0.05)
    return b, cc, lombo


def esp_bufalo():
    b = Bicho("bufalo", 0.05)
    b.mat("pelo", "#3a3430", "pelo"); b.mat("focinho", "#5a504a"); b.mat("chifre", "#d8d0c0"); b.mat("casco", "#1e1a18"); b.mat("olho", "#141414")
    _bovino(b, 1.0, 0.12, "pelo", True)
    return b


def esp_bisao():
    b = Bicho("bisao", 0.05)
    b.mat("pelo", "#6a4228", "pelo"); b.mat("crina", "#3e2414", "pelo"); b.mat("focinho", "#2a1e18"); b.mat("chifre", "#2a2622")
    b.mat("casco", "#1e1a18"); b.mat("olho", "#141414")
    b, cc, lombo = _bovino(b, 1.05, 0.45, "crina", False)
    b.caixa("cabeca", (0, cc[1] + 0.05, cc[2] + 0.05), (0.62, 0.42, 0.62), "crina")      # cabeça peluda
    b.caixa("cabeca", (0, cc[1] - 0.12, cc[2] - 0.38), (0.24, 0.16, 0.3), "crina")        # barba
    return b


def esp_lagarto():
    b = Bicho("lagarto", 0.0125)
    b.mat("escamas", "#5a8a34", "escamas", "#3e6224"); b.mat("barriga", "#c8d08a"); b.mat("olho", "#d8c020"); b.mat("unha", "#2a2a22")
    cab = (0.14, 0.18, 0.09)
    lombo, cc = quadrupede(b, 0.45, 0.2, 0.1, 0.08, 0.06, cab, cab_frente=0.04, cab_alt=0.5, cauda=(0.6, 0.07, 4),
                           mat_corpo="escamas", abre=0.04)
    b.caixa("corpo", (0, 0, lombo - 0.105), (0.16, 0.4, 0.012), "barriga")
    for k in range(5):                                                                 # cristinha do dorso
        b.caixa("corpo", (0, -0.16 + k * 0.08, lombo + 0.012), (0.03, 0.04, 0.025), "escamas")
    for sx in (1, -1):
        b.caixa("cabeca", (sx * 0.06, cc[1] - 0.02, cc[2] + 0.04), (0.035, 0.04, 0.035), "olho")
    return b


def esp_aguia():
    b = Bicho("aguia", 0.03)
    b.mat("penas", "#6a4422", "penas", "#4a2e18"); b.mat("asa", "#4a2e18", "penas", "#2a1a0e"); b.mat("claro", "#d8b070")
    b.mat("bico", "#f0c020"); b.mat("pe", "#f0c020"); b.mat("olho", "#141414")
    cab = (0.2, 0.22, 0.2)
    cc = ave(b, 0.6, 0.3, 0.36, 0.14, cab, (0.1, 0.07), (0.85, 0.36, 0.04), (0.24, 0.2), mat_asa="asa")
    b.caixa("cabeca", (0, cc[1], cc[2] + 0.02), (0.21, 0.2, 0.16), "claro")          # nuca dourada
    b.caixa("cabeca", (0, cc[1] - 0.17, cc[2] - 0.06), (0.05, 0.04, 0.05), "olho")   # ponta escura do bico
    olhos(b, cc, cab, 0.07, 0.18, 0.03)
    return b


def esp_harpia():
    b = Bicho("harpia", 0.035)
    b.mat("penas", "#5a6068", "penas", "#3a3e44"); b.mat("asa", "#3a3e46", "penas", "#20242a"); b.mat("barriga", "#ece8e0")
    b.mat("crista", "#3a3e44"); b.mat("bico", "#2a2a2e"); b.mat("pe", "#f0c030"); b.mat("olho", "#141414")
    cab = (0.26, 0.26, 0.26)
    cc = ave(b, 0.7, 0.38, 0.48, 0.18, cab, (0.1, 0.08), (1.1, 0.45, 0.05), (0.3, 0.26), mat_asa="asa")
    b.caixa("corpo", (0, -0.36, 0.42), (0.3, 0.03, 0.34), "barriga")                  # peito branco
    b.caixa("cabeca", (0, cc[1] - 0.06, cc[2] - 0.03), (0.22, 0.16, 0.16), "barriga")  # rosto claro
    for sx in (1, -1):                                                                 # crista dupla em leque
        b.caixa("cabeca", (sx * 0.07, cc[1] + 0.06, cc[2] + 0.19), (0.05, 0.06, 0.14), "crista")
        b.caixa("cabeca", (sx * 0.11, cc[1] + 0.1, cc[2] + 0.26), (0.05, 0.05, 0.1), "crista")
    b.caixa("corpo", (0, -0.36, 0.3), (0.34, 0.035, 0.05), "penas")                   # colar escuro
    olhos(b, cc, cab, 0.08, 0.15, 0.035)
    return b


def esp_papagaio():
    b = Bicho("papagaio", 0.0125)
    b.mat("penas", "#d82a22", "penas", "#b01c18"); b.mat("asa", "#2a58c8", "penas", "#1c3a90"); b.mat("amarelo", "#f0c830")
    b.mat("verde", "#3aa040"); b.mat("bico", "#e8e0d0"); b.mat("pe", "#5a5a5a"); b.mat("olho", "#141414")
    cab = (0.12, 0.12, 0.12)
    cc = ave(b, 0.2, 0.13, 0.2, 0.05, cab, (0.06, 0.06), (0.16, 0.12, 0.02), (0.22, 0.07), mat_asa="asa")
    for sx in (1, -1):                                                                 # faixas amarela e verde na asa
        x = sx * (0.065 + 0.08)
        b.caixa("asa_e" if sx > 0 else "asa_d", (x, -0.03, 0.185), (0.16, 0.04, 0.022), "amarelo")
        b.caixa("asa_e" if sx > 0 else "asa_d", (x, -0.0, 0.186), (0.16, 0.025, 0.022), "verde")
    b.caixa("cabeca", (0, cc[1] - 0.04, cc[2] + 0.0), (0.1, 0.03, 0.08), "bico")      # rosto claro
    olhos(b, cc, cab, 0.035, 0.15, 0.018)
    return b


def esp_pelicano():
    b = Bicho("pelicano", 0.03)
    b.mat("penas", "#f2f2ee", "penas", "#dcdcd6"); b.mat("asa", "#e8e8e2", "penas", "#2a2a2a"); b.mat("bico", "#f0c040")
    b.mat("bolsa", "#f0a030"); b.mat("pe", "#e8a030"); b.mat("olho", "#141414")
    cab = (0.16, 0.2, 0.18)
    cc = ave(b, 0.6, 0.34, 0.42, 0.2, cab, (0.42, 0.1), (0.8, 0.36, 0.04), (0.14, 0.2), mat_asa="asa", pescoco=0.3)
    b.caixa("cabeca", (0, cc[1] - 0.29, cc[2] - 0.12), (0.09, 0.34, 0.12), "bolsa")   # bolsa sob o bico
    olhos(b, cc, cab, 0.06, 0.2, 0.025)
    return b


ESPECIES = {
    "macaco": (esp_macaco, "bipede"), "macaco_alfa": (esp_macaco_alfa, "bipede"), "gorila_montanhas": (esp_gorila_montanhas, "quadrupede"),
    "raposa": (esp_raposa, "quadrupede"), "alce": (esp_alce, "quadrupede"), "bufalo": (esp_bufalo, "quadrupede"),
    "bisao": (esp_bisao, "quadrupede"), "lagarto": (esp_lagarto, "quadrupede"), "aguia": (esp_aguia, "ave"),
    "harpia": (esp_harpia, "ave"), "papagaio": (esp_papagaio, "ave"), "pelicano": (esp_pelicano, "ave"),
}

# o "bípede" vira clipes próprios: o gerador da Dawn chama os do quadrúpede para tipo desconhecido — troca-se por um instante
_clipes_quad = D.clipes_quadrupede


def _clipes(c, larg, pesado):
    nomes = {pb.name for pb in c.rig.pose.bones}
    if "braco_e" in nomes:
        clipes_bipede(c, larg)
    else:
        _clipes_quad(c, larg, pesado)


D.clipes_quadrupede = _clipes

if __name__ == "__main__":
    D.principal(ESPECIES, prefixo="fauna_", pesados=("gorila_montanhas", "alce", "bufalo", "bisao"))
