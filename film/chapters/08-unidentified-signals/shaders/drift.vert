#version 430
uniform mat3 view;
uniform vec3 eye;
uniform float lens;
uniform int dust;
in vec4 A,B;
out vec3 place17;out vec2 uv;
flat out vec4 data;
void main(){
 vec2 p=vec2(gl_VertexID&1,gl_VertexID>>1);
 vec3 s=view*(A.xyz-eye);
 if(dust==1){
  s.x+=(p.x-.5)*B.x; s+=view*vec3(0.,(p.y-.32)*B.y,0.);
  data=vec4(A.w,B.zw,0.);
 }else{
  vec3 b=view*(B.xyz-eye);
  vec2 d=(b.xy/b.z-s.xy/s.z);
  float l=length(d);
  s=mix(s,b,p.x);
  s.xy+=normalize(vec2(-d.y,d.x))*(p.y-.5)*l*s.z*.39;
  data=vec4(A.w,B.w,0.,0.);
 }
 place17=eye+transpose(view)*s;uv=p;
 gl_Position=vec4(s.xy*lens*vec2(1.125,2.),s.z*1.0001-.042,s.z);
}
