import numpy as np, cv2
from scipy.ndimage import distance_transform_edt
from PIL import Image
OUT = '/home/gabriel-bitti/dev/skills-one-piece/remaster/shells_town/fonte/v2/'
K = 3
art = np.array(Image.open('arte3x.png').convert('RGB')); H, W = art.shape[:2]
art1 = np.array(Image.open('../pers__full.png').convert('RGB'))
up = lambda m: cv2.resize(m, (W, H), interpolation=cv2.INTER_LINEAR) > 127
def liso(m):
    u = cv2.GaussianBlur(cv2.resize(m, (W, H), interpolation=cv2.INTER_CUBIC).astype(np.float32), (0, 0), 1.6)
    return (np.clip((u - 70) / 100, 0, 1) * 255).astype(np.uint8)
def sangra(rgb, m):
    i = distance_transform_edt(~m, return_distances=False, return_indices=True)
    return rgb[i[0], i[1]]
def salva(nome, rgb, alfa=None):
    Image.fromarray(rgb if alfa is None else np.dstack([rgb, alfa])).save(OUT + nome, optimize=False, compress_level=6)
def poli(p):
    m = np.zeros((H, W), np.uint8); cv2.fillPoly(m, [np.array(p, np.int32) * K], 255); return m > 0
def ladrilho(x0, y0, x1, y1):
    t = art[y0*K:y1*K, x0*K:x1*K]
    t = np.concatenate([t, t[:, ::-1]], 1); t = np.concatenate([t, t[::-1]], 0)
    return np.tile(t, (H // t.shape[0] + 1, W // t.shape[1] + 1, 1))[:H, :W]
def pinta(img, reg, tile, pena=4):
    a = cv2.GaussianBlur(reg.astype(np.float32), (0, 0), pena * K)[..., None]
    a = np.where(reg[..., None], np.maximum(a, .85), a)
    return (img * (1 - a) + tile * a).astype(np.uint8)

mp = cv2.imread('mask_p.png', 0); M = up(mp)
M = cv2.erode(M.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
frente = sangra(art, M)
salva('p_frente.png', frente, liso(mp))
def chapada(cor, var=.16, sem=3):
    g = np.random.default_rng(sem).random((H // 24, W // 24)).astype(np.float32)
    g = cv2.GaussianBlur(cv2.resize(g, (W, H), interpolation=cv2.INTER_CUBIC), (0, 0), 6)
    f = np.random.default_rng(sem + 1).random((H, W)).astype(np.float32)
    f = cv2.blur(f, (2, 9))
    k = 1 + var * ((g - .5) * 2) + var * (f - .5) * 1.6
    return np.clip(np.array(cor)[None, None, :] * k[..., None], 0, 255).astype(np.uint8)
casaco = chapada((34, 38, 58), .09)
cos = casaco.copy()
for x0 in (445,):
    cv2.line(casaco, (x0 * K, 440 * K), ((x0 + 6) * K, 800 * K), (16, 17, 28), 3 * K, cv2.LINE_AA)
    for dx in (-5, 6):
        cv2.line(casaco, ((x0 + dx) * K, 440 * K), ((x0 + dx + 6) * K, 800 * K), (150, 118, 56), K, cv2.LINE_AA)
# emblema e barra: ornamento de ondas da propria aba, espelhado no centro das costas
orn = art[690*K:830*K, 50*K:165*K]
orn_a = ((orn[..., 0] > 120) & (orn[..., 1] > 90) & (orn[..., 2] < orn[..., 0] - 10)).astype(np.float32)
def carimba(img, cx, cy, esc, espelho):
    o, a = (orn[:, ::-1], orn_a[:, ::-1]) if espelho else (orn, orn_a)
    w, h = int(o.shape[1] * esc), int(o.shape[0] * esc)
    o, a = cv2.resize(o, (w, h)), cv2.resize(a, (w, h))[..., None]
    x, y = cx * K - w // 2, cy * K - h // 2
    img[y:y+h, x:x+w] = (img[y:y+h, x:x+w] * (1 - a) + o * a).astype(np.uint8)
for cx, cy, esc in ((415, 690, .8), (250, 700, .75), (660, 680, .7), (440, 540, .45)):
    carimba(casaco, cx - int(57 * esc), cy, esc, False); carimba(casaco, cx + int(57 * esc), cy, esc, True)
cabelo = chapada((34, 24, 20), .2, 9)
rng0 = np.random.default_rng(3)
for i in range(420):
    x, y = rng0.uniform(355, 445), rng0.uniform(345, 430)
    q = np.array([(x, y), (x + rng0.uniform(-3, 3), y + 8), (x + rng0.uniform(-6, 6), y + 17)]) * K
    cv2.polylines(cabelo, [q.astype(np.int32)], False, (66, 46, 36) if i % 3 else (12, 9, 9), K, cv2.LINE_AA)
hsv = cv2.cvtColor(art, cv2.COLOR_RGB2HSV)
pernas = poli([(395, 640), (640, 650), (740, 780), (720, 1010), (580, 1000), (600, 790), (500, 760), (380, 900), (290, 1140), (185, 1120), (260, 880), (360, 740)])
forro = ~pernas & M & ((hsv[..., 0] > 160) | (hsv[..., 0] < 7)) & (hsv[..., 1] > 90) & (np.arange(H)[:, None] > 575 * K)
forro = cv2.morphologyEx(forro.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((15, 15), np.uint8)) > 0
v = frente.copy()
v = pinta(v, forro, casaco, 1)
peito = poli([(385, 425), (455, 420), (520, 460), (545, 540), (540, 610), (420, 625), (360, 560), (370, 470)])
mao = poli([(125, 325), (260, 340), (285, 400), (235, 440), (165, 455), (150, 380)])
rosto = poli([(362, 352), (432, 345), (445, 395), (428, 428), (390, 428), (370, 405)])
v = pinta(v, peito | mao, casaco, 3)
v = pinta(v, rosto, cabelo, 2)
salva('p_verso.png', v)

s = np.array(Image.open('stand.png'))
ms = up(s[..., 3]); vis = up(cv2.imread('mask_s.png', 0))
comp = cv2.resize(s[..., :3], (W, H), interpolation=cv2.INTER_CUBIC)
comp = np.where(vis[..., None], art, comp)
ms = cv2.erode(ms.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
fs = sangra(comp, ms)
salva('s_frente.png', fs, liso(s[..., 3]))
metal = chapada((92, 112, 122), .1, 11)
rng = np.random.default_rng(5)
for i in range(70):
    p = [np.array([rng.uniform(380, 800), rng.uniform(100, 640)]) * K]
    d = rng.uniform(0, 6.28)
    for j in range(rng.integers(4, 9)):
        d += rng.uniform(-.7, .7); p.append(p[-1] + np.array([np.cos(d), np.sin(d)]) * 11 * K)
    q = np.array(p, np.int32)
    cv2.polylines(metal, [q], False, (60, 170, 165), 3 * K, cv2.LINE_AA)
    cv2.polylines(metal, [q], False, (140, 240, 222), K, cv2.LINE_AA)
vs = fs.copy()
vs = pinta(vs, poli([(520, 105), (615, 100), (625, 195), (525, 195)]), metal, 3)
salva('s_verso.png', vs)

# aura turquesa da arte (so fora dos personagens)
h1 = cv2.cvtColor(art, cv2.COLOR_RGB2HSV)
tur = (h1[..., 0] > 68) & (h1[..., 0] < 98) & (h1[..., 1] > 45) & (h1[..., 2] > 140)
reg = poli([(250, 100), (345, 60), (330, 190), (420, 130), (500, 100), (660, 100), (800, 160), (835, 330), (800, 480), (770, 560), (740, 700), (640, 760), (600, 720), (560, 640), (460, 600), (440, 470), (440, 380), (330, 330), (250, 260)])
reg &= np.arange(H)[:, None] < 780 * K
sat = poli([(438, 795), (525, 785), (505, 860), (478, 935), (425, 935), (448, 855)]) & (h1[..., 1] > 75) & (h1[..., 2] > 170)
reg |= sat | poli([(560, 480), (790, 470), (760, 640), (690, 830), (640, 800)])
fora = ~(cv2.dilate((M | ms).astype(np.uint8), np.ones((7, 7), np.uint8)) > 0)
peso = np.where(sat, cv2.GaussianBlur(sat.astype(np.float32), (0, 0), 24), 1.0)
al = cv2.GaussianBlur((tur & reg & fora).astype(np.float32), (0, 0), 1.0) * peso
salva('aura.png', art, (al * 255).astype(np.uint8))
al2 = cv2.GaussianBlur((tur & reg & fora).astype(np.float32), (0, 0), 14)
# onomatopeias recortadas da arte
caixas = [(36, 30, 312, 262), (25, 262, 115, 390), (628, 60, 850, 285), (706, 815, 815, 955), (585, 1002, 858, 1150)]
let_ = np.zeros((H, W), np.uint8)
cinza = cv2.cvtColor(art, cv2.COLOR_RGB2GRAY)
for x0, y0, x1, y1 in caixas:
    c = cinza[y0*K:y1*K, x0*K:x1*K]
    escuro = (c < 105).astype(np.uint8)
    escuro = cv2.morphologyEx(escuro, cv2.MORPH_OPEN, np.ones((7, 7), np.uint8))   # tira linhas de velocidade finas
    escuro = cv2.morphologyEx(escuro, cv2.MORPH_CLOSE, np.ones((13, 13), np.uint8))
    cont, _ = cv2.findContours(escuro, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    cheio = np.zeros_like(escuro)
    for q in cont:
        if cv2.contourArea(q) > 1400: cv2.drawContours(cheio, [q], -1, 255, -1)
    cheio = cv2.dilate(cheio, np.ones((17, 17), np.uint8))
    let_[y0*K:y1*K, x0*K:x1*K] |= cheio
let_[poli([(0, 0), (108, 0), (108, 60), (75, 110), (0, 120)])] = 0
let_[poli([(792, 1122), (864, 1122), (864, 1152), (792, 1152)])] = 0
let_[poli([(575, 990), (700, 990), (700, 1028), (575, 1028)])] = 0
let_[(M | ms)] = 0
salva('letras.png', art, cv2.GaussianBlur(let_, (0, 0), 1.0))
import json; json.dump(caixas, open(OUT + 'letras.json', 'w'))
for n, f in (('mask_p.png', 'mask_p.png'), ('mask_sc.png', 'mask_s.png')): cv2.imwrite(OUT + f, cv2.imread(n, 0))
p = Image.new('RGB', (2592, 1152), (245, 246, 248))
for i, n in enumerate(('p_verso.png', 's_verso.png', 'letras.png')):
    im = Image.open(OUT + n).resize((864, 1152))
    p.paste(im, (864 * i, 0), im if im.mode == 'RGBA' else None)
p.save('tex__full.png')
