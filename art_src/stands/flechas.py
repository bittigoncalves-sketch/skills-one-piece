"""Ícone da flecha na cor de cada Stand: mesma forma, matiz e saturação trocados (o brilho do desenho original fica)."""
import colorsys
from PIL import Image
o = Image.open('assets/ui/frutas/flecha_do_stand.png').convert('RGBA')
for n, matiz, sat in (('the_world', .125, .78), ('hierophant_green', .40, .72), ('magicians_red', .02, .95), ('silver_chariot', .58, .16), ('star_platinum', .72, .62),
                      ('emperor', .13, .55), ('sex_pistols', .14, .95), ('aerosmith', .04, .80), ('cream', .76, .85), ('white_album', .55, .28)):
    i = o.copy(); p = i.load()
    for y in range(i.height):
        for x in range(i.width):
            r, g, b, a = p[x, y]
            if a:
                h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
                p[x, y] = tuple(int(c * 255) for c in colorsys.hsv_to_rgb(matiz, max(s, .25) * sat if s > .08 else s, min(1, v * 1.08))) + (a,)
    i.save('assets/ui/frutas/flecha_%s.png' % n)
