#version 330
uniform float t;
out vec2 st;
out vec4 tint;
const float PI=3.14159265,A=1.7777778;
#define S smoothstep
float ga(float x){return exp(-x*x);}
void main(){
 int cell=gl_VertexID/6,k=gl_VertexID%6,id=gl_InstanceID+24;
 float x=float(cell%6+((k==1||k==2||k==4)?1:0))/6.*2.-1.;
 float v=float(cell/6+((k==2||k==4||k==5)?1:0))/224.;
 float j=float(id/2),sgn=id%2==0?1.:-1.;
 float y=smoothstep(0.,1.,v);
 vec3 p;float a;
 vec3 color=mix(vec3(.30,.76,1.),vec3(1.,.82,1.),j/11.);
 float halfwidth;
 {
   float f=float((id-24)/2);
   float u=v;
   float z=6.28*u-2.11*t+.47*sgn+.12*f;
   float late=S(6.52,8.09,t);
   float h=S(2.4,4.8,t);
   p=vec3(mix(-.32,1.32,u),.92+.136*sin(z)+.102*sgn+.004*f-1.26*late*late,.28*cos(z));
   p.y+=.13*cos(2.*t+u*5.64+f*.19)+.17*(1.-h);
   halfwidth=(f<.5?.044:.00097)*(.3+.7*abs(cos(10.*u+2.46*t+f*.19)))*(1.+.38*p.z)+.006*late*late;
   float fold=sin(13.*v-3.19*t+sgn*.94+.046*f);
   p.y+=.062*fold+.051*cos(18.*v-2.43*t+.68*sgn+.16*f);
   p.y+=.004*f*(cos(15.*v-3.19*t)+.57*sin(17.*v-4.31*t));
   halfwidth*=(.29+.9*abs(fold))*(1.-.54*step(.5,f)*late);
   float flow=ga((fract(v-.381*t+sgn*.313+f*.032)-.5)/.14);
   color=mix(vec3(1.,.22,.33),vec3(1.,.73,.58),step(.4,f));
   a=(.42+.213*step(.4,f))*S(2.43,3.6,t)*(1.-.68*S(4.1,4.88,t)+.65*late);
   a*=mix(.0,1.,S(.331,.516,length((p.xy-vec2(.522,.543))*vec2(A,1.))))*(.61+.39*cos(z))*(.778+.22*sin(17.*v-4.5*t+f*.11))*(.91+.39*flow);
   color+=vec3(.54,.412,.196)*flow;
 }
 st=vec2(x,v);
 p.y+=halfwidth*x;
 p.x+=halfwidth*x*.15*cos(2.*t+v*8.);
 gl_Position=vec4(p.xy*2.-1.,p.z,1.);
 tint=vec4(color,a);
}
