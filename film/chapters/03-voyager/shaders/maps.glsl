uniform sampler2D p0,p1,p2,p3,weatherInk,valles,earthCloud,nightMap,ringMap,jove,atlasA,atlasB;
uniform vec4 signal;
vec2 globe(vec3 s){return vec2(.5+atan(s.x,s.z)/6.283185,.5-asin(clamp(s.y,-1.,1.))/3.14159);}
vec3 tile(int k,vec2 p){
 vec2 st=vec2(k%2,(k/2)%2)*.5+vec2(.004)+clamp(p,0.,1.)*.492;
 if(k<4)return textureLod(p0,st,0.).rgb;
 if(k<8)return textureLod(p1,st,0.).rgb;
 if(k<12)return textureLod(p2,st,0.).rgb;
 return textureLod(p3,st,0.).rgb;
}
float fadeTile(vec2 t){return 1.-smoothstep(.33,.495,max(abs(t.x-.5),abs(t.y-.5)));}
// Intersect a ray from the ground with a concentric weather shell.
vec3 above(vec3 n,vec3 ray,float height){
 float b=dot(n,ray);
 return normalize(n+ray*(sqrt(b*b+height*(2.+height))-b));
}
vec2 vortex(vec2 uv,vec2 center,vec2 scale,float angle){
 vec2 d=uv-center;d.x=fract(d.x+.5)-.5;
 vec2 q=d*scale;
 return uv+(rot(angle*exp(-dot(q,q)))*q-q)/scale;
}
vec2 weatherUV(vec2 uv,int m,float altitude){
 float lat=3.14159265*(.5-uv.y);
 float polar=smoothstep(.0,.31,cos(lat));
 float dt=T-(m==0?20.:m==2?53.:m==1?89.:m==5||m==9?128.:m==6?172.:199.);
 if(m==0){
    float belt=-cos(5.55*lat);
    float wind=(.00028+.00144*belt)*(.63+.72*altitude);
    uv.x-=dt*wind*polar;
    uv.y+=.004*polar*sin(25.13274*uv.x+lat*4.+.21*dt+altitude);
    uv=vortex(uv,vec2(.451,.348),vec2(23.,13.),dt*(.095+.038*altitude));
    uv=vortex(uv,vec2(.557,.268),vec2(34.,19.),dt*.087);
    uv=vortex(uv,vec2(.689,.648),vec2(20.,12.),-dt*.092);
 }else{
    float speed=m==1?.0015:m==5?.00123:m==6?.00081:m==7?.00178:m==9?.0014:.00072;
    float jets=m==9?.78+.19*cos(6.*lat):m==2?.63+.21*sin(5.*lat):.33+.73*cos((m==1?16.:m==5?12.:7.)*lat);
    float lock=0.;
    if(m==1||m==7){
       vec2 center=m==1?vec2(.366,.611):vec2(.875,.31);
       vec2 scale=m==1?vec2(7.,15.):vec2(11.,16.);
       vec2 delta=uv-center;delta.x=fract(delta.x+.5)-.5;
       lock=exp(-dot(delta*scale,delta*scale));
       uv=vortex(uv,center,scale,dt*(m==1?.052:-.081)*(.55+.51*altitude));
    }
    uv.x-=speed*dt*polar*jets*(.34+.76*altitude)*(1.-lock);
 }
 return vec2(fract(uv.x),clamp(uv.y,.0001,.9999));
}
float maskInk(vec2 uv){
 // Keep the painted edge outside the longitude join.
 float blend=smoothstep(.42,.5,abs(uv.x-.5));
 return mix(textureLod(weatherInk,uv,0.).r,textureLod(weatherInk,uv+vec2(.5,0.),0.).r,blend);
}
vec2 earthLayers(vec3 n,vec3 ray,float spin){
 vec3 lower=above(n,ray,.0024),upper=above(n,ray,.0058);
 lower.xz=rot(spin)*lower.xz;upper.xz=rot(spin)*upper.xz;
 vec2 a=weatherUV(globe(lower),0,0.);
 vec2 b=weatherUV(globe(upper),0,1.);
 return vec2(smoothstep(.04,.90,textureLod(earthCloud,a,0.).r),.74*maskInk(b));
}
vec3 surfaceMap(vec3 s,int m,bool first,vec3 n,vec3 L,float spin,out float cover){
 cover=0.;
 int ids[16]=int[16](0,3,2,9,1,4,5,6,8,7,12,13,14,10,11,15);
 int k=ids[m];vec2 p=globe(s);
 vec2 base=p;
 if(m==1||m==5||m==6||m==7||m==9)p=weatherUV(base,m,0.);
 vec3 src=first?textureLod(atlasA,p,0.).rgb:textureLod(atlasB,p,0.).rgb;
 vec3 art=tile(k,p);
 float seam=smoothstep(.42,.5,abs(p.x-.5));
 vec3 c=mix(src,art,(m==0?.22:m==2?.3:.49)*(1.-seam));
 if(m==13||m==14||m==15)c=mix(art,src,.52*smoothstep(.07,.23,src.r)*(1.-smoothstep(.89,.99,src.r)));
 if(m==2){
    vec2 region=(p*vec2(8192.,4096.)-vec2(920,1440))/vec2(2560,1440);
    vec3 canyon=textureLod(valles,clamp(region,.001,.999),0.).rgb;
    c=mix(c,canyon*(.7+.86*src.g),.78*fadeTile(region));
    c+=.7*(src-textureLod(atlasA,p,2.).rgb)*(first?1.:0.);
    c*=.93+.11*textureLod(rock,s.xy*2.,0.).r;
 }
 if(m==0){
    vec2 opacity=earthLayers(n,vec3(0,0,1),spin);
    vec2 shade=earthLayers(n,L,spin)*smoothstep(.025,.23,dot(n,L));
    cover=1.-(1.-opacity.x)*(1.-opacity.y);
    c*=vec3(.74,.96,1.26)*(1.-.54*shade.x)*(1.-.31*shade.y);
    c=mix(c,vec3(.81,.87,.99)*(1.-.18*shade.y),opacity.x);
    c=mix(c,vec3(1.,.99,.94),opacity.y);
 }
 if(m==2){
    vec2 dust=weatherUV(base,m,1.);
    c=mix(c,vec3(1.,.70,.47),.14*maskInk(dust)*smoothstep(.22,.85,abs(s.y)));
 }
 if(m==1||m==5||m==6||m==7||m==9){
    vec2 high=weatherUV(base,m,1.);
    float join=smoothstep(.42,.5,abs(high.x-.5));
    vec3 w=tile(k,high);
    float haze=maskInk(high);
    c=mix(c,w,(.23+.27*haze)*(1.-join));
    c*=.926+.19*haze;
    if(m==9)c=mix(c,vec3(1.,.61,.23),.15+.29*haze);
    if(m==1&&shot==10){
      vec2 t=(high-vec2(.366,.611))*vec2(4.3,3.82)+.5;
      c=mix(c,textureLod(jove,clamp(t,.001,.999),0.).rgb,.68*fadeTile(t));
    }
 }
 if(m==3||m==13||m==14||m==15)c*=vec3(.91,.96,1.09)*(.81+.36*textureLod(rock,s.xy*1.2,0.).r);
 return c;
}
float shape(vec3 p,int m){
 vec3 n=normalize(p+vec3(.000001));
 float r=.84+.037*sin(n.x*5.+n.z*4.)+.024*sin(n.y*6.-n.x*5.+n.z*3.)+.009*cos(n.y*10.+n.z*9.+n.x*6.);
 r+=.016*sin(n.x*10.+n.z*9.)*cos(n.y*9.+n.z*3.);
 if(m==10){
   // Stickney occupies the same angular patch as the basin on mar1kuu2.
   float d=length(n-normalize(vec3(-.758,.012,.652)));
   r+=.015*g((d-.375)*16.)-.108*(1.-smoothstep(.045,.382,d));
 }
 if(m==12)r-=.27*g(n.x*2.4);
 return length(p)-r;
}
float cometYaw(){return -.31+.68*local;}
vec3 cometSize(){return vec3(1.51,.85,.83);}
vec2 cometSource(float lobe,float angle){
 vec3 dir=normalize(vec3(.59*lobe,-.68,.13));
 vec3 pt=dir*(1.-shape(dir,12));
 pt.xz=rot(-cometYaw())*pt.xz;
 return rot(angle)*(pt*cometSize()).xy;
}
float grains(vec3 p);
vec3 smallBody(vec2 p,vec3 bg,int m,vec2 center,float scale,float a){
 vec2 d=rot(-a)*(p-center)/scale;
 vec3 size=m==10?vec3(1.21,.93,.91):m==11?vec3(1.23,.83,.77):cometSize();
 if(length(d)>1.58)return bg;
 vec3 ray=vec3(d,1.3)/size;
 float yaw=m==10?.65+.55*local:m==12?cometYaw():.26+1.2*local;
 ray.xz=rot(yaw)*ray.xz;
 vec3 stepZ=vec3(0,0,1./size.z);stepZ.xz=rot(yaw)*stepZ.xz;
 float f=1.;
 for(int i=0;i<(m==12?40:168);i++){
  f=shape(ray,m);
  if(f<.0008||f>3.)break;
  ray-=stepZ*f*.43;
 }
 if(f>.002)return bg;
 vec3 e=vec3(.002,0,0);
 vec3 n=normalize(vec3(shape(ray+e,m),shape(ray+e.yxz,m),shape(ray+e.yzx,m))-f);
 n.xz=rot(-yaw)*n.xz;n=normalize(n/size);n.xy=rot(a)*n.xy;
 vec2 coord=globe(normalize(ray));
 vec3 ink=tile(m==10?12:m==11?13:14,coord);
 vec3 raw=m==10?textureLod(atlasA,coord,0.).rgb:m==11?textureLod(atlasB,coord,0.).rgb:ink;
 float l=dot(n,light);
 vec3 c=mix(ink,raw,.42)*(.095+.58*smoothstep(-.08,.25,l)+.56*max(0.,l));
 if(m==10||m==11){
   vec3 u=normalize(ray);
   float fine=grains(u*(m==10?149.:36.))-.5;
   float terrain=grains(u*18.)-.5;
   float regolith=.44+.19*terrain+.19*fine;
   if(m==10){
     // Suppress baked lighting on the crater walls, retain grooves and small pits.
     float bowl=1.-smoothstep(.32,.47,length(u-normalize(vec3(-.758,.012,.652))));
     float detail=ink.g-textureLod(p3,.004+.492*coord,4.).g;
     float mask=1.-smoothstep(.78,.98,abs(u.y));
     regolith+=mask*((ink.g-.41)*mix(.76,.14,bowl)+detail*mix(.36,.91,bowl));
   }else{
     // Ignore the mosaic boundaries outside the continuous surveyed hemisphere.
     float valid=smoothstep(.08,.19,coord.x)*(1.-smoothstep(.45,.53,coord.x))
                *smoothstep(.1,.24,coord.y)*(1.-smoothstep(.66,.78,coord.y));
     regolith+=valid*.69*(textureLod(p3,vec2(.504,.004)+.492*coord,1.).g-
                           textureLod(p3,vec2(.504,.004)+.492*coord,4.).g);
   }
   float diffuse=.1+.41*smoothstep(-.13,.34,l)+.73*max(l,0.);
   c=vec3(1.07,1.,.94)*max(.12,regolith)*diffuse;
 }
 if(m==12){
   float edge=pow(1.-clamp(n.z,0.,1.),2.);
   float back=smoothstep(-.25,.8,dot(n.xy,-normalize(light.xy)));
   float frost=smoothstep(.08,.65,ink.r);
   float reflected=0.;
   for(int l=0;l<2;l++){
     vec2 offset=d-rot(-a)*cometSource(l==0?-1.:1.,a);
     reflected+=g(length(offset)*3.6)*mix(.37,1.,l==0?1.-lead.z:lead.z);
   }
   c+=vec3(.17,.41,.55)*lead.w*reflected*(.19+.62*edge+.31*frost);
   c+=vec3(.22,.57,.83)*back*(.055+.29*edge)*(.55+.7*frost);
 }
 return c+vec3(.12,.22,.39)*pow(1.-max(0.,n.z),3.)+.018;
}

