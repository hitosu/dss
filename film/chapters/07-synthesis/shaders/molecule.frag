#version 430
flat in vec3 a,b;
flat in vec4 info;
flat in mat3 illumination;
flat in vec3 fill;
uniform float emission7;
in vec2 q;
uniform sampler2D paint;
uniform float scale,seconds;
uniform int lightPass;
out vec4 frag;
float g7(float x){return exp(-x*x);}
float plasma7(vec2 v){
 vec3 f=textureLod(paint,.01+.48*(1.-abs(2.*fract(.5*v)-1.)),.4).rgb;
 return dot(f,vec3(.11,.79,.27));
}
const int shot=0;
const float u=0.;
float t;
vec4 drums;
float key(int i){return .17+.22*info.z;}
float voice(float x){return .23*info.z;}
// BAND6
void main(){
 vec2 d=b.xy-a.xy;
 float r=info.x,k=info.y,p=info.z;
 if(any(notEqual(a,b))){
  if(lightPass==0)discard;
  float h=dot(q-a.xy,d)/max(dot(d,d),1e-9);
  if(h<=0.||h>=1.)discard;
  t=seconds+info.w*1.93;
  drums=vec4(p);
  gl_FragDepth=.5-.16*mix(a.z,b.z,h)*scale;
  float strength=1.044*smoothstep(0.,.115,r/scale);
  vec2 dy=dFdy(q)*.32,dx=dFdx(q)*.32;
  vec3 light=band6(q+dx+dy,a.xy,b.xy,strength)+band6(q-dx-dy,a.xy,b.xy,strength)
            +band6(q+dx-dy,a.xy,b.xy,strength)+band6(q-dx+dy,a.xy,b.xy,strength);
  frag=vec4(.25*light,0.);
  return;
 }
 vec2 v=(q-a.xy)/r;
 float m=length(v);
 vec3 hue=mix(vec3(1.,.16,.028),vec3(1.,.56,.07),k);
 float pulse=.94+.16*p;
 if(lightPass==2){
  // Light scattered by the already rendered plasma density.
  float falloff=(1.-smoothstep(3.5,7.95,m))/(1.+.19*m*m);
  float surface=plasma7(.5+.26*v/max(1.,m)+.17*k+.022*(12.875+seconds)+.085*sin(info.w));
  gl_FragDepth=.5;
  frag=vec4(mix(vec3(1.,.40,.09),vec3(1.,.88,.32),k)*falloff*(.64+surface)*pulse*.245,0.);
  return;
 }
 if(lightPass==1){
  gl_FragDepth=.5-.16*(a.z*scale+r*1.01);
  float halo=mix(.16,1.,k)*g7((m-1.)*8.)+.41*g7(m*.42)+.084*g7(m*.17);
  // Limit accumulated haze in dense chains while preserving the plasma limb.
  halo*=1.-smoothstep(1.1,4.5,m);
  frag=vec4(hue*halo*mix(.62,1.,k)*pulse,0.);
  return;
 }
 if(m>=1.)discard;
 float z=sqrt(max(0.,1.-m*m));
 gl_FragDepth=.5-.16*(a.z*scale+r*z);
 float fly=12.875+seconds;
 float glow=plasma7(.5+.26*v+.17*k+.022*fly+.085*sin(info.w));
 vec2 hotspot=vec2(.27,.37)+.095*vec2(sin(info.w),cos(2.*info.w));
 vec3 sphere=hue*(.34+.72*glow+.54*z)*mix(.72,1.,k)+vec3(1.,.73,.42)*g7(length(v-hotspot)*mix(4.35,3.,k));
 // Local emissivity and directional light from other moving atoms.
 float hot=smoothstep(.29,.82,glow);
 vec3 radiation=mix(hue,vec3(1.,.81,.31),.48*hot)*hot*(.65+.25*p);
 vec3 incident=max(vec3(0.),.29*fill+illumination*vec3(v,z));
 sphere+=emission7*(radiation+incident*1.14*(.53+glow));
 float alpha=1.-smoothstep(mix(.60,.95,k),1.,m);
 frag=vec4(sphere*alpha*pulse,alpha);
}
