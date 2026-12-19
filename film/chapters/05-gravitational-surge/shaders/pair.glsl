// A continuous apparent silhouette. The neck widens as the two radii approach.
float neck(vec2 p,vec2 a,vec2 b,float ra,float rb,float k){
 float x=length(p-a)-ra,y=length(p-b)-rb;
 float h=clamp(.5+.5*(y-x)/k,0.,1.);
 return mix(y,x,h)-k*h*(1.-h);
}
vec3 debris(vec2 p,float t){
 vec3 s=vec3(0.);
 float r=length(p);
 for(int j=0;j<6;j++){
  float layer=float(j);
  vec2 v=turn(.23*layer+.46*(1.-exp(-3.*t)))*p;
  v.y*=1.+.2*layer;
  float a=atan(v.y,v.x);
  float lane=(a/TAU+.5)*(88.+17.*layer);
  vec2 k=vec2(floor(lane),layer);
  float id=hash(k),h=hash(k+7.);
  float life=t-.21*h;
  float radius=.158+.091*id+(.15+.65*h)*(1.-exp(-1.6*max(0.,life)));
  float y=length(v)-radius;
  float x=fract(lane)-.2-.6*hash(k+99.);
  float core=g(x*14.)*g(y*(81.+112.*t));
  float trail=g(x*9.)*g(y*42.)*.34;
  s+=mix(vec3(1.,.37,.074),vec3(.62,.89,1.),id*id)*(core+trail)*smoothstep(.01,.081,life)*exp(-max(life-.27,0.)*(1.+id*2.));
 }
 return s*1.85*smoothstep(.129,.18,r);
}

void main(){
 float t=clock,u=phase;
 bool coalesce=shot==8;
 // Local frame 4840 = frame 384 of the last-orbit excerpt. Keep audio
 // uniforms and shot boundaries on the original clock.
 if(coalesce)t+=(16./24.)*smoothstep(193.,200.5,clock)*(1.-smoothstep(203.,207.65,clock));
 float postMerge=smoothstep(201.95,202.44,t);
 float dt=t-202.32;
 if(coalesce)postMerge=smoothstep(-.08,.49,dt);
 float ringTime=max(dt,0.);
 float energy=smoothstep(148.37,149.45,t)*(1.-smoothstep(187.,191.,t));
 float x=clamp((t-191.)/11.32,0.,1.);
 float merge=1.-pow(max(1.-x,.00001),.25);
 float after=max(0.,t-202.34);
 float az=3.155+.258*(1.-smoothstep(23.,30.,t))+.31*(t-23.)+.0011*(t-23.)*(t-23.)+1.8*x*x+1.56*pow(x,6.)+energy*.48*sin(3.14159*u);
 // Accelerating plunge with a finite terminal angular velocity.
 if(coalesce)az+=1.67*pow(smoothstep(-3.4,.54,dt),3.)+1.54*smoothstep(-.81,.45,dt);
 vec3 axis=vec3(cos(az),(.55+.29*smoothstep(23.,31.,t))*sin(az),(.835-.035*smoothstep(23.,29.,t))*sin(az));
 axis.xy=turn(-.23)*axis.xy;
 float sep=(1.-merge)*(1.-smoothstep(201.81,202.41,t));
 if(coalesce){
    float inspiral=pow(max(.00001,-dt/11.32),.25);
    sep=mix(inspiral,.52*(1.-smoothstep(-.53,.57,dt)),smoothstep(-1.1,-.71,dt));
    merge=1.-sep;
 }
 vec3 A=-.252*axis*sep,B=.301*axis*sep;
 vec2 a=A.xy/(1.+A.z),b=B.xy/(1.+B.z);
 float ra=mix(.078/(1.+A.z),.125,postMerge)*(1.+.042*drums.x);
 float rb=mix(.061/(1.+B.z)*(1.+.042*drums.y),.125,postMerge);
 vec2 plane=(uv-.5)*vec2(2.,1.125);
 float wave=coalesce?burst(dt-.24,length(plane)):burst(t-202.32,length(uv-.5)*2.);
 vec2 screen=(uv-.5)*vec2(2.,1.125);
 float impact=burst(t-148.37,length(screen));
 screen+=impact*vec2(.104*screen.x,-.11*screen.y);
 float bank=energy*(.38*sin(u*3.14159)+.24*u)*(mode==1?-1.:1.);
 vec2 p=turn(bank+roll+.18*(u-.5)*smoothstep(23.,27.,t))*tides(screen,coalesce?dt-.24:t-202.32)/zoom;
 // Compress the last turn; release on the existing musical accent.
 float drawIn=smoothstep(-.48,-.065,dt)*(1.-smoothstep(-.06,.018,dt));
 float strike=smoothstep(-.035,.01,dt)*exp(-4.6*ringTime);
 if(coalesce){
   float radius=length(screen);
   float edge=radius-(.16+1.68*ringTime);
   float displacement=.073*strike-.036*drawIn+.052*g(edge*10.)*smoothstep(0.,.085,dt)*exp(-2.2*ringTime);
   p*=1.-displacement;
 }
 p*=1.-energy*(.036*drums.x+.021*drums.y+.085*sin(u*3.14159));
 if(shot==7){
  bool left=mode!=1;
  p+=(left?a:b)+vec2((u-.5)*.17,.035*sin(u*4.));
 }
 if(shot==9){
  p+=vec2(.11*cos(3.*u),.04*sin(5.*u));
 }
 spin=.39*sin(t*.41)*smoothstep(23.,30.,t)+.045*drums.w*smoothstep(23.,26.,t);
 incline=(.16+.13*cos(.18*t))*smoothstep(23.,34.,t);
 textureGain=.76*smoothstep(23.,29.,t);
 float fused=shot==8?smoothstep(-.32,.13,dt):0.;
 float th=atan(p.y,p.x);
 float pulse=.117*sin(16.*ringTime)*exp(-2.73*ringTime);
 float distort=1.+pulse*cos(2.*th-4.*ringTime);
 float k=.004+.09*smoothstep(201.81,202.25,t)*(1.-postMerge);
 if(coalesce){
   k=.002+.082*smoothstep(-.24,.14,dt)*(1.-postMerge);
   float phaseAngle=az-.23;
   float strain=.123*cos(15.*ringTime)*exp(-2.65*ringTime)*smoothstep(-.02,.17,dt);
   distort=1.-strain*cos(2.*(th-phaseAngle)-5.*ringTime);
 }
 float sd=neck(p,a,b,ra,rb,k)+.125*(distort-1.);
 if(coalesce){
   // Keep the two lobes at their own radii until a common shadow closes.
   float blend=smoothstep(.055,.48,dt);
   sd=mix(sd,length(p)-.125*mix(1.,1.+.042*drums.x,blend)+.125*(distort-1.),blend);
 }
 vec2 bend=skyBend(p-a,ra)+skyBend(p-b,rb)*(1.-postMerge);
 bend=mix(bend,skyBend(p,.125/distort),postMerge);
 vec2 q=p-bend+vec2(.004*(T-300.),.02);
 vec3 f=textureLod(gas,.52+.24*turn(-.61)*q,1.).rgb;
 vec3 c=.012+f*f*vec3(.64,.39,.8);
 c+=vec3(.79,.9,1.12)*starImages(q*57.,vec2(.02));
 float live=smoothstep(23.,28.,t);
 c=mix(c,heavens(q,.62),live*.47);
 vec3 hot=vec3(1.,.38,.085),cool=vec3(.18,.63,1.);
 if(t<202.32&&length(a-b)>.01){
   c+=streamLight(p,a,b,T,(.22+live*(.42+.55*drums.w))*(1.-merge)*(coalesce?1.-smoothstep(-.95,-.25,dt):1.));
 }
 // Last orbit and plunge: follow the instantaneous line of centres.
 float tide=0.;
 if(shot==8||(shot==1&&mode==5)){
   tide=(.48+.52*smoothstep(191.,202.3,t))*smoothstep(185.68,186.5,t)*(1.-smoothstep(-.25,.095,dt));
   vec2 axisAB=b-a;
   vec2 normalAB=vec2(-axisAB.y,axisAB.x);
   float span2=max(.0001,dot(axisAB,axisAB));
   vec2 lane=vec2(dot(p-a,axisAB),dot(p-a,normalAB))/span2;
   if(tide>0.&&lane.x>.08&&lane.x<.92){
     for(int side=0;side<2;side++){
       vec2 pos=side==0?lane:vec2(1.,0.)-lane;
       float along=pos.x;
       float rotation=side==0?1.:-1.;
       float shear=2.*az-6.*along+.89*rotation;
       float arch=.135*sin(3.14159*along)+.112*sin(6.28318*along+.48*sin(az))+.037*sin(shear);
       arch+=.017*sin(3.*shear)*sin(3.14159*along);
       float width=.031+.105*abs(along-.57);
       float crossFlow=(pos.y-arch)/width;
       vec3 gasFlow=flowAt(vec2(along*1.42-t*.57,.19*crossFlow+.11*t),.91);
       float streak=pow(.5+.5*cos(crossFlow*10.+gasFlow.g*6.+along*6.),4.);
       float knot=g(6.*sin(8.*along-4.21*t+rotation+.3*gasFlow.r));
       streak+=1.35*knot*gasFlow.b;
       float filament=g(crossFlow*.64)*(1.-smoothstep(1.85,2.8,abs(crossFlow)))*(.21+streak+gasFlow.g)*(.21+gasFlow.r);
       float ends=smoothstep(.09,.27,along)*(1.-smoothstep(.73,.91,along));
       c+=mix(side==0?hot:cool,vec3(1.,.83,.60),.31)*filament*ends*tide*1.72;
     }
   }
 }
 vec3 skyOnly=c;
 for(int j=0;j<2;j++){
  bool red=(t>198.?false:A.z>B.z)==(j==0);
  if(fused>=1.||(!red&&t>=202.34))continue;
  vec2 d=p-(red?a:b);
  float radius=red?ra:rb;
  float R=length(d)/radius;
  vec3 tint=red?mix(hot,vec3(1.,.72,.38),postMerge):mix(cool,hot,merge);
  if(mode==1&&shot==9)tint=mix(tint,vec3(.19,.48,.91),u);
  float tr=1.;
  vec2 warped=d;
  float baseSpin=spin,baseIncline=incline;
  if(tide>0.){
    vec2 other=red?b-a:a-b;
    vec2 dir=normalize(other);
    vec2 tangent=vec2(-dir.y,dir.x);
    float outer=smoothstep(1.065,2.84,R);
    float side=red?-1.:1.;
    float lag=az*2.-side*.91;
    // Let the outer plane precess behind the line of centres.
    spin+=tide*(.36*sin(lag)+.14*side*cos(az));
    incline+=tide*(.146*cos(lag-.53)+.058*side);
    float theta=atan(dot(d,tangent),dot(d,dir));
    float facing=dot(d,dir)/max(.00001,length(d));
    float force=tide*(red?.87:1.)*(.86+.18*cos(az*2.));
    float elongation=force*outer*(.14+.23*smoothstep(-.42,.9,facing));
    float transverse=dot(d,tangent);
    float axial=dot(d,dir);
    warped=dir*(axial*(1.-elongation))+tangent*(transverse*(1.+.27*force*outer));
    warped=turn(force*outer*(.35*facing+.21*sin(2.*az)))*warped;
    warped-=tangent*radius*force*outer*.46*smoothstep(.0,.96,facing);
    float wake=theta+.85*log(max(R,1.))-.65*sin(lag);
    float bulge=sin(wake*2.)+.39*cos(wake*3.+az);
    warped=turn(outer*force*.19*bulge)*warped;
    warped*=1.+outer*force*(.095*bulge+.081*cos(lag-wake));
    float strain=force*outer*max(facing,0.);
    tint=mix(tint,vec3(1.,.76,.45),.4*strain);
  }
  vec3 disk=accretion(warped,radius,red?-1.:1.,tint,tr);
  spin=baseSpin;incline=baseIncline;
  float fade=red?1.:1.-postMerge;
  float heat=1.+.2*(red?drums.x:drums.y)+.14*drums.w;
  if(shot==9&&mode==1)heat*=1.-.93*smoothstep(.05,1.,u);
  if(tide>0.)fade*=mix(1.,smoothstep(.98,1.23,length(p-(red?b:a))/(red?rb:ra)),smoothstep(0.,.35,tide));
  c=mix(c,c*tr+disk*heat,fade);
  if(R>1.)c+=tint*.026*g((R-1.6)*1.5)*fade;
 }
 if(fused>0.){
  float tr=1.;
  vec2 direction=normalize(p+vec2(1.e-7));
  float phi=atan(axis.y,axis.x);
  float fold=smoothstep(-.65,.06,dt)*(1.-smoothstep(.04,.87,dt));
  float swirl=.46*fold*g((length(p)-.2)*5.);
  vec2 shaped=turn(swirl)*direction*max(.0001,.125+sd);
  vec3 disk=accretion(shaped,.125,-1.,vec3(1.,.66,.29),tr);
  float rim=g(sd*283.);
  float surge=g(dt*4.);
  vec3 joint=skyOnly*tr+disk*(1.+.16*surge+.15*drums.x);
  joint*=smoothstep(-.018,-.007,sd);
  float stream=sin(2.*(th-phi)-12.*length(p)+3.*dt);
  float matter=flowAt(.5+turn(phi+swirl)*p*1.52,.76).r;
  joint+=mix(cool,hot,.5+.5*cos(th-phi))*fold*pow(.5+.5*stream,3.)*g((length(p)-.26)*6.)*(.21+1.05*matter);

  joint+=vec3(1.,.54,.16)*(.43+surge)*rim;
  c=mix(c,joint,fused);
  c/=1.+.31*fold*max(0.,max(c.x,max(c.y,c.z))-.55);
  float pinch=smoothstep(-.46,-.15,dt)*(1.-smoothstep(.09,.64,dt));
  c*=mix(1.,smoothstep(-.003,.001,sd),pinch);
  c+=mix(cool,hot,smoothstep(-.04,.04,dot(p,a-b)))*g(sd*420.)*pinch*(.42+.4*surge);
  if(dt>0.){
    float r=length(p);
    vec2 v=turn(.51*exp(-1.9*dt)+1.62*r)*p;
    float fan=.5+.5*cos(2.*atan(v.y,v.x)-1.7);
    c+=debris(v,dt)*(.18+2.25*fan*fan)*smoothstep(.0,.04,sd);
  }
 }
 if(energy>0.){
  vec3 dust=vec3(0.);
  if(shot!=7||mode!=1)dust+=embers((p-a)*zoom,t-148.37,1.,vec3(1.,.39,.091),drums.x);
  if(shot!=7||mode==1)dust+=embers((p-b)*zoom,t-147.21,-1.,vec3(.14,.58,1.),drums.y);
  c+=dust*energy*smoothstep(.009,.069,sd)*(1.-smoothstep(.15,.79,max(c.r,c.b)));
 }
 c+=vec3(1.,.72,.43)*wave*(.12+.4*g(screen.y*17.))*smoothstep(-.002,.019,sd);
 float rimMask=smoothstep(-.003,.021,sd);
 if(coalesce){
   c*=1.-.37*drawIn;
   float r=length(screen);
   float theta=atan(screen.y,screen.x);
   float exposed=smoothstep(-.006,.004,sd);
   vec3 whiteHot=vec3(1.,.86,.64);
   float spark=strike*exp(-15.*ringTime);
   float flare=g(screen.y*54.)+.38*g(screen.y*13.);
   float focus=g((sd-.009)*16.);
   float threads=flowAt(vec2(.62*cos(theta)+.18*r,.58*sin(theta)-.08*r),1.2).r;
   float beams=pow(.5+.5*cos(2.*theta+1.18),5.)*(.21+2.1*threads);
   c+=exposed*whiteHot*(spark*(2.45*flare*g(screen.x*.95)+2.1*focus)
             +strike*exp(-7.*ringTime)*(.24+1.24*beams)*g(r*1.73));
   if(dt>0.){
     float d=r-.16-1.68*dt;
     vec3 tint=mix(vec3(.43,.76,1.),vec3(1.,.48,.16),.5+.5*cos(2.*theta+.65));
     float band=1.22*g(d*48.)+.38*g(d*13.)+.31*g((d+.066)*29.);
     float hit=band*smoothstep(0.,.062,dt)*exp(-1.9*dt);
     c+=exposed*hit*(tint*(.52+threads)+.64*min(c,vec3(1.)));
   }
 }else c+=vec3(1.,.76,.45)*g((t-202.33)*3.)*(.09+g(screen.y*26.)*.71)*g(screen.x*.85)*rimMask;
 c+=mix(cool,hot,.5+.5*screen.x)*impact*.21;
 float tidal=length(p)*zoom;
 float crest=g((tidal-abs(t-202.31)*2.43)*25.)*(coalesce?smoothstep(0.,.082,dt):1.);
 c+=mix(cool,hot,.5+.48*sin(atan(p.y,p.x)*2.))*crest*(coalesce?.09:.36)*rimMask;
 if(t>202.34){
  float theta=atan(p.y,p.x);
  float dist=length(p);
  for(int k=0;k<5;k++){
   float r=coalesce?.16+.29*after-float(k)*.102+.035*cos(2.*theta-after*5.)*exp(-after):.16+.14*after-float(k)*.076+.016*cos(2.*theta-after*4.)*exp(-after);
   c+=mix(cool,hot,.5+.5*cos(theta*2.))*g((dist-r)*(coalesce?99.:155.))*(coalesce?.22:.32)*exp(-after*.51)*smoothstep(.13,.19,dist);
  }
 }
 if(shot==9&&mode==1)c=mix(c,heavens(turn(.28)*screen*(.46/.83),.19)*.32,smoothstep(.73,.98,u));
 frag=vec4(c,1.);
}
