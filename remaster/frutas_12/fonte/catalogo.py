# Ordem da prancha. A tecla de exibição de toda transformação é F.
fichas = {
'atsu':('ZXCF','Explosão Térmica|Lâmina Incandescente|Campo de Superaquecimento|Corpo de Calor','ef3210 ff9800 fff57a','tiro corte campo corrida'),
'bara':('ZXCV','Lâminas Dispersas|Giro Desmembrado|Lâminas Cruzadas|Chuva de Retalhos','f9285d ff6786 fff4ef','leque giro cruz chuva'),
'batto':('ZXCF','Mordida Vampírica|Rajada Sombria|Enxame de Morcegos|Transformação Vampírica','350d41 e30054 ff387c','mordida tiro bando asas'),
'gasu':('ZXCF','Nuvem Tóxica|Explosão Gasosa|Paralisia Asfixiante|Forma Gasosa','6320c9 b848ff 6fe4ff','bruma estouro prender flutuar'),
'mochi':('ZXCVF','Punho Elástico de Mochi|Lanças de Mochi|Domínio Pegajoso|Metralhadora de Mochi|Corpo de Mochi','c26ba6 ffbee6 fff5fd','soco terra campo combo massa'),
'noro':('ZXCV','Tiro Noro Noro|Anel de Lentidão|Marcação Noro Noro|Explosão de Tempo','ab21f2 f957ff ffe4ff','tiro anel apontar relogio'),
'numa':('ZXCV','Prisão de Pântano|Jato Lamacento|Mergulho no Pântano|Monstro do Pântano','493116 86720e c9b438','prender bruma mergulho evocar'),
'ori':('ZXCV','Algemas Negras|Gaiola de Ferro|Correntes de Repressão|Prisão Absoluta','4a216e 9b49ff f5bcff','tiro terra puxar selar'),
'oto':('ZXCV','Onda Sonora|Explosão Sônica|Projéteis Musicais|Onda Sônica Massiva','5e3cf5 bb61ff f6ecff','onda estouro notas grande'),
'shiro':('FXCF','Castelo Humano|Muralha do Castelo|Canhões da Fortaleza|Castelo Gigante','8b1738 ffb531 fff3a3','forte muro canhao gigante'),
'susu':('ZXCF','Nuvem de Fuligem|Corvos de Fuligem|Cúpula de Sufocação|Corpo de Fuligem','201628 673b87 d584ff','bruma bando cupula sombra'),
'yuki':('ZXCF','Rajada de Neve|Pilar Congelante|Nevasca|Forma de Neve','316ae8 72d6ff f0ffff','bruma terra giro gelo')}
def lista(nome):
    teclas,titulos,_,poses=fichas[nome]
    return zip(teclas,titulos.split('|'),poses.split())
def slug(nome):return nome+'_'+nome
