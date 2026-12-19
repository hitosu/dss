#version 430
uniform vec3 eye;
in vec4 loc;
in vec2 id;
out vec2 q;
flat out vec4 sph;
flat out vec2 key;
void main(){
 q=(vec2(gl_VertexID&1,gl_VertexID>>1)*2.-1.)*1.38;
 sph=loc;key=id;
 vec3 a=loc.xyz-eye;
 if(id.x==0.){gl_Position=vec4(q/1.38,0.,1.);return;}
 float radius=loc.w;
 if(id.x< -1.5)radius+=.0036*abs(length(a)-length(eye))+.0011*length(a);
 gl_Position=vec4((a.xy+q*radius)*vec2(1.44,2.56),0.,-a.z);
}
