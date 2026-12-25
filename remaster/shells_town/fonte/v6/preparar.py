"""Folhas de 4 vistas -> peças rígidas (visual hull por peça) + textura por peça.
    ~/dev/ferramentas/hunyuan-forma/.venv/bin/python fonte/v3/preparar.py
Coordenadas de entrada: pixels das grades de leitura (2x a folha). Frente: (X/2, Y/2);
perfil esquerdo: (440+X/2, Y/2); costas: (970+X/2, Y/2). Saída: fonte/v6/<personagem>/. v6: peças em loft poligonal (anéis de 10/12 lados) no lugar do voxel."""
import json
from pathlib import Path
import numpy as np
import cv2
from scipy import ndimage

AQUI = Path(__file__).resolve().parent
ARTE = AQUI.parents[2] / 'imagens a contruir asset'
ESC, VOX = 3, 1.6                                   # ampliação da textura; lado do voxel em px da folha


def F(*p):                                          # polígono da vista frontal
    return np.array(p, float) / 2


def L(*p):                                          # polígono do perfil esquerdo
    return np.array(p, float) / 2 + (440, 0)


def espelho(p, c):
    q = np.array(p, float).copy()
    q[:, 0] = 2 * c - q[:, 0]
    return q


def caixa(x0, y0, x1, y1):
    return F((x0, y0), (x1, y0), (x1, y1), (x0, y1))


def caixaL(x0, y0, x1, y1):
    return L((x0, y0), (x1, y0), (x1, y1), (x0, y1))


# ---------------------------------------------------------------------------------- peças
# (nome, junta, frente, perfil, extras). 'lado': peça da direita da imagem, espelhada para a esquerda.
def pirata():
    cx = 200.5
    P = []

    def p(nome, junta, f, l, lado=False, **k):
        P.append(dict(nome=nome, junta=junta, f=f, l=l, **k))
        if lado:
            P[-1].update(nome=nome + '_d', junta=junta + '_d', espelha_tex=False)
            P.append(dict(nome=nome + '_e', junta=junta + '_e', f=espelho(f, cx), l=l, **k))

    p('cabeca', 'cabeca', F((306, 272), (494, 272), (500, 335), (532, 352), (500, 372), (528, 398), (478, 400), (462, 430), (425, 455), (378, 455), (338, 430), (322, 398), (272, 398), (298, 372), (268, 350), (302, 335)),
      L((56, 272), (250, 268), (300, 325), (312, 358), (285, 380), (302, 438), (250, 425), (215, 405), (150, 450), (66, 450), (56, 400)), p=2.3, erosao=1, orelhas=(47, 6), vies_frente=True,
      cobre_lado=[L((34, 316), (114, 316), (116, 392), (92, 402), (100, 444), (50, 444))],
      pele=(488, 197))
    p('nariz', 'cabeca', F((390, 345), (412, 345), (416, 394), (386, 394)), L((60, 340), (34, 388), (60, 394)), p=8, sem_contorno=True, erosao=1)
    p('pescoco', 'peito', F((356, 405), (444, 405), (452, 475), (348, 475)), L((100, 380), (236, 380), (252, 455), (112, 455)), p=2.2)
    p('chapeu', 'cabeca', F((186, 240), (262, 222), (300, 150), (338, 130), (376, 118), (386, 150), (424, 150), (430, 118), (462, 118), (522, 196), (612, 240), (610, 266), (568, 300), (500, 318), (470, 296), (330, 296), (300, 314), (230, 300), (192, 268)),
      L((24, 246), (30, 122), (60, 116), (96, 146), (126, 154), (252, 154), (345, 210), (346, 242), (322, 252), (316, 300), (250, 302), (60, 270), (28, 250)), p=2.4)
    p('penas', 'penas', F((125, 155), (188, 116), (262, 126), (236, 90), (272, 86), (308, 128), (300, 172), (268, 204), (228, 228), (200, 258), (210, 326), (170, 328), (168, 290), (196, 248), (142, 275), (130, 232), (182, 184), (125, 168)),
      L((170, 150), (196, 110), (254, 86), (262, 122), (300, 130), (338, 168), (292, 166), (302, 210), (264, 232), (180, 200)), p=8, recorta=True)
    p('tronco', 'peito', F((272, 418), (340, 408), (400, 428), (460, 408), (530, 420), (548, 468), (562, 505), (552, 620), (528, 700), (522, 762), (280, 762), (274, 700), (250, 620), (238, 505), (252, 468)),
      L((100, 432), (270, 440), (282, 500), (292, 575), (272, 690), (292, 762), (96, 762), (52, 720), (54, 600), (72, 520), (88, 470)), p=3.6,
      cobre_lado=[L((118, 478), (265, 478), (252, 700), (250, 780), (222, 862), (200, 945), (100, 945), (100, 860), (112, 760), (150, 690), (125, 560))])
    p('quadril', 'quadril', F((284, 755), (516, 755), (532, 850), (520, 915), (400, 935), (280, 915), (268, 850)),
      L((78, 755), (288, 755), (300, 915), (84, 915)), p=3.0,
      cobre=[F((230, 740), (300, 740), (285, 860), (250, 980), (230, 980)), F((500, 740), (570, 740), (570, 980), (550, 980), (515, 860))])
    p('coxa', 'coxa', F((402, 872), (522, 872), (550, 990), (558, 1045), (448, 1045), (428, 990), (402, 940)),
      L((100, 872), (262, 872), (255, 1040), (118, 1040)), lado=True, p=2.6)
    p('canela', 'canela', F((426, 1010), (556, 1010), (562, 1150), (548, 1230), (460, 1230), (446, 1150)),
      L((116, 1010), (252, 1010), (248, 1225), (122, 1225)), lado=True, p=2.6)
    p('bota', 'pe', F((436, 1152), (578, 1150), (576, 1220), (540, 1232), (544, 1298), (594, 1350), (596, 1396), (470, 1398), (466, 1300), (444, 1222)),
      L((113, 1172), (256, 1170), (256, 1226), (234, 1236), (232, 1298), (244, 1318), (244, 1396), (36, 1396), (34, 1350), (122, 1318), (136, 1298), (136, 1232), (114, 1224)), lado=True, p=3.2)
    p('braco', 'braco', F((534, 488), (616, 486), (642, 540), (664, 660), (574, 678), (560, 600), (544, 540)),
      L((128, 480), (258, 480), (250, 600), (238, 700), (150, 700), (138, 600)), lado=True, p=2.6)
    p('antebraco', 'antebraco', F((574, 655), (664, 648), (688, 750), (704, 790), (602, 800), (596, 752)),
      L((146, 670), (240, 670), (240, 790), (124, 790)), lado=True, p=2.6)
    p('punho', 'antebraco', F((586, 766), (696, 744), (716, 770), (732, 832), (622, 868), (600, 830)),
      L((122, 766), (230, 744), (252, 800), (226, 862), (108, 838)), lado=True, p=3.5)
    p('mao', 'mao', F((622, 858), (712, 848), (716, 882), (734, 908), (694, 946), (652, 932), (626, 884)),
      L((124, 840), (216, 842), (194, 948), (110, 942), (98, 898)), lado=True, p=3.0)
    p('dragona', 'peito', F((504, 452), (592, 468), (642, 484), (656, 560), (560, 552), (548, 510), (504, 500)),
      L((122, 474), (246, 470), (272, 552), (232, 566), (122, 552)), lado=True, p=4)
    return dict(pecas=P, cx=cx, cL=525.0, cR=821.5, cB=1144.0, chao=698.0, nome='pirata')


def abas(P, cx):
    """Abas do casaco: cascas em quatro gomos (frente/trás x lados), cada um em dois segmentos."""
    frente = F((500, 740), (556, 722), (576, 780), (602, 900), (650, 1040), (692, 1146), (604, 1199), (600, 1100), (584, 1000), (558, 900), (512, 800))
    lado = L((52, 725), (268, 722), (300, 860), (340, 1000), (382, 1155), (270, 1160), (54, 1198))
    tras = np.array([(230, 770), (349, 778), (349, 965), (330, 1010), (322, 1150), (66, 1170), (100, 1020), (168, 800)], float) / 2 + (970, 0)
    bracos = [L((118, 478), (265, 478), (250, 750), (230, 850), (200, 945), (100, 945), (105, 850), (125, 760), (150, 690), (135, 560))]
    V0 = 368.0
    xo = lambda v: np.interp(v, [368, 390, 450, 500, 520, 575, 600], [76, 86, 100, 116, 123, 145, 148])
    xi = lambda v: np.interp(v, [368, 400, 450, 500, 550, 600], [48, 56, 78, 92, 100, 102])
    yf = lambda v: -54.0
    yb = lambda v: np.interp(v, [368, 430, 500, 580], [52, 64, 82, 108])
    fenda = lambda v: np.interp(v, [368, 482, 500, 600], [.5, .5, 4, 15])
    e = 3.2
    N, M = 34, 16
    for parte, sinal in (('d', 1), ('e', -1)):
        for onde in ('f', 't'):
            grade = np.zeros((N + 1, M + 1, 3))
            for j in range(M + 1):
                t = j / M
                barra = np.interp(t, [0, 1], [599, 580]) if onde == 'f' else np.interp(t, [0, 1], [576, 580])
                for i in range(N + 1):
                    v = V0 + (barra - V0) * i / N
                    X = xo(v)
                    dentro = xi(v) if onde == 'f' else fenda(v)
                    a0 = np.arcsin(min(1, dentro / X) ** (e / 2))
                    a = a0 + (np.pi / 2 - a0) * t
                    prega = 1 + .035 * np.sin(a * 11) * (i / N)
                    x = X * np.sin(a) ** (2 / e) * prega
                    y = (yf(v) if onde == 'f' else yb(v)) * np.cos(a) ** (2 / e) * prega
                    grade[i, j] = (sinal * x, y, v)
            for seg, (i0, i1) in enumerate(((0, 18), (18, N))):
                V = grade[i0:i1 + 1].reshape(-1, 3)
                idx = np.arange(len(V)).reshape(i1 - i0 + 1, M + 1)
                Fq = np.stack([idx[:-1, :-1], idx[1:, :-1], idx[1:, 1:], idx[:-1, 1:]], -1).reshape(-1, 4)
                # normal para fora do corpo
                W_ = V * (1, 1, -1)                         # mundo: v cresce para baixo
                n = np.cross(W_[Fq[:, 1]] - W_[Fq[:, 0]], W_[Fq[:, 2]] - W_[Fq[:, 0]])
                cent = V[Fq].mean(1)
                if (n[:, :2] * cent[:, :2]).sum() < 0:
                    Fq = Fq[:, ::-1]
                f = frente if sinal > 0 else espelho(frente, cx)
                tr = tras if sinal > 0 else espelho(tras, 1144.0)
                P.append(dict(nome='aba_%s%s%d' % (onde, parte, seg + 1), junta='aba%d_%s%s' % (seg + 1, onde, parte), f=f, l=lado, tras=tr,
                              malha=(V, Fq), cobre_lado=bracos, meio_d=0.0, vista=0 if onde == 'f' else 1))


def stand():
    cx = 201.0
    P = []

    def p(nome, junta, f, l, lado=False, **k):
        P.append(dict(nome=nome, junta=junta, f=f, l=l, **k))
        if lado:
            P[-1].update(nome=nome + '_d', junta=junta + '_d')
            P.append(dict(nome=nome + '_e', junta=junta + '_e', f=espelho(f, cx), l=l, **k))

    p('cabeca', 'cabeca', F((340, 225), (466, 225), (478, 250), (476, 310), (455, 348), (420, 380), (386, 380), (350, 348), (328, 310), (328, 250)),
      L((84, 260), (118, 196), (150, 178), (232, 178), (266, 212), (266, 286), (232, 292), (200, 322), (150, 352), (120, 382), (94, 360), (84, 300)), p=2.6)
    p('orelha', 'cabeca', F((470, 252), (496, 254), (502, 282), (538, 283), (538, 298), (498, 300), (488, 318), (470, 312)),
      L((168, 252), (216, 252), (216, 300), (168, 300)), lado=True, p=2.2)
    p('pescoco', 'peito', F((350, 345), (452, 345), (482, 402), (322, 402)), L((138, 310), (232, 310), (246, 402), (130, 402)), p=2.4)
    p('peito', 'peito', F((250, 380), (318, 368), (400, 398), (484, 368), (552, 380), (562, 480), (546, 540), (500, 592), (302, 592), (256, 540), (240, 480)),
      L((90, 398), (130, 378), (282, 378), (322, 420), (322, 560), (290, 602), (90, 592), (50, 520), (60, 448)), p=3.2,
      cobre_lado=[L((132, 350), (312, 350), (312, 520), (252, 520), (260, 700), (232, 830), (200, 900), (118, 890), (146, 780), (168, 640), (168, 520), (132, 520))])
    p('abdomen', 'quadril', F((300, 578), (502, 578), (500, 650), (522, 722), (284, 722), (302, 650)), L((76, 578), (282, 578), (276, 722), (80, 722)), p=3.0,
      cobre_lado=[L((145, 520), (260, 520), (260, 700), (232, 830), (200, 900), (118, 890), (146, 780))])
    p('pelve', 'quadril', F((284, 708), (520, 708), (532, 772), (470, 802), (440, 872), (366, 872), (336, 802), (274, 772)),
      L((72, 708), (276, 708), (270, 872), (100, 872)), p=3.0,
      cobre_lado=[L((145, 640), (260, 640), (232, 830), (200, 900), (118, 890), (146, 780))])
    p('coxa', 'coxa', F((428, 765), (540, 750), (578, 900), (582, 985), (548, 1042), (478, 1042), (455, 960), (428, 862)),
      L((94, 770), (270, 760), (252, 1022), (128, 1032)), lado=True, p=3.2)
    p('joelho', 'canela', F((464, 1008), (562, 1004), (592, 1090), (576, 1132), (490, 1138), (460, 1080)),
      L((100, 1012), (232, 1008), (232, 1082), (172, 1166), (128, 1140)), lado=True, p=3.0)
    p('canela', 'canela', F((464, 1100), (582, 1098), (602, 1150), (580, 1240), (568, 1290), (500, 1292), (470, 1180)),
      L((164, 1074), (286, 1090), (270, 1182), (240, 1296), (170, 1282)), lado=True, p=3.4)
    p('bota', 'pe', F((488, 1266), (590, 1262), (602, 1300), (642, 1350), (648, 1398), (498, 1400), (494, 1340)),
      L((140, 1264), (262, 1280), (286, 1340), (286, 1396), (54, 1396), (50, 1350), (110, 1328)), lado=True, p=3.6)
    p('braco', 'braco', F((560, 495), (640, 495), (668, 600), (676, 662), (610, 668), (574, 580), (556, 540)),
      L((164, 495), (262, 495), (250, 664), (180, 664)), lado=True, p=2.6)
    p('antebraco', 'antebraco', F((594, 650), (692, 632), (716, 700), (722, 778), (702, 802), (640, 804), (620, 720)),
      L((164, 640), (252, 640), (232, 792), (144, 792)), lado=True, p=3.0)
    p('mao', 'mao', F((622, 798), (712, 792), (718, 882), (692, 912), (634, 892), (612, 850)),
      L((124, 790), (218, 800), (196, 902), (120, 880)), lado=True, p=3.4)
    p('ombreira', 'ombreira', F((538, 355), (574, 360), (604, 380), (652, 420), (692, 480), (692, 502), (620, 516), (588, 506), (552, 470), (536, 410)),
      L((134, 420), (160, 368), (200, 348), (262, 358), (302, 400), (312, 516), (138, 522)), lado=True, p=3.0)
    p('ancora', 'ombreira', F((608, 352), (632, 348), (648, 368), (668, 388), (682, 362), (672, 350), (690, 342), (708, 352), (706, 372), (690, 384), (708, 418), (710, 438), (696, 442), (688, 420), (670, 432), (652, 436), (652, 422), (672, 414), (660, 402), (640, 420), (628, 410), (646, 392), (628, 374), (610, 372)),
      L((196, 340), (240, 340), (240, 445), (196, 445)), lado=True, p=9, so_frente=True, recorta=True, cor_lado='c9a050')
    ang = np.linspace(0, 2 * np.pi, 40)
    disco = lambda x, y, r: F(*[(x + r * np.cos(a), y + r * np.sin(a)) for a in ang])
    p('timao', 'cabeca', disco(402, 192, 120), L((76, 70), (108, 70), (108, 320), (76, 320)), p=20, recorta=True)
    p('timao_cinto', 'quadril', disco(401, 753, 47), L((52, 700), (80, 700), (80, 805), (52, 805)), p=20, so_frente=True, recorta=True)
    p('chama', 'canela', F((590, 1170), (660, 1170), (660, 1315), (598, 1315), (600, 1250)), L((214, 1180), (232, 1180), (232, 1330), (214, 1330)), lado=True, p=20, so_frente=True, recorta=True, sem_contorno=True, cor_lado='8fe8dc')
    p('chama_lado', 'canela', F((566, 1188), (580, 1188), (580, 1315), (566, 1315)), L((183, 1185), (352, 1185), (352, 1322), (183, 1322)), lado=True, p=20, recorta_lado=True, sem_contorno=True)
    return dict(pecas=P, cx=cx, cL=533.0, cR=814.0, cB=1143.0, chao=698.0, nome='stand')


# ---------------------------------------------------------------------------------- malha
def raster(pol, w, h, esc):
    m = np.zeros((h, w), np.uint8)
    cv2.fillPoly(m, [np.round(pol * esc).astype(np.int32)], 1)
    return m > 0


def fundo_branco(img):
    branco = (img.min(2) > 232).astype(np.uint8)
    lab, _ = ndimage.label(branco)
    borda = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    ext = np.isin(lab, borda[borda > 0])
    grandes = np.bincount(lab.ravel()) > 250            # vãos fechados (entre braço e corpo)
    grandes[0] = False
    return ext | grandes[lab]


def voxels(pc, c):
    f, l = pc['f'], pc['l'].copy()
    l = l - (c['cL'], 0)                              # profundidade d (+ = para trás)
    x0, x1 = f[:, 0].min() - c['cx'], f[:, 0].max() - c['cx']
    d0, d1 = l[:, 0].min(), l[:, 0].max()
    z0 = max(f[:, 1].min(), l[:, 1].min()) if not pc.get('so_frente') else f[:, 1].min()
    z1 = min(f[:, 1].max(), l[:, 1].max()) if not pc.get('so_frente') else f[:, 1].max()
    xs = np.arange(x0 + VOX / 2, x1, VOX)
    ds = np.arange(d0 + VOX / 2, d1, VOX)
    vs = np.arange(z0 + VOX / 2, z1, VOX)
    k = 4
    W, H = 1344, 756
    mf = raster(f, W * k, H * k, k)
    ml = raster(l - (d0 - 2, 0), W * k, H * k, k)
    if pc.get('recorta'):
        solido = cv2.resize((~c['sem_fundo']).astype(np.uint8), (W * k, H * k), interpolation=cv2.INTER_NEAREST) > 0
        mf &= solido
    if pc.get('recorta_lado'):                        # cartão de perfil: cor turquesa da própria folha
        fo = c['folha'].astype(int)
        turq = ((fo[..., 1] - fo[..., 2]) > 35) & ~c['sem_fundo']
        turq = cv2.resize(turq.astype(np.uint8), (W * k, H * k), interpolation=cv2.INTER_NEAREST) > 0
        desloc = int(round((c['cL'] - d0 + 2) * k))
        m2 = np.zeros_like(turq)
        m2[:, :W * k - desloc] = turq[:, desloc:]
        ml &= m2
    iv = np.clip((vs * k).astype(int), 0, H * k - 1)
    Fm = mf[np.ix_(iv, np.clip(((xs + c['cx']) * k).astype(int), 0, W * k - 1))]          # v, x
    Lm = ml[np.ix_(iv, np.clip(((ds - d0 + 2) * k).astype(int), 0, W * k - 1))]           # v, d
    occ = Fm[:, :, None] & Lm[:, None, :]                                                  # v, x, d
    e = pc.get('p', 3.0)
    for i in range(len(vs)):
        a, b = np.nonzero(Fm[i])[0], np.nonzero(Lm[i])[0]
        if len(a) == 0 or len(b) == 0:
            continue
        # intervalo de x por trecho contínuo, para peças com buracos/pontas
        lab, n = ndimage.label(Fm[i])
        X = np.full(len(xs), 9.0)
        for t in range(1, n + 1):
            idx = np.nonzero(lab == t)[0]
            cxx, ax = (xs[idx[0]] + xs[idx[-1]]) / 2, (xs[idx[-1]] - xs[idx[0]] + VOX) / 2
            X[idx] = np.abs((xs[idx] - cxx) / ax)
        cd, ad = (ds[b[0]] + ds[b[-1]]) / 2, (ds[b[-1]] - ds[b[0]] + VOX) / 2
        D = np.abs((ds - cd) / ad)
        occ[i] &= (X[:, None] ** e + D[None, :] ** e) <= 1.08
    if 'orelhas' in pc:                               # mechas laterais ficam atrás do rosto, não na frente dele
        meia, fundo = pc['orelhas']
        occ &= ~((np.abs(xs)[None, :, None] > meia) & (ds[None, None, :] < fundo))
    lab, n = ndimage.label(occ)
    if n > 1:                                          # tira migalhas
        tam = np.bincount(lab.ravel())
        tam[0] = 0
        occ = (tam > max(25, tam.max() * .02))[lab]
    return occ, xs, ds, vs


QUADS = {  # direção (dv, dx, dd) -> 4 cantos (v, x, d) em ordem anti-horária vista de fora, no mundo x, y=d, z=-v
    (0, 1, 0): [(0, 1, 0), (1, 1, 0), (1, 1, 1), (0, 1, 1)],
    (0, -1, 0): [(0, 0, 0), (0, 0, 1), (1, 0, 1), (1, 0, 0)],
    (0, 0, 1): [(0, 0, 1), (0, 1, 1), (1, 1, 1), (1, 0, 1)],
    (0, 0, -1): [(0, 0, 0), (1, 0, 0), (1, 1, 0), (0, 1, 0)],
    (-1, 0, 0): [(0, 0, 0), (0, 1, 0), (0, 1, 1), (0, 0, 1)],
    (1, 0, 0): [(1, 0, 0), (1, 0, 1), (1, 1, 1), (1, 1, 0)],
}


def malha(occ, xs, ds, vs):
    pad = np.pad(occ, 1)
    idx, faces, verts = {}, [], []
    for (dv, dx, dd), cantos in QUADS.items():
        viz = np.roll(pad, (-dv, -dx, -dd), (0, 1, 2))
        for v, x, d in np.argwhere(pad & ~viz) - 1:
            q = []
            for a, b, c in cantos:
                k = (v + a, x + b, d + c)
                if k not in idx:
                    idx[k] = len(verts)
                    verts.append((xs[0] + (k[1] - .5) * VOX, ds[0] + (k[2] - .5) * VOX, vs[0] + (k[0] - .5) * VOX))
                q.append(idx[k])
            faces.append(q)
    V, Fq = np.array(verts, float), np.array(faces, int)
    # suaviza os degraus do voxel sem encolher (Taubin)
    ar = np.concatenate([Fq[:, [i, (i + 1) % 4]] for i in range(4)])
    viz = [ar[:, 0], ar[:, 1]]
    grau = np.bincount(viz[0], minlength=len(V))[:, None] + 1e-9
    for _ in range(16):
        for lam in (.55, -.57):
            m = np.zeros_like(V)
            np.add.at(m, viz[0], V[viz[1]])
            V = V + lam * (m / grau - V)
    return V, Fq                                       # V = (x, d, v) em px


def corte(pol, v):
    xs = []
    for (x0, y0), (x1, y1) in zip(pol, np.roll(pol, -1, 0)):
        if (y0 - v) * (y1 - v) < 0 or y0 == v:
            xs.append(x0 if y1 == y0 else x0 + (x1 - x0) * (v - y0) / (y1 - y0))
    return (min(xs), max(xs)) if xs else None


def loft(pc, c):
    """Volume poligonal: anéis em superelipse, largura lida da frente e profundidade do perfil em cada altura."""
    f, l = pc['f'], pc['l'] - (c['cL'], 0)
    z0, z1 = max(f[:, 1].min(), l[:, 1].min()), min(f[:, 1].max(), l[:, 1].max())
    quinas = [v for v in np.concatenate([f[:, 1], l[:, 1]]) if z0 + 5 < v < z1 - 5]
    vs = [z0 + 1.2] + sorted(quinas + list(np.linspace(z0, z1, pc.get('aneis', 6))[1:-1])) + [z1 - 1.2]
    limpo = [vs[0]]
    for v in vs[1:-1]:
        if v - limpo[-1] > 6.5 and vs[-1] - v > 4:
            limpo.append(v)
    vs = limpo + [vs[-1]]
    n, e = pc.get('lados_n', 12), pc.get('e', 2.5)
    ang = np.linspace(0, 2 * np.pi, n, endpoint=False) - np.pi / 2
    cs, sn = np.cos(ang), np.sin(ang)
    V = []
    for v in vs:
        a, b = corte(f, v), corte(l + 0.0, v)
        cx_, ax = (a[0] + a[1]) / 2 - c['cx'], max(1.5, (a[1] - a[0]) / 2)
        cd, ad = (b[0] + b[1]) / 2, max(1.5, (b[1] - b[0]) / 2)
        for k in range(n):
            V.append((cx_ + ax * np.sign(cs[k]) * abs(cs[k]) ** (2 / e), cd + ad * np.sign(sn[k]) * abs(sn[k]) ** (2 / e), v))
    R = len(vs)
    Fq = []
    for i in range(R - 1):
        for j in range(n):
            Fq.append((i * n + j, (i + 1) * n + j, (i + 1) * n + (j + 1) % n, i * n + (j + 1) % n))
    for anel, topo in ((0, True), (R - 1, False)):
        centro = len(V)
        V.append(tuple(np.mean(V[anel * n:anel * n + n], 0)))
        for j in range(0, n, 2):
            q = (centro, anel * n + j, anel * n + j + 1, anel * n + (j + 2) % n)
            Fq.append(q if topo else q[::-1])
    return np.array(V, float), np.array(Fq, int)


# ---------------------------------------------------------------------------------- textura
def preenche(img, val):
    if not val.any():
        return img
    _, (iy, ix) = ndimage.distance_transform_edt(~val, return_indices=True)
    return img[iy, ix]


def prepara(c, folha, sem_fundo):
    saida = AQUI / c['nome']
    saida.mkdir(exist_ok=True)
    grande = cv2.resize(folha, None, fx=ESC, fy=ESC, interpolation=cv2.INTER_LANCZOS4)
    borr = cv2.GaussianBlur(grande, (0, 0), 2)
    grande = cv2.addWeighted(grande, 1.45, borr, -.45, 0)
    H, W = folha.shape[:2]
    Wg, Hg = W * ESC, H * ESC
    solido = cv2.resize((~sem_fundo).astype(np.uint8), (Wg, Hg), interpolation=cv2.INTER_NEAREST) > 0
    info = []
    c['sem_fundo'], c['folha'] = sem_fundo, folha
    for pc in c['pecas']:
        if 'malha' in pc:
            V, Fq = pc['malha']
            ds = np.array([V[:, 1].min(), V[:, 1].max()])
        elif pc.get('recorta'):
            occ, xs, ds, vs = voxels(pc, c)
            V, Fq = malha(occ, xs, ds, vs)
        else:
            V, Fq = loft(pc, c)
            ds = np.array([V[:, 1].min(), V[:, 1].max()])
        fr = pc['f']
        vistas = {'frente': fr, 'costas': pc.get('tras', espelho(fr - (c['cx'], 0), 0) + (c['cB'], 0)),
                  'esq': pc['l'], 'dir': espelho(pc['l'] - (c['cL'], 0), 0) + (c['cR'], 0)}
        crops, caixas, val_q = {}, {}, {}
        for nome, pol in vistas.items():
            lo = np.floor(pol.min(0) - 6).astype(int).clip(0)
            hi = np.ceil(pol.max(0) + 6).astype(int).clip(0, (W, H))
            caixas[nome] = (lo[0], lo[1], hi[0], hi[1])
            m = raster(pol, Wg, Hg, ESC) & solido
            total = m.sum()
            cobre = []
            if nome == 'frente':
                cobre = pc.get('cobre', [])
            elif nome == 'esq':
                cobre = pc.get('cobre_lado', [])
            elif nome == 'dir':
                cobre = [espelho(q - (c['cL'], 0), 0) + (c['cR'], 0) for q in pc.get('cobre_lado', [])]
            tapado = np.zeros_like(m)
            for q in cobre:
                t_ = raster(q, Wg, Hg, ESC) & m
                m &= ~t_
                tapado |= t_
            m = cv2.erode(m.astype(np.uint8), np.ones((3, 3), np.uint8), iterations=pc.get('erosao', 2)) > 0
            s = np.s_[lo[1] * ESC:hi[1] * ESC, lo[0] * ESC:hi[0] * ESC]
            val_q[nome] = m.sum() / max(total, 1)
            crops[nome] = preenche(grande[s], m[s])
            if 'pele' in pc and nome != 'frente':          # rosto tapado: cor lisa de pele, sem riscos
                u_, v_ = pc['pele']
                crops[nome][tapado[s]] = np.median(folha[v_ - 2:v_ + 3, u_ - 2:u_ + 3].reshape(-1, 3), 0)
        altura = max(x.shape[0] for x in crops.values())
        atlas = np.zeros((altura, sum(x.shape[1] + 4 for x in crops.values()), 3), np.uint8)
        off, pos = 0, {}
        for nome, im in crops.items():
            atlas[:im.shape[0], off:off + im.shape[1]] = im
            atlas[im.shape[0]:, off:off + im.shape[1]] = im[-1:]
            pos[nome] = off
            off += im.shape[1] + 4
        if False:
            med = np.median(atlas[atlas.sum(2) > 0].reshape(-1, 3), 0)
            atlas = (atlas * .35 + med * .65).astype(np.uint8)
        cv2.imwrite(str(saida / (pc['nome'] + '.png')), atlas)
        # vista de cada face pela normal da malha (x, d, v)
        if pc['nome'].startswith('chama'):              # só as duas faces do cartão, sem paredes
            w_ = V[Fq]
            nn = np.cross(w_[:, 2] - w_[:, 0], w_[:, 3] - w_[:, 1])
            nn /= np.linalg.norm(nn, axis=1)[:, None] + 1e-9
            Fq = Fq[np.abs(nn[:, 0 if pc.get('recorta_lado') else 1]) > .7]
        a, b, cc = V[Fq[:, 0]], V[Fq[:, 1]], V[Fq[:, 2]]
        n = np.cross(cc - a, V[Fq[:, 3]] - b)
        n /= np.linalg.norm(n, axis=1)[:, None] + 1e-9
        n *= (-1, -1, 1)                               # (x, d, v) é espelhado em relação ao mundo (v desce)
        if pc.get('recorta'):                          # normal média da vizinhança: a vista não alterna a cada degrau
            for _ in range(7):
                nv = np.zeros_like(V)
                for q in range(4):
                    np.add.at(nv, Fq[:, q], n)
                n = nv[Fq].sum(1)
                n /= np.linalg.norm(n, axis=1)[:, None] + 1e-9
        cent = V[Fq].mean(1)
        meio_d = pc.get('meio_d', (ds[0] + ds[-1]) / 2)
        nx, nd = n[:, 0], n[:, 1]
        vista = np.where(np.abs(nd) >= np.abs(nx) * .9, np.where(cent[:, 1] < meio_d, 0, 1), np.where(nx > 0, 2, 3))
        vista = np.where((np.abs(nd) >= np.abs(nx) * .9) & (np.abs(nd) > .5), np.where(nd < 0, 0, 1), vista)
        if pc.get('vies_frente'):                      # rosto: a foto de frente vale até quase o perfil
            vista = np.where((nd < -.4) & (cent[:, 1] < meio_d + 6), 0, vista)
        if pc.get('so_frente'):
            vista[:] = 0
        if 'vista' in pc:                              # abas: a frente nunca usa a foto de costas e vice-versa
            vista = np.where(vista == (1 if pc['vista'] == 0 else 0), pc['vista'], vista)
        if pc.get('recorta_lado'):
            vista = np.where(vista < 2, 2, vista)
        if pc.get('tudo_frente'):
            vista[:] = 0
        uv = np.zeros((len(Fq), 4, 2))
        for i, nome in enumerate(('frente', 'costas', 'esq', 'dir')):
            s = vista == i
            x, d, v = V[Fq[s]][..., 0], V[Fq[s]][..., 1], V[Fq[s]][..., 2]
            u = {0: x + c['cx'], 1: c['cB'] - x, 2: c['cL'] + d, 3: c['cR'] - d}[i]
            if pc.get('tudo_frente') and i == 0:
                ex = (V[..., 0].max() + V[..., 0].min()) / 2
                lateral = np.abs(x - ex) < 0 if False else None
                nl = np.abs(n[s, 0]) > np.abs(n[s, 1])
                u = np.where(nl[:, None], ex + c['cx'] + (d - d.mean()) * .6, u)
            x0, y0, x1, y1 = caixas[nome]
            u = np.clip(u, x0 + 1, x1 - 1)
            vv = np.clip(v, y0 + 1, y1 - 1)
            uv[s, :, 0] = (pos[nome] + (u - x0) * ESC) / atlas.shape[1]
            uv[s, :, 1] = 1 - ((vv - y0) * ESC) / atlas.shape[0]
        px = folha_ = c['folha'][raster(fr, W, H, 1) & ~c['sem_fundo']]
        px = px[px.sum(1) > 90]
        media = np.median(px, 0).astype(int) if len(px) else np.array((60, 40, 30))
        lisas = np.nonzero(np.abs(n[:, 2]) > .8)[0]
        if pc.get('pele_fora'):                        # cabeça: só a frente tem foto; o resto é pele sob cabelo e orelhas
            lisas = np.nonzero((n[:, 1] > -.3) | (np.abs(n[:, 2]) > .85))[0]
            u_, v_ = pc['pele']
            media = np.median(c['folha'][v_ - 2:v_ + 3, u_ - 2:u_ + 3].reshape(-1, 3), 0).astype(int)
        np.savez_compressed(saida / (pc['nome'] + '.npz'), V=V.astype(np.float32), F=Fq.astype(np.int32), uv=uv.astype(np.float32))
        info.append(dict(nome=pc['nome'], junta=pc['junta'], casca=False, recorte=bool(pc.get('recorta')),
                         contorno=not pc.get('sem_contorno'), cor_lisa='%02x%02x%02x' % tuple(media[::-1]),
                         lisas=lisas.tolist() if not pc.get('recorta') else [], cor_lado=pc.get('cor_lado'),
                         lados=(np.nonzero(np.abs(n[:, 1]) < .6)[0].tolist() if pc.get('cor_lado') else [])))
        print(c['nome'], pc['nome'], len(Fq), {k: round(float(v), 2) for k, v in val_q.items()})
    (saida / 'info.json').write_text(json.dumps(dict(pecas=info, chao=c['chao'], cx=c['cx'], cL=c['cL'], cB=c['cB'], cR=c['cR'])))


def casaco_malha(P, cx):
    frente = F((500, 740), (556, 722), (576, 780), (602, 900), (650, 1040), (692, 1146), (604, 1199), (600, 1100), (584, 1000), (558, 900), (512, 800))
    lado = L((52, 725), (268, 722), (300, 860), (340, 1000), (382, 1155), (270, 1160), (54, 1198))
    tras = np.array([(230, 770), (349, 778), (349, 965), (330, 1010), (322, 1150), (66, 1170), (100, 1020), (168, 800)], float) / 2 + (970, 0)
    bracos = [L((118, 478), (265, 478), (250, 750), (230, 850), (200, 945), (100, 945), (105, 850), (125, 760), (150, 690), (135, 560))]
    xo = lambda v: np.interp(v, [368, 390, 450, 500, 520, 575, 600], [76, 86, 100, 116, 123, 145, 148])
    xi = lambda v: np.interp(v, [368, 400, 450, 500, 550, 600], [48, 56, 78, 92, 100, 102])
    yf = -54.0
    yb = lambda v: np.interp(v, [368, 430, 500, 580], [52, 64, 82, 108])
    fenda = lambda v: np.interp(v, [368, 482, 500, 600], [0, 0, 4, 15])
    e, N, M = 3.0, 30, 24
    for lado_, sinal in (('d', 1), ('e', -1)):
        G = np.zeros((N + 1, M + 1, 3))
        for j in range(M + 1):
            t = j / M
            barra = np.interp(t, [0, .5, 1], [599, 579, 577])
            for i in range(N + 1):
                v = 368 + (barra - 368) * i / N
                X = xo(v)
                a0 = np.arcsin(min(1, xi(v) / X) ** (e / 2))
                a = a0 + (np.pi - a0) * t                       # 0 = frente, pi = meio das costas
                prega = 1 + .05 * np.sin(a * 10) * (i / N)
                x = X * abs(np.sin(a)) ** (2 / e) * prega
                y = (yf if np.cos(a) > 0 else yb(v)) * abs(np.cos(a)) ** (2 / e) * prega * np.sign(np.cos(a))
                if np.cos(a) <= 0:
                    y = abs(y)
                    x = max(x, fenda(v))
                else:
                    y = -abs(y)
                G[i, j] = (sinal * x, y, v)
        V = G.reshape(-1, 3)
        idx = np.arange(len(V)).reshape(N + 1, M + 1)
        Fq = np.stack([idx[:-1, :-1], idx[1:, :-1], idx[1:, 1:], idx[:-1, 1:]], -1).reshape(-1, 4)
        W_ = V * (1, 1, -1)
        n = np.cross(W_[Fq[:, 1]] - W_[Fq[:, 0]], W_[Fq[:, 2]] - W_[Fq[:, 0]])
        if (n[:, :2] * V[Fq].mean(1)[:, :2]).sum() < 0:
            Fq = Fq[:, ::-1]
        f = frente if sinal > 0 else espelho(frente, cx)
        tr = tras if sinal > 0 else espelho(tras, 1144.0)
        P.append(dict(nome='casaco_' + lado_, junta='quadril', f=f, l=lado, tras=tr, malha=(V, Fq), cobre_lado=bracos, meio_d=0.0))


def extras():
    """Onomatopeias (recorte limpo da arte de pose), ondas e linhas de velocidade."""
    from PIL import Image, ImageDraw, ImageFont, ImageFilter
    fonte = '/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc'

    def glifo(ch, alt, giro):
        f = ImageFont.truetype(fonte, alt)
        x0, y0, x1, y1 = f.getbbox(ch)
        m = Image.new('L', (x1 - x0 + 120, y1 - y0 + 120), 0)
        d = ImageDraw.Draw(m)
        d.text((60 - x0, 60 - y0), ch, font=f, fill=255, stroke_width=alt // 34, stroke_fill=255)
        preto = m.filter(ImageFilter.MaxFilter(2 * (alt // 17) + 1))
        branco = preto.filter(ImageFilter.MaxFilter(2 * (alt // 18) + 1))
        grad = np.linspace(105, 225, m.height).astype(np.uint8)[:, None].repeat(m.width, 1)
        grad[(np.arange(m.height)[:, None] // 4 + np.arange(m.width)[None, :] // 4) % 2 == 0] = (grad[(np.arange(m.height)[:, None] // 4 + np.arange(m.width)[None, :] // 4) % 2 == 0] * .78).astype(np.uint8)
        img = Image.new('RGBA', m.size, (0, 0, 0, 0))
        img.paste((255, 255, 255, 255), mask=branco)
        img.paste((18, 16, 20, 255), mask=preto)
        img.paste(Image.fromarray(np.dstack([grad, grad, np.clip(grad.astype(int) + 18, 0, 255).astype(np.uint8)])), mask=m)
        inc = img.transform(img.size, Image.AFFINE, (1, .34, -.17 * img.height, 0, 1, 0), Image.BICUBIC)
        return inc.rotate(giro, Image.BICUBIC, expand=True)

    # (texto, centro x, centro y, altura na arte, giro): posições lidas da arte de pose
    pos = [('ゴ', 92, 170, 150, 24), ('ゴ', 182, 128, 112, 16), ('ゴ', 258, 98, 76, 8), ('ゴ', 66, 326, 68, 28),
           ('ゴ', 668, 118, 66, -8), ('ゴ', 730, 130, 82, -12), ('ゴ', 794, 215, 52, -16),
           ('ド', 752, 885, 112, 14), ('ゴン!!', 716, 1078, 92, 16)]
    ordem = []
    for n, (ch, cx, cy, alt, giro) in enumerate(pos):
        im = glifo(ch, alt * 4, giro)
        im = im.crop(im.getbbox())
        w, h = im.width / 4, im.height / 4
        im.save(AQUI / ('letra%d.png' % n))
        ordem.append((cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2))
    (AQUI / 'letras.json').write_text(json.dumps(ordem))
    rng = np.random.default_rng(7)
    # linhas de velocidade radiais
    W, H = 1920, 1080
    lin = np.zeros((H, W), np.uint8)
    c = np.array((W / 2, H / 2))
    for _ in range(520):
        a, r0 = rng.uniform(0, 2 * np.pi), rng.uniform(.8, 1.15)
        dr = np.array((np.cos(a) * W / 2, np.sin(a) * H / 2))
        nrm = np.array((-dr[1], dr[0])) / np.linalg.norm(dr)
        larg = rng.uniform(1.0, 4.5)
        tri = np.array([c + dr * r0, c + dr * 1.6 + nrm * larg * 2, c + dr * 1.6 - nrm * larg * 2])
        cv2.fillPoly(lin, [tri.astype(np.int32)], 255, cv2.LINE_AA)
    cv2.imwrite(str(AQUI / 'linhas.png'), np.dstack([np.full((H, W, 3), 40, np.uint8), (lin * .5).astype(np.uint8)]))
    # ondas em degraus, no traço das folhas novas (desenhadas em baixa e ampliadas sem filtro)
    W, H = 260, 150
    on = np.zeros((H, W, 4), np.uint8)
    traco, escuro, medio, claro, espuma = (60, 35, 20, 255), (110, 70, 35, 255), (160, 120, 60, 255), (200, 175, 120, 255), (240, 240, 235, 255)
    for camada, (base, alt, per, cor) in enumerate(((70, 34, 95, escuro), (96, 30, 80, medio), (120, 24, 62, claro))):
        x = np.arange(W)
        fase = x / per + camada * .37
        topo = (base - alt * np.abs(np.sin(np.pi * fase)) ** .6).astype(int)
        poly = np.array([(0, H)] + [(i, topo[i]) for i in x] + [(W, H)], np.int32)
        cv2.fillPoly(on, [poly], cor)
        cv2.polylines(on, [np.stack([x, topo], 1).astype(np.int32)], False, traco, 3)
        cv2.polylines(on, [np.stack([x, topo + 3], 1).astype(np.int32)], False, espuma, 2)
        for k in range(int(W / per) + 2):
            px = int((k + .5 - camada * .37) * per)
            if 0 <= px < W:
                py = int(topo[px])
                for r, e_ in ((9, 4), (5, 2)):
                    cv2.ellipse(on, (px + 6, py + 4), (r, r), 0, 150, 420, espuma, e_)
                for _ in range(9):
                    q = (px + int(rng.integers(-16, 22)), py + int(rng.integers(-12, 4)))
                    cv2.rectangle(on, q, (q[0] + 2, q[1] + 2), espuma, -1)
    cv2.imwrite(str(AQUI / 'ondas.png'), cv2.resize(on, None, fx=5, fy=5, interpolation=cv2.INTER_NEAREST))


FORA = {'pirata': ('nariz', 'chapeu', 'penas', 'mao_d', 'mao_e'), 'stand': ('chama_d', 'chama_e', 'chama_lado_d', 'chama_lado_e', 'mao_d', 'mao_e', 'orelha_d', 'orelha_e', 'timao', 'timao_cinto', 'ancora_d', 'ancora_e')}
AJUSTE = {
    'cabeca': dict(e=2.3, aneis=9, pele_fora=True, pele=(216, 176),
                   f=F((304, 270), (496, 270), (500, 340), (494, 390), (468, 424), (432, 448), (368, 448), (332, 424), (306, 390), (300, 340)),
                   l=L((58, 270), (246, 270), (292, 330), (286, 395), (240, 425), (150, 450), (68, 450), (56, 395)),
                   cobre=[F((294, 290), (324, 290), (324, 420), (294, 420)), F((476, 290), (506, 290), (506, 420), (476, 420))]),
    'tronco': dict(e=2.8, aneis=9), 'quadril': dict(e=2.6, aneis=5), 'coxa': dict(e=2.0, lados_n=10, tudo_frente=True),
    'canela': dict(e=2.0, lados_n=10, tudo_frente=True), 'bota': dict(e=3.0, aneis=8), 'braco': dict(e=2.1, lados_n=10),
    'antebraco': dict(e=2.1, lados_n=10), 'punho': dict(e=2.4, lados_n=10), 'dragona': dict(e=3.2, aneis=4, f=F((504, 452), (592, 466), (644, 484), (650, 506), (560, 506), (504, 496)), l=L((122, 474), (246, 470), (258, 508), (122, 510))), 'pescoco': dict(e=2.0, lados_n=10),
}
STAND = {
    'cabeca': dict(e=2.6, aneis=8, lados_n=12), 'peito': dict(e=2.7, aneis=9), 'abdomen': dict(e=2.3, aneis=5), 'pelve': dict(e=2.4, aneis=5),
    'coxa': dict(e=2.6, lados_n=8), 'joelho': dict(e=2.4, lados_n=8), 'canela': dict(e=2.8, lados_n=8), 'bota': dict(e=4.0, lados_n=12),
    'braco': dict(e=2.1, lados_n=10), 'antebraco': dict(e=2.6, lados_n=8), 'ombreira': dict(e=2.3, aneis=7), 'pescoco': dict(e=2.0, lados_n=10),
}

if __name__ == '__main__':
    extras()
    for c, arq in ((pirata(), 'pirata a ser feito.webp'), (stand(), 'Stand a ser feito.webp')):
        folha = cv2.imread(str(ARTE / arq))
        c['pecas'] = [p for p in c['pecas'] if p['nome'] not in FORA[c['nome']]]
        casaco = F((500, 740), (556, 722), (576, 780), (602, 900), (650, 1040), (692, 1146), (604, 1199), (600, 1100), (584, 1000), (558, 900), (512, 800))
        for p in c['pecas']:
            base = p['nome'].rsplit('_', 1)[0] if p['nome'][-2:] in ('_d', '_e') else p['nome']
            p.update((AJUSTE if c['nome'] == 'pirata' else STAND).get(base, {}))
            if c['nome'] == 'pirata' and base in ('coxa', 'canela', 'quadril'):
                p['cobre'] = [casaco, espelho(casaco, c['cx'])]
        if c['nome'] == 'pirata':
            casaco_malha(c['pecas'], c['cx'])
        prepara(c, folha, fundo_branco(folha))
        if c['nome'] == 'pirata':                  # a caveira do chapéu é relevo: apaga a pintada
            reg = folha[72:128, 158:244]
            claro = cv2.dilate((reg[..., :3].min(axis=2) > 120).astype(np.uint8), np.ones((5, 5), np.uint8)) > 0
            reg[claro, :3] = (80, 53, 43)
        if c['nome'] == 'pirata':                  # penas e brilhos claros nas costas do chapéu viram azul
            reg = folha[40:165, 1030:1300]
            claro = cv2.dilate(((reg[..., :3].min(axis=2) > 165) & (reg[..., :3].max(axis=2) - reg[..., :3].min(axis=2) < 45)).astype(np.uint8), np.ones((5, 5), np.uint8)) > 0
            reg[claro, :3] = (80, 53, 43)
            for x0_, x1_ in ((70, 158), (244, 332)):      # frente do chapéu: brilhos e restos de pena nas bordas
                r2 = folha[60:140, x0_:x1_]
                cl2 = cv2.dilate(((r2[..., :3].min(axis=2) > 175) & (r2[..., :3].max(axis=2) - r2[..., :3].min(axis=2) < 40)).astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
                r2[cl2, :3] = (80, 53, 43)
        cv2.imwrite(str(AQUI / c['nome'] / 'folha.png'), folha)
        dbg = folha.copy()
        for pc in c['pecas']:
            cv2.polylines(dbg, [np.round(pc['f']).astype(np.int32)], True, (255, 0, 255), 1)
            cv2.polylines(dbg, [np.round(pc['l']).astype(np.int32)], True, (0, 160, 0), 1)
        cv2.imwrite('/tmp/claude-1000/s/042791399468/scratchpad/v6/dbg_%s.png' % c['nome'], cv2.resize(dbg, None, fx=2, fy=2))
