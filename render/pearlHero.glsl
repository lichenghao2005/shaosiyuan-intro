#version 330
in vec2 uv;
uniform float t;
uniform vec2 res;
uniform sampler2D heaven,blossomRear,blossomSmile,lotusProfile,noiseTex,pet;
out vec4 frag;
#define S smoothstep
#define sat(x) clamp(x,0.,1.)
const float A=1.77777778;
const vec2 aspect=vec2(A,1.);
const vec3 pearl=vec3(.72,.926,1.),rose=vec3(1.,.43,.25), blush=vec3(1.,.635,.5), ice=vec3(.195,.52,1.);
float ga(float x){return exp(-x*x);}
mat2 rot(float x){return mat2(cos(x),sin(x),-sin(x),cos(x));}
float n(vec2 p){return textureLod(noiseTex,p/256.,0.).r;}
float fb(vec2 p){return .58*n(p)+.27*n(p*2.11)+.15*n(p*4.37);}
vec3 flare(vec2 p,vec3 col,float r){
 p=p*aspect/r;
 return col*(.28*ga(length(p)*.38)+1.83*ga(length(p)*1.1)+.53*ga(p.y*7.)*ga(p.x*.054)+.52*ga(p.y*2.6)*ga(p.x*.245));
}
vec3 spark(vec2 p,vec3 col,float r){
 p=rot(.24)*p*aspect/r;
 return col*(.36*ga(length(p)*.69)+1.3*ga(length(p)*3.6)+ga(p.y*6.)*ga(p.x*1.)+ga(p.y*.47)*ga(p.x*8.));
}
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



vec3 glint(vec2 d,vec3 color,float width,float a){
 vec2 q=rot(a)*d/width;
 float dist=length(q);
 float g=.58*ga(dist*1.1)+.08*ga(dist*.45);
 float spike=ga(q.x*18.)*ga(q.y*.86)+ga(q.y*23.)*ga(q.x*.46);
 vec2 w=rot(.7854)*q;
 g+=.6*spike+.28*(ga(w.x*29.)*ga(w.y*2.45)+ga(w.y*27.)*ga(w.x*2.45));
 return color*(g+1.66*ga(dist*6.7));
}
vec3 jewel(vec2 q,vec2 anchor,float moment,float spread,float size,vec3 color){
 float s=(t-moment)/spread;
 return glint(q-anchor,color,size,.38+.184*s)*ga(s);
}
vec3 lightDetail(vec2 p,vec3 tex,float shot){
 float lum=dot(tex,vec3(.246,.623,.131));
 float slope=dot((p-vec2(.58,.35)),vec2(.79,-.517));
 float sw=slope+.60-.96*S(4.32,6.39,t);
 float lateral=slope-.35+1.23*S(6.02,8.,t);
 float facemask=1.-S(.145,.242,length((p-vec2(.36,.475))*vec2(1.,.92)));
 float gold=S(.095,.29,tex.r-tex.b)*S(.28,.67,lum);
 vec3 sheen=vec3(1.,.83,.42)*gold*(.184*ga(sw/.088)+.064*ga(lateral/.084))*(1.-facemask);
 vec2 p1=mix(vec2(.25,.449),vec2(.246,.454),shot);
 vec2 p2=mix(vec2(.382,.372),vec2(.376,.373),shot);
 vec3 ir=vec3(0);
 for(int j=0;j<2;j++){
   vec2 eye=j==0?p1:p2;
   vec2 d=p-eye;
   float rad=length(d);
   float halo=ga((rad-.013)/.0048)*S(.10,.24,lum)*(1.-S(.576,.706,lum));
   float wave=ga((t-4.893-float(j)*.067)/.299);
   ir+=vec3(.38,.96,.75)*halo*S(-.003,.006,d.y+.33*d.x)*(.067+.186*wave);
   vec2 spot=vec2(.0022*cos(t*4.+float(j)),-.0035-.002*wave);
   ir+=glint(d-spot,vec3(1.,.945,.827),.0066,.18+float(j)*.35)*(.20+.53*wave);
   ir+=vec3(.355,.775,1.)*ga(length(d+vec2(.004,-.0055))/.00194)*.45;
 }
 sheen+=ir;
 sheen+=jewel(p,vec2(.528,.259),5.955,.163,.029,vec3(1.,.82,.59));
 sheen+=jewel(p,vec2(.578,.316),6.121,.123,.013,vec3(.92,.97,1.));
 sheen+=jewel(p,vec2(.668,.416),6.28,.135,.014,vec3(1.,.86,.66));
 sheen+=jewel(p,vec2(.813,.438),6.457,.184,.023,vec3(1.,.846,.47));
 sheen+=jewel(p,vec2(.131,.664),5.591,.169,.017,vec3(1.,.917,.61));
 sheen+=jewel(p,vec2(.422,.796),6.936,.194,.022,vec3(1.,.838,.526));
 sheen+=jewel(p,vec2(.349,.722),7.117,.174,.015,vec3(1.,.882,.65));
 float goldThread=S(.52,.88,lum)*S(.04,.32,tex.r-tex.b)*S(.628,.806,p.y)*(1.-S(.49,.69,p.x));
 sheen+=vec3(1.,.782,.368)*.41*goldThread*ga((p.x-.106+.194*(p.y-.643)-.68*S(6.36,7.61,t))/.064);
 return sheen;
}
vec3 dash(vec2 q,vec2 at,vec2 dir,float now,float length0){
 vec2 p=(q-at)*aspect;
 float age=dot(p,dir);
 float d=abs(dot(p,vec2(-dir.y,dir.x)));
 float a=now-age;
 float head=ga(length(p-now*dir)/.0032);
 float glow=ga(length(p-now*dir)/.017);
 return vec3(.765,.85,1.)*(head*1.4+glow*.18+S(-.001,.0001,a)*ga(a/length0)*(.77*ga(d/.00089)+.18*ga(d/.0035)));
}
vec3 nightHalo(vec2 u,float day){
 vec2 p=(u-vec2(.562,.457))*aspect;
 float r=length(p);
 float a=atan(p.y,p.x);

 float s=.412+.081*S(0.,2.88,t)+.28*S(2.41,3.54,t);
 float rotA=.157*t-.32;
 float theta=a+rotA;
 float petals=pow(.5+.5*cos(12.*theta),.52);
 float ring=ga((r-s)/.0012)+.33*ga((r-s-.009)/.00131);
 ring+=.23*ga((r-s)/.011);
 float rad=s-.047*(1.-petals);
 ring+=.55*ga((r-rad)/.00113);
 float br=ga((r-s+.022)/.0043)*pow(.5+.5*cos(144.*theta),6.);
 float fade=S(.295,1.392,t)*(1.-S(2.35,3.255,t));
 float soft=.18+.82*S(.0,.49,cos(2.*a+1.1*t));
 vec3 v=vec3(.47,.727,1.)*(ring*.39+br*.30)*soft;

 float fold=mod(theta+.261799,.5235988)-.261799;
 vec2 d=vec2(r*cos(fold)-s,r*sin(fold));
 v+=glint(d,vec3(.878,.816,1.),.013,.43)*.57;
 v+=.23*vec3(.174,.291,.709)*ga((r-s+.045)/.13);
 return v*fade;
}
vec3 litPalace(vec2 q,vec3 source,float day){
 float start=ga((t-2.686)/.61);
 vec3 z=vec3(0.);
 float localSweep=ga((length((q-vec2(.565,.46))*aspect)-.92*S(2.28,3.48,t))/.112);
 float yellow=sat((source.r-source.b)*3.8+.10)*S(.4,.87,source.r);
 z+=vec3(1.,.636,.24)*yellow*(.43*start+.242*localSweep);
 vec2 d=(q-vec2(.156,.154))*aspect;
 float rad=length(d),phi=atan(d.y,d.x);
 float gl=ga((rad-.066)/.011)*S(.29,.88,source.r)*pow(.5+.5*sin(2.*phi+3.6*t),3.);
 z+=vec3(.893,.673,.336)*gl*day*.68;
 z+=jewel(q,vec2(.156,.083),3.397,.40,.028,vec3(1.,.833,.47));
 z+=jewel(q,vec2(.230,.358),4.25,.38,.022,vec3(1.,.87,.69));
 z+=jewel(q,vec2(.113,.662),5.12,.26,.015,vec3(1.,.84,.55));
 float sweep=q.y+.17*q.x+.017*sin(q.y*37.);
 float glow=ga((sweep-.07-.74*S(2.78,4.036,t))/.082);
 z+=vec3(.661,.371,.108)*glow*yellow*(1.-S(.249,.347,q.x))*.411;
 vec2 h=(q-vec2(.863,.132))*aspect;
 z+=vec3(.878,.491,.245)*(.18+.086*sin(t*4.15)+.025*sin(8.*t))*
    ga(length(h)/.078)*day;
 return z;
}

vec4 prem(vec2 p){ vec4 a=textureLod(blossomRear,p,0.);float s=S(.18,.82,a.a);return vec4(a.rgb*s,s);}
float rim(vec2 q){
 vec2 d=vec2(.00123,0.);
 vec4 dx=prem(q+d)-prem(q-d);
 vec4 dy=prem(q+d.yx)-prem(q-d.yx);
 vec4 weights=vec4(.25,.53,.22,1.);
 float g=length(vec2(dot(dx,weights),dot(dy,weights)));
 return pow(sat((g-.037)*2.45),1.25);
}
vec3 palace(vec2 u,float day){
 float push=S(2.49,6.4,t);
 float z=1.11-.090*S(.1,4.1,t)+.102*S(4.2,7.93,t)+.067*S(3.04,4.46,t)*(1.-S(4.93,6.65,t));
 vec2 q=(u-.5)/z+.5+vec2(.020*(1.-day)-.013*push,.014*(1.-day)+.009*push);
 float arc=S(3.24,4.72,t);
 q.x+=.018*S(3.18,3.84,t)-.041*S(3.7,4.68,t)+.019*S(4.6,6.11,t);
 q.y+=.005*sin(arc*6.283)*S(3.42,3.85,t);
 q=clamp(q,vec2(.001),vec2(.999));
 float lod=.36+1.42*push+.48*ga((t-4.095)/.412);
 vec3 c=textureLod(heaven,q,lod).rgb;
 vec3 dark=c*vec3(.137,.161,.271)*(.46+.52*day)+vec3(.013,.022,.082);
 float lamp=sat(c.r*2.94-1.5-c.b*1.31);
 float twinkle=.93+.12*sin(4.*t+q.x*15.+q.y*9.);
 dark+=lamp*vec3(.138,.134,.151)*twinkle;
 vec2 a=u-.5;
 float aurora=fb(vec2(u.x*5.3-t*.19,u.y*2.1+t*.23));
 dark+=vec3(.09,.21,.32)*ga(length(a)*1.9)*aurora;
 vec3 bright=c*vec3(.93,.93,.984)+vec3(.034,.002,.019)+lamp*rose*.13*twinkle;
 float h=fb(vec2(u.x*6.2-t*.46,u.y*14.+t*.054));
 bright+=vec3(.112,.088,.117)*(h*.75)*S(.37,1.,u.y);
 float reveal=S(2.25,3.62,t-.235*(length((u-vec2(.59,.41))*aspect)-.34));
 vec3 bg=mix(dark,bright,reveal);
 bg+=litPalace(q,c,day)+nightHalo(u,day);
 bg+=dash(u,vec2(.011,.019),normalize(vec2(.99,.37)),(t-.28)*.59,.16)*ga((t-.74)/.39)*.74;
 bg+=dash(u,vec2(.994,.025),normalize(vec2(-.93,.52)),(t-.77)*.47,.115)*ga((t-1.21)/.34)*.66;
 vec2 sun=vec2(.851,.512);
 vec2 rays=(q-sun)*aspect;
 float theta=atan(rays.y,rays.x);
 float shafts=fb(vec2(theta*22.+.37*t,.37*t));
 bg+=blush*(.21+.24*shafts)*day*ga(length(rays)*1.98);
 float y=q.y;
 for(int j=0;j<3;j++){
  float x=j==0?.27:j==1?.82:.247;
  float fall=ga((q.x-x)*117.)*S(.55,.60,y)*(1.-S(.76,.85,y));
  bg+=pearl*(.17+.17*sin(13.*y-t*4.))*fall*fb(vec2(500.*q.x,29.*q.y-5.*t))*day;
 }
 return bg;
}
vec4 creature(vec2 u){
 vec2 pos=spiritPos(t);
 float s=spiritScale(t);
 vec2 st=rot(-.15*sin(4.*t))*(u-pos)*aspect/s+.5;
 if(any(lessThan(st,vec2(.002)))||any(greaterThan(st,vec2(.998))))return vec4(0.);
 vec4 p=textureLod(pet,st,2.);
 p.a=sat((p.a-.015)*1.04)*spiritVis(t);
 p.rgb+=jewel(st,vec2(.525,.69),5.004,.204,.058,vec3(1.,.86,.57))*.8;
 return p;
}
void main(){
 float turn=S(3.41,4.94,t), bloom=S(2.32,3.6,t);
 float day=bloom;
 vec2 u=uv;
 vec3 col=palace(u,day);
 float z=zoom(t);
 float off=topMargin(t);
 vec2 q=sourceUV(u,t);
 vec4 person=vec4(0.);
 float on=1.-S(2.63,3.33,t);
 

 if(q.x>.0001&&q.y>.0001&&q.x<1.&&q.y<1.){
  if(t<firstCut){
   vec4 p=textureLod(blossomRear,q,0.);
   p.a=S(.07,.95,p.a);
   float d=q.y+.20*abs(q.x-.39)+.035*sin(q.x*8.-q.y*5.)+.023*fb(q*13.);
   float phase=1.346*S(.096,2.82,t)-.084;
   float edge=S(d-.039,d+.018,phase);
   float hot=ga((phase-d)/.034);
   vec2 pinL=vec2(.23,.28),pinR=vec2(.548,.28);
   float dist=min(length(q-pinL),length(q-pinR));
   float wave=dist+.034*fb(q*vec2(8.,11.))-mix(-.105,1.18,S(2.13,3.58,t));
   float chrom=1.-S(-.082,.079,wave);
   float luma=dot(p.rgb,vec3(.31,.56,.13));
   vec3 dusk=vec3(.016,.046,.143)+vec3(.084,.133,.205)*luma*luma;
   vec3 body=mix(dusk,p.rgb*vec3(1.,.987,1.),chrom);
   float birth=edge*.87+chrom*.13;
   col=mix(col,body,p.a*birth);
   if(on>.001){
     float outline=rim(q);
     float lights=.78+.23*sin(21.*q.y-16.*t)+.11*sin(31.*q.x+t*17.);
     vec3 silver=pearl*outline*(edge*(.93+.35*lights)+hot*1.2)+ice*hot*(.19+.36*outline)*p.a;
     vec3 luster=mix(silver,vec3(1.,.75,.47)*outline*.27,chrom);
     float warm=ga(wave/.065);
     luster+=vec3(1.,.768,.43)*(warm*(.125*p.a+.693*outline)+ga(wave/.008)*(.092*p.a+.42*outline));
     luster+=jewel(q,pinL,1.46,.165,.033,pearl)+jewel(q,pinR,1.49,.162,.034,pearl);
     luster+=jewel(q,vec2(.205,.333),1.694,.156,.022,pearl)+jewel(q,vec2(.577,.333),1.683,.154,.021,pearl);
     luster+=jewel(q,pinL,2.36,.188,.061,vec3(1.,.702,.358))+jewel(q,pinR,2.397,.202,.055,vec3(1.,.714,.39));
     col+=on*luster;
   }
  }else{
   if(t<lastCut){
    // Single closed-eye profile. A moving sunlight rim picks out her lashes.
    person=textureLod(lotusProfile,q,0.);
    person.a=sat((person.a-.016)*1.04);
    vec3 base=person.rgb;
    float lum=dot(base,vec3(.26,.64,.10));
    float filament=S(.09,.26,base.r-base.b)*S(.43,.802,lum);
    float edgeLight=ga((q.x+.26*q.y-.124-.916*S(3.59,4.51,t))/.089);
    float stroke=S(.168,.324,length(q-vec2(.247,.505)));
    person.rgb+=vec3(1.,.738,.38)*filament*edgeLight*.185*stroke;
    float fur=ga((q.x-.693)/.21)*ga((q.y-.24)/.123);
    person.rgb+=vec3(1.,.751,.394)*.086*fur*filament;
    person.rgb+=jewel(q,vec2(.484,.286),3.946,.132,.0185,vec3(1.,.845,.567))*.72;
    person.rgb+=jewel(q,vec2(.508,.345),4.043,.086,.0106,vec3(1.,.866,.652))*.72;
    person.rgb+=jewel(q,vec2(.563,.460),4.143,.093,.0072,vec3(1.,.927,.782))*.77;
    person.rgb+=jewel(q,vec2(.567,.487),4.237,.137,.015,vec3(.88,.957,1.))*.75;
    person.rgb+=jewel(q,vec2(.783,.548),4.317,.138,.0126,vec3(1.,.713,.44));
    // The band of light follows the eyelid. No interpolation or warping of the face.
    float lid=ga((q.y-.416+.437*(q.x-.273))/.0085)*ga((q.x-.268)/.044);
    person.rgb+=vec3(1.,.709,.537)*lid*.093*ga((q.x-.198-.151*S(3.77,4.192,t))/.021);
    float cheek=ga(length((q-vec2(.193,.501))*vec2(1.,.66))/.125);
    person.rgb+=vec3(.042,.033,.023)*cheek;
    person.rgb*=vec3(.969,.963,1.008);
   }else{
    // Eyes and lips come from the SAME exposure; the veil reveals her smile.
    person=textureLod(blossomSmile,q,0.);
    person.a=sat((person.a-.016)*1.04);
    person.rgb+=lightDetail(q,person.rgb,1.);
   }
   col=mix(col,person.rgb,person.a);
  }
 }
 vec4 pup=creature(u);
 col=mix(col,pup.rgb,pup.a);
 float x=1.-z/A;
 float edge=ga(length((u-vec2(x,.927))*aspect)/.147);
 col+=edge*vec3(.41,.26,.33)*S(1.39,2.37,t)*(1.-S(3.1,3.55,t));
 col+=flare(vec2(uv.x-.535,uv.y-.16-.55*S(2.2,3.262,t)),vec3(.78,.86,1.),.088)*ga((t-2.71)/.25)*.053;
 col+=blush*.073*ga((t-2.77)/.303);
 col+=flare(u-vec2(.855,.589),vec3(1.,.63,.42),.045)*day*(.27+.13*sin(t*2.26))*S(.648,.846,u.x);
 col+=vec3(.10,.068,.051)*ga((t-4.61)/.12)*ga(length((u-vec2(.661,.45))*aspect)*2.);
 frag=vec4(col,1.);
}


