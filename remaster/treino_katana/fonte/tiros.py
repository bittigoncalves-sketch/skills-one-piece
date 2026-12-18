"""Traçantes e alvos das quatro habilidades do mosquete."""
treino(4.5)
ouro=material('Pólvora','ff890c',3)
raio=material('Descarga','037aff',4)
for i,(_,_,start) in enumerate(tracks):
    end=start+clips[i][1]
    def local(x,y,z=0):return V((x,-y,z))
    ps=[[local(0,d) for d in [1.95,2.95,3.95]],[local(x,3.82) for x in [-1,0,1]],[local(0,1.94)],[local(0,3.91)]][i]
    objs=[alvo('Alvo '+str(j+1),p) for j,p in enumerate(ps)]
    for ob in objs:visible(ob,start,end-1)
    for j,h in enumerate(clips[i][2]):
        t=start+h;p=ps[j%len(ps)]
        col=ouro if i==1 else raio if i==3 else aqua
        choque(objs[j%len(ps)],t,p,1.73 if i==3 or i==2 and j==1 else .82,col)
        if i==2:
            # Desenhar o movimento a partir das poses reais da baioneta e da coronha.
            rows=[]
            for f in range(t-5,t+3):
                s.frame_set(f);m=nodes['Weapon_R'].matrix_world
                rows.append((m@V((0,.15 if j==2 else -.72,0)),m@V((0,.49 if j==2 else -1.07,.02))))
            visible(ribbon('Varredura',aqua,rows),t-1,t+3)
            continue
        if i==0 and j>0:continue
        f=start+strikes[i][j]
        s.frame_set(f)
        b=nodes['Weapon_R'].matrix_world@V((0,-.84,.04))
        dest=ps[-1 if not i else j]+Z*.93
        finish=start+clips[i][2][-1] if not i else t
        for h in range(3):
            trail=cube('Traçante',[white,col,col][h],b,(.027,.026,.73 if i!=3 else 1.18))
            trail.rotation_euler=(dest-b).to_track_quat('Z','Y').to_euler()
            for dt,u,k in [(f-1,0,0),(f,.03,1),(finish,1,1),(finish+1,1,0)]:
                key(trail,dt,b.lerp(dest,u)+Z*(h*.024),k=k)
        for j1 in range(7):
            o=cube('Fumaça',grid,b,(.12,.125,.16))
            for dt,k in [(-1,0),(2,.96),(11,0)]:key(o,f+dt,b+V((.08*sin(j1),-.03*j1,.02*dt*(1+j1*.5))),(.4*j1,.22*dt,0),k)
        if i==3:
            for j1 in range(8):
                pts=[b.lerp(dest,q/12)+V((.19*sin(q+j1),0,.16*cos(q*3+j1)))*sin(q*pi/12) for q in range(13)]
                fita('Raio',white if j1%2 else raio,pts,.045,f+j1,t+1)
            for j1 in range(3):
                ring=empty('Carga elétrica');arc('Anel',ring,.36+j1*.11,.037,0)
                for dt,k in [(-14,0),(-5,.58),(0,1),(5,0)]:key(ring,f+dt,b+Y*(.17*j1),(pi/2,0,dt*.1),k=k)
            for z,row in enumerate(['0111110','1111111','1001001','1001001','0111110','0010100']):
                for x,c in enumerate(row):
                    if c=='1':visible(cube('Trovão',white if z<4 else raio,dest+V((-.47,(x-3)*.117,.127*(4-z))),(.125,.123,.13)),t,t+8)
tela(4.5,'visualizar_mosquete')
