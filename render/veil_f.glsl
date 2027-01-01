#version 330
uniform float t;
in vec3 world;
in vec2 loom;
in float rush;
out vec4 frag;
#define S smoothstep
float ga(float x){return exp(-x*x);}
const vec3 gold=vec3(1.12,.827,.407);
float rep(float s){return fract(s+.5)-.5;}
// Golden five-petal plum blossom woven into the selvedge.
float plum(vec2 p,float a){
 float r=length(p), phi=atan(p.y,p.x);
 float f=.55+.4*pow(.5+.5*cos(5.*phi+a),.416);
 float lobe=ga((r-f)*16.);
 float vein=pow(.5+.5*cos(5.*phi+a),9.)*ga((r-.5)*4.5);
 float pip=ga((r-.225)*19.)*pow(.5+.5*sin(10.*phi+2.*a),2.);
 return .754*lobe+.52*vein+1.15*pip+ga(r*8.)*1.4;
}
void main(){
 vec2 p=loom;
 float d=min(p.y,1.-p.y);
 float u=p.x;
 float v=p.y;
 float hem=d*6.;
 vec3 n=normalize(cross(dFdx(world),dFdy(world)));
 vec3 light=normalize(vec3(.56,.85,.7));
 float hot=abs(dot(n,light));
 float gleam=abs(dot(n,normalize(vec3(-.43,.69,1.))));
 float back=abs(dot(n,normalize(vec3(.54,-.59,1.))));
 float warp=u*8.+v*3.;
 float phase=7.*v+1.18*sin(warp*.6)+.67*sin(1.7*u+.91*t);
 float luma=.53+.326*sin(phase)+.12*cos(2.61*phase+3.01*u);
 float sheen=.753*pow(hot,7.)+.316*pow(gleam,13.)+.62*pow(back,9.);
 float soft=.5+.5*cos(13.*v-1.97*u+2.*sin(u*4.+3.*v));
 float lightness=clamp(.17+luma*.68+.17*soft,0.,1.);
 vec3 silk=mix(vec3(.471,.026,.111),vec3(.918,.172,.293),lightness);
 silk+=vec3(.621,.369,.285)*(.517*sheen+.136*soft);
 float tr=.5+.5*cos(14.06*u-6.81*t+1.64*sin(v*8.5+.48*u));
 silk+=vec3(.146,.086,.08)*tr*tr*gleam;
 float shimmer=.5+.5*cos(163.6*v+3.*cos(1.89*u+v*11.46)+.25*sin(511.*v));
 silk+=vec3(.08,.045,.028)*shimmer*pow(soft,3.)*.71;
 silk+=vec3(.232,.24,.219)*pow(soft,3.)*(.32+.68*hot);
 silk+=vec3(.16,.097,.076)*ga((hem-.54)/.45);
 float satin=.086*cos(377.*v+6.*sin(4.4*u)+4.2*cos(9.*v+2.51*u))
            +.061*cos(169.*v-2.*u)+.044*sin(52.*v+8.*u);
 silk+=vec3(.137,.067,.049)*satin;
 float y=p.y>.5?-1.:1.;
 float seq=2.91*u+.313*y;
 float s=6.28318*seq;
 float curve=.078+.022*sin(s)+.012*sin(2.*s-.78);
 float deco=.65*ga((d-curve)/.0026)+.33*ga((d-.133-.018*sin(s-.47))/.0029);
 float bud=plum(vec2(rep(seq)*.3436,(d-.09)*1.33)/.065,.72*y);
 deco*=S(.04,.17,abs(rep(seq)));
 deco+=bud;
 vec2 leaf=vec2(rep(seq-.289)*.344,(d-.097)*1.26);
 leaf=mat2(.94,.34,-.34,.94)*leaf;
 float leafEdge=length(leaf/vec2(.035,.016));
 deco+=.675*ga((leafEdge-1.)/.183)+.314*ga(leaf.y/.004)*ga(leaf.x/.024);
 float trim=1.33*ga((d-.025)*198.)+.553*ga((d-.041)*317.)+.68*ga((d-.153)*386.);
 float halo=ga(d/.043);
 float sparkle=pow(.5+.5*sin(s*.63-4.77*t+d*14.),5.);
 float needle=.65+.35*cos(582.*u+275.*d+1.717*sin(521.*u+1.887*t));
 float point=ga((d-.102)/.033)*pow(.5+.5*sin(s+.56),22.);
 float chain=ga((d-.139)/.01)*pow(.5+.5*cos(19.*s),4.);
 float filigree=(trim*.706+deco*(.325+.354*needle)+chain*.3+.6*point);
 silk+=gold*(.26*halo+filigree*(.73+.57*sheen+.36*sparkle));
 silk+=vec3(.185,.126,.096)*ga((d-.042)/.084)*tr;
 silk*=.86+.149*gleam+.12*pow(hot,3.);
 float comet=abs(rep(.45*u-1.86*t+.45*y));
 silk+=vec3(1.21,.904,.538)*(1.62*ga(comet/.022)*ga((d-.029)/.013)+.44*ga(comet/.081)*ga((d-.031)/.083));
 silk+=vec3(.964,.637,.408)*ga(d/.016)*(.71+.67*gleam);
 vec2 center=vec2(rep(u*1.84+.27)*.543, (v-.473)*.957);
 silk+=vec3(.16,.092,.043)*plum(center/.201,-1.)*.395;
 // Soft focus at the fast moving edges, fully opaque at each camera cut.
 float blur=.019+.056*rush;
 float alpha=S(.001,blur,d);
 frag=vec4(silk,alpha);
}
