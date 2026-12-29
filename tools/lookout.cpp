// Terrain-only inspection. Read an east/north/elevation heightfield from stdin.
#include <cmath>
#include <cstdio>
#include <algorithm>
using namespace std;
#ifdef COTA
const int N=1793;
constexpr int west=4096, south=1024;
#else
const int N=1537;
constexpr int west=8192, south=2048;
#endif
const int W=960, H=540;
float h[N][N];
unsigned char wet[N][N];
double height(double x,double y){
 double u=(x+west)/8,v=(y+south)/8;
 if(u<0||v<0||u>=N-1||v>=N-1)return -9000;
 int i=u,j=v;u-=i;v-=j;
 return (h[j][i]*(1-u)+h[j][i+1]*u)*(1-v)+(h[j+1][i]*(1-u)+h[j+1][i+1]*u)*v;
}
struct V{
 double x,y,z;
 V operator+(V b){return {x+b.x,y+b.y,z+b.z};}
 V operator*(double a){return {a*x,a*y,a*z};}
 V unit(){return *this*(1/sqrt(x*x+y*y+z*z));}
};
double sat(double v){return clamp(v,0.,1.);}
V mix(V a,V b,double t){t=sat(t);return a*(1-t)+b*t;}
V land(V p,double dist){
 double x=p.x,y=p.y,z=height(x,y);
 double a=(height(x+6,y)-height(x-6,y))/12,b=(height(x,y+6)-height(x,y-6))/12;
 double slope=hypot(a,b);
 V n=V{-a,-b,1}.unit();
 if(wet[clamp(int((y+south+4)/8),0,N-1)][clamp(int((x+west+4)/8),0,N-1)])return mix({50,127,146},{179,205,229},1-exp(-dist*.000177));
 V rock={118,111,102},snow={230,239,249},grass={58,89,59};
 V col=mix(mix(grass,{159,138,98},(z-350)/470),rock,(slope-.48)*2.2+max(0.,(z-810)/260));
 col=mix(col,snow,min((z-960-235*slope)/160,(.84+sat((z-1350)/1370)*.53-slope+.11*b)*8));
 double sun=sat(n.x*.62-n.y*.44+n.z*.65);
 double ao=1;
 for(double t=12;t<1300;t*=1.72){
    double diff=height(x+.62*t,y-.44*t)-z-.65*t;
    ao=min(ao,1-.84*sat(diff/t*5));
 }
 col=col*(.43+.79*sun*ao)+V{5,11,21}*(1-sun*ao);
 return mix(col,{179,205,229},1-exp(-dist*.000177));
}
int main(){
 if(fread(h,4,N*N,stdin)!=N*N)return 1;
 if(fread(wet,1,N*N,stdin)!=N*N)return 1;
 V p;double angle,pitch;
 int k=0;
 while(scanf("%lf%lf%lf%lf%lf",&p.x,&p.y,&p.z,&angle,&pitch)==5){
  char path[64];sprintf(path,"%02d.ppm",++k);
  FILE *f=fopen(path,"wb");fprintf(f,"P6\n%d %d\n255\n",W,H);
  double a=angle*M_PI/180,b=pitch*M_PI/180;
  V forward={sin(a)*cos(b),cos(a)*cos(b),sin(b)}, right={cos(a),-sin(a),0},up={-sin(a)*sin(b),-cos(a)*sin(b),cos(b)};
  if(p.z<0)p.z=height(p.x,p.y)-p.z;
  for(int i=0;i<H;i++)for(int j=0;j<W;j++){
   double u=(j-W*.5)/560,v=(H*.5-i)/560;
   V dir=(forward+right*u+up*v).unit();
   V color=mix({193,217,235},{77,135,188},dir.z*1.9);
   if(k==1)color=land({-2048+u*7120,4096+v*12650,0},0);
   else for(double t=1;t<16500;){
    V q=p+dir*t;
    double h0=height(q.x,q.y);
    if(h0< -8000 || q.z>3300&&dir.z>0)break;
    if(q.z<h0){color=land(q,t);break;}
    t+=clamp((q.z-h0)*.32,.45,110.);
   }
   for(double c:{color.x,color.y,color.z})fputc(clamp(int(c),0,255),f);
  }
  fclose(f);
 }
}
