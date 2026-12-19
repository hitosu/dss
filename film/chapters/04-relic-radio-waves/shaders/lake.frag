in vec2 uv;
out vec4 frag;
uniform sampler2D matter;
const float pi=3.14159265;
float ridge(float a,float seed){
 vec2 p=vec2(a*91.,seed);
 return .032*noiseAt(p)+.019*noiseAt(p*2.6)+.011*noiseAt(p*7.9)+.005*noiseAt(p*19.)+.002*noiseAt(p*49.);
}
vec3 vault(vec3 v,bool water){
 float h=v.y;
 float a=atan(v.x,-v.z);
 vec2 tex=vec2(.5+.38*sin(a*.71)*(1.-smoothstep(2.30,3.141593,abs(a)))+.06*cos(a),min(.996,h*1.87));
 vec3 c=textureLod(sky,tex,0.).rgb;
 c=mix(c,vec3(.032,.125,.21),smoothstep(.51,.91,h));
 c=mix(c,c*vec3(.22,.29,.52)+vec3(.002,.015,.065),night);
 float da=dot(v,normalize(vec3(-.5,.146,-1.)));
 float dusk=1.-smoothstep(58.,149.,T);
 c+=vec3(1.,.46,.16)*dusk*(1.-lapse)*(.35*exp(6.*(da-1.))+1.24*smoothstep(.9973,.9976,da));
 if(lapse>.0){
   float noon=smoothstep(.0,.47,daylight.y);
   float gold=g(daylight.y*5.);
   float ds=dot(v,daylight);
   vec3 day=mix(vec3(.71,.84,.92),vec3(.055,.31,.60),smoothstep(0.,.64,h));
   day=mix(day,day.bgr*vec3(.89,.72,.53),.41*fallTint);
   day=mix(day,vec3(.64,.79,.88),cold*.43);
   vec3 skyColor=mix(c,day*(.7+.29*c),noon*.92);
   vec2 cloudUV=vec2(.41+v.x*.26+windTime*.043,.37+v.z*.18+h*.74);
   vec3 ink=textureLod(gas,.02+.96*abs(fract(cloudUV*.5)*2.-1.),.9).rgb;
   float cover=smoothstep(.19,.62,dot(ink,vec3(.5,.37,.13)))*smoothstep(.0,.14,h);
   vec3 cloudColor=mix(vec3(.13,.17,.27),vec3(1.,.94,.86),1.-night);
   skyColor=mix(skyColor,cloudColor,cover*(.41+.37*cold));
   skyColor+=vec3(1.,.37,.11)*gold*g(h*4.)*(.16+.39*max(0.,ds));
   skyColor+=vec3(1.,.73,.42)*smoothstep(-.06,.07,daylight.y)*(1.-.66*cover)*
     (.37*exp(8.*(ds-1.))+.62*exp(124.*(ds-1.))+1.34*smoothstep(.998,.9983,ds));
   c=mix(c,skyColor,lapse);
 }
 if(night>.02){
  vec2 grid=vec2((a+.21*lapse*sin(.75*T))*233.,asin(min(h,.999))*233.);
  vec2 cell=floor(grid);
  float star=hash(cell);
  vec2 f=fract(grid)-.16-.68*vec2(hash(cell+.1),hash(cell+.2));
  c+=vec3(.64,.88,1.)*smoothstep(.953,1.,star)*g(length(f)*9.)*night*(.58+.41*drums.z);
 }
 vec3 m=normalize(vec3(.255,.247,-1.));
 float mZ=dot(m,v);
 float moonVis=abs(2.*lapse-1.)*(1.-lapse+lapse*smoothstep(.32,.95,night));
 if(lapse>0.){
   vec3 orbital=normalize(vec3(-daylight.x,-daylight.y*.76,-daylight.z-.31));
   m=normalize(mix(m,orbital,lapse));
   mZ=dot(m,v);
 }
 if(mZ>.94){
   vec3 rt=normalize(cross(m,vec3(0,1,0)));
   vec2 q=vec2(dot(v,rt),dot(v,cross(rt,m)))/.154;
   float r=length(q);
   vec3 n=vec3(q,sqrt(max(0.,1.-dot(q,q))));
   vec2 st=vec2(.5+atan(n.x,n.z)/6.283,.5+asin(clamp(n.y,-1.,1.))/pi);
   vec3 rock=textureLod(moon,st,1.).rgb;
   float phase=max(dot(n,normalize(vec3(-.84,.41,.08))),0.);
   vec3 disk=vec3(.08,.105,.17)+rock*(.27+1.54*phase)*vec3(.87,.71,.54);
   c=mix(c,disk,(1.-smoothstep(.997,1.002,r))*(.58+.32*night)*moonVis);
   c+=vec3(.93,.74,.48)*g((r-.997)*62.)*(.08+.65*phase)*moonVis;
 }
 // Sun dogs and the last trails of incoming meteors
 for(int z=0;z<3;z++){
   float age=mod(T+float(z)*14.4,43.2);
   if(age>2.1)continue;
   vec2 q=turn(.36+.16*float(z))*vec2(a-.94*sin(T-age),h-.23-.064*float(z));
   float f=q.x-.42*age+.34;
   float trail=g(q.y*1030.)*g(f*7.)*(1.-smoothstep(-.001,.005,f));
   c+=vec3(.45,.83,1.)*(trail+.68*g(length(vec2(f,q.y))*385.))*smoothstep(0.,.34,age)*(1.-smoothstep(1.,2.08,age));
 }
 if(night>.12){
   vec3 reflected=textureLod(gas,vec2(.5+.45*sin(a),.16+.7*h),1.).rgb;
   c+=night*reflected*reflected*.16*smoothstep(.04,.26,h)*(1.-smoothstep(300.,315.,T));
 }
 float act=smoothstep(68.,114.,T)*(1.-smoothstep(152.,165.,T))*.46+smoothstep(250.,274.,T)*(1.-smoothstep(297.,310.,T));
 act*=1.-lapse*(1.-night)*.85;
 if(act>.001){
  float u=a+.03*T;
  if(shot==32)act*=.11+.89*smoothstep(277.4,280.,T);
  if(shot==29||shot==30)act*=.47;
  float lane=h-.24-.14*sin(3.*u)-.071*sin(7.*u+.4);
  float curtain=noiseAt(vec2(u*160.,2.*lane+T*.09));
  float rays=.3+.7*curtain*curtain;
  float line=0.;
  for(int i=0;i<8;i++)line+=(.044+keys(i,false)*.32)*g((lane-float(i)*.031)*79.);
  c+=mix(mint,vec3(.82,.37,1.),.5+.5*sin(4.*u))*act*(.77+1.46*voice(.5+a*.54))*(line*(.9+mel.z)+rays*(.38+.68*mel.z)*g(lane*6.));
 }
  if(h<.12){
   float b=sin(a)*.4+.23*cos(a*2.);
   for(int j=0;j<3;j++){
     float J=float(j);
     float rim=(.48+.92*abs(sin(3.*a+J)))*ridge(b+.28*J,6.+J)-J*.009;
     vec3 rock=mix(vec3(.64,.41,.48)-vec3(.17,.133,.095)*J,vec3(.028,.046,.104)-.01*J,night);
     rock+=.095*(1.-night)*noiseAt(vec2(a*187.,h*149.));
     float cap=smoothstep(.016,.04,h+.013*noiseAt(vec2(a*138.,h*165.))-.008*J);
     rock=mix(rock,vec3(.8,.91,1.)*(.92-.68*night-.086*J),cold*cap);
     rock+=fallTint*vec3(.27,.065,.0)*(.38+.62*(1.-night));
     c=mix(c,rock,1.-smoothstep(rim-.00035,rim+.00035,h));
   }
   c+=mix(vec3(.94,.53,.4),vec3(.21,.29,.47),night)*g(h*43.)*.44;
 }
 return c;
}
void main(){
 vec2 screen=(uv-.5)*vec2(2.,1.125);
 vec3 ray=normalize(transpose(view)*vec3(screen-shift,F));
 bool wet=ray.y<0.;
 vec2 st=uv;
 vec3 direction=ray;
 vec3 sheen=vec3(0.);
 float dark=1.;
 vec4 obj=textureLod(matter,uv,0.);
 if(wet&&obj.a<=.0){
  float t=min(800.,eye.y/max(.0001,-ray.y));
  vec2 p=eye.xz+ray.xz*t;
  float r=length(p);
  float a=atan(p.x,p.y);
  vec2 noise=textureLod(noiseMap,(p*vec2(.78,2.4)+vec2(T*.24,T*.51))/512.,clamp(log2(t*.014),0.,5.)).rg-.5;
  float waves=.55*sin(r*3.4-3.*T)+.42*sin(p.x*2.+p.y*8.-1.4*T)+.35*sin(9.*r-4.2*T);
  float scale=smoothstep(0.,.046,-ray.y);
  float echo=0.;
  for(int j=0;j<4;j++){
    float w=waveAge[j]*10.6+3.;
    float dr=r-w;
    echo+=(g(dr*5.)+.21*g(dr*1.3))*(1.-smoothstep(8.,24.,w))*(.58+.42*keys(j,true));
  }
  float beat=drums.x+.45*mel.x;
  float rip=sin(r*2.-T*4.)*(.1+.23*beat);
  vec2 bend=(noise*vec2(.004,.013)+vec2(.00056*waves,.0016*waves+.002*rip+.005*echo))*scale;
  if(shot==9||shot==10){
    vec2 frost=textureLod(noiseMap,p*.023,1.).rg-.5;
    bend=mix(bend,frost*vec2(.001,.002)*scale,.94*cold);
  }
  st=clamp(uv+bend,.0001,.9999);
  direction=normalize(transpose(view)*vec3(screen-shift+bend*vec2(2.,1.125),F));direction.y=abs(direction.y);
  obj=textureLod(matter,st,0.);
  for(int i=0;i<3;i++){
    float a=2.39996*float(i);
    float dist=length(p-(16.+2.35*float(i))*vec2(cos(a),sin(a)));
    float s=mod(1.5*T+float(i)*1.82,5.);
    sheen+=mint*(.28+.42*keys(i,true))*g((dist-.72-s)*10.)*(1.-s*.2)*scale;
  }
  float quiet=smoothstep(24.,48.,T)*(1.-smoothstep(295.,310.,T));
  float beatLine=g(sin(1.5*r-T*3.+sin(a*8.)*.37)*8.);
  sheen+=mix(honey,mint,night)*quiet*(.84*echo+.085*beatLine*beat)*scale;
  float lamp=voice(.5+a/(2.*pi));
  float stripe=g((r-4.86)*.79)+.41*g((r-4.62)*8.);
  sheen+=mix(honey,mint,night)*stripe*(.22+.56*lamp)*scale*(.32+onAir*.68);
  float chord=voice(.21+.032*r+.022*sin(a*3.+T*.46));
  sheen+=mix(mint,honey,note.y)*chord*(.36*g(sin(r*1.18+.33*waves)*5.)+.11)*scale;
  if(shot==32)sheen*=.28;
  float halo=answer*(.8+.28*mel.x);
  if(halo>.0){
   float strand=0.;
   for(int j=0;j<8;j++){
    float J=float(j),v=r-10.-J*2.91-(1.1+.23*J)*sin(4.*a+.086*T+.61*J);
    strand+=(g(v*5.2)+.27*g(v*.91))*(.11+.63*keys(j,true)+.72*voice(.5+a/6.283));
   }
   sheen+=mix(honey,mint,.5+.5*sin(3.*a))*strand*halo*scale*(shot==32?.22:1.);
  }
  if(focusEcho()>.5){
    sheen*=.12+.88*smoothstep(168.,173.,T);
    dark=.96;
    float wake=call.x*g((r-5.)*.85)+call.y*g((r-8.)*.85)+call.z*g((r-11.)*.85);
    sheen+=mint*wake*.29*scale;
    bend*=.33;
    st=clamp(uv+bend,.0001,.9999);
    obj=textureLod(matter,st,0.);
  }
  sheen+=vec3(.33,.47,.48)*pow(max(0.,waves*.52+noise.x),7.)*.17*scale;
  if(cold>.01){
    vec3 field=textureLod(saltMap,p*.032,.85+log2(1.+t*.012)).rgb;
    float freeze=smoothstep(.32,.92,cold+.31*(field.r-.57)-.23*g((r-4.)*.32));
    vec2 q=p*.39;
    float f1=8.,f2=8.;
    for(int k=0;k<9;k++){
      vec2 b=vec2(k%3,k/3)-1.;
      vec2 cell=floor(q)+b;
      vec2 v=cell+.13+.74*vec2(hash(cell),hash(cell+.34))-q;
      float d=dot(v,v);f2=min(f2,max(f1,d));f1=min(f1,d);
    }
    float crack=g((f2-f1)*39.)*(1.-smoothstep(28.,90.,t));
    vec3 ice=vec3(.35,.64,.87)*(.33+.58*field.r+.32*crack)*(.97-.69*night);
    sheen=sheen*(1.-.33*freeze)+ice*.68*freeze;
    if(shot==9||shot==10){
      float sector=(floor(a/(pi/3.))+.5)*(pi/3.);
      vec2 foot=p-4.*vec2(sin(sector),cos(sector));
      float rim=length(foot)-.79+.043*(noiseAt(p*8.)-.5);
      float light=fronts(r);
      float seams=crack*(.2+.8*field.g);
      float contact=g(rim*7.)*(.23+.77*noiseAt(p*13.));
      sheen*=1.-.49*g(rim*4.);
      sheen+=mix(honey,mint,night)*scale*cold*
        ((.10+.46*light)*contact+(.035+.48*echo)*seams+.075*light*field.g);
    }
  }
  dark=mix(.87-.23*scale,.92,focusEcho());
 }else if(wet){direction.y=-direction.y;}
 vec3 c;
 if(obj.a!=0.){
  c=obj.rgb;
  vec2 d=1./vec2(textureSize(matter,0));
  float edge=0.;
  for(int j=0;j<4;j++){
    vec2 u=j==0?vec2(1,0):j==1?vec2(0,1):j==2?vec2(-1,0):vec2(0,-1);
    float z=abs(textureLod(matter,st+u*d*1.24,0.).a);
    edge=max(edge,smoothstep(.09,.27,abs(z-abs(obj.a))/max(1.,abs(obj.a))));
  }
  c=mix(c,vec3(.032,.019,.064),edge*.84*(1.-smoothstep(.78,1.21,max(c.x,c.y))));
 }else c=vault(direction,wet);
 if(wet&&obj.a<=0.)c=c*dark*(1.-.48*cold)+sheen+vec3(.037,.02,.06);
 vec3 delta=view*(source-eye);
 if(delta.z>.2&&T>2.2){
   vec2 xy=screen-pixel(source);
   float s=length(xy)*clamp(delta.z/F,12.,82.);
   if(obj.a<=0.||obj.a>delta.z-.36)c+=bulb*(.54*g(s*1.1)+.16*g(s*.45)+.38*g(xy.y*1250.)*g(s*.37))*(focusEcho()>.5?.32:(.3+mel.y+onAir*.55))*smoothstep(2.2,3.05,T);
 }
 if(T<3.9){
   vec3 galaxy=textureLod(old,uv,0.).rgb;
   float rise=smoothstep(.04,2.64,T);
   float edge=g((length((turn(.693)*(screen-vec2(-.551,.24)))/vec2(.441,.1086))-1.)*35.);
   c=mix(galaxy,c,rise)+honey*edge*.63*sin(pi*rise);
 }
 if(T>=1.6666&&T<3.82){
   float dt=T-1.66667;
   vec2 d=screen-pixel(source);
   float r=length(d);
   float dr=r-.009-dt*.192;
   float w=1.-smoothstep(.33,1.94,dt);
   float lens=(g(dr*88.)-.76*g((dr-.014)*78.))*w;
   vec2 du=normalize(d+1e-6)*lens*.008;
   vec4 sampleD=textureLod(matter,uv+du*vec2(1.,1.7778),0.);vec3 refr=sampleD.a==0.?c:sampleD.rgb;
   c=mix(c,refr,abs(lens)*.41);
   c+=mix(honey,mint,.58)*w*(.29*g(dr*188.)+.105*g(dr*43.)+.11*g((dr+.05)*176.));
   c+=honey*(2.9*g(r*73.)+.58*g(r*20.)+.53*g(d.y*820.)*g(d.x*10.))*exp(-dt*5.);
 }
 if(wet&&obj.a<=0.){
   float deep=smoothstep(.06,.65,-ray.y);
   float amount=smoothstep(21.,73.,T)*(.39+.48*smoothstep(156.,173.,T))*(1.-smoothstep(259.,294.,T))*deep*(1.-.91*cold);
   float reach=length(eye.xz+ray.xz*eye.y/max(-ray.y,.01));
   amount*=1.-smoothstep(50.,128.,reach);
   float match=shot==20?smoothstep(174.6,175.,T):0.;
   if(amount>.001||match>.0){
     float r=length(eye.xz+ray.xz*eye.y/max(-ray.y,.01));
     vec3 bed=bottom(eye,ray,(1.-smoothstep(172.9,173.77,T))*(sin(2.4*r-2.*T)+.76*sin(r*6.8+T)),clamp(log2(eye.y/max(-ray.y,.01)/50.),0.,4.));
     c=mix(c,bed,mix(amount*(obj.a>0.?0.:obj.a<0.?.19:.85),1.,match));
   }
 }
 if(shot==20&&T<169.125&&wet&&obj.a<=0.){
   vec2 hit=eye.xz+ray.xz*eye.y/max(.01,-ray.y)-vec2(16.,0.);
   for(int i=0;i<3;i++){
    float age=T-(i==0?165.04:i==1?165.91:166.43);
    if(age>=0.) {
      float d=length(hit)-age*3.8;
      c+=mix(honey,mint,float(i)*.5)*(.72*g(d*13.)+.16*g(d*3.2))*exp(-.87*age)*(1.-smoothstep(168.5,169.125,T));
    }
   }
 }
 // Snow in the depth of the frame, occluded by the station and grazing water
 if(cold>.025&&T<227.){
   float limit=obj.a>0.?obj.a:700.;
   if(ray.y<0.)limit=min(limit,eye.y/(-ray.y));
   for(int i=0;i<3;i++){
     float layer=6.+float(i)*9.;
     if(limit<layer)continue;
     vec3 world=eye+ray*layer;
     vec2 drift=vec2(.88*T+.29*sin(.9*T),2.16*T);
     vec2 coord=vec2(world.x*.82+world.z*.57,world.y)+drift;
     vec2 cell=floor(coord);
     if(hash(cell)<.77)continue;
     vec2 delta=fract(coord)-.2-.6*vec2(hash(cell+2.),hash(cell+3.));
     float flake=g(length(vec2(delta.x-.31*delta.y,delta.y*.62))*42.);
     c=mix(c,vec3(.84,.92,1.),cold*(.42-.16*night)*flake*smoothstep(layer,layer+1.,limit));
   }
 }
 if(shot==29&&wet&&obj.a<=0.){
   float r=length(eye.xz-ray.xz*eye.y/min(ray.y,-.01));
   float pulse=r-(T-252.)*14.;
   c+=mint*(.65*g(pulse*.69)+.23*g(pulse*.31)+.45*g((pulse+5.)*1.13))*(1.-smoothstep(14.,45.,r));
 }
 if(shot==32&&T>=274.36){
   vec2 a=screen-pixel(source);
   if(wet)a=screen-pixel(source*vec3(1,-1,1))+(st-uv)*1.5;
   float h=wet?-a.y:a.y;
   // Only the directional strands start at this height. The halo is radial.
   float flare=max(max(max(riff.x,riff.y),max(riff.z,riff.w)),max(riffTail.x,riffTail.y));
   float visibility=obj.a<=0.?1.:smoothstep(delta.z-.48,delta.z-.04,obj.a);
   c+=honey*g(length(a)*24.)*flare*visibility;
   if(h>-.018&&obj.a<=.0){
     for(int i=0;i<6;i++){
       float k=float(i)/5.;
       float slope=-.87+1.95*k;
       float x=a.x-h*(slope+.26*sin(6.*h-.92*T+2.*k))-.43*h*h;
       float hot=strum(i);
       float dist=x/(.004+.014*h);
       float band=g(dist)+.21*g(.23*dist);
       float fine=.52+.48*noiseAt(vec2(h*16.-T*3.,k*18.));
       c+=mix(honey,vec3(.14,.86,1.),k)*(.037+1.84*hot)*band*fine*smoothstep(-.018,.06,h)*(1.-smoothstep(.44,.99,h))*(wet?.57:1.);
     }
   }
 }
 if(shot>=33){
   vec3 aim=vec3(-31.,0.,68.);
   float deep=.81*smoothstep(302.,320.,T);
   vec2 centre=pixel(aim);
   float mag=31.*F/length(eye-aim);
   vec2 field=(screen-centre)/mag;
   vec2 ripple=(st-uv)*vec2(1.9,1.3)+vec2(.002,.0045)*sin(vec2(151.,202.)*field.y+sin(34.*field.x+T)+T*2.);
   float mask=smoothstep(.001,.075,-ray.y)*(obj.a>0.?0.:1.);
   float show=mask*(1.-smoothstep(.59,1.13,length(field)));
   vec2 wetField=field+ripple*.61*(1.-deep);
   vec3 fieldLight;
   if(T<290.49)fieldLight=suns(wetField,(T-286.)/(106./24.));
   else if(T<290.85)fieldLight=collapse(wetField);
   else fieldLight=systemView(wetField);
   float crest=sin(214.*field.y+3.*sin(24.*field.x+T)+T*1.8);
   c+=vec3(.13,.36,.51)*(.1+.25*g(crest*3.))*g((length(field)-.52)*3.)*(1.-deep)*mask;
   vec3 reflected=c*.48+fieldLight*(.83+.18*sin(233.*field.y+2.*T+341.*ripple.y));
   c=mix(mix(c,reflected,show),fieldLight,deep*mask);
 }
 frag=vec4(c,1.);
}

