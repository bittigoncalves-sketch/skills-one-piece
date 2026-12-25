// Prévia ortográfica. A geometria vem das malhas deformadas, amostradas pelo Blender.
// Compilar com g++ -std=c++17 -O3 -fopenmp ficha.cpp -o /tmp/oficiais-run/ficha
#include <algorithm>
#include <cmath>
#include <vector>
#include <cstdio>
#include <cstdlib>
using namespace std;
struct V {
 float x,y,z;
 V operator+(V b)const{return {x+b.x,y+b.y,z+b.z};}
 V operator-(V b)const{return {x-b.x,y-b.y,z-b.z};}
 V operator*(float f)const{return {x*f,y*f,z*f};}
 float dot(V a)const{return x*a.x+y*a.y+z*a.z;}
 V cross(V b)const{return {y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x};}
 V unit()const{return *this*(1.f/sqrtf(1e-20f+dot(*this)));}
};
struct Face{int i,j,k;};
struct Mat{V rgb;float em,metal;};
struct Basis{
 V x,y,z,c;
 float s;
 int w,h;
 V project(V p)const{p=p-c;return {p.dot(x)*s+.5f*w,p.dot(y)*s+.5f*h,p.dot(z)*s};}
 V point(float i,float j,float d)const{return c+(x*(i-w*.5f)+y*(j-h*.5f)+z*d)*(1/s);}
};
Basis camera(float az,float el,float size,V c,int w,int h){
 az*=.0174532925f;el*=.0174532925f;
 V x={cosf(az),sinf(az),0},z={sinf(az)*cosf(el),-cosf(az)*cosf(el),sinf(el)};
 return {x,x.cross(z),z,c,w/size,w,h};
}
const int W=1250,H=1250,S=1536,R=5,A=W/R,B=H/R;
vector<V> v,proj,norm,img(W*H),glow(A*B),tmp(A*B);
vector<Face> tri;
vector<Mat> mat;
vector<float> depth(W*H),shadow(S*S);
vector<int> indexbuf(W*H);
vector<unsigned char> bytes(W*H*3);
void raster(Basis cam, vector<float>&buf,bool mainPass){
 fill(buf.begin(),buf.end(),-1e5f);
 for(int i=0;i<(int)v.size();i++)proj[i]=cam.project(v[i]);
 for(int k=0;k<(int)tri.size();k++){
  auto f=tri[k]; V a=proj[f.i],b=proj[f.j],c=proj[f.k],u=b-a,t=c-a;
  float det=u.x*t.y-t.x*u.y;
  if(det>=-.0001f)continue;
  int x0=max(0,int(ceilf(min(a.x,min(b.x,c.x))))),x1=min(cam.w-1,int(max(a.x,max(b.x,c.x))));
  int y0=max(0,int(ceilf(min(a.y,min(b.y,c.y))))),y1=min(cam.h-1,int(max(a.y,max(b.y,c.y))));
  if(mainPass)norm[k]=(v[f.j]-v[f.i]).cross(v[f.k]-v[f.i]).unit();
  float inv=1.f/det;
  for(int j=y0;j<=y1;j++)for(int i=x0;i<=x1;i++){
   float px=i-a.x,py=j-a.y;
   float r=(px*t.y-py*t.x)*inv,s=(py*u.x-px*u.y)*inv;
   if(r<-.0001f||s<-.0001f||r+s>1.0001f)continue;
   float z=a.z+r*u.z+s*t.z;
   int idx=j*cam.w+i;
   if(z>buf[idx]){buf[idx]=z;if(mainPass)indexbuf[idx]=k;}
  }
 }
}
float sat(float x){return clamp(x,0.f,1.f);}
float smooth(float x){x=sat(x);return x*x*(3-2*x);}
float sq(float x){return x*x;}
// O enquadramento é calculado após a reimportação das malhas.
void render(float a,float e){
 Basis test=camera(a,e,W,{0,0,0},W,H);
 float x=1e6,X=-1e6,y=x,Y=X,z=x,Z=X;
 for(auto p:v){V u=test.project(p);x=min(x,u.x);X=max(X,u.x);y=min(y,u.y);Y=max(Y,u.y);z=min(z,u.z);Z=max(Z,u.z);}
 float w=max(X-x,Y-y)*1.08f;
 V c=test.point((X+x)*.5f,(Y+y)*.5f,(Z+z)*.5f);
 Basis cam=camera(a,e,w,c,W,H),key=camera(a-32,52,w*1.9f,c,S,S);
 raster(key,shadow,false);
 raster(cam,depth,true);
 V rim=V{-.74f,.86f,.77f}.unit(),halfway=(key.z+cam.z).unit();
 float offsets[16][2];
 for(int k=0;k<16;k++){float r=sqrtf((k+.5f)/16);offsets[k][0]=r*cosf(k*2.4f);offsets[k][1]=r*sinf(k*2.4f);}
 // Sombra filtrada, luz rebatida e contorno de recorte.
 #pragma omp parallel for schedule(dynamic,8)
 for(int j=0;j<H;j++)for(int i=0;i<W;i++){
  int t=j*W+i;float d=depth[t];
  V p=cam.point(i,j,d),normal={0,0,1};
  bool ground=d<-1e4f;
  if(ground){
   p=cam.point(i,j,0);p=p-cam.z*(p.z/cam.z.z);
  }else normal=norm[indexbuf[t]];
  V q=key.project(p);
  float occ=0;
  if(q.x>23&&q.x<S-23&&q.y>23&&q.y<S-23){
   for(auto &o:offsets){
    float r=ground?13.f:3.3f;
    float gap=shadow[int(q.y+o[1]*r+.5f)*S+int(q.x+o[0]*r+.5f)]-q.z;
    occ+=sat((gap-(ground?0:2.8f))*.43f)/16;
   }
  }
  V rgb;
  if(ground){
   float ao=expf(-sq((p.x-c.x)/(.39*w))-sq((p.y-c.y)/(.36*w)));
   rgb=V{249,247,252}*(1-.21f*occ-.115f*ao);
  }else{
   auto m=mat[indexbuf[t]];
   float direct=sat(normal.dot(key.z)),back=sat(normal.dot(rim)),edge=1-sat(normal.dot(cam.z));
   float ao=0;
   if(i>29&&j>29&&i<W-29&&j<H-29){
    for(auto& o:offsets){
     float delta=depth[(j+int(o[1]*28))*W+i+int(o[0]*28)]-d;
     ao+=sat((delta-5)*.1f)*sat((49-delta)/28)/16;
    }
   }
   bool clara=getenv("RETRATO_TASHIGI")!=nullptr;
   float lit=((clara?.71f:.64f)+.14f*normal.z+.395f*direct*(1-.77f*occ)+.19f*back)*(1-(clara?.28f:.46f)*ao);
   if(clara && m.rgb.x>225 && m.rgb.y>150 && m.rgb.y<213 && m.metal<.1f)lit=.53f+.53f*lit;
   float glint=powf(sat(halfway.dot(normal)),16)*(1-occ)*(.035f+m.metal*.46f);
   rgb=m.rgb*lit+V{239,223,202}*(back*.36f*edge*edge+glint)+V{7,6,11}*(1-direct);
   if(m.em>0)rgb=m.rgb*(1+.087f*m.em)+V{1,1,1}*(m.em*3.5f);
  }
  float vignette=1-.045f*(sq((i-W*.5f)/(W*.5f))+sq((j-H*.5f)/(H*.5f)));
  img[t]=rgb*vignette;
 }
 // Halos gerados só pelos materiais emissivos.
 for(int j=0;j<B;j++)for(int i=0;i<A;i++){
  V sum={};
  for(int y=0;y<R;y++)for(int x=0;x<R;x++){
   int t=(j*R+y)*W+i*R+x;
   if(depth[t]>-1e4f){Mat m=mat[indexbuf[t]];sum=sum+m.rgb*(m.em*.53f/(R*R));}
  }
  glow[j*A+i]=sum;
 }
 for(int radius:{2,6,8}){
  for(int j=0;j<B;j++)for(int i=0;i<A;i++){
   V s={};for(int k=-radius;k<=radius;k++)s=s+glow[j*A+clamp(i+k,0,A-1)];
   tmp[j*A+i]=s*(1.f/(radius*2+1));
  }
  for(int j=0;j<B;j++)for(int i=0;i<A;i++){
   V s={};for(int k=-radius;k<=radius;k++)s=s+tmp[clamp(j+k,0,B-1)*A+i];
   glow[j*A+i]=s*(1.f/(radius*2+1));
  }
  #pragma omp parallel for
  for(int j=0;j<H;j++)for(int i=0;i<W;i++){
   int u=min(A-2,i/R),v0=min(B-2,j/R),h=v0*A+u;
   float f=(i%R)/float(R),g=(j%R)/float(R);
   V add=(glow[h]*(1-f)+glow[h+1]*f)*(1-g)+(glow[h+A]*(1-f)+glow[h+A+1]*f)*g;
   img[j*W+i]=img[j*W+i]+add*(radius==2?.39f:.52f);
  }
 }
 for(int t=0;t<W*H;t++){
  V p=img[t];bytes[t*3]=clamp(p.x,0.f,255.f);bytes[t*3+1]=clamp(p.y,0.f,255.f);bytes[t*3+2]=clamp(p.z,0.f,255.f);
 }
 fwrite(bytes.data(),1,bytes.size(),stdout);
}
int main(int argc,char**argv){
 if(argc<2)return 1;
 FILE *file=fopen(argv[1],"rb");int sz[3];
 if(!file||fread(sz,4,3,file)!=3)return 1;
 v.resize(sz[0]);proj.resize(sz[0]);tri.resize(sz[1]);norm.resize(sz[1]);mat.resize(sz[1]);
 if(fread(tri.data(),sizeof(Face),sz[1],file)!=size_t(sz[1])||fread(mat.data(),sizeof(Mat),sz[1],file)!=size_t(sz[1]))return 1;
 for(int i=0;i<sz[2];i++){
  if(fread(v.data(),sizeof(V),sz[0],file)!=size_t(sz[0]))return 1;
  render(atof(argv[2]),atof(argv[3]));
 }
}
