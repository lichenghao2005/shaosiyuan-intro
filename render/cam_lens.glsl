#version 330
uniform sampler2D scene;
uniform float t;
in vec2 uv;
out vec4 frag;
float ga(float x){return exp(-x*x);}
float hash(vec2 p){vec3 b=fract(p.xyx*.1031);b+=dot(b,b.yzx+33.33);return fract((b.x+b.y)*b.z);}
vec3 screen(vec2 q){return textureLod(scene,q,0.).rgb;}
void main(){
 vec2 q=uv-.5;
 float k=ga((t-2.72)/.122)*.238;
 vec2 v=(q+vec2(-.08,.10))*k*.06;
 vec3 col=screen(uv);
 if(k>.002){
 vec3 z=vec3(0.);for(int i=0;i<10;i++) z+=screen(uv-v*(float(i)/10.));
 col=mix(col,z/10.,.90*k);
 }
 vec3 bloom=vec3(0.);
 for(int i=0;i<6;i++){
 float lev=float(i)+1.;
 vec3 h=max(vec3(0.),textureLod(scene,uv,lev).rgb-.657);
 bloom+=h*vec3(.15,.136,.13);
 }
 col+=bloom*mix(1.32,.49,smoothstep(2.18,3.45,t));
 float day=smoothstep(2.65,3.45,t);
 float subject=1.-smoothstep(.23,.49,length((uv-vec2(.532,.483))*vec2(1.78,1.)));
 vec3 local=screen(uv)-textureLod(scene,uv,1.22).rgb;
 col+=clamp(local,vec3(-.03),vec3(.03))*(.33*day*subject*smoothstep(4.57,4.89,t));
 float vig=1.-.28*smoothstep(.124,.78,length(q));
 col=col*vig;
 col=max(vec3(0.),col-.015)*1.029;
 col=mix(col,.74+.26*(1.-exp(-(col-.74)*3.84)),step(.74,col));
 col+=vec3(.006)*(.5-hash(floor(uv*vec2(2560.,1440.))+t*127.));
 col*=smoothstep(-.095,.25,t);
 frag=vec4(col,1.);
}


