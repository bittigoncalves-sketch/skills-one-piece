"""Molde dos Stands: juntas, caixas chanfradas com cor por vértice e gravação do GLB. Usado por gerar_stands*.py."""
import json, math, struct
JUNTAS = {  # nome: (pai, posição no mundo)
    'quadril': (None, (0, 1.12, 0)), 'tronco': ('quadril', (0, 1.24, 0)), 'cabeca': ('tronco', (0, 1.98, 0)),
    'ombro_d': ('tronco', (.42, 1.80, 0)), 'cotovelo_d': ('ombro_d', (.47, 1.40, 0)), 'ombro_e': ('tronco', (-.42, 1.80, 0)), 'cotovelo_e': ('ombro_e', (-.47, 1.40, 0)),
    'coxa_d': ('quadril', (.17, 1.08, 0)), 'joelho_d': ('coxa_d', (.18, .58, 0)), 'coxa_e': ('quadril', (-.17, 1.08, 0)), 'joelho_e': ('coxa_e', (-.18, .58, 0))}
def rot(p, c, r):
    x, y, z = (p[i] - c[i] for i in range(3))
    for eixo, a in zip('xyz', r):
        s, k = math.sin(math.radians(a)), math.cos(math.radians(a))
        if eixo == 'x': y, z = y * k - z * s, y * s + z * k
        elif eixo == 'y': x, z = x * k + z * s, -x * s + z * k
        else: x, y = x * k - y * s, x * s + y * k
    return (x + c[0], y + c[1], z + c[2])
class Modelo:
    def __init__(self, juntas, cores): self.juntas, self.cores, self.f = juntas, cores, {j: [] for j in juntas}
    def face(self, j, cor, pts): self.f[j].append((cor, pts))
    def bloco(self, j, cor, c, t, cima=1., baixo=1., r=(0, 0, 0), eixo=None, ch=.12):
        """Caixa com as quatro arestas verticais chanfradas (`ch` = fração do menor lado); `cima`/`baixo` afinam."""
        k = min(t[0], t[2]) * ch; X, Z = t[0] / 2, t[2] / 2
        an = [(-X + k, -Z), (X - k, -Z), (X, -Z + k), (X, Z - k), (X - k, Z), (-X + k, Z), (-X, Z - k), (-X, -Z + k)]
        nivel = lambda y, e: [rot((c[0] + x * e, c[1] + y, c[2] + z * e), eixo or c, r) for x, z in an]
        b, a = nivel(-t[1] / 2, baixo), nivel(t[1] / 2, cima)
        self.face(j, cor, b); self.face(j, cor, a[::-1])
        for i in range(8):
            n = (i + 1) % 8; self.face(j, cor, [b[n], b[i], a[i], a[n]])
    def par(self, junta, cor, c, t, **k):
        r = k.pop('r', (0, 0, 0)); e = k.pop('eixo', None)
        for s, l in ((1, 'd'), (-1, 'e')):
            self.bloco(junta if junta in self.juntas else junta + '_' + l, cor, (c[0] * s, c[1], c[2]), t, r=(r[0], r[1] * s, r[2] * s), eixo=e and (e[0] * s, e[1], e[2]), **k)
    def coracao(self, j, cor, c, l, prof=.05, virado=False):
        for s in (-1, 1):
            q = -1 if virado else 1
            p = [(0, -.5), (0, .28), (.22 * s, .5), (.42 * s, .42), (.5 * s, .15), (.42 * s, -.08)]
            f = [(c[0] + x * l, c[1] + y * l * q, c[2] - prof / 2) for x, y in p]; a = [(x, y, z + prof) for x, y, z in f]
            certo = s * q > 0
            self.face(j, cor, f if certo else f[::-1]); self.face(j, cor, a[::-1] if certo else a)
            for i in range(6):
                n = (i + 1) % 6; o = [f[n], f[i], a[i], a[n]]; self.face(j, cor, o if certo else o[::-1])
    def tubo(self, j, cor, pts, e):
        for a, b in zip(pts, pts[1:]):
            d = [b[i] - a[i] for i in range(3)]; L = math.sqrt(sum(x * x for x in d)); m = [(a[i] + b[i]) / 2 for i in range(3)]
            yaw = math.degrees(math.atan2(d[0], d[2])); inc = math.degrees(math.acos(max(-1, min(1, d[1] / L))))
            self.bloco(j, cor, m, (e, L + e * .5, e), r=(inc, yaw, 0), ch=.3)
    def salvar(self, saida):
        nomes = list(self.juntas); lin = lambda h: [((int(h[i:i + 2], 16) / 255 + .055) / 1.055) ** 2.4 for i in (1, 3, 5)]
        dados, views, acc, nos, malhas, tri = bytearray(), [], [], [], [], 0
        def por(b, alvo):
            while len(dados) % 4: dados.append(0)
            views.append({'buffer': 0, 'byteOffset': len(dados), 'byteLength': len(b), 'target': alvo}); dados.extend(b); return len(views) - 1
        for j in nomes:
            pai, o = self.juntas[j]; po = self.juntas[pai][1] if pai else (0, 0, 0); no = {'name': j, 'translation': [o[i] - po[i] for i in range(3)]}
            P, N, C, I = [], [], [], []
            for cor, f in self.f[j]:
                u, v = ([f[k][i] - f[0][i] for i in range(3)] for k in (1, 2)); n = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
                L = math.sqrt(sum(x * x for x in n)) or 1; k0 = len(P)
                P += [[p[i] - o[i] for i in range(3)] for p in f]; N += [[x / L for x in n]] * len(f); C += [lin(self.cores[cor][0]) + [self.cores[cor][1]]] * len(f)
                for i in range(1, len(f) - 1): I += [k0, k0 + i, k0 + i + 1]
            if P:
                assert len(P) < 65536
                fl = lambda q, n: struct.pack('<%df' % (n * len(q)), *[x for p in q for x in p]); base = len(acc)
                acc.append({'bufferView': por(fl(P, 3), 34962), 'componentType': 5126, 'count': len(P), 'type': 'VEC3', 'min': [min(p[i] for p in P) for i in range(3)], 'max': [max(p[i] for p in P) for i in range(3)]})
                acc.append({'bufferView': por(fl(N, 3), 34962), 'componentType': 5126, 'count': len(N), 'type': 'VEC3'})
                acc.append({'bufferView': por(fl(C, 4), 34962), 'componentType': 5126, 'count': len(C), 'type': 'VEC4'})
                acc.append({'bufferView': por(struct.pack('<%dH' % len(I), *I), 34963), 'componentType': 5123, 'count': len(I), 'type': 'SCALAR'})
                malhas.append({'name': j, 'primitives': [{'attributes': {'POSITION': base, 'NORMAL': base + 1, 'COLOR_0': base + 2}, 'indices': base + 3, 'material': 0}]}); no['mesh'] = len(malhas) - 1; tri += len(I) // 3
            nos.append(no)
        for i, j in enumerate(nomes):
            pai = self.juntas[j][0]
            if pai: nos[nomes.index(pai)].setdefault('children', []).append(i)
        while len(dados) % 4: dados.append(0)
        g = json.dumps({'asset': {'version': '2.0', 'generator': 'gerar_stands.py'}, 'scene': 0, 'scenes': [{'nodes': [i for i, j in enumerate(nomes) if not self.juntas[j][0]]}], 'nodes': nos, 'meshes': malhas,
                        'materials': [{'name': 'stand', 'pbrMetallicRoughness': {'roughnessFactor': .45, 'metallicFactor': .1}}], 'accessors': acc, 'bufferViews': views, 'buffers': [{'byteLength': len(dados)}]}, separators=(',', ':')).encode()
        g += b' ' * (-len(g) % 4)
        open(saida, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(g) + len(dados)) + struct.pack('<I4s', len(g), b'JSON') + g + struct.pack('<I4s', len(dados), b'BIN\0') + dados)
        print(saida, tri, 'triângulos')
