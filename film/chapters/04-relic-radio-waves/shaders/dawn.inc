// Continuous time across the three former cuts. Comoving density, acoustic shells,
// scattering, neutral gas, free streaming and the observed temperature field.
uniform sampler2D soundTrace;
// Trilinear lattice noise in the atom frame. Adjacent sheets share samples.
float orbitalNoise(vec3 x){
 vec3 cell=floor(x),f=fract(x);
 f=f*f*(3.-2.*f);
 vec2 uv=cell.xy+f.xy+.5+cell.z*vec2(37.,113.);
 return mix(textureLod(noiseMap,uv/512.,0.).r,
            textureLod(noiseMap,(uv+vec2(37.,113.))/512.,0.).r,f.z);
}
vec3 dawn(vec2 s){
 // The recorded words are the clock. See Narration9.tsv.
 float dt=T-4310./24.;
 float age=max(0.,dt);
 float t=age;
 float sound=smoothstep(183.,185.8,T)*(1.-smoothstep(187.,190.,T));
 float cool=.34*smoothstep(181.,187.,T)+.66*smoothstep(198.85,201.6,T);
 float retreat=smoothstep(215.3,224.9,T);
 float clear=smoothstep(216.7,222.95,T);
 
 float atlas=smoothstep(217.,223.2,T);
 vec2 origin=vec2(.047,.013);
 vec2 ray=s-origin;
 float r=length(ray);
 float pre=smoothstep(-1.3,-.03,dt);
 float spark=g(min(dt,0.)*26.)*exp(-age*4.4);
 vec3 flare=shine(ray,vec3(.75,.88,1.),.065+.4*pre+5.*spark);
 flare+=vec3(.56,.76,1.)*g(225.*ray.y)*g(ray.x*2.6)*(.065*pre+spark);
 flare+=vec3(1.,.86,.66)*spark*(.36*g(r*1.65)+1.7*g(r*5.));
 float radius=.008+.31*age+.255*(1.-exp(-5.*age));
 float scale=radius/(1.+.12*age)*(1.+.73*smoothstep(196.9,199.66,T));
 vec2 z=ray/scale;
 vec2 x=z;
 for(int k=1;k<=4;k++){
   float n=float(k);
   x+=.078/n*sin(4.9*n*x.yx+.35*t+vec2(n,1.56*n)+.7*cos(n*x*6.-t*.3));
 }
 vec3 vapor=fogAt(.48+.53*x);
 float f=cloud(.56+.83*x.yx-.017*t);
 float a=atan(ray.y,ray.x);
 float music=voice(.5+a/TAU);
 float vein=.5+.5*sin(23.*x.x+13.*x.y+6.*vapor.r+3.*f+.45*t);
 float energy=.13+1.3*vapor.b+.65*f+.45*vein*vein;
 // Three shells of plasma at different optical depths. Each density feature
 // travels with the expanding shell, its angular position changes only slowly.
 vec3 plasma=vec3(.004,.005,.016);
 float heat=0.;
 vec2 dir=ray/max(r,.0001);
 float drift=.048*age;
 float rho=r/radius;
 float fil=0.;
 for(int k=0;k<3;k++){
  float n=float(k);
  vec2 p=turn(n*2.15+drift*.14)*z*(1.+.21*n)+vec2(12.*n,7.*n);
  vec2 u=p;
  for(int j=0;j<4;j++){
   float h=exp2(float(j));
   u+=.099/h*sin(h*5.*u.yx+vec2(1.83,3.7)*n+drift+1.28*sin(h*3.3*u+drift));
  }
  vec3 tex=fogAt(.5+.46*u);
  float density=.44*tex.b+.49*tex.r+.34*noiseAt(u*16.)+.14*noiseAt(u*48.);
  float thread=g((density-.58)*17.);
  float edge=rho-.88+.092*sin(4.*a+2.*density+n*.8)+.113*n+.17*(.56-density)+.047*sin(a*11.+n+.6*tex.r);
  float limb=g(edge*(9.+3.*n));
  float fill=1.-smoothstep(-.16,.12,edge);
  heat+=(.27*density+.09*thread)*fill+limb*(.14+.36*density+.2*thread);
  fil+=limb;
 }
 float spoke=noiseAt(dir*23.)*.5+noiseAt(dir*56.)*.34+noiseAt(dir*93.)*.16;
 heat+=g(rho*3.5)*(.56+.42*spoke)*exp(-.36*age);
 heat+=1.38*pow(spoke,4.)*g((rho-.88)*3.6)*(1.-smoothstep(2.,5.,age));
 heat=mix(heat,.61*heat+.34*energy,smoothstep(3.,7.,age));
 float intensity=heat*(1.02-.36*cool)*(.95+.16*music);
 vec3 hot=mix(vec3(.075,.19,.52),vec3(1.,.63,.17),smoothstep(0.,2.55,age));
 hot=mix(hot,vec3(.82,.082,.025),cool);
 plasma+=hot*intensity+vec3(1.,.86,.59)*smoothstep(.7,1.46,intensity)*.87;
 plasma+=vec3(.27,.46,.81)*(1.-smoothstep(.12,1.95,age))*intensity;
 plasma+=vec3(.034,.057,.19)*cool*vein;
 plasma+=honey*fil*(.08+.21*music);
 plasma*=smoothstep(-.035,.047,dt);
 plasma+=flare*exp(-2.6*age);
 plasma+=honey*g(r*14.)*g((dt+.87)*1.63)*(.29*key(2)+.22*key(7)+.13*note.x);
 plasma+=ice*(.24+.61*key(2)+.41*key(7))*g(r*6.)*g(dt*1.7);
 // Interfering compression fronts in the plasma.
 plasma*=.67;
 float pressure=0.;
 for(int k=0;k<7;k++){
   float i=float(k);
   vec2 ctr=.49*vec2(cos(2.4*i),sin(4.*i));
   float dist=length(z-ctr)+.017*f+.008*vein;
   float phaseD=dist-.054*(t-3.)+.061*sin(5.*i);
   pressure+=g(phaseD*34.)*(.52+.48*cos(235.*phaseD));
 }
 plasma+=sound*(honey+.38*ice)*.39*pressure*(.66+music);
 // Opaque fog filled with ions. Widen their separation on 'expanded'.
 float fog=smoothstep(187.6,189.36,T)*(1.-smoothstep(199.,201.6,T));
 vec3 steam=mix(vec3(.21,.025,.049),vec3(1.,.56,.22),smoothstep(.12,1.22,energy));
 plasma=mix(plasma,steam*(.49+.37*f+.2*music)+honey*.12*vein,fog*.91);
 float spread=smoothstep(197.62,199.58,T);
 float chilled=smoothstep(198.95,201.64,T);
 float micro=smoothstep(199.65,201.42,T);
 vec2 target=vec2(-.09,.025);
 vec3 matter=vec3(0.);
 for(int k=0;k<3;k++){
   float n=float(k);
   float depth=1.+retreat*(3.1-1.11*n);
   vec2 grid=turn(1.9*n+.009*T)*(s-target)*(10.+10.*n)*depth/(1.+.98*spread+1.23*micro)+n*42.+.5;
   vec2 cell=floor(grid);
   float h=hash(cell+7.);
   vec2 v=fract(grid)-.31-.38*vec2(hash(cell),h);
   float capture=smoothstep(202.4+1.17*h,204.1+1.3*h,T);
   float ph=6.28*h+age*(1.3+h);
   vec2 delta=v-(1.-capture)*.22*vec2(cos(ph),sin(ph));
   float l=length(v);
   float focus=smoothstep(.12,.51,length(s-target));
   float cloudFall=exp(-l/(.051+.011*h));
   matter+=(vec3(1.,.41,.085)*(g(l*32.)+.23*g(l*9.))+
     ice*(g(length(delta)*42.)+.35*g(length(delta)*14.))*(1.-capture)+
     vec3(.19,.61,1.)*capture*(.68*cloudFall+.12*g(l*6.)))/(1.+n*.46)*mix(1.,.16+.67*focus,micro)/sqrt(depth);
 }
 float neutral=smoothstep(202.5,204.26,T);
 float freeLight=smoothstep(208.8,211.2,T);
 float zoom=(1.-.46*smoothstep(205.,211.,T))/(1.+retreat*5.);
 vec2 local=(s-target)/zoom;
 float d=length(local);
 float ph=1.7*(T-202.)+.63;
 vec2 e=turn(-.36)*vec2(cos(ph),.56*sin(ph))*(.49-.28*neutral);
 vec3 atom=shine(local*.51,vec3(1.,.36,.055),1.19)+honey*.53*g(d*9.);
 atom+=shine((local-e)*.83,ice,1.32)*smoothstep(201.45,202.08,T)*(1.-neutral);
 // A spherical envelope with slow internal motion across the line of sight.
 atom=mix(atom,shine(local*1.44,vec3(1.,.36,.055),1.06)+honey*.41*g(d*31.),neutral);
 vec2 coord=local/(.14+.86*neutral);
 float transmission=1.,front=1.;
 if(neutral>0. && T<222.5 && dot(coord,coord)<.36){
   float span=sqrt(.36-dot(coord,coord));
   float dz=2.*span/48.;
   float spin=T-203.4;
   vec3 scatter=vec3(0.);
   for(int i=0;i<48;i++){
     float z=span-(float(i)+.5)*dz;
     vec3 q=vec3(coord,z);
     float radius=length(q);
     q.xz=turn(spin*(.62-.42*radius))*q.xz;
     q.yz=turn(.32*sin(spin*.69)+.38)*q.yz;
     float warp=orbitalNoise(q*6.8+12.);
     vec3 w=q+vec3(.08,-.11,.075)*(warp-.5);
     float wisps=orbitalNoise(w*17.+9.);
     float knots=orbitalNoise(w.yzx*35.-6.);
     float strand=g((wisps+.22*knots-.59)*13.);
     float density=(.14+.42*warp+(.18+1.35*warp)*strand+.26*knots)
                  *exp(-radius*8.7)*(1.-smoothstep(.40,.60,radius));
     float absorb=1.-exp(-dz*density*5.7*neutral);
     vec3 tint=mix(vec3(.105,.21,.92),vec3(.16,.89,1.32),smoothstep(-.18,.16,z));
     tint+=vec3(.34,.45,.36)*g(radius*9.);
     scatter+=transmission*absorb*tint*(.75+.65*strand+.31*music);
     transmission*=1.-absorb;
     if(i==23)front=transmission;
   }
   atom=atom*front+scatter;
 }
 float gasFade=1.-smoothstep(216.9,223.1,T);
 plasma=plasma*mix(vec3(1.),vec3(.21,.12,.36),chilled)*gasFade+
  matter*(.64+.41*chilled+.32*music)*smoothstep(190.,192.36,T)*gasFade;
 plasma*=mix(1.,transmission,micro*(1.-smoothstep(216.,222.5,T)));
 plasma+=atom*micro*(1.-smoothstep(216.,222.5,T));
 // Paths of light straighten through neutral gas. No new explosion.
 vec3 ribbons=vec3(0.);
 for(int k=0;k<9;k++){
  float n=float(k);
  float layer=1.+retreat*(1.1+.18*n);
  vec2 p=turn(.22)*s*layer;
  float y=(n-4.)*.146+.019*sin(7.*n);
  float speed=.81+.062*n;
  float head=-1.60+mod((T-208.8)*speed+n*.43,3.95);
  float trail=mod(head-p.x+1.52,3.95)-1.52;
  // Retarded time: a segment always samples the instant the head passed it.
  float lane=(n+.5)/9.;
  float row=((T-207.)*192.+.5)/3265.;
  float past=row-(trail/speed)*(192./3265.);
  float wave=textureLod(soundTrace,vec2(past,lane),0.).r;
  float z=p.y-y-.082*wave;
  float path=g(z*196.)+.31*g(z*57.);
  float ramp=smoothstep(-.012,.026,trail)*exp(-max(0.,trail)*1.88)*(1.-smoothstep(1.,1.46,trail));
  float headY=y+.082*textureLod(soundTrace,vec2(row,lane),0.).r;
   // The crest stays in the trail. Its accent reaches the head on the audio hit.
   float attack=smoothstep(.55,.97,textureLod(soundTrace,vec2(row-6./3265.,lane),0.).r);
   float crest=smoothstep(.57,.99,wave)*exp(-4.*max(0.,trail));
   ribbons+=mix(honey,ice,n/8.)*path*ramp*(1.16+.96*crest+key(k)*exp(-9.*abs(trail)));
   ribbons+=shine(vec2(trail,p.y-headY)*1.54,vec3(.72,.9,1.),.91+.47*attack);
 }
 plasma+=ribbons*freeLight*(1.-smoothstep(219.5,222.3,T));
 vec2 mapUV=.5+vec2(.191,.798)*s*(.31+.69*retreat)+vec2(.046,-.03)*(1.-retreat);
 vec3 real=textureLod(allSky,mapUV,.45).rgb;
 vec3 broad=textureLod(allSky,mapUV,3.4).rgb;
 vec3 cmbColor=mix(broad,real,.33+.63*atlas);
 vec3 imprint=mix(vec3(.012,.027,.081),vec3(.86,.27,.043),smoothstep(-.24,.42,cmbColor.r-cmbColor.b));
 imprint+=ice*.36*max(0.,cmbColor.b-cmbColor.r);
 plasma=plasma/(1.+.41*max(0.,max(plasma.x,max(plasma.y,plasma.z))-.63));
 plasma+=vec3(.009,.012,.033)+vec3(.56,.81,1.)*.24*spark;
 vec3 c=plasma+clear*(imprint*(.32+.48*atlas)+vapor*.09);

 c=mix(c,real*(.89+.11*music),.74*atlas);
 vec3 outLight=c;
 if(T>185.){
   float glow=smoothstep(185.,187.,T)*(1.-smoothstep(223.,228.7,T));
   for(int k=0;k<12;k++){
    float i=float(k);
    vec2 core=vec2(.59*cos(2.4*i),.32*sin(2.4*i));
    vec2 delta=s-core;
    float d=length(delta);
    float grain=.16+.77*abs(real.r-real.b)*clear+.31*vapor.b;
    outLight+=mix(ice,honey,real.r)*key(k)*glow*(grain*g(d*7.)*.58+.31*g(d*27.));
   }
 }
 return outLight;
}
