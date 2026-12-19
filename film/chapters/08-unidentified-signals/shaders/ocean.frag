in vec2 uv;
uniform vec4 cutPlane[57];
uniform vec3 panel;
uniform int letters[20];
float dt;
uniform sampler2D script8;
float carve(vec2 u,int add){
 int i=int(floor(u.x));if(i<0||i>=20||abs(u.y)>.55)return 0.;
 int k=letters[i];if(k<0)return 0.;
 k+=add;
 float centers[6]=float[6](116.,316.,517.,719.,912.,1123.);
 vec2 at=vec2(186.+294.*float(k%4),centers[k/4]);
 vec2 box=vec2((k==2?177.:255.)*(fract(u.x)-.5),-u.y*180.);
 vec2 v=(at+box)/1254.;
 float l=.22+clamp(log2(200.*max(length(dFdx(u)),length(dFdy(u)))),0.,3.);
 return textureLod(script8,v,l).r+.23*textureLod(script8,v,l+1.7).r;
}
float rune(vec2 u){return carve(u,12)*(.89+ga((floor(u.x)-hit)*.57)*ping*2.3);}
float emberZ(float k){return 2.43*cos(t*.79+.6);}
float rubyFlux(vec3 P,float k){return .205+.045*sin(t*1.8)+.14*beat;}
vec3 inkLight(float k){return vec3(1.,.008,.115);}
// MATERIAL
void main(){
 dt=t;
 vec3 D=normalize(vec3((uv-.5)*vec2(1.77778,1.),-1.28));
 vec3 c=sea(D);
 vec3 o=transpose(basis)*eye,d=transpose(basis)*D;
 float near=0.,far=200.,other=-100.;
 vec3 n=vec3(0);
 if(length(o-d*dot(o,d))<4.25){
 for(int i=0;i<57;i++){
 vec4 f=cutPlane[i];float b=dot(d,f.xyz),a=-(dot(o,f.xyz)+f.w)/b;
 if(b<0.){if(a>near){other=near;near=a;n=f.xyz;}else other=max(other,a);}
 else far=min(far,a);
 }
 }else far=-1.;
 float depth=100.;
 if(near<far&&near>0.){
 vec3 p=o+d*near;
 depth=near;
 float edge=exp(-42.*max(0.,near-other));
 vec3 q=tex(p.xy*.21+.1*p.z);
 float grain=.4*q.x+.33*tex(p.xy*.95+p.z*.29).y+.27*tex(p.xy*3.4).z;
 vec3 r=refract(d,n,.84);
 vec3 through=sea(normalize(basis*mix(r,d,.52)));
 vec3 b=ruby(p,p,vec3(0),-d,n,through,grain,edge,beat);
 vec3 R=basis*reflect(d,n);
 b+=sea(R)*(.072+.58*pow(1.+dot(d,n),4.))*(.56+q.y);
 b+=vec3(.65,.85,.9)*pow(max(0.,dot(R,sun)),24.)*(.34+.66*grain);
 if(n.z>.99999){
 vec2 v=(p.xy-panel.xy)/(panel.z*vec2(.086,.239))+vec2(10.,0.);
 float ink=rune(v);
 b+=ink*vec3(2.28,.42,.52)*(.84+.16*grain+.36*drum);
 b+=vec3(.18,.003,.026)*ga(v.y*1.65)*ga(p.x*.45);
 }
 c=mix(c*.52,b,distFog(near));
 }
 vec3 pt=o+d*max(0.,dot(-o,d));
 c+=vec3(.115,.001,.025)*ga(pt.y*.68)*ga(pt.x*.32)*ga(pt.z*.66)*(.54+.23*beat+.75*drum);
 frag=vec4(c,depth);
}
