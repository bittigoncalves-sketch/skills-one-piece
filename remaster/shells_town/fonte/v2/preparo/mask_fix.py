import numpy as np, cv2
art = cv2.imread('../pers__full.png'); g = cv2.cvtColor(art, cv2.COLOR_BGR2GRAY); hsv = cv2.cvtColor(art, cv2.COLOR_BGR2HSV)
def poli(p):
    m = np.zeros(g.shape, np.uint8); cv2.fillPoly(m, [np.array(p, np.int32)], 255); return m > 0
m = cv2.imread('mask_p.png', 0) > 127
pena = poli([(262, 325), (300, 297), (345, 310), (322, 345), (312, 372), (300, 398), (285, 405), (272, 385), (268, 355)]) & (g < 232) & ~((hsv[..., 0] > 68) & (hsv[..., 0] < 98) & (hsv[..., 1] > 45))
pena = cv2.dilate(pena.astype(np.uint8), np.ones((2, 2), np.uint8)) > 0
cv2.imwrite('mask_p.png', (m | pena).astype(np.uint8) * 255)
s = np.array(cv2.imread('stand.png', cv2.IMREAD_UNCHANGED)); v = cv2.imread('mask_s.png', 0)
branco = (g > 222) & (hsv[..., 1] < 45)
vao = poli([(372, 100), (455, 95), (462, 160), (420, 165), (385, 150)]) & branco
vao = cv2.morphologyEx(vao.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)) > 0
s[vao, 3] = 0; v[vao] = 0
cv2.imwrite('stand.png', s); cv2.imwrite('mask_s.png', v); cv2.imwrite('mask_sc.png', s[..., 3])
m = cv2.imread('mask_p.png', 0)
chao = poli([(575, 930), (730, 930), (730, 1015), (575, 1015)]) & (g > 185) & (hsv[..., 1] < 50)
chao = cv2.morphologyEx(chao.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)) > 0
m[chao] = 0; cv2.imwrite('mask_p.png', m)
