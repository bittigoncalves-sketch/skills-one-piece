"""THE WORLD, HIEROPHANT GREEN e o rolo compressor (23/12/2026) — modelos próprios, só com caixas chanfradas e cor por vértice.
Peças rígidas por junta (tronco, cabeça, ombros, cotovelos, quadris, joelhos); quem anima é `src/combat/akumas/stands/stand_voxel.gd`. Frente em -Z, direita em +X.
Uso, a partir da raiz: python3 -I art_src/stands/gerar_stands.py  → assets/models/stands/{the_world,hierophant_green,rolo_compressor}.glb"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from molde import JUNTAS, Modelo
import math
# ================================================================ THE WORLD — dourado, capacete com viseira triangular, cilindros nas costas, corações verdes
# cor: (hex, brilho próprio 0..1 no canal alfa)
w = Modelo(JUNTAS, {'ouro': ('#f2b51f', 0), 'ouro_esc': ('#c98608', 0), 'claro': ('#ffd964', 0), 'verde': ('#2fa84a', .15), 'verde_esc': ('#176a35', 0), 'aco': ('#d9d6c8', 0), 'preto': ('#1c1a18', 0), 'olho': ('#ff5a3a', 1)})
w.bloco('quadril', 'ouro_esc', (0, 1.10, 0), (.46, .20, .30), baixo=.8); w.bloco('quadril', 'verde', (0, 1.19, 0), (.52, .07, .35)); w.coracao('quadril', 'verde', (0, 1.13, -.19), .20, .06)
w.bloco('tronco', 'ouro', (0, 1.33, 0), (.44, .22, .28), cima=1.1)                                      # abdômen em gomos
for y in (1.28, 1.37): w.par('tronco', 'claro', (.095, y, -.145), (.16, .075, .04))
w.bloco('tronco', 'ouro', (0, 1.63, 0), (.74, .42, .40), baixo=.72, cima=.94)
w.par('tronco', 'claro', (.175, 1.67, -.185), (.31, .24, .09), baixo=.86, r=(4, 0, -4)); w.bloco('tronco', 'ouro_esc', (0, 1.62, -.215), (.03, .34, .04))
w.par('tronco', 'ouro_esc', (.17, 1.86, .01), (.30, .10, .28), cima=.7, r=(0, 0, -14)); w.bloco('tronco', 'preto', (0, 1.90, 0), (.20, .16, .20))
w.par('tronco', 'aco', (.17, 1.66, .29), (.20, .46, .20), ch=.3); w.par('tronco', 'ouro_esc', (.17, 1.91, .29), (.14, .07, .14), ch=.3)       # cilindros
for y in (1.52, 1.78): w.par('tronco', 'verde', (.17, y, .29), (.215, .045, .215), ch=.3)
for s in (1, -1): w.tubo('tronco', 'verde_esc', [(.17 * s, 1.95, .29), (.30 * s, 2.02, .20), (.37 * s, 1.95, .02), (.34 * s, 1.80, -.17)], .05)
w.bloco('cabeca', 'ouro_esc', (0, 2.12, .01), (.33, .33, .34), cima=.9, baixo=.78); w.bloco('cabeca', 'ouro', (0, 2.30, .02), (.36, .15, .38), cima=.72)
w.bloco('cabeca', 'claro', (0, 2.25, -.175), (.30, .09, .06), cima=.5); w.bloco('cabeca', 'ouro', (0, 2.38, .03), (.08, .10, .36), cima=.6)
w.bloco('cabeca', 'ouro', (0, 2.09, -.18), (.07, .20, .06), cima=.5); w.par('cabeca', 'olho', (.085, 2.145, -.175), (.085, .03, .02), r=(0, 0, 14)); w.par('cabeca', 'preto', (.085, 2.145, -.166), (.12, .065, .02), r=(0, 0, 14))
w.par('cabeca', 'claro', (.10, 2.04, -.15), (.10, .15, .07), baixo=.6, r=(0, 20, 10)); w.bloco('cabeca', 'ouro_esc', (0, 1.99, -.15), (.13, .05, .07))
w.par('cabeca', 'ouro', (.19, 2.17, .03), (.06, .24, .22), cima=.6); w.par('cabeca', 'verde', (.205, 2.14, .03), (.05, .10, .10), ch=.3)
w.par('ombro', 'ouro', (.46, 1.83, 0), (.30, .24, .32), cima=.7); w.par('ombro', 'claro', (.50, 1.90, 0), (.24, .07, .34), cima=.7, r=(0, 0, -16)); w.par('ombro', 'ouro', (.465, 1.59, 0), (.22, .32, .23), cima=1.08)
w.par('ombro', 'verde', (.465, 1.70, 0), (.24, .045, .25)); w.par('cotovelo', 'ouro_esc', (.47, 1.40, 0), (.19, .13, .20)); w.par('cotovelo', 'claro', (.47, 1.26, 0), (.235, .24, .25), baixo=.86)
w.par('cotovelo', 'verde', (.47, 1.13, 0), (.24, .05, .25)); w.par('cotovelo', 'ouro', (.47, 1.00, -.01), (.20, .20, .22)); w.par('cotovelo', 'ouro_esc', (.47, .93, -.03), (.215, .07, .21))
w.par('cotovelo', 'ouro_esc', (.375, 1.01, -.06), (.07, .12, .09)); w.par('cotovelo', 'verde', (.585, 1.02, 0), (.03, .10, .10), ch=.3)
w.par('coxa', 'ouro', (.18, .86, 0), (.26, .48, .29), baixo=.8); w.par('coxa', 'claro', (.27, .92, 0), (.05, .30, .20), baixo=.7); w.par('coxa', 'verde', (.18, .72, 0), (.255, .045, .275))
w.par('joelho', 'ouro_esc', (.18, .57, 0), (.21, .16, .23)); w.par('joelho', 'ouro', (.18, .34, .01), (.23, .34, .25), baixo=.8); w.par('joelho', 'claro', (.18, .36, -.115), (.13, .28, .05), baixo=.7)
for s, l in ((1, 'd'), (-1, 'e')): w.coracao('joelho_' + l, 'verde', (.18 * s, .59, -.14), .19, .07)
w.par('joelho', 'verde', (.18, .17, 0), (.22, .05, .24)); w.par('joelho', 'ouro_esc', (.18, .08, -.05), (.21, .15, .36), cima=.76); w.par('joelho', 'claro', (.18, .05, -.20), (.18, .08, .10), cima=.7)
w.salvar('assets/models/stands/the_world.glb')
# ================================================================ HIEROPHANT GREEN — esguio, verde de melão com faixas claras, máscara e placas
h = Modelo(JUNTAS, {'verde': ('#2fae62', 0), 'verde_esc': ('#14713e', 0), 'menta': ('#a9f0b4', .12), 'agua': ('#5fd98f', .05), 'olho': ('#ffe66b', 1), 'preto': ('#10261b', 0), 'joia': ('#37ff9c', .9)})
h.bloco('quadril', 'verde_esc', (0, 1.10, 0), (.36, .20, .25), baixo=.75); h.bloco('quadril', 'menta', (0, 1.19, 0), (.39, .045, .28)); h.bloco('quadril', 'verde', (0, 1.06, -.13), (.16, .22, .05), baixo=.4)
h.bloco('tronco', 'verde', (0, 1.36, 0), (.32, .30, .22), cima=1.12); h.bloco('tronco', 'verde', (0, 1.65, 0), (.58, .36, .31), baixo=.68, cima=.9)
for y, l in ((1.27, .30), (1.35, .32), (1.43, .345)): h.bloco('tronco', 'agua', (0, y, 0), (l + .03, .028, .25))              # gomos
h.par('tronco', 'agua', (.145, 1.68, -.14), (.25, .22, .08), baixo=.8, r=(4, 0, -6)); h.bloco('tronco', 'joia', (0, 1.60, -.175), (.09, .13, .05), cima=.5, baixo=.5)
for i in (-1, 0, 1): h.par('tronco', 'menta', (.145, 1.68 + i * .07, -.184), (.23, .016, .014), r=(0, 0, -20)); h.par('tronco', 'menta', (.145 + i * .07, 1.68, -.184), (.016, .20, .014), r=(0, 0, -14))
h.par('tronco', 'verde_esc', (.15, 1.86, 0), (.24, .08, .23), cima=.6, r=(0, 0, -18)); h.bloco('tronco', 'preto', (0, 1.90, 0), (.15, .16, .15)); h.bloco('tronco', 'menta', (0, 1.62, .16), (.06, .44, .05))
for i in range(5): h.bloco('tronco', 'verde_esc', (0, 1.42 + i * .1, .175), (.17, .05, .06), cima=.7)
h.bloco('cabeca', 'verde', (0, 2.12, .01), (.27, .32, .30), cima=.92, baixo=.72); h.bloco('cabeca', 'verde_esc', (0, 2.30, .03), (.29, .12, .33), cima=.66)
h.bloco('cabeca', 'menta', (0, 2.31, .03), (.05, .15, .35), cima=.6); h.par('cabeca', 'agua', (.145, 2.16, .04), (.04, .26, .22), cima=.6); h.par('cabeca', 'menta', (.165, 2.10, .04), (.03, .10, .10), ch=.3)
h.bloco('cabeca', 'preto', (0, 2.17, -.135), (.24, .075, .04)); h.par('cabeca', 'olho', (.065, 2.17, -.158), (.085, .04, .02), r=(0, 0, 12)); h.bloco('cabeca', 'menta', (0, 2.05, -.14), (.19, .13, .07), baixo=.6)
for x in (-.05, 0, .05): h.bloco('cabeca', 'verde_esc', (x, 2.05, -.18), (.014, .09, .012))
h.par('ombro', 'agua', (.42, 1.83, 0), (.25, .18, .26), cima=.55); h.par('ombro', 'menta', (.43, 1.77, 0), (.24, .03, .26)); h.par('ombro', 'verde', (.45, 1.60, 0), (.15, .32, .17))
for y in (1.52, 1.60, 1.68): h.par('ombro', 'verde_esc', (.45, y, 0), (.165, .022, .185))
h.par('cotovelo', 'menta', (.47, 1.40, 0), (.15, .11, .17), ch=.3); h.par('cotovelo', 'verde', (.47, 1.24, 0), (.18, .25, .19), baixo=.8); h.par('cotovelo', 'agua', (.53, 1.25, 0), (.05, .22, .13), baixo=.5)
h.par('cotovelo', 'joia', (.47, 1.24, -.095), (.05, .12, .03), cima=.5, baixo=.5); h.par('cotovelo', 'menta', (.47, 1.11, 0), (.17, .035, .18)); h.par('cotovelo', 'verde_esc', (.47, 1.01, 0), (.13, .16, .15))
for i in (-1, 0, 1): h.par('cotovelo', 'verde', (.47 + i * .04, .90, -.02), (.034, .12, .05), baixo=.7)
h.par('coxa', 'verde', (.17, .86, 0), (.20, .48, .23), baixo=.76); h.par('coxa', 'agua', (.24, .92, 0), (.04, .30, .16), baixo=.5)
for y in (.72, .80, .88): h.par('coxa', 'verde_esc', (.172, y, 0), (.20, .02, .225))
h.par('joelho', 'menta', (.18, .58, -.03), (.16, .15, .19), cima=.7, baixo=.7); h.par('joelho', 'verde', (.18, .34, .01), (.18, .34, .20), baixo=.68); h.par('joelho', 'agua', (.18, .37, -.095), (.09, .28, .04), baixo=.4)
for y in (.22, .30): h.par('joelho', 'verde_esc', (.18, y, .01), (.17, .02, .19))
h.par('joelho', 'verde_esc', (.18, .08, -.04), (.16, .15, .30), cima=.7); h.par('joelho', 'menta', (.18, .05, -.17), (.13, .07, .08), cima=.6)
h.salvar('assets/models/stands/hierophant_green.glb')
# ================================================================ ROLO COMPRESSOR — frente em -Z, 5,4 m, apoiado em y = 0
r = Modelo({'chassi': (None, (0, 0, 0)), 'rolo': ('chassi', (0, .95, -1.75))}, {'amarelo': ('#f0b81e', 0), 'amarelo_esc': ('#b87f0c', 0), 'aco': ('#8f959b', 0), 'aco_claro': ('#c3c8cc', 0), 'preto': ('#1d1e21', 0), 'farol': ('#fff3b8', 1), 'vermelho': ('#c23427', 0)})
r.bloco('chassi', 'amarelo', (0, 1.55, .75), (1.75, .95, 2.3), cima=.94); r.bloco('chassi', 'amarelo_esc', (0, 1.02, .55), (1.85, .22, 2.9)); r.bloco('chassi', 'preto', (0, 1.6, 1.94), (1.3, .6, .08))
for y in (1.4, 1.55, 1.7): r.bloco('chassi', 'aco', (0, y, 1.99), (1.2, .06, .05))
for s in (1, -1):
    r.bloco('chassi', 'amarelo_esc', (1.12 * s, 1.1, -1.1), (.16, .32, 2.3)); r.bloco('chassi', 'amarelo', (1.12 * s, 1.0, -1.75), (.18, .55, .55)); r.bloco('chassi', 'preto', (1.23 * s, .95, -1.75), (.08, .26, .26), ch=.3)
    r.bloco('chassi', 'farol', (.55 * s, 1.85, -.42), (.24, .2, .08), ch=.3)
    for z in (-.3, 1.0): r.bloco('chassi', 'preto', (.78 * s, 2.55, z), (.09, 1.15, .09))
    for a in range(0, 180, 30): r.bloco('chassi', 'preto', (.98 * s, .72, 1.35), (.42, 1.44, .38), r=(a, 0, 0), ch=.05)              # rodas traseiras
    r.bloco('chassi', 'amarelo', (1.2 * s, .72, 1.35), (.06, .5, .5), ch=.3)
r.bloco('chassi', 'amarelo', (0, 3.16, .35), (1.95, .12, 1.75), cima=.94); r.bloco('chassi', 'preto', (0, 2.15, .75), (.7, .25, .6)); r.bloco('chassi', 'preto', (0, 2.5, 1.0), (.7, .6, .14))
r.bloco('chassi', 'preto', (0, 2.35, -.12), (.5, .07, .4), r=(-25, 0, 0)); r.bloco('chassi', 'aco', (.55, 2.35, 1.6), (.13, .8, .13), ch=.3); r.bloco('chassi', 'vermelho', (0, 1.3, -.42), (1.3, .16, .06))
for a in range(0, 180, 15): r.bloco('rolo', 'aco' if a % 30 else 'aco_claro', (0, .95, -1.75), (2.0, 1.88, .26), r=(a, 0, 0), ch=.02)
r.salvar('assets/models/stands/rolo_compressor.glb')
