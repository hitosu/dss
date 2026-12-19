vec3 amber=vec3(1.,.48,.128),blue=vec3(.21,.69,1.);
float u,t,id;
vec3 glint(vec2 d,vec3 col,float r){
 vec2 v=d/r;
 return col*(g(length(v)*3.)*2.+g(length(v)*.84)*.53+.14*g(length(v)*.28)+.4*g(v.y*17.)*g(v.x*.19)+.23*g(v.x*25.)*g(v.y*.58));
}
float atlas(vec2 q){
 return textureLod(stone,.005+.99*abs(1.-2.*fract(q*.5)),1.).r;
}
vec3 giant(vec3 c,vec2 q){
 vec2 v=(q-vec2(.31*cos(2.9*id)+.42*(u-.5),-.08+.22*sin(id*4.)))/.325;
 float d=length(v);
 float tilt=.26+.12*sin(u*2.+id*4.);
 vec3 L=normalize(vec3(-.93,.58,-.27+.55*cos(id*3.)));
 if(mode==2)L=normalize(vec3(-.81,.46,.86));
 float z=sqrt(max(0.,1.-d*d));
 vec3 n=vec3(v,z);
 vec3 color=mode==0?vec3(.53,.86,1.):mode==1?vec3(.96,.45,.21):mode==2?vec3(.69,.52,1.):vec3(.27,.97,.82);
 float ndl=dot(n,L);
 vec2 moonPath=vec2(3.35-6.5*u,.41-.82*u);
 float angular=.168+.083*u;
 float r=length(vec2(v.x,v.y/tilt));
 float a=atan(v.y/tilt,v.x);
 float swell=.055*sin(4.*a+t*1.35)*drums.w+.15*burst((u-.6)*4.,r*.43)*cos(a*2.);
 float R=r+swell;
 float rings=smoothstep(1.29,1.34,R)*(1.-smoothstep(2.53,2.61,R))*(1.-.91*g((R-1.93)*27.));
 float line=.61+.21*sin(R*96.+1.6*sin(R*21.))+.13*cos(251.*R);
 float power=0.;
 for(int j=0;j<7;j++)power+=key(j)*g((R-1.39-.157*float(j)-.12*step(3.5,float(j)))*47.);
 vec3 w=vec3(v,-v.y*sqrt(1.-tilt*tilt)/tilt);
 float occ=length(cross(w,L));
 float sh=mix(.075,1.,smoothstep(.95,1.04,occ)+step(0.,dot(w,L))*(1.-smoothstep(.95,1.04,occ)));
 vec3 ring=mix(color,amber,.48+.37*sin(R*7.))*(.89*line+.2*atlas(vec2(R*5.,sin(a+.14*t))))*sh;
 vec3 accent=mix(blue,amber,smoothstep(1.3,2.5,R));
 float diffusePhase=.79+.25*dot(normalize(w+vec3(.0001)),L);
 ring*=diffusePhase*(.91+.13*textureLod(moon,vec2(.52+.17*R,.38+.096*sin(a-t*.12)),1.).r);
 ring+=accent*(power*2.28+.42*g((R-2.37)*108.))*(.21+.79*sh);
 float front=step(z,w.z);
 c=mix(c,ring,rings*.91*(1.-front));
 if(d<1.){
  vec2 xy=vec2(atan(n.x,n.z)/TAU+.39+t*.005,asin(n.y)/3.14159+.5);
  xy.y+=.013*sin(15.*xy.x+xy.y*9.);
  vec3 f=textureLod(world,xy,1.).rgb;
  float band=.25+.75*textureLod(art,vec2(.5+.37*n.x,.5+.49*n.y),1.).r;
  float h=dot(n,vec3(0,sqrt(1.-tilt*tilt),tilt));
  vec3 block=n-L*h/dot(L,vec3(0,sqrt(1.-tilt*tilt),tilt));
  float shade=1.-.7*step(h*dot(L,vec3(0,sqrt(1.-tilt*tilt),tilt)),0.)*smoothstep(1.29,1.35,length(block))*(1.-smoothstep(2.51,2.63,length(block)));
  float edge=pow(1.-z,2.);
  vec3 land=mix(color*f.r,f,.19)*band;
  c=land*(.085+1.23*max(ndl,0.)*shade)+color*(.06+.62*max(ndl,0.))*edge;
  c+=color*.22*drums.y*edge*max(ndl,0.);
  // Irradiance of the bands falling back onto the atmosphere.
  vec3 bounce=vec3(0.);
  for(int j=0;j<7;j++){
    float f=float(j)/6.;
    float bandDist=1.39+.942*f+.12*step(.55,f);
    float lat=.07+.22*f;
    bounce+=mix(blue,amber,f)*key(j)*g((abs(h)-lat)*5.4)/(bandDist*bandDist);
  }
  c+=(.025*color+.108*bounce)*(.33+f.r)*(.43+.57*max(ndl,0.))*g(h*1.9);
  float storm=sin(xy.x*23.+t*.6+f.r*2.);
  c+=blue*.67*g((n.y+.59+.08*storm)*23.)*max(0.,-ndl)*(.14+voice(xy.x))*band;
  if(mode==1){
   float polar=n.y-.57-.12*z+.062*sin(5.*n.x+t*.65)+.021*sin(12.*n.x+t);
   vec3 aur=mix(vec3(.07,.93,.73),vec3(.63,.23,1.),smoothstep(-.04,.08,polar));
   float folds=.55+.24*sin(n.x*44.+t*.87+6.*polar)+.18*cos(n.x*107.+t*1.24+2.*polar);
   float emission=(.39+.54*voice(.5+.33*n.x)+.31*drums.y)*folds;
   c+=aur*emission*(g(polar*21.)+.23*g((polar-.031)*9.)+.51*g(polar*76.))*smoothstep(.0,.25,z);
   c+=aur*.23*emission*f.r*g(polar*6.2);
  }
  if(mode==2){
   vec3 moonPos=vec3(moonPath,2.78);
   vec3 sunlight=L;
   float shadow=length(cross(moonPos-n,sunlight))+step(dot(moonPos-n,sunlight),0.);
   c*=1.-.69*(1.-smoothstep(angular*.54,angular*1.6,shadow));
  }
 }
 c+=color*(.79*g((d-1.)*157.)+.18*g((d-1.)*27.))*(.1+max(0.,dot(normalize(v),L.xy)))*(1.+.44*drums.x);
 c=mix(c,ring,rings*.91*front);
 if(mode==2){
  vec2 s=(v-moonPath)/angular;
  float r2=length(s);
  if(r2<1.){
   vec3 ns=vec3(s,sqrt(1.-r2*r2));
   float detail=textureLod(moon,vec2(.45+atan(ns.x,ns.z)/TAU+.11*u,.5+asin(ns.y)/3.14159),1.).r;
   vec3 moonlight=vec3(1.,.81,.62)*max(0.,dot(ns,L));
   c=(vec3(.08,.053,.14)+moonlight+color*.25*max(0.,ns.x))*detail;
  }
  c+=vec3(.93,.71,.52)*g((r2-1.)*63.)*max(0.,dot(normalize(s),vec2(-.62,.33)));
 }
 return c;
}
vec3 rocks(vec3 c,vec2 q){
 // 32 successive planes in a moving corridor, staggered across the sightline.
 for(int j=31;j>=0;j--){
  float h=float(j)+id*42.+float(shot)*9.;
  float travel=u*(14.4+1.92*id)*(t>159.&&t<185.67?1.8:1.);
  float depth=(float(j)+fract(.7-travel))/32.;
  h+=floor(.7-travel)*-1.;
  float Z=.008+depth*4.;
  vec2 plane=q*Z;
  vec2 cell=floor(plane+.5);
  float seed=hash(cell+h);
  vec2 center=cell+.69*vec2(seed-.5,hash(cell+37.+h)-.5);
  if(length(center)<.20)center=.20*normalize(center+vec2(1.e-6));
  float rad=.025+.102*pow(hash(cell+h+17.),3.);
  vec2 delta=plane-center;
  if(dot(delta,delta)>rad*rad*1.78)continue;
  vec2 d=turn(6.*seed+t*(seed-.52)*.31)*delta/rad;
  d.y*=1.16+.57*seed;
  float phi=atan(d.y,d.x);
  float D=length(d)/(.9+.085*sin(4.*phi+h)+.05*cos(7.*phi));
  if(D>1.01)continue;
  float z=sqrt(max(0.,1.-D*D));
  vec3 n=normalize(vec3(d,z));
  vec2 st=vec2(.5+atan(n.x,n.z)/TAU+seed,.5+asin(n.y)/3.14159);
  float tex=textureLod(moon,st,1.65+depth*2.).r;
  float veins=atlas(st*1.41+h);
  vec3 N=normalize(n+.19*sin(8.*n.yzx+seed*8.)+.13*sin(31.*n.zxy+tex*5.));
  N.xy=turn(-6.*seed-t*(seed-.52)*.31)*N.xy;
  float warm=max(0.,dot(N,normalize(vec3(-1.,.41,-.45))));
  float coldLight=max(0.,dot(N,normalize(vec3(1.,.43,-.35))));
  float rim=pow(1.-z,3.);
  vec3 light=amber*warm*(.69+.61*drums.x)+blue*coldLight*(.67+.83*drums.y);
  vec3 rock=(vec3(.045,.045,.095)+light)*(tex+.29*veins+.12)+rim*light*.52;
  if(mode==1||mode==4)rock+=.27*c+.21*blue*pow(veins,3.)+.72*blue*rim*veins;
  else rock+=amber*pow(veins,6.)*(.16+voice(seed))*1.12;
  if(shot==3&&mode==2){
    vec2 at=turn(.68-.27*u)*center/Z;
    float gap=at.y+.13*sin(2.9*at.x-t*.95)-.05-.65*u*u;
    vec2 dir=turn(-.68+.27*u)*vec2(0.,-sign(gap));
    float heat=g(gap*2.7)*(.52+.55*drums.x+.42*drums.w)*(1.-smoothstep(.29,.97,u));
    rock+=amber*heat*(.16+tex)*(.72*rim+.7*max(0.,dot(N,vec3(dir,-.37))));
  }
  if(shot==6&&mode==3){
   // Sample one mineral face in the rock frame, avoiding adjacent atlas tiles.
   vec2 uvRock=vec2(.24,.75)+turn(seed*4.)*n.xy*.139+vec2(.025,-.024)*seed;
   float lod=.6+depth*2.;
   float heightRock=textureLod(stone,uvRock,lod).r;
   vec2 gradient=vec2(textureLod(stone,uvRock+vec2(.0018,0.),lod).r,
                      textureLod(stone,uvRock+vec2(0.,.0018),lod).r)-heightRock;
   vec2 perturb=turn(-seed*4.)*gradient;
   vec3 normal=normalize(vec3(n.xy-1.85*perturb,n.z)+.13*sin(n.zxy*8.+h));
   normal.xy=turn(-6.*seed-t*(seed-.52)*.31)*normal.xy;
   vec3 source=normalize(vec3(-center,-.17-.34*Z));
   float star=max(0.,dot(normal,source));
   float facing=pow(max(0.,dot(normal,normalize(source+vec3(0.,0.,1.)))),9.);
   vec3 spill=vec3(.14,.12,.1)*(.22+.31*drums.w);
   for(int pole=-1;pole<=1;pole+=2){
     float side=float(pole);
     vec3 toJet=normalize(vec3(vec2(0.,side*.31*Z)-center,-.19-.21*Z));
     vec3 jetTint=pole==1?blue*(.86+.93*drums.y):amber*(.93+.92*drums.x);
     float proximity=smoothstep(-.16,.17,side*center.y);
     spill+=jetTint*proximity*(.27+1.55*max(0.,dot(normal,toJet)))*(.85+.3*rim);
   }
   float grain=.15+1.07*heightRock+.43*tex;
   vec3 keyLight=vec3(1.,.82,.55)*(star+.45*facing)*(.59+.47*drums.w);
   rock=grain*(vec3(.034,.029,.067)+.18*light+keyLight+spill*(.18+.31*star+.53*rim));
   rock+=.36*rim*spill+.12*pow(veins,5.)*amber*voice(seed);
  }
  c=mix(c,rock,(1.-smoothstep(.36,1.,depth))*(1.-smoothstep(.965,1.,D)));
 }
 return c;
}
vec3 spiral(vec2 p,float time){
 vec2 v=p*vec2(1.,1.85);
 float r=length(v)+.0001;
 vec2 spinV=turn(3.9*log(r+.075)-.11*time)*v;
 float dust=atlas(.5+spinV*.92);
 vec3 flow=flowAt(.5+spinV*.59,1.);
 float arm=pow(.5+.5*sin(atan(spinV.y,spinV.x)*3.+.78*flow.r),3.);
 float hot=1.65*arm*flow.r+.51*dust;
 vec3 tint=mix(vec3(.97,.37,.17),vec3(.21,.48,1.),smoothstep(.14,.75,r));
 return g(r*1.81)*(tint*(.19+hot)*(.67+voice(r))+.62*pin(spinV*96.))+
 vec3(1.,.8,.53)*(g(r*7.)+.97*g(r*33.));
}
vec3 winds(vec2 q){
 vec3 s=vec3(0.);
 for(int j=0;j<7;j++){
  float k=float(j);
  float x=q.x*(.91+.165*k)+.75*sin(1.7*k);
  float a=.53*k+x*2.7+.43*sin(x*3.+t*.26)+.24*t;
  float y=q.y*(.83+.1*k)-.28*sin(a)-.11*(k-3.)-.093*cos(7.*x-1.6*t+k)*drums.w;
  float thickness=.08+.087*(.5+.5*cos(x*3.+t*.43+k));
  vec2 st=vec2(.16*x-.093*t+.04*k,.5+.32*y/thickness);
  vec3 fl=flowAt(st,.8);
  float edge=g(y/thickness);
  vec3 hue=mix(amber,blue,.5+.5*sin(1.4*k+id*3.));
  float stripe=pow(fl.r*.52+fl.g*.48,2.);
  float run=g((fract(st.x+1.83*k)-.5)*6.);
  s+=hue*edge*(.12+stripe*1.3)*(.47+key(j)*1.9+run*.48+.28*(j%2==0?drums.x:drums.y));
  s+=hue*edge*pin(vec2(st.x*89.,y*46.))*(.6+drums.z);
 }
 return s;
}
vec3 jet(vec2 p){
 vec3 l=vec3(0.);
 float r=length(p);
 float az=atan(p.y,p.x);
 float diameter=.135+.021*drums.x;
 for(int j=0;j<2;j++){
  float side=j==0?1.:-1.;
  float x=p.x*side;
  float z=p.y*side;
  float y=x-.061*sin(z*5.+t*1.2)*z;
  float v=(y+.041*z*sin(z*15.-t*4.))/(.011+.13*abs(z));
  vec3 hue=j==0?blue:amber;
  float k=flowAt(vec2(z*.62-t*.14,v*.24),1.).g;
  float pulse=.5+.5*cos(44.*z-7.*t);
  l+=hue*(.62*g(v*.68)+.19*g(v*.21)+.61*g(v*3.))*(.16+1.48*k+.28*pulse)*(1.+(j==0?drums.y:drums.x))*smoothstep(.035,.13,z);
  float e=y-.17*sin(3.36*z+t*.52)*z;
  l+=hue*g(e*66.)*g((z-.6)*1.9)*(.21+.34*drums.w);
 }
 for(int j=0;j<7;j++){
  float k=float(j);
  vec2 d=turn(.25*sin(.21*t+k*.61))*p;
  d.y*=2.5+.4*sin(k*.62+.7*t);
  float rr=length(d);
  float shell=.14+.033*k+.016*sin(az*3.+k+t);
  float b=rr-shell;
  vec3 tint=mix(blue,amber,.5+.5*cos(k*.41+az));
  l+=tint*(g(b*293.)+.29*g(b*48.))*(.34+key(j)*1.36+.19*drums.x);
 }
 float bodyR=r/(diameter*.54);
 vec3 fireball=flowAt(.48+turn(.54*t)*p*5.,.86);
 return l*smoothstep(.88,1.,bodyR)+vec3(1.,.76,.47)*(.71+fireball.g+drums.w)*g(bodyR*.89)+blue*g((bodyR-1.)*22.);
}
vec3 two(vec2 p){
 float angle=.135*(t-270.);
 vec2 axis=vec2(cos(angle),.46*sin(angle));
 vec2 v1=-.54*axis,v2=.58*axis;
 vec3 c=vec3(0.);
 float alive=.18+.82*smoothstep(266.3,277.,t);
 for(int j=0;j<10;j++){
  float k=float(j);
  float z=.71+.11*k;
  vec2 v=turn(-atan(axis.y,axis.x))*p*z;
  float x=v.x/max(.2,length(axis));
  float center=.14*sin(4.*x+.49*k+.71*t)*(.6-abs(x));
  float y=v.y-center-.019*(k-4.5);
  vec2 grain=vec2(x*58.-t*(1.+.28*k),y*62.);
  float dust=pin(grain);
  vec3 hue=mix(blue,amber,smoothstep(-.4,.4,x));
  c+=hue*g(y*21.)*g(x*1.7)*(.035+.51*dust+.054*key(j%7))*(.5+.5*alive);
 }
 c+=glint(p-v1,blue,.022+.038*alive)*(.11+alive);
 c+=glint(p-v2,amber,.021+.019*alive)*(.15+alive);
 return c;
}
void main(){
 u=phase;t=clock;id=float(mode);
 vec2 screen=(uv-.5)*vec2(2.,1.125);
 if(shot==10){
  u=(t-266.29167)/19.70833;
 }
 float time=t-95.06;
 if(t>205.)time=(u-.47)*5.;
 vec2 q=turn(roll+.12*u)*tides(screen,time)/zoom;
 if(shot==10)q=turn(.28-.46*u)*screen/(.83+.36*sin(3.45*u));
 float frontWave=burst(time,length(screen));
 q+=normalize(screen+.00001)*frontWave*.047;
 if(shot==5&&mode==2){
   vec2 origin=turn(-roll-.12*u)*vec2(.16*sin(u*4.+id),.056)*zoom;
   q=mix(turn(roll+.12*u)*screen/zoom,q,smoothstep(.14,.39,length(screen-origin))*smoothstep(0.,.12,length(screen)));
 }
 if(shot==4&&mode==1)q=turn(.92)*q.yx;
 if(shot==4&&mode==3)q=turn(-.96)*q;
 if(t>159.&&t<185.67){
   q=turn(.36*sin(3.14159*u)+.24*u)*q;
   if(shot==4)q+=vec2(.12*u,-.16*sin(4.*u));
 }
 vec3 c=heavens(q*.48+vec2(.19*id+.025*u,.13*id),.65);
 if(t>159.&&t<185.67){
   vec3 pigment=mix(amber,blue,smoothstep(-.31,.31,q.y+.091*sin(q.x*7.+t)));
   c+=embers(q*zoom,t-159.,-.73,pigment,.5*(drums.x+drums.y))*.79;
 }
 if(shot==2)c=giant(c,q);
 if(shot==3){
  vec2 v=q-vec2(.24*sin(t*.47),.15*cos(t*.47));
  c+=glint(v,amber,.053)*(.81+.54*drums.x);
  c+=glint(q+v*.17+vec2(.22,.03),blue,.025)*(.68+.66*drums.y);
  c+=winds(q*.61)*.12;
  if(mode==2){
    // Pick up the hot jet from the preceding shot behind the passing rocks.
    vec2 axis=turn(.68-.27*u)*q;
    float y=axis.y+.13*sin(2.9*axis.x-t*.95)-.05-.65*u*u;
    float power=(.52+.55*drums.x+.42*drums.w)*(1.-smoothstep(.29,.97,u));
    for(int j=0;j<5;j++){
      float lane=float(j)-2.;
      float offset=y+.04*lane+.059*sin(3.2*axis.x+.5*lane-1.17*t);
      float plasma=flowAt(vec2(.42*axis.x-.42*t,offset*3.+.14*lane),1.).g;
      c+=mix(amber,vec3(1.,.33,.29),.5+.22*lane)*power*
         (g(offset*43.)*.35+g(offset*10.)*.12)*(.22+1.34*plasma);
    }
  }
  c=rocks(c,q);
 }
 if(shot==4){
  vec3 filaments=winds(q);
  if(mode==1)filaments*=vec3(.49,.89,1.);
  if(mode==2)filaments*=vec3(1.,.71,.35);
  if(mode==3)filaments*=vec3(.91,.37,.94);
  c+=.62*filaments;
  if(mode==1||mode==2)c=rocks(c,q*.38);
 }
 if(shot==5){
  vec2 delta=q-vec2(.16*sin(u*4.+id),.056);
  float r=length(delta);
  float lens=.124+.044*drums.w+.153*id;
  vec2 src=delta*(1.-lens*lens/max(.00001,r*r));
  float aligned=mode==1?.91:.5;
  src+=vec2((u-aligned)*(mode==1?1.06:1.27),.06*sin(6.283*(u-aligned)));
  if(mode==2)src.y+=.36*(u-.5);
  c=heavens(src*.44,.35)+spiral(src,t);
  if(mode==2){
    // Keep the wave in the source sky, away from the singular centre.
    vec2 impact=turn(roll+.12*u)*screen/zoom-vec2(.16*sin(u*4.+id),.056);
    float b=length(impact)/lens;
    frontWave*=smoothstep(.228,.33,b);
    float theta=atan(impact.y,impact.x);
    float strength=.55+.45*cos(theta-2.24);
    float knot=flowAt(impact*2.+vec2(.03*t,.1),1.).r;
    vec3 arc=mix(vec3(.92,.33,.12),vec3(1.,.87,.64),strength);
    c+=arc*(.08+.24*knot)*g((b-.28)*9.)*(.32+strength);
    c*=smoothstep(.215,.23,b);
    c+=arc*(.32+strength*(.6+.54*knot))*(g((b-.226)*111.)+.28*g((b-.234)*38.));
  }else{
  c*=smoothstep(.188,.228,r/lens);
  c+=vec3(.93,.67,.34)*g((r/lens-.226)*127.)*.77;
  }
 }
 if(shot==6){
   if(mode==1)q=turn(.63)*q+vec2(.28*(u-.5),.14);
   if(mode==2)q=turn(1.42)*q;
   if(mode==3)c=heavens(q*.48+vec2(.19*id+.025*u,.13*id)-skyBend(q,.036),.65);
   vec3 jetLight=jet(q);
   c+=mode==2?jetLight.bgr:jetLight;
   if(mode==1||mode==3)c=rocks(c,q*.51);
  }
 if(shot==10){
   vec2 axis=vec2(cos(.135*(t-270.)),.46*sin(.135*(t-270.)));
   float handoff=smoothstep(268.,273.,t)*(1.-smoothstep(283.,286.,t));
   c=heavens(q*.46,.19*(1.-u))*.32+two(q)*smoothstep(266.29,267.34,t);
   c+=streamLight(q,.58*axis,-.54*axis,T,.36*handoff);
 }
 if(shot!=10)c+=mix(blue,amber,.5+.5*sin(4.*screen.x))*frontWave*.18;

 frag=vec4(c,1.);
}
