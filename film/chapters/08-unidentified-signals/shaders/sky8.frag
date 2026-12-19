uniform sampler2D water8,oceanLight;uniform vec4 history8[12];uniform vec4 steps8[6];
in vec2 uv; out vec4 pix;
uniform vec2 drum17;
vec3 stars(vec3 D){
 vec2 a=D.xy/(1.+abs(D.z));
 vec3 c=vec3(0);
 for(int i=0;i<3;i++){
 vec2 p=a*(85.+float(i)*97.);
 float w=hash(floor(p));
 float pulse17=shot==13||shot==14?mix(drum17.x,drum17.y,step(.49,hash(floor(p)+3.1))):0.;
 c+=(1.+1.32*pulse17)*g(length(fract(p)-.5)*mix(4.,14.,w)/(1.+.13*pulse17)) *pow(w,13.)*(.23+.81*hash(floor(p)+.4))*mix(flame,vec3(.4,.64,1.),hash(floor(p)+.2));
 }
 return c;
}
vec3 world8(vec3 c,vec3 d,vec3 center,float R,int k){
 vec3 a=center-dot(d,center)*d;
 float r=length(a)/R;
 if(dot(center,d)<0.)return c;
 vec3 n=-a/R-d*sqrt(sat(1.-r*r));
 vec3 l=normalize(vec3(-.85,.5,.36));
 float day=dot(n,l);
 vec3 edge=vec3(.16,.56,1.);
 if(k==0){
 c+=edge*(.56+.72*day)*exp(-42.*abs(r-1.));
 if(r>1.)return c;
 vec2 v=globe(n)+vec2(.0019*(t-204.)+.12,0);
 vec3 land=textureLod(rock,v,0.).rgb;
 float vapor=textureLod(cloud,v*vec2(-1,1)+vec2(.00034*t,.0),0.).r;
 float noise=textureLod(wall,v*4.,1.).g;
 float dry=smoothstep(.27,.46,land.r+.28*noise-.14);
 vec3 base=mix(vec3(.016,.057,.14),vec3(.92,.39,.14)*land,dry);
 base+=vapor*.57;
 vec3 b=base*(vec3(.14,.22,.42)+vec3(1.84,1.18,.71)*sat(day*2.1));
 b+=edge*(.19+.89*sat(day+.23))*pow(r,9.);
 // Constellations of distinct families on the dark hemisphere
 for(int j=0;j<2;j++){
 vec2 res=vec2(414.,207.)*(1.+float(j));
 vec2 p=v*res;
 float footprint=min(.4,abs(dFdy(v.y))*res.y*.46);
 for(int h=0;h<9;h++){
 vec2 cell=floor(p)+vec2(h%3-1,h/3-1);
 vec2 index8=mod(cell,res);
 float seed=hash(index8);if(seed<.51)continue;
 float alive=notes[int(hash(index8+.75)*12.)];
 float light=pow(seed,8.)*(.2+.8*smoothstep(.18,.49,noise+dry*.31));
 vec2 q=p-cell-.5-.61*(vec2(hash(index8+.23),hash(index8+.86))-.5);
 float s=length(q);
 float rad=.093+.081*hash(index8+.42);
 float r2=rad*rad+footprint*footprint;
 float point8=g(s*inversesqrt(r2))*rad*rad/r2;
 float halo8=.37*g(s*3.18)+.115*g(s*1.97);
 b+=mix(flame,ice,step(.53,hash(index8+.37)))*light*(.63+alive*9.3)*(point8+halo8)*(1.-smoothstep(.94,1.17,s))*(1.-vapor*.68);
 }
 }
 vec3 veilLight=vec3(.05,.46,.91)*pow(r,14.)*(.06+.17*notes[13])*(1.-smoothstep(.0,.4,day));
 b+=veilLight;
 float curtain=abs(n.y+.33*n.x+.11*sin(n.x*8.+n.z*3.+t*.4));
 b+=mix(ice,flame,sat(n.y+.5))*g((curtain-.79)*36.)*(.12+notes[13]*.17)*noise;
 return b+vec3(1.,.49,.17)*pow(r,33.)*sat(day*3.);
 }
 if(r>=1.)return c;
 float dust=textureLod(moon,globe(k==3?n.zyx:n),.7).r;
 if(k==3){
  float diffuse=pow(max(day,0.),.78);
  return vec3(.066,.093,.164)*(.76+.71*dust)+vec3(.73,.84,1.)*((.16+1.32*dust)*diffuse+.082*pow(r,8.));
 }
 if(k==1&&shot>=11&&shot<=14){
  // The nearer satellite fully occludes the farther one. Only the
  // atmospheric layer in front of both discs can veil their surfaces.
  float irradiance=max(dot(normalize(n),dayStar),0.);
  vec3 tint=R>.1?vec3(.98,.952,.863):vec3(.71,.81,.99);
  vec3 rock20=tint*(.21+1.31*dust)*pow(irradiance,.68);
  float limb=pow(r,8.);
  vec3 body=rock20*mix(.79,1.11,night)*(R>.1?1.:.54);
  body+=vec3(.095,.118,.196)*(.53+.78*dust+.52*limb);
  body+=tint*(.25*limb+.045)*sqrt(irradiance);
  return body/(1.+.22*max(body.r,max(body.g,body.b)));
 }
 return mix(c,vec3(.12,.094,.17)+vec3(1.24,.86,.54)*(dust+.09)*max(0.,day*1.4)+.13*pow(r,8.),k==1?.72:1.);
}
vec2 bedOrigin(){return shot==10?vec2(0.):vec2(1.4,1.9);}
uniform sampler2D scree;uniform vec4 organs[8];
float sediment(vec2 w){
 vec2 q=w-bedOrigin();
 float fade=1.-smoothstep(2.4,4.,length(q));
 float pile=.116*g((q.y-.22-.085*sin(q.x*5.))*4.3)*g(q.x*.8)+.119*g(length((q-vec2(.88,.08))*vec2(2.9,3.)));
 float u=q.y+.173*sin(1.84*q.x+.45*q.y)+.044*sin(4.2*q.x-.5*q.y);
 float ridges=.028*sin(13.*u)+.014*sin(26.*u+.52)+.006*sin(58.*u+q.x*3.);
 return fade*(.067+.032*sin(q.x*3.+q.y)+pile+ridges+.023*textureLod(salt,tile(q*.66+.37),1.).r);
}
// Visibility along a camera ray, relative to the first intersection
// with the moon. Only feather the silhouette by one screen pixel.
float visible23(float depth, vec2 moonHit){
 return 1.-moonHit.x*smoothstep(moonHit.y-.006,moonHit.y+.006,depth);
}
vec2 disc23(vec3 D,vec3 center,float R){
 float along=dot(D,center);
 float miss=length(center-along*D);
 float feather=max(.0001,.65*fwidth(miss));
 return vec2(1.-smoothstep(R-feather,R+feather,miss),
             along-sqrt(max(0.,R*R-miss*miss)));
}
void main(){
 vec3 d=transpose(view)*normalize(vec3((uv-.5)*vec2(1.77778,1.),lens));
 gl_FragDepth=.999999;vec3 c;float depth=90.;
 if(shot>=15){
 vec3 D=normalize(vec3((uv-.5)*vec2(1.77778,1.),1.12));
 vec3 O=shot==15?vec3(-.41,-1.42,1.53+age*1.97):vec3(-.213+.13*age,-.176,1.816+1.0*age+4.5*age*age);
 if(shot==15)O.y=-1.45+1.11*age;
 float R=shot==15?1.33:.69;
 vec3 rot=normalize(D+vec3(.003*(t-204.),0,0));
 c=stars(rot)+textureLod(neb,rot.xy*.55+.49,1.).rgb*vec3(.27,.19,.42);
 float reach=clamp((t-204.25)/15.75,0.,1.);
 vec3 satellite=vec3(1.24,.56,2.63+2.84*reach*reach);
 vec3 companion=vec3(1.36,.19,2.17+2.84*reach*reach);
 // On the fast pullback the planet and its satellites share the same
 // translation and unit conversion. Preserve the physical depth offsets.
 float units=1.;
 if(shot==16){
  units=.69/1.33;
  float seam=(217.333333-204.25)/15.75;
  float shift=2.84*seam*seam;
  vec3 start=vec3(-.41,-.34,3.50);
  satellite=O+units*(vec3(1.24,.56,2.63+shift)-start);
  companion=O+units*(vec3(1.36,.19,2.17+shift)-start);
 }
 vec2 moonHit=disc23(D,satellite,.21*units);
 vec2 smallHit=disc23(D,companion,.062*units);
 c=world8(c,D,satellite,.21*units,2);
 c=world8(c,D,companion,.062*units,3);
 c=world8(c,D,O,R,0);
 float zz=dot(O,D);
 vec3 v=O-zz*D;
 float r=length(v);
 if(r>R){
 float phi=atan(v.y,v.x);
 // In angular coordinates each filament leaves its own part of the limb.
 vec2 offset=D.xy/D.z-O.xy/O.z;
 float theta=atan(offset.y,offset.x);
 float dist=(r/R-1.)*R/O.z;
 float chord=.48+.52*smoothstep(.02,.49,reach);
 float maxlen=.27+reach*1.39;
 for(int m=0;m<12;m++){
  float id=float(m);
  float beta=id*2.*pi/12.+.33*reach;
  float phase=dist*16.+beta*3.-t*1.83;
  float orient=beta+.23*sin(phase)*smoothstep(0.,.24,dist)+.39*dist;
  // The last low guitar note crosses the incoming feed's screen position.
  float match8=(m==0)?smoothstep(218.4,219.82,t):0.;
  vec2 feed8=(vec2(.61,.757)-.5)*vec2(1.77778,1.)/1.12-O.xy/O.z;
  float aim8=atan(feed8.y,feed8.x);
  orient=mix(orient,aim8+.41*(length(offset)-length(feed8)),match8);
  float focus8=g((length(offset)-length(feed8))*59.);
  float h=atan(sin(theta-orient),cos(theta-orient))*length(offset);
  vec4 echoes8=history8[m];
  float lag=dist*10.;
  float travelling=mix(mix(mix(echoes8.x,echoes8.y,clamp(lag*.5,0.,1.)),echoes8.z,clamp((lag-2.)/3.,0.,1.)),echoes8.w,clamp((lag-5.)*.25,0.,1.));
  float packet=clamp(2.1*(travelling-echoes8.w),0.,1.);
  float thin=g(h*371.)+.28*g(h*118.)+.15*g(h*38.);
  float wisp=g((h+.018*sin(phase*1.2))*480.);
  float fade=smoothstep(.0,.023,dist)*(1.-smoothstep(maxlen*.4+.001,maxlen+.002,dist));
  vec3 pigment=mix(ice,flame,.5+.5*sin(beta*4.7));
  // Paths meet the limb, then diverge into near and far branches.
  float pathDepth=zz+sin(2.31*id+.51)*2.95*(r-R);
  float pathVis=visible23(pathDepth,moonHit)*visible23(pathDepth,smallHit);
  c+=pathVis*vec3(1.,.49,.16)*match8*focus8*g(h*85.)*travelling*2.3;
  c+=pathVis*pigment*(thin+.36*wisp)*(.12+travelling*(1.34+packet*.67))*fade*chord;
 }
 
 for(int j=0;j<13;j++){
 float k=float(j);
 float growth=.144*(t-204.25)+.02;
 float rad=(growth-.315*k)*1.16;
 if(rad<0.)continue;
 float wave=r/R-1.-rad;
 float warp=sin(3.*phi+rad)*.06+sin(phi*6.-rad*2.)*.03;
 float band=g((wave+warp)*11.);
 // Inclined wavefronts. The outer arc at 206.55 s runs behind
 // the satellite, while the next front is on the camera side.
 float ringDepth=zz+R*(1.+rad)*1.32*cos(phi+2.08+2.49*k);
 float ringVis=visible23(ringDepth,moonHit)*visible23(ringDepth,smallHit);
 c+=ringVis*mix(flame,ice,.5+.5*cos(phi+rad*3.))*band*(.05+.183*notes[(j+3)%12])*exp(-rad*.24);
 float swirl=sin(7.*phi+k+rad*3.)*.032+.018*cos(phi*13.+k);
 float e=wave+swirl;
 c+=ringVis*mix(ice,flame,.5+.5*sin(k*3.+phi*2.))*(.2+notes[j%12]*1.77)*(g(e*108.)+.24*g(e*19.))*exp(-rad*.57)*(.51+.49*cos(phi*3.-2.*rad+k));
 }
 }
 pix=vec4(c,4.);return;
 }
 if(shot<2||shot==5||shot==6||shot==7){
 vec2 p=d.xy*.35+.5+vec2(.031*sin(t*.34),.012*t);
 vec3 b=textureLod(fiber,tile(p),2.).rgb;
 float rays=textureLod(wall,vec2((d.x+.24)/(1.64-d.y),t*.009),1.).r;
 c=shot<2?vec3(.002,.046,.081)+vec3(.016,.31,.39)*(.3+b.g*.48+rays*rays)*exp(2.7*d.y-1.4*abs(d.x+.2)):vec3(.034,.006,.045)+b*vec3(.37,.073,.19);
 if(shot<2){
    vec2 shaft=vec2(.54+.417*d.x,.623+.53*d.y);
    shaft.x+=.008*sin(6.*shaft.y+.85*t)+.005*sin(12.*shaft.x+.37*t);
    vec3 under=texture(oceanLight,shaft).rgb;
    c=vec3(.004,.027,.043)+under*(.31+.66*under)*vec3(.48,.87,.95)+.079*b*vec3(.15,.72,1.);
    c+=stars(d)*.08;
    if(shot==0)c+=.67*hit19*(under*under*vec3(.12,.53,.64)+vec3(.004,.027,.035)*g((d.y-.06)*2.3));
    // Marine snow at three depths, with parallax and a soft circle of confusion.
    for(int i=0;i<3;i++){
     float k=float(i);
     vec2 q=(d.xy+.05*eye.xy/(1.+k))*vec2(12.+14.*k)+vec2(.23*sin(t*.21+k),.28*t+k);
     vec2 gid=floor(q);
     float h=hash(gid+7.*k);
     vec2 delta=fract(q)-.5+.44*(vec2(h,hash(gid+4.28))-.5);
     float dust=g(length(delta)*(i==0?11.:27.));
     c+=vec3(.44,.82,.93)*dust*pow(h,9.)*(.048+.045*k)*(.6+.4*sin(t+37.*h));
    }
   }
   else{
    vec2 va=vec2(.75,.5)+d.xy*vec2(.30,.61)+eye.xy*.019;
    vec3 chamber=textureLod(irisMap,clamp(va,vec2(.511,.01),vec2(.99,.99)),2.3).rgb;
    c=chamber*chamber*.49+.12*c;
   }
 pix=vec4(c,12.);return;
 }
 vec2 p=vec2(.5+.38*d.x+.12*sin(float(shot)*4.),.137+.93*d.y);
 c=texture(sky,clamp(p,.001,.999)).rgb;
 c*=mix(vec3(1.13,.91,.83),vec3(.12,.112,.34),night);
 if(shot==14){
  // Below the horizon the sky plate ends in a row of painted terrain.
  // Return to distant atmospheric colour before reaching its clamped edge.
  float mist=textureLod(cloud,tile(d.xz*1.76+d.y*.56),2.).r;
  vec3 twilight=vec3(.057,.043,.122)+vec3(.047,.024,.061)*mist;
  c=mix(twilight,c,smoothstep(.007,.149,d.y+.022*(mist-.38)));
 }
 c+=stars(d)*night*smoothstep(.015,.42,d.y);
 float x=shot==3||shot==4||shot==9?-.47:.47;
 if(shot>=11&&shot<=14){
   vec3 m=normalize(mainMoon),b=normalize(secondMoon);
   float lm=length(d-m),ls=length(d-b);
   vec3 scatter=vec3(.42,.58,1.)*night*(.14*g(lm*2.82)+.25*g(lm*5.)+.065*g(ls*10.));
   c+=scatter;
   c=world8(c,d,mainMoon,.217,1);
   c=world8(c,d,secondMoon,.062,1);
   float daylight=(1.-night)*smoothstep(.11,.57,dayStar.y);
   c=mix(c,vec3(.21,.52,.77)*(.68+.31*c.r),daylight*.56);
   c+=vec3(1.,.47,.17)*g((1.-dot(d,dayStar))*13.)*(1.-night);
 }else{
   c=world8(c,d,vec3(x,.36,-1.),.217,1);
   c=world8(c,d,vec3(x*.3,.245,-1.),.062,1);
 }
 if((shot==11||shot==12)&&night>.38){
   // Short burn, then a tapering trail, in the sky behind the terrain.
   for(int n=0;n<2;n++){
    float cycle=floor((t-139.)/6.58);
    float seed=hash(vec2(cycle,float(n)+6.));
    float dt=t-139.-6.58*cycle-3.23-.96*float(n)-.43*seed;
    if(dt<0.||dt>.76)continue;
    vec2 start=vec2(.16+.68*seed,.91-.13*hash(vec2(3.+cycle,n)));
    vec2 velocity=vec2(seed>.5?-.42:.42,-.31-.21*seed);
    vec2 v=(uv-start)*vec2(1.77778,1.);
    float proj=dot(v,velocity)/dot(velocity,velocity);
    float miss=length(v-velocity*proj);
    float tail=max(0.,dt-proj);
    float taper=g(tail*5.3)*smoothstep(.0,.05,proj)*(1.-smoothstep(.31,.56,proj));
    vec3 ice17=mix(vec3(.48,.83,1.),vec3(1.,.68,.39),seed);
    float core=g(miss*1450.)+.24*g(miss*431.);
    c+=ice17*night*taper*(1.-smoothstep(dt,dt+.004,proj))*(1.66*core+g(length(v-velocity*dt)*171.)*3.4);
   }
 }
 if((shot==11||shot==12)&&d.y>.004){
   vec2 w=d.xz/(.24+d.y);
   vec2 v=vec2(.5,.33)+w*vec2(.121,.17)-vec2(.229,.047)*(t-139.);
   float cumulus=textureLod(cloud,tile(v),1.).r;
   float cirrus=textureLod(cloud,tile(.37*w-vec2(.14,.026)*t),1.2).r;
   vec3 m=normalize(mainMoon),b=normalize(secondMoon);
   vec2 grad=vec2(textureLod(cloud,tile(v+vec2(.006,0)),1.8).r-textureLod(cloud,tile(v-vec2(.006,0)),1.8).r,
                  textureLod(cloud,tile(v+vec2(0,.007)),1.8).r-textureLod(cloud,tile(v-vec2(0,.007)),1.8).r);
   vec3 normal=normalize(vec3(-grad.x,.32,-grad.y));
   float thin=exp(-2.77*cumulus);
   float silver=thin*(.6+1.1*length(grad));
   vec3 sunlight=mix(vec3(1.26,.46,.16),vec3(1.,.96,.93),smoothstep(.035,.63,dayStar.y));
   float solarEdge=pow(max(0.,dot(d,dayStar)),9.);
   float moonEdge=g(length(d-m)*2.56);
   float otherEdge=g(length(d-b)*6.7);
   vec3 dayCloud=sunlight*(.33+.59*max(0.,dot(normal,dayStar))+.35*cumulus+silver*(.53+2.2*solarEdge));
   vec3 nightCloud=vec3(.046,.054,.12)+vec3(.55,.7,1.)*(.11*max(dot(normal,m),0.)+
       moonEdge*(.13+silver*.82)+otherEdge*(.05+.22*silver));
   float alpha=smoothstep(.009,.12,d.y)*mix(.96,.68,night)*(.86*smoothstep(.037,.67,cumulus)+.14*cirrus);
   c=mix(c,mix(dayCloud,nightCloud,night),alpha);
 }
 float slope=shot==2?.185:0.;
 float down=d.y-slope*d.x;
 float bottom=down<-.0001?(slope*eye.x-eye.y)/down:999.;
 float level=d.y<-.0001?-eye.y/d.y:999.;
 if(bottom<900.||(shot==2&&level<900.)){
 if(shot==2&&bottom<28.){
  // Walk from the camera to the first visible bank, even when a
  // distant inlet crosses a grazing ray a second time.
  float nearB=bottom-.26/(-down),farB=bottom+.26/(-down);
  float stepB=(farB-nearB)/22.;
  for(int i=0;i<22;i++){
   float nextB=nearB+stepB;
   vec3 b=eye+d*nextB;
   if(b.y<=beach25(b.xz)){
    for(int l=0;l<10;l++){
     float mid=.5*(nearB+nextB);
     vec3 test=eye+d*mid;
     if(test.y>beach25(test.xz))nearB=mid;else nextB=mid;
    }
    bottom=nextB;break;
   }
   nearB=nextB;
  }
 }
 float z=shot==2?min(bottom,level):bottom;
 // Solve for the moving water surface, using the first intersection
 // with the sand as an upper bound. The result also writes depth.
 if(shot==2&&level<36.&&bottom>.91*level){
  float lo=.914*level,hi=min(1.086*level,bottom);
  if(level>6.){
   float stride25=(hi-lo)/12.;
   for(int h=0;h<12;h++){
    float next25=lo+stride25;
    vec3 r=eye+next25*d;
    if(r.y<=swell25(r.xz)){hi=next25;break;}
    lo=next25;
   }
  }
  for(int j=0;j<11;j++){
   float m=.5*(lo+hi);
   vec3 w=eye+m*d;
   if(w.y>swell25(w.xz))lo=m;else hi=m;
  }
  z=min(hi,bottom);
 }
 if(shot==9||shot==10){
 float lo=max(.01,(eye.y-.44)/max(.0001,-d.y)),hi=min(z,10.);
 if(hi>lo){
 float step8=(hi-lo)/40.;
 for(int k=0;k<40;k++){
 float far8=lo+step8;
 vec3 test8=eye+far8*d;
 if(test8.y<=sediment(test8.xz)){
 for(int l=0;l<7;l++){
 float mid=.5*(lo+far8);vec3 m=eye+d*mid;
 if(m.y<=sediment(m.xz))far8=mid;else lo=mid;
 }
 z=far8;break;
 }
 lo=far8;
 }
 }
 }
 vec3 P=eye+z*d;
 depth=z;
 vec2 st=P.xz;
 vec3 a=texture(salt,tile(st*.118)).rgb;
 vec3 b=texture(wall,tile(st*.033+.07*a.g)).rgb;
 vec3 base=mix(vec3(.41,.153,.067),vec3(.99,.78,.56),a.r*.74+.31*b.r);
 vec2 crust8=tile(st*vec2(.124,.236)+b.gb*.064+.34);
 vec3 sand8=texture(nacre,vec2(crust8.x,.52+.46*crust8.y)).rgb;
 base=mix(base,sand8*vec3(1.09,1.35,1.31),.68);
 float shadow=shade8(P);
 if(shot==11||shot==12)shadow*=1.-.21*(1.-night)*textureLod(cloud,tile(.023*st-vec2(.229,.047)*(t-139.)+.41),5.).r;
 if(shot==9||shot==10){
  vec2 delta=P.xz-(shot==10?vec2(0):vec2(1.4,1.9));
  vec2 e8=vec2(.003,0.);
  vec3 normal8=normalize(vec3(sediment(st-e8)-sediment(st+e8),.006,sediment(st-e8.yx)-sediment(st+e8.yx)));
  shadow*=clamp(.34+1.22*dot(normal8,sun),.024,1.4);
  base*=.69+.73*texture(salt,tile(st*.78)).rgb;
  shadow*=1.-.9*g(length((delta-vec2(.42,-.18))*vec2(1.,3.)));
  base=mix(base,vec3(.87,.73,.61)*(.43+.71*a.g),.53);
 }
 float dune=sin(st.y*9.+sin(st.x*1.91+st.y*.39)+2.*b.r);
 if(shot!=2&&shot!=10){
   vec2 bend17=vec2(.86*st.x+.52*st.y,-.52*st.x+.86*st.y);
   float flow=bend17.y+.13*sin(1.87*bend17.x+st.y*.53)+.22*sin(st.x*.71+st.y*.19);
   float ripple=flow*29.+2.4*sin(flow*3.5)+.63*b.r+2.32*sin(.95*st.x+1.23*st.y)+1.2*sin(.53*st.x+2.3*st.y);
   float fade=(.25+.47*smoothstep(.18,.76,b.g+.31*sin(st.x*.74-st.y*.91)))*(1.-smoothstep(.18,3.3,fwidth(ripple)));
   float slope17=cos(ripple)+.48*cos(2.*ripple+.85);
   vec3 normal17=normalize(vec3(.16*slope17,1.,-.315*slope17));
   vec3 grit=texture(scree,tile(st*.91+.035*b.r)).rgb;
   float strength=shot==9?smoothstep(1.7,3.3,length(st-vec2(1.4,1.9))):1.;
   base*=1.+strength*(.55*(grit.r-.4)+fade*(.093*sin(ripple)-.078*cos(2.*ripple+.65)));
   shadow*=1.+strength*fade*.88*(dot(normal17,sun)-sun.y);
 }
 vec3 bed=base*(.86+.13*dune+.18*b.r)*mix(vec3(.23,.141,.19)+vec3(.72,.51,.34)*shadow,vec3(.041,.044,.13)+vec3(.17,.151,.32)*shadow,night);
 if(shot==9||shot==10)bed+=vec3(.43,.015,.044)*g(length((P.xz-(shot==10?vec2(0):vec2(1.4,1.9)))*vec2(.82,2.8)))*(.74+.32*notes[12]);
 if(active17!=0){
  vec3 n17=normalize(vec3(-.24*cos(dune*2.1+st.y*6.2),1.,.3*cos(st.y*19.+sin(st.x*4.))));
  vec3 reflected=light17(P,n17,-d,.09);
  bed+=reflected*(.21+base*.64)*(.46+.79*sand8.g);
 }
 if(shot==2){
 float surface=swell25(st);
 float bedY=beach25(st),shoreX=bedY/.185;
 float column=surface-bedY;
 float wet=smoothstep(-.003,.008,column);
 float wave=swellPhase25(st);
 float coast=1.-smoothstep(.7,3.2,abs(shoreX));
 vec2 ds=vec2(.009,0.);
 vec2 slope25=vec2(swell25(st+ds)-swell25(st-ds),swell25(st+ds.yx)-swell25(st-ds.yx))/.018;
 vec3 waterN=normalize(vec3(-slope25.x,1.,-slope25.y));
 vec3 refl=reflect(d,waterN);
 float grazing=pow(1.-sat(dot(waterN,-d)),4.);
 vec2 bend=vec2(.0);
 float splash=0.;
 for(int k=0;k<6;k++){
  vec4 info=steps8[k];
  vec2 v=P.xz-info.xz;
  float d0=length(v),progress=info.w;
  float ring=g((d0-.17-progress*1.4)*18.)+.47*g((d0-.24-progress*1.4)*30.);
  float gain=(1.-smoothstep(.34,.8,progress))*(1.-smoothstep(.022,.126,beach25(info.xz)));
  splash+=gain*ring*(.14+.95*textureLod(wall,tile(v*1.47+P.xz*.43),1.).g);
  bend+=gain*.019*ring*v/max(.001,d0);
 }
 vec2 noise=textureLod(wall,tile(P.xz*vec2(.11,.42)+vec2(.04*t,.021*t)),1.).rg-.38;
 bend+=noise*vec2(.024,.046)+vec2(.002*sin(t*3.+P.x*7.),.005*sin(P.z*11.-t*2.));
 bend+=(view*(refl-d*vec3(1,-1,1))).xy*vec2(.084,.22);
 vec4 echo=texture(water8,clamp(uv+bend,.001,.999));
 vec3 skyLit=texture(sky,clamp(vec2(p.x,.15+refl.y)+bend*.35,.001,.999)).rgb;
 float sunPath=pow(sat(dot(refl,sun)),64.);
 vec3 body=mix(vec3(.019,.104,.155),vec3(.051,.32,.33),coast);
 vec3 sea=mix(body*(.61+.42*shadow),skyLit,.21+.36*grazing);
 sea=mix(sea,echo.rgb*.68+vec3(.006,.068,.079),.83*smoothstep(.01,.65,echo.a));
 // Crests catch warm sky light on the seaward face. Separate ripples
 // from each foot survive in the darker troughs.
 float cap=smoothstep(.48,.99,cos(wave+.18))*coast;
 sea*=.94+.085*cos(wave)+.47*slope25.x;
 sea+=vec3(.98,.71,.44)*shadow*(1.35*sunPath+.14*cap*grazing);
 sea+=vec3(.43,.84,.91)*(.5*splash+.14*pow(.5+.5*sin(39.*P.z+noise.x*16.+t),21.));
 vec3 sand=vec3(.91,.52,.28)*(.39+.59*a.r)*(.25+.66*shadow);
 float damp=1.-smoothstep(.24,.56,shoreX+.18*noise.g+.055*sin(P.z*3.));
 vec3 beachN=normalize(vec3(beach25(st-ds)-beach25(st+ds),.018,beach25(st-ds.yx)-beach25(st+ds.yx)));
 sand*=clamp(1.+1.12*(dot(beachN,sun)-dot(normalize(vec3(-.185,1.,0.)),sun)),.62,1.34);
 // A thin mirror persists on newly exposed sand, then drains into the trough.
 float prev=swellAt26(st,t-.18)-bedY;
 float last=swellAt26(st,t-.43)-bedY;
 float older=swellAt26(st,t-.78)-bedY;
 float recent=max(smoothstep(-.005,.01,prev),max(.72*smoothstep(-.005,.01,last),.34*smoothstep(-.005,.01,older)));
 float gloss=recent*(1.-wet)*smoothstep(-.1,-.005,-column);
 vec3 film=mix(sand,sand*.51+skyLit*(.09+.20*grazing),damp);
 film=mix(film,film*.76+skyLit*vec3(.087,.16,.18)+vec3(.095,.08,.056)*shadow,gloss*(.7+.26*a.r));
 sea=mix(film,sea,smoothstep(.0,.104,column));
 // Foam rides with the wash. The thicker lip leaves separate streaks on retreat.
 float surge=smoothstep(-.018,.026,column-prev);
 vec2 travel=normalize(vec2(-beachN.x,-beachN.z));
 vec2 flow=st-(travel*surface*2.55+vec2(.045,.061)*(t-40.75));
 float drift=textureLod(wall,tile(flow*vec2(1.14,.81)),.9).r;
 float cells=textureLod(cloud,tile(flow*vec2(.45,.31)+.049*noise),1.).r;
 float grain=textureLod(scree,tile(2.63*mix(flow,st,.53)+.12*noise),1.).r;
 float bubbles=smoothstep(.23,.62,.39*drift+.46*cells+.47*grain);
 float k=column+.041*(drift-.38)+.021*(cells-.42)+.014*noise.g;
 float lace=smoothstep(.28,.68,.38*drift+.38*grain+.47*cells+.086*sin(P.z*8.4+2.7*noise.g));
 float lip=g((k-.009)*(111.-45.*surge))*(.21+.43*surge)*(.27+.91*bubbles);
 float wash=g((k-.032)*31.)*lace*(.31+.36*surge);
 float breaking=g(5.1*sin(.5*(wave-.16+1.03*(drift-.37)+.36*(grain-.5))));
 float roller=breaking*(.14+.68*lace+.33*cells)*coast*wet*smoothstep(.016,.071,column);
 float trail=g((prev-.006+.022*(grain-.43))*76.)*(1.-wet)*lace*1.06*smoothstep(.26,.59,grain+.23*noise.g);
 float foam=(lip+wash)*smoothstep(-.011,.007,column)+roller+trail;
 foam*=1.-smoothstep(5.,21.,length(st));
 vec3 spindrift=mix(vec3(.31,.54,.63),vec3(1.21,.94,.71),.11+.78*shadow);
 bed=mix(film,sea,wet);
 bed=mix(bed,spindrift,sat(foam));

 }
 if(shot==8||(shot>=11&&shot<=14)){
  for(int k=0;k<8;k++){
   vec4 organ=organs[k];if(organ.z<=.0)break;
   vec2 q=(st-organ.xy)/organ.z;
   float pool=exp(-dot(q,q)*.86);
   bed*=1.-.31*pool;
   bed+=vec3(.011,.35,.47)*pool*(.16+.46*night)*(.35+.62*organ.w+((shot==14||(shot==13&&k>0))?0.:.18*notes[2]))*(.36+.92*sand8.g);
  }
 }
 vec2 uv8=st*.089+vec2(.022*sin(.75*st.y),.032*sin(.51*st.x));
 vec3 fines=texture(scree,tile(uv8)).rgb;
 vec3 seams=texture(scree,tile(mat2(.72,.69,-.69,.72)*uv8*1.79+.357)).rgb;
 float blend8=smoothstep(.19,.65,b.r+.12*sin(st.x*.3));
 float rubble=mix(dot(fines,vec3(.85,.85,.31)),dot(seams,vec3(.85,.85,.31)),blend8);
 float wet8=shot==2?smoothstep(.06,.5,beach25(st)/.185):1.;
 bed*=mix(1.,clamp(.15+.83*rubble,.36,1.48),wet8*(1.-smoothstep(33.,84.,z)));
 c=mix(foggy(bed,z),c,smoothstep(28.,125.,z));
 }
 if(active17!=0){
   float length17=min(34.,depth);
   vec3 haze17=vec3(0.);
   for(int k=0;k<5;k++){
    vec3 a17=eye+d*((float(k)+.5)*length17*.2);
    vec3 sample17=light17(a17,vec3(0,1,0),-d,0.);
    haze17+=sample17/(1.+sample17)*.0019*length17;
   }
   c+=haze17;
 }
 c=wind18(c,d,depth);
 pix=vec4(c,min(depth,90.));
 gl_FragDepth=depth<89.99?clamp(1.00005-.021/(depth*(view*d).z),0.,.999999):.999999;
}
