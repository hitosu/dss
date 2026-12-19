#version 430
in vec3 tint;
out vec4 frag;
void main(){
 vec2 v=gl_PointCoord-.5;
 float r=dot(v,v);
 frag=vec4(tint*(exp(-106.*r)+.084*exp(-19.*r)),0.);
}
