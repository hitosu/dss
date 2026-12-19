uniform sampler2D art,world,milky,stone;
uniform float clock,zoom,roll;
uniform int mode;
in vec2 uv;out vec4 frag;
float spin=0.,incline=0.,textureGain=0.;
vec3 flowAt(vec2 st,float lod){
 vec2 u=abs(fract(.5*st)*2.-1.);
 return textureLod(art,.004+.992*u,lod).rgb;
}
float pin(vec2 p){
 vec2 id=floor(p);
 float q=hash(id);
 vec2 z=fract(p)-.18-.64*vec2(hash(id+1.),hash(id+11.));
 return smoothstep(.76,1.,q)*(g(length(z)*25.)+.1*g(length(z)*8.));
}
vec3 heavens(vec2 q,float exposure){
 vec2 x=.5+.19*turn(-.61)*q;
 vec3 f=textureLod(gas,abs(1.-2.*fract(.5*x)),1.).rgb;
 vec3 l=textureLod(milky,.5+.22*turn(.51)*q,2.4).rgb;
 return exposure*(vec3(.006,.008,.023)+f*f*vec3(.56,.32,.83)+l*l*.036)+vec3(.73,.85,1.)*(pin(q*24.)+.52*pin(q*57.));
}
// Tapered pigment and a low halo along spiralling streamlines.
vec3 embers(vec2 p,float age,float twist,vec3 tint,float beat){
 float r=max(.003,length(p));
 float a=atan(p.y,p.x)/6.2831853;
 float light=0.;
 for(int j=0;j<2;j++){
  float k=float(j),n=39.+18.*k;
  float theta=a+twist*(.107*log(.26+r)+.025*sin(r*3.7+k))+.23*k;
  vec2 cell=vec2(fract(theta)*n,-log(r)*1.41+(1.54+.41*k)*age);
  vec2 h=floor(cell);
  float pick=hash(h+3.);
  vec2 v=fract(cell)-vec2(.22+.56*hash(h+17.),.31+.24*hash(h+7.));
  float lengthScale=.79+.94*hash(h+13.);
  float y=v.y*lengthScale;
  float x=v.x*(8.8+9.*r);
  float head=g(x)*g(37.*y);
  float tail=g(x*(1.25+max(y,0.)*6.))*g(y*(y>0.?9.:25.));
  float aura=g(.43*x)*g(11.*y);
  light+=smoothstep(.53,.93,pick)*(.56*head+.39*tail+.16*aura);
 }
 return tint*light*smoothstep(.12,.48,r)*(.46+.17*beat+.08*drums.w);
}
float burst(float t,float r){
 float d=r-(t+.24)*2.4;
 return g(d*5.)+.46*g((d+.36)*13.)+.19*g((d+.53)*27.);
}
vec2 tides(vec2 p,float t){
 float w=burst(t,length(p));
 return p+vec2(p.x,-p.y)*(.098*w+.026*drums.w*sin(clock*4.+length(p)*8.));
}
