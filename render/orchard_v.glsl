#version 330
// 8 by 10 cells per instance, in far-to-near order. The camera looks down +Z.
uniform float t;
out vec2 local;
out vec3 N;
flat out vec4 optics;
const float tau=6.283185307;

float hash(uint x) {
    x^=x>>16u; x*=0x7feb352du; x^=x>>15u;
    x*=0x846ca68bu; x^=x>>16u;
    return float(x>>8u)/16777216.;
}
mat2 spin(float a) {
    float c=cos(a),s=sin(a);
    return mat2(c,s,-s,c);
}
void main() {
    uint id=uint(gl_InstanceID)*13u+435u;
    float h=hash(id), j=hash(id+1u), k=hash(id+2u);
    float f=hash(id+3u), sway=hash(id+4u);
    float depth=clamp((float(gl_InstanceID)+.5)/112.,0.,1.);
    float nearZ=smoothstep(.865,1.,depth);
    float seconds=t-2.35;
    float wind1=smoothstep(3.54+.29*f,4.68+.16*f,t);
    float wind2=smoothstep(7.13+.28*k,8.19+.15*f,t);
    float breeze=.8*wind1+.94*wind2;
    float stage=seconds+.35*breeze;
    float arc=tau*h+(1.37+1.28*j)*stage;
    float speed=.106+.047*h+.059*depth+.083*nearZ;
    float drift=(.044+.068*depth)*seconds + breeze*(.16+.128*depth);
    float side=mix(1.,-.76,step(.76,k));
    vec2 path=vec2(
        hash(id+5u)*1.48+side*(drift+.042*cos(arc)+.032*sin(3.2*h+stage)),
        hash(id+6u)*1.48+speed*seconds+.039*sin(arc)-.09*breeze
             +.037*j*cos(2.*stage+4.*k));
    vec2 center=mod(path,1.48)-.24;
    // Petals unfurl from the flower pins and catch the wind at the turn.
    float pinFlight=0., pinSize=1., pinFade=1.;
    if(gl_InstanceID>=66&&gl_InstanceID<94){
        float turn=step(80.,float(gl_InstanceID));
        float side0=mix(-1.,1.,float(gl_InstanceID%2));
        float origin=mix(2.35,3.42,turn)+.35*h;
        pinFlight=max(0.,t-origin);
        float u=pinFlight;
        float force=1.-exp(-1.76*u);
        float lift=sin(2.89*u+j*2.)*.05*u+.117*u*u;
        center=vec2(.571+side0*.112,.372)+vec2(
           side0*force*(.131+.517*f)+.079*u*turn,
           force*(-.508+.973*j)+lift);
        pinFade=smoothstep(.0,.32,u)*(1.-smoothstep(1.27,2.43,u));
        pinSize=.27+1.038*force;
    }
    float radius=length((center-vec2(.536,.465))*vec2(1.64,1.));
    float cover=smoothstep(.274+nearZ*.064,.418+nearZ*.071,radius);
    cover*=smoothstep(.08,.22,length((center-vec2(.913,.268))*vec2(1.77,1.)));
    float fade=smoothstep(2.35+f*.32,3.34+.38*k,t);
    float dof=.08+.21*(1.-smoothstep(.06,.43,depth))+.76*nearZ;
    float alpha=fade*pinFade*cover*(.70+.27*j)*(1.-.28*nearZ);
    optics=vec4(alpha,dof,hash(id+7u),.65+.6*h);
    if(alpha<.001) {gl_Position=vec4(-4.,-4.,0.,1.);return;}

    int n=gl_VertexID/6, b=gl_VertexID%6;
    float x=float(n%8+((b==1||b==2||b==4)?1:0))*.25-1.;
    float y=float(n/8+((b==2||b==4||b==5)?1:0))*.2-1.;
    local=vec2(x,y);
    // A thin petal cupped along its central vein, with a curled tip.
    float curl=.14+.08*j+.024*cos(arc);
    float twist=.155*(k-.5)+.053*sin(arc);
    float ridge=.1+.063*h;
    vec3 p=vec3(.43*x,.72*y, ridge*x*x+curl*y*y+twist*x*y+.059*y*y*y);
    vec3 normal=normalize(vec3(-(2.*ridge*x+twist*y)/.43,
                            -(2.*curl*y+twist*x+.177*y*y)/.72,1.));
    float roll=side*(stage*(1.06+2.51*f)+tau*k)+.54*sin(arc);
    float pitch=(.44+.83*j)*cos(arc*.87+f);
    float yaw=tau*sway+.72*sin(arc*.8)+side*(.93*h+.39)*stage;
    mat2 R=spin(roll),P=spin(pitch),Y=spin(yaw);
    p.xz=R*p.xz; p.yz=P*p.yz; p.xy=Y*p.xy;
    normal.xz=R*normal.xz; normal.yz=P*normal.yz; normal.xy=Y*normal.xy;
    N=normal;
    float size=pinSize*(.014+.036*depth+.107*nearZ)*(.77+.66*sway);
    size*=1.+.4*wind2+.11*sin(stage*1.42+3.7*f);
    float w=1.+p.z*size;
    vec2 screen=(center*2.-1.)*w + p.xy*size*vec2(1.125,2.);
    gl_Position=vec4(screen,0.,w);
}
