// Adaptado do estúdio de treino_katana. Entrada em fluxo com câmera por quadro.
// Prévia de estúdio ou perspectiva pelo ombro direito. A geometria vem das malhas deformadas, amostradas pelo Blender.
// Compilar com g++ -std=c++17 -O3 -fopenmp estudio.cpp -o /tmp/estudio.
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
 float dist=0;
 // Profundidade recíproca para interpolar triângulos em perspectiva.
 V project(V p)const{
  p=p-c;
  float d=p.dot(z);
  if(dist && dist-d<.05f) {fprintf(stderr,"Objeto no plano próximo\n");exit(3);}
  float k=dist?dist/(dist-d):1;
  return {p.dot(x)*s*k+.5f*w,p.dot(y)*s*k+.5f*h,d*s*k};
 }
 V point(float i,float j,float d)const{return c+(x*(i-w*.5f)+y*(j-h*.5f)+z*d)*(1/(s+(dist?d/dist:0)));}
};
Basis camera(float az,float el,float size,V c,int w,int h){
 az*=.0174532925f;el*=.0174532925f;
 V x={cosf(az),sinf(az),0},z={sinf(az)*cosf(el),-cosf(az)*cosf(el),sinf(el)};
 return {x,x.cross(z),z,c,w/size,w,h};
}
const int W=960,H=540,S=896,R=4,A=W/R,B=H/R;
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
   if(mainPass&&cam.point(i,j,z).z<-.015f)continue; if(z>buf[idx]){buf[idx]=z;if(mainPass)indexbuf[idx]=k;}
  }
 }
}
float sat(float x){return clamp(x,0.f,1.f);}
float smooth(float x){x=sat(x);return x*x*(3-2*x);}
float sq(float x){return x*x;}
void render(int frame){
 float a,e,w,x,z;
 if(scanf("%f%f%f%f%f",&a,&e,&w,&x,&z)!=5)exit(2);
 getchar();
 Basis cam=camera(a,e,w,{0,-x,z},W,H),key=camera(-30,57,9,{0,-1.5,0},S,S);
 // Em terceira pessoa os cinco números são distância, inclinação para
 // baixo em radianos, FOV vertical (negativo para selecionar a perspectiva),
 // deslocamento do ombro direito e altura do pivô desde o chão.
 if(w<0){
  cam={{-1,0,0},{0,sinf(e),-cosf(e)},{0,cosf(e),sinf(e)},{-x,0,z},
       H/(2*a*tanf(-w*.00872664626f)),W,H,a};
 }
 raster(key,shadow,false);
 raster(cam,depth,true);
 V rim=V{.94f,.86f,.77f}.unit(),halfway=(key.z+cam.z).unit();
 float offsets[16][2];
 for(int k=0;k<16;k++){float r=sqrtf((k+.5f)/16);offsets[k][0]=r*cosf(k*2.4f);offsets[k][1]=r*sinf(k*2.4f);}
 // Sombra filtrada, luz rebatida e contorno de recorte.
 #pragma omp parallel for schedule(dynamic,8)
 for(int j=0;j<H;j++)for(int i=0;i<W;i++){
  int t=j*W+i;float d=depth[t];
  V p=cam.point(i,j,d),normal={0,0,1};
  bool ground=d<-1e4f;
  if(ground){
   p=cam.point(i,j,0);
   V ray=cam.dist?p-(cam.c+cam.z*cam.dist):cam.z*(-1);
   if(ray.z>=-.001f){
    img[t]=V{12,15,33}+V{35,43,66}*sat(ray.z*.4f);
    continue;
   }
   p=p-ray*(p.z/ray.z);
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
   float blend=smooth((p.dot(cam.z*(-1))+1)/4);
   float light=1-.45f*occ-.26f*sat(1-sq(p.y/2.3f))*sat(1-sq(p.x/3.f));
   float spot=.21f*expf(-sq((p.x-1)/6)-sq(p.y/5));
   if(fabsf(remainderf(p.y,1.f))<.004f || fabsf(remainderf(p.x,1.f))<.007f)light+=.13f*(cam.dist?sat(1+(.08f*p.y)):1);rgb=(V{53,65,94}*(1-blend)+V{12,15,33}*blend)*(light+spot);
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
   float lit=(.59f+.14f*normal.z+.395f*direct*(1-.77f*occ)+.19f*back)*(1-.46f*ao);
   float glint=powf(sat(halfway.dot(normal)),16)*(1-occ)*(.035f+m.metal*.46f);
   rgb=m.rgb*lit+V{148,229,255}*(back*.69f*edge*edge+glint)+V{16,12,21}*(1-direct);
   if(m.em>0)rgb=m.rgb*(1+.087f*m.em)+V{1,1,1}*(m.em*2.4f);
  }
  float vignette=1-.118f*(sq((i-W*.5f)/(W*.5f))+sq((j-H*.5f)/(H*.5f)));
  img[t]=rgb*vignette;
 }
 // Halos gerados só pelos materiais emissivos.
 for(int j=0;j<B;j++)for(int i=0;i<A;i++){
  V sum={};
  for(int y=0;y<R;y++)for(int x=0;x<R;x++){
   int t=(j*R+y)*W+i*R+x;
   if(depth[t]>-1e4f){Mat m=mat[indexbuf[t]];sum=sum+m.rgb*((1.5f*sqrtf(m.em))*.42f/(R*R));}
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
 if(cam.dist){
  // Mede se há geometria visível no centro, sem contar piso, sombra ou halo.
  int count=0;
  for(int j=H/2-8;j<H/2+8;j++) for(int i=W/2-8;i<W/2+8;i++)
   count+=depth[j*W+i]>-1e4f;
  fprintf(stderr,"%d\n",count);
 }
 fwrite(bytes.data(),1,bytes.size(),stdout);
}
int main(int argc,char**argv){
 int sz[3];
 while(fread(sz,4,3,stdin)==3){
 v.resize(sz[0]);proj.resize(sz[0]);tri.resize(sz[1]);norm.resize(sz[1]);mat.resize(sz[1]);
 if(fread(tri.data(),sizeof(Face),sz[1],stdin)!=size_t(sz[1])||fread(mat.data(),sizeof(Mat),sz[1],stdin)!=size_t(sz[1]))return 1;
 for(int i=0;i<sz[2];i++){
  if(fread(v.data(),sizeof(V),sz[0],stdin)!=size_t(sz[0]))return 1;
  render(i);
 }
 }
}
