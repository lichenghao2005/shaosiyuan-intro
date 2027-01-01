#version 330
uniform float t;
out vec3 world;
out vec2 loom;
out float rush;
#define S smoothstep
#define PI 3.14159265
float ga(float x){return exp(-x*x);}
void main(){
 int k=gl_VertexID%6, n=gl_VertexID/6;
 float i=float(n%256+((k==1||k==2||k==4)?1:0))/256.;
 float v=float(n/256+((k==2||k==4||k==5)?1:0))/192.;
 float x=mix(-.33,1.33,i);
 bool outward=t<4.06;
 float dt=outward?(t-3.64166667):(t-4.44166667);
 float travel=outward?dt*2.36:.68*dt+.41*(1.-exp(-3.96*max(0.,dt)))+min(dt,0.)*2.2;
 float a=x-.536;
 float phi=x*5.36+1.7*travel+v*.09;
 float wind=sin(phi);
 float slide=x+travel;
 float wave1=6.13*slide+v*.51;
 float wave2=15.98*x-3.54*travel+2.31*v;
 // Cross-camera swath travels on a bowed, rippling surface. The second pass
 // trails from above, catches the light under the eyes, then floats away.
 float y;
 if(outward){
  float center=.52-8.18*dt+.185*a+.086*sin(phi-1.1)+.045*cos(x*9.+dt*7.9);
  float width=1.564+.138*wind;
  y=center+(v-.5)*width+.147*(1.-S(.025,.32,x))*v*v;
  rush=1.;
 }else{
  float hang=S(.0,.297,dt);
  float exitWind=S(.427,1.148,dt);
  float ease=1.-pow(1.-clamp(dt/.329,0.,1.),3.);
  float high=-.268+min(0.,dt)*8.39+.868*ease+.051*hang+1.168*exitWind;
  float breadth=1.69-.05*sin(phi)-1.294*S(.03,.353,dt)-.122*exitWind;
  float gradient=mix(-.174,-.89+.41*exitWind,hang);
  y=high+gradient*a+(.057+.051*exitWind)*sin(5.28*a-1.01+travel*1.66)
      -.168*(1.-S(.08,.347,x))*(1.-hang)*(1.-v)+a*a*.238*hang+.038*sin(9.*x-2.56*travel+.86)*hang+v*breadth;
  rush=clamp(1.-S(.0,.24,dt)+.38*exitWind,0.,1.);
 }
 // Connected folds, projected through a perspective camera.
 float z=1.+.074*sin(wave1)+.038*sin(wave2)+.019*sin(15.64*v+4.58*slide)+.022*wind;
 z+=.008*cos(v*34.+slide*7.56)+.0048*cos(42.82*v-11.43*x+2.48*travel);
 z+=.068*cos(x*4.2+dt*3.9);
 world=vec3((x-.5)*1.77777778,y-.5,z);
 loom=vec2((x-.17+travel)*1.778,v);
 gl_Position=vec4(2.*(x-.5),2.*(y-.5),.0,z);
}
