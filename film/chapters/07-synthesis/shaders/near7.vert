#version 430
in vec3 pos,meta;
in vec2 tex;
uniform float zoom,opacity;
out vec2 st;
out float energy;
flat out float phase,idx,lead;
void main(){
 float z=1.-zoom*pos.z*.42;
 gl_Position=vec4(pos.xy*zoom*vec2(1.,1./.5625),-.32*zoom*pos.z*z,z);
 phase=meta.x;idx=meta.y;lead=100.;
 st=tex;
 energy=meta.z*opacity*mix(.64,1.,smoothstep(-350.,120.,pos.z));
}
