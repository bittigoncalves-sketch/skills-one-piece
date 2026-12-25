"""DIO BRANDO (23/12/2026) — NPC vendedor da flecha do Stand. Referência do dono: remaster/imagens a contruir asset/dio brando.png.
Aproveita o esqueleto e as animações de `pi_sanji_ref.glb` (peças rígidas por osso, frente em -Z) e troca toda a malha.
Uso: python3 -I art_src/dio_brando/gerar_dio.py  (a partir da raiz) → mapas/modelos/pi_dio_ref.glb"""
import json, math, struct
BASE, SAIDA = 'mapas/modelos/pi_sanji_ref.glb', 'mapas/modelos/pi_dio_ref.glb'
b = open(BASE, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]
g = json.loads(b[20:20 + n]); bin0 = b[20 + n + 8:]
OSSO = {'body': 1, 'head': 2, 'torso': 3, 'right_arm': 4, 'left_arm': 6, 'right_leg': 8, 'left_leg': 9}
ORIGEM = {1: (0, .75, 0), 2: (0, 1.92, 0), 3: (0, 1.42, 0), 4: (.39, 1.68, 0), 6: (-.39, 1.68, 0), 8: (.14, 1.1, 0), 9: (-.14, 1.1, 0)}
COR = {'amarelo': ('#f0b01c', .75, 0), 'amarelo_esc': ('#d8960f', .8, 0), 'cabelo': ('#f2cb4c', .7, 0), 'cabelo_esc': ('#dcab38', .75, 0),
       'pele': ('#e9b48f', .8, 0), 'pele_esc': ('#c98d6b', .85, 0), 'preto': ('#17181c', .7, 0), 'preto_claro': ('#26282e', .65, 0),
       'verde': ('#2f8a2c', .6, 0), 'verde_claro': ('#55bd40', .55, 0), 'ouro': ('#c79a2e', .35, .75), 'sola': ('#4a3322', .9, 0),
       'olho': ('#f4f1ea', .5, 0), 'iris': ('#9c2f1c', .4, 0), 'sobrancelha': ('#4a3212', .9, 0)}
faces = {}                                                   # (osso, cor) -> [(4 ou 3 pontos)]
def rot(p, c, r):
    x, y, z = (p[i] - c[i] for i in range(3))
    for eixo, a in zip('xyz', r):
        s, k = math.sin(math.radians(a)), math.cos(math.radians(a))
        if eixo == 'x': y, z = y * k - z * s, y * s + z * k
        elif eixo == 'y': x, z = x * k + z * s, -x * s + z * k
        else: x, y = x * k - y * s, x * s + y * k
    return (x + c[0], y + c[1], z + c[2])
def bloco(osso, cor, c, t, cima=1.0, baixo=1.0, r=(0, 0, 0), eixo=None):
    """Caixa de centro c e tamanho t; `cima`/`baixo` afinam as faces (volume chanfrado). r em graus, em torno de `eixo` (padrão: centro)."""
    v = [(c[0] + sx * t[0] / 2 * k, c[1] + sy * t[1] / 2, c[2] + sz * t[2] / 2 * k) for sy, k in ((-1, baixo), (1, cima)) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    v = [rot(p, eixo or c, r) for p in v]
    for q in ((0, 1, 2, 3), (7, 6, 5, 4), (4, 5, 1, 0), (5, 6, 2, 1), (6, 7, 3, 2), (7, 4, 0, 3)):
        faces.setdefault((osso, cor), []).append([v[i] for i in q])
def bufante(osso, cor, c, t, m=.78):
    bloco(osso, cor, (c[0], c[1] + t[1] / 4, c[2]), (t[0], t[1] / 2, t[2]), cima=m)
    bloco(osso, cor, (c[0], c[1] - t[1] / 4, c[2]), (t[0], t[1] / 2, t[2]), baixo=m)
def coracao(osso, c, l, prof=.05):
    """Dois lados convexos; frente em -Z."""
    for s in (-1, 1):
        pts = [(0, -.5), (0, .28), (.22 * s, .5), (.42 * s, .42), (.5 * s, .15), (.42 * s, -.08)]
        f = [(c[0] + x * l, c[1] + y * l, c[2] - prof / 2) for x, y in pts]; a = [(x, y, z + prof) for x, y, z in f]
        ordem = f if s > 0 else f[::-1]; tras = a[::-1] if s > 0 else a
        alvo = faces.setdefault((osso, 'verde_claro'), [])
        for q in (ordem, tras): alvo += [[q[0], q[i], q[i + 1]] for i in range(1, 5)]
        for i in range(6):
            j = (i + 1) % 6; q = [f[j], f[i], a[i], a[j]]; alvo.append(q if s > 0 else q[::-1])
# ---- cabeça
bloco('head', 'pele', (0, 1.90, 0), (.2, .14, .2))
bloco('head', 'pele', (0, 2.14, -.01), (.38, .27, .36)); bloco('head', 'pele', (0, 1.975, -.02), (.38, .11, .36), baixo=.66)
for s in (-1, 1):
    bloco('head', 'olho', (.09 * s, 2.125, -.192), (.095, .04, .012)); bloco('head', 'iris', (.08 * s, 2.125, -.199), (.036, .04, .012))
    bloco('head', 'preto', (.09 * s, 2.149, -.196), (.105, .012, .014), r=(0, 0, 10 * s)); bloco('head', 'sobrancelha', (.092 * s, 2.182, -.198), (.13, .03, .025), r=(0, 0, 17 * s))
    bloco('head', 'pele_esc', (.2 * s, 2.1, .01), (.04, .1, .07)); bloco('head', 'ouro', (.212 * s, 2.02, .0), (.04, .07, .045))
bloco('head', 'pele', (0, 2.075, -.205), (.05, .11, .05), cima=.6); bloco('head', 'pele_esc', (.01, 1.992, -.196), (.13, .013, .012), r=(0, 0, 5))
bloco('head', 'verde', (0, 2.25, -.005), (.42, .065, .41)); coracao('head', (0, 2.275, -.225), .15)
bloco('head', 'cabelo', (0, 2.35, .02), (.42, .15, .42), cima=.8); bloco('head', 'cabelo_esc', (0, 2.1, .19), (.4, .36, .1))
for anel, (alt, raio, incl, comp, qt) in enumerate([(2.33, .19, 62, .25, 11), (2.39, .13, 36, .25, 8), (2.42, .05, 14, .22, 4)]):
    for i in range(qt):                                      # pontas espetadas em volta da coroa
        a = 360 * i / qt + anel * 17; k = math.radians(a); base = (raio * math.sin(k), alt, raio * math.cos(k) + .02)
        bloco('head', 'cabelo' if (i + anel) % 3 else 'cabelo_esc', (base[0], base[1] + comp / 2, base[2]), (.15, comp * .9, .13), cima=.42, r=(incl, a, 0), eixo=base)
for i, x in enumerate((-.17, -.085, .0, .085, .17)):         # mechas da nuca e das costeletas
    bloco('head', 'cabelo' if i % 2 else 'cabelo_esc', (x, 1.9, .22 - abs(x) * .2), (.09, .36, .09), baixo=.35, r=(12, 0, x * 60))
for s in (-1, 1): bloco('head', 'cabelo', (.2 * s, 2.16, -.12), (.05, .2, .08), baixo=.4)
# ---- tronco
bloco('torso', 'preto', (0, 1.7, .0), (.52, .36, .28), baixo=.86); bloco('torso', 'preto', (0, 1.33, 0), (.42, .4, .25), cima=1.05); bloco('torso', 'preto', (0, 1.87, 0), (.24, .1, .24))
for s in (-1, 1):
    bloco('torso', 'preto_claro', (.105 * s, 1.73, -.145), (.19, .17, .05), cima=.9, baixo=.85)
    for y in (1.56, 1.45, 1.34): bloco('torso', 'preto_claro', (.062 * s, y, -.13), (.105, .09, .04), cima=.9, baixo=.9)
    bloco('torso', 'amarelo', (.235 * s, 1.68, -.005), (.17, .46, .37), baixo=.95); bloco('torso', 'amarelo', (.175 * s, 1.68, -.18), (.09, .44, .05), r=(0, 0, -9 * s))
    bloco('torso', 'amarelo', (.13 * s, 1.89, -.03), (.08, .15, .26), r=(0, 0, -18 * s))
bloco('torso', 'amarelo', (0, 1.66, .15), (.52, .48, .09)); bloco('torso', 'amarelo', (0, 1.9, .13), (.3, .13, .07))
# ---- cintura
bloco('body', 'amarelo', (0, 1.08, 0), (.46, .14, .29)); bloco('body', 'preto_claro', (0, 1.03, -.13), (.14, .2, .06), baixo=.7)
bloco('body', 'verde', (0, 1.17, 0), (.49, .06, .32)); coracao('body', (0, 1.17, -.185), .18)
for s in (-1, 1): bloco('body', 'verde', (.13 * s, 1.07, -.175), (.045, .24, .035), r=(0, 0, 38 * s))
# ---- braços
for osso, s in (('right_arm', 1), ('left_arm', -1)):
    x = .4 * s
    bufante(osso, 'amarelo', (x, 1.71, 0), (.27, .29, .3)); bufante(osso, 'amarelo_esc', (x, 1.51, 0), (.21, .15, .23)); bufante(osso, 'amarelo', (x, 1.37, 0), (.25, .2, .27))
    for i in range(3): bloco(osso, 'ouro', (x, 1.262 - i * .038, 0), (.165 + .012 * (i % 2), .032, .175 + .012 * (i % 2)))
    bloco(osso, 'pele', (x, 1.1, 0), (.09, .12, .14))
    for i in range(4): bloco(osso, 'pele', (x + .005 * s, 1.0, -.055 + i * .036), (.05, .11, .029), baixo=.8, r=(0, 0, 8 * s))
    bloco(osso, 'pele', (x - .05 * s, 1.07, -.075), (.04, .1, .04), r=(20, 0, -14 * s))
# ---- pernas
for osso, s in (('right_leg', 1), ('left_leg', -1)):
    x = .15 * s
    bufante(osso, 'amarelo', (x, .94, 0), (.25, .3, .29), .85); bufante(osso, 'amarelo_esc', (x, .74, 0), (.265, .2, .31), .8)
    bloco(osso, 'verde', (x, .625, 0), (.2, .05, .24)); coracao(osso, (x, .63, -.145), .16)
    bufante(osso, 'amarelo', (x, .5, 0), (.235, .2, .27)); bufante(osso, 'amarelo_esc', (x, .355, .005), (.25, .17, .28))
    for i in range(4): bloco(osso, 'ouro', (x, .255 - i * .036, .01), (.155 + .012 * (i % 2), .031, .175 + .012 * (i % 2)))
    bloco(osso, 'amarelo', (x, .085, -.0), (.17, .13, .22), cima=.9); bloco(osso, 'amarelo', (x, .07, -.15), (.175, .09, .17), cima=.8); bloco(osso, 'sola', (x, .015, -.05), (.185, .03, .34))
# ---- grava: só esqueleto + animações da base, malha nova
usados = sorted({s[k] for a in g['animations'] for s in a['samplers'] for k in ('input', 'output')}); mapa = {}
dados = bytearray(); views, acc = [], []
def por(raw, alvo=None):
    while len(dados) % 4: dados.append(0)
    v = {'buffer': 0, 'byteOffset': len(dados), 'byteLength': len(raw)}
    if alvo: v['target'] = alvo
    dados.extend(raw); views.append(v); return len(views) - 1
TAM = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}; COMP = {5126: 4, 5123: 2, 5122: 2, 5121: 1, 5120: 1}
for i in usados:
    a = dict(g['accessors'][i]); bv = g['bufferViews'][a['bufferView']]; tam = a['count'] * TAM[a['type']] * COMP[a['componentType']]
    assert 'byteStride' not in bv; o = bv.get('byteOffset', 0) + a.pop('byteOffset', 0)
    a['bufferView'] = por(bin0[o:o + tam]); mapa[i] = len(acc); acc.append(a)
for a in g['animations']:
    for s in a['samplers']: s['input'], s['output'] = mapa[s['input']], mapa[s['output']]
nos = g['nodes'][:10]
for x in nos: x['children'] = [c for c in x.get('children', []) if c < 10]
nos[0]['name'] = 'pi_dio_ref'
lin = lambda h: [((int(h[i:i + 2], 16) / 255 + .055) / 1.055) ** 2.4 for i in (1, 3, 5)]
mats = [{'name': 'Dio | ' + k, 'pbrMetallicRoughness': {'baseColorFactor': lin(h) + [1], 'roughnessFactor': r, 'metallicFactor': m}} for k, (h, r, m) in COR.items()]
malhas = []
for osso in OSSO:
    prims = []
    for (o, cor), fs in faces.items():
        if o != osso: continue
        P, NN, I = [], [], []; org = ORIGEM[OSSO[osso]]
        for f in fs:
            u, v = ([f[k][i] - f[0][i] for i in range(3)] for k in (1, 2)); nn = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
            L = math.sqrt(sum(c * c for c in nn)) or 1; k0 = len(P)
            P += [[p[i] - org[i] for i in range(3)] for p in f]; NN += [[c / L for c in nn]] * len(f)
            for i in range(1, len(f) - 1): I += [k0, k0 + i, k0 + i + 1]
        pl = lambda q: struct.pack('<%df' % (3 * len(q)), *[c for p in q for c in p])
        acc.append({'bufferView': por(pl(P), 34962), 'componentType': 5126, 'count': len(P), 'type': 'VEC3', 'min': [min(p[i] for p in P) for i in range(3)], 'max': [max(p[i] for p in P) for i in range(3)]})
        acc.append({'bufferView': por(pl(NN), 34962), 'componentType': 5126, 'count': len(NN), 'type': 'VEC3'})
        acc.append({'bufferView': por(struct.pack('<%dH' % len(I), *I), 34963), 'componentType': 5123, 'count': len(I), 'type': 'SCALAR'})
        prims.append({'attributes': {'POSITION': len(acc) - 3, 'NORMAL': len(acc) - 2}, 'indices': len(acc) - 1, 'material': list(COR).index(cor)})
    malhas.append({'name': 'Dio_' + osso, 'primitives': prims}); nos.append({'name': 'Dio_' + osso, 'mesh': len(malhas) - 1}); nos[OSSO[osso]]['children'].append(len(nos) - 1)
for x in nos:
    if not x.get('children', 1): del x['children']
while len(dados) % 4: dados.append(0)
j = json.dumps({'asset': {'version': '2.0', 'generator': 'gerar_dio.py'}, 'scene': 0, 'scenes': [{'nodes': [0]}], 'nodes': nos, 'meshes': malhas, 'materials': mats, 'animations': g['animations'],
                'accessors': acc, 'bufferViews': views, 'buffers': [{'byteLength': len(dados)}]}, separators=(',', ':')).encode(); j += b' ' * (-len(j) % 4)
open(SAIDA, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(j) + len(dados)) + struct.pack('<I4s', len(j), b'JSON') + j + struct.pack('<I4s', len(dados), b'BIN\0') + dados)
print(SAIDA, 'triângulos', sum(len(f) - 2 for q in faces.values() for f in q))
