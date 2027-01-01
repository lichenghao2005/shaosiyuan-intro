#version 330
flat in int typeId;
in vec2 tex;
in vec3 glow;
in float core;
out vec4 frag;
float bell(float x) { return exp(-x*x); }
void main(){
    vec3 col;
    if(typeId==0){
        float d=abs(tex.x);
        float px=max(fwidth(tex.x),.00001);
        float aa=sqrt(core*core+.235*px*px);
        float halo=bell(d/(core*3.32));
        float beam=bell(d/aa)*core/aa;
        col=glow*(beam+.16*vec3(.39,.69,1.)*halo);
    }else{
        float r=length(tex);
        if(r>1.)discard;
        if(typeId==1){
            vec2 p=mat2(.971,-.239,.239,.971)*tex;
            float rays=bell(p.x*2.58)*bell(p.y*48.)+.92*bell(p.x*43.)*bell(p.y*1.91);
            col=glow*(bell(r*16.)*1.84+bell(r*6.3)*.46+rays+.17*vec3(.33,.58,1.)*bell(r*2.86));
        }else col=glow*(1.19*bell(r*2.56)+.08*bell(r*1.73));
    }
    frag=vec4(col,0.);
}
