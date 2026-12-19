#version 430
uniform mat3 view;
uniform vec3 eye;
uniform float t,lens,focus;
in vec4 particle;
out vec2 coord;
out vec2 blur;
void main(){
 vec3 p=particle.xyz;
 p.y+=.067*(t-22.)+.17*cos(p.x*.83+.45*t);
 p.x+=.21*sin(t*.55+p.z);
 vec3 v=view*(p-eye);
 coord=vec2(gl_VertexID&1,gl_VertexID>>1)*2.-1.;
 float z=max(.05,v.z);
 float f=abs(z-focus);
 float rad=particle.w+.0038*f+.001*z;
 blur=vec2((.26+.49*fract(p.z*78.))*smoothstep(.33,1.45,z)*exp(-z*.065)/(1.+.21*f),smoothstep(0.,4.,f));
 v.xy+=coord*rad;
 gl_Position=vec4(v.xy*lens*vec2(1.125,2.),v.z*1.0001-.042,v.z);
}
