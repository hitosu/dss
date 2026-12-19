uniform sampler2D worlds,skyTex,rock,weather,cloud;
uniform vec4 lead,ion;uniform float hat,snare;

uniform vec4 primary,secondary,satellite;
uniform vec3 light;
uniform vec2 phrase,answer;
uniform vec3 innerKeys,outerKeys;
uniform float T,local,roll,pulse,treble,glimpse;
uniform int shot;uniform vec2 echo;uniform float beacon;
in vec2 uv;out vec4 frag;
mat2 rot(float a){return mat2(cos(a),sin(a),-sin(a),cos(a));}
float hash(vec2 p){vec3 a=fract(p.xyx*.1031);a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float g(float x){return exp(-x*x);}
vec3 stars(vec2 p){
 vec2 q=rot(.47*float(shot))*p;
 vec3 gas=textureLod(skyTex,clamp(.5+q*.278,.005,.995),0.).rgb;
 if(shot==19||shot==29)gas=vec3(0);
 vec3 c=vec3(.012,.017,.054)+gas*(.14+.28*g(q.y*2.+.25));
 for(int i=0;i<3;i++){
 vec2 a=q*(i==0?39.:i==1?17.:6.);
 vec2 b=floor(a);float seed=hash(b+31.);
 vec2 d=fract(a)-.5+.67*(vec2(hash(b),hash(b+7.))-.5);
 float v=g(length(d)*(i==0?22.:i==1?41.:68.));
 if(i==2)v+=.39*(g(d.x*165.)*g(d.y*16.)+g(d.y*162.)*g(d.x*17.))+.15*g(length(d)*12.);
 c+=mix(vec3(.38,.68,1.),vec3(1.,.77,.46),hash(b+12.))*v*smoothstep(.84,.98,seed)*(.77+treble*.32);
 }
 return c;
}
float ringsOpacity(int m,float band){
 if(band<=1.21||band>=2.36)return 0.;
 float f=smoothstep(1.21,1.45,band)*(1.-smoothstep(2.12,2.36,band))*(1.-.96*g((band-1.91)*43.))*(1.-.76*g((band-2.14)*129.));
 if(m==5){
    float dust=textureLod(ringMap,vec2((band-1.21)/1.15,.5),0.).a;
    f*=.31+.69*dust;
 }else f*=.12+.9*g((band-1.72)*90.)+.74*g((band-2.06)*68.)+.55*g((band-1.45)*88.);
 return clamp(f,0.,1.);
}
// Tangent path through an excited atmosphere. Depth tested before rings.
vec3 corona(float r,float day,float size,vec3 tint,float strength){
 float x=(r-1.)*clamp(size,.22,1.05);
 float edge=g(x*85.)+.45*g(x*26.)+.12*g(x*10.);
 return tint*strength*(.24+.85*day)*edge;
}
uniform sampler2D marsPolar;
uniform vec4 marsLow,marsHigh;
vec3 marsNorth(vec3 s,vec3 n,vec2 coords){
 // Polar close-up: keep the albedo and relief locked to the rotating body.
 float aa=clamp(log2(max(1.,length(fwidth(s))*1650.)),0.,4.);
 vec3 base=textureLod(marsPolar,coords,.25*aa).rgb;
 vec3 wide=textureLod(marsPolar,coords,2.6).rgb;
 float seam=smoothstep(.42,.5,abs(coords.x-.5));
 vec3 pigment=mix(base+.68*(base-wide),tile(2,coords),.26*(1.-seam));
 vec2 st=s.xz*.84+vec2(.46,.42);
 float basin=textureLod(rock,st,aa).g;
 float edge=basin-textureLod(rock,st,aa+2.5).g;
 float ridges=grains(116.*s+vec3(9.,2.,0.));
 float height=.65*base.g+.28*basin+.18*ridges;
 vec2 slope=vec2(dFdx(height),dFdy(height));
 float relief=clamp(-dot(slope,light.xy)*3.6,-.26,.23)*smoothstep(.05,.29,n.z);
 float ice=smoothstep(.939,.996,s.y+.042*(ridges-.5)+.028*edge);
 pigment=mix(pigment,vec3(1.,.84,.69),ice*.47);
 pigment*=1.+.73*edge+.28*(ridges-.5);
 float haze=.105*maskInk(weatherUV(coords,2,1.));
 return mix(pigment,vec3(1.,.70,.47),haze)*(.14+max(0.,dot(light,n)+relief));
}
// Pitched light follows local surface features in the three Mars framings.
vec3 marsDetail(vec3 n, vec3 s, float h){
 float k=shot==4?n.y:n.x;
 vec4 lo,hi;
 if(shot==4){
    lo=vec4(-.71,-.52,-.33,-.12);
    hi=vec4(.09,.31,.5,.69);
 }else{
    lo=vec4(-.406,-.305,-.207,-.086);
    hi=vec4(.017,.135,.24,.356);
    if(shot==6){lo=vec4(-.23,-.145,-.06,.034);hi=vec4(.139,.244,.339,.422);}
 }
 float width=shot==4?.119:.064;
 vec4 a=(k-lo)/width,b=(k-hi)/width;
 float strength=dot(marsLow,exp(-a*a))+dot(marsHigh,exp(-b*b));
 float terrain=grains(18.*s+vec3(4.,7.,0.));
 float fold=.05*(h-.5)+.046*(terrain-.5);
 float line=shot==4?n.x+.49-.19*n.y*n.y+.11*sin(8.*k):
    n.y-(shot==5?.715:.895)-.034*sin(k*14.)+.31*k*k;
 float w=(line+fold)*(shot==4?8.:15.);
 float flare=(g(w)*((shot==4?.11:.48)+(shot==4?1.72:1.48)*smoothstep(.32,.74,terrain))+.24*g(.39*w));
 float pole=abs(s.y)-.895+.018*sin(23.*s.x+12.*s.z)+fold*.4;
 float cap=(g(66.*pole)+.28*g(29.*pole))*(.43+h);
 return vec3(1.,.51,.17)*strength*flare*(shot==4?.72:.85)+
    vec3(.24,.91,.71)*cap*(.11+.69*strength);
}
vec3 body(vec2 p,vec4 data,vec3 bg,bool first){
 int m=int(data.w);if(m<0)return bg;
 float angle=first?roll:.16;
 vec2 d=rot(-angle)*(p-data.xy)/data.z;
 float r=length(d);
 vec3 L=light;L.xy=rot(-angle)*L.xy;
 float z=sqrt(max(.0,1.-r*r));
 float tilt=(m==6?.16:.32)+.048*sin(float(shot));
 if(shot==18)tilt=.11;
 float planeZ=-d.y/tilt;
 float band=length(vec3(d,planeZ));
 if(shot==14||shot==18){
    vec2 pix=rot(-angle)*p;
    float den=tilt-pix.y/1.82;
    planeZ=-d.y/(abs(den)<.00001?.00001:den);
    float bx=d.x-pix.x*planeZ/1.82;
    band=planeZ>=1.82/data.z?99.:length(vec3(bx,-tilt*planeZ,planeZ));
 }
 bool rings=m==5||m==6;
 vec3 air=m==0?vec3(.17,.60,1.):m==2||m==1||m==5||m==8?vec3(1.,.47,.16):vec3(.21,.67,1.);
 float atmo=m==4||m==3?.043:m==0?.67:.3;
 vec3 n=normalize(vec3(d,z));float lightSide=dot(n,L);
 float daylight=smoothstep(-.13,.57,lightSide);
 bool gas=m==0||m==1||m==2||m==5||m==6||m==7||m==9;
 vec3 tint=m==0?vec3(.12,.82,1.):m==1?vec3(1.,.52,.24):m==2?vec3(1.,.31,.075):
           m==5||m==9?vec3(1.,.69,.30):m==6?vec3(.13,1.,.84):vec3(.24,.49,1.);
 float energy=(first?1.:.68)*(m==2?.70:m==9?.82:1.);
 float bass=shot==7?.09+.67*(ion.x-.09):ion.x;
 if(m==2)tint=vec3(1.,.444,.112);
 if(r<1.){
    vec3 s=n;
    // Shot framing fixes the central longitude. Rotation advances in seconds.
    float rate=m==0?.002:m==1?.006:m==2?.0018:m==5?.0047:m==6?-.003:m==7?.004:m==9?.0012:.0006;
    float epoch=m==0?20.:m==1?89.:m==2?53.:m==5||m==9?128.:m==6?172.:m==7?199.:T;
    float spin=-.43*float(shot)+.125+rate*(T-epoch);
    if(m==3||m==4||m==8||m>=10)spin=-.43*float(shot)+local*(shot==9?.012:.25);
    if(m==2&&shot==5){s.yz=rot(.93)*s.yz;spin=1.51+rate*(T-epoch);}
    if(m==7&&shot==24)spin=-2.45+rate*(T-epoch);
    if(m==1&&shot==10){
      s.yz=rot(1.24)*s.yz;
      spin=.86+rate*(T-epoch);
    }
    s.xz=rot(spin)*s.xz;
    vec2 coords=globe(s);
    float cover;vec3 c=surfaceMap(s,m,first,n,L,spin,cover);

    float v=c.g;
    float h=textureLod(cloud,.5+s.xy*.43+s.z*.08,0.).r;
    float nl=lightSide+.10*(v-.4);
    if(first&&(m==3||m==13||m==14)){
       vec4 terrain=geology(s,m,c);c=terrain.rgb;
       vec2 gradient=vec2(dFdx(terrain.a),dFdy(terrain.a));
       vec2 sunDir=rot(angle)*L.xy;
       nl-=clamp(dot(gradient,sunDir)*2.7,-.43,.43)*smoothstep(-.23,.08,lightSide);
    }
    float shade=.041+.51*smoothstep(-.09,.17,nl)+.34*smoothstep(.16,.87,nl)+.19*smoothstep(.61,.7,nl);
    if(rings){
       float a=-(n.y+tilt*n.z)/(L.y+tilt*L.z+.0001);
       float b=length(n+L*a);
       if(a>0.)shade*=1.-.79*ringsOpacity(m,b);
    }
    if(first&&satellite.z>0.&&satellite.w>0.){
       vec3 S=satellite.xyz;S.xy=rot(-angle)*S.xy;S-=n;
       float gap=length(S-L*dot(L,S));
       float blur=max(.001,.003*length(S));
       if(dot(S,L)>0.)shade*=.16+.84*smoothstep(max(.0,satellite.w-blur),satellite.w+blur,gap);
    }
    bg=c*shade+vec3(.015,.019,.052);
    if(gas&&shot!=7)bg+=bass*energy*(.35*c*shade+.09*tint*(.14+.86*daylight));
    bg+=air*daylight*pow(1.-z,2.)*atmo*1.8;
    if(m==0){
       bg+=(1.-cover)*pow(max(dot(n,normalize(L+vec3(0,0,1))),.0),56.)*vec3(1.,.86,.63)*.78*(1.-c.r);
       bg+=textureLod(nightMap,coords,0.).rgb*(1.-daylight)*.85*(1.-.84*cover);
    }
    if(m==6||m==7){
       float a=atan(s.z,s.x);
       float flame=g((abs(s.y)-.806-.037*sin(7.*a+T*.34)-.017*cos(18.*a))*39.);
       float curtain=T>=166.&&shot<=26?.25+.59*snare:.25+pulse*.36;
       bg+=vec3(.04,.86,.69)*flame*(.14+.86*h)*curtain*(1.-daylight*.8);
       if(T>=166.&&((first&&(shot==19||shot==23||shot==26))||(!first&&shot==25))){
          float range=s.y-mix(-.43,.43,phrase.y)+.039*(h-.5)+.017*sin(14.*s.x);
          float line=g(range*20.)+.35*g(range*7.);
          if(shot==25||shot==26){
             // Keep the cloud belt on the sphere when Neptune recedes behind Triton.
             line=(g(range*19.)+.31*g(range*7.))*(.79+.47*h);
             line*=shot==25?2.05:1.47;
          }
          float fade=shot==19?smoothstep(169.,174.,T):1.;
          bg+=vec3(.13,.63,.92)*(.16+.46*h+.37*smoothstep(.13,.52,v))*line*phrase.x*fade*(.72-.32*daylight);
       }
    }
    if(shot==24&&m==7){
       // Local coordinates on the sphere, centered on the moving weather system.
       float lon=2.35619449+.004*(T-199.),lat=.5969026;
       vec3 pole=vec3(sin(lon)*cos(lat),sin(lat),cos(lon)*cos(lat));
       vec3 east=vec3(cos(lon),0.,-sin(lon));
       vec3 north=cross(pole,east);
       vec2 q=vec2(dot(s,east),dot(s,north))/max(.32,dot(s,pole));
       q=rot(-.08)*q/vec2(.321,.175);
       float radius=length(q);
       if(dot(s,pole)>.7&&radius<2.){
          float angle=atan(q.y,q.x);
          vec2 uv=rot(-1.98*g(.86*radius)+.037*(T-199.))*q;
          float fold=grains(vec3(uv*vec2(4.,7.),5.));
          float curl=grains(vec3(uv*vec2(10.,18.),11.));
          float storm=radius+.14*(fold-.5)+.08*sin(3.*angle+.7*radius)+.045*sin(5.*angle);
          float filaments=smoothstep(.31,.71,fold+.56*(curl-.48));
          float veil=g((storm-.99)*3.1)*(.16+.91*filaments);
          float shear=g((storm-1.13-.11*sin(2.*angle))*6.)*(.48+.45*cos(angle-.84));
          float boundary=1.-smoothstep(1.48,1.95,radius);
          bg*=1.-.66*(1.-smoothstep(.48,1.03,storm))*boundary;
          bg+=vec3(.32,.67,1.)*(veil+.58*shear)*(.14+.56*daylight)*boundary;
          float sector=phrase.y*5.18+.45;
          vec2 cell=vec2(cos(sector),sin(sector))*.94;
          float range=length(q-cell);
          bg+=vec3(.36,.72,1.)*phrase.x*(.46+filaments)*boundary*
              (2.45*g(range*3.2)+.58*g(range*1.26)+.22*veil);
       }
    }
    if(shot==10){
       vec2 sw=coords-vec2(shot==10?.366:.88,shot==10?.611:.31);
       sw.x=fract(sw.x+.5)-.5;
       vec2 eddy=sw*vec2(17.,32.);
       float radial=length(eddy);
       vec2 swirl=rot(1.63*exp(-radial*.8)+(T-epoch)*(m==1?.068:-.082))*eddy;
       float wisps=textureLod(cloud,clamp(.5+.17*swirl,.001,.999),0.).r;
       float billow=textureLod(rock,.5+swirl*.62,1.).r;
       float folds=.5+.5*cos(radial*25.+wisps*4.+2.*atan(eddy.y,eddy.x)-(T-epoch)*.29);
       bg*=1.+g(radial*.69)*(.23*(billow-.46)+.13*(folds-.5));
       float f=signal.y*.31;
       float note=.08*signal.z;
       vec2 cell=vec2(cos(13.*note),sin(13.*note))*.81;
       float range=length(eddy-cell);
       float heat=f*(.66+wisps+.71*billow);
       bg+=vec3(.36,.72,1.)*heat*(1.77*g(range*3.4)+.44*g(range*1.35));
       bg+=vec3(.94,.84,1.)*heat*g(range*9.)*1.82;
       bg+=vec3(.23,.45,.91)*f*g((radial-.82)*3.3)*(.28+.66*folds);
    }
    if(gas){
       // Follow terrain and cloud belts in planet coordinates, including tilted close-ups.
       float lat=s.y+.064*(h-.5)+.028*sin(15.*s.x+3.*s.z);
       vec3 belts=vec3(lat-.66,lat+.52,lat-.11);
       vec3 fall=belts*(m==0?18.:12.);
       float notes=dot(ion.yzw,exp(-fall*fall)+.29*exp(-.093*fall*fall));
       if(m==1&&shot==7){
          // One cloud bank on the night side, fixed in planet coordinates.
          notes=0.;
          float longitude=atan(s.x,s.z)+2.885+.142;
          float dx=atan(sin(longitude),cos(longitude))-.49;
          vec2 q=vec2(dx/.36,(s.y-.024+.036*sin(10.*dx))/.102);
          float curl=grains(29.*s+vec3(0.,.12*T,0.));
          float braid=grains(71.*s+vec3(0.,.08*T,0.));
          float radius=length(q)+.56*(curl-.5);
          float billow=smoothstep(.21,.75,.66*curl+.34*braid);
          float flash=g(radius)*(.48+1.8*billow)+.23*g(.49*radius);
          bg+=snare*flash*vec3(.265,.50,.86);
       }
       if(m==1&&shot==8){
          float belt=mix(s.y,lat,.42)-mix(-.53,.54,phrase.y);
          notes=phrase.x*(1.33*g(21.*belt)+.34*g(8.*belt));
       }
       if((m==7&&shot==24)||m==5)notes=0.;
       float veil=m==0?(.18+.82*cover):m==2?.25+.7*h:.22+.58*h+.35*v;
       float grazing=pow(1.-z,1.6);
       float dawn=g((lightSide-.035)*7.);
       float field=(.13+.87*shade);
       vec3 glow=m==0?vec3(.09,1.,.58):m==1?vec3(.48,.69,1.):mix(tint,vec3(1.),.19);
       if(m==2){
          notes=0.;
          if(shot==5)bg=sandstorm(bg,n,L);else bg+=marsDetail(n,s,h);
       }
       if(m==0){
          notes=0.;
          float latitude=abs(s.y);
          float gate=smoothstep(.883,.913,latitude)*(1.-smoothstep(.976,.994,latitude));
          float curtain=latitude-.936-.015*sin(21.*s.x+7.*s.z+.44*T)-.009*cos(39.*s.z+13.*s.x)-.021*(h-.45);
          float threads=.66+.34*sin(88.*s.x+51.*s.z+4.*h+.72*T);
          float arc=g(curtain*84.)+.39*g(curtain*34.);
          float intensity=gate*(1.-.87*daylight)*(.33+.98*h);
          bg+=intensity*(vec3(.075,1.,.62)*arc*(.34+.83*hat)*(.59+.48*threads)
             +vec3(.32,.31,.91)*g((curtain-.018)*77.)*(.15+.24*hat)*threads);
       }
       bg+=energy*(tint*bass*(.72*grazing*(.29+daylight)+.46*dawn*veil)
            +glow*notes*veil*(.33+.54*field)*(m==2?.54:1.));
       if(m==1||m==6||m==7||m==5){
          float polar=abs(s.y)-.82-.041*sin(11.*s.x+5.*s.z+T*.51)-.033*(h-.5);
          float arc=g(polar*47.)+.35*g(polar*14.);
          float beat=s.y>0.?ion.y:ion.z;
          if((m==1&&(shot==7||shot==8))||m==5||(m==7&&shot==24))beat=0.;
          bg+=glow*((shot==7?.068:.75*bass)+beat)*arc*(.12+1.4*h)*(1.-.64*daylight)*energy;
       }
    }
    if(shot==9&&m==8){

       float stone=grains(n*93.);
       float jag=value(n*268.);
       bg*=.79+.32*stone+.17*(jag-.5);
    }
    if(m==8&&shot!=9)bg+=vec3(1.,.19,.036)*smoothstep(.65,.88,h)*(.26+pulse*.31);
    bg*=.56+.44*smoothstep(.0,.004/data.z,1.-r);
 }
 if(gas&&abs(r-1.)<.36)bg+=corona(r,daylight,data.z,tint,energy*bass*1.32*(1.-.52*smoothstep(.75,1.6,data.z))*(1.-smoothstep(.22,.36,abs(r-1.))));
 if(m!=8||shot!=9)bg+=air*bass*g((r-1.)*41.)*(.04+.52*daylight)*atmo;
 bg+=air*(g((r-1.)*54.)+.23*g((r-1.)*12.))*atmo*(.05+daylight*.87);
 if(rings&&band>1.21&&band<2.36&&(r>=1.||planeZ>z)){
    vec3 pos=vec3(d,planeZ);
    if(shot==14||shot==18)pos.xy-=rot(-angle)*p*planeZ/1.82;
    float a=dot(pos,L);
    float shadow=a<0.?smoothstep(.94,1.02,length(pos-a*L)):1.;
    float lines=.65+.12*sin(band*129.)+.08*sin(band*407.)+.16*cos(37.*band);
    float f=ringsOpacity(m,band);
    if(shot==18){
      float away=1.82/data.z-planeZ;
      f*=smoothstep(.16,1.2,away)*smoothstep(.003,.071,abs((rot(-angle)*data.xy).y-1.82*tilt));
    }
    if(m==5){
      vec3 a=(band-vec3(1.46,1.57,1.68))*21.;
      vec3 b=(band-vec3(1.80,1.99,2.095))*21.;
      lines+=1.49*(dot(innerKeys,exp(-a*a))+dot(outerKeys,exp(-b*b)));
    }
    bg=mix(bg,(m==5?vec3(1.26,1.07,.83):vec3(.52,.91,1.))*lines*(.09+shadow*.91),f);
    if(shot==18 && m==5){
       float elapsed=T-3614./24.;
       float energy=g(elapsed*(elapsed<0.?6.7:3.6));
       float line=g((band-2.076)*55.)+.24*g((band-2.051)*14.);
       float glint=g((p.x+.16+.64*elapsed)*9.);
       bg+=vec3(1.,.74,.41)*energy*line*glint*shadow*f*8.2;
    }
 }
 return bg;
}
void main(){
 vec2 p=(uv-.5)*vec2(2.,1.125);
 vec2 skyRay=p+vec2(.025*local);
 if(shot==29){
    float settle=smoothstep(229.,242.90,T);
    skyRay=p+vec2(.20,.075)*settle;
 }
 vec3 c=stars(skyRay);
 vec2 sun=vec2((.72+.19*cos(2.7*float(shot)))*sign(light.x),.23+.23*sin(float(shot)))-p;
 float r=length(sun);
 c+=smoothstep(-.2,.36,-light.z)*vec3(1.,.68,.32)*(.23*g(r*3.1)+.6*g(r*15.)+2.*g(r*89.)+.62*g(sun.y*460.)*g(sun.x*6.)+.37*g(sun.x*664.)*g(sun.y*9.))*(.8+.23*treble);
 if(glimpse>0.)c+=deepSky(skyRay,glimpse);
 if(shot==6){
    vec2 d=(p-vec2(-.52+.135*local,-1.57)) / 1.22;
    float dust=ion.x;
    c+=corona(length(d),.68,1.22,vec3(1.,.38,.09),dust);
    if(length(d)<1.){
      vec3 n=vec3(d,sqrt(1.-dot(d,d)));vec3 s=n;s.xz=rot(.91+.0018*(T-60.))*s.xz;
      vec2 mars=globe(s);
      c=marsNorth(s,n,mars)+vec3(1.,.43,.18)*g((length(d)-1.)*57.)*(.91+.85*dust);
      c*=1.+.29*dust;
      c=sandstorm(c,n,light);
    }
    c=smallBody(p,c,11,vec2(.71-.13*local,.23-.04*local),.043+.004*local,.42);
    c=smallBody(p,c,10,vec2(-.71+.81*local,.12-.11*local),.235+.11*local,-.24+.46*local);
 }else{
    bool farMoon=satellite.z<0.;
    if(farMoon)c=body(p,secondary,c,false);
    c=body(p,primary,c,true);
    if(!farMoon)c=body(p,secondary,c,false);
 }
 if(shot==27||shot==28){
    bool close=shot==28;
    vec2 head=close?vec2(.32-1.36*local,.28-.63*local):vec2(-.21+.95*local,.06+.29*local);
    float scale=close?.11+.37*local:.027+.048*local;
    float angle=.21+local*.83;
    vec2 axis=-normalize(light.xy);
    vec2 crossAxis=vec2(-axis.y,axis.x);
    vec2 z=vec2(dot(p-head,axis),dot(p-head,crossAxis))/scale;
    float x=max(z.x,0.);
    float radius=length(z);
    float b=.24*lead.x+.38*lead.y;
    float age=local*(close?6.29:8.33);
    float streams=0.,dustFan=0.,veil=0.;
    for(int l=0;l<2;l++){
       float signL=l==0?-1.:1.;
       vec2 source=cometSource(signL,angle);
       vec2 rel=z-vec2(dot(source,axis),dot(source,crossAxis));
       float d=max(0.,rel.x);
       float v=rel.y+dot(source,crossAxis)*(1.-exp(-.39*d));
       float w=.21+.27*(1.-exp(-d))+.051*d;
       float aft=smoothstep(-.32,.59,rel.x);
       float path=d-age*.81+signL*8.;
       float wind=grains(vec3(path*.59,3.5*v/(w+.4),age*.055));
       float dustSide=v+.12*d+.010*d*d;
       float gas=grains(vec3(path*.38,dustSide*2.36,age*.043));
       streams+=aft*g(v/w)*(.30+wind*1.04);
       dustFan+=aft*g(dustSide/(1.66*w))*(.28+.95*gas);
       veil+=g(length(rel)*1.17);
       float noteJet=mix(.37,1.,l==0?1.-lead.z:lead.z);
       float knot=g((rel.x-(close?.55:1.05))*(close?1.44:.80))*g(v/(w+(close?.12:.23)));
       float flux=(close?.66:1.05)*lead.w*noteJet;
       c+=vec3(.49,.93,1.)*flux*knot*(.66+.61*wind);
    }
    float fall=exp(-.051*x);
    float ripple=g((x-1.8-3.*lead.z)*.68);
    c+=fall*(vec3(.19,.60,1.)*streams*(.49+.42*b*ripple)+vec3(.93,.61,.31)*dustFan*.29);
    float cloudRadius=2.12;
    c+=vec3(.35,.83,1.)*(.33*g(radius/cloudRadius)+.24*veil);
    c+=vec3(.27,.48,.83)*g(radius/4.3)*.103;
    for(int i=0;i<4;i++){
       float depth=float(i);
       vec2 q=vec2(z.x-age*(.34+.16*depth),z.y+.006*x*x+.07*sin(.6*x+depth));
       q*=(3.8+depth*1.7);
       vec2 id=floor(q);
       float k=hash(id+depth*87.);
       vec2 center=vec2(hash(id+37.),hash(id+28.))*.75+.125;
       float dist=length(fract(q)-center);
       float sparkle=g(dist*(9.+21.*k));
       float density=.54*g(radius/4.2)+.43*fall*dustFan;
       c+=mix(vec3(.42,.75,1.),vec3(1.,.76,.47),k)*density*sparkle*.46*smoothstep(.13,.69,hash(id+11.));
    }
    c=smallBody(p,c,12,head,scale,angle);
 }

 if(shot==9){
    vec2 q=rot(-roll)*(p-primary.xy)/primary.z-vec2(0.,.99156);
    c=dustIo(p,c);
    c+=vec3(1.,.30,.05)*(.125+.36*signal.x)*g(length(q)*29.);
 }
 if(shot==11||shot==22||shot==25){
    vec2 z=rot(-roll)*(p-primary.xy)/primary.z;
    float europa[5]=float[5](-.68,-.28,-.223,-.197,.14);
    float ariel[5]=float[5](-.83,-.51,.11,.21,.245);
    float triton[5]=float[5](-.27,-.21,.31,.66,.73);
    for(int k=0;k<5;k++){
       float a=shot==11?europa[k]:shot==22?ariel[k]:triton[k];
       vec2 l=rot(a)*z;
       float y=l.y-1.;
       float seed=hash(vec2(float(k),float(shot)));
       float delay=hash(vec2(seed,4.));
       float life=.16+.84*g((local-.13-.72*delay)*3.1);
       float reach=(.047+.118*seed)*(.46+.62*life);
       float v=textureLod(cloud,vec2(.48+l.x*3.+seed*.15,clamp(.44+y*2.-local*.32,.01,.99)),0.).r;
       float x=l.x-(seed-.46)*y*.53-.19*y*y;
       float w=.0017+.0025*delay+abs(y)*(.084+.136*seed);
       float steam=g(x/w)*g(y/reach)*smoothstep(-.003,.003,y);
       float glow=g(length(vec2(l.x,y))*68.);
       float spark=shot==11?.42*pulse:.74*snare;
       float plumeLife=shot==11?life:.36+.64*life;
       c+=vec3(.42,.76,1.)*(steam*(.51+v*1.57)+.23*glow)*plumeLife*(.83+spark);
       if(shot!=11){
          c+=vec3(.24,.52,.83)*snare*plumeLife*g(length(vec2(l.x,y)*vec2(28.,41.)))*.56;
       }
    }
 }
 if(shot==29){
    vec2 diff=p-echo;
    float tail=smoothstep(230.,237.,T);
    float r=length(diff);
    float flare=beacon*(.39+.61*tail);
    c+=mix(vec3(.29,.72,1.),vec3(1.,.16,.053),smoothstep(240.,242.9,T))*(.12+.88*tail)*(.14+1.8*flare+1.85*smoothstep(240.4,242.9,T))*(g(r*274.)+.24*g(r*57.)+.63*g(diff.y*1240.)*g(diff.x*47.)+.53*g(diff.x*1360.)*g(diff.y*74.));
 }
 if(shot==18)c*=1.-.89*smoothstep(.51,1.,local);
 frag=vec4(c,0.);
}