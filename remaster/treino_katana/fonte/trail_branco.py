"""Rastro persistente em coordenadas globais. Cada trecho tem sua própria transformação."""
neve=material('Trail • branco puro','ffffff',5.2)
root_trail=empty('Trail branco • contínuo')
total=18
trechos=[]
for k in range(total):
    u=k/total
    # Seções hexagonais são visíveis de todos os ângulos. As extremidades se sobrepõem.
    vs=[(cos(j*pi/3)*r,sin(j*pi/3)*r,z) for r,z in [(1,0),(.98 if k<total-1 else .045,1)] for j in range(6)]
    fs=[(j,(j+1)%6,(j+1)%6+6,j+6) for j in range(6)]+[(5,4,3,2,1,0),(6,7,8,9,10,11)]
    parte=mesh('Trail branco %02d'%k,neve,vs,fs,root_trail)
    parte.rotation_mode='QUATERNION'
    trechos.append(parte)
def ponta(f):
    g,d,e=poses[max(1,min(f,s.frame_end))]
    return g+desloca(f)+.778*d-.061405*e
def curva(f):
    # Interpolação cúbica só sobre posições já percorridas. Inclui os dois teletransportes.
    n=int(f);u=f-n
    a,b,c,d=[ponta(min(q,quadro)) for q in (n-1,n,n+1,n+2)]
    return b+.5*u*((c-a)+u*((2*a-5*b+4*c-d)+u*(-a+3*b-3*c+d)))
anterior={}
for quadro in range(1,s.frame_end+1):
    eixo=poses[quadro][1]
    velo=min(1,(ponta(quadro)-ponta(quadro-2)).length/.55)
    cauda=[]
    for k in range(total+1):
        u=k/total
        # O fio flutua para cima em repouso, mesmo com a ponta plantada no chão.
        p=curva(quadro-(4.35-1.35*velo)*u)
        drift=-eixo*.13+Z*(.152+.055*sin(.123*quadro-4*u))+X*(.076*sin(.154*quadro-5*u))
        drift+=Y*(.087*sin(.094*quadro-4*u))
        p+=drift*u*(1-.91*velo)
        if u>0:p.z=max(.014*u,p.z)
        cauda.append(p)
    for k,ob in enumerate(trechos):
        a,b=cauda[k:k+2];d=b-a
        r=(.016+.017*velo)*(1-k/total)**.73
        q=d.to_track_quat('Z','Y')
        if k in anterior and q.dot(anterior[k])<0:q.negate()
        anterior[k]=q
        ob.location=a;ob.rotation_quaternion=q
        ob.scale=(r,r,max(.0003,d.length+.28*r))
        for caminho in ('location','rotation_quaternion','scale'):
            ob.keyframe_insert(caminho,frame=quadro)
for trecho in trechos:linear(trecho)
