#version 330
in vec2 local;
in vec3 N;
flat in vec4 optics;
out vec4 frag;
void main() {
    float x=local.x,y=local.y;
    float blur=optics.y, tint=optics.z;
    // Broad, slightly asymmetrical outer lobes with a notch at the tip.
    float rib=x+.057*y*(tint-.5);
    float notch=.113*exp(-rib*rib*90.)*smoothstep(.33,.73,y);
    float d=length(vec2(rib/(.568+.163*y),(y+notch)/.761))-1.;
    float width=min(.49,.015+.48*blur*blur+.62*fwidth(d));
    float alpha=optics.x*(1.-smoothstep(-width,width,d));
    vec3 n=normalize(N);
    float fresnel=1.-abs(n.z);
    float sun=abs(dot(n,normalize(vec3(.74,-.58,-.34))));
    float spec=pow(abs(dot(n,normalize(vec3(.59,-.45,-.69)))),10.);
    float mid=exp(-185.*rib*rib);
    float branch=sin(43.*(abs(rib)-.24*y-.13*y*y));
    float vein=(.068*mid+.017*branch)*(1.-blur)*(1.-smoothstep(.2,.64,y));
    float edge=smoothstep(-.23,-.015,d)*(1.-blur);
    vec3 root=mix(vec3(.95,.18,.405),vec3(1.,.516,.606),tint);
    vec3 tip=mix(vec3(1.08,.675,.77),vec3(1.14,.86,.84),tint);
    vec3 c=mix(root,tip,smoothstep(-.75,.79,y));
    c*=.81+.21*sun;
    c+=vec3(1.,.852,.649)*(.14*spec+.12*fresnel+.23*edge*sun+vein);
    c+=vec3(.04,.036,.035)*optics.w;
    frag=vec4(c,alpha);
}
