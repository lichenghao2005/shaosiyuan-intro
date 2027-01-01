#version 330
uniform float t;
in vec2 uv;
flat in float bead;
in float light;
in float fade;
out vec4 frag;
float ga(float x){return exp(-x*x);}
void main(){
 if(bead<-.5){
  float glint=ga(uv.y*5.6);
  vec3 thread=mix(vec3(.709,.787,.88),vec3(1.16,.916,.627),.36+.55*light);
  frag=vec4(thread*(1.+light*.59),fade*(glint+.24*ga(uv.y*1.71)));
 }else{
  vec2 p=uv*1.86;
  float r2=dot(p,p);
  vec3 n=normalize(vec3(p,sqrt(max(.0001,1.-r2))));
  float glow=exp(-.74*r2);
  float mask=1.-smoothstep(.608,1.16,r2);
  float fresnel=pow(1.-n.z,2.);
  vec3 l=normalize(vec3(-.61+.27*cos(t*9.),-.63,.86));
  float spec=pow(max(0.,dot(l,n)),15.);
  float ir=dot(n,normalize(vec3(.41,.62,.38)));
  vec3 color=mix(vec3(.6,.321,.249),vec3(1.04,.91,.765),.55-.46*n.y);
  color+=vec3(.08,.164,.31)*ga((ir-.1)*3.1)+vec3(.946,.712,.317)*fresnel;
  color+=vec3(1.,.982,.859)*(spec*1.92+glow*(.21+.72*light));
  frag=vec4(color,fade*(mask+(1.-mask)*glow*light*.63));
 }
}
