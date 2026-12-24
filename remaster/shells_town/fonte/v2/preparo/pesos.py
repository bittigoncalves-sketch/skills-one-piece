"""Esqueleto e pesos do capitão: cápsulas 3D (corpo) x tecido, com vértices separados onde pano encosta em perna/mão."""
import numpy as np, json, sys
from scipy.spatial import cKDTree
ent, sai = sys.argv[1:3]
d = np.load(ent); P, F, nm = d['P'].astype(float), d['F'].astype(np.int64), int(d['n_malha'])
U, Vv, D = P[:nm, 0], P[:nm, 1], P[:nm, 2]
ZMED = float(np.median(D))
def poli(p):
    c = np.array(p, float); ins = np.zeros(len(U), bool)
    for i in range(len(c)):
        (x1, y1), (x2, y2) = c[i], c[(i + 1) % len(c)]
        ins ^= ((y1 > Vv) != (y2 > Vv)) & (U < (x2 - x1) * (Vv - y1) / (y2 - y1 + 1e-9) + x1)
    return ins
def junta(u, v, q=50, recua=0):
    k = (np.abs(U - u) < 14) & (np.abs(Vv - v) < 14)
    z = float(np.percentile(D[k], q)) if k.any() else ZMED
    return (u, v, z - recua)
J = dict(quadril=junta(455, 645, 85, 60), cintura=junta(448, 565, 85, 60), peito=junta(445, 490, 85, 60), pescoco=junta(420, 430, 80, 45), topo=junta(400, 310, 50),
         om_e=junta(378, 448, 80, 40), cot_e=junta(315, 470, 70, 30), pun_e=junta(262, 446, 80, 35), ded_e=junta(140, 338, 70, 10),
         om_d=junta(510, 470, 80, 30), cot_d=junta(560, 535, 70, 22), pun_d=junta(622, 505, 70, 18), ded_d=junta(705, 510, 60, 8),
         qe=junta(420, 665, 85, 45), je=junta(345, 815, 90, 35), te=junta(268, 1030, 90, 30), pe=junta(215, 1122, 60, 15),
         qd=junta(500, 665, 85, 45), jd=junta(690, 768, 85, 38), td=junta(636, 940, 85, 30), pd=junta(708, 992, 60, 12),
         ce0=junta(355, 500, 30), ce1=junta(230, 690, 40), ce2=junta(90, 870, 40),
         cd0=junta(540, 540, 20), cd1=junta(680, 650, 40), cd2=junta(815, 750, 40),
         cb0=junta(440, 620, 8), cb1=junta(440, 800, 8),
         ma0=junta(320, 525, 25), ma1=junta(95, 590, 40))
# nome, pai, cabeça, cauda, raio inicial, raio final (px), grupo
OSSOS = [('quadril', None, 'quadril', 'cintura', 72, 66, 'centro'), ('tronco', 'quadril', 'cintura', 'peito', 66, 78, 'centro'),
         ('peito', 'tronco', 'peito', 'pescoco', 80, 45, 'centro'), ('cabeca', 'peito', 'pescoco', 'topo', 48, 62, 'centro'),
         ('braco_e', 'peito', 'om_e', 'cot_e', 44, 36, 'centro'), ('ante_e', 'braco_e', 'cot_e', 'pun_e', 40, 46, 'mao'),
         ('mao_e', 'ante_e', 'pun_e', 'ded_e', 58, 26, 'mao'),
         ('braco_d', 'peito', 'om_d', 'cot_d', 40, 30, 'centro'), ('ante_d', 'braco_d', 'cot_d', 'pun_d', 32, 34, 'mao'),
         ('mao_d', 'ante_d', 'pun_d', 'ded_d', 34, 18, 'mao'),
         ('coxa_e', 'quadril', 'qe', 'je', 62, 46, 'perna_e'), ('canela_e', 'coxa_e', 'je', 'te', 52, 36, 'perna_e'),
         ('pe_e', 'canela_e', 'te', 'pe', 46, 44, 'perna_e'),
         ('coxa_d', 'quadril', 'qd', 'jd', 60, 46, 'perna_d'), ('canela_d', 'coxa_d', 'jd', 'td', 52, 34, 'perna_d'),
         ('pe_d', 'canela_d', 'td', 'pd', 40, 30, 'perna_d'),
         ('aba_e1', 'peito', 'ce0', 'ce1', 0, 0, 'pano'), ('aba_e2', 'aba_e1', 'ce1', 'ce2', 0, 0, 'pano'),
         ('aba_d1', 'peito', 'cd0', 'cd1', 0, 0, 'pano'), ('aba_d2', 'aba_d1', 'cd1', 'cd2', 0, 0, 'pano'),
         ('aba_c', 'quadril', 'cb0', 'cb1', 0, 0, 'pano'), ('manga', 'peito', 'ma0', 'ma1', 0, 0, 'pano')]
NOMES = [o[0] for o in OSSOS]
def capsula(Q, a, b, r0, r1):
    a, b = np.array(J[a], float), np.array(J[b], float)
    t = np.clip(((Q - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1)
    return np.linalg.norm(Q - a - t[:, None] * (b - a), axis=1) - (r0 + (r1 - r0) * t)
Q = P[:nm]
corpo = [i for i, o in enumerate(OSSOS) if o[6] != 'pano']
pano = [i for i, o in enumerate(OSSOS) if o[6] == 'pano']
S = np.stack([capsula(Q, *OSSOS[i][2:6]) for i in corpo], 1)
T = np.stack([capsula(Q, *OSSOS[i][2:6]) for i in pano], 1)
melhor = S.min(1)
eh_corpo = melhor < 16
cab = (Vv < 392) & (U > 255) & (U < 495) & (D < 60)
eh_corpo |= cab
W = np.zeros((nm, len(NOMES)))
w = 1.0 / (np.maximum(S - melhor[:, None], 0) + 5) ** 4
w /= w.sum(1)[:, None]
W[np.ix_(np.nonzero(eh_corpo)[0], corpo)] = w[eh_corpo]
# braços por região da arte (a mão foi ampliada no ajuste e sai das cápsulas)
def regiao(m, nomes):
    ids = [NOMES.index(n) for n in nomes]
    sub = S[:, [corpo.index(i) for i in ids]]
    w_ = 1.0 / (np.maximum(sub - sub.min(1)[:, None], 0) + 6) ** 4
    W[m] = 0
    W[np.ix_(np.nonzero(m)[0], ids)] = (w_ / w_.sum(1)[:, None])[m]
    eh_corpo[m] = True
ap = poli([(115, 315), (240, 345), (305, 388), (340, 405), (350, 468), (305, 510), (215, 515), (155, 470)]) & ((D > 55) | (Vv < 475) & (U < 270))
regiao(ap, ['ante_e', 'mao_e'])
regiao(poli([(290, 395), (405, 415), (395, 500), (300, 512)]) & (D > 40) & ~ap, ['braco_e', 'ante_e'])
regiao(poli([(515, 455), (600, 478), (720, 500), (695, 540), (625, 555), (575, 590), (525, 560), (500, 500)]) & (D > -70), ['braco_d', 'ante_d', 'mao_d'])
# tecido: lado pela posição
lado = {'aba_e1': U < 385, 'aba_e2': U < 385, 'aba_d1': U > 515, 'aba_d2': U > 515, 'aba_c': (U >= 385) & (U <= 515),
        'manga': (U < 330) & (Vv < 660) & (Vv > 495) & (D < 55)}
t = 1.0 / (np.maximum(T, 0) + 8) ** 3
for k, i in enumerate(pano):
    n = NOMES[i]
    m = lado[n].copy()
    if n != 'manga':
        m &= ~lado['manga']
    t[:, k] *= m
acima = (Vv < 520) & ~lado['manga']                       # pano acima do peito segue o peito
pano_v = ~eh_corpo & ~acima & (t.sum(1) > 0)
W[np.ix_(np.nonzero(pano_v)[0], pano)] = t[pano_v] / t[pano_v].sum(1)[:, None]
resto = W.sum(1) == 0
W[resto, NOMES.index('peito')] = 1
W[cab] = 0; W[cab, NOMES.index('cabeca')] = 1
# grupo de cada vértice
GR = ['centro', 'mao', 'perna_e', 'perna_d', 'pano']
g = np.array([GR.index(OSSOS[i][6]) for i in W.argmax(1)])
# remendos: copiam o vértice da malha mais próximo
arv = cKDTree(P[:nm])
_, perto = arv.query(P[nm:])
W = np.vstack([W, W[perto]]); g = np.concatenate([g, g[perto]])
# separa: cada face fica num grupo; vértice de grupo diferente (fora o centro) é duplicado
gf = g[F]
face_g = np.zeros(len(F), int)
for k in (4, 1, 2, 3):                                     # perna > mão > pano na disputa
    face_g[(gf == k).sum(1) >= 1 * (k != 4) + 2 * (k == 4)] = k
novos_P, novos_W, novos_g, idx = [], [], [], {}
F = F.copy()
n = len(P)
for fi in np.nonzero((face_g > 0) & ((gf > 0) & (gf != face_g[:, None])).any(1))[0]:
    fg = face_g[fi]
    ref = [v for v in F[fi] if g[v] == fg]
    if not ref: continue
    for c in range(3):
        v = F[fi, c]
        if g[v] == 0 or g[v] == fg: continue
        if (v, fg) not in idx:
            idx[v, fg] = n + len(novos_P)
            novos_P.append(P[v]); novos_W.append(W[ref[0]]); novos_g.append(fg)
        F[fi, c] = idx[v, fg]
if novos_P:
    P = np.vstack([P, novos_P]); W = np.vstack([W, novos_W]); g = np.concatenate([g, novos_g])
# suaviza pelas arestas (que já não atravessam pano x membro)
E = np.unique(np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), axis=1), axis=0)
ok = (g[E[:, 0]] == g[E[:, 1]]) | (g[E[:, 0]] == 0) | (g[E[:, 1]] == 0)
E = E[ok]
from scipy.sparse import coo_matrix
A = coo_matrix((np.ones(len(E)), (E[:, 0], E[:, 1])), shape=(len(P),) * 2).tocsr(); A = A + A.T
grau = np.maximum(np.asarray(A.sum(1)).ravel(), 1)
fixo = np.zeros(len(P), bool); fixo[:nm] = cab
base = W.copy()
for it in range(30):
    W = .5 * W + .5 * (A @ W) / grau[:, None]
    W[fixo] = base[fixo]
W /= np.maximum(W.sum(1), 1e-9)[:, None]
print('grupos', {GR[k]: int((g == k).sum()) for k in range(5)}, 'duplicados', len(novos_P))
remendo = np.zeros(len(P), bool); remendo[nm:n] = True
np.savez_compressed(sai, P=P.astype(np.float32), F=F.astype(np.int32), W=np.round(W * 255).astype(np.uint8), g=g.astype(np.uint8), remendo=remendo,
                    info=json.dumps(dict(J=J, ossos=[o[:4] for o in OSSOS], zmed=ZMED)))
m = poli([(115, 315), (240, 345), (305, 388), (330, 410), (320, 470), (220, 500), (155, 470)])[:]
d0 = D[m]
print('mao z percentis', np.percentile(d0, [1, 5, 25, 50, 95]).astype(int), 'pesos medios', {NOMES[i]: round(float(W[:nm][m, i].mean()), 2) for i in range(len(NOMES)) if W[:nm][m, i].mean() > .01})
