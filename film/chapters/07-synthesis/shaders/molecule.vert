#version 430
in vec3 A,B;
in vec4 data;
uniform float scale,yaw,pan,roll;
flat out vec3 a,b;
flat out vec4 info;
out vec2 q;
uniform int lightPass,lightCount;
layout(std430,binding=3) readonly buffer Sources {vec4 sources[];};
flat out mat3 illumination;
flat out vec3 fill;

vec3 project7(vec3 x){
 x.x-=pan;
 x.xz=mat2(cos(yaw),sin(yaw),-sin(yaw),cos(yaw))*x.xz;
 x.xy=mat2(cos(roll),sin(roll),-sin(roll),cos(roll))*x.xy;
 float z=1.-scale*x.z*.42;
 return vec3(x.xy*scale/z,x.z);
}
void main(){
 a=project7(A);b=project7(B);info=data;
 info.x*=scale/(1.-scale*(a.z+b.z)*.21);
 vec2 corner=vec2(gl_VertexID&1,gl_VertexID>>1);
 illumination=mat3(0.);fill=vec3(0.);
 bool atom=all(equal(A,B));
 if(lightPass==2 && !atom){gl_Position=vec4(2,2,0,1);q=vec2(0);return;}
 if(atom && lightPass==0){
  for(int j=0;j<lightCount;j++){
   vec4 lamp=sources[2*j];
   vec3 delta=lamp.xyz-A;
   float rr=dot(delta,delta);
   if(rr<.000001||rr>6.25)continue;
   vec3 power=sources[2*j+1].rgb*(lamp.w*lamp.w/(rr+.08))*(1.-smoothstep(1.,6.25,rr));
   vec3 pos=project7(lamp.xyz);
   vec3 dir=normalize((pos-a)*vec3(1.,1.,scale));
   illumination+=outerProduct(power,dir);fill+=power;
  }
 }
 float bound=atom?(lightPass==2?8.0:(lightPass==0?1.03:5.6)):1.04;
 q=mix(min(a.xy,b.xy)-info.x*bound,max(a.xy,b.xy)+info.x*bound,corner);
 gl_Position=vec4(q.x,q.y/.5625,0,1);
}
