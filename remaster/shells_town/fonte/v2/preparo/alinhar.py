"""Casa a malha com a máscara da arte: ajuste rígido (IoU) + deformação 2D da silhueta."""
import sys, numpy as np, cv2, trimesh
from scipy.optimize import minimize
malha, mascara, sai = sys.argv[1:4]
m = trimesh.load(malha, force='mesh'); m.merge_vertices(merge_norm=True, merge_tex=True); print('vertices', len(m.vertices)); V = np.array(m.vertices); F = np.array(m.faces)
M = cv2.imread(mascara, 0) > 127
H, W = M.shape
c = (V.max(0) + V.min(0)) / 2; V = V - c
amostra = np.concatenate([V, V[F].mean(1)])
def rot(yaw, pit, rol):
    cy, sy, cp, sp, cr, sr = np.cos(yaw), np.sin(yaw), np.cos(pit), np.sin(pit), np.cos(rol), np.sin(rol)
    Ry = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]); Rx = np.array([[1, 0, 0], [0, cp, -sp], [0, sp, cp]])
    Rz = np.array([[cr, -sr, 0], [sr, cr, 0], [0, 0, 1]])
    return Rz @ Rx @ Ry
def proj(p, x):
    s, cx, cy, yaw, pit, rol = x
    q = p @ rot(yaw, pit, rol).T
    return np.stack([cx + s * q[:, 0], cy - s * q[:, 1], s * q[:, 2]], 1)
def sil(x):
    q = proj(amostra, x)
    i = np.round(q[:, :2]).astype(int)
    k = (i[:, 0] >= 0) & (i[:, 0] < W) & (i[:, 1] >= 0) & (i[:, 1] < H)
    im = np.zeros((H, W), np.uint8); im[i[k, 1], i[k, 0]] = 255
    return cv2.morphologyEx(im, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8)) > 0
iou = lambda a, b: (a & b).sum() / max(1, (a | b).sum())
ys, xs = np.nonzero(M)
s0 = (ys.max() - ys.min()) / (V[:, 1].max() - V[:, 1].min())
x0 = np.array([s0, (xs.max() + xs.min()) / 2, (ys.max() + ys.min()) / 2, 0, 0, 0.0])
esc = np.array([s0 * .05, 12, 12, .12, .10, .05])
best = None
for yaw in (-.2, 0, .2):
    f = lambda d: 1 - iou(sil(x0 + d * esc + [0, 0, 0, yaw, 0, 0]), M)
    r = minimize(f, np.zeros(6), method='Nelder-Mead', options={'maxiter': 500, 'initial_simplex': np.vstack([np.zeros(6), np.eye(6)]), 'xatol': .02, 'fatol': 1e-4})
    r = minimize(f, r.x, method='Nelder-Mead', options={'maxiter': 300, 'initial_simplex': r.x + np.vstack([np.zeros(6), np.eye(6) * .4])})
    x = x0 + r.x * esc + [0, 0, 0, yaw, 0, 0]
    if best is None or r.fun < best[0]: best = (r.fun, x)
x = best[1]
print('rigido IoU %.4f' % (1 - best[0]), 'yaw pitch roll', np.degrees(x[3:]).round(1))
P = proj(V, x)
np.savez(sai + '_rig.npz', P=P, F=F)
suave = lambda t: (lambda u: u * u * (3 - 2 * u))(np.clip(t, 0, 1))
if 'pirata' in sai:
    X, Y, Z = P[:, 0].copy(), P[:, 1].copy(), P[:, 2].copy()
    # perna esquerda da arte e mais longa: rampa em Y so na perna da frente
    w = suave((Z - 40) / 80) * suave((440 - X) / 40) * (Y > 700)
    ys_ = [700, 760, 840, 890, 935, 975, 1010]
    X += w * np.interp(Y, ys_, [0, -6, -27, -32, -36, -40, -42])
    Y += w * np.interp(Y, ys_, [0, 8, 52, 80, 105, 120, 126])
    # mao que aponta: na arte e maior e mais avancada no canto
    src = np.array([(209, 402), (280, 425), (250, 490), (305, 422), (290, 500), (330, 415), (345, 470)], float)
    dst = np.array([(132, 336), (225, 366), (188, 452), (262, 384), (232, 498), (302, 406), (330, 468)], float)
    from scipy.interpolate import RBFInterpolator
    rbf = RBFInterpolator(src, dst - src, kernel='thin_plate_spline', smoothing=.5)
    def dseg(a, b):
        a, b = np.array(a, float), np.array(b, float); t = np.clip(((P[:, :2] - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1)
        return np.linalg.norm(P[:, :2] - a - t[:, None] * (b - a), axis=1)
    dm = np.minimum(dseg((212, 405), (285, 440)), dseg((270, 455), (310, 455)))
    w = suave((Z - 60) / 90) * suave((95 - dm) / 50) * suave((385 - X) / 45)
    k = w > 0
    d = rbf(np.stack([X[k], Y[k]], 1)); X[k] += w[k] * d[:, 0]; Y[k] += w[k] * d[:, 1]
    # ponta da aba esquerda do casaco
    w = suave((215 - X) / 90) * suave((Y - 730) / 110) * suave((40 - Z) / 80)
    X += w * -55; Y += w * 50
    P[:, 0], P[:, 1] = X, Y
amostra2 = np.concatenate([P, P[F].mean(1)])
def silP(p, pf):
    a = np.concatenate([p, pf]); i = np.round(a[:, :2]).astype(int)
    k = (i[:, 0] >= 0) & (i[:, 0] < W) & (i[:, 1] >= 0) & (i[:, 1] < H)
    im = np.zeros((H, W), np.uint8); im[i[k, 1], i[k, 0]] = 255
    return cv2.morphologyEx(im, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8)) > 0
def campo(mask):
    u = mask.astype(np.uint8)
    d = cv2.distanceTransform(u, cv2.DIST_L2, 5) - cv2.distanceTransform(1 - u, cv2.DIST_L2, 5)
    return np.clip(128 + d * 9, 0, 255).astype(np.uint8)
for it, (win, sig) in enumerate(((41, 9), (31, 6), (21, 4), (15, 3))):
    S = silP(P, P[F].mean(1))
    fl = cv2.calcOpticalFlowFarneback(campo(S), campo(M), None, .5, 4, win, 5, 7, 1.5, cv2.OPTFLOW_FARNEBACK_GAUSSIAN)
    fl = cv2.GaussianBlur(fl, (0, 0), sig)
    mag = np.linalg.norm(fl, axis=2, keepdims=True); fl *= np.minimum(1, 14 / (mag + 1e-6))
    cand = P.copy()
    cand[:, 0] += cv2.remap(fl[..., 0], P[:, 0].astype(np.float32)[None], P[:, 1].astype(np.float32)[None], cv2.INTER_LINEAR)[0] if len(P) < 32000 else 0
    u = np.clip(P[:, 0], 0, W - 1); v = np.clip(P[:, 1], 0, H - 1)
    iu, iv = u.astype(int), v.astype(int); du, dv = u - iu, v - iv
    iu1, iv1 = np.minimum(iu + 1, W - 1), np.minimum(iv + 1, H - 1)
    d = (fl[iv, iu] * ((1 - du) * (1 - dv))[:, None] + fl[iv, iu1] * (du * (1 - dv))[:, None]
         + fl[iv1, iu] * ((1 - du) * dv)[:, None] + fl[iv1, iu1] * (du * dv)[:, None])
    cand = P.copy(); cand[:, :2] += d
    S2 = silP(cand, cand[F].mean(1))
    print('deforma', it, 'IoU %.4f -> %.4f' % (iou(S, M), iou(S2, M)))
    if iou(S2, M) > iou(S, M): P = cand
S = silP(P, P[F].mean(1))
dbg = np.zeros((H, W, 3), np.uint8); dbg[S & M] = (180, 180, 180); dbg[S & ~M] = (0, 0, 255); dbg[M & ~S] = (0, 255, 0)
cv2.imwrite(sai + '_sil.png', dbg)
np.savez(sai + '.npz', P=P, F=F)
