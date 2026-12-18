"""Animações de descanso. Cada clipe tem entrada e saída na guarda do combate."""
esperas=[
    ('Katana_Guarda_10s',300,[]),
    ('Katana_Idle_Brincar',126,[]),
    ('Katana_Idle_Apoiar',150,[]),
    ('Katana_Idle_Sentar',210,[]),
]
def respira(t):
    return sin(2*pi*t/100)
def sentando(i,t):
    return pulse(t,13,53,155,197) if i==8 else 0.
def apoiando(i,t):
    return pulse(t,31,41,116,125) if i==7 else 0.
def repouso(i,t):
    r=respira(t)
    if i==5:
        # Respiração lenta com mudança de peso, sem mover os pés.
        return (19+2*r,-24+2.8*r,.065+.013*r,.32,-.19+.009*r,7+3*r,1+1.3*r,.02-.009*r)
    if i==6:
        # Dois floreios desenham um oito no ar. Os olhos seguem a ponta.
        keys=[(0,guard),(13,(27,10,.088,.26,-.14,11,-3,.012)),
              (24,(51,56,.12,.25,.024,20,-6,.005)),
              (34,(12,72,.046,.32,.086,5,-5,.023)),
              (43,(-51,19,-.147,.32,-.096,-16,2,.05)),
              (53,(-22,-28,-.048,.34,-.191,-10,5,.067)),
              (62,(42,-16,.089,.32,-.166,14,3,.054)),
              (71,(57,33,.11,.26,-.024,24,-2,.008)),
              (82,(-14,65,.009,.30,.056,-7,-3,.016)),
              (94,(-45,23,-.16,.27,-.096,-18,2,.03)),
              (107,(5,10,.03,.26,-.138,0,3,.052)),(126,guard)]
    elif i==7:
        # Inclinação final fixa. Durante o descanso, a lâmina serve de apoio.
        alto=(0,-90,0,.20,-.24,10,11,.065)
        keys=[(0,guard),(15,(7,-44,.04,.31,-.15,10,1,.01)),
              (25,(1,-77,.02,.244,-.12,10,0,.02)),
              (31,(0,-90,.0,.207,-.15,10,3,.03)),(41,alto),
              (76,(0,-90,.0,.2,-.23,6,14,.077)),(116,alto),
              (125,(0,-90,.0,.207,-.15,10,3,.03)),
              (136,(9,-55,.026,.294,-.131,11,0,.006)),(150,guard)]
    else:
        # O cabo desce junto com o quadril e a lâmina repousa transversalmente.
        colo=(73,2,.031,.262,-.322,-4,4,.02)
        keys=[(0,guard),(12,(34,3,.074,.284,-.137,1,10,.09)),
              (32,(58,14,.08,.31,-.093,-4,18,.125)),
              (53,(72,5,.042,.269,-.21,-4,6,.02)),(68,colo),
              (103,(74,1,.03,.263,-.321,-4,6,.02)),(144,colo),
              (155,(72,6,.05,.27,-.21,-4,8,.022)),
              (177,(58,14,.08,.31,-.093,-4,18,.125)),
              (197,(34,3,.074,.284,-.137,1,10,.09)),(210,guard)]
    k=interpolate(keys,t)
    k[6]+=1.65*r*pulse(t,6,24,duration-24,duration)
    return k

def olhar(i,t,az,el):
    if i==5:return (12*pulse(t,39,74,99,133)-14*pulse(t,164,195,222,259),1.1*respira(t))
    if i==6:return (.52*az*pulse(t,0,13,107,126),-.23*el*pulse(t,0,13,107,126))
    if i==7:return (-12*pulse(t,56,75,95,118),13*pulse(t,27,48,105,132))
    return (-25*pulse(t,26,60,112,151),18*pulse(t,6,38,54,83)-11*pulse(t,74,98,122,144)+15*pulse(t,154,177,181,207))
