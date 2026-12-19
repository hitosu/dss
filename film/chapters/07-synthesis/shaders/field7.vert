#version 430
in vec4 root,params;
uniform float visible7;
uniform float zoom,t,cycle;
uniform vec3 pan;
out vec2 st;
out float energy;
flat out float phase,idx,lead;
void main(){
 float u=float(gl_VertexID>>1)/24., side=float(gl_VertexID&1)*2.-1.;
 float seed=root.w;
 vec2 dir=vec2(cos(params.x),sin(params.x)),up=vec2(-dir.y,dir.x);
 float a=params.y+.12*sin(.32*t+seed);
 float s=(u-.5)*params.z;
 float tilt=s*a;
 float bend=1.55*sin(5.1*u+seed+.35*t);
 vec3 xyz=root.xyz+pan+vec3(dir*s*sqrt(1.-a*a)+up*(side*4.7+bend),tilt);
 float z=1.-.42*zoom*xyz.z;
 float gain=zoom/max(.1,z);
 float distance5=length(root.xyz);
 energy=smoothstep(236.,244.,t)*smoothstep(.0005,.0025,gain)*(1.-smoothstep(.016,.043,gain));
 energy*=smoothstep(.35,.88,z)*(1.-smoothstep(1.2,3.4,z));
 energy*=mix(.64,1.,smoothstep(-350.,120.,root.z));
 energy*=1.-smoothstep(1.8,2.5,zoom*distance5-1.);
 energy*=mix(.86,.21,smoothstep(250.7,254.,t))*visible7;
 st=vec2(u*params.z,side*4.7);
 phase=seed+.39*(t-240.)+.19*cycle;
 idx=seed;
 lead=clamp((cycle-177.-params.w)*2.4+5.,0.,params.z);
 gl_Position=vec4(xyz.xy*zoom*vec2(1.,1./.5625),clamp(-.32*zoom*xyz.z,-.996,.996)*z,z);
 if(energy==0. && (zoom*distance5>3.51||t<=236.||t>=260.))gl_Position=vec4(2.,2.,0.,1.);
}

