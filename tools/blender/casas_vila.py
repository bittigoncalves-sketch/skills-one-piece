"""CASAS VOXEL COM INTERIOR DA VILA DA ILHA INICIAL (26/11/2026). Só caixas, oca por dentro, porta e janelas abertas.

    blender -b --python tools/blender/casas_vila.py [-- --previa]
    ou, no Blender vivo (MCP):  exec(open(".../casas_vila.py").read())

Referências do Codex em art_src/references/vila_inicial_codex/ e texturas em assets/textures/vila_inicial/ (madeira, pedra, telha, reboco, piso).
Sem a textura do Codex o material cai numa cor chapada (a mesma paleta), e rodar de novo troca sozinho.
Cada modelo sai em mapas/modelos/<id>.glb com DOIS objetos: o visual e o `Colisao` (só caixas; a loja usa SÓ ele como colisão e o esconde).
O Colisao é calculado de propósito: paredes com vãos de porta/janela, piso, laje, degraus e móveis grandes — o jogador ENTRA e anda.
Eixos: X largura, Y profundidade (a FRENTE/porta é −Y → +Z no jogo), Z acima; origem no centro da base, o chão EXTERNO em z = 0.
Medidas pensadas para o jogador de ~1,8 m: porta 1,4 × 2,4; pé-direito 2,7; degrau ≤ 0,28.
"""
import math
import os
import sys

import bpy

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")) \
    if "__file__" in globals() else "/home/gabriel-bitti/dev/skills-one-piece"
TEX = os.path.join(RAIZ, "assets", "textures", "vila_inicial")
LOJA = os.path.join(RAIZ, "mapas", "modelos")
PREVIAS = os.path.join(RAIZ, "art_src", "validation", "vila_inicial", "casas")
FONTES = os.path.join(RAIZ, "art_src", "blender", "vila_inicial")
LADO_DA_TEXTURA = 1.6

# nome -> (arquivo da textura do Codex, cor de reserva, brilho)
PALETA = {
    "madeira": ("madeira.png", (0.52, 0.34, 0.18, 1), 0.0),
    "madeira_escura": ("madeira.png", (0.32, 0.21, 0.12, 1), 0.0),
    # peças móveis (texturas do Codex, 27/11/2026): sem o arquivo, caem na cor de reserva
    "porta": ("porta_madeira.png", (0.52, 0.34, 0.18, 1), 0.0),
    "veneziana": ("veneziana.png", (0.32, 0.21, 0.12, 1), 0.0),
    "tampa_bau": ("bau_tampa.png", (0.52, 0.34, 0.18, 1), 0.0),
    "pedra": ("pedra.png", (0.55, 0.55, 0.57, 1), 0.0),
    "telha": ("telha.png", (0.66, 0.24, 0.18, 1), 0.0),
    "telha_azul": ("telha.png", (0.2, 0.34, 0.5, 1), 0.0),
    "reboco": ("reboco_claro.png", (0.9, 0.84, 0.7, 1), 0.0),
    "piso": ("piso_de_tabua.png", (0.62, 0.45, 0.27, 1), 0.0),
    "tecido": ("", (0.75, 0.18, 0.16, 1), 0.0),
    "tecido_azul": ("", (0.22, 0.36, 0.7, 1), 0.0),
    "palha": ("", (0.82, 0.7, 0.3, 1), 0.0),
    "ferro": ("", (0.22, 0.23, 0.26, 1), 0.0),
    "preto": ("", (0.05, 0.05, 0.06, 1), 0.0),
    "brasa": ("", (1.0, 0.42, 0.08, 1), 4.0),
    "lampada": ("", (1.0, 0.82, 0.4, 1), 3.0),
    "verde": ("", (0.2, 0.5, 0.22, 1), 0.0),
    "agua": ("", (0.3, 0.55, 0.75, 1), 0.0),
    # armeiro (Codex, assets/textures/polvora/): coronha, ferro, couro, papel
    "coronha": ("../polvora/madeira_coronha.png", (0.45, 0.22, 0.12, 1), 0.0),
    "ferro_escuro": ("../polvora/ferro.png", (0.2, 0.21, 0.24, 1), 0.0),
    "couro": ("../polvora/couro.png", (0.42, 0.26, 0.15, 1), 0.0),
    "papel": ("../polvora/papel.png", (0.9, 0.84, 0.68, 1), 0.0),
    "latao": ("", (0.85, 0.65, 0.2, 1), 0.0),
    "toldo_azul": ("", (0.3, 0.38, 0.55, 1), 0.0),
}

PISO = 0.3        # topo do piso interno
PE = 2.7          # pé-direito
ESP = 0.4         # espessura da parede
PORTA_L = 1.4
PORTA_A = 2.4
JANELA_A = (1.1, 2.0)   # base e topo da janela, acima do piso


def materiais():
    mats = {}
    for nome, (arq, cor, brilho) in PALETA.items():
        m = bpy.data.materials.new(nome)
        m.use_nodes = True
        nos, lig = m.node_tree.nodes, m.node_tree.links
        bsdf = next(n for n in nos if n.type == "BSDF_PRINCIPLED")
        caminho = os.path.normpath(os.path.join(TEX, arq)) if arq else ""
        if caminho and os.path.exists(caminho):
            tex = nos.new("ShaderNodeTexImage")
            tex.image = bpy.data.images.load(caminho)
            tex.image.pack()
            tex.interpolation = "Closest"
            tex.extension = "REPEAT"
            lig.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
        else:
            bsdf.inputs["Base Color"].default_value = cor
        bsdf.inputs["Roughness"].default_value = 1.0
        if brilho > 0.0:
            bsdf.inputs["Emission Color"].default_value = cor
            bsdf.inputs["Emission Strength"].default_value = brilho
        m.diffuse_color = cor
        mats[nome] = m
    return mats


class Modelo:
    def __init__(self, nome, mats):
        self.nome = nome
        self.mats = mats
        self.nomes = list(mats)
        self.verts, self.faces, self.uvs, self.indices = [], [], [], []
        self.col = []          # caixas do Colisao: (x0,x1,y0,y1,z0,z1)
        self.uv_norm = None    # (eixo_normal, eixo_u, u0, u1, eixo_v, v0, v1): nas faces perpendiculares a eixo_normal a textura aparece INTEIRA (0..1), sem repetir
        self.corte = None      # prévia "dentro": ignora tudo cuja base está a partir dessa altura (telhado e forro)
        self.portas = []       # (eixo, fixo, s0, s1, zb, zt, espessura, saida): vãos de porta; viram folhas com dobradiça (`Porta_N`)
        self.janelas = []      # idem para janelas; viram duas venezianas (`Janela_N_a/_b`)
        self.camas = []        # (x, y, z_topo, cabeca_dx, cabeca_dy) -> empty `Cama_N`
        self.cadeiras = []     # (x, y, z_assento, olhando_dx, olhando_dy) -> empty `Cadeira_N`
        self.objetos = []      # (Tipo, x, y, z): Bau, Lampiao, Lareira, Estante, Barril, Mesa -> empty `<Tipo>_N` (N conta por tipo)
        self.baus = []         # (x, y, z_boca, largura): tampa articulada `BauTampa_N`

    def bloco(self, x0, x1, y0, y1, z0, z1, mat, col=True):
        """Caixa por extremos. `col=False` = só visual (enfeite, vidro, folha de porta)."""
        if x1 - x0 < 1e-4 or y1 - y0 < 1e-4 or z1 - z0 < 1e-4:
            return
        if self.corte is not None and z0 >= self.corte - 1e-6:
            return
        v = [(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0), (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)]
        ini = len(self.verts)
        self.verts.extend(v)
        for f in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
            self.faces.append(tuple(ini + i for i in f))
            self.indices.append(self.nomes.index(mat))
            pts = [v[i] for i in f]
            if len({p[2] for p in pts}) == 1:
                uv = [(p[0] / LADO_DA_TEXTURA, p[1] / LADO_DA_TEXTURA) for p in pts]
            elif len({p[1] for p in pts}) == 1:
                uv = [(p[0] / LADO_DA_TEXTURA, p[2] / LADO_DA_TEXTURA) for p in pts]
            else:
                uv = [(p[1] / LADO_DA_TEXTURA, p[2] / LADO_DA_TEXTURA) for p in pts]
            if self.uv_norm is not None:
                en, eu, u0, u1, ev, v0, v1 = self.uv_norm
                if len({p[en] for p in pts}) == 1:
                    uv = [((p[eu] - u0) / (u1 - u0), (p[ev] - v0) / (v1 - v0)) for p in pts]
            self.uvs.append(uv)
        if col:
            self.col.append((x0, x1, y0, y1, z0, z1))

    def caixa(self, centro, tamanho, mat, col=True):
        x, y, z = centro
        a, b, c = (t / 2 for t in tamanho)
        self.bloco(x - a, x + a, y - b, y + b, z - c, z + c, mat, col)

    def construir(self):
        malha = bpy.data.meshes.new(self.nome)
        malha.from_pydata(self.verts, [], self.faces)
        malha.update()
        uv = malha.uv_layers.new(name="UVMap")
        for poly, pts in zip(malha.polygons, self.uvs):
            for k, li in enumerate(poly.loop_indices):
                uv.data[li].uv = pts[k]
        for nome in self.nomes:
            malha.materials.append(self.mats[nome])
        for poly, i in zip(malha.polygons, self.indices):
            poly.material_index = i
        obj = bpy.data.objects.new(self.nome, malha)
        bpy.context.collection.objects.link(obj)
        return obj

    def construir_colisao(self):
        verts, faces = [], []
        for (x0, x1, y0, y1, z0, z1) in self.col:
            ini = len(verts)
            verts.extend([(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0), (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)])
            faces.extend(tuple(ini + i for i in f) for f in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)))
        malha = bpy.data.meshes.new("Colisao")
        malha.from_pydata(verts, [], faces)
        malha.update()
        obj = bpy.data.objects.new("Colisao", malha)
        bpy.context.collection.objects.link(obj)
        return obj


# ------------------------------------------------------------------------------------------------ estrutura
def parede(m, eixo, fixo0, fixo1, a0, a1, z0, z1, mat, aberturas=()):
    """Parede ao longo de `eixo` ('x' ou 'y'). `aberturas`: (s0, s1, zb, zt) em coordenadas ABSOLUTAS ao longo da parede."""
    def b(s0, s1, za, zb):
        if eixo == "x":
            m.bloco(s0, s1, fixo0, fixo1, za, zb, mat)
        else:
            m.bloco(fixo0, fixo1, s0, s1, za, zb, mat)
    cursor = a0
    centro = (fixo0 + fixo1) / 2
    for (s0, s1, zb, zt) in sorted(aberturas):
        # Vão de porta (2,4 m) e de janela (0,9 m) ganham peça móvel; passagens internas (2,3 m) ficam abertas.
        # `saida` = lado de FORA da parede (casas centradas na origem: o sinal do centro da parede).
        reg = (eixo, centro, s0, s1, zb, zt, fixo1 - fixo0, 1 if centro > 0 else -1)
        if abs((zt - zb) - PORTA_A) < 1e-6:
            m.portas.append(reg)
        elif abs((zt - zb) - (JANELA_A[1] - JANELA_A[0])) < 1e-6:
            m.janelas.append(reg)
        b(cursor, s0, z0, z1)
        if zb > z0:
            b(s0, s1, z0, zb)
        if zt < z1:
            b(s0, s1, zt, z1)
        cursor = s1
    b(cursor, a1, z0, z1)


def telhado(m, w, d, z, mat="telha", passo=0.55, altura=0.5, beiral=0.9):
    """Telhado em degraus (silhueta voxel): a cumeeira corre ao longo de X. Só visual+colisão simples."""
    n = 0
    while True:
        sw = w + beiral * 2 - n * passo * 0.9
        sd = d + beiral * 2 - n * passo * 2
        if sd < 0.8 or sw < 0.8:
            break
        m.bloco(-sw / 2, sw / 2, -sd / 2, sd / 2, z + n * altura, z + (n + 1) * altura, mat, col=(n < 2))
        n += 1
    m.bloco(-w / 2 - beiral, w / 2 + beiral, -0.25, 0.25, z + n * altura, z + n * altura + 0.25, "madeira_escura", col=False)


def chamine(m, x, y, z0, z1):
    m.bloco(x - 0.5, x + 0.5, y - 0.5, y + 0.5, z0, z1, "pedra")
    m.bloco(x - 0.65, x + 0.65, y - 0.65, y + 0.65, z1, z1 + 0.25, "pedra", col=False)


def base_da_casa(m, w, d, porta_x=0.0):
    """Embasamento de pedra (esconde o desnível do terreno), piso interno e degrau da porta."""
    m.bloco(-w / 2 - 0.15, w / 2 + 0.15, -d / 2 - 0.15, d / 2 + 0.15, -0.9, 0.15, "pedra")
    m.bloco(-w / 2 + ESP, w / 2 - ESP, -d / 2 + ESP, d / 2 - ESP, 0.15, PISO, "piso")
    m.bloco(porta_x - 1.1, porta_x + 1.1, -d / 2 - 0.85, -d / 2 - 0.15, -0.9, 0.15, "pedra")       # degrau externo
    m.bloco(porta_x - PORTA_L / 2, porta_x + PORTA_L / 2, -d / 2, -d / 2 + ESP, 0.15, PISO, "pedra")  # soleira


def casca(m, w, d, h_paredes, janelas_frente=(), janelas_lado=True, porta_x=0.0, mat_parede="reboco", z0=0.0, altura_total=None, porta=True):
    """Quatro paredes com porta na frente (−Y) e janelas. h_paredes = altura do teto acima do piso."""
    z1 = PISO + h_paredes
    zb, zt = PISO + JANELA_A[0], PISO + JANELA_A[1]
    frente = []
    if porta:
        frente.append((porta_x - PORTA_L / 2, porta_x + PORTA_L / 2, PISO, PISO + PORTA_A))
    for jx in janelas_frente:
        frente.append((jx - 0.6, jx + 0.6, zb, zt))
    parede(m, "x", -d / 2, -d / 2 + ESP, -w / 2, w / 2, 0.0, z1, mat_parede, frente)
    fundo = [(-0.6, 0.6, zb, zt)]
    parede(m, "x", d / 2 - ESP, d / 2, -w / 2, w / 2, 0.0, z1, mat_parede, fundo)
    lado = [(-0.6, 0.6, zb, zt)] if janelas_lado else []
    for s in (-1, 1):
        x0, x1 = (-w / 2, -w / 2 + ESP) if s < 0 else (w / 2 - ESP, w / 2)
        parede(m, "y", x0, x1, -d / 2 + ESP, d / 2 - ESP, 0.0, z1, mat_parede, lado)
    # vigas de canto e verga de madeira (visual) dão o ar de enxaimel
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * (w / 2) - 0.2 + (0.2 if sx < 0 else -0.2) * 0, sx * (w / 2) + 0.2, sy * (d / 2) - 0.2, sy * (d / 2) + 0.2, 0.0, z1, "madeira_escura", col=False)
    m.bloco(-w / 2 - 0.1, w / 2 + 0.1, -d / 2 - 0.1, d / 2 + 0.1, z1, z1 + 0.25, "madeira_escura")
    # forro (visto de dentro)
    return z1 + 0.25


def moldura_janelas(m, w, d, z_j, janelas_frente, janelas_lado=True):
    zb, zt = PISO + JANELA_A[0], PISO + JANELA_A[1]
    for jx in janelas_frente:
        m.bloco(jx - 0.75, jx + 0.75, -d / 2 - 0.1, -d / 2 + 0.05, zb - 0.15, zb, "madeira_escura", col=False)
        m.bloco(jx - 0.75, jx + 0.75, -d / 2 - 0.1, -d / 2 + 0.05, zt, zt + 0.15, "madeira_escura", col=False)
    m.bloco(-0.75, 0.75, d / 2 - 0.05, d / 2 + 0.1, zb - 0.15, zb, "madeira_escura", col=False)
    if janelas_lado:
        for s in (-1, 1):
            m.bloco(s * w / 2 - 0.1 + (0.05 if s > 0 else 0), s * w / 2 + 0.1 + (0 if s > 0 else -0.05) + 0.05 * (1 if s > 0 else 0), -0.75, 0.75, zb - 0.15, zb, "madeira_escura", col=False)


def moldura_porta(m, d, porta_x=0.0):
    z = PISO
    for s in (-1, 1):
        m.bloco(porta_x + s * (PORTA_L / 2 + 0.15) - 0.15, porta_x + s * (PORTA_L / 2 + 0.15) + 0.15, -d / 2 - 0.12, -d / 2 + ESP, z, z + PORTA_A + 0.25, "madeira_escura", col=False)
    m.bloco(porta_x - PORTA_L / 2 - 0.3, porta_x + PORTA_L / 2 + 0.3, -d / 2 - 0.12, -d / 2 + ESP, z + PORTA_A, z + PORTA_A + 0.3, "madeira_escura", col=False)


# ------------------------------------------------------------------------------------------------ peças móveis e marcadores (27/11/2026)
# O visual estático tem só os VÃOS. Aqui saem, como objetos próprios do GLB, as folhas das portas e as venezianas das janelas
# (origem = a dobradiça; o jogo gira o nó) e os marcadores de cama e cadeira. Nomes (lidos por `src/historia/casas/casas_interativas.gd`):
#   Porta_<i>_<p|n>        folha de porta; p/n = sinal do giro em torno de Y (Godot) que a ABRE para dentro
#   Janela_<i>_<a|b>_<p|n> duas venezianas por janela, que abrem para fora
#   Cama_<i> / Cadeira_<i> empties: posição = topo do cobertor / do assento; a FRENTE (−Z no Godot) = cabeceira da cama / rumo do olhar na cadeira
def _sinal(u, n):
    """Sinal do giro (em torno de Z) que leva o vetor u para o lado de n."""
    return "p" if (u[0] * n[1] - u[1] * n[0]) > 0 else "n"


def _folha(m, nome, eixo, centro, hinge, zb, u, largura, altura, espessura, material, mats):
    """Folha (porta ou veneziana) com a origem na dobradiça; a textura aparece inteira (0..1) nas duas faces grandes."""
    peca = Modelo(nome, mats)
    a0, a1 = (0.0, largura) if u > 0 else (-largura, 0.0)
    t = espessura / 2
    if eixo == "x":
        peca.uv_norm = (1, 0, a0, a1, 2, 0.0, altura)
        peca.bloco(a0, a1, -t, t, 0.0, altura, material, col=False)
        if material == "porta":                       # maçaneta 3D (as travessas estão desenhadas na textura)
            peca.bloco(a1 - 0.24 if u > 0 else a0 + 0.16, a1 - 0.16 if u > 0 else a0 + 0.24, -t - 0.06, t + 0.06, altura * 0.45, altura * 0.45 + 0.08, "latao", col=False)
        loc = (hinge, centro, zb)
    else:
        peca.uv_norm = (0, 1, a0, a1, 2, 0.0, altura)
        peca.bloco(-t, t, a0, a1, 0.0, altura, material, col=False)
        if material == "porta":
            peca.bloco(-t - 0.06, t + 0.06, (a1 - 0.24 if u > 0 else a0 + 0.16), (a1 - 0.16 if u > 0 else a0 + 0.24), altura * 0.45, altura * 0.45 + 0.08, "latao", col=False)
        loc = (centro, hinge, zb)
    obj = peca.construir()
    obj.location = loc
    return obj


def pecas_moveis(m, mats):
    """Objetos extras do GLB: portas, venezianas, camas e cadeiras (ver o bloco de comentário acima)."""
    import math
    objs = []
    for i, (eixo, centro, s0, s1, zb, zt, esp, saida) in enumerate(m.portas):
        ao = (1, 0) if eixo == "x" else (0, 1)          # direção ao longo da parede
        perp = (0, saida) if eixo == "x" else (saida, 0)  # lado de fora
        dentro = (-perp[0], -perp[1])
        objs.append(_folha(m, "Porta_%d_%s" % (i, _sinal(ao, dentro)), eixo, centro, s0 + 0.02, zb, 1, (s1 - s0) - 0.04, zt - zb - 0.03, 0.1, "porta", mats))
    for i, (eixo, centro, s0, s1, zb, zt, esp, saida) in enumerate(m.janelas):
        ao = (1, 0) if eixo == "x" else (0, 1)
        perp = (0, saida) if eixo == "x" else (saida, 0)
        meia = ((s1 - s0) - 0.04) / 2
        sa = _sinal(ao, perp)
        sb = _sinal((-ao[0], -ao[1]), perp)
        objs.append(_folha(m, "Janela_%d_a_%s" % (i, sa), eixo, centro, s0 + 0.02, zb + 0.02, 1, meia, zt - zb - 0.04, 0.06, "veneziana", mats))
        objs.append(_folha(m, "Janela_%d_b_%s" % (i, sb), eixo, centro, s1 - 0.02, zb + 0.02, -1, meia, zt - zb - 0.04, 0.06, "veneziana", mats))
    for i, (x, y, z, largura) in enumerate(m.baus):
        peca = Modelo("BauTampa_%d" % i, mats)
        peca.uv_norm = (2, 0, -largura / 2 - 0.02, largura / 2 + 0.02, 1, -0.84, 0.0)      # topo da tampa: largura x profundidade, imagem inteira
        peca.bloco(-largura / 2 - 0.02, largura / 2 + 0.02, -0.84, 0.0, 0.0, 0.15, "tampa_bau", col=False)
        obj = peca.construir()
        obj.location = (x, y + 0.42, z)      # dobradiça na borda de trás (+Y); a frente (−Y) sobe ao abrir
        objs.append(obj)
    contagem = {}
    for tipo, x, y, z in m.objetos:
        i = contagem.get(tipo, 0)
        contagem[tipo] = i + 1
        e = bpy.data.objects.new("%s_%d" % (tipo, i) if "_" not in tipo else "%s_%d" % (tipo, i), None)   # Escada_b_0 / Escada_t_0 (par pelo índice)
        e.empty_display_type = "PLAIN_AXES"
        e.empty_display_size = 0.3
        e.location = (x, y, z)
        bpy.context.collection.objects.link(e)
        objs.append(e)
    for tipo, lista in (("Cama", m.camas), ("Cadeira", m.cadeiras)):
        for i, (x, y, z, dx, dy) in enumerate(lista):
            e = bpy.data.objects.new("%s_%d" % (tipo, i), None)
            e.empty_display_type = "ARROWS"
            e.empty_display_size = 0.4
            e.location = (x, y, z)
            e.rotation_euler = (0, 0, math.atan2(-dx, dy))
            bpy.context.collection.objects.link(e)
            objs.append(e)
    return objs


# ------------------------------------------------------------------------------------------------ móveis (z0 = PISO)
def cama(m, x, y, mat_cobertor="tecido", eixo_y=True):
    z = PISO
    c = (0.5, 1.0)   # largura x comprimento
    lx, ly = (1.0, 2.0) if eixo_y else (2.0, 1.0)
    m.camas.append((x, y, z + 0.65, 0, 1) if eixo_y else (x, y, z + 0.65, 1, 0))
    m.bloco(x - lx / 2, x + lx / 2, y - ly / 2, y + ly / 2, z, z + 0.45, "madeira")
    m.bloco(x - lx / 2 + 0.05, x + lx / 2 - 0.05, y - ly / 2 + 0.05, y + ly / 2 - 0.05, z + 0.45, z + 0.65, mat_cobertor, col=False)
    if eixo_y:
        m.bloco(x - lx / 2, x + lx / 2, y + ly / 2 - 0.15, y + ly / 2, z, z + 1.1, "madeira")        # cabeceira
        m.bloco(x - 0.4, x + 0.4, y + ly / 2 - 0.55, y + ly / 2 - 0.15, z + 0.65, z + 0.8, "reboco", col=False)
    else:
        m.bloco(x + lx / 2 - 0.15, x + lx / 2, y - ly / 2, y + ly / 2, z, z + 1.1, "madeira")
        m.bloco(x + lx / 2 - 0.55, x + lx / 2 - 0.15, y - 0.4, y + 0.4, z + 0.65, z + 0.8, "reboco", col=False)


def mesa(m, x, y, lx=1.6, ly=1.0, altura=0.85):
    z = PISO
    m.objetos.append(("Mesa", x, y, z + altura))
    m.bloco(x - lx / 2, x + lx / 2, y - ly / 2, y + ly / 2, z + altura - 0.1, z + altura, "madeira")
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(x + sx * (lx / 2 - 0.12) - 0.08, x + sx * (lx / 2 - 0.12) + 0.08, y + sy * (ly / 2 - 0.12) - 0.08, y + sy * (ly / 2 - 0.12) + 0.08,
                    z, z + altura - 0.1, "madeira_escura", col=False)
    m.bloco(x - lx / 2 + 0.1, x + lx / 2 - 0.1, y - ly / 2 + 0.1, y + ly / 2 - 0.1, z, z + altura - 0.1, "madeira_escura", col=False)  # presença p/ colisão simples


def cadeira(m, x, y, olhando=(0, 1)):
    z = PISO
    m.cadeiras.append((x, y, z + 0.5, olhando[0], olhando[1]))
    m.bloco(x - 0.22, x + 0.22, y - 0.22, y + 0.22, z + 0.38, z + 0.5, "madeira", col=False)
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(x + sx * 0.17 - 0.04, x + sx * 0.17 + 0.04, y + sy * 0.17 - 0.04, y + sy * 0.17 + 0.04, z, z + 0.38, "madeira_escura", col=False)
    ox, oy = -olhando[0] * 0.2, -olhando[1] * 0.2
    m.bloco(x + ox - (0.22 if olhando[1] else 0.04), x + ox + (0.22 if olhando[1] else 0.04), y + oy - (0.04 if olhando[1] else 0.22), y + oy + (0.04 if olhando[1] else 0.22),
            z + 0.5, z + 1.0, "madeira", col=False)


def bau(m, x, y, largura=0.9):
    z = PISO
    m.objetos.append(("Bau", x, y, z + 0.75))
    m.baus.append((x, y, z + 0.6, largura))
    # Corpo OCO (só visual): fundo + quatro paredes de 7 cm, para a tampa aberta mostrar profundidade; a colisão continua uma caixa cheia
    l0, l1, y0b, y1b, e = x - largura / 2, x + largura / 2, y - 0.4, y + 0.4, 0.07
    m.bloco(l0, l1, y0b, y1b, z, z + 0.25, "madeira_escura", col=False)
    m.bloco(l0, l1, y0b, y0b + e, z + 0.25, z + 0.6, "madeira_escura", col=False)
    m.bloco(l0, l1, y1b - e, y1b, z + 0.25, z + 0.6, "madeira_escura", col=False)
    m.bloco(l0, l0 + e, y0b + e, y1b - e, z + 0.25, z + 0.6, "madeira_escura", col=False)
    m.bloco(l1 - e, l1, y0b + e, y1b - e, z + 0.25, z + 0.6, "madeira_escura", col=False)
    m.bloco(l0 + e, l1 - e, y0b + e, y1b - e, z + 0.25, z + 0.255, "preto", col=False)      # forro escuro do fundo
    m.col.append((l0, l1, y0b, y1b, z, z + 0.6))
    m.bloco(x - 0.08, x + 0.08, y - 0.44, y - 0.38, z + 0.4, z + 0.62, "ferro", col=False)


def estante(m, x, y, largura=1.8, face="y+"):
    """Estante encostada em parede: face indica para onde olha (a frente aberta)."""
    z = PISO
    prof = 0.4
    m.objetos.append(("Estante", x, y, z + 1.0))
    if face in ("y+", "y-"):
        s = 1 if face == "y+" else -1
        m.bloco(x - largura / 2, x + largura / 2, y - prof / 2, y + prof / 2, z, z + 2.1, "madeira_escura")
        for k, zz in enumerate((0.55, 1.1, 1.65)):
            m.bloco(x - largura / 2 + 0.1, x + largura / 2 - 0.1, y + s * (prof / 2) - 0.0, y + s * (prof / 2 + 0.1), z + zz, z + zz + 0.35, ("tecido", "verde", "tecido_azul")[k], col=False)
    else:
        s = 1 if face == "x+" else -1
        m.bloco(x - prof / 2, x + prof / 2, y - largura / 2, y + largura / 2, z, z + 2.1, "madeira_escura")
        for k, zz in enumerate((0.55, 1.1, 1.65)):
            m.bloco(x + s * (prof / 2), x + s * (prof / 2 + 0.1), y - largura / 2 + 0.1, y + largura / 2 - 0.1, z + zz, z + zz + 0.35, ("tecido", "verde", "tecido_azul")[k], col=False)


def lareira(m, x, y_parede, direcao=1, largura=1.8):
    """Lareira de pedra encostada na parede (direcao=+1: parede no lado de Y maior, boca para −Y)."""
    z = PISO
    y = y_parede - direcao * 0.45
    m.objetos.append(("Lareira", x, y - direcao * 0.7, z + 0.5))
    m.bloco(x - largura / 2, x + largura / 2, y - 0.45, y + 0.45, z, z + 2.3, "pedra")
    # boca escavada visualmente com fogo; o corpo de pedra segue sólido
    f = -direcao
    m.bloco(x - 0.5, x + 0.5, y + f * 0.46 - 0.02, y + f * 0.46 + 0.02, z + 0.1, z + 0.9, "preto", col=False)
    m.bloco(x - 0.35, x + 0.35, y + f * 0.48 - 0.02, y + f * 0.48 + 0.02, z + 0.1, z + 0.5, "brasa", col=False)


def lampiao(m, x, y, z):
    m.objetos.append(("Lampiao", x, y, z + 0.3))
    m.bloco(x - 0.12, x + 0.12, y - 0.12, y + 0.12, z, z + 0.3, "lampada", col=False)
    m.bloco(x - 0.04, x + 0.04, y - 0.04, y + 0.04, z + 0.3, z + 0.6, "ferro", col=False)


def tapete(m, x, y, lx, ly, mat="tecido"):
    m.bloco(x - lx / 2, x + lx / 2, y - ly / 2, y + ly / 2, PISO, PISO + 0.04, mat, col=False)


def barril(m, x, y):
    z = PISO
    m.objetos.append(("Barril", x, y, z + 0.9))
    m.bloco(x - 0.35, x + 0.35, y - 0.35, y + 0.35, z, z + 0.9, "madeira_escura")
    m.bloco(x - 0.37, x + 0.37, y - 0.37, y + 0.37, z + 0.2, z + 0.28, "ferro", col=False)
    m.bloco(x - 0.37, x + 0.37, y - 0.37, y + 0.37, z + 0.62, z + 0.7, "ferro", col=False)


# ------------------------------------------------------------------------------------------------ modelos
def modelo_casa_pequena(m):
    w, d = 6.4, 5.2
    base_da_casa(m, w, d)
    topo = casca(m, w, d, PE, janelas_frente=(-1.9,), porta_x=0.8)
    moldura_porta(m, d, 0.8)
    moldura_janelas(m, w, d, 0, (-1.9,))
    m.bloco(-w / 2 + ESP, w / 2 - ESP, -d / 2 + ESP, d / 2 - ESP, PISO + PE, PISO + PE + 0.25, "madeira", col=False)       # forro
    telhado(m, w, d, topo)
    chamine(m, w / 2 - 1.2, d / 2 - 0.2, PISO + PE + 0.25, topo + 2.2)
    # interior
    lareira(m, w / 2 - 1.3, d / 2 - ESP, 1, 1.6)
    cama(m, -w / 2 + 1.0, d / 2 - 1.4)
    bau(m, -w / 2 + 0.7, -0.4)
    # passagem medida (`tools/dev_tests/test_passagem_casas.gd`): mesa deslocada para o centro, ≥ 1,1 m livres dos dois lados para a cápsula do jogador (r 0,5)
    mesa(m, -0.5, 0.6, 1.2, 0.8)          # fora da linha da porta (x 0,8): quem entra anda reto até o fundo
    cadeira(m, -0.5, 1.4, (0, -1))
    cadeira(m, -0.5, -0.3, (0, 1))
    tapete(m, -0.5, 0.6, 1.8, 1.4)
    lampiao(m, -0.5, 0.6, PISO + 0.85)
    m.bloco(-0.4 + 0.8, 0.4 + 0.8, -d / 2 + 0.4, -d / 2 + 0.55, PISO + 1.2, PISO + 1.6, "tecido", col=False)


def divisoria(m, x, d, porta_largura=1.2):
    """Parede interna ao longo de Y em x, com passagem; sem vãos de janela."""
    parede(m, "y", x - 0.15, x + 0.15, -d / 2 + ESP, d / 2 - ESP, PISO, PISO + PE, "reboco",
           [(-0.4 - porta_largura / 2 + 0.4, 0.4 + porta_largura / 2, PISO, PISO + 2.3)])


def modelo_casa_media(m):
    w, d = 9.6, 6.4
    base_da_casa(m, w, d, porta_x=1.6)
    topo = casca(m, w, d, PE, janelas_frente=(-2.9, 3.6), porta_x=1.6, mat_parede="reboco")
    moldura_porta(m, d, 1.6)
    moldura_janelas(m, w, d, 0, (-2.9, 3.6))
    m.bloco(-w / 2 + ESP, w / 2 - ESP, -d / 2 + ESP, d / 2 - ESP, PISO + PE, PISO + PE + 0.25, "madeira", col=False)
    telhado(m, w, d, topo)
    chamine(m, w / 2 - 1.2, d / 2 - 0.2, PISO + PE + 0.25, topo + 2.3)
    xd = -0.8           # divisória: quarto à esquerda, sala à direita (deslocada 0,4 m: duas camas e um corredor de 1,3 m livres no quarto)
    divisoria(m, xd, d, 1.3)
    # quarto
    cama(m, -w / 2 + 0.95, d / 2 - 1.5)
    cama(m, -w / 2 + 2.05, d / 2 - 1.5, "tecido_azul")
    bau(m, -w / 2 + 0.8, -1.6)
    tapete(m, -2.4, -0.4, 1.8, 1.2, "tecido_azul")
    lampiao(m, -w / 2 + 0.95, d / 2 - 1.5, PISO + 0.5)
    # sala
    lareira(m, 2.6, d / 2 - ESP, 1, 1.8)
    mesa(m, 2.6, -0.7, 1.8, 1.0)
    for dx in (-0.5, 0.5):
        cadeira(m, 2.6 + dx, 0.1, (0, -1))
        cadeira(m, 2.6 + dx, -1.5, (0, 1))
    estante(m, w / 2 - ESP - 0.2, 0.9, 1.8, "x-")
    tapete(m, 2.6, -0.7, 2.6, 1.6)
    lampiao(m, 2.6, -0.7, PISO + 0.85)


def modelo_casa_sobrado(m):
    w, d = 8.4, 7.0
    alt1 = 2.4          # térreo mais baixo: a escada tem degrau 0,225 × 0,40 (29°), que a cápsula do jogador sobe andando
    base_da_casa(m, w, d, porta_x=1.4)
    z_laje = PISO + alt1 + 0.3                    # topo da laje = piso do andar de cima
    z_teto = z_laje + 2.6
    # andar de baixo (reboco) com porta e janelas
    zb, zt = PISO + JANELA_A[0], PISO + JANELA_A[1]
    parede(m, "x", -d / 2, -d / 2 + ESP, -w / 2, w / 2, 0.0, z_laje, "reboco",
           [(1.4 - PORTA_L / 2, 1.4 + PORTA_L / 2, PISO, PISO + PORTA_A), (-2.9 - 0.6, -2.9 + 0.6, zb, zt)])
    parede(m, "x", d / 2 - ESP, d / 2, -w / 2, w / 2, 0.0, z_laje, "reboco", [(1.0, 2.2, zb, zt), (-2.2, -1.0, zb, zt)])
    for s in (-1, 1):
        x0, x1 = (-w / 2, -w / 2 + ESP) if s < 0 else (w / 2 - ESP, w / 2)
        parede(m, "y", x0, x1, -d / 2 + ESP, d / 2 - ESP, 0.0, z_laje, "reboco", [(-0.6, 0.6, zb, zt)])
    # andar de cima (madeira escura, em enxaimel) recuado nada: mesma planta
    zb2, zt2 = z_laje + JANELA_A[0], z_laje + JANELA_A[1]
    parede(m, "x", -d / 2, -d / 2 + ESP, -w / 2, w / 2, z_laje, z_teto, "madeira", [(-2.4, -1.2, zb2, zt2), (1.2, 2.4, zb2, zt2)])
    parede(m, "x", d / 2 - ESP, d / 2, -w / 2, w / 2, z_laje, z_teto, "madeira", [(-0.6, 0.6, zb2, zt2)])
    for s in (-1, 1):
        x0, x1 = (-w / 2, -w / 2 + ESP) if s < 0 else (w / 2 - ESP, w / 2)
        parede(m, "y", x0, x1, -d / 2 + ESP, d / 2 - ESP, z_laje, z_teto, "madeira", [(-0.6, 0.6, zb2, zt2)])
    # vigas de canto
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * w / 2 - 0.2, sx * w / 2 + 0.2, sy * d / 2 - 0.2, sy * d / 2 + 0.2, 0.0, z_teto, "madeira_escura", col=False)
    m.bloco(-w / 2 - 0.15, w / 2 + 0.15, -d / 2 - 0.15, d / 2 + 0.15, z_laje - 0.25, z_laje, "madeira_escura", col=False)        # cinta entre andares
    m.bloco(-w / 2 - 0.1, w / 2 + 0.1, -d / 2 - 0.1, d / 2 + 0.1, z_teto, z_teto + 0.25, "madeira_escura")
    moldura_porta(m, d, 1.4)
    moldura_janelas(m, w, d, 0, (-2.9,))
    m.bloco(-w / 2 + ESP, w / 2 - ESP, -d / 2 + ESP, d / 2 - ESP, z_teto - 0.0, z_teto + 0.0 + 0.001, "madeira", col=False)
    telhado(m, w, d, z_teto + 0.25, "telha_azul")
    chamine(m, w / 2 - 1.2, d / 2 - 0.2, z_laje, z_teto + 2.8)
    # escada na lateral esquerda subindo para +Y; laje com vão
    x_e0, x_e1 = -w / 2 + ESP, -w / 2 + ESP + 1.4
    y0 = -2.8
    n = 12
    sub = (z_laje - PISO) / n
    for i in range(n):
        m.bloco(x_e0, x_e1, y0 + 0.4 * i, y0 + 0.4 * (i + 1), 0.15, PISO + sub * (i + 1), "madeira")
    y_vao1 = y0 + 0.4 * (n - 1)                   # o último degrau fica rente à laje
    # Marcadores no chão LIVRE ao lado da escada (lado do cômodo): o pé na altura do 2º degrau, o patamar no fim do vão da laje
    m.objetos.append(("Escada_b", x_e1 + 0.5, y0 + 0.4, PISO))
    m.objetos.append(("Escada_t", x_e1 + 0.5, y0 + 0.4 * (n - 1), z_laje))
    il, ir = -w / 2 + ESP, w / 2 - ESP
    iy0, iy1 = -d / 2 + ESP, d / 2 - ESP
    esp_laje = 0.3
    m.bloco(x_e1, ir, iy0, iy1, z_laje - esp_laje, z_laje, "piso")
    m.bloco(il, x_e1, iy0, y0, z_laje - esp_laje, z_laje, "piso")
    m.bloco(il, x_e1, y_vao1, iy1, z_laje - esp_laje, z_laje, "piso")
    m.bloco(il, x_e1, y0, y_vao1, z_laje - 0.05, z_laje, "madeira_escura", col=False)    # nada: só fecha visualmente a borda do vão
    m.bloco(x_e1, x_e1 + 0.08, y0, y_vao1, z_laje, z_laje + 0.95, "madeira_escura")      # guarda-corpo do vão
    # térreo
    lareira(m, w / 2 - 1.8, d / 2 - ESP, 1, 1.8)
    mesa(m, 1.4, 0.2, 1.8, 1.0)
    cadeira(m, 0.9, 1.0, (0, -1))
    cadeira(m, 1.9, 1.0, (0, -1))
    cadeira(m, 1.4, -0.6, (0, 1))
    estante(m, w / 2 - ESP - 0.2, -1.0, 1.8, "x-")
    bau(m, -1.0, d / 2 - 0.7)
    tapete(m, 1.4, -1.8, 2.2, 1.4)
    lampiao(m, 1.4, 0.2, PISO + 0.85)
    # andar de cima
    zz = z_laje
    for (x, y, cob) in ((1.2, d / 2 - 1.4, "tecido"), (2.6, d / 2 - 1.4, "tecido_azul")):
        m.camas.append((x, y, zz + 0.65, 0, 1))
        m.bloco(x - 0.5, x + 0.5, y - 1.0, y + 1.0, zz, zz + 0.45, "madeira")
        m.bloco(x - 0.45, x + 0.45, y - 0.95, y + 0.95, zz + 0.45, zz + 0.65, cob, col=False)
        m.bloco(x - 0.5, x + 0.5, y + 0.85, y + 1.0, zz, zz + 1.1, "madeira")
    m.bloco(w / 2 - ESP - 0.9, w / 2 - ESP - 0.1, -1.2, 0.2, zz, zz + 0.9, "madeira_escura")        # cômoda (NÃO sobre o vão da escada, que fica à esquerda)
    m.bloco(-w / 2 + ESP + 0.1, -w / 2 + ESP + 0.9, d / 2 - ESP - 1.0, d / 2 - ESP - 0.1, zz, zz + 1.2, "madeira")
    m.bloco(0.0, 1.8, -d / 2 + ESP + 0.1, -d / 2 + ESP + 0.7, zz, zz + 0.8, "madeira_escura")


def modelo_estalagem(m):
    """Salão no térreo (balcão, mesas, lareira, cozinha ao fundo) e três quartos no andar de cima; escada pela parede direita."""
    w, d = 13.6, 10.0
    base_da_casa(m, w, d, porta_x=0.0)
    h = 3.0
    z_laje = PISO + h + 0.3                 # topo da laje = piso do andar de cima
    z_teto = z_laje + 2.6
    zb, zt = PISO + JANELA_A[0], PISO + JANELA_A[1]
    zb2, zt2 = z_laje + JANELA_A[0], z_laje + JANELA_A[1]
    jan = (-4.4, -2.2, 2.2, 4.4)
    # térreo (reboco) e andar de cima (madeira)
    frente = [(-PORTA_L / 2, PORTA_L / 2, PISO, PISO + PORTA_A)] + [(x - 0.6, x + 0.6, zb, zt) for x in jan]
    parede(m, "x", -d / 2, -d / 2 + ESP, -w / 2, w / 2, 0.0, z_laje, "reboco", frente)
    parede(m, "x", d / 2 - ESP, d / 2, -w / 2, w / 2, 0.0, z_laje, "reboco", [(-0.6, 0.6, zb, zt)])
    parede(m, "x", -d / 2, -d / 2 + ESP, -w / 2, w / 2, z_laje, z_teto, "madeira", [(x - 0.6, x + 0.6, zb2, zt2) for x in jan])
    parede(m, "x", d / 2 - ESP, d / 2, -w / 2, w / 2, z_laje, z_teto, "madeira", [(x - 0.6, x + 0.6, zb2, zt2) for x in (-3.5, 0.0, 3.5)])
    for s in (-1, 1):
        x0, x1 = (-w / 2, -w / 2 + ESP) if s < 0 else (w / 2 - ESP, w / 2)
        parede(m, "y", x0, x1, -d / 2 + ESP, d / 2 - ESP, 0.0, z_laje, "reboco", [(-0.6, 0.6, zb, zt)])
        parede(m, "y", x0, x1, -d / 2 + ESP, d / 2 - ESP, z_laje, z_teto, "madeira", [(-0.6, 0.6, zb2, zt2)])
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * w / 2 - 0.2, sx * w / 2 + 0.2, sy * d / 2 - 0.2, sy * d / 2 + 0.2, 0.0, z_teto, "madeira_escura", col=False)
    m.bloco(-w / 2 - 0.15, w / 2 + 0.15, -d / 2 - 0.15, d / 2 + 0.15, z_laje - 0.25, z_laje, "madeira_escura", col=False)
    m.bloco(-w / 2 - 0.1, w / 2 + 0.1, -d / 2 - 0.1, d / 2 + 0.1, z_teto, z_teto + 0.25, "madeira_escura")
    moldura_porta(m, d, 0.0)
    moldura_janelas(m, w, d, 0, jan)
    topo = z_teto + 0.25
    telhado(m, w, d, topo, "telha", passo=0.6)
    chamine(m, -w / 2 + 1.4, d / 2 - 0.2, z_laje, topo + 3.0)
    chamine(m, w / 2 - 1.4, d / 2 - 0.2, z_laje, topo + 3.0)
    m.bloco(-0.9, 0.9, -d / 2 - 0.9, -d / 2 - 0.82, PISO + 3.3, PISO + 4.2, "madeira", col=False)       # placa pendurada
    m.bloco(-0.1, 0.1, -d / 2 - 0.5, -d / 2 - 0.1, PISO + 4.0, PISO + 4.1, "ferro", col=False)
    # divisória da cozinha (fundo) com passagem
    yk = d / 2 - 2.6      # cozinha de 2,0 m de fundo: a escada (6 m) termina antes da divisória
    parede(m, "x", yk - 0.15, yk + 0.15, -w / 2 + ESP, w / 2 - ESP, PISO, PISO + h, "reboco", [(-1.0, 0.4, PISO, PISO + 2.3)])
    # escada pela parede direita, subindo para o fundo (+Y); vão na laje
    il, ir = -w / 2 + ESP, w / 2 - ESP
    iy0, iy1 = -d / 2 + ESP, d / 2 - ESP
    xs0 = ir - 1.4
    y0 = -4.0
    n = 15
    sub = (z_laje - PISO) / n
    for i in range(n):
        m.bloco(xs0, ir, y0 + 0.4 * i, y0 + 0.4 * (i + 1), 0.15, PISO + sub * (i + 1), "madeira")
    y_vao1 = y0 + 0.4 * (n - 1)
    m.objetos.append(("Escada_b", xs0 - 0.5, y0 + 0.4, PISO))
    m.objetos.append(("Escada_t", xs0 - 0.5, y0 + 0.4 * (n - 1), z_laje))
    m.bloco(il, xs0, iy0, iy1, z_laje - 0.3, z_laje, "piso")
    m.bloco(xs0, ir, y_vao1, iy1, z_laje - 0.3, z_laje, "piso")
    m.bloco(xs0, ir, iy0, y0, z_laje - 0.3, z_laje, "piso")
    m.bloco(xs0, xs0 + 0.08, y0, y_vao1, z_laje, z_laje + 0.95, "madeira_escura")                      # guarda-corpo do vão
    # salão: balcão em L à esquerda, mesas ao centro, lareira na divisória
    m.bloco(il + 0.2, il + 5.6, yk - 1.1, yk - 0.5, PISO, PISO + 1.05, "madeira_escura")
    m.bloco(il + 5.0, il + 5.6, yk - 3.0, yk - 1.1, PISO, PISO + 1.05, "madeira_escura")
    m.bloco(il + 0.1, il + 5.7, yk - 1.2, yk - 0.4, PISO + 1.05, PISO + 1.15, "madeira", col=False)
    for x in (il + 1.0, il + 2.0, il + 3.0, il + 4.0):
        m.bloco(x - 0.2, x + 0.2, yk - 1.55, yk - 1.15, PISO + 0.4, PISO + 0.55, "madeira", col=False)
    lareira(m, 2.6, yk - 0.3, 1, 2.4)
    for (x, y) in ((1.6, -2.8), (3.7, -2.8), (1.6, -0.6), (3.7, -0.6)):
        mesa(m, x, y, 1.5, 0.9)
        cadeira(m, x - 0.45, y + 0.8, (0, -1))
        cadeira(m, x + 0.45, y + 0.8, (0, -1))
        cadeira(m, x - 0.45, y - 0.8, (0, 1))
        cadeira(m, x + 0.45, y - 0.8, (0, 1))
        lampiao(m, x, y, PISO + 0.85)
    tapete(m, 2.6, -1.7, 4.6, 4.0, "tecido_azul")
    m.objetos.append(("Balcao", il + 3.0, yk - 0.8, PISO + 1.15))
    m.objetos.append(("Fogao", il + 1.3, iy1 - 0.5, PISO + 1.0))
    # cozinha
    m.bloco(il + 0.1, il + 2.6, iy1 - 0.9, iy1, PISO, PISO + 1.0, "pedra")
    m.bloco(il + 0.3, il + 1.1, iy1 - 0.7, iy1 - 0.2, PISO + 1.0, PISO + 1.06, "brasa", col=False)
    mesa(m, -0.6, iy1 - 0.4, 1.4, 0.7, 0.95)      # bancada estreita junto à parede do fundo: a mesa larga de antes fechava a passagem da cozinha (medido)
    for i in range(3):
        barril(m, ir - 0.6 - i * 0.8, iy1 - 0.6) if i < 2 else None
    estante(m, 2.8, iy1 - 0.2, 2.0, "y-")
    # andar de cima: corredor na frente (y < 1,2) e três quartos ao fundo, separados por divisórias com vão para o corredor
    zz = z_laje
    for x_div in (-2.7, 0.9):
        m.bloco(x_div - 0.12, x_div + 0.12, 1.6, iy1, zz, zz + 2.4, "madeira")
    for x_cama in (-4.9, -1.0, 2.7):
        m.camas.append((x_cama, iy1 - 1.1, zz + 0.65, 0, 1))
        m.bloco(x_cama - 0.5, x_cama + 0.5, iy1 - 2.1, iy1 - 0.1, zz, zz + 0.45, "madeira")
        m.bloco(x_cama - 0.45, x_cama + 0.45, iy1 - 2.05, iy1 - 0.15, zz + 0.45, zz + 0.65, "tecido" if x_cama < 0 else "tecido_azul", col=False)
        m.bloco(x_cama - 0.5, x_cama + 0.5, iy1 - 0.25, iy1 - 0.1, zz, zz + 1.1, "madeira")
        lampiao(m, x_cama + 1.1, iy1 - 0.5, zz + 0.5)
    for x_b in (-5.6, -1.9, 1.8):
        m.bloco(x_b - 0.4, x_b + 0.4, 1.8, 2.5, zz, zz + 0.7, "madeira_escura")


def modelo_ferraria(m):
    w, d = 9.6, 7.2
    base_da_casa(m, w, d, porta_x=-1.8)
    h = 3.2
    z1 = PISO + h
    zb, zt = PISO + JANELA_A[0], PISO + JANELA_A[1]
    # paredes de pedra: fundo, esquerda e frente parcial; o lado direito é aberto (oficina coberta)
    parede(m, "x", d / 2 - ESP, d / 2, -w / 2, w / 2, 0.0, z1, "pedra")
    parede(m, "y", -w / 2, -w / 2 + ESP, -d / 2 + ESP, d / 2 - ESP, 0.0, z1, "pedra", [(-0.6, 0.6, zb, zt)])
    parede(m, "x", -d / 2, -d / 2 + ESP, -w / 2, 0.0, 0.0, z1, "pedra", [(-1.8 - PORTA_L / 2, -1.8 + PORTA_L / 2, PISO, PISO + PORTA_A)])
    parede(m, "x", -d / 2, -d / 2 + ESP, 0.0, 1.2, 0.0, z1, "pedra")
    moldura_porta(m, d, -1.8)
    for sx in (3.4, 4.5):
        m.bloco(sx - 0.25, sx + 0.25, -d / 2 + 0.0, -d / 2 + 0.5, 0.0, z1, "madeira_escura")
    m.bloco(1.2, w / 2 + 0.1, -d / 2 - 0.1, -d / 2 + 0.55, z1 - 0.5, z1, "madeira_escura", col=False)
    m.bloco(w / 2 - 0.5, w / 2, -d / 2, d / 2, 0.0, z1, "madeira_escura", col=False)
    m.bloco(w / 2 - 0.5, w / 2, -d / 2 + 0.0, -d / 2 + 0.5, 0.0, z1, "madeira_escura")
    m.bloco(-w / 2 - 0.1, w / 2 + 0.1, -d / 2 - 0.1, d / 2 + 0.1, z1, z1 + 0.25, "madeira_escura")
    telhado(m, w, d, z1 + 0.25, "telha_azul")
    chamine(m, -w / 2 + 1.6, d / 2 - 0.9, z1 + 0.25, z1 + 3.6)
    m.objetos.append(("Forja", -w / 2 + ESP + 1.5, d / 2 - ESP - 1.0, PISO + 1.0))
    m.objetos.append(("Fole", -w / 2 + ESP + 3.3, d / 2 - ESP - 0.85, PISO + 0.9))
    m.objetos.append(("Bigorna", 0.9, 0.3, PISO + 0.95))
    # forja
    m.bloco(-w / 2 + ESP + 0.3, -w / 2 + ESP + 2.8, d / 2 - ESP - 1.8, d / 2 - ESP, PISO, PISO + 1.0, "pedra")
    m.bloco(-w / 2 + ESP + 0.7, -w / 2 + ESP + 2.4, d / 2 - ESP - 1.4, d / 2 - ESP - 0.2, PISO + 1.0, PISO + 1.1, "brasa", col=False)
    m.bloco(-w / 2 + ESP + 0.5, -w / 2 + ESP + 2.6, d / 2 - ESP - 0.6, d / 2 - ESP, PISO + 1.0, PISO + 2.6, "pedra")
    # fole
    m.bloco(-w / 2 + ESP + 2.9, -w / 2 + ESP + 3.7, d / 2 - ESP - 1.2, d / 2 - ESP - 0.5, PISO, PISO + 0.9, "madeira_escura")
    # bigorna, tonel d'água, mesa de armas, barris
    m.bloco(0.4, 1.4, 0.0, 0.6, PISO, PISO + 0.7, "madeira_escura")
    m.bloco(0.2, 1.6, -0.15, 0.75, PISO + 0.7, PISO + 0.95, "ferro")
    m.bloco(-0.2, 0.2, 0.0, 0.6, PISO + 0.7, PISO + 0.9, "ferro", col=False)
    barril(m, -w / 2 + ESP + 0.6, -0.8)
    mesa(m, 3.4, d / 2 - 1.2, 2.2, 0.9, 1.0)
    for k, x in enumerate((2.7, 3.4, 4.1)):
        m.bloco(x - 0.04, x + 0.04, d / 2 - 1.5, d / 2 - 0.9, PISO + 1.0, PISO + 1.06, "ferro", col=False)
    m.bloco(w / 2 - 1.2, w / 2 - 0.7, d / 2 - ESP - 0.1, d / 2 - ESP - 0.0 - 0.0 + 0.0001, PISO + 0.5, PISO + 1.9, "ferro", col=False)
    estante(m, 0.8, d / 2 - ESP - 0.2, 1.8, "y-")
    lampiao(m, 0.9, 0.3, PISO + 1.0)


# ------------------------------------------------------------------------------------------------ mobiliário urbano
def modelo_poco(m):
    m.bloco(-1.2, 1.2, -1.2, 1.2, -0.6, 0.2, "pedra")
    m.bloco(-1.0, 1.0, -1.0, 1.0, 0.2, 1.0, "pedra")
    m.bloco(-0.7, 0.7, -0.7, 0.7, 0.9, 1.01, "agua", col=False)
    for s in (-1, 1):
        m.bloco(s * 1.0 - 0.12, s * 1.0 + 0.12, -0.12, 0.12, 1.0, 3.1, "madeira_escura", col=False)
    m.bloco(-1.3, 1.3, -0.15, 0.15, 3.0, 3.25, "madeira_escura", col=False)
    m.bloco(-1.5, 1.5, -1.1, 1.1, 3.25, 3.6, "telha", col=False)
    m.bloco(-1.0, 1.0, -0.7, 0.7, 3.6, 3.95, "telha", col=False)
    m.bloco(-0.04, 0.04, -0.04, 0.04, 1.6, 3.0, "palha", col=False)


def modelo_poste(m):
    m.bloco(-0.6, 0.6, -0.6, 0.6, -0.5, 0.3, "pedra")
    m.bloco(-0.12, 0.12, -0.12, 0.12, 0.3, 3.0, "ferro")
    m.bloco(-0.4, 0.4, -0.4, 0.4, 3.0, 3.15, "ferro", col=False)
    m.bloco(-0.28, 0.28, -0.28, 0.28, 3.15, 3.75, "lampada", col=False)
    m.bloco(-0.4, 0.4, -0.4, 0.4, 3.75, 3.9, "ferro", col=False)
    m.bloco(-0.12, 0.12, -0.12, 0.12, 3.9, 4.1, "ferro", col=False)


def modelo_cerca(m):
    """Segmento de 4 m ao longo de X."""
    for x in (-1.9, 0.0, 1.9):
        m.bloco(x - 0.12, x + 0.12, -0.12, 0.12, -0.3, 1.25, "madeira_escura", col=False)
    for z in (0.5, 0.95):
        m.bloco(-2.0, 2.0, -0.07, 0.07, z - 0.08, z + 0.08, "madeira", col=False)
    m.bloco(-2.0, 2.0, -0.12, 0.12, 0.0, 1.1, "madeira_escura", col=True)


def modelo_placa(m):
    m.bloco(-0.1, 0.1, -0.1, 0.1, -0.3, 2.3, "madeira_escura")
    m.bloco(-1.0, 1.0, -0.12, 0.12, 1.5, 2.2, "madeira")
    m.bloco(-0.9, 0.9, -0.14, 0.14, 1.6, 1.64, "tecido", col=False)


def mosquete(m, x, y, z, comprimento=1.5, giro=0):
    """Mosquete voxel deitado ao longo de X (cano para +X): coronha de madeira, fecho de ferro, cano, braçadeira de latão e vareta."""
    c = comprimento
    m.bloco(x, x + c * 0.30, y - 0.07, y + 0.07, z, z + 0.16, "coronha", col=False)                 # coronha
    m.bloco(x + c * 0.20, x + c * 0.36, y - 0.06, y + 0.06, z + 0.04, z + 0.20, "coronha", col=False)   # pescoço
    m.bloco(x + c * 0.30, x + c * 0.40, y - 0.08, y + 0.08, z + 0.08, z + 0.26, "ferro_escuro", col=False)  # fecho
    m.bloco(x + c * 0.36, x + c, y - 0.05, y + 0.05, z + 0.14, z + 0.24, "ferro_escuro", col=False)     # cano
    m.bloco(x + c * 0.36, x + c * 0.9, y - 0.045, y + 0.045, z + 0.06, z + 0.12, "coronha", col=False)  # forend + vareta
    m.bloco(x + c * 0.62, x + c * 0.66, y - 0.065, y + 0.065, z + 0.13, z + 0.25, "latao", col=False)   # braçadeira


def barril_polvora(m, x, y, z0=0.0):
    m.bloco(x - 0.38, x + 0.38, y - 0.38, y + 0.38, z0, z0 + 0.95, "coronha")
    for zz in (0.18, 0.7):
        m.bloco(x - 0.41, x + 0.41, y - 0.41, y + 0.41, z0 + zz, z0 + zz + 0.09, "ferro_escuro", col=False)
    m.bloco(x - 0.3, x + 0.3, y - 0.3, y + 0.3, z0 + 0.95, z0 + 0.98, "preto", col=False)              # pólvora aparecendo no topo


def caixa_municao(m, x, y, z0=0.0, lado=0.6):
    m.bloco(x - lado / 2, x + lado / 2, y - lado / 2, y + lado / 2, z0, z0 + lado * 0.75, "madeira")
    m.bloco(x - lado / 2 + 0.05, x + lado / 2 - 0.05, y - lado / 2 + 0.05, y + lado / 2 - 0.05, z0 + lado * 0.75, z0 + lado * 0.78, "ferro_escuro", col=False)  # tampa aberta: balas
    for i in (-1, 0, 1):
        m.bloco(x + i * 0.14 - 0.05, x + i * 0.14 + 0.05, y - 0.05, y + 0.05, z0 + lado * 0.78, z0 + lado * 0.78 + 0.1, "ferro_escuro", col=False)   # balas de chumbo


class EspelhoEmY:
    """Escrevo a banca com +Y = FRENTE (mais natural); o jogo quer a frente em −Y do Blender (+Z no Godot): espelha Y ao gravar as caixas."""
    def __init__(self, m):
        self._m = m

    def bloco(self, x0, x1, y0, y1, z0, z1, mat, col=True):
        self._m.bloco(x0, x1, -y1, -y0, z0, z1, mat, col)


def modelo_banca_armeiro(m):
    """Banca do armeiro 4,4 × 3,0 m (frente = +Z no jogo): balcão com mosquetes num suporte, barris de pólvora, caixas de balas, toldo listrado e lampião.
    O armeiro fica ATRÁS do balcão olhando para a frente; origem no centro da base. (As coordenadas abaixo têm +Y = frente; `EspelhoEmY` converte.)"""
    m = EspelhoEmY(m)
    w, d = 4.4, 3.0
    m.bloco(-w / 2, w / 2, -d / 2, d / 2, -0.3, 0.1, "pedra")                                      # plataforma
    # postes e toldo
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * (w / 2 - 0.15) - 0.1, sx * (w / 2 - 0.15) + 0.1, sy * (d / 2 - 0.15) - 0.1, sy * (d / 2 - 0.15) + 0.1, 0.1, 3.0, "madeira_escura")
    for i in range(10):
        x0 = -w / 2 - 0.2 + i * (w + 0.4) / 10
        m.bloco(x0, x0 + (w + 0.4) / 10, -d / 2 - 0.3, d / 2 + 0.5, 3.0 + (0.0 if i % 2 == 0 else 0.0), 3.18, "toldo_azul" if i % 2 == 0 else "papel", col=False)
    m.bloco(-w / 2 - 0.2, w / 2 + 0.2, d / 2 + 0.5 - 0.05, d / 2 + 0.5, 2.78, 3.18, "toldo_azul", col=False)     # bainha frontal
    # balcão (frente) com toalha listrada
    m.bloco(-w / 2 + 0.3, w / 2 - 0.3, 0.55, 1.35, 0.1, 1.0, "madeira")
    m.bloco(-w / 2 + 0.2, w / 2 - 0.2, 0.45, 1.45, 1.0, 1.1, "madeira_escura")
    m.bloco(-0.9, 0.5, 0.5, 1.5, 1.1, 1.14, "papel", col=False)
    m.bloco(-0.9, 0.5, 0.5, 1.5, 1.14, 1.16, "toldo_azul", col=False)
    # suporte de mosquetes sobre o balcão (dois mosquetes, cano para a direita)
    m.bloco(-0.6, -0.5, 0.78, 0.9, 1.1, 1.55, "madeira_escura", col=False)
    m.bloco(0.4, 0.5, 0.78, 0.9, 1.1, 1.55, "madeira_escura", col=False)
    mosquete(m, -0.95, 0.84, 1.2, 1.7)
    mosquete(m, -0.95, 1.1, 1.42, 1.7)
    # barris de pólvora e caixas de balas
    barril_polvora(m, w / 2 - 0.65, 0.95)
    barril_polvora(m, w / 2 - 0.65, -0.1)
    barril_polvora(m, w / 2 - 1.5, 1.0)
    caixa_municao(m, -w / 2 + 0.8, 0.95, 1.1, 0.55)
    caixa_municao(m, -w / 2 + 0.8, -0.15, 0.1, 0.7)
    caixa_municao(m, -w / 2 + 1.5, -0.2, 0.1, 0.55)
    # parede dos fundos com prateleira de saquinhos (couro) e lampião pendurado
    m.bloco(-w / 2 + 0.2, w / 2 - 0.2, -d / 2 + 0.1, -d / 2 + 0.3, 0.1, 2.6, "madeira_escura")
    m.bloco(-1.2, 1.2, -d / 2 + 0.3, -d / 2 + 0.6, 1.3, 1.4, "madeira")
    for x in (-0.9, -0.3, 0.3, 0.9):
        m.bloco(x - 0.17, x + 0.17, -d / 2 + 0.35, -d / 2 + 0.6, 1.4, 1.75, "couro", col=False)
    m.bloco(-0.07, 0.07, 0.25, 0.39, 2.4, 3.0, "ferro_escuro", col=False)
    m.bloco(-0.2, 0.2, 0.18, 0.46, 2.0, 2.4, "lampada", col=False)


def modelo_barraca(m):
    """Barraca de feira 3,2 × 2,4: balcão e toldo listrado."""
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.bloco(sx * 1.5 - 0.1, sx * 1.5 + 0.1, sy * 1.1 - 0.1, sy * 1.1 + 0.1, 0.0, 2.6, "madeira_escura")
    m.bloco(-1.6, 1.6, -0.9, 0.5, 0.0, 0.9, "madeira")
    m.bloco(-1.7, 1.7, -1.0, 0.6, 0.9, 1.0, "madeira_escura", col=False)
    for i in range(8):
        x0 = -1.7 + i * 0.425
        m.bloco(x0, x0 + 0.425, -1.4, 1.4, 2.6, 2.75, "tecido" if i % 2 == 0 else "reboco", col=False)
    m.bloco(-0.5, -0.1, -0.6, -0.2, 1.0, 1.4, "verde", col=False)
    m.bloco(0.2, 0.6, -0.5, -0.1, 1.0, 1.3, "palha", col=False)


MODELOS = {
    "vila_casa_pequena": ("Casa pequena (voxel)", modelo_casa_pequena),
    "vila_casa_media": ("Casa média (voxel)", modelo_casa_media),
    "vila_casa_sobrado": ("Sobrado (voxel)", modelo_casa_sobrado),
    "vila_estalagem": ("Estalagem (voxel)", modelo_estalagem),
    "vila_ferraria": ("Ferraria (voxel)", modelo_ferraria),
    "vila_poco": ("Poço (voxel)", modelo_poco),
    "vila_poste": ("Poste de luz (voxel)", modelo_poste),
    "vila_cerca": ("Cerca de 4 m (voxel)", modelo_cerca),
    "vila_placa": ("Placa de rua (voxel)", modelo_placa),
    "vila_barraca": ("Barraca de feira (voxel)", modelo_barraca),
    "vila_banca_armeiro": ("Banca do armeiro (voxel)", modelo_banca_armeiro),
}


def limpar():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for bloco in (bpy.data.meshes, bpy.data.materials, bpy.data.images):
        for item in list(bloco):
            bloco.remove(item)


def exportar(id_, obj, col, extras=()):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    col.select_set(True)
    for e in extras:
        e.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.gltf(filepath=os.path.join(LOJA, id_ + ".glb"), export_format="GLB", use_selection=True, export_yup=True, export_animations=False)


CORTES = {"vila_casa_pequena": 3.0, "vila_casa_media": 3.0, "vila_casa_sobrado": 5.6, "vila_estalagem": 6.2, "vila_ferraria": 3.5}


def principal(ids=None, previa=False, exportar_glb=True):
    os.makedirs(PREVIAS, exist_ok=True)
    os.makedirs(FONTES, exist_ok=True)
    for id_, (_, fn) in MODELOS.items():
        if ids and id_ not in ids:
            continue
        limpar()
        mats = materiais()
        m = Modelo(id_, mats)
        fn(m)
        obj = m.construir()
        col = m.construir_colisao()
        col.hide_render = True
        extras = pecas_moveis(m, mats)
        if exportar_glb:
            exportar(id_, obj, col, extras)
            bpy.ops.wm.save_as_mainfile(filepath=os.path.join(FONTES, id_ + ".blend"))
        print("CASA_VILA", id_, "caixas:", len(m.verts) // 8, "colisao:", len(m.col), "portas:", len(m.portas), "janelas:", len(m.janelas), "camas:", len(m.camas), "cadeiras:", len(m.cadeiras))
        if previa:
            col.hide_render = True
            fotografar(obj, id_, "fora")
            if id_ in CORTES:
                limpar()
                mats = materiais()
                m2 = Modelo(id_, mats)
                m2.corte = CORTES[id_]
                fn(m2)
                obj2 = m2.construir()
                fotografar(obj2, id_, "dentro")


def fotografar(obj, id_, sufixo):
    import mathutils
    scene = bpy.context.scene
    try:
        scene.render.engine = "BLENDER_WORKBENCH"
    except TypeError:
        pass
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "MATERIAL"
    scene.render.resolution_x = 800
    scene.render.resolution_y = 600
    dims = max(obj.dimensions)
    cam_data = bpy.data.cameras.new("cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = dims * 1.5
    cam = bpy.data.objects.new("cam", cam_data)
    bpy.context.collection.objects.link(cam)
    scene.camera = cam
    alto = obj.dimensions.z
    cam.location = (dims * 1.0, -dims * 1.3, alto * 0.5 + dims * (1.0 if sufixo == "dentro" else 0.7))
    alvo = mathutils.Vector((0, 0, alto * 0.4))
    cam.rotation_euler = (alvo - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = os.path.join(PREVIAS, "%s_%s.png" % (id_, sufixo))
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__" or "bpy" in globals():
    _args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if os.environ.get("CASAS_VILA_NAO_EXECUTAR") != "1":
        principal(previa="--previa" in _args)
