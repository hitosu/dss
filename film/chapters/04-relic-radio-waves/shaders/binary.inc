const float TAU=6.2831853;
vec3 ice=vec3(.22,.73,1.),rose=vec3(1.,.19,.35),fire=vec3(1.,.46,.12),lime=vec3(.19,1.,.68);
vec3 fogAt(vec2 p){
 vec2 u=abs(fract(p*.5)*2.-1.);
 return textureLod(gas,u*.99+.005,.3).rgb;
}
float cloud(vec2 p){return dot(fogAt(p),vec3(.42,.38,.2));}
vec3 body(vec3 back,vec2 p,float radius,vec3 sunDir,vec3 hue,bool burning){
 // Ray-sphere intersection in camera coordinates
 vec3 ro=vec3(0,0,-2.8),d=normalize(vec3(p,2.8));
 float b=dot(ro,d),rr=2.8*radius/sqrt(7.84+radius*radius);
 float h=b*b-dot(ro,ro)+rr*rr;
 float r=length(p)/radius;
 float a=atan(p.y,p.x);
 float signal=voice(.5+a/TAU);
 float f=cloud(.5+.32*p/radius);
 float side=max(.0,dot(normalize(p),normalize(sunDir.xy)));
 vec3 halo=hue*(.1*g((r-1.)*3.)+.59*g((r-1.)*19.)+.92*g((r-1.)*91.))*(.09+side+signal);
 if(burning)halo+=hue*(f+.2)*(.5+signal)*g((r-1.)*(3.5+1.6*sin(13.*a)));
 if(h<=0.)return back+halo;
 vec3 n=normalize(ro+d*(-b-sqrt(h)));
 vec2 m=vec2(.5+atan(n.x,-n.z)/TAU,.5+asin(n.y)/3.14159);
 float tex=textureLod(moon,m,.6).r;
 float ndl=max(0.,dot(normalize(sunDir),n));
 vec3 rock=vec3(.012,.014,.039)+tex*(vec3(.042,.054,.104)+hue*(ndl*1.6+.34*smoothstep(.01,.06,ndl)));
 if(burning){
   vec2 flow=turn(.46+.25*sunDir.x)*n.xy;
   vec3 plasma=fogAt(.51+flow*.323+.091*n.z+vec2(.002*(T-200.),0)+.036*sin(5.*flow.yx+n.z*4.));
   plasma=.77*plasma+.23*fogAt(.47+flow.yx*.68-.034*T);
   float k=plasma.r+.39*plasma.b;
   float centre=max(.0,-n.z);
   float facing=max(.0,dot(n,normalize(vec3(sunDir.xy,-.26))));
   vec3 gran=fogAt(.5+vec2(n.x+.34*n.z,n.y)*.78+vec2(.03*T,0));
   float spots=.22+1.11*k+.43*gran.b;
   rock=(hue*spots+.48*plasma*plasma)*(.09+.86*pow(centre,1.52)+.28*facing+.28*signal);
   rock+=hue*.24*g((r-.88)*26.)*spots;
   if(shot==31){
    vec3 normal=vec3(turn(.32)*n.xy,n.z);
    float lat=normal.y+.055*sin(normal.x*4.+normal.z+T*.3)+.017*(gran.b-.5);
    float bands=.5+.5*sin(lat*31.+1.2*sin(lat*19.)+.72*plasma.r);
    vec3 cloudTone=mix(vec3(.035,.16,.46),vec3(.36,.85,1.),.21+.43*bands+.32*gran.b);
    float diffuse=max(.0,dot(n,normalize(vec3(-.86,.52,-.24))));
    rock=cloudTone*(.082+1.23*diffuse+signal*.24)+vec3(.09,.36,.65)*pow(1.-centre,3.)*(.23+side);
   }
 }
 return rock+halo*(burning?.21:.65);
}
// Same inclined orbit at the telescope, under the lake, and in open space.
// Disk crossings along a bent camera ray, in units of the shadow radius.
vec3 orbitAt(float side,float T){
 float a=.49+.315*(T-290.4167)+.0017*(T-290.4167)*(T-290.4167);
 vec3 b=vec3(cos(a),.55*sin(a),.835*sin(a));
 b.xy=turn(-.23)*b.xy;
 b*=side*(side<0.?.345:.412)*(1.-.27*smoothstep(292.,323.,T));
 return b;
}
vec3 orbitCentre(float side){return orbitAt(side,T);}

uniform sampler2D plasmaAtlas;
// Dark Matter, band6: use the same wisps and sparks in a moving orbital frame.
float exchangeWisp(vec2 st,float lod){
 vec2 folded=1.-abs(2.*fract(.5*st)-1.);
 return textureLod(plasmaAtlas,vec2(.509,.009)+.482*folded,lod).r;
}
vec3 streamLight(vec2 pt,vec2 A,vec2 B,float age,float load){
 vec2 d=B-A;
 float len=max(length(d),.0001);
 vec2 along=d/len;
 float x=dot(pt-A,along)/len;
 float y=dot(pt-A,vec2(-along.y,along.x))/len;
 if(x<=0.||x>=1.||abs(y)>.39||load<.0001)return vec3(0.);
 float w=sin(3.14159265*x);
 vec3 result=vec3(0.);
 vec3 red=vec3(1.,.43,.102),blueEnd=vec3(.146,.61,1.);
 float tau=age-286.;
 float bank=sin(tau*.38);
 float bow=w*(.044*sin(6.283*x+.76*sin(tau*.53))+.013*bank);
 float extent=.85+.15*bank;
 for(int j=0;j<10;j++){
   float k=float(j);
   float way=mod(k,2.)*2.-1.;
   float pitch=5.3*x+1.0472*k+tau*(.47+.038*k)+.31*sin(tau*.44+3.*x+k);
   bool fine=j>=6;
   if(fine)pitch=6.4*x+1.570796*(k-6.)-.37*tau+.24*sin(4.*x+k+.41*tau);
   float z=cos(pitch)*w*(fine?.64:1.)-(fine?.28:0.);
   float nearSide=.5+.5*z;
   float projected=1./(1.-.17*z);
   float u=x+.045*z*(.5-x);
   float center=bow+projected*w*extent*(fine?1.19:1.)*(.115*sin(pitch)+.023*cos(9.*u+.49*tau+k));
   float dist=(y-center)/(.21+.79*w);
   if(abs(dist)>.17)continue;
   float flow=u+way*tau*(.108+.009*k);
   float grain=exchangeWisp(vec2(flow*1.37,.53+dist*6.+k*.18),1.32-.78*nearSide);
   float twist=.004*sin(24.*flow+.87*k+4.*grain);
   float v=dist-twist;
   float core=g(v*(79.+53.*nearSide));
   float veil=.18*g(v*21.)+.24*g(v*49.);
   float accent=shot==33?strum(j%6):key((j*2+j/6)%12);
   float knot=g(sin(6.7*flow+k)*3.4);
   vec2 st=vec2(43.*flow+7.*k,v*42.);
   vec2 id=floor(st);
   vec2 off=fract(st)-.19-.62*vec2(hash(id+1.),hash(id+11.));
   float spark=(g(length(off)*10.)+.19*g(length(off)*3.))*smoothstep(.39,.97,hash(id));
   vec3 hue=mix(red,blueEnd,smoothstep(.13,.87,u+.105*sin(pitch)+.075*way));
   float heat=(fine?.79:1.36)*(.53+.88*nearSide)*(.77+.79*accent+.87*knot);
   float haze=(.37+1.53*grain)*(.12+.46*grain);
   result+=mix(hue,vec3(1.,.88,.73),.22*core*nearSide)*heat*
       ((veil+core*(.39+.42*nearSide))*haze+.91*spark*g(v*28.));
 }
 float spine=y-bow-.021*w*sin(7.*x+.42*tau);
 float gasBand=exchangeWisp(vec2(2.*x-.077*tau,.5+spine*9.),1.);
 result+=mix(red,blueEnd,smoothstep(.1,.9,x))*(.065*g(spine*12.)+.18*g(spine*81.))*(.34+gasBand);
 return result*(1.68+.92/(1.+load*load))*load*pow(max(0.,w),.52);
}
// Null orbit in Schwarzschild coordinates, u = 3 sqrt(3) M / r.
// Advance from infinity to actual disk crossings, separated by pi in azimuth.
vec2 accel(vec2 v){return vec2(v.y,v.x*(.57735026919*v.x-1.));}
// Periodically refresh the advected field to limit shear.
vec3 diskPatch(vec2 u,float r,float age,float s,float lod){
 float omega=s*.88*pow(1.55/r,1.5);
 vec2 flow=turn(omega*age+s*2.36*log(r)+.11*sin(3.*r-.75*age))*u;
 vec3 f=textureLod(gas,.5+.106*r*flow,lod).rgb;
 float spiral=cos(29.*r+4.7*f.r+4.*atan(flow.y,flow.x));
 float filament=.5+.5*cos(73.*r+spiral*1.45+f.b*6.+3.*dot(flow,vec2(.68,.73)));
 return vec3(f.r,f.b,.5+.32*spiral+.18*filament);
}
vec3 accretion(vec2 offset,float size,float s,vec3 hue,inout float visibility){
 float b=length(offset)/size;
 if(b>5.25)return vec3(0.);
 vec2 radial=offset/max(length(offset),1.e-7);
 float az=.27*s+.14*sin(.24*(T-291.)+s);
 float tilt=.245+.103*cos(.25*(T-291.)+s);
 vec3 n=normalize(vec3(-sin(az),-cos(az),tilt));
 vec3 X=vec3(cos(az),-sin(az),0.);
 vec3 Y=cross(n,X);
 float phi=atan(n.z,dot(n.xy,radial));
 vec3 U=vec3(radial*sin(phi),-cos(phi));
 vec2 v=vec2(0.,1./max(b,.001));
 vec3 c=vec3(0.);
 float trans=1.;
 for(int pass=0;pass<4;pass++){
   if(pass>=2&&abs(b-1.)>.16)break;
   float angle=pass==0?phi:3.14159265;
   int count=int(ceil(angle*(abs(b-1.)<.12?10.:6.)));
   float h=angle/float(count);
   for(int k=0;k<count;k++){
     vec2 a=accel(v),d=accel(v+.5*h*a),e=accel(v+.5*h*d);
     v+=h*(a+2.*d+2.*e+accel(v+h*e))/6.;
     if(v.x<=0.||v.x>2.598076)break;
   }
   if(v.x<=0.||v.x>2.598076)break;
   float r=1./v.x;
   if(r>1.155&&r<4.42){
     vec2 u=vec2(dot(U,X),dot(U,Y));
     float a=atan(u.y,u.x);
       float cycle=(T-290.)/6.6;
       float age=fract(cycle)*6.6-3.3;
       float lod=.94+.57*float(pass);
       vec3 f=mix(diskPatch(u,r,age,s,lod),diskPatch(u,r,fract(cycle+.5)*6.6-3.3,s,lod),
                  .5+.5*cos(TAU*cycle));
       // Project velocity along the bent ray even on the underside.
       float mu=s*dot(radial,X.xy)*b*length(n.xy);
       float beta=clamp(.43888*mu*pow(r,-1.5),-.49,.49);
       float redshift=sqrt(max(.05,1.-.57735027/r))/(1.-beta);
       float boost=clamp(pow(redshift,2.1),.22,2.12);
       float heat=(.24+.76*f.r+.46*f.g+.36*f.b)*(.36+.66*boost);
       float den=smoothstep(1.155,1.41,r)*(1.-smoothstep(1.66,4.42,r));
       float hot=g((r-1.57)*1.66);
       vec3 col=mix(hue,vec3(1.,.90,.74),clamp(.47*hot+.30*(redshift-.77),0.,.72));
       float order=pass==0?1.:pass==1?1.12:.55;
       c+=trans*col*heat*den*order*(.43+1.12*hot+.70*voice(.5+a/TAU));
       trans*=exp(-den*(1.96+.36*f.b));
   }
   U=-U;
 }
 visibility*=trans*smoothstep(.998,1.002,b);
 return c;
}
// Approximate the background separately from disk crossings.
vec2 skyBend(vec2 d,float radius){
 float b=max(length(d)/radius,.985);
 float amp=3.18/(b*b)+.24*log(1.+1./(b-.935))/pow(b,2.);
 return d*amp*(1.-smoothstep(5.1,9.,b));
}
float starImages(vec2 st,vec2 sweep){
 vec2 cell=floor(st),d=fract(st)-.5;
 vec2 dx=dFdx(st),dy=dFdy(st);
 float sigma=.052+.036*hash(cell+17.);
 vec2 v=vec2(sigma*sigma)+.15*(dx*dx+dy*dy)+.13*sweep*sweep;
 float xy=.15*(dx.x*dx.y+dy.x*dy.y)+.13*sweep.x*sweep.y;
 float det=max(1.e-9,v.x*v.y-xy*xy);
 float q=dot(d*d,v.yx)-2.*xy*d.x*d.y;
 return step(.91,hash(cell))*exp(-q/det)*sigma*sigma*inversesqrt(det);
}
vec3 systemView(vec2 p){
 vec3 A=orbitCentre(-1.),B=orbitCentre(1.);
 vec2 a=A.xy/(1.+A.z),b=B.xy/(1.+B.z);
 float ra=.078/(1.+A.z),rb=.061/(1.+B.z);
 vec2 bend=skyBend(p-a,ra)+skyBend(p-b,rb);
 vec2 sky=p-bend+vec2(.004*(T-300.),.02);
 vec3 fog=textureLod(gas,.52+.24*turn(-.61)*sky,1.).rgb;
 vec3 c=.012+fog*fog*vec3(.64,.39,.8);
 vec2 seed=sky*57.;
 vec3 pa=orbitAt(-1.,T-.014),pb=orbitAt(1.,T-.014);
 vec2 oldBend=skyBend(p-pa.xy/(1.+pa.z),.078/(1.+pa.z))+skyBend(p-pb.xy/(1.+pb.z),.061/(1.+pb.z));
 vec2 sweep=(oldBend-bend)*57.;
 c+=vec3(.79,.90,1.12)*starImages(seed,sweep/max(1.,length(sweep)*2.6));
 c+=streamLight(p,a,b,T,.34+.35*note.x);
 for(int i=0;i<2;i++){
   bool red=(A.z>B.z)==(i==0);
   float trans=1.;
   vec2 delta=p-(red?a:b);
   float scale=red?ra:rb;
   vec3 color=red?vec3(1.,.38,.085):vec3(.18,.63,1.);
   vec3 light=vec3(0.);
   if(abs(length(delta)/scale-1.)<.35){
     trans=0.;
     int samples=abs(length(delta)/scale-1.)<.026?4:2;
     float weight=1./float(samples*samples);
     for(int k=0;k<samples*samples;k++){
       float through=1.;
       vec2 sub=(vec2(k%samples,k/samples)+.5)/float(samples)-.5;
       light+=weight*accretion(delta+sub*.00042,scale,red?-1.:1.,color,through);
       trans+=weight*through;
     }
   }else light=accretion(delta,scale,red?-1.:1.,color,trans);
   c=c*trans+light;
 }
 return c;
}

vec3 collapse(vec2 p){
   vec3 c=systemView(p);
   for(int i=0;i<2;i++){
     float side=i==0?1.:-1.;
     vec3 pos=orbitCentre(side);
     vec2 q=p-pos.xy/(1.+pos.z);
     float radius=(i==0?.061:.078)/(1.+pos.z);
     float az=.27*side+.14*sin(.24*(T-291.)+side);
     vec2 v=turn(-az)*q/radius;
     float t=T-290.41667;
     float pinch=smoothstep(-.51,.02,t);
     float flare=g((t+.045)*7.8);
     float h=length(v*vec2(1.,3.2));
     float dust=cloud(.5+turn(side*t*3.)*v*.24);
     vec3 col=i==0?ice:fire;
     c+=col*flare*(.45+1.65*dust)*g((h-1.25-.95*pinch)*1.45);
     c+=mix(col,vec3(1.),.42)*flare*(.85*g(length(v)*.85)+.63*g(v.y*13.)*g(v.x*.29));
   }
   return c;
}
vec3 suns(vec2 screen,float u){
   vec3 c=vec3(.012,.016,.04)+.22*fogAt(.5+.39*screen);
   float a=-.98+1.47*u;
   vec3 sep=vec3(cos(a),sin(a)*.56,.67*sin(a));
   sep.xy=turn(-.23)*sep.xy;
   vec2 A=-.345*sep.xy/(1.-.288*sep.z);
   vec2 B=.412*sep.xy/(1.+.344*sep.z);
   B.y+=.155*(1.-smoothstep(0.,.43,u));
   float lock=smoothstep(288.65,289.86,T);
   vec3 a3=orbitCentre(-1.),b3=orbitCentre(1.);
   A=mix(A,a3.xy/(1.+a3.z),lock);
   B=mix(B,b3.xy/(1.+b3.z),lock);
   c+=streamLight(screen,A,B,T,.89+.66*note.x);
   if(T>=289.80)c=mix(c,collapse(screen),smoothstep(289.80,290.41,T));
   float pinch=smoothstep(289.82,290.49,T);
   float shrink=max(.001,1.-pinch*pinch);
   if(shrink>.012){
     float heat=1.+1.85*pinch*pinch;
     c=body(c,screen-B,shrink*.111/(1.+.72*sep.z),vec3(A-B,-.5),ice*heat,true);
     c=body(c,screen-A,shrink*.182/(1.-.68*sep.z),vec3(B-A,-.5),fire*heat,true);
   }

   return c;
}

