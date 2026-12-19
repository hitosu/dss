#version 330
in vec2 center,delta;
in float z,size,strength,tint,hot;
uniform vec2 resolution;
uniform float thrust;
out vec2 uv;
flat out vec4 shape;
flat out vec3 color;
void main(){
 float d=length(delta);
 vec2 dir=d>.01?delta/d:vec2(1.,0.);
 vec2 perp=vec2(-dir.y,dir.x);
 vec2 s=vec2(gl_VertexID%2,gl_VertexID/2)*2.-1.;
 uv=s*vec2(d*.5+size*2.9,size*2.9);
 vec2 at=center+dir*uv.x+perp*uv.y;
 gl_Position=vec4(2.*at/resolution,0.,1.);
 shape=vec4(d*.5,size,strength,z);
 color=mix(vec3(.47,.798,1.),vec3(1.,.908,.683),smoothstep(.31,.94,tint));
 color=mix(color,vec3(1.,.538,.16),hot*thrust);
}
