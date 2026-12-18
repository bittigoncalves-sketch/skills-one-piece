#!/usr/bin/env python3
"""Bloco inicial editável da Alvida para revisão no Blockbench; frente = -Z.

A fonte está em unidades do Blockbench. Não instala o modelo no jogo: o rig,
maça, proporções, animações e render ainda precisam de revisão na ferramenta.
"""
import base64
import io
import json
import uuid
from pathlib import Path
from PIL import Image, ImageDraw

AQUI = Path(__file__).resolve().parent
CORES = {
    'pele': '#e4a47f', 'pele_sombra': '#b87860', 'pele_clara': '#f3c09b',
    'vinho': '#6f1f35', 'vinho_escuro': '#4c1726', 'vinho_claro': '#923047',
    'rosa': '#d578a0', 'rosa_claro': '#e395b6', 'rosa_escuro': '#b6567d',
    'dourado': '#e1ac37', 'ouro_claro': '#f5d176', 'ouro_sombra': '#a76d1e',
    'roxo': '#4c275a', 'roxo_claro': '#6b3d76', 'preto': '#1b1a20',
    'cabelo': '#25232b', 'cabelo_luz': '#37313d', 'branco': '#e7dce0',
    'branco_sombra': '#bdb3c0', 'olho': '#f7f1e6', 'dente': '#f2e9e1',
    'boca': '#5a1022', 'vermelho': '#8f273d', 'bota': '#29202a',
    'cabo': '#5b3428', 'cabo_claro': '#8b523b', 'ferro': '#4f505b',
    'ferro_claro': '#9694a5', 'ferro_escuro': '#33323c',
}
cores = list(CORES)
im = Image.new('RGBA', (128, 128), (0, 0, 0, 0))
draw = ImageDraw.Draw(im)
for i, cor in enumerate(cores):
    x, y = (i % 8) * 16, (i // 8) * 16
    draw.rectangle((x, y, x + 15, y + 15), fill=CORES[cor])
buf = io.BytesIO()
im.save(buf, format='PNG')
source = 'data:image/png;base64,' + base64.b64encode(buf.getvalue()).decode()

def uid():
    return str(uuid.uuid4())

elements = []
groups = {}
def group(name, origin, parent=None):
    obj = {'name': name, 'origin': origin, 'rotation': [0, 0, 0], 'color': 0,
           'visibility': True, 'locked': False, 'export': True, 'isOpen': True,
           'uuid': uid(), 'children': []}
    groups[name] = obj
    if parent:
        groups[parent]['children'].append(obj)
    return obj

def box(name, bone, a, b, color):
    i = cores.index(color)
    x, y = (i % 8) * 16 + 2, (i // 8) * 16 + 2
    ident = uid()
    face = {'uv': [x, y, x + 10, y + 10], 'texture': 0}
    elements.append({'name': name, 'box_uv': False, 'rescale': False, 'locked': False,
                     'from': a, 'to': b, 'autouv': 0, 'color': 0, 'origin': groups[bone]['origin'],
                     'rotation': [0, 0, 0], 'faces': {f: dict(face) for f in ('north','east','south','west','up','down')},
                     'uuid': ident})
    groups[bone]['children'].append(ident)

# Eixos e ossos nomeados como no personagem existente. A referência está em T;
# as animações do jogo precisarão de adaptação explícita antes da integração.
group('body', [0, 13, 0])
group('torso', [0, 27, 0], 'body')
group('head', [0, 27, 0], 'body')
group('right_arm', [-9, 25, 0], 'body')
group('left_arm', [9, 25, 0], 'body')
group('right_leg', [-3.5, 13, 0], 'body')
group('left_leg', [3.5, 13, 0], 'body')
group('itemMainHand', [-17, 25, 0], 'right_arm')
group('maca_referencia', [27, 0, 0])

# Tronco largo: roupa rosa, volume frontal e costas do casaco.
box('tronco_blusa', 'torso', [-7.7, 13, -3.6], [7.7, 25, 4], 'rosa')
box('abdomen_frontal', 'torso', [-7.0, 15, -5.2], [7.0, 21.8, -3.3], 'rosa')
box('abdomen_centro', 'torso', [-6.0, 15, -5.6], [6.0, 20.2, -5.1], 'rosa_claro')
box('gola_pele', 'torso', [-3.8, 23, -4.2], [3.8, 26.2, -3.2], 'pele')
box('decote_esquerda', 'torso', [-6.3, 22.3, -4.5], [-0.3, 24.4, -3.4], 'rosa_claro')
box('decote_direita', 'torso', [0.3, 22.3, -4.5], [6.3, 24.4, -3.4], 'rosa_claro')
box('laco_centro', 'torso', [-0.7, 21.5, -5], [0.7, 23, -4.3], 'vermelho')
box('laco_lado_d', 'torso', [-2.3, 21.4, -4.8], [-0.7, 23, -4.3], 'vermelho')
box('laco_lado_e', 'torso', [0.7, 21.4, -4.8], [2.3, 23, -4.3], 'vermelho')
box('laco_cauda_d', 'torso', [-1.3, 18.7, -4.8], [-0.4, 21.5, -4.3], 'vermelho')
box('laco_cauda_e', 'torso', [0.4, 18.7, -4.8], [1.3, 21.5, -4.3], 'vermelho')
box('faixa_roxa', 'torso', [-8.0, 11.8, -5.2], [8.0, 15.0, 4.3], 'roxo')
box('faixa_friso', 'torso', [-7.8, 13.7, -5.4], [7.8, 14.3, -5.1], 'roxo_claro')
box('fivela_ouro', 'torso', [-1.7, 12.0, -5.8], [1.7, 15.0, -5.1], 'dourado')
box('fivela_centro', 'torso', [-1.0, 12.6, -6.0], [1.0, 14.4, -5.75], 'roxo')
box('ponta_faixa', 'torso', [4.3, 7.0, -5.9], [7.1, 12.8, -5.0], 'roxo')
box('ponta_faixa_brilho', 'torso', [4.4, 7.0, -6.1], [5.0, 12.8, -5.8], 'roxo_claro')
box('casaco_costas', 'torso', [-9.2, 8, 3.4], [9.2, 25, 5.3], 'vinho')
for lado in (-1, 1):
    label = 'd' if lado < 0 else 'e'
    x0, x1 = ([-9.3, -7.2] if lado < 0 else [7.2, 9.3])
    box('casaco_lateral_' + label, 'torso', [x0, 7.0, -3.1], [x1, 25.1, 5.4], 'vinho')
    box('casaco_aba_' + label, 'torso', [x0, 6.8, -4.3], [x1, 22.6, -2.8], 'vinho')
    tx0, tx1 = ([-7.65, -7.05] if lado < 0 else [7.05, 7.65])
    box('vivo_dourado_' + label, 'torso', [tx0, 7, -4.65], [tx1, 24.5, -4.2], 'dourado')
    box('barra_lateral_' + label, 'torso', [x0, 6.5, -4.5], [x1, 7.3, 5.5], 'dourado')
    for k, y in enumerate((9, 11.5, 14, 16.5, 19)):
        bx = -8.6 if lado < 0 else 8.0
        box(f'botao_{label}_{k}', 'torso', [bx, y, -4.6], [bx + 0.6, y + 0.7, -4.25], 'ouro_claro')
box('barra_costas', 'torso', [-9.3, 6.5, 4.8], [9.3, 7.3, 5.5], 'dourado')

# Cabeça e cabelos: camadas para formar o contorno do cabelo na frente e costas.
box('cabeca', 'head', [-5, 27, -3.5], [5, 34.7, 3.7], 'pele')
box('queixo', 'head', [-4, 26.5, -3.7], [4, 28, -2.8], 'pele_sombra')
box('nariz', 'head', [-0.65, 30, -4.6], [0.65, 31.8, -3.3], 'pele_clara')
box('cabelo_costas', 'head', [-6.7, 24.0, 2.6], [6.7, 34.3, 5.2], 'cabelo')
box('cabelo_ponta_central', 'head', [-3.7, 22.2, 3.2], [3.7, 25.3, 5.3], 'preto')
for side in (-1, 1):
    label = 'd' if side < 0 else 'e'
    x0, x1 = ([-6.7, -4.6] if side < 0 else [4.6, 6.7])
    box('cabelo_lateral_' + label, 'head', [x0, 25, -2.8], [x1, 34.5, 4.4], 'cabelo')
    box('cabelo_franja_' + label, 'head', [x0, 32.0, -4.0], [x1, 35.0, -2.7], 'preto')
    box('cabelo_baixo_' + label, 'head', [x0, 23.3, 0.2], [x1, 27, 4.8], 'cabelo_luz')
    ex0, ex1 = ([-3.9, -1.0] if side < 0 else [1.0, 3.9])
    box('olho_' + label, 'head', [ex0, 31.5, -3.9], [ex1, 32.65, -3.45], 'olho')
    px = -2.4 if side < 0 else 1.7
    box('pupila_' + label, 'head', [px, 31.5, -4.05], [px + 0.75, 32.6, -3.85], 'preto')
    box('sobrancelha_' + label, 'head', [ex0, 32.75, -4.05], [ex1, 33.2, -3.8], 'preto')
    bx = -5.7 if side < 0 else 5.1
    box('brinco_' + label, 'head', [bx, 28.0, -3.6], [bx + 0.65, 29.4, -3.0], 'dourado')
box('boca', 'head', [-3.4, 28.4, -4.0], [3.4, 29.5, -3.5], 'boca')
box('dentes', 'head', [-3.0, 29.0, -4.1], [3.0, 29.5, -3.95], 'dente')
box('labio', 'head', [-2.5, 28.3, -4.15], [2.5, 28.55, -3.95], 'vermelho')

# Chapéu claro com borda dourada, coroa vinho e pluma branca.
box('chapeu_aba', 'head', [-8.2, 34, -5.5], [8.2, 35.5, 6.0], 'branco')
box('chapeu_borda_frente', 'head', [-8.2, 34.5, -5.8], [8.2, 35.1, -5.4], 'dourado')
box('chapeu_aba_d', 'head', [-8.5, 35, -4], [-7.3, 37, 4.8], 'branco_sombra')
box('chapeu_aba_e', 'head', [7.3, 35, -4], [8.5, 37, 4.8], 'branco_sombra')
box('chapeu_coroa', 'head', [-4.3, 35.4, -2.5], [4.3, 39, 4.1], 'branco')
box('chapeu_faixa', 'head', [-5.4, 35.3, -3.6], [5.4, 36.7, 4.7], 'vermelho')
box('chapeu_detalhe_frente', 'head', [-5.4, 35.25, -3.9], [5.4, 35.75, -3.5], 'dourado')
for i, (x, y, z, sx, sy, sz) in enumerate([(4.2,37,1,1.5,2,1.5),(5.2,38.4,1,1.5,2,1.5),(6.3,39.6,1,1.5,2,1.5),(7.4,39.3,1,1.5,1.6,1.5),(8.3,38.5,1,1.3,1.6,1.5)]):
    box('pluma_%02d' % i, 'head', [x,y,z], [x+sx,y+sy,z+sz], 'branco')

# Braços horizontais como na ficha; ombreiras e punhos fazem parte de cada osso.
for side, bone in [(-1, 'right_arm'), (1, 'left_arm')]:
    lo, hi = ([-16.0, -8.2] if side < 0 else [8.2, 16.0])
    box('manga_' + bone, bone, [lo,22.5,-2.5], [hi,26.4,2.8], 'vinho')
    a,b = ([-12.1,-11.2] if side < 0 else [11.2,12.1])
    box('faixa_manga_' + bone, bone, [a,22.4,-2.7], [b,26.5,3.0], 'dourado')
    a,b = ([-17.9,-15.4] if side < 0 else [15.4,17.9])
    box('mao_' + bone, bone, [a,22.4,-2.4], [b,26.1,2.5], 'pele')
    a,b = ([-11,-8] if side < 0 else [8,11])
    box('ombreira_' + bone, bone, [a,26.0,-3.0], [b,27.4,3.2], 'dourado')
    for j in range(4):
        z = -2.5 + j*1.4
        box('franja_ombreira_%s_%d' % (bone,j), bone, [a,24.9,z], [b,26.1,z+0.8], 'ouro_sombra')

for side,bone in [(-1,'right_leg'),(1,'left_leg')]:
    a,b = ([-6.5,-0.5] if side < 0 else [0.5,6.5])
    box('calcao_' + bone, bone, [a,6,-3], [b,12.1,3.3], 'branco')
    box('joelho_' + bone, bone, [a+0.6,4.7,-2.7], [b-0.6,6.3,2.8], 'pele')
    box('bota_' + bone, bone, [a+0.3,0,-3.8], [b-0.3,4.9,3.1], 'bota')
    box('sola_' + bone, bone, [a,0,-4.5], [b,1.3,3.3], 'preto')
    box('cinto_bota_' + bone, bone, [a+0.2,3,-4], [b-0.2,4.0,-3.5], 'cabo')
    cx=(a+b)/2
    box('fivela_bota_' + bone, bone, [cx-1,2.8,-4.2], [cx+1,4.1,-3.8], 'dourado')
    box('fivela_bota_centro_' + bone, bone, [cx-0.5,3.1,-4.3], [cx+0.5,3.8,-4.15], 'preto')

# Maça separada na ficha; ainda não presa à mão para evitar duplicação no jogo.
box('maca_cabo', 'maca_referencia', [26,2,-0.8], [28,23,0.8], 'cabo')
for i,y in enumerate((4,8,12,16,20)):
    box('maca_faixa_%d'%i, 'maca_referencia', [25.8,y,-1], [28.2,y+0.7,1], 'cabo_claro')
box('maca_base', 'maca_referencia', [25.5,0,-1.3], [28.5,2,1.3], 'ferro')
box('maca_cabeca', 'maca_referencia', [22,22,-4.8], [32,31,4.8], 'ferro')
box('maca_cabeca_centro', 'maca_referencia', [23,23,-5.4], [31,30,-4.7], 'ferro_escuro')
for i, (x,y) in enumerate(((24,24),(29,24),(24,28),(29,28),(26.5,26))):
    box('espinho_frente_%d'%i, 'maca_referencia', [x-0.8,y-0.8,-6.4], [x+0.8,y+0.8,-5.0], 'ferro_claro')
for side in (-1,1):
    a,b = ([20.7,22.2] if side < 0 else [31.8,33.3])
    box('espinho_lateral_%d'%side, 'maca_referencia', [a,25,-1.0], [b,27,1.0], 'ferro_claro')
box('espinho_topo', 'maca_referencia', [26,30.8,-1], [28,33,1], 'ferro_claro')

# Reforço da silhueta e do rosto em degraus, seguindo a ficha frontal.
for side in (-1, 1):
    label = 'd' if side < 0 else 'e'
    # A base do casaco abre mais do que os ombros.
    a,b = ([-10.0,-8.8] if side < 0 else [8.8,10.0])
    box('casaco_abertura_baixa_'+label, 'torso', [a,6.5,-3.3], [b,12.5,5.3], 'vinho_escuro')
    box('barra_abertura_'+label, 'torso', [a,6.5,-3.5], [b,7.3,5.4], 'dourado')
    # Mechas assimétricas atrás dos ombros dão profundidade ao cabelo.
    a,b = ([-6.4,-4.9] if side < 0 else [4.9,6.4])
    for k in range(4):
        z = 0.3 + k*1.0
        box('mecha_%s_%d'%(label,k), 'head', [a,22.7+(k%2)*0.6,z], [b,29.5,z+0.9], 'cabelo' if k%2 else 'preto')
    # Sobrancelhas inclinadas em pequenos degraus em direção ao nariz.
    for k in range(4):
        x = -3.9 + k*0.73 if side < 0 else 1.0 + k*0.73
        y = 33.0 - k*0.20 if side < 0 else 32.4 + k*0.20
        box('sobrancelha_inclinada_%s_%d'%(label,k), 'head', [x,y,-4.18], [x+0.78,y+0.4,-3.99], 'preto')

# Sorriso largo escalonado, com dentes separados e cantos voltados para cima.
box('sorriso_fundo', 'head', [-3.45,28.45,-4.22], [3.45,29.45,-4.05], 'boca')
for i in range(8):
    x=-3.12+i*0.78
    box('dente_%02d'%i, 'head', [x,28.96,-4.34], [x+0.68,29.44,-4.20], 'dente')
for side in (-1,1):
    a,b=([-3.9,-3.25] if side < 0 else [3.25,3.9])
    box('sorriso_canto_%d'%side, 'head', [a,29.05,-4.30], [b,29.65,-4.12], 'boca')

model = {'meta': {'format_version':'4.0', 'model_format':'free', 'box_uv':False},
         'name':'Alvida boss — rascunho para revisão', 'model_identifier':'alvida_boss',
         'resolution': {'width':128, 'height':128}, 'elements': elements,
         'outliner':[groups['body'],groups['maca_referencia']], 'animations':[],
         'textures':[{'path':'', 'name':'alvida_paleta.png', 'folder':'', 'namespace':'', 'id':'0',
                      'width':128, 'height':128, 'uv_width':128, 'uv_height':128, 'particle':False,
                      'layers_enabled':False, 'use_as_default':True, 'render_mode':'default',
                      'visible':True, 'internal':True, 'saved':True, 'uuid':uid(), 'source':source}]}
if __name__ == '__main__':
    (AQUI / 'alvida_boss_rascunho.bbmodel').write_text(json.dumps(model, ensure_ascii=False, separators=(',',':')))
    im.save(AQUI / 'alvida_paleta_rascunho.png')
    print('RASCUNHO', len(elements), 'elementos;', len(groups), 'grupos; sem animação nem integração')
