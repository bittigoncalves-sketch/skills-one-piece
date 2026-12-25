// Renderizador para o filme Mochi. Geometria do Blender e câmera por amostra.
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
struct Mat{V rgb;float em,metal,alpha;};
struct Basis{
 V x,y,z,c;
 float s;
 int w,h;
 float dist=0;
 // Profundidade recíproca para interpolar triângulos em perspectiva.
 V project(V p)const{
  p=p-c;
  float d=p.dot(z);
  if(dist && dist-d<.05f)return {0,0,-1e8f};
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
const int W=1920,H=1080,S=1280,R=4,A=W/R,B=H/R;
vector<V> v,proj,norm,img(W*H),glow(A*B),tmp(A*B);
vector<Face> tri;
vector<Mat> mat;
vector<V> energia(W*H); vector<float> densidade(W*H);
vector<float> depth(W*H),shadow(S*S);
vector<int> indexbuf(W*H);
vector<unsigned char> bytes(W*H*3);
vector<int> reflex(A*B); vector<float> espelho(A*B); vector<V> reflexo(A*B);
void raster(Basis cam, vector<float>&buf,int pass){
 if(pass!=3)fill(buf.begin(),buf.end(),-1e5f);
 if(pass!=3)for(int i=0;i<(int)v.size();i++)proj[i]=cam.project(v[i]);
 for(int k=0;k<(int)tri.size();k++){
  if(pass!=2 && ((pass==3)!=(mat[k].alpha<.999f)))continue;
  auto f=tri[k]; V a=proj[f.i],b=proj[f.j],c=proj[f.k],u=b-a,t=c-a;
  if(pass==2 && max({v[f.i].z,v[f.j].z,v[f.k].z})<.016f)continue;
  if(a.z< -1e7f||b.z< -1e7f||c.z< -1e7f)continue;
  float det=u.x*t.y-t.x*u.y;
  if(det>=-.0001f)continue;
  int x0=max(0,int(ceilf(min(a.x,min(b.x,c.x))))),x1=min(cam.w-1,int(max(a.x,max(b.x,c.x))));
  int y0=max(0,int(ceilf(min(a.y,min(b.y,c.y))))),y1=min(cam.h-1,int(max(a.y,max(b.y,c.y))));
  if(pass==1)norm[k]=(v[f.j]-v[f.i]).cross(v[f.k]-v[f.i]).unit();
  float inv=1.f/det;
  for(int j=y0;j<=y1;j++)for(int i=x0;i<=x1;i++){
   float px=i-a.x,py=j-a.y;
   float r=(px*t.y-py*t.x)*inv,s=(py*u.x-px*u.y)*inv;
   if(r<-.0001f||s<-.0001f||r+s>1.0001f)continue;
   float z=a.z+r*u.z+s*t.z;
   int idx=j*cam.w+i;
    if(pass==3){
     if(z<=buf[idx]) continue;
     auto m=mat[k];
     // Soma de radiância sem gravar a profundidade das camadas de magia.
     float a=m.alpha;
     if(m.em>0){
       float carga=a*(.84f+.17f*min(m.em,3.f));
       energia[idx]=energia[idx]+m.rgb*carga;
       densidade[idx]+=a*.23f;
     }else{
       energia[idx]=energia[idx]+m.rgb*(a*.8f);
       densidade[idx]+=a*.82f;
     }
     continue;
    }
    if(z>buf[idx]){buf[idx]=z;if(pass==1)indexbuf[idx]=k;else if(pass==2) reflex[idx]=k;}
  }
 }
}
float sat(float x){return clamp(x,0.f,1.f);}
float smooth(float x){x=sat(x);return x*x*(3-2*x);}
float sq(float x){return x*x;}
void blur(vector<V>&pic,int raio){
 #pragma omp parallel for
 for(int j=0;j<B;j++){
   V r={};int row=j*A;float f=1.f/(2*raio+1);
   for(int k=-raio;k<=raio;k++)r=r+pic[row+max(0,k)];
   for(int i=0;i<A;i++){
    tmp[row+i]=r*f;
    r=r+pic[row+min(A-1,i+raio+1)]-pic[row+max(0,i-raio)];
   }
 }
 #pragma omp parallel for
 for(int i=0;i<A;i++){
   V r={};float f=1.f/(2*raio+1);
   for(int k=-raio;k<=raio;k++)r=r+tmp[max(0,k)*A+i];
   for(int j=0;j<B;j++){
    pic[j*A+i]=r*f;
    r=r+tmp[min(B-1,j+raio+1)*A+i]-tmp[max(0,j-raio)*A+i];
   }
 }
}
V bilinear(const vector<V>& pic,float i,float j){
 i=clamp(i,0.f,float(A-1.01));j=clamp(j,0.f,float(B-1.01));
 int x=i,y=j,k=y*A+x;
 float a=i-x,b=j-y;
 return (pic[k]*(1-a)+pic[k+1]*a)*(1-b)+(pic[k+A]*(1-a)+pic[k+A+1]*a)*b;
}
float pow4(float x){return sq(sq(x));}
void render(int frame){
 V x,y,z,eye;float lens,flash,vin,tempo,impacto;
 if(scanf("%f%f%f%f%f%f%f%f%f%f%f%f%f%f%f%f%f",&x.x,&x.y,&x.z,&y.x,&y.y,&y.z,&z.x,&z.y,&z.z,&eye.x,&eye.y,&eye.z,&lens,&flash,&vin,&tempo,&impacto)!=17)exit(2);
 getchar();
 Basis cam={x,y*(-1),z,eye-z*10,W*lens/360,W,H,10};
 Basis key=camera(137,54,32,{0,roundf(eye.y*.5f)*2,0},S,S);
 raster(key,shadow,0);
 raster(cam,depth,1);
 fill(energia.begin(),energia.end(),V{});
 fill(densidade.begin(),densidade.end(),0.f);
 raster(cam,depth,3);
 // Projeção do cenário a partir de um olho espelhado no chão de ardósia.
 Basis ref=cam;ref.w=A;ref.h=B;ref.s/=R;
 ref.x.z*=-1;ref.y.z*=-1;ref.z.z*=-1;ref.c.z*=-1;
 raster(ref,espelho,2);
 for(int k=0;k<A*B;k++){
   auto m=mat[reflex[k]];
   reflexo[k]=espelho[k]<-1e4f?V{12,11,19}:m.rgb*(.66f+min(3.f,m.em)*.73f);
 }
 blur(reflexo,2);blur(reflexo,2);
 float offsets[8][2];
 for(int k=0;k<8;k++){float r=sqrtf((k+.5f)/8);offsets[k][0]=r*cosf(k*2.4f);offsets[k][1]=r*sinf(k*2.4f);}
 float foca=1.6f+flash*7;
 V rim=(x*(-1)+V{0,0,.63f}-z*.45f).unit();
 V quente=(x+V{0,0,.33f}-z*.38f).unit();
 V suave=(z*.78f+V{0,0,.66f}-x*.44f).unit();
 #pragma omp parallel for schedule(dynamic,12)
 for(int j=0;j<H;j++)for(int i=0;i<W;i++){
  int t=j*W+i;
  float d=depth[t];
  if(d<-1e4f){
   V ray=(cam.point(i,j,0)-eye).unit();
   img[t]=V{18,17,35}+V{58,37,74}*sat(1-ray.z*1.6f);
   continue;
  }
  V p=cam.point(i,j,d),n=norm[indexbuf[t]],q=key.project(p);
  auto m=mat[indexbuf[t]];
  float dist=sqrtf((eye-p).dot(eye-p));
  float occ=0;
  if(q.x>10&&q.x<S-10&&q.y>10&&q.y<S-10){
    for(auto &o:offsets){
      float gap=shadow[int(q.y+o[1]*3+.5f)*S+int(q.x+o[0]*3+.5f)]-q.z;
      occ+=sat((gap-3)*.37f)*.125f;
    }
  }
  float direct=sat(n.dot(key.z)),face=sat(n.dot(suave)),back=sat(n.dot(rim)),edge=1-sat(n.dot(z));
  float fres=sq(edge),side=sat(n.dot(quente));
  float luz=.495f+.09f*n.z+.285f*direct*(1-.93f*occ)+.303f*face;
  float fog=.51f*smooth((dist-4)/19);
  V rgb=m.rgb*luz;
  if(p.z<.004f&&n.z>.95f){
    // A lâmina d'água da arena mantém a silhueta do golpe ao nível do solo.
    float gr=sin(p.x*113+p.y*13)*sin(p.y*39.3f+p.x*78);
    float a=.69f+.19f*sin(p.x*5.3f)*sin(p.y*4.7f)+.061f*gr;
    float div=sq(remainderf(p.y+2,5.f));
    float poça=sat(1-fabsf(eye.z)/max(.1f,dist));
    rgb=V{rgb.x*.54f,rgb.y*.61f,rgb.z*.82f}*(1.04f-.45f*occ);
    rgb=rgb+V{172,60,18}*(sat(1-(12-fabsf(p.x))*.093f)/(1+div*3));
    rgb=rgb+bilinear(reflexo,i*.25f+.56f*gr,j*.25f+gr*1.7f)*((.087f+.225f*poça)*a);
    rgb=rgb+V{35,16,45}*(impacto*poça);
  }else{
    if(m.em==0 && dist<13 && fabsf(p.x)<10.95f && p.z<7){
       float band=direct*(1-.78f*occ)+.39f*face;
       rgb=m.rgb*(band>.76f?1.18f:band>.35f?.92f:.63f);
    }
    rgb=rgb+V{109,126,217}*(back*(.17f+fres*.73f))+V{253,139,64}*(side*(.11f+fres*.48f));
    if(m.rgb.x<120&&m.em==0&&m.metal<.2){
      float h=sq(p.z-1.86f);
      float dy=remainderf(p.y+59.f,5.f);
      float lamp=1/(1+h+dy*dy+sq(11-fabsf(p.x))*.8f);
      rgb=V{rgb.x*.62f,rgb.y*.65f,rgb.z*.89f}+V{215,71,18}*lamp;
    }
    if(m.metal>.1){
      float spec=pow4(sat(n.dot((suave+z).unit())));
      rgb=rgb*.66f+V{121,67,185}*(.71f*fres+.34f*spec);
    }
    if(m.rgb.x>165&&m.rgb.z>135&&m.em<.01f){
      rgb=rgb+V{29,25,32}*sat(.61f+back*.42f+side*.35f);
      rgb=rgb+V{38,20,38}*(fres*.62f);
    }
    if(m.rgb.x>127&&m.rgb.y<93)rgb=rgb+V{20,2,1};
    if(m.em>0)rgb=m.rgb*(1+.079f*m.em)+V{1,1,1}*(m.em*3.2f);
    // Contorno fino nas bordas de separação e oclusão de contato.
    if(i>3&&i<W-4&&j>3&&j<H-4&&dist<18){
      float dt=max(.3f,dist*dist*.015f);
      float sep=d-min(min(depth[t-2],depth[t+2]),min(depth[t-2*W],depth[t+2*W]));
      if(m.em==0&&sep*dt>9&&n.z<.98f)rgb=rgb*.41f;
    }
  }
  if(m.em<=0)rgb=rgb*(1-fog)+V{69,56,92}*fog;
  img[t]=rgb;
 }
 #pragma omp parallel for
 for(int j=0;j<B;j++)for(int i=0;i<A;i++){
  V sum={};
  for(int y=0;y<R;y++)for(int x=0;x<R;x++){
   int t=(j*R+y)*W+i*R+x;
   if(densidade[t]>0){
     float w=densidade[t];
     V em=energia[t]*(1.f/(1+.38f*w));
     img[t]=img[t]*(1.f/(1+w))+em;
     sum=sum+em*.059f;
   }
   if(depth[t]>-1e4f){
    auto m=mat[indexbuf[t]];
    sum=sum+m.rgb*(min(2.1f,m.em)*.039f);
   }
  }
  glow[j*A+i]=sum;
 }
 for(int r:{3,7,13}){
  blur(glow,r);blur(glow,r);
  #pragma omp parallel for
  for(int j=0;j<H;j++)for(int i=0;i<W;i++){
   img[j*W+i]=img[j*W+i]+bilinear(glow,i*.25f,j*.25f)*(r==3?.52f:.7f);
  }
 }
 #pragma omp parallel for
 for(int j=0;j<H;j++)for(int i=0;i<W;i++){
  int t=j*W+i;
  float u=i*(2.f/W)-1,v=j*(2.f/H)-1,r=sq(u)+sq(v);
  V cor=img[t];
  // Lisas as diagonais sem borrar detalhes planos.
  if(i>1&&i<W-2&&j>1&&j<H-2){
    V a=img[t-1],b=img[t+1],c=img[t-W],d=img[t+W];
    float dx=fabsf(a.y-b.y),dy=fabsf(c.y-d.y);
    if(dx+dy>43)cor=cor*.62f+(a+b+c+d)*.095f;
  }
  if(impacto>.025f&&r>.22f){
    float força=impacto*r;
    int p=clamp(i-int(u*23*força),0,W-1)+W*clamp(j-int(v*14*força),0,H-1);
    cor=cor*.86f+img[p]*.14f;
    cor.x+=27*força;
  }
  if(impacto>.035f && r>.18f){
    float ang=atan2f(v,u);
    float linha=pow4(pow4(sat(cosf(ang*121+sin(33*ang)*15+tempo*.31f))));
    cor=cor+V{80,147,200}*(linha*sat((r-.21f)*1.6f)*impacto*1.25f);
  }
  float sombra=1-.156f*sat(r*.78f)-vin*sat(r);
  cor=cor*(sombra*(1-flash))+V{255,245,240}*flash;
  auto canal=[](float a){return clamp(a>220?220+(a-220)/(1+(a-220)/35.f):a,0.f,255.f);};
  bytes[t*3]=canal(cor.x);bytes[t*3+1]=canal(cor.y);bytes[t*3+2]=canal(cor.z);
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
