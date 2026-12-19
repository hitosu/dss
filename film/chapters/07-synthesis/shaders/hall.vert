#version 430
in vec2 uv;
in vec4 org,axis,rot;
uniform float mag,clock;
uniform vec3 offset;
out vec3 pos,local;out float visibility;
flat out float type,seed;
mat2 turn(float a){return mat2(cos(a),sin(a),-sin(a),cos(a));}
void main(){
 type=org.w;seed=rot.w;
 float a=uv.x*6.2831853,b=uv.y*3.14159265;
 vec3 p=vec3(cos(a)*sin(b),sin(a)*sin(b),cos(b));
 local=p;
 float time=clock-250.;
 if(type==7.){
  p*=1.+.066*sin(p.x*5.+p.y*2.+time*.4)*cos(p.z*6.-.25*time)+.035*sin(p.y*13.+p.z*7.);
 }else if(type==2.){
  p.y+=(.6+.45*cos(seed))*p.x*p.x+.075*sin(5.*p.x+time*.6+seed);
  p.z+=.31*sin(p.x*3.+seed);
 }else if(type==3.){
  p.y+=-13.*p.x*p.x+2.8*sin(5.*p.x+seed+.25*time)+1.4*sin(4.*p.z+.7*p.x+.2*time);
  p.z+=.77*p.x*p.x;
 }else if(type==5.){
  p.y+=3.1*sin(3.4*p.x+seed+time*.22)+1.4*sin(9.*p.x-.24*time);
  p.z+=.5*cos(7.*p.x+seed);
 }
 p*=axis.xyz;
 p.yz=turn(rot.x)*p.yz;p.xz=turn(rot.y)*p.xz;p.xy=turn(rot.z+.044*sin(time*.31+seed))*p.xy;
 vec3 drift=vec3(sin(seed+time*.49),cos(seed*.3+time*.33),sin(seed+time*.32))*axis.w;
 pos=org.xyz+p+offset+drift;

 visibility=smoothstep(239.,246.,clock);
 if(type==6.){
  float u=uv.x*3.6-1.8;
  float w=uv.y*6.283185;
  float size=axis.x,m=axis.z;
  float r=axis.y+.086*time;
  float wobble=.27*sin(2.98*u+r)+.093*sin(7.*u+2.*r)+.041*cos(12.*u+r);
  vec3 core=vec3(org.x+wobble,u,org.y+.14*cos(3.5*u+r));
  float theta=8.*u+rot.y+r+.28*sin(14.*u+rot.y);
  float pitch=sin(51.*u+rot.y);
  float width=(.006+.0031*pitch)*rot.x;
  float spread=.021+.006*m;
  core.xz+=spread*vec2(cos(theta),sin(theta))+width*vec2(cos(w),sin(w));
  core.xy=turn(org.z)*core.xy;
  pos=core*size+offset;
  vec3 delta=pos-offset-vec3(5720,-880,-2450);
  if(length(delta)<2250.)pos+=normalize(delta)*(.5*(2250.-length(delta))+420.*smoothstep(0.,800.,2250.-length(delta)));
  local=vec3(u,cos(w),sin(w));
  seed=rot.y;
  visibility*=smoothstep(.035,.25,size*mag)*(1.-smoothstep(1.95,3.6,size*mag));
 }else if(type==4.||type==8.){
  visibility*=1.-smoothstep(1.5,3.5,length(org.xyz)*mag);
 }else if(type==7.){
  visibility*=1.-smoothstep(1.4,2.9,axis.x*mag);
 }
 visibility*=1.-smoothstep(.78,1.84,pos.z*mag);
 float z=1.-mag*pos.z*.42;
 if(visibility<.001 && type==6. && axis.x*mag>3.61){gl_Position=vec4(2.,2.,0.,1.);return;}
 gl_Position=vec4(pos.xy*mag*vec2(1.,1./.5625),clamp(-.32*mag*pos.z,-.998,.998)*z,z);
}

