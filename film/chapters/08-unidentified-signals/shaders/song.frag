#version 430
in vec3 C;
in vec2 coords;
in float strength;
in float phase8;
out vec4 frag;
uniform float t;
float g(float x){return exp(-x*x);}
void main(){
 float y=coords.x,x=coords.y;
 float phase=41.*y-19.*t+phase8;

 float u=x-.26*sin(29.*y+phase8)*sin(y*3.);
 float ray=.084*g(1.66*x)+.84*g(19.*u)+.53*g(27.*(x+.27*cos(phase*.63)))+.43*g(5.8*x)+.18*g(2.3*x);
 float w=ray*strength*crest19(y,phase8,t)*(1.-smoothstep(.56,1.,y));
 frag=vec4(C*w,0.);
}
