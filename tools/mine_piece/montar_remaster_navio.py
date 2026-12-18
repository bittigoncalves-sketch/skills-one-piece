#!/usr/bin/env python3
"""Navio base do REMASTER (1936 nós, 1893 malhas rígidas) → modelo do jogo (16/12/2026).

Uso: python3 tools/mine_piece/montar_remaster_navio.py <navio_base.glb> <saida.glb> <saida.perfil_navio.json>

O que faz: (1) orienta o navio como o jogo espera (proa em −Z, popa/leme em +Z, quilha em y=0, centro do casco em x=z=0); (2) funde as 1893 malhas em UMA
superfície por material (≈27 em vez de 1893 draw calls) no nó `Blocos`; (3) monta o nó `Colisao` só com as peças estruturais (casco, laterais, proa, cabine —
sem velame, mastros, ornamentos e carga do porão), que é o que o convés andável (`ConvesDoNavio`) e o casco usam; (4) escreve o perfil de navegação
(`<id>.perfil_navio.json`: linha d'água, contorno do casco, convés, leme, saídas) medido da própria geometria.
Sem numpy. O GLB de entrada não é alterado.
"""
import json, math, struct, sys, collections
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import montar_remaster_humanoide as H   # ler/escrever/le_acessor/matrizes
H.GIRAR_Y = 0.0                         # o navio já está na orientação certa (proa −X → tratada abaixo)

ESTRUTURAIS = ('Estrutura', 'Lateral oposta', 'Lateral removível', 'Proa', 'Cabine')
LINHA_DAGUA_FRACAO = 0.34          # fração da altura do casco (quilha → convés) que fica sob a água
PONTO_DO_LEME_X = 4.0              # onde o timoneiro fica, no sistema do arquivo original (x ao longo do navio): à frente da cabine

# Lote "east_blue" (17/12/2026): os três galeões têm outros nomes de grupo e o convés principal no grupo `Convés`. `leme_x` = posto do timoneiro no
# sistema do arquivo (popa em +X), no convés aberto à frente da escada da cabine (conferido no corte do Codex).
_GALEAO = ('Convés', 'Castelo de popa', 'Costado de bombordo', 'Lateral removível', 'Cabine removível', 'Estrutura do porão', 'Quilha e cavernas',
           'Galeria de popa')
PADRAO = {'estruturais': ESTRUTURAIS, 'do_conves': 'Estrutura', 'do_contorno': ('Estrutura', 'Proa', 'Lateral oposta', 'Lateral removível'),
          'leme_x': PONTO_DO_LEME_X, 'ignora': ('Ornamento', 'Mesa'), 'no': 'navio_base', 'abrir_escadas': True}


def _galeao(nome, leme_x):
    return {'estruturais': _GALEAO, 'do_conves': 'Convés', 'do_contorno': ('Costado de bombordo', 'Lateral removível', 'Quilha e cavernas'),
            'leme_x': leme_x, 'ignora': ('Canhão',), 'no': nome}


CONFIG = {'galeao_naval': _galeao('galeao_naval', 8.0), 'galeao_pirata': _galeao('galeao_pirata', 8.0), 'navio_creme': _galeao('navio_creme', 2.5)}


# Going Merry (18/12/2026): a proa dele aponta para +X (os outros, para −X), então gira meia volta antes de tudo. O carneiro fica fora da colisão.
CONFIG['going_merry'] = {'estruturais': ('Estrutura', 'Lateral oposta', 'Lateral removível', 'Cabine'), 'do_conves': 'Estrutura',
                         'do_contorno': ('Estrutura', 'Lateral oposta', 'Lateral removível'), 'leme_x': 7.0, 'ignora': (), 'no': 'going_merry', 'girar': True}


def caminho_sem_peca(caminho):
    return caminho.rsplit('/', 1)[0]


def caminho_final(caminho):
    return caminho.rsplit('/', 1)[-1]


def grupo_de(pai, N, i):
    j = i
    while j in pai and pai[j] in pai:
        j = pai[j]
    return N[j].get('name', '')


def caminho_de(pai, N, i):
    out = [N[i].get('name', '')]
    while i in pai:
        i = pai[i]
        out.append(N[i].get('name', ''))
    return '/'.join(reversed(out))


# VÃOS DAS ESCADAS (18/12/2026, "ao descer nas escadas o personagem ficou preso"): o vão do convés tinha 0,9 m e a cápsula do jogador tem 1,0 m de
# largura e 2,19 m de altura. Sobre cada degrau abre-se o espaço livre abaixo, cortando as tábuas e vigas (que são caixas alinhadas) no visual E na colisão.
LARGURA_DO_VAO = 1.3
ALTURA_DO_VAO = 2.9


def limites(P):
    return [(min(p[k] for p in P), max(p[k] for p in P)) for k in range(3)]


def subtrair(caixa, vao):
    """caixa menos vão, em até 6 caixas."""
    if any(caixa[k][1] <= vao[k][0] + 1e-4 or caixa[k][0] >= vao[k][1] - 1e-4 for k in range(3)):
        return [caixa]
    resto, sobras = list(caixa), []
    for k in range(3):
        a, b = resto[k]
        if a < vao[k][0] - 1e-4:
            sobras.append(resto[:k] + [(a, vao[k][0])] + resto[k + 1:])
            a = vao[k][0]
        if b > vao[k][1] + 1e-4:
            sobras.append(resto[:k] + [(vao[k][1], b)] + resto[k + 1:])
            b = vao[k][1]
        resto[k] = (a, b)
    return sobras


def malha_de_caixa(c):
    pos, nrm, idx = [], [], []
    for eixo in range(3):
        u, v = (eixo + 1) % 3, (eixo + 2) % 3
        for lado, sinal in ((0, -1.0), (1, 1.0)):
            base = len(pos)
            for iu, iv in ((0, 0), (1, 0), (1, 1), (0, 1)):
                p = [0.0, 0.0, 0.0]
                p[eixo], p[u], p[v] = c[eixo][lado], c[u][iu], c[v][iv]
                q = [0.0, 0.0, 0.0]
                q[eixo] = sinal
                pos.append(tuple(p))
                nrm.append(tuple(q))
            ordem = (0, 1, 2, 0, 2, 3) if sinal > 0 else (0, 2, 1, 0, 3, 2)
            idx.extend(base + i for i in ordem)
    return pos, nrm, idx


INCLINACAO_DA_RAMPA = 44.0       # graus; acima de 45 o jogador não sobe (floor_max_angle)


def rampas(pecas):
    """Uma cunha lisa por escada no lugar da colisão dos degraus (nas quinas a cápsula travava). Os degraus continuam desenhados."""
    escadas = collections.OrderedDict()
    for mat, g, caminho, pos, _, _ in pecas:
        if caminho_final(caminho).startswith('Degrau'):
            x, y, z = limites(pos)
            escadas.setdefault((g, round(z[0], 1)), []).append((mat, g, caminho, x, y, z))
    saida, topos = [], set()
    for (g, _), degraus in escadas.items():
        degraus.sort(key=lambda d: d[4][1])
        alto, segundo = degraus[-1], degraus[-2]
        passo = alto[4][1] - segundo[4][1]
        piso = degraus[0][4][1] - passo
        x1, y1 = alto[3][0], alto[4][1]
        x0 = x1 - max(x1 - (degraus[0][3][0] - (degraus[1][3][0] - degraus[0][3][0])), (y1 - piso) / math.tan(math.radians(INCLINACAO_DA_RAMPA)))
        z0, z1 = alto[5]
        cantos = [(x0, piso, z0), (x1, y1, z0), (x1, piso, z0), (x0, piso, z1), (x1, y1, z1), (x1, piso, z1)]
        centro = [sum(c[k] for c in cantos) / 6 for k in range(3)]
        pos, nrm, idx = [], [], []
        for tri in ((0, 1, 4), (0, 4, 3), (1, 2, 5), (1, 5, 4), (0, 3, 5), (0, 5, 2), (0, 2, 1), (3, 4, 5)):
            a, b, c = (cantos[i] for i in tri)
            u, v = [b[k] - a[k] for k in range(3)], [c[k] - a[k] for k in range(3)]
            q = (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
            if sum(q[k] * (a[k] - centro[k]) for k in range(3)) < 0:
                b, c, q = c, b, tuple(-t for t in q)
            n = math.sqrt(sum(t * t for t in q))
            idx.extend(range(len(pos), len(pos) + 3))
            pos.extend((a, b, c))
            nrm.extend([tuple(t / n for t in q)] * 3)
        saida.append((alto[0], g, alto[1] + '/rampa', pos, nrm, idx))
        topos.add(alto[2])
    return saida, topos


def abrir_escadas(pecas):
    """(peças do visual, peças da colisão) com o vão aberto sobre cada degrau. Só mexe em caixas alinhadas (com chanfro de até 2 cm). A colisão é cortada em
    tudo; o visual só nas tábuas e vigas deitadas (porta, pilar e antepara continuam aparecendo, o jogador só não esbarra neles)."""
    vaos = []
    for _, _, caminho, pos, _, _ in pecas:
        nome = caminho_final(caminho)
        if nome.startswith('Degrau'):
            x, y, z = limites(pos)
            cz = (z[0] + z[1]) * 0.5
            vaos.append([(x[0] - 1.2, x[1] + 0.15),           # todas descem para o −X do arquivo: o vão passa do último degrau pelo raio do corpo
(y[1] + 0.06, y[1] + ALTURA_DO_VAO), (cz - LARGURA_DO_VAO / 2, cz + LARGURA_DO_VAO / 2)])
    cunhas, topos = rampas(pecas)
    saida, colisao, cortadas = [], list(cunhas), 0
    for mat, g, caminho, pos, nrm, idx in pecas:
        nome = caminho_final(caminho)
        lim = limites(pos)
        caixa_reta = all(min(abs(p[k] - lim[k][0]), abs(p[k] - lim[k][1])) < 0.02 for p in pos for k in range(3))
        original = (mat, g, caminho, pos, nrm, idx)
        junto = nome.startswith('Viga') or (nome.startswith(('Longarina', 'Junto à escada')) and any(subtrair(lim, v) != [lim] for v in vaos))     # vigas: o porão ficava 4 cm baixo
        caixas = [lim]
        if caixa_reta and not nome.startswith('Degrau'):
            for vao in vaos:
                caixas = [r for c in caixas for r in subtrair(c, vao)]
        if junto or (nome.startswith('Degrau') and caminho not in topos):
            saida.append(original)
            continue
        if caixas == [lim]:
            saida.append(original)
            colisao.append(original)
            continue
        cortadas += 1
        novas = [(mat, g, caminho) + malha_de_caixa(c) for c in caixas]
        colisao.extend(novas)
        saida.extend(novas if lim[1][1] - lim[1][0] < 0.3 else [original])
    print('escadas: %d degraus, %d peças cortadas' % (len(vaos), cortadas))
    return saida, colisao


def main(entrada, saida, perfil_saida):
    cfg = CONFIG.get(Path(entrada).stem, PADRAO)
    doc, buf = H.ler(entrada)
    N = doc['nodes']
    pai, mundo = H.mundos(doc)

    # 1) geometria no mundo do arquivo (Y para cima, navio ao longo de X, popa em +X)
    pecas = []          # (material, grupo, caminho, [pos], [nrm], [idx])
    xmin = zmin = ymin = 1e18
    xmax = zmax = ymax = -1e18
    for i, n in enumerate(N):
        if 'mesh' not in n:
            continue
        m = mundo(i)
        grupo = grupo_de(pai, N, i)
        caminho = caminho_de(pai, N, i)
        for pr in doc['meshes'][n['mesh']]['primitives']:
            pos = [H.ponto(m, p) for p in H.le_acessor(doc, buf, pr['attributes']['POSITION'])]
            nrm = [H.normal(m, q) for q in H.le_acessor(doc, buf, pr['attributes']['NORMAL'])] if 'NORMAL' in pr['attributes'] else None
            idx = [v[0] for v in H.le_acessor(doc, buf, pr['indices'])]
            if nrm is None:
                nrm = [(0.0, 1.0, 0.0)] * len(pos)
            if cfg.get('girar'):
                pos = [(-p[0], p[1], -p[2]) for p in pos]
                nrm = [(-q[0], q[1], -q[2]) for q in nrm]
            pecas.append((pr.get('material', 0), grupo, caminho, pos, nrm, idx))
            for p in pos:
                xmin, xmax = min(xmin, p[0]), max(xmax, p[0])
                ymin, ymax = min(ymin, p[1]), max(ymax, p[1])
                zmin, zmax = min(zmin, p[2]), max(zmax, p[2])
    solidas = pecas
    if cfg.get('abrir_escadas'):
        pecas, solidas = abrir_escadas(pecas)
    # 2) o casco (sem mastros/velame/proa-ornamento fora do casco) define o centro em X
    casco_x = [p[0] for (_, g, _, pos, _, _) in pecas if g in cfg['estruturais'] for p in pos]
    cx = (min(casco_x) + max(casco_x)) * 0.5
    cz = 0.0
    print('casco x %.2f..%.2f  y %.2f..%.2f  z %.2f..%.2f' % (min(casco_x), max(casco_x), ymin, ymax, zmin, zmax))

    def novo(p):          # arquivo (x ao longo, z de lado) → jogo: x' = −z, z' = x − cx (popa +Z, proa −Z), y igual
        return (-(p[2] - cz), p[1], p[0] - cx)

    def novo_n(q):
        return (-q[2], q[1], q[0])

    # 3) funde por material
    por_mat = collections.OrderedDict()
    colisao = ([], [])
    for mat, g, caminho, pos, nrm, idx in pecas:
        P = [novo(p) for p in pos]
        Nn = [novo_n(q) for q in nrm]
        d = por_mat.setdefault(mat, ([], [], []))
        base = len(d[0])
        d[0].extend(P)
        d[1].extend(Nn)
        d[2].extend(i + base for i in idx)
    for mat, g, caminho, pos, nrm, idx in solidas:
        P = [novo(p) for p in pos]
        if g in cfg['estruturais'] and not any(t in caminho_sem_peca(caminho) for t in cfg['ignora']):
            b = len(colisao[0])
            colisao[0].extend(P)
            colisao[1].extend(i + b for i in idx)

    # 4) escreve o GLB: materiais do remaster, nós raiz/Blocos/Colisao
    out = bytearray()
    views, accs = [], []

    def acessor(valores, tipo, comp):
        out.extend(b'\0' * (-len(out) % 4))
        ini = len(out)
        n_comp = {'SCALAR': 1, 'VEC3': 3}[tipo]
        fmt = '<' + ('f' if comp == 5126 else 'I') * n_comp
        for v in valores:
            out.extend(struct.pack(fmt, *(v if isinstance(v, tuple) else (v,))))
        views.append({'buffer': 0, 'byteOffset': ini, 'byteLength': len(out) - ini})
        a = {'bufferView': len(views) - 1, 'componentType': comp, 'count': len(valores), 'type': tipo}
        if tipo == 'VEC3' and comp == 5126:
            a['min'] = [min(v[k] for v in valores) for k in range(3)]
            a['max'] = [max(v[k] for v in valores) for k in range(3)]
        accs.append(a)
        return len(accs) - 1

    prims = []
    tri_visual = 0
    for mat, (P, Nn, I) in por_mat.items():
        prims.append({'attributes': {'POSITION': acessor(P, 'VEC3', 5126), 'NORMAL': acessor(Nn, 'VEC3', 5126)},
                      'indices': acessor(I, 'SCALAR', 5125), 'material': mat})
        tri_visual += len(I) // 3
    mesh_col = {'name': 'Colisao', 'primitives': [{'attributes': {'POSITION': acessor(colisao[0], 'VEC3', 5126)},
                                                    'indices': acessor(colisao[1], 'SCALAR', 5125)}]}
    tri_col = len(colisao[1]) // 3
    nov = {
        'asset': {'version': '2.0', 'generator': 'skills-one-piece/montar_remaster_navio'},
        'scene': 0, 'scenes': [{'nodes': [0]}],
        'nodes': [{'name': cfg['no'], 'children': [1, 2]}, {'name': 'Blocos', 'mesh': 0}, {'name': 'Colisao', 'mesh': 1}],
        'meshes': [{'name': 'Blocos', 'primitives': prims}, mesh_col],
        'materials': doc['materials'], 'accessors': accs, 'bufferViews': views,
    }
    if doc.get('extensionsUsed'):
        nov['extensionsUsed'] = doc['extensionsUsed']
    # remove o que os materiais não usam (texturas não existem no remaster)
    H.escrever(saida, nov, out)

    # 5) medidas do perfil (no sistema novo)
    todos = [novo(p) for (_, _, _, pos, _, _) in pecas for p in pos]
    bx = [min(p[0] for p in todos), max(p[0] for p in todos)]
    by = [min(p[1] for p in todos), max(p[1] for p in todos)]
    bz = [min(p[2] for p in todos), max(p[2] for p in todos)]
    # convés: o nível com mais área voltada para cima na Estrutura entre 40% e 100% da altura do casco
    area = collections.Counter()
    est_y = [p[1] for (_, g, _, pos, _, _) in pecas if g == cfg['do_conves'] for p in pos]
    topo_casco = max(est_y)
    for mat, g, caminho, pos, nrm, idx in pecas:
        if g != cfg['do_conves']:
            continue
        for k in range(0, len(idx), 3):
            a, b, c = (pos[idx[k]], pos[idx[k + 1]], pos[idx[k + 2]])
            u = (b[0] - a[0], b[1] - a[1], b[2] - a[2]); v = (c[0] - a[0], c[1] - a[1], c[2] - a[2])
            ny = u[2] * v[0] - u[0] * v[2]
            if ny > 0 and a[1] > 0.4 * topo_casco:
                area[round(a[1], 1)] += ny * 0.5
    conves = max(area, key=lambda y: area[y]) if area else topo_casco
    linha = round(conves * LINHA_DAGUA_FRACAO / 0.4 * 0.4, 2)
    linha = round(max(0.5, topo_casco * LINHA_DAGUA_FRACAO), 2)
    # contorno do casco: envoltória convexa (x', z') dos vértices estruturais abaixo do convés
    pts = sorted({(round(novo(p)[0], 2), round(novo(p)[2], 2)) for (_, g, _, pos, _, _) in pecas if g in cfg['do_contorno'] for p in pos if p[1] <= conves + 0.3})

    def cruz(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    inf = []
    for p in pts:
        while len(inf) >= 2 and cruz(inf[-2], inf[-1], p) <= 0:
            inf.pop()
        inf.append(p)
    sup = []
    for p in reversed(pts):
        while len(sup) >= 2 and cruz(sup[-2], sup[-1], p) <= 0:
            sup.pop()
        sup.append(p)
    hull = inf[:-1] + sup[:-1]
    # reduz o contorno a ≤ 24 pontos (a física usa o polígono)
    while len(hull) > 24:
        k = min(range(len(hull)), key=lambda j: abs(cruz(hull[j - 1], hull[j], hull[(j + 1) % len(hull)])))
        hull.pop(k)
    leme_pos = (0.0, conves, cfg['leme_x'] - cx)
    saidas = [[-1.4, conves, leme_pos[2] - 1.6], [1.4, conves, leme_pos[2] - 1.6]]
    perfil = {'casco': [[round(x, 2), round(z, 2)] for x, z in hull], 'conves': conves, 'linha': linha,
              'leme': [round(v, 2) for v in leme_pos], 'saidas': [[round(v, 2) for v in s] for s in saidas]}
    Path(perfil_saida).write_text(json.dumps(perfil, ensure_ascii=False), encoding='utf-8')
    info = {'centro': [round((bx[0] + bx[1]) / 2, 4), round((by[0] + by[1]) / 2, 4), round((bz[0] + bz[1]) / 2, 4)],
            'tamanho': [round(bx[1] - bx[0], 4), round(by[1] - by[0], 4), round(bz[1] - bz[0], 4)],
            'triangulos': tri_visual, 'triangulos_colisao': tri_col, 'superficies': len(por_mat)}
    print(json.dumps(info), 'conves', conves, 'linha', linha, 'pts_casco', len(hull))
    print(json.dumps(info), file=open(str(saida) + '.info.json', 'w'))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2], sys.argv[3])
