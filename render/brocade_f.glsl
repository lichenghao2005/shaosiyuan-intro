#version 330
in vec2 st;
in vec4 tint;
out vec4 frag;
uniform float t;
void main(){
 float x=abs(st.x);
 float roll=sin(st.y*36.-3.7*t);
 float spec=pow(.5+.5*cos(st.x*3.8+roll*2.2),5.);
 float h=pow(.5+.5*cos(st.x*61.+roll*.85),7.);
 float silver=step(.8,tint.b);
 vec3 body=tint.rgb+vec3(.7,.61,.43)*(.62*spec+.135*h+smoothstep(.81,.97,x));
 float ridges=cos(39.*st.y+st.x*1.7-4.1*t);
 float border=exp(-225.*pow(abs(x-.775+.058*ridges),2.));
 float gold=sin(168.*st.y-16.*t);
 body+=vec3(.95,.62,.13)*border*(.33+.24*gold);
 float opacity=tint.a*(1.-smoothstep(.827,1.,x))*(.78+.22*spec);
 frag=vec4(body+silver*.43,opacity);
}
