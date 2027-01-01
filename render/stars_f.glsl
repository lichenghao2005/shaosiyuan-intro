#version 330
flat in float mode;
in float theta;
in vec4 tint;
in float soft;
out vec4 frag;
uniform float t;
float ga(float a){return exp(-a*a);}
void main(){
 vec2 x=(gl_PointCoord-.5)*vec2(2.,-2.);
 float r=length(x);
 if(r>1.)discard;
 vec3 c=tint.rgb;
 float a=ga(r*2.16);
 if(mode==1.){
 x=mat2(.971,.244,-.244,.971)*x;
 a=.31*ga(r*2.95)+ga(25.*x.x)*ga(x.y*2.31)+ga(23.*x.y)*ga(x.x*3.32)+1.18*ga(r*10.1);
 c+=.26;
 }else if(mode==2.){a=(.7+.26*smoothstep(.6,.73,r))*(1.-smoothstep(.81,.987,r));}
 else if(mode==3.){
 vec2 d=mat2(cos(theta),sin(theta),-sin(theta),cos(theta))*x;
 float k=length(vec2(max(0.,abs(d.x)-(.126-.082*d.y)),max(0.,abs(d.y)-.202)))-.04;
 a=1.-smoothstep(-.022,.049,k);
 float b=ga(d.x*5.)*ga((d.y-.077)*4.1);
 c=mix(vec3(.98,.31,.082),vec3(1.9,1.69,1.13),.96*b+.4*smoothstep(-.16,.23,d.y));
 c+=.08*cos(42.*d.x);
 c-=vec3(.44,.54,.34)*(ga((d.y-.19)*46.)+ga((d.y+.193)*46.));
 c+=vec3(.413,.228,.131)*ga(21.*d.x)*ga(17.*(d.y-.097));
 if(k>.02){a=.415*ga(r*2.31);c=tint.rgb;}
 }
 frag=vec4(c,tint.a*a);
}
