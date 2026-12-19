// Background emitter and foreground deflector stay on distinct planes.
vec3 universe(vec2 v,float which,float age,float depth,float detail){
 float r=length(v);
 if(r>=1.)return vec3(0.);
 vec2 p=turn(-age*.46/sqrt(.047+r*r))*v;
 vec2 cent=which<.5?vec2(.244,.758):vec2(.753,.781);
 vec2 st=cent+.238*p;
 vec3 texel=textureLod(cosmos,clamp(st,vec2(.5*which+.008,.509),vec2(.5*which+.491,.991)),depth).rgb;
 float feather=1.-smoothstep(.72,.98,r);
 float az=atan(p.y,p.x)/TAU+.5;
 float notes=voice(az+.14*r);
 float grain=wisps(.5+p*2.3,.2);
 vec3 pigment=texel*(.88+.43*grain+.44*notes)+vec3(.23,.49,.91)*sq(texel.b)*(.18+.46*drums.y);
 pigment+=peach*(g(12.*r)*.25+.91*g(36.*r));
 if(detail>.1){
  float lit=pin(p*67.)+.53*pin(p*122.+2.1);
  pigment+=mix(gold,cyan,r)*lit*(.17+texel.r)*detail;
  pigment+=mix(cyan,peach,smoothstep(.35,.68,r))*(.07+.14*notes)*texel.r*wisps(p*8.,.3);
 }
 return pigment*feather;
}
vec3 orbiters(vec2 v,float age,float amount){
 vec3 c=vec3(0.);
 for(int i=0;i<12;i++){
  if(i==3||i==4)continue; // two tracks are occupied by the binary
  float j=float(i),r=.21+j*.048;
  float angle=age*.46/sqrt(.047+r*r)+j*2.4;
  vec2 d=turn(-angle)*v-vec2(r,0.);
  float dotR=.0035+.003*key(i);
  float dotGlow=g(length(d)/dotR)+.25*g(length(d)*39.);
  float trail=g((length(v)-r)*265.)*g((d.y+.08)*9.)*(1.-smoothstep(-.005,.025,d.y))*step(-.2,d.x);
  c+=mix(gold,cyan,j/11.)*(1.65*dotGlow+trail*.67)*(.64+key(i));
 }
 return c*amount;
}
vec3 lensSky(vec2 src,float pump){
 vec3 c=field(src,.03)*.84;
 for(int j=0;j<3;j++){
  float k=float(j);
  vec2 cell=src*(3.4+k*1.3)+7.*k;
  vec2 ix=floor(cell);
  float a=hash(ix+1.);
  vec2 delta=fract(cell)-.26-.48*vec2(a,hash(ix+2.));
  vec2 p=turn(a*TAU)*delta;
  p.y*=1.3+2.*hash(ix+7.);
  float radius=.035+.167*pow(a,4.);
  float r=length(p)/radius;
  if(r<1.){
   c+=mix(peach,vec3(.46,.72,1.),hash(ix+32.))*g(3.*r)*(.36+.41*a+.16*pump);
   c+=universe(p/radius,step(.53,a),a,1.8,0.)*.4;
  }
 }
 return c;
}
vec2 def6(vec2 p,float re,float core){return p*re/sqrt(dot(p,p)+core*core);}
vec3 swarm(vec2 q,float k){
 vec3 c=vec3(0.);
 for(int i=0;i<3;i++){
  vec2 cell=q*(6.+3.*float(i))+k*21.+float(i)*3.;
  vec2 h=floor(cell);
  float seed=hash(h+33.);
  vec2 x=turn(seed*TAU)*(fract(cell)-.3-.4*vec2(seed,hash(h)));
  float ell=length(x*vec2(1.,1.+2.3*seed));
  vec3 hue=mix(peach,vec3(.63,.78,1.),hash(h+3.));
  c+=hue*(.86*g(ell*37.)+.43*g(ell*13.)+.12*g(ell*6.))*(.24+seed);
 }
 c=c*g(length(q)*2.8);
 vec2 p=turn(.81*k)*q*vec2(1.1,1.8);
 return c+peach*(g(length(p)*36.)+.45*g(length(p)*10.));
}
// Advect filaments at different depths through shearing, counter-rotating gas.
vec3 cloud6(vec2 q,float k,float hit){
 if(dot(q,q)>1.44)return vec3(0.);
 float age=t-211.57;
 vec2 v=turn(.26*k)*q;
 float l=0.;
 for(int n=0;n<4;n++){
  float z=float(n)-1.5;
  float time6=age*(.87+.092*z)+k*3.1;
  vec2 p=v+z*vec2(.018*sin(.24*time6),.022*cos(.32*time6+k));
  p.x*=1.+.29*hit;
  p.y*=1.-.12*hit;
  vec2 pivot=vec2(.14*k*sin(.33*time6+z),.115*cos(.29*time6+k));
  vec2 x=p-pivot;
  p=pivot+turn(k*(.09*time6+.65*hit)*g(length(x)*3.8))*x;
  p.y+=.032*sin(14.*p.x+.59*time6+z)+.019*sin(24.*p.x-.41*time6+k);
  p.x+=.036*sin(12.*p.y-.52*time6+1.6*z)+.012*cos(26.*p.y+.73*time6);
  vec2 uv6=.5+p*.91+k*.12+vec2(.011*time6,.093*z);
  float fil=wisps(uv6,.32);
  float f=wisps(.4+p*2.7+fil*.05+.07*z+vec2(-.009*time6,.0),.65);
  float r=length(p*vec2(1.52,2.));
  float density=.12+.85*fil+.53*fil*fil+.31*f;
  l+=g(r*1.68)*density*(n==1?.54:(n==2?.24:.11));
 }
 vec3 hue=mix(vec3(.93,.19,.28),vec3(.44,.19,.79),.5+.5*k);
 return hue*l*(.54+.47*hit+.23*drums.y+.49*voice(v.x+.5));
}
vec3 clusters(vec2 q,float flow){
 float hit=g(flow*2.);
 vec2 a=vec2(flow*.63,.061-.095*flow),b=vec2(-flow*.63,-.069+.095*flow);
 float drag=flow>0.?(.32*flow+.036*sin(3.14*flow)):flow;
 vec2 ga=vec2(.63*drag,.061-.095*drag),gb=vec2(-.63*drag,-.069+.095*drag);
 vec2 src=q-def6(q-a,.173,.089)-def6(q-b,.153,.083);
 vec3 c=lensSky(src,drums.y);
 c+=universe(turn(.44)*(src-vec2(.136,.052))/.149,0.,0.,.52,1.)*vec3(.44,.9,1.22);
 c+=universe(turn(-.72)*(src+vec2(.113,.036))/.122,1.,0.,.43,1.)*.92;
 c+=cloud6(q-ga,-1.,hit)+cloud6(q-gb,1.,hit);
 c+=swarm(q-a,1.)+swarm(q-b,-1.);
 c+=vec3(.94,.37,.27)*g((abs(q.x)-.13+.42*q.y*q.y)*48.)*g(q.y*4.2)*hit*(.29+.19*drums.x);
 return c;
}
float facet(vec2 q){
 vec2 p=abs(q);
 return max(p.y,dot(p,vec2(.8660254,.5)));
}
vec3 crystal(vec3 c,vec2 q,float radius,float f){
 vec2 p=turn(.13+.57*f)*q/radius;
 float a=atan(p.y,p.x);
 float side=TAU/6.;
 float k=floor(a/side);
 vec2 local=turn(-side*(k+.5))*p;
 float r=facet(p);
 float y=local.y;
 float v=voice(k/6.);
 float ridge=g((r-1.)*98.);
 float split=g((r-.90)*94.);
 float cut=g((abs(y)-.57735*local.x)*98.);
 float fl=.5+.5*cos(side*k+f*3.6);
 float hit=g((y+.42-.92*f)*12.);
 vec2 coord=p*.32+.48+.064*vec2(sin(k+f*4.),cos(k+f*3.));
 vec3 foil=textureLod(stone,.018+.96*fold6(coord),.8).rgb;
 float bubbles=wisps(p*.56+.52,.61);
 float L=pow(max(0.,1.-r),2.);
 vec3 gold6=vec3(1.,.55,.12);
 vec3 body=vec3(.105,.06,.015)+gold6*(.22+.19*fl+.32*bubbles+.08*hit)*(.44+.89*foil.r);
 body+=gold6*(.65*L+.14*cut+.22*split+.11*ridge+.12*hit);
 body=mix(body,vec3(.14,.061,.022)+peach*(.16+.84*fl)*(.37+foil.g)+hit*peach*.83,smoothstep(.88,.91,r));
 float gap=smoothstep(.91,.946,r)*(1.-smoothstep(.956,.966,r));
 body*=1.-.83*gap;
 body+=peach*(ridge+.27*split+.64*g((r-.966)*240.))*(.59+.57*fl);
 body+=gold6*(.32+.41*v)*cut*smoothstep(.04,.85,r);
 float orb=length(p);
 float ball=.129;
 vec3 heart=vec3(.81,.13,.018)*(.63+.39*sin(p.y))+peach*g(length(p-vec2(-.03,.05))*19.);
 body=mix(body,heart,1.-smoothstep(.123,.13,orb));
 body+=gold6*(.58*g((orb-ball)*81.)+.4*g(orb*4.));
 return mix(c,body,1.-smoothstep(.996,1.006,r))+gold6*(.12*g((r-1.)*17.)+.028*g((r-1.)*3.));
}
vec3 ending(vec2 q){
 float d=t-335.85-3.15*(1.-smoothstep(339.,354.14,t));
 float z=smoothstep(0.,38.,d);
 float spot=smoothstep(43.,62.,d);
 float f=smoothstep(49.,70.,d);
 vec2 p=turn(.13+.15*z)*q;
 vec3 c=field(p,8.)*(.78-.61*z);
 float shrink=exp(-5.1*z);
 vec2 sep=turn(d*.061)*vec2(.43,.12)*shrink;
 float extent=.422*shrink;
 vec2 a=turn(-.51-.023*d)*(p+sep)*vec2(1.,1.74);
 vec2 b=turn(.63-.015*d)*(p-sep)*vec2(1.,1.17);
 c+=universe(a/extent,0.,.034*d,.31+z*3.,.78)*vec3(.64,.86,1.)*(1.-spot);
 c+=universe(b/extent,1.,.037*d,.31+z*3.,1.)*vec3(1.,.74,.49)*(1.-spot);
 c+=band6(p,sep,-sep,1.67*(1.-smoothstep(.60,.89,z)));
 float rad=length(p);
 c+=mix(peach,cyan,.5+.5*sin(d*.31))*(.95*g(rad*109.)+.11*g(rad*14.))*z*(1.-smoothstep(377.,379.5,t));
 // Reverse the scale change: cosmic web, a spiral, its star, then plasma.
 if(t>377.){
  float age=t-377.;
  float pull=smoothstep(0.,13.,min(9.,age));
  // Continue forward past the arm, matching velocity at the change of scale.
  float span=span12(age);
  float distance11=1./span;
  float roll=-.53+.32*pull+.026*max(age-9.,0.);
  vec2 ray=turn(roll)*q;
  float steer=smoothstep(5.83,7.94,age);
  vec2 gal=ray*distance11*vec2(1.,1.33)+vec2(.31,-.13)*steer;
  float arm=1.-smoothstep(.71,1.,length(gal));
  vec3 disk=universe(gal,1.,.015*min(age,10.),.05,.72);
  float column=distance11/(distance11+.064);
  // Fine structure and dark dust lanes at successive physical depths.
  vec3 dust11=vec3(0.);
  if(arm>0.&&age>4.){
   for(int j=0;j<8;j++){
    float k=float(j);
    float level=exp(-.97*k);
    float depth=distance11-.049*level;
    if(depth<=0.)continue;
    vec2 w=turn(k*1.86)*ray*depth/level;
    float weight=smoothstep(.0,.14,depth/level)*(1.-smoothstep(1.2,4.,depth/level));
    float gas11=wisps(.37+w*1.31+.231*k,.36);
    float lane=wisps(.27+w*.62+.12*gas11+.176*k,.4);
    float detail=wisps(w*3.11+.18*lane+.27*k,.47);
    vec3 hue=mix(vec3(.26,.48,1.),vec3(1.,.31,.13),.5+.45*sin(k*4.+.3));
    disk*=mix(1.,.4+1.32*gas11+.44*detail,weight);
    disk*=exp(-weight*2.8*lane*lane);
    dust11+=hue*weight*pow(.48*gas11+.32*lane+.2*detail,2.)*.65;
   }
  }
  float reveal12=smoothstep(4.43,5.21,age);
  c+=disk*column*reveal12*mix(vec3(1.4,.84,.28),vec3(1.),steer)+arm*dust11;
  if(age<7.94)q+=turn(-roll)*vec2(.31,-.13/1.33)*(1.-steer)*span;
  float radius=.00049*span;
  vec3 sunPos=vec3(q,radius);
  float bright=smoothstep(.00001,.001,radius)*reveal12;
  c+=gold*bright*(.55*g(length(q)/(.009+radius*3.))+.12*g(length(q)/(.056+radius*2.)));
  if(age>4.43)c=photosphere(c,sunPos.xy,radius,vec3(1.,.39,.085),drums.z,.91*bright);
  if(age>17.){
   float plunge=smoothstep(17.,25.,age);
   float fly=age-17.;
   vec3 gas6=vec3(0.);
   for(int j=0;j<9;j++){
    float k=float(j);
    float depth=fract(.116*k-.072*fly);
    float visible=smoothstep(.0,.19,depth)*(1.-smoothstep(.76,1.,depth));
    vec2 w=turn(k*2.4+.026*fly)*q*(.05+.77*depth);
    float grain=plasma(.43+w+.24*k+vec2(.019*fly,.013*k));
    float cloud=wisps(.5+.76*w+.22*k+.12*grain,1.);
    vec3 dye=mix(vec3(.72,.035,.014),vec3(1.,.54,.12),grain);
    gas6+=dye*visible*pow(.07+cloud,2.)*(.36+.83*grain);
    vec2 loc=w*9.+.13*k+vec2(.08*fly,.09*sin(k+fly*.7));
    vec2 cell=floor(loc);
    float seed=hash(cell+3.*k);
    vec2 x=fract(loc)-.5-.24*vec2(sin(seed*53.+fly),cos(seed*37.+fly*.53));
    float blur=abs(depth-.35);
    float r=length(x)/(.023+.041*seed+.08*blur);
    gas6+=mix(peach,vec3(1.,.24,.035),seed)*visible*(.38+.6*key(j))*(1.3*g(r)+.21*g(.29*r));
   }
   gas6*=1.-.66*smoothstep(4.,10.,fly);
   gas6+=peach*(1.6*g((age-20.6)*.79)+.018);
   c=mix(c,gas6,plunge);
   float intro=smoothstep(23.,29.8,age);
   for(int j=0;j<2;j++){
    float k=float(j);
    vec2 centre=(1.-2.*k)*vec2(.77-.55*intro,.33-.26*intro);
    float r=.022+.054*intro+.016*k;
    vec2 x=(q-centre)/r;
    float m=length(x);
    float glow=plasma(.5+.26*x+.17*k+.022*fly);
    vec3 hue=mix(vec3(1.,.16,.028),vec3(1.,.56,.07),k);
    vec3 sphere=hue*(.34+.72*glow+.54*sqrt(max(0.,1.-m*m)))+peach*g(length(x-vec2(.27,.37))*3.);
    c=mix(c,sphere,intro*(1.-smoothstep(.95,1.,m)));
    c+=intro*hue*(g((m-1.)*8.)+.41*g(m*.42)+.084*g(m*.17));
   }
  }
 }
 return c;
}


// Two reserved orbits share the rotation curve and the projected disc plane.
// Smooth ramp of angular velocity, integrated so the phase cannot jump at the cut.
float flight6(float seconds){
 float x=clamp((seconds-141.)/8.,0.,1.);
 return x*x*x*(10.-15.*x+6.*x*x);
}
// Integrated acceleration. One extra turn, returning exactly to the old orbit.
float ramp15(float x,float start,float end){
 float u15=clamp((x-start)/(end-start),0.,1.);
 return (end-start)*u15*u15*u15*(1.-.5*u15)+max(0.,x-end);
}
vec2 couple6(vec2 v,vec2 start,int lane,float theta,float tilt,float scale,out vec2 offset,out float tail){
 float j=float(lane),r=.21+j*.048;
 float join6=flight6(t);
 // Integrate a smooth speed premium as the fly-in decelerates.
 float dt=max(t-145.,0.);
 float w=min(dt/3.5,1.);
 float lead=3.5*w*w*w*(1.-.5*w)+max(dt-3.5,0.);
 float omega=.46*.051/sqrt(.047+r*r);
 float phi=2.883+(lane==3?.176:0.)+1.22*join6+omega*(max(0.,t-141.)*smoothstep(141.,144.,t)+.32*lead);
 vec2 pol=vec2(length(start),3.14159265+atan(-start.y,-start.x));
 float phase6=mix(pol.y,2.883+(lane==3?.176:0.),smoothstep(141.,145.,t))
            +phi-2.883-(lane==3?.176:0.);
 float launch=smoothstep(134.98,135.42,t);
 float drag=smoothstep(138.9,145.1,t);
 float run=ramp15(t,134.98,135.42)-ramp15(t,138.9,145.1);
 if(t<145.1)phase6+=TAU*run/6.80;
 float capture=smoothstep(135.1,138.85,t);
 float dist=mix(pol.x,r,capture)+.0015*lead;
 vec2 pt=turn(phase6)*vec2(dist,0.);
 vec2 delta=turn(-phase6)*(v-pt);
 float along=atan(delta.y,delta.x+dist)*dist;
 float wake=.07+.145*g((t-145.2)/2.3)+.164*launch*(1.-drag);
 tail=g((length(v)-dist)*235.)*g((along+wake*.45)/wake)*(1.-smoothstep(-.012,.005,along))*launch;
 offset=turn(theta)*((v-pt)*vec2(1.,tilt))*scale;
 return pt;
}
void main(){
 t=clock;u=phase;id=float(shot);
 vec2 q=(uv-.5)*vec2(2.,1.125);
 vec3 c=field(q-vec2(.07*u,.045*u),id);
 if(shot==6||shot==7){
  bool nearArm=shot==6;
  float k=nearArm?u:1.+u;
  float angle=nearArm?.56-.37*u:.19-.58*u;
  float inclination=nearArm?.28+.54*u:.82-.11*u;
  float scale=nearArm?1.89-1.13*u:.76+.27*u;
  vec2 p=turn(-angle)*(q-vec2(nearArm?.72*(1.-u):-.38*u,nearArm?.29*(1.-u):-.19*u))/scale;
  p.y/=inclination;
  float age=(t-125.53)*.051;
  c=field(q-vec2(.067*k,.044*k),6.)*.67;
  c+=universe(p,0.,age,.0,1.2)*(.62-.21*smoothstep(.62,1.9,k));
  c+=mix(gold,cyan,.5+.5*sin(atan(p.y,p.x)*2.-age))*g((length(p)-.61)*6.)*.056;
  c+=orbiters(p,age,smoothstep(.22,1.,k)*1.47);
  c+=vec3(.33,.26,.52)*g(length(p)*1.63)*.12;
  vec2 seed=vec2(-.34,.09);
  vec2 companion=seed+turn(-angle)*vec2(cos(t*.24),sin(t*.24))*(.062+.111*sq(1.-min(1.,k)))/scale/vec2(1.,inclination);
  float blend6=.46*smoothstep(135.12,141.3,t)+.54*flight6(t);
  vec2 da,db;float tailA,tailB;
  vec2 one=couple6(p,seed,4,angle,inclination,scale,da,tailA);
  vec2 two6=couple6(p,companion,3,angle,inclination,scale,db,tailB);
  c*=1.-.72*g(length(.5*(da+db))/mix(.132,.089,blend6));
  c+=band6(q,q-da,q-db,mix(2.42,2.66,blend6));
  if(shot==7){
    // One call and answer from the existing pair just before the lens.
    float reply=smoothstep(168.10,168.42,t)*(1.-smoothstep(169.54,170.38,t));
    float call=reply*(.42+.73*drums.z);
    float answer=reply*smoothstep(168.84,169.16,t)*(.47+.77*drums.w);
    c+=glint(da,gold,.022)*call+glint(db,cyan,.022)*answer;
    c+=band6(q,q-da,q-db,reply*1.8);
  }
  c+=.89*(gold*tailA*(.66+key(4))+cyan*tailB*(.66+key(3)));
  c=star(c,da,mix(.021,scale*(.0055+.002*key(4)),blend6),gold,drums.z);
  c=star(c,db,mix(.016,scale*(.0049+.002*key(3)),blend6),cyan,drums.w);
 }
 if(shot==8||shot==9){
  float k=shot==8?u:1.+u;
  float re=.19+.136*smoothstep(0.,1.46,k);
  vec2 lens=vec2(.48-.43*k,.077*sin(k*3.));
  vec2 p=q-lens;
  vec2 src=q-def6(p,re,.031);
  vec2 source6=lens+vec2((k-1.19)*.47,.054*(k-1.19));
  c=lensSky(src,drums.y);
  vec2 y=turn(.48)*(src-source6)*vec2(1.,1.36);
  c+=universe(y/.232,0.,.13*k,.19,1.)*vec3(.66,.95,1.37);
  c+=swarm(p*1.31,1.);
  c+=vec3(1.,.71,.39)*g(length(p*vec2(.88,1.26))*9.)*.28;
 }
 if(shot==10||shot==11){
  float flow=shot==10?mix(-1.42,.26,u):mix(.26,1.32,u);
  float mag=shot==10?1.:1.+.52*ease(0.,1.);
  vec2 focus=shot==10?vec2(0.):vec2(.36,.034)*ease(0.,1.);
  c=clusters(turn(.23)*q/mag+focus,flow);
 }
 if(shot>=16)c=ending(q);
 frag=vec4(c,1.);
}
