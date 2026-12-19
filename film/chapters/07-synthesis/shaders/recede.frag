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
uniform float visible7;
void material7(){
 vec2 d=b.xy-a.xy;
 float r=info.x,k=info.y,p=info.z;
 if(any(notEqual(a,b))){
  if(k>=0. && lightPass==0)discard;
  if(k<0.){
   float h=clamp(dot(q-a.xy,d)/max(dot(d,d),1e-10),0.,1.);
   vec2 diff=(q-mix(a.xy,b.xy,h))/max(r,.000001);
   float m=length(diff);
   if(m>=1.)discard;
   vec3 hue=k< -2.5?vec3(1.,.49,.076):k< -1.5?vec3(.034,.59,.81):vec3(.61,.34,.15);
   float light=plasma7(vec2(h*.24+.032*seconds+.24*info.w,m*.21+.16*info.w));
   float depth=mix(a.z,b.z,h);
   float rear=smoothstep(0.,4.,-depth);
   gl_FragDepth=.5-.16*(depth*scale+.48*r*sqrt(1.-m*m));
   float lum=1.-.58*rear;
   if(lightPass==0){
    float alpha=(k< -1.5?.85:.54)*(1.-smoothstep(.51,1.,m));
    frag=vec4(alpha*lum*hue*(.16+.36*light+.27*g7(m*3.)),alpha);
   }else{
    float shine=.27*g7(m*3.5)+.12*g7((m-.48)*11.);
    frag=vec4(lum*hue*shine*(.52+.68*light+.81*p),0.);
   }
   return;
  }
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
 if(abs(k-.65)<.02)hue=vec3(.048,.61,.89);
 if(abs(k-.88)<.02)hue=vec3(1.,.69,.24);
 float pulse=.94+.16*p;
 if(lightPass==2){
  // Light scattered by the already rendered plasma density.
  float falloff=(1.-smoothstep(3.5,7.95,m))/(1.+.19*m*m);
  float surface=plasma7(.5+.26*v/max(1.,m)+.17*k+.022*(12.875+seconds)+.085*sin(info.w));
  gl_FragDepth=.5;
  frag=vec4(mix(hue,vec3(.64,.56,.38),.3)*falloff*(.64+surface)*pulse*.245,0.);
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
 vec3 sphere=hue*(.34+.72*glow+.54*z)*mix(.72,1.,k)+mix(vec3(1.,.73,.42),vec3(.57,.88,1.),float(abs(k-.65)<.02))*g7(length(v-hotspot)*mix(4.35,3.,k));
 // Local emissivity and directional light from other moving atoms.
 float hot=smoothstep(.29,.82,glow);
 vec3 radiation=mix(hue,vec3(1.,.81,.31),.48*hot)*hot*(.65+.25*p);
 vec3 incident=max(vec3(0.),.29*fill+illumination*vec3(v,z));
 sphere+=emission7*(radiation+incident*1.14*(.53+glow));
 float alpha=1.-smoothstep(mix(.60,.95,k),1.,m);
 frag=vec4(sphere*alpha*pulse,alpha);
}

void main(){
 material7();
 frag*=visible7;
}
