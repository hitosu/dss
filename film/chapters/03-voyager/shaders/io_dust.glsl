uniform sampler2D dustMap;
uniform float ventLight;
// Tvashtar (New Horizons 2007), volcanic envelope in Io radii.
const float ioKm=1822.;
const float plumeH=330./ioKm, plumeR=550./ioKm;
float lava(){return .70+1.05*signal.x;}
// Two finite emitters. The high, cold dust only scatters incident light.
vec4 basalt(vec2 q);
vec3 hotSource(vec3 spot,vec3 normal,vec3 albedo){
 vec3 sum=vec3(0);
 for(int j=0;j<2;j++){
    vec3 toLight=(j==0?vec3(0.,1.014,.130):vec3(-.009,1.053,.139))-spot;
    float r2=dot(toLight,toLight);
    float incidence=max(dot(normal,normalize(toLight)),0.);
    if(incidence<=0.||r2>.32)continue;
    float vis=1.;
    for(int k=1;k<=10;k++){
       float f=float(k)/11.;
       vec3 v=spot+f*toLight;
       float gap=length(v)-1.;
       if(gap<.032){
          gap-=basalt(v.xz-vec2(0.,.12965)).x;
          vis=min(vis,smoothstep(-f*(j==0?.012:.037),.001,gap+.0009));
       }
    }
    float fall=(j==0?.008/(r2+.0015):.024/(r2+.009))*(1.-smoothstep(.08,.32,r2));
    sum+=vis*incidence*fall*(j==0?vec3(1.,.36,.056):vec3(1.,.49,.125));
 }
 return ventLight*lava()*sum*(.32+.69*albedo);
}
// Height field along the curved horizon. Ray depth is shared with scattering.
vec4 basalt(vec2 q){
 vec2 uv=vec2(.39,.51)+mat2(2.2,.8,-.8,2.2)*q;
 float plates=textureLod(dustMap,uv,2.).r-.63;
 float shards=textureLod(rock,q*3.7+.38,1.8).g-.46;
 float blocks=value(vec3(q*115.,7.))-.5;
 float strata=value(vec3(q*49.,17.))-.5;
 float noise=.69*strata+.33*blocks+.83*plates+.45*shards;
 float radius=length(vec2(q.x*.81,q.y+.19*q.x))+.048*noise;
 float rim=g((radius-.058)*39.);
 float field=1.-smoothstep(.061,.179,radius);
 float h=max(.0001,.004+.012*noise+rim*(.012+.009*strata)+.006*blocks)*field;
 h*=smoothstep(.015,.049,radius);
 return vec4(h*.82,noise,radius,field);
}
float gapIo(vec2 d,float z){
 return length(vec3(d,z))-1.-basalt(vec2(d.x,z-.12965)).x;
}
void volcano(vec2 d,inout vec3 rgb,inout float front){
 if(abs(d.x)>.25||d.y<.902||d.y>1.046){
   if(front>0.)rgb+=hotSource(vec3(d,front),vec3(d,front),rgb);
   return;
 }
 float z=min(.376,sqrt(max(.0,1.068-dot(d,d))));
 for(int i=0;i<460;i++){
   if(z<max(-.02,front))break;
   if(gapIo(d,z)<0.){
     float a=z,b=z+.0009;
     for(int j=0;j<5;j++){
       float mid=.5*(a+b);
       if(gapIo(d,mid)>0.)b=mid;else a=mid;
     }
     front=b;break;
   }
   z-=.0009;
 }
 if(front<0.)return;
 vec2 q=vec2(d.x,front-.12965);
 vec4 rockInfo=basalt(q);
 float e=.0017;
 vec2 slope=vec2(basalt(q+vec2(e,0)).x-basalt(q-vec2(e,0)).x,basalt(q+vec2(0,e)).x-basalt(q-vec2(0,e)).x)/(2.*e);
 vec3 N=normalize(vec3(d,front)-vec3(slope.x,0.,slope.y));
 vec3 sun=light;sun.xy=rot(-roll)*sun.xy;
 float key=max(.0,dot(N,sun));
 float r=rockInfo.z;
 float fissure=q.y+.17*q.x+.021*rockInfo.y+.006*sin(79.*q.x);
 float hot=(1.-smoothstep(.012,.038,r))+.91*g(fissure*410.)*g(q.x*12.);
 float charred=smoothstep(.025,.105,r);
 vec3 ash=mix(vec3(.126,.045,.069),vec3(.65,.259,.106),charred)*(.75+.53*rockInfo.y);
 vec3 lit=ash*(.2+1.22*key)+vec3(.042,.023,.048);
 float fire=lava();
  lit+=fire*(vec3(2.1,.42,.023)*hot+vec3(1.,.85,.23)*hot*hot);
 rgb=mix(rgb,lit,rockInfo.w);
 rgb+=hotSource(vec3(d,front),N,rgb);
}
// Orthographic integration through a curved plume in vent coordinates.
vec3 dustIo(vec2 p,vec3 behind){
 vec2 d=rot(-roll)*(p-primary.xy)/primary.z;
 if(abs(d.x)>.68||d.y<.74||d.y>1.42)return behind;
 float front=dot(d,d)<1.?sqrt(1.-dot(d,d)):-1.;
 volcano(d,behind,front);
 float elapsed=T-81.73;
 vec3 radiance=vec3(0.);
 float through=1.;
 float start=.49;
 float finish=max(front,-.24);
 float stepZ=(start-finish)/64.;
 if(stepZ<=0.)return behind;
 for(int k=0;k<64;k++){
   float z=start-(float(k)+.5)*stepZ;
   vec3 q=vec3(d,z);
   q.yz=mat2(.99156,-.12965,.12965,.99156)*q.yz;
   float height=q.y-1.;
   float radial=length(q.xz);
   if(radial>plumeR||height>plumeH)continue;
   // Map the original density field into the measured envelope, preserving the vent.
   float h=height*(.235/plumeH);
   q.xz*=.48/plumeR;
   vec2 offset=q.xz+vec2(.19,-.07)*h;
   float r=length(offset*vec2(.88,1.13));
   float shell=h+1.39*r*r;
   if(shell>.37||h<-.14||r>.55)continue;
   // Follow the flow back in Io coordinates. Up the vent, then out along the curved canopy.
   float cap=smoothstep(.085,.225,shell);
   float lift=elapsed*.018*(1.-.90*cap)*smoothstep(-.012,.042,h);
   float slide=elapsed*.015*cap/(.107+r);
   vec2 origin=offset*(1.-slide);
   float altitude=h-lift+1.39*r*r*slide*(2.-slide);
   vec2 uv=.5+vec2(.69*origin.x+.18*origin.y,(altitude-.1)*1.4+.31*r*r);
   float silk=textureLod(dustMap,uv,0.).r-.63;
   float fold=textureLod(dustMap,vec2(.54,.52)+vec2(.75*origin.y+.17*altitude,.48*origin.x-.86*altitude),.65).r-.63;
   float fine=textureLod(dustMap,.5+vec2(.88*origin.x,(shell-.16-lift)*1.85),.1).r-.63;
   float striae=textureLod(dustMap,.5+vec2(1.36*origin.x/(.65+2.4*max(0.,altitude)),1.36*altitude),.3).r-.63;
   float veil=g((altitude-.112+.19*origin.x)*32.)*g(origin.x*9.);
   float eddy=g((origin.x+.188)*20.)*g((shell-.218)*24.);
   float grain=clamp(1.+3.6*silk+2.4*fold+3.6*fine+2.4*striae,.11,1.96)*(.94+.56*veil+.46*eddy);
   float top=.229+.034*offset.x+.058*silk+.035*fold+.022*fine+.005*eddy;
   float crest=shell-top;
   float roof=g(crest*66.)+.42*g((crest+.045)*35.)+.21*g((crest+.084)*21.);
   float soft=1.-smoothstep(-.035,.03,crest);
   float breadth=.016+.54*max(0.,h)+.9*h*h;
   float column=g(r/breadth)*soft*smoothstep(-.009,.004,h);
   float skirt=g(r*3.55)*soft;
   float mask=(1.-smoothstep(.77*plumeR,plumeR,radial))*(1.-smoothstep(.951*plumeH,plumeH,height))*smoothstep(-.119,-.024,h);
   float rho=1.58*grain*mask*(3.55*roof*(.32+.68*g(3.*r))+column*(4.+13.*g(h*10.))+.56*skirt);
   float sun=smoothstep(-.34,.28,-offset.x+.09*offset.y+.5*crest+.12*silk);
   vec3 ice=mix(vec3(.15,.14,.29),vec3(.48,.73,1.08),sun);
   vec3 source=ice*(.49+.55*roof+.75*g(crest*142.))+.26*vec3(.82,.64,.50)*skirt;
   source+=vec3(1.,.35,.061)*exp(-13.*length(vec2(h,r)))*(1.12+1.8*column+.81*veil)*(.48+1.85*signal.x);
   // Colour travels from the narrow rising column into the spreading canopy.
   // The ballistic envelope and the vent stay at their original scale.
   float path=h+1.39*r*r+.58*r+.012*silk+.008*fold;
   float phase=path-.036*elapsed;
   float billow=grains(vec3(offset.x*15.,phase*23.,offset.y*8.+2.));
   float rolloff=smoothstep(.004,.043,h+.22*r);
   float wave=.5+.5*sin(41.*phase+4.8*billow+1.6*striae);
   float flow=rolloff*(.43+.57*soft)*smoothstep(.18,.89,.68*wave+.32*billow);
   source*=mix(vec3(.85,.95,1.13),vec3(1.23,1.05,.85),flow);
   source+=vec3(.51,.28,.13)*flow*(.41+.65*column+.37*roof);
   float opacity=1.-exp(-rho*stepZ);
   radiance+=through*opacity*source;
   through*=1.-opacity;
 }
 return behind*through+radiance;
}
