uniform sampler2D curtains;
float ribbon7(float x,float h,float strip){
 float y=clamp(h,0.,1.);
 vec2 st=vec2(x,(strip+1.-y)*.5);
 float lum=textureLod(curtains,st,.38).r;
 return lum*lum*smoothstep(.0,.084,y)*(1.-smoothstep(.87,1.,y))*smoothstep(.0,.064,min(x,1.-x));
}
// Projected loops in the orbital plane. The two colours propagate in opposite directions.
vec3 duet(vec2 q,vec2 a,vec2 b,float moment){
 vec2 v=turn(-atan((b-a).y,(b-a).x))*(q-.5*(a+b));
 float scale=.5*length(b-a);
 vec3 cloud=vec3(0.);
 for(int j=0;j<6;j++){
  float k=float(j),sgn=mod(k,2.)*2.-1.;
  float axis=scale+.09+.073*k;
  float height=.11+.032*k+.085*sin(.26*t+k);
  vec2 w=turn(.13*sin(k*3.1+t*.32))*v/vec2(axis,height);
  float r=length(w);
  float angle=atan(w.y,w.x);
  float loc=angle/TAU;
  float warp=.12*sin(3.*angle+t*.28+k)+.05*sin(7.*angle-t*.38);
  float d=(r-1.+warp)*height;
  if(abs(d)>.16)continue;
  float density=wisps(.5+.31*turn(.21*sgn*t)*w+k*.27,1.);
  float pulse=.19+.62*sq(.5+.5*cos(angle*2.+sgn*t*.65+k))+.4*key(j*2);
  vec3 tone=mix(peach,cyan,.5+.5*cos(angle+.13*k));
  vec2 grit=turn(t*.33*sgn)*normalize(w)*vec2(72.,68.)*(1.+d);
  float dots=pin(grit);
  cloud+=tone*pulse*((.13*g(d*20.)+.35*g(d*69.)+.36*g(d*175.))*density+.78*g(d*42.)*dots);
 }
 return cloud*moment;
}
vec3 curtain6(vec2 q,float h){
 vec3 res=vec3(0.);
 for(int i=0;i<5;i++){
  float j=float(i);
  float x=q.x+.28*sin(.21*t+j*.87);
  float beam=.05*sin(12.*x+.18*t)+.15*sin(4.*x+.33*t)+.043*j;
  float alt=q.y-h-.18-beam;
  float folds=wisps(vec2(x*3.+t*.017,alt*.36+.35*j),1.);
  res+=mix(cyan,lilac,.5+.5*sin(x*5.+j))*(.21+voice(x*.22+.11*j))*(.16*g(alt*24.)+.19*g((alt-.07)*6.))*folds;
 }
 return res;
}

float ringTransmission(vec3 surface,vec3 axis,vec3 source){
 float mu=dot(axis,source);
 if(abs(mu)<.002)return 1.;
 float travel=-dot(surface,axis)/mu;
 if(travel<0.)return 1.;
 float rad=length(surface+source*travel);
 float width=.023+.022*travel;
 float mask=smoothstep(1.29-width,1.29+width,rad)*(1.-smoothstep(2.7-width,2.7+width,rad));
 return 1.-.68*mask*(1.-.85*g((rad-1.95)/(width+.015))-.47*g((rad-2.41)/(width+.012)));
}
vec3 globe(vec3 c,vec2 v,float rad,vec3 tint6,vec3 light1,vec3 light2,bool frozen,bool ring){
 vec2 d=v/rad;
 float r=length(d);
 float tilt=.255+.11*u;
 vec3 pole=vec3(0.,sqrt(1.-tilt*tilt),tilt);
 float z=sqrt(max(0.,1.-r*r));
 vec3 n=vec3(d,z);
 float occ=0.;
 vec3 rings=vec3(0.);
 float opacity=0.;
 vec3 rp=vec3(d,-d.y*pole.y/tilt);
 float R=length(rp);
 if(ring&&R<2.87&&R>1.18){
  float az=atan(rp.z,d.x);
  float grain=atlas(vec2(.4*rp.x,.6*rp.z)+.45);
  float f=textureLod(world,vec2(.49+.22*sin(az-.065*t),.33*R),1.).g;
  float layer=.49+.23*sin(R*87.+sin(R*16.)*2.)+.15*sin(R*169.);
  float bands=(1.-.98*g((R-1.95)*22.))*(1.-.73*g((R-2.41)*59.));
  float shade1=mix(.045,1.,max(smoothstep(.97,1.045,length(cross(rp,light1))),step(0.,dot(rp,light1))));
  float shade2=mix(.04,1.,max(smoothstep(.97,1.045,length(cross(rp,light2))),step(0.,dot(rp,light2))));
  vec3 outward=rp/R;
  float warm=pow(.5+.5*dot(outward,light1),1.55);
  float coldSide=pow(.5+.5*dot(outward,light2),1.55);
  vec3 west=vec3(1.,.345,.075)*shade1*(.14+2.13*warm);
  vec3 east=vec3(.062,.56,1.)*shade2*(.13+1.98*coldSide);
  rings=(west+east)*(.3*grain+.61*f+.57*layer);
  for(int j=0;j<12;j++){
   float k=float(j);
   rings+=(.26*mix(gold,cyan,k/12.)+.64*(west+east))*key(j)*g((R-1.32-k*.118)*36.)*(.48+.41*cos(az*2.+k-.29*t));
  }
  opacity=bands*smoothstep(1.18,1.35,R)*(1.-smoothstep(2.57,2.87,R))*(.48+.46*layer);
  if(rp.z<z)c=mix(c,rings,opacity);
 }
 if(r<1.){
  float lat=asin(clamp(dot(n,pole),-1.,1.))/3.14159;
  vec2 st=vec2(.43+atan(d.x,z*pole.y-d.y*tilt)/TAU+t*.00135,.5+lat);
  vec3 surf=textureLod(moon,st,1.).rgb;
  vec3 clouds=textureLod(world,st+vec2(.0014*t,.003*sin(12.*lat+st.x*TAU*3.)),.6).rgb;
  float elev=wisps(st*3.9+vec2(.004*t,.04),.5);
  vec3 albedo=frozen?tint6*(surf.r*1.3+elev*.29):mix(clouds*tint6,textureLod(saturn,st,.5).rgb,.21);
  float mask=ring?ringTransmission(n,pole,light1):1.;
  float coolMask=ring?ringTransmission(n,pole,light2):1.;
  float aa=max(0.,dot(n,light1)),bb=max(0.,dot(n,light2));
  float edge=pow(1.-z,2.);
  vec3 lit=peach*aa*mask*(1.4+.12*drums.z)+cyan*bb*coolMask*(.99+.22*drums.w);
  c=albedo*(.062+lit)+edge*(lit+.1*tint6)*.43;
  if(ring)c+=albedo*g(lat*6.)*(peach*(.032+.057*drums.z)+cyan*(.027+.06*drums.w));
  if(!ring&&!frozen){
    float relief=textureLod(moon,st*vec2(1.,1.)+vec2(.18,.0),1.).r;
    c*=.48+1.38*relief;
  }
  if(frozen){
   float polar=lat-.305+.041*sin(14.*st.x+.15*t)+.024*sin(43.*st.x-.23*t);
   float folds=.47+.33*cos(st.x*126.+t*.48+polar*6.)+.2*sin(st.x*217.-.17*t);
   vec3 hue=mix(vec3(.08,1.,.68),lilac,smoothstep(-.032,.026,polar));
   c+=hue*(.22+.88*voice(st.x+.2))*folds*(g(polar*37.)+.23*g(polar*14.)+.29*g(polar*63.))*smoothstep(.0,.18,z)*(.65+.61*elev);
   c+=cyan*.14*(.26+drums.w)*g(polar*8.)*surf;
  }
 }
 c+=tint6*(g((r-1.)*224.)*.76+.19*g((r-1.)*45.)+.049*g((r-1.)*12.))*(.19+max(0.,dot(n,light1))+.7*max(0.,dot(n,light2)));
 if(ring&&rp.z>=z)c=mix(c,rings,opacity);
 return c;
}
// Same orbital phase through the cut from space to the lakeshore.
// Integral of a smooth speed ramp, with continuous angle and velocity.
float advance8(float x,float lo,float hi){
 float w=clamp((x-lo)/(hi-lo),0.,1.);
 return (hi-lo)*w*w*w*(1.-.5*w)+max(0.,x-hi);
}
vec2 binaryAxis(float dt){
 // No braking at the shore cut. Continue accelerating by ~0.46 deg/s per second.
 float start8=-7.40833333;
 float a=3.011890116-.042*(dt-start8)-.132*advance8(dt,start8,-2.15)
        -(1.407570689-.174)*advance8(dt,-2.15,.38)
        -.004*sq(max(0.,dt-.38));
 return vec2(cos(a),sin(a));
}
// Project the same advancing orbital phase onto a plane inclined by 69 degrees.
vec3 orbit13(float dt){
 vec2 p=turn(-.349066)*binaryAxis(dt);
 float tilt=1.204277*smoothstep(-2.15,.38,dt);
 return vec3(turn(.349066)*vec2(p.x,p.y*cos(tilt)),p.y*sin(tilt));
}
vec2 perspective13(float z){
 return 1./(vec2(1.)+vec2(-.115,.115)*z);
}
// Photometry of a grazing binary. The back disc is masked by the front limb.
vec3 partial14(vec3 c,vec2 v,vec2 a,vec2 b,float R,float S,float z,float light){
 bool warm=z>0.;
 vec2 front=warm?a:b,back=warm?b:a;
 float r=warm?R:S,s=warm?S:R;
 vec3 rearHue=warm?cyan:gold,frontHue=warm?gold:cyan;
 vec2 sep=back-front;
 float d=length(sep);
 vec2 dir=sep/d;
 float lost=1.-visible6(d,r,s);
 float crossLight=smoothstep(.0,.42,lost);
 vec2 p=(v-front)/r;
 vec2 w=(v-back)/s;
 float limb=stellarEdge(p,t);
 float backEdge=stellarEdge(w,t);
 vec2 radial=w/max(.0001,length(w));
 float exposed=smoothstep(-.08,.16,length(sep+s*radial)/r-1.);
 c=photosphere(c,v-back,s,rearHue,warm?drums.w:drums.z,
     light*(1.-lost*.6)*mix(1.,exposed,smoothstep(.0,.07,backEdge)));
 float grain=wisps(.5+.32*radial+.038*w+.08*sin(.36*t),.74);
 float skirt=g(max(0.,limb)/(.18+.39*grain));
 c+=rearHue*crossLight*skirt*(.25+.89*grain)*smoothstep(-.04,.11,backEdge);
 c=photosphere(c,v-front,r,frontHue,warm?drums.z:drums.w,
     light*(1.-.81*crossLight)*(1.-.74*(1.-smoothstep(-.08,.12,backEdge))*smoothstep(.0,.07,limb)));
 float facing=max(0.,dot(p,dir)/max(.001,length(p)));
 float cusp=g(limb*25.)*g(backEdge*9.);
 c+=mix(rearHue,vec3(1.),.48)*(.92*cusp+.3*facing*crossLight*g(limb*13.));
 return c;
}
float commonPower(){
 float surge=.63*g((t-311.81)*2.4)+.22*g((t-313.26)*1.9);
 return .79+.14*drums.z+.14*drums.w+.11*drums.x+surge;
}
vec3 envelope6(vec2 p,vec2 a,vec2 b){
 vec2 axis=a-b;
 vec2 w=turn(-atan(axis.y,axis.x))*(p-.5*(a+b))/length(axis);
 if(dot(w,w)>8.)return vec3(0.);
 float n=wisps(.51+.37*w+vec2(.044*t,.06*sin(.62*t)),.8);
 float ring=length(w*vec2(1.,1.82))-.83+.065*(n-.42);
 float body=g(length(w*vec2(.97,1.47)));
 float bridge=g(length(w*vec2(2.45,6.)));
 vec3 sharedLight=vec3(1.,.79,.63)*(.27*body+.89*bridge);
 sharedLight+=vec3(.72,.62,1.)*(.34*g(ring*13.)+.23*g(ring*4.))*(.23+1.56*n);
 return commonPower()*sharedLight;
}
vec3 shore(vec2 q,bool late){
 float h=-.048+.035*sin(2.4*u);
 float rise=late?smoothstep(1.,7.5,t-311.29)*(1.-smoothstep(11.,23.5,t-311.29)):0.;
 if(late){
  float pitch=.235*rise;
  q=vec2(q.x,q.y*cos(pitch)+sin(pitch))/(cos(pitch)-q.y*sin(pitch));
 }
 float height=q.y-h;
 float a=late?.58-.41*u:.23+.53*u;
 vec2 left=vec2(-a+.1,.26-.35*u+h),right=vec2(a-.06,.05+.22*u+h);
 vec2 size13=vec2(1.);
 float dominance15=0.;
 vec2 focus=vec2(.045-.085*u,h+.31+.077*rise+.025*sin(4.*u));
 if(late){
  // Invert the local pitch projection so the projected binary keeps its phase.
  vec3 orbit=orbit13(t-306.70);
  size13=perspective13(orbit.z);
  vec2 dir9=orbit.xy;
  float pitch9=.235*rise;
  vec2 axis=vec2(dir9.x+focus.x*sin(pitch9)*dir9.y,
                 (cos(pitch9)+focus.y*sin(pitch9))*dir9.y)*(.073+.008*u);
  left=focus+axis*size13.x;right=focus-axis*size13.y;
  // Projected solid angle and occultation shift the two curtains together.
  bool amberFront=orbit.z>0.;
  float R=.052*size13.x,S=.044*size13.y;
  float hidden=1.-visible6(length(left-right),amberFront?R:S,amberFront?S:R);
  float depthRatio=(size13.x-size13.y)/(size13.x+size13.y);
  dominance15=sign(orbit.z)*(.45*smoothstep(.0,.113,abs(depthRatio))+.26*smoothstep(.0,.49,hidden));
 }
 vec2 v=q;
 float ripple=0.,depth=max(.002,-height);
 if(height<0.){
   float z=.18/(depth+.016);
   vec2 surface=vec2(q.x*z,z+.04*t);
   float w=wisps(surface*.94+vec2(.022*t,.0),.8);
   ripple=sin(surface.y*63.+4.*w+t*.44)+.69*sin(surface.y*114.+surface.x*3.-t*.65+w*8.)+1.5*(w-.5);
   v.y=h+depth+.092*ripple*sqrt(depth);
   v.x+=.056*ripple*sqrt(depth);
 }
 vec3 c=field(v+vec2(.092*u,.0),2.);
 if(late){
  float age=t-311.29;
  for(int side=0;side<2;side++){
   float sign6=float(side)*2.-1.;
   // Orbit and folds share a clock. Sample the reflected sky ray on the lake.
   vec2 rel=v-focus;
   vec2 bearing=normalize(vec2(rel.x+.035*sign6,rel.y*1.75)+vec2(1e-5));
   float facing=dot(bearing,normalize(left-right));
   float amber11=.08*(.5+.5*sign6)+.92*smoothstep(-.54,.54,facing);
   amber11=mix(amber11,step(0.,dominance15),abs(dominance15));
   vec3 dye=mix(vec3(.045,.43,1.),vec3(1.,.335,.042),amber11)*(.85+.29*abs(facing));
   dye*=1.-.38*abs(dominance15)*(1.-abs(2.*amber11-1.));
   // A second, closer fold unfurls towards the zenith in perspective.
   float overhead=rise*smoothstep(2.8,5.8,age);
   for(int n=0;n<3;n++){
    float layer=float(n);
    float sky=v.y-h;
    float dir=atan(v.x,1.32-sky);
    float w=dir*sign6+.086*sin(3.*dir+.62*age+layer)-.10*age;
    float line=.57+.19*sin(w*3.4+.61*age+1.43*sign6)+.07*layer+.037*sin(w*11.+layer);
    float gap=sky-line;
    float cloth=wisps(vec2(.92*w+.27*layer,.5+.12*gap+.017*age),.62);
    float window6=smoothstep(-.47,.33,sign6*v.x+.38*sin(3.*sky+.49*age*sign6));
    float rib=.36+.64*sq(sin(136.*w+3.*sin(21.*w)));
    float hem=g(gap*32.)+.39*g(gap*10.);
    float shaft=smoothstep(-.02,.065,gap)*g(gap/(.14+.55*cloth));
    c+=.42*overhead*window6*mix(dye,vec3(1.),.23*hem)*(.21+1.42*cloth*cloth)*(.34+.7*voice(fract(.25*w+layer*.32)))*(.68*hem+rib*shaft);
   }
   // First glow is directly beneath the pair. A travelling crest ignites the atmosphere.
   float lateral=abs(v.x-focus.x);
   float delay=.54+1.94*lateral+.41*max(0.,v.y-h-.21);
   float arrival=age-delay;
   float reach=smoothstep(-.12,.62,arrival);
   float crest=g((arrival-.31)*3.5);
   float afterglow=g((arrival-.96)*.84);
   reach*=1.+1.25*crest+.32*afterglow;
   float ground=v.y-h;

   float foot=g((ground-.096-.07*sin(4.*lateral))/.126);
   float scatter=g(length((v-focus)*vec2(2.48,3.32)));
   c+=vec3(1.,.73,.56)*scatter*g((age-.62)*2.12)*.47;
   c+=mix(dye,peach,.39)*smoothstep(-.16,.12,sign6*(v.x-focus.x))*(.54*crest+.18*afterglow)*foot;

   // Project two independent emissivity maps onto the distant arc and overhead veil.
   float el=v.y-h;
   float arc7=atan(v.x,1.38-el);
   float phase7=.34*age+sign6;
   float far7=.5+.263*v.x+.051*sin(.24*age)+.017*sin(6.*v.x+phase7);
   float low=el-.062-.068*sin(3.1*v.x+phase7);
   float comb=ribbon7(far7,low/.48,1.);
   float near7=.5+.32*arc7+.083*sin(.21*age+sign6)+.018*cos(4.*el-.32*age);
   float sky7=el-.083-.115*rise-.078*sin(3.8*arc7-.37*age+sign6);
   float silk=ribbon7(near7,sky7/(.54+.46*rise),0.);
   float edge7=sign6*v.x+.24*sin(.52*age+4.*el+sign6);
   float curtainLight=(.74+.46*voice(.5+.32*v.x))*(.78+.18*commonPower());
   vec3 high=mix(dye,mix(vec3(.19,.94,1.),vec3(1.,.78,.23),amber11),.73*silk);
   c+=reach*smoothstep(-.39,.24,edge7)*curtainLight*(.83*dye*comb+1.14*high*silk);
   float interlace=.13+.27*smoothstep(1.,6.,age);
   float zone=smoothstep(-interlace,.14,sign6*v.x+.20*sin(age*.65+sign6*1.57));
   for(int j=0;j<4;j++){
    float z=float(j);
    float x=sign6*v.x+.045*age+.18*z;
    float base=.13+.044*z+.068*sin(5.*x+.58*age+sign6)+.024*sin(13.*x-.51*age);
    float y=v.y-h-base;
    float lane=x+.053*y*sin(x*6.+age*.36);
    lane+=rise*(v.x*y*.44+.095*sin(y*5.+age*.44+sign6)*y);
    float folds=wisps(vec2(.47+lane*1.38,.26+.075*y+.133*z+.016*age),.53);
    float strand=.48+.52*sq(sin(97.*lane+2.*sin(19.*x+.54*age)));
    float beam=g(y/(.048+(.21+.22*rise)*folds))*smoothstep(-.045,.02,y);
    float key6=voice(fract(.5+.36*x+.11*z));
    c+=.41*mix(dye,vec3(1.),.21*g(y*23.))*reach*zone*(.57+.68*key6+.14*drums.x)*(.13+folds*folds*2.)*(.49*g(y*43.)+beam*strand);
   }
  }
 }
 if(late){
  c*=1.-.62*g(length(v-focus)*5.6);
  c+=envelope6(v,left,right);
 }
 c+=band6(v,left,right,late?1.05:1.33);
 if(late)c=partial14(c,v,left,right,.052*size13.x,.044*size13.y,orbit13(t-306.7).z,.64);
 else{
  c=star(c,v-left,.058,gold,drums.z);
  c=star(c,v-right,.042,cyan,drums.w);
 }
 float dist=height;
 for(int j=0;j<3;j++){
  float k=float(j);
  float x=q.x+u*(.025+.085*k)+k*5.;
  float tex=textureLod(moon,vec2(.19*x+.5,.5+height*.44+k*.15),1.6).r;
  float ridge=(.015+.066*sq(q.x))*(.53+.23*sin(8.*x)+.2*sin(21.*x)+tex*.62+.07*cos(56.*x));
  float trail=abs(height)-ridge+.009*k;
  if(trail<0.)c=vec3(.022,.028,.057)+mix(gold,cyan,late?mix(.5-.5*dot(normalize(vec2(q.x-focus.x,h-focus.y)),normalize(left-right)),step(dominance15,0.),abs(dominance15)):.5+.5*q.x)*(.45*tex+.18*g(trail*140.))*(.75-.28*k);
  if(late&&trail<0.)c+=vec3(1.,.78,.61)*commonPower()*g((q.x-focus.x)*3.)*(.044*tex+.21*g(trail*176.));
 }
 if(height<0.){
  c=c*vec3(.56,.66,.77)+vec3(.006,.014,.035);
  float shine=max(0.,ripple);
  if(late)c+=vec3(1.,.79,.66)*commonPower()*g((v.x-focus.x)/(.065+.25*depth))*(.045+.19*shine)*smoothstep(.035,.14,depth);
  c+=(gold*g((q.x-left.x)/(.036+.18*depth))*smoothstep(-.03,.05,left.y-h)+cyan*g((q.x-right.x)/(.036+.18*depth)))*shine*.16;
  c+=cyan*.07*voice(fract(q.x*.7))*g((ripple-1.)*3.);
 }
 return c;
}
// Periastron. Two travelling pulses meet at the barycentre.
vec3 bloomPair(vec2 q,vec2 a,vec2 b){
 float dt=t-306.70;
 if(dt<-.76||dt>9.4)return vec3(0.);
 vec2 v=q-.5*(a+b);
 float rho=length(v);
 float front=smoothstep(-.75,.0,dt);
 vec2 pa=q-mix(a,b,.24*front),pb=q-mix(b,a,.24*front);
 vec3 c=(gold*g(length(pa)*19.)+cyan*g(length(pb)*19.))*front*1.25*g(max(dt,0.)*5.);
 float flash=smoothstep(-.07,.0,dt)*exp(-4.*max(dt,0.));
 c+=vec3(1.,.87,.68)*flash*(1.23*g(rho*7.)+.32*g(rho*2.2)+3.*g(v.y*90.)*g(v.x*1.4));
 if(dt<=0.)return c;
 float R=.98*log(1.+dt*1.8);
 float life=smoothstep(0.,.32,dt)*(1.-smoothstep(3.,9.4,dt));
 vec2 local=turn(1.03-.34*dt)*v;
 float th=atan(local.y,local.x);
 float arc=rho-R+.016*sin(6.*th+dt)+.007*sin(19.*th);
 vec3 tint=mix(gold,cyan,.5+.5*cos(th));
 c+=tint*(.77*g(arc*46.)+.43*g(arc*12.))*exp(-dt)*smoothstep(.0,.12,dt);
 float reveal=life*(1.-smoothstep(R-.21,R,rho));
 if(reveal<.0001)return c;
 vec3 stream=vec3(0.);
 for(int j=0;j<7;j++){
  float z=float(j)-3.;
  vec2 w=turn(.077*z)*local;
  w.y/=.76+.067*z;
  float r=length(w);
  float phase=atan(w.y,w.x)+3.7*r+.21*z-.28*dt+.14*sin(7.*r-1.6*dt+z);
  vec2 ray=vec2(cos(phase),sin(phase));
  float f=wisps(.5+.26*ray+.09*z+vec2(.32*r-.058*dt,.11*z),.72);
  float d=ray.y+.29*(f-.42);
  vec3 tone=mix(vec3(1.,.31,.055),vec3(.035,.53,1.),.5+.5*ray.x);
  float spark=pin(ray*51.+vec2(40.*r-6.*dt,z*9.));
  float lit=.58+.52*key(j)+.23*drums.x;
  stream+=tone*lit*(f*f*(.71*g(d*3.3)+1.7*g(d*15.))+.88*spark*g(d*2.5));
 }
 return c+stream*reveal*g(rho*.98)*smoothstep(.0,.18,rho);
}
void main(){
 u=phase;t=clock;id=float(shot);
 vec2 q=(uv-.5)*vec2(2.,1.125);
 vec3 c=field(q+vec2(.10*u-.05,0.),id);
 if(shot==2||shot==4){
  bool isWinter=shot==4;
  vec2 center=isWinter?vec2(.68-.63*u,-.25+.09*u):vec2(-.45+.59*u,-.16+.22*u);
  vec2 a=vec2(-.73+.12*u,.33-.12*u),b=vec2(.63+.17*u,.21+.11*u);
  c+=band6(q,a,b,1.63);
  c=star(c,q-a,.034,gold,drums.z);c=star(c,q-b,.025,cyan,drums.w);
  float theta=isWinter?-.48:.31-.17*u;
  vec3 L=normalize(vec3(turn(theta)*(a-center),isWinter?-.34:.16));
  vec3 K=normalize(vec3(turn(theta)*(b-center),-.4));
  c=globe(c,turn(theta)*(q-center),isWinter?.68-.31*u:.26+.102*u,isWinter?vec3(.34,.72,1.):vec3(1.,.76,.52),L,K,isWinter,!isWinter);
  if(isWinter){vec2 sat=vec2(-.94+.65*u,-.38+.28*u); c=globe(c,q-sat,.107,vec3(.81,.64,.54),normalize(vec3(a-sat,-.24)),normalize(vec3(b-sat,-.61)),false,false);}
 }
 if(shot==3)c=shore(q,false);
 if(shot==5||shot==12||shot==13||(shot==14&&t<311.29)){
  vec2 a,b;float r,s;
  if(shot==5){
   a=vec2(-.18+.33*u,.036);
   float h=1.-2.*u;
   float along=.49*h+.58*h*h*h;
   b=a+vec2(along,.184*along+.013);
   r=.264+.042*u;s=.235;
  }else if(shot==12){
   u=1.-(1.-u)*(1.-u);a=vec2(-.89+.46*u,-.38+.44*u);b=vec2(.91-.57*u,.44-.49*u);
   r=.16-.105*u;s=.23-.167*u;
  }else{
   float angle=3.14159*smoothstep(0.,1.,u);
   a=vec2(-.69*cos(angle),.19*sin(angle)+.09*cos(angle));
   b=-a*1.04;r=.099+.062*sin(angle);s=.135-.055*sin(angle);
  }
  if(shot!=5){
   float k=(t-253.88)/63.68;
   c=field(q+vec2(.26*k-.13,.053*sin(k*4.)),12.)*(1.-.69*g((t-287.)/9.));
   if(shot==13){
    u=ease(0.,1.);float orbit=sin(u*3.14159);
    a=mix(vec2(-.43,.06),vec2(-.69,.09),u)+vec2(-.298,.13)*orbit;
    b=mix(vec2(.34,-.05),vec2(.7176,-.0936),u)+vec2(.34,-.151)*orbit;
    r=mix(.055,.099,u)-.049*orbit;
    s=mix(.063,.135,u)-.068*orbit;
   }
   if(shot==14){
    float angle=3.14159*smoothstep(0.,1.,u);
    float dt=t-306.70;
    float pull=smoothstep(-.08,4.25,dt);
    float spin=smoothstep(-.35,4.23,dt);
    angle+=TAU*spin;
    float scale6=1.-.37*pull;
    vec2 centre=vec2(.045*pull,.184*pull);
    float lock6=smoothstep(-2.15,.38,dt);
    float radius8=.695845-.291845*smoothstep(-7.408333,-.65,dt)-.213*lock6;
    vec3 orbit=orbit13(dt);
    vec2 size13=perspective13(orbit.z);
    vec2 axis=orbit.xy*radius8;
    a=centre+axis*scale6*size13.x;b=centre-axis*1.04*scale6*size13.y;
    r=(.099+.062*sin(angle)+.026*max(-sin(angle),0.))*scale6;
    s=(.135-.055*sin(angle))*scale6;
    c=field((q-centre)*scale6+vec2(.26*k-.13,.053*sin(k*4.)),12.);
    r=mix(r,.132*scale6,lock6)*size13.x;
    s=mix(s,.111*scale6,lock6)*size13.y;
    c+=bloomPair(q,a,b)+envelope6(q,a,b)*smoothstep(.42,1.,lock6);
    c+=duet((q-centre)/scale6,axis*size13.x,-1.04*axis*size13.y,(.6*smoothstep(-1.,0.,dt)+(2.32-.67*pull)*abs(sin(angle)))*(.72+.26*drums.x)*(1.-.75*pull));
   }
  }
  if(shot==5){
   // Oblique view of the plume. Foreground photosphere masks the conjunction.
   float d=length(a-b);
   c+=band6(q,a,b,2.45*smoothstep(r,r+s,d));
  }else c+=band6(q,a,b,shot==13?.95+.77*sq(2.*u-1.):1.72);
  if(shot==5)c=occultation(c,q,a,b,r,s);
  else if(shot==14){
   c=partial14(c,q,a,b,r,s,orbit13(t-306.70).z,1.);
   c*=1.+.34*g((t-306.84)*2.)*g(length(q-.5*(a+b))*3.8);
  }else{
   float surge=0.;
   c=star(c,q-b,s,cyan,drums.w)*(1.+surge*g(length(q-b)*5.));
   c=star(c,q-a,r,gold,drums.z)*(1.+surge*g(length(q-a)*4.));
  }
 }
 if((shot==14||shot==15)&&t>=311.29){
  u=(t-311.29-3.15*smoothstep(318.,339.,t))/(335.85-311.29);
  c=shore(q,true);
 }
 frag=vec4(c,1.);
}



