// Acabamento da pluma de fogo. Deriva a turbulência do núcleo quente no render 3D.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
using namespace std;
constexpr int W=1280,H=720,N=W*H;
uint8_t rgb[N*3],out[N*3];
float calor[N],dens[N],tmp[N];
int sat(int x,int n){return clamp(x,0,n-1);}
float sat(float x){return clamp(x,0.f,1.f);}
float ru(int i,int j){
 uint32_t a=uint32_t(i)*0x8da6b343u ^ uint32_t(j)*0xd8163841u;
 a=(a^(a>>16))*0x7feb352du;
 return (a^(a>>15))*(1.f/2147483648.f)-1.f;
}
float turbulencia(float x,float y){
 int i=floorf(x),j=floorf(y);float a=x-i,b=y-j;
 a=a*a*(3-2*a);b=b*b*(3-2*b);
 return (1-b)*((1-a)*ru(i,j)+a*ru(i+1,j))+b*((1-a)*ru(i,j+1)+a*ru(i+1,j+1));
}
void pluma(int f){
 for(int p=0;p<N;p++){
   auto c=rgb+3*p;
   calor[p]=sat((c[0]-186.f)/58)*sat((c[1]-34.f)/83)*sat((165.f-c[2])/95);
 }
 for(int y=0;y<H;y++){
    float q=0;
    for(int x=-23;x<W;x++){
       int i=y*W;
       q+=calor[i+sat(x+23,W)]-calor[i+sat(x-24,W)];
       if(x>=0)tmp[i+x]=q/47;
    }
 }
 for(int x=0;x<W;x++){
    float q=0;
    for(int y=-24;y<H;y++){
       q+=tmp[x+sat(y+24,H)*W]-tmp[x+sat(y-18,H)*W];
       if(y>=0)dens[y*W+x]=q/42;
    }
 }
 float tt=f*.097f;
 #pragma omp parallel for
 for(int y=0;y<H;y++)for(int x=0;x<W;x++){
   int i=y*W+x;float d=sat(dens[i]*3.8f)*sat((dens[y*W+sat(x-41,W)]+dens[y*W+sat(x+41,W)])*5.f);
   if(d<.013f){for(int k=0;k<3;k++)out[3*i+k]=rgb[3*i+k];continue;}
   float a=turbulencia(x*.024f-tt,y*.027f+tt*2);
   float b=turbulencia(x*.062f+a+tt*2,y*.075f+tt*2.4f);
   float c=turbulencia(x*.19f+b*.9f,y*.124f+tt*3);
   float n=a*.54f+b*.34f+c*.12f;
   int j=sat(x+int((b*7+a*8)*d),W)+W*sat(y+int((n*16+6)*d),H);
   float h=calor[j];
   float F=sat((.56f+n*.66f)*h+(dens[j]-.12f)*.75f+.25f*b);
   float w=sat(h*.74f+F*d)*d;
   for(int k=0;k<3;k++){
      float e=k==0?255: k==1?40+F*206:9+F*F*103;
      float col=rgb[3*i+k],light=rgb[3*j+k];
      float v=col+(light-col)*d*.43f;
      out[3*i+k]=clamp(v+(e-v)*w,0.f,255.f);
   }
 }
 for(int p=0;p<N;p++)if(dens[p]*3.8f>=.013f)
    for(int k=0;k<3;k++)rgb[p*3+k]=out[p*3+k];
}
int main(int argc,char **argv){
 int t=argc>1?atoi(argv[1]):1;
 while(fread(rgb,1,sizeof(rgb),stdin)==sizeof(rgb)){
   if((t>=238&&t<344)||(t>=983&&t<1045)||(t>=1225&&t<1284)||(t>=1697&&t<1756)||(t>=1985&&t<2040))pluma(t);
   if(fwrite(rgb,1,sizeof(rgb),stdout)!=sizeof(rgb))return 1;
   t++;
 }
}
