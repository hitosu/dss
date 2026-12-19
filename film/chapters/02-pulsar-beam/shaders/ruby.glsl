// Shot 7. The same pentagonal cut is instanced along the corridor.
// Half-spaces come from the actual faces, in the unspun metric crystal frame.
uniform vec4 cutPlane[56];
vec3 spinRuby(vec3 p,float age){
 vec3 spin=vec3(.03,.05,.08);
 vec3 v=normalize(spin);
 float a=age*length(spin);
 return p*cos(a)+cross(v,p)*sin(a)+v*dot(v,p)*(1.-cos(a));
}
vec3 uncut(vec3 p,float a){
 p.xy=turn(-a)*p.xy;
 p.yz=turn(-1.3)*p.yz;
 return p;
}
vec3 rubyOrigin(int k){
 float a=float(k)*1.25663706;
 return vec3(3.7*cos(a),3.7*sin(a),12.+6.*float(k));
}
vec3 inkLight(float k){
 return mix(vec3(1.,.007,.256),vec3(.24,.025,1.14),.94*smoothstep(.54,.97,sin(2.46*k+1.)));
}
float emberZ(float k){
 return (mod(k,2.)<.5?1.:-1.)*(2.24+.52*sin(k+dt*2.3));
}
float rubyFlux(vec3 pos,float k){
 float excitation=litDust(pos);
 float rise=.5+.5*cos(2.32*k-3.7*dt);
 return (.16+.34*rise*rise+.94*excitation)*(.68+.67*beat.x+.29*beat.y+.49*rise);
}
vec3 rubyBounce(vec3 P,vec3 n,vec3 eyeRay){
 int near=int(round((P.z-12.)/6.));
 vec3 lit=vec3(0);
 for(int i=max(near-2,0);i<=min(11,near+2);i++){
   float k=float(i);
   vec3 local=vec3(0.,0.,emberZ(k));
   local.yz=turn(1.3)*local.yz;
   local.xy=turn(1.25663706*k)*local.xy;
   vec3 pos=rubyOrigin(i)+spinRuby(local,dt);
   vec3 dir=pos-P;
   vec3 l=normalize(dir);
   float lam=sat(dot(n,l));
   float spec=pow(sat(dot(n,normalize(l+eyeRay))),13.);
   lit+=inkLight(k)*rubyFlux(pos,k)*lam*(1.64+4.3*spec)/(1.17+dot(dir,dir));
 }
 return lit;
}
// A row of six engraved signs per long facet, just below the polished surface.
vec2 inscription(vec3 P,float k){
 vec2 crossSection=P.xy/vec2(1.15,1.30);
 float bearing=atan(crossSection.y,crossSection.x)-mix(.013,.067,smoothstep(-2.25,2.25,P.z));
 float panel=floor(bearing/1.25663706);
 float across=length(crossSection)*sin(bearing-(panel+.5)*1.25663706);
 float slide=(P.z+.015)/.745+3.;
 vec2 glyph=vec2(fract(slide)-.5,across/.72);
 float id=5.*floor(slide)+7.*k+3.*mod(panel,5.);
 float lod=clamp(log2(max(.01,198.*max(fwidth(slide),fwidth(across)/.72))),0.,4.);
 float limit=1.-smoothstep(2.14,2.235,abs(P.z+.015));
 return vec2(ancient(glyph,id,lod),ancient(glyph,id,lod+2.9))*limit;
}
vec3 ruby(vec3 P,vec3 V,vec3 centre,vec3 D,vec3 N,vec3 through,float grain,float edge,float beam){
 float k=round((centre.z-12.)/6.);
 float a=k*1.25663706;
 vec3 p=uncut(V,a);
 vec3 dir=uncut(spinRuby(refract(-D,N,.732),-dt),a);
 float extent=10.;
 vec3 back=vec3(0.);
 for(int i=0;i<56;i++){
   vec4 f=cutPlane[i];
   float den=dot(f.xyz,dir);
   if(den>.0001){
      float d=-(dot(f.xyz,p)+f.w)/den;
      if(d<extent){extent=d;back=f.xyz;}
   }
 }
 extent=max(0.,extent);
 float z=emberZ(k);
 vec3 lamp=vec3(0.,0.,z);
 lamp.yz=turn(1.3)*lamp.yz;
 lamp.xy=turn(a)*lamp.xy;
 float flux=rubyFlux(centre+spinRuby(lamp,dt),k);
 vec3 dye=inkLight(k);
 float v=dot(N,D);
 float intensity=0.,core=0.;
 for(int i=0;i<14;i++){
    vec3 q=p+dir*extent*((float(i)+.5)/14.);
    vec2 m=q.xy-vec2(.13*sin(k+q.z*2.2),.098*cos(4.*q.z+k));
    float r2=dot(m,m);
    float neck=ga((q.z-z)*1.1);
    float shard=.5+.5*sin(11.*q.z+5.*q.x+sin(7.*q.y+k));
    float fire=ga((q.z-z)*3.7);
    intensity+=(.14+.54*neck)*exp(-2.85*r2)*(.53+.72*shard);
    intensity+=.31*fire*exp(-1.3*r2);
    core+=exp(-9.*r2)*(.15*neck+1.65*fire);
 }
 vec3 exitPoint=p+extent*dir;
 float caustic=pow(sat(dot(back,dir)),7.);
 float side=ga((abs(exitPoint.z)-2.65)*2.8);
 float fluxBack=ga((exitPoint.z-z)*.72)*(.23+.60*caustic+.8*side);
 float edgeFire=ga((p.z-z)*.79)*(.28+2.11*edge+.75*(1.-v));
 float dyeDepth=(intensity+core)*extent/14.;
 vec3 bounced=reflect(dir,back);
 vec3 sourcePoint=vec3(.0,.0,z);
 vec3 closest=exitPoint+bounced*clamp(dot(sourcePoint-exitPoint,bounced),.0,1.7);
 float ghost=ga(length(closest-sourcePoint)*2.47);
 float critical=1.-smoothstep(.55,.81,dot(back,dir));
 vec3 body=through*mix(vec3(.84,.74,.96),.61*dye,.47)*(1.-.56*edge)*exp(-.29*extent);
 // Transmitted core and its halo survive foreground glass. Only the
 // refracted background plate contributes, never draw over an opaque surface.
 body+=max(through-vec3(.3,.34,.52),vec3(0.))*vec3(.46,.52,.72);
 body+=flux*ghost*(.34+critical)*mix(dye,vec3(1.,.09,.58),.33);
 body+=dye*flux*critical*(.12+.36*side)*(.4+grain);
 body+=dye*(.03+.15*grain+.11*edge)*(.52+.52*beam);
 body+=dye*flux*(dyeDepth*1.55+fluxBack+.84*edgeFire)*(.63+.82*grain);
 body+=vec3(1.,.159,.43)*core*extent/14.*flux*.94;
 body+=mix(dye,vec3(1.,.31,.58),.32)*(.18+.92*flux)*edge*(.17+1.25*side);
 float path=min(.075,extent*.25);
 vec2 signs=inscription(p+dir*path,k);
 float glow=.28+.48*min(1.4,flux)+.42*beam;
 vec3 metal=mix(dye,vec3(1.,.57,.74),.47);
 body+=metal*glow*(signs.x+.57*signs.y)*smoothstep(.04,.44,v);
 return body;
}
