#version 430
in vec3 place17;uniform sampler2D puffs,fiber;
uniform int dust;
uniform float clock,night17;
in vec2 uv;
flat in vec4 data;
out vec4 frag;
float g(float x){return exp(-x*x);}
float t;
float sq(float x){return x*x;}
vec3 gold=vec3(1.,.45,.12),cyan=vec3(.12,.84,1.);
float wisps(vec2 p,float lod){return textureLod(fiber,.03+.94*abs(2.*fract(p*.5)-1.),lod).g;}
float key(int j){return .24*data.y;}
float voice(float x){return .21*data.y;}
float pin(vec2 p){return g(length(fract(p)-.5)*34.);}
const float u=0.;
const int shot=0;
vec4 drums;
mat2 turn(float a){return mat2(cos(a),sin(a),-sin(a),cos(a));}
// BAND7
void main(){
 if(dust==1){
   vec2 p=uv;
   if(data.z<0.)p.x=1.-p.x;
   vec2 st=(vec2(mod(data.y,2.),floor(data.y/2.))+vec2(p.x,1.-p.y))*.5;
   vec4 color=texture(puffs,st);
   vec2 feather=smoothstep(vec2(0.),vec2(.17),min(p,1.-p));
   float alpha=smoothstep(.32,.355,p.y)*color.a*data.x*feather.x*feather.y;
   vec3 dye=vec3(.94,.57,.35);
   if(data.z>1.5){
    dye=mix(vec3(1.12,.71,.43),vec3(.19,.21,.49),night17);
    dye+=1.36*light17(place17,vec3(0,1,0),vec3(0,0,1),0.);
    alpha*=.48+.72*texture(fiber,vec2(uv.x*.9-clock*.026,uv.y*.5)).g;
   }
   frag=vec4(color.rgb*color.rgb*dye*alpha,alpha);
 }else{
   t=clock+data.x*1.93;
   drums=vec4(data.y);
   vec2 p=vec2(uv.x,(uv.y-.5)*.39);
   vec3 glow=band6(p,vec2(0.),vec2(1.,0.),.46+data.y*.74);
   float front=g((p.x-fract(clock*.89+data.x))*5.);
   float spine=g((p.y-.012*sin(p.x*3.14159)*sin(t))*37.);
   glow+=mix(vec3(1.,.46,.12),vec3(.04,.83,1.),p.x)*spine*(.21+.76*front)*data.y;
   frag=vec4(glow*smoothstep(.002,.29,data.y)*1.43,0.);
 }
}
