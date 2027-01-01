#version 330
uniform vec3 anchors[33];
uniform float t;
out vec2 uv;
flat out float bead;
out float light;
out float fade;
#define S smoothstep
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

float ga(float x){return exp(-x*x);}
vec3 curve(float t0){
 float f=clamp(t0,0.,.999999)*32.;
 int j=int(f);float w=fract(f);
 vec3 a=anchors[max(j-1,0)],b=anchors[j],c=anchors[j+1],d=anchors[min(j+2,32)];
 return b+.5*w*((c-a)+w*((2.*a-5.*b+4.*c-d)+w*(-a+3.*b-3.*c+d)));
}
void main(){
 int i=gl_VertexID/6;
 int j=gl_VertexID%6;
 float x=float(j==1||j==2||j==4);
 float y=float(j==2||j==4||j==5);
 uv=2.*vec2(x,y)-1.;
 bead=float(i-128);
 float s=i<128?(float(i)+x)/128.:(bead+1.)/16.;
 float phase=t<lastCut?(t-3.877)/.502:(t-6.002)/.721;
 float wave=ga((phase-s)/.121);
 float gleam=.5+.5*sin(19.*s+13.45*t);
 light=.17+.93*wave+.21*gleam*gleam;
 vec3 pos=curve(s);
 float depth=1.+pos.z*.57;
 float visibility=t<lastCut?S(3.72,3.936,t):
                  S(4.89,5.54,t)*(1.-S(6.77,7.62,t));
 if(i<128){
  vec3 tangent=normalize(curve(s+.006)-curve(s-.006));
  vec2 normal=normalize(vec2(tangent.y,-tangent.x));
  pos.xy+=normal*(.00207+.00057*wave)*uv.y*depth;
  fade=visibility*.73;
 }else{
  bool big=i%4==3;
  float scale=big?.00585:.00282;
  pos.xy+=uv*scale*depth*1.86;
  fade=visibility*(big?.889:.72);
 }
 vec2 u=localToScreen(pos.xy,t);
 gl_Position=vec4(2.*u-1.,0.,1.);
}
