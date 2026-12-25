"""Corta o que sobra fora do desenho e cola um relevo (mesmo esqueleto) onde a malha não cobre a arte."""
import numpy as np, cv2, sys
ent, mascara, sai = sys.argv[1:4]
d = np.load(ent); P, F = d['P'].astype(float), d['F'].astype(np.int64)
M = cv2.imread(mascara, 0) > 127; H, W = M.shape; E = 4
larga = cv2.dilate(M.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
i = np.clip(np.round(P[:, :2]).astype(int), 0, [W - 1, H - 1])
fora = ~larga[i[:, 1], i[:, 0]]
F = F[~fora[F].all(1)]
zb = np.full((H * E, W * E), -1e9, np.float32)
T = (P[F][:, :, :2] * E).astype(np.int32); z = P[F][:, :, 2].mean(1)
for k in np.argsort(z):
    cv2.fillConvexPoly(zb, T[k], float(z[k]))
zb = zb[E//2::E, E//2::E]
cob = zb > -1e8
falta = M & ~cv2.erode(cob.astype(np.uint8), np.ones((5, 5), np.uint8)).astype(bool)
# profundidade do remendo: a do pixel coberto mais próximo
from scipy.ndimage import distance_transform_edt
ind = distance_transform_edt(~cob, return_distances=False, return_indices=True)
zn = cv2.GaussianBlur(zb[ind[0], ind[1]], (0, 0), 2) - 1.5
passo = 2
idx, verts, faces = {}, [], []
def v(x, y, q):
    if (x, y, q) not in idx:
        idx[x, y, q] = len(P) + len(verts)
        verts.append((x, y, q * 6.0))
    return idx[x, y, q]
for y in range(0, H - passo, passo):
    for x in range(0, W - passo, passo):
        if falta[y:y + passo + 1, x:x + passo + 1].any() and larga[y:y + passo + 1, x:x + passo + 1].any():
            q = int(round(float(np.median(zn[y:y + passo + 1, x:x + passo + 1])) / 6))
            a, b, c, e = v(x, y, q), v(x + passo, y, q), v(x + passo, y + passo, q), v(x, y + passo, q)
            faces += [(a, c, b), (a, e, c)]
usado = np.unique(F)
print('cortadas', int(fora.sum()), 'remendo faces', len(faces), 'faltavam px', int((M & ~cob).sum()))
P2 = np.vstack([P, np.array(verts)]); F2 = np.vstack([F, np.array(faces)])
usado = np.unique(F2); novo = -np.ones(len(P2), int); novo[usado] = np.arange(len(usado))
np.savez_compressed(sai, P=P2[usado].astype(np.float32), F=novo[F2].astype(np.int32), n_malha=int((usado < len(P)).sum()))
