// The moon and the optically thin sheet share a depth coordinate, +z towards observer.
float lanes(float rad){
 float b=0.;
 b+=.46*smoothstep(1.23,1.63,rad)*(1.-smoothstep(2.,2.04,rad));
 b+=.56*smoothstep(2.09,2.135,rad)*(1.-smoothstep(2.32,2.37,rad));
 b+=.78*ga((rad-2.43)*102.)+.27*ga((rad-1.76)*154.);
 b+=.87*ga((rad-2.71)*52.)+.19*ga((rad-2.58)*8.)+.29*ga((rad-1.29)*66.);
 return b*(.75+.13*cos(68.*rad)+.09*sin(153.*rad)+.046*sin(245.*rad));
}
uniform sampler2D heights;
// In the rotating frame the map's texel and height units are identical.
float orbitalTime(){if(shot>=40)return t-(u-.5)*(shot==40?134.:shot==43?139.:135.)/24.+dt;return shot>=26&&shot<=29?t-((u-.5)*(shot==26||shot==28?136.:135.)/24.)+dt:t;}
vec3 lunar(vec3 n,float tilt){
 n.yz=turn(-tilt)*n.yz;
 n.xz=turn(.023*orbitalTime())*n.xz;
 return n;
}
float elev(vec3 d,vec3 w,float lod){
 return dot(w,vec3(textureLod(heights,d.yz,lod).r,
                   textureLod(heights,d.xz,lod).r,textureLod(heights,d.xy,lod).r));
}
float terrainLight(vec3 n,vec3 g,vec3 l,vec3 d,vec3 w,float h0,float lod){
 float mu=dot(n,l);
 if(mu<-.17)return 0.;
 float vis=smoothstep(-.11,.10,mu);
 if(mu<.89){
    vec3 ray=normalize(l-mu*n)/1536.;
    float horizon=-.14;
    float s=1.8;
    for(int k=0;k<11;k++){
        float ridge=elev(d+ray*s,w,max(lod,.39*float(k)-1.));
        horizon=max(horizon,(ridge-h0)*.83/s-.5*s/814.);
        s*=1.54;
    }
    vis*=smoothstep(horizon-.065,horizon+.087,mu/sqrt(1.-mu*mu));
 }
 float i=sat(dot(g,l));
 return vis*(.76*i+.24*smoothstep(.04,.285,i));
}
// Daybreak: world units are moon radii. Trace the cratered sphere and the
// thin sheet in the same frame; the camera skims the outer gap.
vec3 daybreak(vec2 p,vec3 bg){
 float f=clamp(u+6./135.,0.,1.);
 float roll=atan(source.y,source.x)-atan(.15,.37)-.126;
 vec2 xy=turn(-roll)*p;
 vec3 origin=vec3(2.23,.235-.145*f,2.80-2.52*f);
 vec3 ray=normalize(vec3(xy, -1.47));
 vec3 light=normalize(vec3(turn(-roll)*source,-1.47));
 float nearT=-dot(origin,ray);
 vec3 foot=origin+nearT*ray;
 float h=length(foot);
 float hitT=1.e4;
 float flash=pulse();
 if(nearT>0.){
    float limb=h-1.;
    float sunward=sat(.47+.53*dot(normalize(foot),light));
    if(h<1.){
       hitT=nearT-sqrt(1.-h*h);
       vec3 n=normalize(origin+hitT*ray);
       vec3 q=lunar(n,0.);
       vec3 w=pow(abs(q),vec3(5.)); w/=dot(w,vec3(1.));
       vec3 uv=.53*q+.47;
       float lod=clamp(log2(.39*hitT)+.64*h,.05,2.6);
       float e=elev(uv,w,lod);
       vec3 b=textureLod(moonMap,uv.yz,lod).rgb;
       vec3 c=textureLod(moonMap,uv.xz,lod).rgb;
       vec3 a=textureLod(moonMap,uv.xy,lod).rgb;
       vec3 v=w.z*vec3(a.gb-.5,0)+w.x*vec3(0,b.gb-.5)+w.y*vec3(c.g-.5,0,c.b-.5);
       vec3 g=normalize(q-4.26*(v-q*dot(q,v)));
       float bounce=terrainLight(q,g,lunar(normalize(vec3(.87,-.45,.23)),0.),uv,w,e,lod);
       float lit=terrainLight(q,g,lunar(light,0.),uv,w,e,lod);
       float albedo=.48+.86*smoothstep(.14,.83,dot(w,vec3(b.r,c.r,a.r)));
       bg=albedo*(vec3(.041,.038,.091)+hot*bounce*(.36+.17*beat.x)+
          mix(cold,vec3(1.),.42)*lit*(1.38+1.75*flash)+vec3(.12,.32,.63)*flash*(.33+.66*bounce));
    }
    bg+=mix(cold,vec3(1.),.42)*(.16+.84*sunward)*(.66+flash)*(.96*ga(58.*limb)+.24*ga(11.*limb));
 }
 float depth=origin.y/max(.00001,-ray.y);
 vec3 point=origin+ray*depth;
 float rad=length(point.xz);
 float footprint=clamp(fwidth(rad),.00001,.055);
 if(ray.y<0. && depth<hitT && rad<2.92){
    float mu=dot(point,light);
    float shade=mu<0.?smoothstep(.95,1.05,length(point-mu*light)):1.;
    float density=0.;
    for(int i=0;i<5;i++)density+=.2*lanes(rad+(.2*float(i)-.4)*footprint);
    vec2 dust=turn(.024*t)*point.xz;
    float grain=textureLod(moonMap,dust*vec2(.66,.87),clamp(log2(1550.*footprint),.1,5.)).r;
    float grit=textureLod(moonMap,3.2*dust,clamp(log2(5700.*footprint),.1,6.)).r;
    float ripple=.5+.5*cos(6.*atan(point.z,point.x)-2.1*t+rad*2.);
    vec3 tint=mix(hot,cold,smoothstep(1.52,2.57,rad));
    float a=sat(density*(.81+.60*grain+.52*grit));
    float gain=.58+.34*beat.x+.41*ripple*beat.y+1.63*flash+.56*exp(-4.2*f);
    bg=bg*(1.-.84*a)+tint*a*(.083+gain*shade);
    bg+=tint*.063*ga((rad-2.13)*2.7)*shade;
 }
 return bg;
}
vec3 satellite(vec2 p,vec3 bg){
 if(shot==30)return daybreak(p,bg);
 if(moon.z<.001)return bg;
 vec2 d=turn(-slope)*(p-moon.xy)/moon.z;
 vec2 toStar=turn(-slope)*(source-moon.xy)/moon.z;
 vec3 L=normalize(vec3(toStar*.76,-.85));
 float proximity=length(toStar);
 float dark=1.-smoothstep(268.,283.,t);
 float m=length(d),m2=dot(d,d);
 float z=sqrt(max(0.,1.-m2));
 float sini=max(.016,moon.w),cosi=sqrt(1.-sini*sini);
 vec3 axis=vec3(0,cosi,sini);
 float sweep=pulse();
 float limbLight=.5+.5*dot(normalize(d),normalize(toStar));
 float rise=.22+.55*beat.x+.32*beat.w;
 float occult=ga((proximity-1.)*8.);
 vec3 glow=mix(ice,hot,.28+.52*beat.y);
 vec3 flare=glow*(.19*ga((m-1.)*10.)+.56*ga((m-1.)*47.))*(.21+limbLight*limbLight*(.85+.55*rise)+occult);
 // Occultation blocks direct sight, not illumination of the far limb.
 if(shot==28){
    float arc=beamPower*pulseScale*(.18+1.45*limbLight*limbLight);
    float r=m-1.;
    flare+=arc*(vec3(.66,1.42,2.1)*ga(r*54.)+
                vec3(.12,.65,1.38)*ga(r*(r<0.?21.:8.))+
                vec3(.064,.17,.48)*ga(r*(r<0.?12.:3.8)));
 }
 if(m<1.){
    vec3 n=vec3(d,z);
    float tilt=asin(sini);
    vec3 q=lunar(n,tilt);
    vec3 w=pow(abs(q),vec3(5));w/=dot(w,vec3(1.));
    vec3 uv=.53*q+.47;
    float lod=clamp(log2(.45/moon.z)+.72*(1.-z),.1,2.55);
    vec3 a=textureLod(moonMap,uv.xy,lod).rgb,b=textureLod(moonMap,uv.yz,lod).rgb,c=textureLod(moonMap,uv.xz,lod).rgb;
    float f=dot(w,vec3(b.r,c.r,a.r));
    vec3 v=w.z*vec3(a.gb-.5,0)+w.x*vec3(0,b.gb-.5)+w.y*vec3(c.g-.5,0,c.b-.5);
    vec3 g=normalize(q-4.26*(v-q*dot(q,v)));
    float h0=elev(uv,w,lod);
    float ao=clamp(.93+.092*(h0-elev(uv,w,5.)),.35,1.);
    float lam=-dot(axis,n)/max(1.e-5,abs(dot(axis,L)))*sign(dot(axis,L));
    float shadow=lam>0.?1.-.94*lanes(length(n+lam*L)):1.;
    float day=terrainLight(q,g,lunar(L,tilt),uv,w,h0,lod)*shadow;
    // Soft reflected key from the near arc. The pulsar can be fully occulted.
    vec3 R=normalize(vec3(-.94,-.31,.19));
    float bounce=terrainLight(q,g,lunar(R,tilt),uv,w,h0,lod);
    float phase=shot==28||shot==41?.33:shot==43?.64:1.;
    float face=pow(1.-z,3.4);
    float albedo=.55+.78*smoothstep(.14,.83,f);
    vec3 fill=vec3(.049,.046,.104)*(.55+.68*z);
    vec3 reflected=mix(vec3(.49,.56,.78),hot,.25+.18*sat(-d.y));
    vec3 core=ao*albedo*(fill+reflected*bounce*(.78+.22*dark+.13*beat.x+.09*sweep))*phase;
    core+=mix(vec3(.96,.91,.86),cold,.62)*day*1.26*albedo*(.55+.45*ao);
    core+=vec3(.26,.87,1.32)*sweep*albedo*(1.31*day*(.16+.84*ao)+.68*face*limbLight*shadow);
    core+=(cold*.36+glow*.44)*face*(.12+1.6*day)*shadow;
    if(shot==28)core+=vec3(.22,.81,1.45)*beamPower*pulseScale*day*ao*albedo*2.1;
    if(shot>=41){
       for(int k=0;k<3;k++){
          vec4 hit=wavelet[k];
          if(hit.z<=0.)continue;
          vec3 ray=vec3(turn(-slope)*vec2(cos(hit.y),sin(hit.y)),0.);
          float lit=ga((1.-dot(n,ray))*5.4)*ga(hit.x*(hit.x<0.?31.:10.8))*hit.z;
          core+=mix(ice,vec3(1.,.39,.26),hit.w)*lit*ao*sat(dot(g,lunar(ray,tilt)))*.65;
       }
    }
    if(shot==20){
       // Distant, independent upper-atmosphere emission powered by the same pulse.
       vec3 scatter=normalize(vec3(turn(-slope)*vec2(-.18,-.97),.24));
       float edge=terrainLight(q,g,lunar(scatter,tilt),uv,w,h0,lod);
       core=core*.78+mix(vec3(.28,.53,1.),vec3(.73,.42,.98),sat(.5+d.x))*edge*ao*albedo*(.37+.19*beat.y+.23*sweep);
    }
    float phaseGlow=sweep*sqrt(sweep)*ao*albedo*(.53+.47*shadow);
    core+=phaseGlow*(vec3(.17,.55,1.13)*(.17+.52*bounce+.39*day+.93*face)+.31*core);
    bg=core;
 }
 bg+=flare*(.27+.73*dark);
 float rz=-d.y*cosi/sini;
 float rad=length(vec3(d,rz));
 if(rad<3.12&&(m2>1.||rz>z)){
    vec3 point=vec3(d,rz);
    float projL=dot(point,L);
    float blocked=projL<0.?1.-smoothstep(.94,1.04,length(point-projL*L)):0.;
    float a=atan(d.y/sini,d.x);
    float grain=textureLod(moonMap,vec2(rad*.47,.22*cos(a-.104*orbitalTime())+.25*sin(a-.104*orbitalTime())),1.5).r;
    float b=lanes(rad)*(.65+.77*grain);
    float hit=.5+.5*cos(5.*a-2.1*orbitalTime()+rad*2.);
    float excite=ga(sin(a-.636*orbitalTime()+.63*rad)*3.7);
    vec3 strand=mix(hot,cold,smoothstep(1.45,2.65,rad));
    float glow=(.15+.72*dark+beat.x*.48+hit*hit*beat.y*.53+sweep*1.56+excite*.53);

    if(shot==43)glow+=2.*(ga((t-287.545)*7.)*sat(.5-d.x)+ga((t-287.905)*8.)*sat(.5+d.x));
    bg=bg*(1.-.68*b)+strand*b*(.12+glow*(1.-.92*blocked));
    bg+=strand*.067*ga((rad-2.13)*1.76)*(1.-blocked);
 }
 return bg;
}
vec3 galaxy(vec2 p,vec3 bg){
 vec2 q=turn(-.29)*(p-vec2(-.19,.015));
 q.y*=2.3;
 float r=length(q),a=r>0.00001?atan(q.y,q.x):0.;
 vec2 at=turn(-1.3*log(.02+r)+t*.013)*q;
 float dust=texture(clouds,.5+at*.35).r;
 float phi=2.*a-5.*log(.06+r)+dust*1.8;
 float b=pow(.5+.5*cos(phi),4.)+.5*pow(.5+.5*cos(phi+1.43),8.);
 vec3 spir=mix(vec3(.99,.6,.285),vec3(.36,.63,1.),smoothstep(.06,.4,r))*(.25+1.36*b)*(.4+1.4*dust)*ga(1.3*r);
 // Let the arms dissolve into a rounder stellar bulge before the logo match.
 float bulge=length(q*vec2(1.,.68));
 return bg+spir*smoothstep(.018,.128,r)+vec3(1.,.72,.52)*ga(8.*r)
        +vec3(1.,.81,.58)*(.94*ga(14.*bulge)+1.62*ga(34.*bulge));
}

// Lensed views of one accretion flow. Coordinates on S1 avoid both a cut
// at the negative x axis and the singular polar derivatives of an atlas.
vec3 hotGas(float r,vec2 orbit,float speed,float blur){
   vec2 d=orbit/max(.001,length(orbit));
   vec2 v=turn(-dt*speed/(.49+.42*r)+.66*r)*d;
   vec2 w=turn(.78*dt-.51*r)*v;
   vec2 second=vec2(v.x*v.x-v.y*v.y,2.*v.x*v.y);
   float knot=sin(6.*second.x+3.*v.y+.6*r)+.53*cos(9.*w.x-4.*v.y);
   float f=r+.034*knot+.018*cos(17.*v.y+2.4*r+second.x);
   float shear=.53+.16*sin(14.*f+1.5*second.y)+.12*sin(28.*f+3.*w.x);
   shear+=(.086*sin(51.*f+3.5*w.y)+.055*cos(93.*f+6.*v.x))*(1.-blur);
   float braid=ga(3.9*sin(f*18.+v.x+sin(f*7.+w.y)))+.46*ga(2.6*sin(33.*f-2.*second.y));
   float flux=.16+.72*shear+.177*knot+.23*braid*(1.-blur);
   float heat=clamp(.76-.112*r+.42*shear+.07*knot,0.,1.);
   vec3 col=mix(vec3(.40,.019,.083),vec3(1.33,.30,.074),smoothstep(.05,.72,heat));
   col=mix(col,vec3(1.83,1.16,.54),smoothstep(.58,1.,heat));
   return col*max(.08,flux)*(.91-.42*d.x);
}
vec3 lensDisc(vec3 sky,vec2 p){
 vec2 q=turn(-discAngle())*(p-holeCentre())/horizon();
 float r=length(q);
 float x=q.x,y=q.y;
 float intensity=discPower();
 float halo=ga(.61*x);
 // The front half is projected towards us, leaving the upper shadow clear.
 float height=.176+.027*sin(2.3*u);
 vec2 plane=vec2(x,-y/height);
 float rho=length(plane);
 float sheet=smoothstep(1.24,1.68,rho)*(1.-smoothstep(2.56,5.35,rho));
 float shoulder=smoothstep(1.08,2.28,abs(x));
 float opacity=sheet*(1.-smoothstep(-.14,.26,y)*(1.-shoulder));
 vec3 front=hotGas(rho,plane,1.45,.05);
 // The receding half folds into the two images around the silhouette.
 float top=1.06*exp(-.434*x*x);
 float py=(y-top)/height;
 float rr=length(vec2(x,py));
 float band=ga((py-1.38)*.71)+.28*ga((py-2.33)*.61);
 float roof=band*exp(-.115*x*x)*smoothstep(-.125,.1,y)*(1.-.88*shoulder);
 float lower=-.998*exp(-.465*x*x);
 float backY=(y-lower)/(.086+.02*halo);
 float second=ga((backY+1.22)*.81)*exp(-.48*x*x);
 vec3 far=hotGas(rr,vec2(x,-py),1.45,.12);
 vec3 low=hotGas(length(vec2(x,backY)),vec2(x,backY),1.45,.32);
 float shadow=smoothstep(.999,1.012,r);
 vec3 col=sky*shadow*(1.-.86*sat(roof+second));
 col+=intensity*shadow*(far*roof*.84+low*second*.59);
 vec3 rim=vec3(1.28,.39,.082)*ga((r-1.026)*31.)+vec3(1.82,1.28,.7)*ga((r-1.01)*103.);
 col+=intensity*(rim*(.85-.27*x)+vec3(.41,.078,.044)*ga((r-1.05)*6.4));
 col=mix(col,front*intensity,opacity*.97);
 col+=vec3(.21,.028,.012)*ga((y+.39)*3.2)*ga(.41*x)*intensity;
 return col;
}

