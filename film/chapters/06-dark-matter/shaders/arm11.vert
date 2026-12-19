#version 430
in vec3 pos;
in float level;
in vec2 seed;
uniform float age,pixels;
out vec3 tint;
void main(){
 float pull=smoothstep(0.,13.,min(9.,age));
 float span=span12(age);
 float roll=-.53+.32*pull+.026*max(age-9.,0.);
 float z=1./(span*level)-pos.z;
 vec2 q=mat2(cos(roll),-sin(roll),sin(roll),cos(roll))*pos.xy/max(.001,z);
 gl_Position=vec4(q/vec2(1.,.5625),0.,1.);
 float lit=pow(seed.x,6.);
 float f=smoothstep(.0,.11,z)*(1.-smoothstep(1.6,4.,z));
 float radius=(3.+14.*lit)/max(.06,z);
 gl_PointSize=clamp(radius*pixels,1.,132.);
 tint=mix(vec3(.42,.67,1.),vec3(1.,.6,.28),seed.y)*f*(.12+.96*lit);
 if(z<=0.||length(q)<.0005*span||f<.001)gl_Position.x=5.;
}
