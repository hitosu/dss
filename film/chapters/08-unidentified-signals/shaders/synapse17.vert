#version 430
uniform mat3 view;
uniform vec3 eye;
uniform float lens;
in vec4 A,B,D;
in vec2 q;
out vec2 st;
flat out vec4 data;
void main(){
 float u=q.x;
 vec3 mid=A.xyz+(B.xyz-A.xyz)*u+4.*u*(1.-u)*D.xyz;
 vec3 dir=view*(B.xyz-A.xyz+4.*(1.-2.*u)*D.xyz);
 vec3 v=view*(mid-eye);
 vec2 tangent=dir.xy*v.z-dir.z*v.xy;
 float width=D.w>0.?.081:.046;
 v.xy+=normalize(vec2(-tangent.y,tangent.x))*width*q.y;
 gl_Position=vec4(v.xy*lens*vec2(1.125,2.),v.z*1.0001-.042,v.z);
 st=q;
 data=vec4(A.w,B.w,D.w,length(B.xyz-A.xyz));
}