layout(std430,binding=4) readonly buffer Deposits { vec4 land[]; };
out float resting;
in vec3 pos,normal;
in float material,part;
uniform bool depthOnly,mirror;
out vec3 P,N,Q;
out float D;out vec2 bladeUV;uniform int leafStart;
flat out int M;flat out float G;
void main(){
 resting=0.;bladeUV=vec2(0.);G=part;P=pos;Q=pos;N=normal;M=int(material+.1);
 if(M==22){
  float cover=smoothstep(58.15,60.18,T)*(1.-smoothstep(83.,94.,T));
  if(cover<.001){gl_Position=vec4(2.,2.,2.,1.);return;}
  P.y-=part*(1.-cover);
 }else if(M==21){
  const vec2 corners[12]=vec2[12](vec2(-1,0),vec2(-1,1),vec2(1,0),vec2(-1,1),vec2(1,1),vec2(1,0),vec2(-1,0),vec2(1,0),vec2(-1,-1),vec2(1,0),vec2(1,-1),vec2(-1,-1));
  bladeUV=corners[(gl_VertexID-leafStart)%12];
  float id=part;
  float speed=fract(id*47.22),dir=fract(id*131.57);
  float age=T-(53.94+3.22*id+.24*sin(3.*pos.z+pos.x));
  float fall=max(0.,age);
  float growth=smoothstep(95.+id*6.,98.+id*6.,T);
  float leafSize=1.-smoothstep(-.06,.24,age)*.60;
  int k=2*((gl_VertexID-leafStart)/12);
  vec4 target=land[k],soil=land[k+1];
  bool drop=target.w>0.&&T<95.;
  if(T>=95.){fall=0.;leafSize=growth;}
  if(T<95.)leafSize=mix(1.,drop?.72:0.,smoothstep(0.,.27,fall));
  if(T>245.&&fract(id*184.)<.038){
   fall=max(0.,T-249.-fract(id*321.)*13.);
   leafSize=1.-.39*smoothstep(0.,.19,fall);
  }
  if(drop)leafSize*=1.-smoothstep(89.+id*3.,94.95,T);
  float descent=(.87+.46*speed)*fall*smoothstep(-.23,.45,fall);
  if((!drop&&fall>0.&&descent>pos.y+.04)||leafSize<.001){gl_Position=vec4(2.,2.,2.,1.);return;}
  vec3 blade=normal*leafSize;
  blade.xy=turn(fall*(3.+5.*speed))*blade.xy;
  blade.yz=turn(fall*(4.+3.*dir))*blade.yz;
  float drift=sin(T*1.84+pos.z*.83+pos.x*.5);
  vec3 breeze=vec3(.028*drift,.012*drift,.023*drift);
  N=normalize(vec3(dir-.5,.34+.29*cos(fall*6.+id*25.),speed-.5));
  if(drop&&fall>0.){
   float u=clamp(fall/target.w,0.,1.);
   resting=smoothstep(max(.0,target.w-.23),target.w,fall);
   float wind=sin(3.141593*u);
   vec3 center=mix(pos,target.xyz,smoothstep(0.,1.,u));
   center.y=mix(pos.y,target.y,u*smoothstep(-.2,.32,fall));
   center.xz+=wind*vec2(.33+.29*sin(fall*4.+id*21.),.18+.31*sin(fall*(2.+speed)+dir*8.));
   vec2 span=turn(soil.z)*(bladeUV*vec2(.178,.102)*(.87+.32*dir)*leafSize);
   vec3 flatBlade=vec3(span.x,dot(span,soil.xy)+.022*(1.-abs(bladeUV.y))+.016*bladeUV.x*sin(id*193.),span.y);
   P=center+breeze*(1.-resting)+mix(blade,flatBlade,resting);
   N=normalize(mix(N,normalize(vec3(-soil.x,1.,-soil.y)),resting));
  }else{
   P+=blade+breeze;
   P+=vec3((.53+.54*dir)*fall+.24*sin(fall*4.+id*21.)*min(1.,fall),-descent,.33*sin(fall*(2.+speed)+dir*8.)*min(1.,fall)+fall*.5);
  }
 }else if(M==20){
  P.x+=.011*sin(T*1.84+pos.z*.83+pos.x*.5)*smoothstep(1.2,3.6,pos.y);
 }else if(part>1.5){
  float id=part-2.;
  float t=T<28.?T-6.:T<98.?T-33.:T<174.?T-118.:T<252.?T-234.:T-286.;
  float side=T<28.?1.:T<98.?-1.:T<174.?1.:-1.;
  float glide=smoothstep(-.71,.24,sin(1.4*t+id*.94));
  float flap=sin(9.52*t+id*7.61+.27*sin(t*2.1+id));
  float x=abs(P.x);
  P.y+=glide*(x*flap*.59+.15*x*x*cos(t*9.52+id*7.61))+.14*x;
  P.x*=1.-.16*glide*abs(flap);
  float lane=id<.5?0.:(mod(id,2.)<.5?-1.:1.);
  float depth=lane*(id*.52+sin(id*4.));
  P*=.75+.22*sin(id*3.6);
  P.xz*=side;
  P+=vec3((T>=98.&&T<174.?16.:-17.)+depth*.42,5.7+sin(id*4.1)*1.04+.66*sin(.86*t+id*.51)+.09*id,side*(t*6.8-id*.74+1.23*sin(id)));
 }else if(part>.5){
  if(M==0&&cold>.001&&length(pos.xz)>9.88&&abs(pos.y-4.67)<.09){
   float mass=cold*(.65+.35*sin(11.*pos.x+8.*pos.z));
   P.y+=mass*(.105+1.23*(pos.y-4.67));
   P.xz+=mass*normalize(pos.xz)*(length(pos.xz)-10.)*.86;
  }
  mat2 m=turn(1.57079633-el);
  P.yz=m*P.yz;N.yz=m*N.yz;P.y+=11.5;
 }
 if(depthOnly){gl_Position=vec4(castSun(P),1.);return;}
 vec3 v=P;if(mirror)v.y=-v.y;
 vec3 q=view*(v-eye);
 D=q.z;
 gl_Position=vec4((F*q.xy+shift*q.z)*vec2(1.,1.77777778),1.00008*q.z-.08,q.z);
}
