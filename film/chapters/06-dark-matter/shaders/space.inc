uniform sampler2D cosmos,saturn;
vec3 gold=vec3(1.,.49,.145),cyan=vec3(.22,.70,1.),peach=vec3(1.,.73,.42),lilac=vec3(.72,.34,.86);
float ease(float a,float b){return smoothstep(a,b,u);}
float sq(float x){return x*x;}
float peak(float x,float w){return g(x/w);}
vec2 fold6(vec2 a){return 1.-abs(2.*fract(.5*a)-1.);}
float wisps(vec2 x,float lod){return textureLod(cosmos,vec2(.509,.009)+.482*fold6(x),lod).r;}
vec3 field(vec2 q,float h){
 vec2 st=turn(h*.59)*q;
 vec3 m=textureLod(gas,.5+.33*turn(.62)*st,1.7).rgb;
 vec3 b=textureLod(milky,.5+.29*st,1.6).rgb;
 vec3 pigment=mix(vec3(.11,.15,.34),vec3(.48,.16,.27),.5+.46*sin(3.*st.x+h));
 vec3 a=.014*vec3(.42,.61,1.4)+pigment*(m.r*m.b*.85+b.b*.14)+.083*m*m;
 for(int i=0;i<3;i++){
  float k=float(i);
  vec2 v=st*(11.+16.*k)+k*1.5;
  vec2 cell=floor(v);
  float r=hash(cell);
  vec2 d=fract(v)-.18-.64*vec2(hash(cell+1.),hash(cell+11.));
  float f=length(d)*25./(1.+k*.58);
  float br=.25+.26*voice(r)*float(i==0)+.44*sq(r);
  a+=mix(peach,vec3(.49,.73,1.),hash(cell+4.))*smoothstep(.70,.99,r)*br*(g(f*1.29)+.09*g(f*.32));
 }
 return a;
}
float plasma(vec2 v){
 vec3 f=textureLod(cosmos,.01+.48*fold6(v),.4).rgb;
 return f.g*.79+f.b*.27+f.r*.11;
}
float stellarEdge(vec2 w,float clock6){
 return length(w)-1.-.024*(plasma(.5+.26*w+.1*vec2(sin(.21*clock6),cos(.23*clock6)))-.4);
}
vec3 photosphere(vec3 c,vec2 pos,float r,vec3 hue,float energy,float externalGlow){
 float d=length(pos),rr=d/r;
 vec2 w=pos/r;
 float th=atan(w.y,w.x);
 float v=voice(th/TAU+.5);
 float l=1.+.12*energy+.06*drums.x;
 float s=d-r;
 vec3 halo=hue*(.46*g(s/(r*.44+.015))+.14*g(s/(r*1.22+.053))+.071*g(s/(r*2.+.17)));
 float flare=g(pos.y/(.0017+.014*r))*g(pos.x/(.13+r*2.))*.32+g(pos.x/.0022)*g(pos.y/(.043+.41*r))*.12;
 if(shot==6||shot==7)flare*=smoothstep(.003,.021,r);
 c+=externalGlow*l*(halo+hue*flare);
 if(rr<1.65){
  vec2 n=vec2(atan(w.x,sqrt(max(.001,1.-dot(w,w))))/3.14,asin(clamp(w.y,-1.,1.))/3.14);
  float mag=plasma(.52+n*.83+vec2(t*.008,.016*sin(t*.32+w.x*3.)));
  float grain=plasma(.71+n*2.34-vec2(.013*t,0.));
  vec3 body=hue*(.50+.74*mag+.34*grain)+vec3(.99,.93,.81)*(.16+.23*mag+.22*g(rr*1.75));
  body*=1.-.23*pow(min(rr,1.),5.);
  float eruptions=plasma(.5+.26*w+.1*vec2(sin(.21*t),cos(.23*t)));
  float edge=rr-1.-.024*(eruptions-.4);
  float corona=(g(edge*51.)+.52*g(edge*10.)+.5*g(edge*4.))*sq(eruptions+.14)*(.58+v);
  c=mix(c,body*l,1.-smoothstep(-.001,.001,edge*r));
  c+=hue*(corona+.78*g(edge*r/(.001+r*.018)))*l*mix(1.,externalGlow,smoothstep(.0,.011,edge));
 }
 return c;
}
vec3 star(vec3 c,vec2 pos,float r,vec3 hue,float energy){
 return photosphere(c,pos,r,hue,energy,1.);
}
// Disc overlap is used for scattered light only, never to dissolve either surface.
float visible6(float d,float r,float s){
 if(d>=r+s)return 1.;
 if(d<=r-s)return 0.;
 float x=(d*d+r*r-s*s)/(2.*d);
 float y=sqrt(max(0.,r*r-x*x));
 float area=r*r*acos(clamp(x/r,-1.,1.))+s*s*acos(clamp((d-x)/s,-1.,1.))-d*y;
 return clamp(1.-area/(3.14159265*s*s),0.,1.);
}
vec3 occultation(vec3 c,vec2 q,vec2 a,vec2 b,float r,float s){
 vec2 sep=b-a;
 float d=length(sep);
 float visible=visible6(d,r,s);
 vec2 v=(q-b)/s;
 vec2 radial=v/max(.00001,length(v));
 vec2 limb=b+s*radial*(1.-stellarEdge(radial,t));
 float uncovered=smoothstep(-.009,.046,stellarEdge((limb-a)/r,t)*r);
 float edge=stellarEdge(v,t);
 float glow=mix(1.,uncovered,smoothstep(.0,.016,edge));
 vec2 ray=(q-a)/r;
 float outside=stellarEdge(ray,t)*r;
 float psi=atan(v.y,v.x);
 float corona6=wisps(.5+turn(.034*t)*normalize(v)*(.43+.06*sin(6.*psi+.3*t))+.034*v,.76);
 float strands=.28+.34*sq(sin(11.*psi+sin(3.*psi+t*.1)))+.79*corona6;
 float height=max(0.,edge);
 float veil=g(height/(.35+.72*corona6))*(.15+.45*strands*strands)+.43*g(height*.91)*sq(corona6);
 vec3 haze=mix(vec3(.26,.57,1.),vec3(.65,.86,1.),corona6);
 float lost=1.-visible;
 c+=cyan*.11*visible*g(length(q-b)*1.43);
 c=photosphere(c,q-b,s,cyan,drums.w,glow);
 c+=haze*veil*lost*(.41+.12*drums.w)*smoothstep(.0,.014,edge);
 float ambient=mix(1.,mix(.23,1.,smoothstep(-.036,.09,edge)),uncovered);
 // Outer atmosphere of the blue companion survives total occultation.
 float aligned=1.-smoothstep(.018,.129,d);
 float radialGap=max(0.,length(q-b)-r);
 float rays=.56+.44*strands;
 float mantle=g(radialGap/(.055+.068*corona6))*rays+.43*veil;
 c+=aligned*vec3(.055,.59,1.85)*mantle*smoothstep(.0,.024,edge);
 c=photosphere(c,q-a,r,gold,drums.z,ambient*.70*(1.-.82*aligned));
 // The cooler foreground star has lower surface brightness throughout this shot.
 float disc=1.-smoothstep(-.001,.001,outside);
 c*=1.-.31*disc;
 vec2 dir=sep/max(.0001,d);
 float contact=d+s-r;
 float spark=g((contact-.008)*78.)*smoothstep(-.007,.004,contact);
 vec2 point=a+dir*r;
 vec2 m=q-point;
 float shine=1.64*g(length(m)*34.)+.66*g(length(m)*9.)+.36*g(length(m)*3.8);
 shine+=.93*g(m.y*370.)*g(m.x*3.2)+.36*g(m.x*376.)*g(m.y*8.);
 vec2 tangent=turn(.78)*m;
 shine+=.5*g(tangent.x*280.)*g(tangent.y*10.);
 c+=vec3(.68,.91,1.)*spark*shine*.80;
 return c;
}
vec3 band6(vec2 q,vec2 a,vec2 b,float amount){
 vec2 d=b-a;float l=max(.0001,length(d));
 vec2 v=turn(-atan(d.y,d.x))*(q-a)/l;
 float x=v.x;
 if(x<=0.||x>=1.)return vec3(0.);
 float w=sin(x*3.14159);
 // Keep the orbital arc visible above the limb. Sky first, then moons and rings.
 float arch=shot==2?.047+.092*u:shot==4?.10-.031*u:0.;
 v.y-=arch*w;
 float spread=(shot==2||shot==4)?.42:1.;
 vec3 sum=vec3(0.);
 for(int j=0;j<6;j++){
  float k=float(j),p=x*5.+k*1.2+t*.19;
  float center=spread*w*(.115*sin(p)+.032*cos(8.*x+.34*t+k));
  float y=(v.y-center)/(.02+.98*w);
  float m=wisps(vec2(x*1.21+.043*t*(mod(k,2.)-.5),.53+y*5.+k*.18),.8);
  float line=(.19*g(y*32.)+.28*g(y*78.)+.13*g(y*13.))*m;
  vec3 hue=mix(gold,cyan,smoothstep(.06,.96,x+.14*sin(p)));
  sum+=hue*(line*(.53+key(j*2)+.15*drums.z)+pin(vec2(x*103.+k-t*(1.+k*.26),y*90.))*g(y*21.)*.77);
 }
 float strand=v.y-.036*spread*w*sin(6.*x+t*.29);
 float fil=(.12*g(strand*78.)+.23*g(strand*238.))*(.49+.52*wisps(vec2(x*2.-t*.024,.5+strand*12.),.5));
 vec3 hue=mix(gold,cyan,smoothstep(.12,.88,x));
 float shine=.4+.45*sq(cos(4.*x-.72*t))+.42*voice(x);
 return (sum+fil*hue*shine)*amount*pow(w,.32);
}

