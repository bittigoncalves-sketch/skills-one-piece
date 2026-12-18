// Rasterização ortográfica para conferir as laterais e o dorso dos GLBs.
#include <cmath>
#include <algorithm>
#include <cstdio>
#include <vector>
using namespace std;
struct V{
 float x,y,z;
 V operator-(V b)const{return {x-b.x,y-b.y,z-b.z};}
 V cross(V b)const{return {y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x};}
 float dot(V b)const{return x*b.x+y*b.y+z*b.z;}
};
int main(int argc,char**argv){
 int count=atoi(argv[1]),w=count==2?2400:3000,h=count==2?1550:2100;
 float a=atof(argv[2])*.0174533f,s=count==2?490:495;
 vector<float> z(w*h,-100);
 vector<unsigned char> rgb(w*h*3);
 for(int i=0;i<w*h;i++){rgb[3*i]=224;rgb[3*i+1]=232;rgb[3*i+2]=242;}
 float buf[13];
 while(fread(buf,4,13,stdin)==13){
    int j=buf[0];
    auto project=[&](float* p){
       float d=p[0]*sin(a)+p[2]*cos(a);
       return V{(p[0]*cos(a)-p[2]*sin(a))*s+(count==2?600+1200*j:500+1000*(j%3)),(count==2?1350.f:966.f+(j/3)*1050)-s*(p[1]*.988f-.155f*d),d*.988f+.155f*p[1]};
    };
    V A=project(buf+1),B=project(buf+4),C=project(buf+7),u=B-A,v=C-A,n=u.cross(v);
    if(n.z>=-.0001)continue;
    float len=sqrt(n.dot(n));
    float light=.63f+.52f*max(0.f,n.dot({-.30f,.62f,-.64f})/len)+.15f*max(0.f,n.dot({.8f,.56f,-.12f})/len);
    int xmin=max(0,(int)min({A.x,B.x,C.x})),xmax=min(w-1,(int)max({A.x,B.x,C.x}));
    for(int y=max(0,(int)min({A.y,B.y,C.y}));y<=min(h-1,(int)max({A.y,B.y,C.y}));y++)for(int x=xmin;x<=xmax;x++){
       float l=((x-A.x)*v.y-(y-A.y)*v.x)/n.z,r=(u.x*(y-A.y)-u.y*(x-A.x))/n.z;
       if(l<0||r<0||l+r>1)continue;
       float dep=A.z+l*u.z+r*v.z;
       int q=y*w+x;
       if(dep<=z[q])continue;
       z[q]=dep;
       for(int k=0;k<3;k++)rgb[3*q+k]=min(255.f,buf[10+k]*light);
    }
 }
 printf("P6\n%d %d\n255\n",w,h);
 fwrite(rgb.data(),1,rgb.size(),stdout);
}
