"""Malhas locais em metros. Z vertical e frente em -Y. Uma peça por movimento independente."""
import bpy, math, random, numpy as np
from math import pi,sin,cos,sqrt,radians as rad,tau
from mathutils import Vector as V,Matrix as M,Quaternion as Q
X,Y,Z=V((1,0,0)),V((0,1,0)),V((0,0,1))
O=V((0,0,0))
def rot(a=0,b=0,c=0):return Q(Z,rad(c))@Q(Y,rad(b))@Q(X,rad(a))
def unit(v):return V(v).normalized()
def lin(h):
    return [((int(h[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4)]
def mat(h):
    if h in bpy.data.materials:return bpy.data.materials[h]
    m=bpy.data.materials.new(h); m.use_nodes=True
    rgb=(*lin(h),1);m.diffuse_color=rgb
    n=m.node_tree.nodes.get('Principled BSDF')
    n.inputs['Base Color'].default_value=rgb
    n.inputs['Roughness'].default_value=.28 if '+' in h or '#' in h else .47
    if '#' in h:n.inputs['Metallic'].default_value=.65
    if '+' in h:
        n.inputs['Emission Color'].default_value=rgb
        n.inputs['Emission Strength'].default_value=float(h.split('+')[1])
    return m
def vec(r):return V((r,r,r)) if isinstance(r,(float,int)) else V(r)
GROSSO=[1.0]      # rework: multiplica o raio de todo traço (linha, arco, elo)
class G:
    def __init__(self):self.v=[];self.f=[];self.cols=[];self.smooth=[]
    def add(self,v,f,h,s=False):
        o=len(self.v);self.v.extend(v)
        self.f.extend(tuple(o+i for i in face) for face in f)
        self.cols.extend(h if isinstance(h,list) else [h]*len(f)); self.smooth.extend([s]*len(f))
        return self
    def put(self,g,p=O,q=Q(),s=1):
        self.add([V(p)+q@(V(a)*vec(s)) for a in g.v],g.f,g.cols)
        self.smooth[-len(g.f):]=g.smooth
        return self
    def box(self,p,size,h,q=Q(),bevel=.055):
        # Oito lados, com bisel também na tampa.
        a,b,c=vec(size)/2;d=min(a,b,c)*bevel*2
        v=[]
        for z,e in [(-c,d*.72),(-c+d,0),(c-d,0),(c,d*.72)]:
            u,w=a-e,b-e;l=d-e
            v += [V(p)+q@V((x,y,z)) for x,y in [(u-l,w),(-u+l,w),(-u,w-l),(-u,-w+l),(-u+l,-w),(u-l,-w),(u,-w+l),(u,w-l)]]
        return self.grid(v,8,4,h)
    def grid(self,v,n,m,h,s=False):
        f=[tuple(reversed(range(n)))]
        for j in range(m-1):
            for i in range(n):
                a=j*n+i;b=j*n+(i+1)%n
                f.append((a,b,b+n,a+n))
        f.append(tuple(range(len(v)-n,len(v))))
        return self.add(v,f,h,s)
    def ball(self,p,r,h,n=12,q=Q(),smooth=True):
        rings=max(4,n//2);v=[]
        for j in range(rings+1):
            a=(j/rings-.5)*(pi-.06)
            for i in range(n):
                b=tau*i/n
                v.append(V(p)+q@(V((cos(a)*cos(b),cos(a)*sin(b),sin(a)))*vec(r)))
        return self.grid(v,n,rings+1,h,smooth)
    def tube(self,pts,r,h,n=8,smooth=True):
        pts=list(map(V,pts));v=[];axis=None
        for i,p in enumerate(pts):
            t=unit(pts[min(len(pts)-1,i+1)]-pts[max(i-1,0)])
            if axis is None:axis=t.orthogonal().normalized()
            axis=unit(axis-t*axis.dot(t));y=t.cross(axis)
            w=(r[i] if isinstance(r,list) else r)*GROSSO[0]
            v.extend(p+max(.00004,w)*(axis*cos(tau*k/n)+y*sin(tau*k/n)) for k in range(n))
        return self.grid(v,n,len(pts),h,smooth)
    def line(self,a,b,r,h,n=10):return self.tube([a,b],r,h,n,False)
    def arc(self,p,r,w,h,q=Q(),start=0,end=tau,n=48,dy=0):
        return self.tube([V(p)+q@V((r*cos(t),r*sin(t),dy*i/n)) for i in range(n+1) for t in [start+(end-start)*i/n]],w,h,6)
    def prism(self,pts,d,h):
        # Polígono no plano XZ, extrudido na profundidade.
        pts=list(pts)
        if sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(pts,pts[1:]+pts[:1]))<0:pts.reverse()
        return self.grid([(x,y,z) for y in (d/2,-d/2) for x,z in pts],len(pts),2,h)
    def make(self,name,col):
        mesh=bpy.data.meshes.new(name);mesh.from_pydata(self.v,[],self.f)
        colors=list(dict.fromkeys(self.cols))
        for c in colors:mesh.materials.append(mat(c))
        mesh.polygons.foreach_set('material_index',np.array([colors.index(c) for c in self.cols],np.int32))
        mesh.polygons.foreach_set('use_smooth',np.array(self.smooth,bool))
        mesh.update();ob=bpy.data.objects.new(name,mesh);col.objects.link(ob)
        return ob
