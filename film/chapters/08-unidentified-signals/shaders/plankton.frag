#version 430
uniform float hit19;
in vec2 coord,blur;
out vec4 frag;
void main(){
 float d=dot(coord,coord);
 float a=blur.x*exp(-d*(5.6-3.25*blur.y))*(1.-smoothstep(.57,1.,d));
 frag=vec4(vec3(.82,.97,1.)*a*(1.+.42*hit19),a);
}
