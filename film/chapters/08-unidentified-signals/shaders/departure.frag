#version 430
in vec2 uv;
out vec4 frag;
uniform float sec,height8;
uniform sampler2D lake8,land8,cities8,cloud8,arms8,neb8;
float h(vec2 p){vec3 q=fract(p.xyx*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float G(float x){return exp(-x*x);}
vec3 stars(vec2 p,float density,float zoom){
 vec2 u=p*density/zoom;
 vec2 cell=floor(u);
 float k=h(cell);
 vec2 d=fract(u)-.27-.46*vec2(h(cell+14.),h(cell-63.));
 float r=length(d)*10./max(1.,min(1.37,zoom*.32));
 return mix(vec3(.55,.77,1.),vec3(1.,.74,.45),h(cell+5.))*(G(r*2.)+.13*G(r*.55))*pow(k,8.)*smoothstep(.0,.51,zoom);
}
// Two staggered, rotated neighbourhoods. Evaluate the nearest four
// cells, so a lamp can approach the cell edge without being clipped.
float district23(vec2 p){
 vec2 base=floor(p-.5);
 float total=0.;
 float aa=dot(dFdx(p),dFdx(p))+dot(dFdy(p),dFdy(p));
 for(int i=0;i<4;i++){
  vec2 id=base+vec2(i&1,i>>1);
  vec2 offset=.05+.9*vec2(h(id+9.),h(id+17.));
  vec2 d=p-id-offset;
  float radius=.073+.112*h(id+36.);
  float variance=radius*radius+.18*aa;
  float bulb=exp(-dot(d,d)/variance)*radius*radius/variance;
  total+=pow(h(id),3.1)*(bulb+.095*exp(-9.*dot(d,d)));
 }
 return mix(total,.022,smoothstep(.24,1.,aa));
}
// SOURCES
vec3 tint15(int i){
 return i==0?vec3(.33,1.,.93):i%3==0?vec3(1.,.44,.14):i%3==1?vec3(.1,.75,1.):vec3(1.,.19,.39);
}
vec3 chorus(vec2 q,float scale){
 vec3 sum=vec3(0.);
 for(int i=0;i<54;i++){
   int j=peer[i];
   float seed=h(vec2(i,4));
   float start=i==0?1.65:(i%2==0?1.8083:1.925)+1.68*length(sources[i]-sources[0])+.69*seed;
   // Continue the final riff in silence. sec is relative to 235 s.
   float beat=60./146.;
   float origin=219.933-235.;
   start=origin+ceil((start-origin)*3./beat)*beat/3.;
   float age=sec-start;
   if(age<=0.&&i!=27&&i!=13&&i!=6&&i!=36)continue;
   vec2 a=(sources[i]-sources[0])*scale;
   vec2 ab=(sources[j]-sources[i])*scale;
   if(i==5)a+=vec2(-.052,-.104)*scale;
   if(i==14)a+=vec2(.110,-.044)*scale;
   bool eye=i==27||i==13;
   bool lip=i==6||i==36;
   float side=(i==27||i==6)?-1.:1.;
   if(eye){
     a=(vec2(side*.0576,.012)-sources[0])*scale;
     ab=vec2(0.,.141)*scale;
   }
   if(lip){
     a=(vec2(side*.069,-.084)-sources[0])*scale;
     ab=vec2(-side*.138,0.)*scale;
   }
   float len=length(ab);
   vec2 d=q-a;
   if(dot(d,d)>(len+.044)*(len+.044))continue;
   float dur=beat*max(3.,round((.44+2.05*length(sources[j]-sources[i]))*3./beat))/3.;
   float clock=mod(age,beat*(2.*dur<beat*3.5?4.:(2.*dur<beat*5.5?6.:8.)));
   float request=clock/dur;
   float answer=(clock-dur-beat/3.)/dur;
   float step17=fract((sec-origin)/beat);
   float pulse17=exp(-step17*6.);
   request-=.036*sin(6.2831853*step17)*smoothstep(.0,.14,request)*(1.-smoothstep(.86,1.,request));
   answer-=.036*sin(6.2831853*step17)*smoothstep(.0,.14,answer)*(1.-smoothstep(.86,1.,answer));
   vec3 first=tint15(i),second=tint15(j);
   float send=G(request*5.)+G((answer-1.)*5.);
   float receive=G((request-1.)*5.)+G(answer*5.);
   float orbitClock=(sec-2.00)/beat;
   if(eye||lip){
     send=0.;receive=0.;
     if(eye)first=tint15(i==27?3:1);
   }
   float r=length(d),s=length(d-ab);
   float ramp=smoothstep(0.,.13,age);
   if(eye||lip){
     if(orbitClock<0.)continue;
     ramp=smoothstep(0.,2.10,orbitClock);
   }
   if(!eye&&!lip)sum+=first*(.21+send)*ramp*(G(r*85.)*.52+G(r*260.)*1.31);
   sum+=second*receive*(G(s*85.)*.51+G(s*260.)*1.4);
   vec2 axis=ab/len;
   float u=dot(d,axis)/len;
   if(eye){
     // Screen-space Y points up, so the left orbit runs clockwise.
     u=fract(side*atan(d.y/.031,d.x/.022)/6.2831853+.15);
   }else if(u<=0.||u>=1.)continue;
   float bow=dot(vec2(-axis.y,axis.x),d)-len*(seed-.5)*.49*sin(3.14159*u);
   float curve=bow+.019*len*sin(u*9.+seed*4.)*sin(3.14159*u);
   float f=request-u,g=answer-1.+u;
   if(eye){
     curve=(length(d/vec2(.022,.031))-scale)*.018;
     float phase=orbitClock/2.5-.017*sin(6.2831853*orbitClock);
     f=fract(phase-u+.16)-.16;
     g=-4.;
   }
   if(lip){
     float a1=2.*u-1.;
     float t2=a1*a1;
     curve=d.y+.029*scale*(1.-t2)*(.99+.41*t2);
     float leg=orbitClock/2.5-.015*sin(6.2831853*orbitClock);
     f=mod(leg-(i==36?1.:0.)-u+.12,2.)-.12;
     if(i==36&&leg<.88)continue;
     g=-4.;
   }
   float x=G(f*(f>0.?2.24:20.)),y=G(g*(g>0.?2.24:20.));
   float split=.028*len*sin(3.14159*u);
   if(eye||lip){
     float cycle=eye?1.:2.;
     float rate=eye?1.14:1.03;
     float elapsed=orbitClock/2.5;
     float prior=f+cycle;
     x=G(f*(f>0.?rate:20.))*smoothstep(-.09,.04,elapsed-f);
     x+=G(prior*rate)*smoothstep(-.09,.04,elapsed-prior);
   }
   if(eye)split=0.;
   float line=(1.07*G(curve*731.)+.31*G(curve*213.))*(.82+.58*pulse17);
   sum+=ramp*(first*(line*x+.38*G((curve+split)*1100.)*x)+second*(line*y+.48*G((curve-split)*960.)*y));
   sum+=vec3(1.,.92,.85)*1.24*((eye||lip)?ramp:1.)*G(curve*377.)*(G(f*len*193.)+G(g*len*193.));
 }
 return sum;
}
void main(){
 vec2 q=(uv-.5)*vec2(1.777778,1.);
 float r=length(q);
 float zoom=exp(-4.65*smoothstep(1.13,2.82,sec)-.042*smoothstep(2.55,8.67,sec));
 vec3 bg=texture(neb8,.5+q*vec2(.5,-.66)).rgb*.19+stars(q,82.,1.)*.86+stars(q,41.,1.2)*.78;
 vec3 space=bg;
 vec2 scan=q-sources[0]*(zoom/.009)*smoothstep(2.29,4.24,sec);
 vec2 arm=sources[0]+scan*.009/zoom;
 vec3 galaxy=vec3(0.);
 for(int l=0;l<5;l++){
   float f=float(l)-2.;
   vec2 p=arm*(1.+f*.014)+vec2(.0,.004*f);
   vec3 w=texture(arms8,vec2(.75,.25)+vec2(1.,-1.)*clamp(p,-.493,.493)*.5).rgb;
   galaxy+=w*(1.-smoothstep(.36,.49,length(p)))*(.39-.125*abs(f));
 }
 space+=galaxy*smoothstep(1.43,2.26,sec)*(.4+.31*smoothstep(2.14,2.68,sec));
 space+=stars(q,32.,zoom*3.2)*.94+stars(q,56.,zoom*11.)*.48;
 // Bring the limb into the cloudy passage; give the globe more time
 // to fall away. The galaxy clock stays on the final musical phrase.
 float travel=smoothstep(-1.85,1.66,sec);
 float dist=1.00001+exp(-9.4+16.7*travel);
 vec3 ray=normalize(vec3(q,-1.17));
 float b=-dist*ray.z;
 float miss=dist*length(ray.xy);
 vec3 c=space;
 vec3 light=normalize(vec3(.84,.43,-.34));
 float lit=clamp(.54+.5*dot(normalize(q+.00001),light.xy),.0,1.);
 vec3 blue=vec3(.16,.61,1.);
 if(miss<1.){
   vec3 n=normalize(vec3(0,0,dist)+ray*(b-sqrt(1.-miss*miss)));
   float cosV=max(0.,dot(n,-ray));
   float s=dot(light,n);
   float shade=smoothstep(-.14,.35,s);
   float a=.827;
   vec3 world=vec3(n.x,n.y*cos(a)+n.z*sin(a),n.z*cos(a)-n.y*sin(a));
   vec2 loc=vec2(.551+atan(world.x,world.z)/6.283185,.5-asin(clamp(world.y,-1.,1.))/3.141593);
   vec3 land=texture(land8,loc).rgb;
   vec3 city=texture(cities8,loc).rgb;
   float closeView=1.-smoothstep(.012,.21,dist-1.);
   if(closeView>0.){
    // Track the surface in a local longitude/latitude frame.
    vec2 localUV=loc-vec2(.551,.237);
    vec2 parcel=localUV*vec2(52680.,43900.);
    vec2 bend=textureLod(cloud8,loc*31.,1.).rg;
    vec2 px=1./vec2(textureSize(cities8,0));
    vec2 street=vec2(textureLod(cloud8,loc*4.63,2.).r,textureLod(cloud8,loc*5.41+.41,2.).r)-.37;
    float dissolve=1.-smoothstep(.012,.106,dist-1.);
    vec2 samplePos=loc+px*(street*.87+.18*(bend-.5))*dissolve;
    city=mix(city,textureLod(cities8,samplePos,.66).rgb,dissolve);
    vec2 grid=mat2(.8,.6,-.6,.8)*parcel+3.*bend;
    float lights=district23(grid)+.74*district23(mat2(.28,-1.47,1.47,.28)*grid+16.);
    float density=smoothstep(.025,.38,city.r);
    city*=mix(1.,.185+1.69*lights,closeView);
    city+=vec3(1.,.62,.18)*.34*closeView*lights*density;
   }
   float cloud=texture(cloud8,loc).r;
   c=land*(vec3(.035,.103,.18)+1.21*shade)+city*vec3(.94,.82,.64)*(1.-shade);
   c=mix(c,vec3(.16,.25,.41)+.83*shade,cloud*.88);
   c+=blue*(.19+.95*lit)*pow(1.-cosV,2.7);
   c+=blue*.37*shade;
   float radio=smoothstep(-1.21,-.74,sec)*(1.-smoothstep(.21,.88,sec));
   c+=radio*(vec3(.17,.43,.75)*(.13+cloud*.53)+vec3(1.,.53,.19)*(.84*G(r*118.)+.21*G(r*26.)));
 }
 c+=blue*lit*(.73*G((miss-1.)*43.)+.31*G((miss-1.)*6.))*smoothstep(-.38,.08,sec);
 float spark=G((sec-1.65)*4.)+.34*G((sec-2.14)*6.)+.27*G((sec-2.72)*5.);
 c+=vec3(.57,.94,1.)*(G(length(scan)*102.)+spark*(.41*G(q.x*14.)*G(q.y*620.)+.35*G(r*25.)))*smoothstep(.62,1.19,sec);
 if(sec>1.65)c+=chorus(scan,zoom/.009);
 // Lake is still rendered by the original moving camera. Limit its
 // footprint in world units as the surrounding terrain enters the frustum.
 if(sec<-.17){
   vec2 xy=q*height8;
   // A broken cloud bank travels diagonally across the line of sight.
   vec2 drift=vec2(.089,-.04)*(sec+1.66);
   vec2 landUV=.5+.001*xy;
   float rag=textureLod(cloud8,landUV+drift,1.3).r;
   float outside=smoothstep(-1.73,-1.23,sec+.14*rag+.093*q.x-.066*q.y);
   vec3 obs=texture(lake8,uv).rgb;
   vec3 ridge=texture(land8,vec2(.551,.237)+xy*.0000035).rgb;
   float texture8=texture(cloud8,vec2(.31,.63)+xy*.00014).r;
   vec3 valley=ridge*vec3(.15,.22,.38)+vec3(.05,.14,.24)*texture8;
   vec2 town=mat2(.8,.6,-.6,.8)*xy*.083;
   town+=3.2*textureLod(land8,vec2(.551,.237)+xy*.00002,1.).rg;
   float lamps=district23(town)+.63*district23(mat2(.55,-1.5,1.5,.55)*town+24.);
   valley+=vec3(.95,.61,.17)*lamps*texture8*.81;
   vec3 local=mix(obs,valley,outside);
   for(int i=0;i<3;i++){
     float k=float(i);
     vec2 coord=q*max(2.,height8-16.-k*26.);
     vec2 rot=mat2(.85,-.526,.526,.85)*coord;
     vec2 a=rot*vec2(.0015,.0018)/(1.+.53*k+.0021*height8)+vec2(.29,.43)+drift+k*vec2(.241,.042);
     a+=.006*textureLod(neb8,.28+rot*.0006,2.1).rg;
     float cloud=textureLod(cloud8,a,1.8).r;
     float shade=textureLod(cloud8,a+vec2(.007,.006),2.7).r;
     float veil=textureLod(neb8,a*.47+.19,1.9).b;
     float density=smoothstep(.035,.91,cloud+.52*veil);
     float pass=smoothstep(-1.89+.137*k,-1.57+.137*k,sec)*(1.-smoothstep(-1.26,-.52,sec));
     vec3 scatter=vec3(.117,.178,.308)*(.29+.89*cloud+.43*veil+.29*(cloud-shade));
     local=mix(local,scatter,pass*(.15+.82*density));
   }
   float radius=length(xy);
   local+=vec3(.51,.76,1.)*G(radius/9.)*smoothstep(-1.24,-.94,sec);
   float coverage=smoothstep(-1.28,-.52,sec+.066*rag);
   c=mix(local,c,coverage);
 }
 frag=vec4(c,1.);
}
