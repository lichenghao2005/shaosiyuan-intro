#version 330
uniform float t;
uniform vec2 res;
in vec4 rnd;
flat out float mode;
out float theta;
out vec4 tint;
out float soft;
const float A=1.7777778;
const float tau=6.28318531;
#define S smoothstep
float ga(float x){return exp(-x*x);}
vec2 spiritPos(float s){
 float flight=S(3.54,4.96,s);
 float rise=S(5.92,7.51,s);
 float lift=sin((s-4.24)*4.72);
 return vec2(1.13-.224*(2.-flight)*flight+.012*sin(3.5*s)+.169*rise,
 .26+.135*sin(flight*3.14159)+.024*lift-.153*rise+.027*sin(s*2.8));
}
float spiritScale(float s){
 return .182+.076*S(3.7,4.95,s)+.008*sin(4.3*s)-.096*S(5.88,7.39,s);
}
float spiritVis(float s){return S(3.59,4.34,s)*(1.-S(6.6,7.37,s));}
// Three separate shots. UVs are changed only by a camera translation, rotation,
// and a single scalar for focal length. No source coordinates depend on a flow field.
const float firstCut=3.64166667, lastCut=4.44166667;
float shotRise(float s) {return S(3.54,4.69,s);}
float relax(float s) {return S(4.18,5.94,s);}
float zoom(float s) {
 float z0=1.147+.12*S(0.,3.23,s);
 if(s<firstCut)return z0+.178*S(3.07,3.855,s);
 if(s<lastCut)return 1.215+.164*S(3.51,4.26,s)+.174*S(4.2,4.63,s);
 return 1.692-.377*relax(s)-.122*S(6.06,8.25,s);
}
float roll(float s) {
 if(s<firstCut)return -.029*S(3.12,3.816,s);
 if(s<lastCut)return mix(-.075,.093,shotRise(s));
 return -.069*(1.-relax(s))+.022*S(5.61,6.92,s)-.018*S(6.92,8.,s);
}
float topMargin(float s){
 if(s<firstCut)return .033-.020*S(.0,3.5,s)-.104*S(3.17,3.91,s);
 if(s<lastCut)return .066-.091*shotRise(s)-.088*S(4.21,4.66,s);
 return -.254+.285*relax(s)+.032*S(6.09,8.1,s);
}
vec2 cameraPivot(float s){
 if(s<firstCut)return vec2(.388,.425);
 if(s<lastCut)return vec2(.342,.404);
 return vec2(.311,.418);
}
vec2 screenAnchor(float s){
 float z=zoom(s);
 vec2 k=cameraPivot(s);
 float xComp=s<firstCut?.086*S(3.175,3.91,s):s<lastCut?.054+.043*S(3.73,4.62,s):
       .117*(1.-relax(s))+.015*S(5.7,6.89,s);
 return vec2(1.-(1.-k.x)*z/1.77777778+xComp,topMargin(s)+k.y*z);
}
mat2 turnCamera(float x){return mat2(cos(x),sin(x),-sin(x),cos(x));}
vec2 localToScreen(vec2 p,float s){
 return screenAnchor(s)+(turnCamera(roll(s))*(p-cameraPivot(s)))*zoom(s)/vec2(1.77777778,1.);
}
vec2 sourceUV(vec2 pos,float s){
 return cameraPivot(s)+turnCamera(-roll(s))*((pos-screenAnchor(s))*vec2(1.77777778,1.))/zoom(s);
}


void main(){
 int id=gl_VertexID;
 float h=fract(rnd.x*413.5);
 vec2 p;
 float size=1.,a=1.;
 vec3 c=vec3(1.,.945,.785);
 float warm=S(2.17,3.17,t);
 soft=0.;
 mode=0.;
 theta=0.;
 if(id<1250){
   float z=rnd.z;
   p=vec2(fract(rnd.x+.035*t+.018*z*sin(t*1.82+7.*h)),fract(rnd.y-.045*t-.072*t*z));
   float ph=sin(rnd.w*44.+t*2.8);
   a=(.47+.51*ph*ph)*(1.-.44*warm);
   c=mix(vec3(.61,.825,1.),vec3(1.,.876,.55),warm);
   size=2.3+5.*pow(z,3.);
   if(id%16==0){size=9.+z*z*38.;mode=1.;a*=ph*ph;}
   else if(rnd.w>.97){size=11.+h*h*61.;a*=.185;mode=2.;}
   a*=mix(.06,1.,S(.17,.42,length((p-vec2(.54,.45))*vec2(A,1.))));
 }else if(id<2300){
   float m=t-.31*rnd.w;
   float z=zoom(t);
   float of=topMargin(t);
   float d=1.346*S(.096,2.82,m)-.084;
   float x=.38+(rnd.x-.5)*(.87+.27*d);
   float y=d-.20*abs(x-.39)-.035*sin(x*8.-d*5.);
   p=vec2(1.-z/A+x*z/A,of+y*z);
   a=(1.-S(2.59,3.23,t))*S(.15,.61,t)*(.40+.30*sin(16.*t*rnd.y));
   size=1.+7.*rnd.z*rnd.z;
   if(id%32==0){size=23.+h*38.;mode=1.;}
   c=vec3(.58,.89,1.32);
 }else if(id<3400){
   float k=t-2.348-.45*rnd.w;
   float angle=rnd.x*tau;
   float r=(.045+k*.76)*(1.21+rnd.z);
   p=localToScreen(id%2==0?vec2(.23,.28):vec2(.548,.28),t)+vec2(r*cos(angle)/A,r*sin(angle)+k*k*.138);
   size=2.+9.*h*h;
   c=vec3(1.6,1.11,.657);
   a=S(.0,.084,k)*(1.-S(.12,.84,k))*.91;
   if(id%23==0){size*=4.;mode=1.;}
 }else if(id<3436){
   float z=rnd.w;
   float x=fract(.055+rnd.x+.021*t);
   p=vec2(x,1.-fract(rnd.y*.9+(.037+.06*z)*t));
   p.x+=.014*cos(7.*rnd.z+t*.85);
   theta=sin(t*.86+tau*rnd.y)*.15;
   c=vec3(1.,.628,.254);
   size=10.+pow(z,3.)*72.;
   a=warm*(.71+.22*sin(rnd.z*8.+t*1.8))*S(.068,.184,abs(p.x-.545));
   a*=(1.-S(.286,.373,p.x)+S(.918,.985,p.x)*.77);
   a*=S(.095,.207,length((p-spiritPos(t))*vec2(A,1.)));
   mode=3.;
 }else if(id<3776){
   float k=rnd.x;
   float time=t-k*.74;
   vec2 d=spiritPos(time);
   float radius=.15+k;
   float a0=rnd.w*tau;
   p=d+vec2(.114,.225)*spiritScale(time);
   p+=vec2((rnd.y-.5)*.042*radius+.007*sin(a0+t*2.),(rnd.z-.5)*.074*radius+.146*k*k+.014*cos(a0+t*2.));
   float flash=sin(8.*t+44.*rnd.w);
   a=spiritVis(time)*(.74+.25*flash)*(1.-k*k);
   a*=S(.021,.096,k)*(1.-S(6.48,7.61,t));
   c=mix(vec3(.53,.919,1.26),vec3(1.3,1.02,.684),rnd.w);
   size=2.4+6.5*h*h;
   if(id%19==0){mode=1.;size=14.+17.*h*flash*flash;}
 }else{
   float phase=fract(rnd.x+.42*t);
   float angle=phase*5.+rnd.w*.42+t*1.44;
   vec2 q=vec2(.529+.574*phase,.466+.105*sin(phase*4.3-1.1)+.043*sin(angle));
   q.y+=(rnd.y-.5)*(.017+.075*phase)+.17*float(id%3);
   p=localToScreen(q,t);
   float tw=sin(6.52*t+12.*rnd.z+6.*rnd.x);
   float ripple=ga((phase-.92*S(4.12,5.20,t))/.24)+ga((phase-.93*S(5.91,6.97,t))/.25);
   c=mix(vec3(1.18,.663,.305),vec3(1.31,1.22,.81),rnd.z);
   a=S(4.4,4.99,t)*(1.-S(6.85,7.61,t))*(.118+.64*ripple)*(.42+.57*tw*tw);
   a*=S(.04,.26,phase)*(1.-S(.73,.94,phase));
   size=2.+5.*pow(rnd.y,2.);
   if(id%28==0){mode=1.;size=24.+20.*h;}
 }
 if(a<.015)p=vec2(-5.);
 gl_Position=vec4(p*2.-1.,0.,1.);
 gl_PointSize=max(1.,size*res.y/1080.);
 tint=vec4(c,a);
}


