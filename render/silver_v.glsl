#version 330
// Two comets, each with an opal core, four fine filaments, and drifting sparks.
// Draw 172 instances of 128 quads (768 triangle vertices), blend ONE, ONE.
uniform float t;
uniform vec2 res;
flat out int typeId;
out vec2 tex;
out vec3 glow;
out float core;
const float tau = 6.283185307;
const float A = 16./9.;
const vec2 asp = vec2(A,1.);
float random1(float a) {
    a = fract(a*.10311);
    a *= a+33.33;
    return fract(a*(a+a));
}
vec2 curve(vec2 a,vec2 b,vec2 c,vec2 d,float u) {
    float v=1.-u;
    return v*v*v*a+3.*u*v*(v*b+u*c)+u*u*u*d;
}
vec2 world(vec2 q) {
    float z=1.147+.12*smoothstep(0.,3.23,t);
    float off=.033-.027*smoothstep(0.,3.5,t);
    return vec2(A-z,off)+z*q;
}
vec2 threadPath(float s,float side,float silk) {
    float right=.5+.5*side;
    vec2 ear=world(vec2(mix(.107,.674,right),.091));
    vec2 pin=world(vec2(mix(.223,.532,right),.244));
    vec2 p;
    if (s<.615) {
        float u=s/.615;
        float w=sin(3.72*t-3.52*u+side);
        // The first curve has a long catenary, the second is a smaller inflection.
        vec2 start=vec2(mix(-.024,A+.024,right),mix(.605,.295,right)+.099*w);
        vec2 mid=vec2(mix(.361,1.559,right),mix(.398,.455,right)+.105*w);
        vec2 b=mix(start,mid,.41)+vec2(0.,-.35+.48*right);
        vec2 c=mid+vec2(side*.112,-.127+.13*right);
        p=u<.54?curve(start,b,c,mid,u/.54):
          curve(mid,mid+(mid-c)*.85,ear+vec2(.116*side,.035),ear,(u-.54)/.46);
    } else if(s<.832) {
        // Trace the outside of the ears before curling in toward each blossom.
        vec2 outline=world(vec2(mix(.157,.627,right),.31));
        float u=(s-.615)/.217;
        p=curve(ear,ear+vec2(.011*side,.066),outline+vec2(.062*side,-.094),outline,u);
    } else {
        vec2 outline=world(vec2(mix(.157,.627,right),.31));
        float u=(s-.832)/.168;
        p=curve(outline,outline+vec2(-.025*side,.036),pin+vec2(.008*side,.068),pin,u);
    }
    float k=silk*.85;
    float f=sin(s*tau*1.54+side*1.28-2.08*t+k*.46);
    float g=sin(s*tau*2.57-1.46*t+silk*1.623);
    float width=(1.-.84*smoothstep(.35,.68,s))*(1.-smoothstep(.70,.98,s));
    p.y+=width*k*(.021*f+.0035*g);
    p.x+=width*k*(.0045*g+.0023*f);
    return p;
}
float travel(float sec) {
    return clamp(.762*sec-.18*smoothstep(.43,1.37,sec)+.18*smoothstep(1.22,2.,sec),0.,1.);
}
void main() {
    int instance=gl_InstanceID;
    int part=gl_VertexID/6;
    int k=gl_VertexID%6;
    float x=(k==1||k==2||k==4)?1.:0.;
    float y=(k==2||k==4||k==5)?1.:0.;
    float side=(instance%2==0)?-1.:1.;
    float clock=t-(side>0.?.088:0.);
    float id=float(instance);
    vec3 pearl=mix(vec3(.53,.80,1.),vec3(.78,.75,1.),.5+.5*side);
    vec2 pos;
    core=1.;
    if(instance<10) {
        typeId=0;
        int strip=instance/2;
        float silk=strip==0?0.:(strip==1?1.:(strip==2?-1.:(strip==3?2.36:-1.81)));
        float head=travel(clock-.036*abs(silk));
        float s=(float(part)+x)/128.;
        s=mix(.0,max(head,.0001),s);
        pos=threadPath(s,side,silk);
        vec2 tangent=threadPath(s+.001,side,silk)-threadPath(s-.001,side,silk);
        vec2 normal=vec2(-tangent.y,tangent.x)/max(length(tangent),.000001);
        float lag=max(0.,head-s);
        float pulse=.5+.5*cos(31.*s-12.*t+silk);
        float opacity=smoothstep(.025,.139,clock)*(1.-smoothstep(.82+1.02*s,2.2+.66*s,clock));
        opacity*=.69+.31*smoothstep(.03,.45,s);
        float tail=exp(-6.*lag);
        if(strip>0) opacity*=mix(.26,.52,pulse)*(1.-smoothstep(.53,.92,s)*.64);
        float width=(strip==0?.00083:.00043)*(.86+.74*tail+.22*pulse);
        float extent=width*5.4+1.25/res.y;
        pos+=normal*(2.*y-1.)*extent;
        core=width;
        tex=vec2((2.*y-1.)*extent,lag);
        glow=pearl*opacity*(.70+.94*tail+.16*pulse);
    } else {
        typeId=instance<12?1:2;
        if(part!=0){gl_Position=vec4(3.,3.,0.,1.);glow=vec3(0.);tex=vec2(0.);return;}
        float seed=random1(id+3.86);
        float r=random1(id+.77);
        float phase=random1(id+.34);
        float base=travel(clock);
        float age=clock-(.056+1.77*seed);
        tex=vec2(x,y)*2.-1.;
        if(typeId==1) {
            pos=threadPath(base,side,0.);
            float hit=exp(-pow(abs(clock-1.47)/.119,2.))+.45*exp(-pow(abs(clock-.916)/.088,2.));
            float d=.037+.029*hit;
            pos+=tex*d;
            float opacity=smoothstep(.009,.076,clock)*(1.-smoothstep(1.506,2.17,clock));
            glow=mix(pearl,vec3(.98,.88,.81),.76*hit)*opacity*(.86+.41*hit);
        } else {
            // Each speck stays on its respective filament until it detaches.
            float span=.29+.52*r;
            if(age<=0.||age>=span){gl_Position=vec4(3.,3.,0.,1.);glow=vec3(0.);return;}
            float s=travel(clock-age);
            pos=threadPath(s,side,phase*2.6-1.3);
            vec2 vel=vec2(side*(r-.29),sin(tau*phase))*(.038+.138*phase);
            pos+=age*vel+vec2(0.,.038*age*age);
            float radius=mix(.0014,.0054,phase*phase);
            if(instance%9==0) {radius*=3.6; typeId=1;}
            pos+=tex*radius;
            glow=pearl*(.56+.46*r)*smoothstep(.0,.047,age)*(1.-smoothstep(.18,1.,age/span));
        }
    }
    gl_Position=vec4(pos/asp*2.-1.,0.,1.);
}
