#!/usr/bin/env python3
"""Pirata/marinheiro do REMASTER (peças rígidas do Blender) → corpo animado do Mine Piece (16/12/2026).

Uso: python3 tools/mine_piece/montar_remaster_humanoide.py <remaster.glb> <rig.glb> <saida.glb> [altura_alvo_do_rig] [sem-sabre]

Entrada: GLB do remaster (hierarquia Quadril → Tronco → Braço/Antebraço/Mão, Cabeça…, Coxa → Canela → Pé; T-pose; sem esqueleto).
Rig: um GLB já animado (87 clipes) com os nós body/head/torso/right_arm/left_arm/right_leg/left_leg/itemMainHand/itemOffHand (`rig_humanoide_*.glb`).
O que faz: (1) assa em cada PARTE do rig toda a geometria da peça correspondente (head, torso, braços, pernas, hips→body), agrupada por material
(poucas superfícies em vez de ~200 malhas); (2) abaixa os braços da T-pose (±90° em Z) já nos vértices; (3) move os pivôs do rig para os do remaster e desloca
as trilhas de translação pela diferença, como `montar_piratas_referencia.py`; (4) acerta a mão do sabre; (5) poda o que ficou sem uso.
Lado: +X do rig é `right_*` (nome do Mine Piece); no remaster +X é o `.L`. O mapeamento é pela POSIÇÃO, para os clipes baterem. O sabre fica na mão +X.
Sem numpy: só struct. Um GLB de entrada, um de saída; o rig não é alterado.
"""
import copy, json, math, struct, sys
from pathlib import Path

PARTES = ('head', 'torso', 'right_arm', 'left_arm', 'right_leg', 'left_leg')


# ---------------------------------------------------------------- GLB
def ler(path):
    d = Path(path).read_bytes()
    jl = struct.unpack_from('<I', d, 12)[0]
    doc = json.loads(d[20:20 + jl])
    pos = 20 + jl
    bl = struct.unpack_from('<I', d, pos)[0]
    return doc, bytearray(d[pos + 8:pos + 8 + bl])


def escrever(path, doc, buf):
    buf.extend(b'\0' * (-len(buf) % 4))
    doc['buffers'] = [{'byteLength': len(buf)}]
    raw = json.dumps(doc, ensure_ascii=False, separators=(',', ':')).encode()
    raw += b' ' * (-len(raw) % 4)
    total = 12 + 8 + len(raw) + 8 + len(buf)
    Path(path).write_bytes(struct.pack('<4sII', b'glTF', 2, total) + struct.pack('<I4s', len(raw), b'JSON') + raw
                           + struct.pack('<I4s', len(buf), b'BIN\0') + buf)


def le_acessor(doc, buf, i):
    a = doc['accessors'][i]
    v = doc['bufferViews'][a['bufferView']]
    n = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[a['type']]
    fmt = {5126: 'f', 5123: 'H', 5125: 'I', 5121: 'B'}[a['componentType']]
    tam = struct.calcsize('<' + fmt) * n
    passo = v.get('byteStride', tam)
    ini = v.get('byteOffset', 0) + a.get('byteOffset', 0)
    return [struct.unpack_from('<' + fmt * n, buf, ini + k * passo) for k in range(a['count'])]


# ---------------------------------------------------------------- matrizes 4×4 (listas de linhas)
def mul(a, b):
    return [[sum(a[i][k] * b[k][j] for k in range(4)) for j in range(4)] for i in range(4)]


def id4():
    return [[1.0 if i == j else 0.0 for j in range(4)] for i in range(4)]


def tr(t):
    m = id4()
    m[0][3], m[1][3], m[2][3] = t
    return m


def esc(s):
    m = id4()
    m[0][0] = m[1][1] = m[2][2] = s
    return m


def rot_z(ang):
    c, s = math.cos(ang), math.sin(ang)
    m = id4()
    m[0][0], m[0][1], m[1][0], m[1][1] = c, -s, s, c
    return m


def de_no(n):
    m = id4()
    if 'matrix' in n:
        v = n['matrix']
        return [[v[c * 4 + r] for c in range(4)] for r in range(4)]
    if 'scale' in n:
        m = mul(esc(1.0), m)
        for i in range(3):
            m[i][i] = n['scale'][i]
    if 'rotation' in n:
        x, y, z, w = n['rotation']
        r = [[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w), 0],
             [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w), 0],
             [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y), 0], [0, 0, 0, 1]]
        m = mul(r, m)
    if 'translation' in n:
        m = mul(tr(n['translation']), m)
    return m


def ponto(m, p):
    return tuple(m[i][0] * p[0] + m[i][1] * p[1] + m[i][2] * p[2] + m[i][3] for i in range(3))


def det3(m):
    return (m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) - m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0])
            + m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]))


def normal(m, n):
    # inversa-transposta de 3×3 (cofatores / det): serve para escala não uniforme
    a = [[m[i][j] for j in range(3)] for i in range(3)]
    d = det3(a) or 1.0
    cof = [[0.0] * 3 for _ in range(3)]
    for i in range(3):
        for j in range(3):
            r = [x for x in range(3) if x != i]
            c = [x for x in range(3) if x != j]
            cof[i][j] = ((-1) ** (i + j)) * (a[r[0]][c[0]] * a[r[1]][c[1]] - a[r[0]][c[1]] * a[r[1]][c[0]]) / d
    v = tuple(sum(cof[i][j] * n[j] for j in range(3)) for i in range(3))
    l = math.sqrt(sum(x * x for x in v)) or 1.0
    return tuple(x / l for x in v)


# ---------------------------------------------------------------- remaster
# O remaster olha para +Z; o jogo (e o rig Mine Piece) olha para −Z e tem o lado direito em +X. Gira o conjunto 180° em Y ao ler (navio: GIRAR_Y = 0).
GIRAR_Y = math.pi


def rot_y(ang):
    c, s = math.cos(ang), math.sin(ang)
    m = id4()
    m[0][0], m[0][2], m[2][0], m[2][2] = c, s, -s, c
    return m


def mundos(doc):
    N = doc['nodes']
    pai = {}
    for i, n in enumerate(N):
        for c in n.get('children', []):
            pai[c] = i
    cache = {}

    def mundo(i):
        if i not in cache:
            m = de_no(N[i])
            cache[i] = mul(mundo(pai[i]), m) if i in pai else mul(rot_y(GIRAR_Y), m)
        return cache[i]
    return pai, mundo


def _cadeia(pai, i):
    yield i
    while i in pai:
        i = pai[i]
        yield i


def classificar(doc, pai, i):
    """Parte do rig a que a malha-nó `i` pertence, pelos pivôs-ancestrais e pelo lado (+X = right_*)."""
    N = doc['nodes']
    for j in _cadeia(pai, i):          # a própria peça conta: no lote do mercado o pivô tem malha
        nome = N[j].get('name', '')
        base = nome.split('.')[0]
        if base == 'Cabeça':
            return 'head', j
        if base in ('Braço', 'Coxa'):
            return base, j
        if base == 'Tronco':
            return 'torso', j
    return 'body', None


def main(remaster, rig, saida, altura_rig=None, com_sabre=True, abertura=0.0, ombro=0.0):      # abertura: rad que os braços ficam afastados do corpo (casaco largo); ombro: quanto o ombro sai para o lado (barriga)
    R, rbuf = ler(remaster)
    B, bbuf = ler(rig)
    pai, mundo = mundos(R)
    N, BN = R['nodes'], B['nodes']
    nomes = {n.get('name'): i for i, n in enumerate(BN)}
    # altura do remaster: y mínimo e máximo dos 8 cantos de cada malha, no mundo
    ys = []
    for i, n in enumerate(N):
        if 'mesh' not in n or any(N[j].get('name', '').startswith('Expositor') for j in _cadeia(pai, i)):
            continue
        m = mundo(i)
        for prim in R['meshes'][n['mesh']]['primitives']:
            a = R['accessors'][prim['attributes']['POSITION']]
            for cx in (a['min'][0], a['max'][0]):
                for cy in (a['min'][1], a['max'][1]):
                    for cz in (a['min'][2], a['max'][2]):
                        ys.append(ponto(m, (cx, cy, cz))[1])
    h_remaster = max(ys) - min(ys)
    k = float(altura_rig) / h_remaster if altura_rig else 2.45 / h_remaster
    corpo = BN[nomes['body']]['translation']
    # os bandos do Codex chamam a coxa de "Perna 1"/"Perna -1"; braços além do primeiro par (Hatchan) ficam no tronco
    for n in N:
        nome = n.get('name', '')
        if nome.startswith('Perna '):
            n['name'] = 'Coxa'
        elif nome.startswith(('Braço.D', 'Braço.E')) and nome.split('.')[1][1:] not in ('', '1'):
            n['name'] = 'Extra'
    # o lote do mercado (17/12) usa "Torso", "Manga D/E", "Coxa D/E"
    for n in N:
        partes = n.get('name', '').split(' ')
        if n.get('name') == 'Torso':
            n['name'] = 'Tronco'
        elif len(partes) == 2 and partes[1].split('.')[0] in ('D', 'E', '1', '-1') and partes[0] in ('Manga', 'Braço', 'Coxa', 'Antebraço', 'Mão'):
            n['name'] = 'Braço' if partes[0] == 'Manga' else partes[0]

    def do_balcao(i):                  # o "Expositor" do lojista não é corpo: o NPC anda, o balcão não iria junto
        while i is not None:
            if N[i].get('name', '').startswith('Expositor'):
                return True
            i = pai.get(i)
        return False
    # pivôs do remaster (mundo) por parte do rig
    def mundo_de(nome, lado=None):
        for i, n in enumerate(N):
            if n.get('name', '').split('.')[0] == nome and (lado is None or (mundo(i)[0][3] > 0) == (lado > 0)):
                return i
        raise ValueError('pivô ausente: %s' % nome)
    pivo_i = {'head': mundo_de('Cabeça'), 'torso': mundo_de('Tronco'),
              'right_arm': mundo_de('Braço', +1), 'left_arm': mundo_de('Braço', -1),
              'right_leg': mundo_de('Coxa', +1), 'left_leg': mundo_de('Coxa', -1)}
    pivo = {p: tuple(c * k for c in (mundo(i)[0][3], mundo(i)[1][3], mundo(i)[2][3])) for p, i in pivo_i.items()}

    def parte_de(i):
        p, j = classificar(R, pai, i)
        if p in ('Braço', 'Coxa'):
            lado = mundo(j)[0][3] > 0
            return ('right_' if lado else 'left_') + ('arm' if p == 'Braço' else 'leg')
        return p
    # matriz final de cada malha-nó: mundo × k, menos o pivô da parte; braços descem da T-pose
    def matriz(i, parte):
        m = mul(esc(k), mundo(i))
        origem = pivo.get(parte, tuple(corpo))
        m = mul(tr((-origem[0], -origem[1], -origem[2])), m)
        if parte == 'right_arm':
            m = mul(rot_z(-math.pi / 2 + abertura), m)
        elif parte == 'left_arm':
            m = mul(rot_z(math.pi / 2 - abertura), m)
        return m
    # junta por (parte, material)
    grupos = {}
    mao = {'right_arm': [1e9, -1e9, 1e9, -1e9, 1e9, -1e9], 'left_arm': [1e9, -1e9, 1e9, -1e9, 1e9, -1e9]}
    for i, n in enumerate(N):
        if 'mesh' not in n or do_balcao(i):
            continue
        parte = parte_de(i)
        m = matriz(i, parte)
        inv = det3(m) < 0
        eh_mao = N[pai[i]].get('name', '').startswith('Mão') if i in pai else False
        for prim in R['meshes'][n['mesh']]['primitives']:
            pos = le_acessor(R, rbuf, prim['attributes']['POSITION'])
            nor = le_acessor(R, rbuf, prim['attributes']['NORMAL'])
            idx = [t[0] for t in le_acessor(R, rbuf, prim['indices'])]
            g = grupos.setdefault((parte, prim.get('material', 0)), {'p': [], 'n': [], 'i': []})
            base = len(g['p'])
            P = [ponto(m, p) for p in pos]
            g['p'].extend(P)
            g['n'].extend(normal(m, q) for q in nor)
            for t in range(0, len(idx), 3):
                a, b, c = idx[t:t + 3]
                g['i'].extend((base + a, base + c, base + b) if inv else (base + a, base + b, base + c))
            if eh_mao and parte in mao:
                for p in P:
                    for e in range(3):
                        mao[parte][e * 2] = min(mao[parte][e * 2], p[e])
                        mao[parte][e * 2 + 1] = max(mao[parte][e * 2 + 1], p[e])
    # ---------- saída: parte do rig + geometria nova
    D = copy.deepcopy(B)
    out = bytearray(bbuf)
    # retira a geometria antiga (fica só o sabre, que os piratas e marinheiros levam; o trio de personagens nomeados vai SEM arma baked: `sem-sabre`)
    for n in D['nodes']:
        if n.get('children'):
            n['children'] = [c for c in n['children'] if not D['nodes'][c].get('name', '').startswith('PirataRef_') or (com_sabre and D['nodes'][c]['name'] == 'PirataRef_sabre')]
        if n.get('name') in PARTES or n.get('name') == 'body':
            n.pop('mesh', None)
    # materiais do remaster entram no fim
    mat_off = len(D.get('materials', []))
    D.setdefault('materials', []).extend(copy.deepcopy(R.get('materials', [])))
    ext = set(D.get('extensionsUsed', [])) | set(R.get('extensionsUsed', []))
    if ext:
        D['extensionsUsed'] = sorted(ext)

    def novo_acessor(valores, tipo, comp, n):
        dados = b''.join(struct.pack('<' + ('f' if comp == 5126 else 'I') * n, *v) if n > 1 else struct.pack('<' + ('f' if comp == 5126 else 'I'), v) for v in valores)
        out.extend(b'\0' * (-len(out) % 4))
        ini = len(out)
        out.extend(dados)
        D['bufferViews'].append({'buffer': 0, 'byteOffset': ini, 'byteLength': len(dados)})
        a = {'bufferView': len(D['bufferViews']) - 1, 'componentType': comp, 'count': len(valores), 'type': tipo}
        if tipo == 'VEC3' and comp == 5126:
            a['min'] = [min(v[e] for v in valores) for e in range(3)]
            a['max'] = [max(v[e] for v in valores) for e in range(3)]
        D['accessors'].append(a)
        return len(D['accessors']) - 1
    contagem = {}
    for (parte, mat), g in sorted(grupos.items(), key=lambda kv: (kv[0][0], kv[0][1])):
        ia = novo_acessor(g['i'], 'SCALAR', 5125, 1)
        pa = novo_acessor(g['p'], 'VEC3', 5126, 3)
        na = novo_acessor(g['n'], 'VEC3', 5126, 3)
        D['meshes'].append({'name': 'Remaster_%s_%d' % (parte, mat), 'primitives': [{'attributes': {'POSITION': pa, 'NORMAL': na}, 'indices': ia, 'material': mat + mat_off}]})
        no = {'name': 'Remaster_%s__%d' % (parte, contagem.get(parte, 0)), 'mesh': len(D['meshes']) - 1}
        contagem[parte] = contagem.get(parte, 0) + 1
        D['nodes'].append(no)
        alvo = nomes['body'] if parte == 'body' else nomes[parte]
        D['nodes'][alvo].setdefault('children', []).append(len(D['nodes']) - 1)
    # pivôs novos + trilhas de translação deslocadas pela diferença
    deslocamento = {}
    for p in PARTES:
        i = nomes[p]
        antigo = D['nodes'][i].get('translation', [0.0, 0.0, 0.0])
        novo = [pivo[p][e] - corpo[e] for e in range(3)]
        if p in ('right_arm', 'left_arm'):
            novo[0] += math.copysign(ombro, novo[0])
        deslocamento[i] = [novo[e] - antigo[e] for e in range(3)]
        D['nodes'][i]['translation'] = novo
    cache = {}
    for anim in D.get('animations', []):
        for canal in anim['channels']:
            alvo = canal['target']
            if alvo['path'] != 'translation' or alvo['node'] not in deslocamento:
                continue
            amostra = anim['samplers'][canal['sampler']]
            chave = (amostra['output'], alvo['node'])
            if chave not in cache:
                vals = le_acessor(D, out, amostra['output'])
                d = deslocamento[alvo['node']]
                cache[chave] = novo_acessor([tuple(v[e] + d[e] for e in range(3)) for v in vals], 'VEC3', 5126, 3)
            amostra['output'] = cache[chave]
    # mãos: onde fica a empunhadura (centro da caixa da mão, no espaço do braço)
    for lado, item in (('right_arm', 'itemMainHand'), ('left_arm', 'itemOffHand')):
        c = mao[lado]
        if c[0] < 1e8:
            D['nodes'][nomes[item]]['translation'] = [(c[0] + c[1]) / 2, (c[2] + c[3]) / 2, (c[4] + c[5]) / 2]
    out = podar(D, out)
    escrever(saida, D, out)
    print('Gerado', saida, '| k=%.3f | partes=%d | superfícies=%d | clipes=%d | altura remaster %.3f m' % (k, len(contagem), len(grupos), len(D['animations']), h_remaster))
    return D


def _textura_indices(obj, achados):
    if isinstance(obj, dict):
        for k, v in obj.items():
            if k.endswith('Texture') and isinstance(v, dict) and 'index' in v:
                achados.add(v['index'])
            else:
                _textura_indices(v, achados)
    elif isinstance(obj, list):
        for v in obj:
            _textura_indices(v, achados)


def _recolocar_texturas(obj, mapa):
    if isinstance(obj, dict):
        for k, v in obj.items():
            if k.endswith('Texture') and isinstance(v, dict) and 'index' in v:
                v['index'] = mapa[v['index']]
            else:
                _recolocar_texturas(v, mapa)
    elif isinstance(obj, list):
        for v in obj:
            _recolocar_texturas(v, mapa)


def podar(D, buf):
    """Remove o que nada usa (malhas antigas, acessores, views, materiais) e recompacta o buffer. Devolve o buffer novo."""
    malhas = sorted({n['mesh'] for n in D['nodes'] if 'mesh' in n})
    mm = {a: b for b, a in enumerate(malhas)}
    mats = set()
    acs = set()
    for m in malhas:
        for prim in D['meshes'][m]['primitives']:
            acs.update(prim['attributes'].values())
            if 'indices' in prim:
                acs.add(prim['indices'])
            if 'material' in prim:
                mats.add(prim['material'])
    for an in D.get('animations', []):
        for sm in an['samplers']:
            acs.add(sm['input'])
            acs.add(sm['output'])
    mats = sorted(mats)
    tex = set()
    for m in mats:
        _textura_indices(D['materials'][m], tex)
    tex = sorted(tex)
    imgs = sorted({D['textures'][t]['source'] for t in tex if 'source' in D['textures'][t]})
    acs = sorted(acs)
    views = sorted({D['accessors'][a]['bufferView'] for a in acs if 'bufferView' in D['accessors'][a]}
                   | {D['images'][i]['bufferView'] for i in imgs if 'bufferView' in D['images'][i]})
    novo = bytearray()
    vm = {}
    for v in views:
        bv = D['bufferViews'][v]
        novo.extend(b'\0' * (-len(novo) % 4))
        ini = len(novo)
        novo.extend(buf[bv.get('byteOffset', 0):bv.get('byteOffset', 0) + bv['byteLength']])
        nb = dict(bv)
        nb['byteOffset'] = ini
        nb['buffer'] = 0
        vm[v] = nb
    am = {a: i for i, a in enumerate(acs)}
    nac = []
    for a in acs:
        x = dict(D['accessors'][a])
        if 'bufferView' in x:
            x['bufferView'] = views.index(x['bufferView'])
        nac.append(x)
    tm = {t: i for i, t in enumerate(tex)}
    im = {i: k for k, i in enumerate(imgs)}
    ntex = []
    for t in tex:
        x = dict(D['textures'][t])
        if 'source' in x:
            x['source'] = im[x['source']]
        ntex.append(x)
    nimg = []
    for i in imgs:
        x = dict(D['images'][i])
        if 'bufferView' in x:
            x['bufferView'] = views.index(x['bufferView'])
        nimg.append(x)
    matm = {m: i for i, m in enumerate(mats)}
    nmats = [copy.deepcopy(D['materials'][m]) for m in mats]
    for m in nmats:
        _recolocar_texturas(m, tm)
    nmal = []
    for m in malhas:
        x = copy.deepcopy(D['meshes'][m])
        for prim in x['primitives']:
            prim['attributes'] = {k: am[v] for k, v in prim['attributes'].items()}
            if 'indices' in prim:
                prim['indices'] = am[prim['indices']]
            if 'material' in prim:
                prim['material'] = matm[prim['material']]
        nmal.append(x)
    for n in D['nodes']:
        if 'mesh' in n:
            n['mesh'] = mm[n['mesh']]
    for an in D.get('animations', []):
        for sm in an['samplers']:
            sm['input'] = am[sm['input']]
            sm['output'] = am[sm['output']]
    D['bufferViews'] = [vm[v] for v in views]
    D['accessors'] = nac
    D['materials'] = nmats
    D['meshes'] = nmal
    if ntex:
        D['textures'] = ntex
        D['images'] = nimg
    else:
        D.pop('textures', None)
        D.pop('images', None)
        D.pop('samplers', None)
    return novo


if __name__ == '__main__':
    if len(sys.argv) < 4:
        raise SystemExit(__doc__)
    main(sys.argv[1], sys.argv[2], sys.argv[3], float(sys.argv[4]) if len(sys.argv) > 4 else None, 'sem-sabre' not in sys.argv[5:])
