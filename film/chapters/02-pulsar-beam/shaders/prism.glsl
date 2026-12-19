uniform sampler2D film,fracture,atlas,skyVeil;
uniform vec3 star,gem;
uniform mat3 iceLocal;
uniform sampler3D dustField;
uniform vec3 eye,center;
uniform mat3 rotation;
uniform float radius;
uniform vec4 planes[20],streak[6];
uniform vec3 tones[6],extent[6];

uniform float fanPower,fire,rad,kick,iceMemory;
uniform int shot;
uniform vec3 aperture;
// VOLUME
in vec2 uv;
out vec4 frag;
vec2 project(vec3 p){return p.xy*1.55/p.z;}
vec2 coord(vec2 p){return p*vec2(.5,.88888889)+.5;}
vec3 sampleAt(vec2 p){return textureLod(film,clamp(coord(p),.002,.998),0.).rgb;}
bool boundary(vec3 a,vec3 d,out vec3 n,out float farT,out float nextT){
 farT=1e4;nextT=1e4;
 for(int i=0;i<20;i++){
    vec4 f=planes[i];
    float k=dot(d,f.xyz);
    if(k<.00001)continue;
    float h=(f.w-dot(f.xyz,a))/k;
    if(h<farT){nextT=farT;farT=h;n=f.xyz;}
    else if(h<nextT)nextT=h;
 }
 return farT<999.;
}
// Trace each wavelength through the facet pair and up to two total internal reflections.
vec3 through(vec3 inside,vec3 a,vec3 n,float ior,vec2 p){
 vec3 d=refract(inside,n,1./ior);
 float path=0.;
 vec3 tint=vec3(1.);
 for(int k=0;k<3;k++){
   float h,nx;vec3 outN;
   boundary(a,d,outN,h,nx);
   path+=h;
   a+=d*h;
   vec3 outRay=refract(d,-outN,ior);
   if(dot(outRay,outRay)>.1){
      vec2 bent=project(gem+a*rad+outRay*(gem.z*.48));
      float glint=ga(length(outRay-normalize(star))*8.);
      vec3 transmitted=sampleAt(bent)+max(vec3(0.),volume(bent,350.)-volume(bent,gem.z));
      vec3 frost=vec3(.036,.135,.19)*(.6+fire);
      return tint*(transmitted*(.77+.21*fire)+frost*path+glint*vec3(.63,.88,1.));
   }
   tint*=vec3(.75,.91,.98);
   d=reflect(d,outN);
 }
 return tint*vec3(.055,.26,.41)*(.6+fire);
}
vec3 ice(vec3 col,vec2 p,inout float depth){
 vec3 d=normalize(vec3(p,1.55));
 if(rad<.001||length(p-project(gem))>rad*2.8/gem.z)return col;
 vec3 a=-gem/rad,n=vec3(0.);
 float inT=0.,outT=1e4,second=-1e4;
 for(int i=0;i<20;i++){
   vec4 plane=planes[i];
   float f=dot(plane.xyz,d);
   float r=(plane.w-dot(a,plane.xyz))/f;
   if(f<0.){
      if(r>inT){second=inT;inT=r;n=plane.xyz;}
      else second=max(second,r);
   }else outT=min(outT,r);
 }
 if(inT>=outT||inT*rad*d.z>depth)return col;
 depth=inT*rad*d.z;
 vec3 surface=a+inT*d;
 float edge=ga((inT-second)*71.);
 float rim=ga((outT-inT)*13.);
 vec3 r=through(d,surface,n,1.285,p);
 vec3 g=through(d,surface,n,1.313,p);
 vec3 b=through(d,surface,n,1.345,p);
 vec3 trans=vec3(r.r,g.g,b.b);
 float fres=pow(1.-abs(dot(n,d)),3.);
 vec3 sun=normalize(star);
 float shine=pow(max(0.,dot(reflect(d,n),sun)),57.);
 float day=abs(dot(n,sun));
 vec3 grain=texture(fracture,.49+.24*surface.xy+.11*surface.z).rgb;
 vec3 local=iceLocal*surface;
 vec3 iceVeins=texture(atlas,vec2(.75,.25)+.166*local.xy).rgb;
 float seam=ga(sin(7.*dot(surface,vec3(1.2,.72,.34))+.82*grain.r)*19.);
 vec3 blue=vec3(.36,.75,1.);
 vec3 ray=reflect(d,n);
 vec2 skyUV=.5+vec2(atan(ray.x,ray.z)*.15915494,asin(clamp(ray.y,-1.,1.))*.31830989);
 vec3 sky=textureLod(skyVeil,skyUV,1.6).bgr;
 vec3 bounced=.022+.72*sky+blue*.36*ga(16.*(dot(ray,normalize(vec3(.18,.86,-.46)))+.08*sky.g));
 vec2 loc=1.55*ray.xy/max(ray.z,.1);
 float visible=step(.1,ray.z)*(1.-smoothstep(.76,.995,max(abs(loc.x),abs(loc.y)*1.77778)));
 bounced=mix(bounced,sampleAt(loc),visible);
 vec3 reflecting=mix(vec3(.043,.108,.24),blue,day)*.56+1.16*bounced;
 reflecting+=vec3(.62,.88,1.)*pow(max(0.,dot(ray,sun)),530.)*2.1;
 vec3 stone=mix(trans,reflecting,.16+.09*day+.57*fres)+grain*.062+iceVeins*.14;
 stone+=.115*(.5+.5*cos(vec3(.0,2.2,4.3)+13.*fres+5.*grain.b))*(.27+.73*edge+.69*fire);
 stone+=blue*(.67*shine+.32*edge+.71*rim+.147*seam)*(.54+fire);
 stone+=vec3(.31,.69,.99)*(.32*day+.27*edge+.21*shine)*fire;
 stone*=.73+.29*day;
 stone=min(stone,.71)+.24*(1.-exp(-max(stone-.71,vec3(0.))/.24));
 stone+=vec3(.46,.86,1.)*smoothstep(.39,.89,iceVeins.g)*(.19+.24*fire+.22*fres);
 stone+=iceMemory*(.12+.45*iceVeins.g+.34*edge+.28*rim)*vec3(.14,.52,.84);
 float charge=beamPower*sqrt(beamPower);
 stone+=charge*vec3(.16,.52,.94)*(.14+.34*edge+.49*iceVeins.g+.34*fres)*(1.-.66*min(1.,stone.g));
 return stone;
}
void main(){
 vec2 p=sheet();
 vec4 plate=texture(film,uv);
 float depth=.15/max(.00001,abs(plate.a));
 vec3 col=plate.rgb;
 float border=0.;
 for(int j=0;j<6;j++){
   float a=1.0472*float(j);
   vec2 off=vec2(cos(a),sin(a))/vec2(3840.,2160.);
   float z=texture(film,uv+off*1.85).a;
   border=max(border,smoothstep(.028,.135,(abs(plate.a)-abs(z))/max(.0001,abs(plate.a))));
 }
 col=mix(col,vec3(.009,.005,.019),border*.92);
 if(shot==3&&aperture.z>0.){
    vec2 q=p-aperture.xy;
    float rr=length(q)/aperture.z;
    if(rr<.52&&depth>9.61/aperture.z+2.){
       float halo=ga((rr-.327)*14.);
       float a=(.24+.19*kick)*halo;
       vec2 offset=mat2(cos(a),sin(a),-sin(a),cos(a))*q;
       vec2 raised=aperture.xy+offset*(1.-.37*halo);
       col=mix(col,sampleAt(raised),(1.-smoothstep(.34,.45,rr))*smoothstep(.28,.35,aperture.z));
       col+=vec3(.16,.45,.78)*halo*(.16+.32*treble)*ga((rr-.345)*66.);
    }
 }
 col=ice(col,p,depth);
 col+=volume(p,depth)+mineralHalo(uv);
 if(shot==4){
    vec3 heat=textureLod(haloMap,uv,3.).rgb*.35+textureLod(haloMap,uv,4.).rgb*.37+textureLod(haloMap,uv,5.).rgb*.38;
    col+=heat*vec3(.68,.57,.55);
    // Retain colour detail on the brightest cuts during the close pass.
    float peak=max(col.r,max(col.g,col.b));
    col*=1.-.21*smoothstep(.95,2.1,peak);
    // Light scattered in ice dust inside the opening. Clip against the
    // resolved camera depth so nearby fragments remain silhouettes.
    vec3 ray=vec3(p/1.55,1.);
    float begin=max(.01,center.z-eye.z-radius*1.14);
    float end=min(depth,center.z-eye.z+radius*1.14);
    if(end>begin){
       vec3 light=vec3(0.);
       for(int k=0;k<16;k++){
          float z=mix(begin,end,(float(k)+.5)/16.);
          vec3 a=((ray*z+eye-center)*rotation)/radius;
          float r=length(a.xz);
          float edge=ga((r-.568)*6.4);
          float suspended=ga(a.y*6.35)*(.39+.81*textureLod(dustField,.23+.26*a,0.).r);
          light+=suspended*(vec3(.97,.265,.061)*edge*(.68+.32*kick)+vec3(.024,.38,.9)*ga(r*4.));
       }
       col+=light*(end-begin)*.00195;
    }
 }
 vec3 spectrum=vec3(0.);
 float fogSum=0.;
 for(int j=0;j<6;j++){
    if(extent[j].x<=0.)continue;
    vec2 off=p-streak[j].xy;
    vec2 dir=streak[j].zw;
    float h=dot(off,dir);
    if(h<0.||h>extent[j].x)continue;
    float invZ=mix(extent[j].y,extent[j].z,h/extent[j].x);
    if(invZ*depth<.999)continue;
    // Finite exit aperture plus the divergence of the transmitted cone.
    // The three spectral maxima follow the traced rays. The scattered
    // shoulders share the same moving dust field as the primary beam.
    float w=dot(off,vec2(-dir.y,dir.x));
    float width=1.55*rad*.265*extent[j].y+.105*h;
    if(abs(w)>width*3.5)continue;
    vec3 loc=eye+vec3(p/1.55,1.)/invZ;
    vec3 samplePos=vec3(loc.x,.84*loc.y-.23*loc.x,.81*loc.z+.21*loc.x)/27.;
    vec2 dust=textureLod(dustField,samplePos,0.).rg;
    float rho=.62+.57*dust.r+.32*dust.g;
    // Extend each colour towards its own side of the fan, keeping the
    // broad shared centre and avoiding a white overlay on the nebula.
    vec2 centre=streak[1].xy+streak[1].zw*h;
    float delta=dot(streak[j].xy+dir*h-centre,vec2(-dir.y,dir.x));
    float r=w/width-.48*clamp(delta/(.34*width),-1.,1.);
    float skirt=ga(r*.53);
    float spread=1.10*ga(r*1.47)+.21*skirt;
    float flux=fanPower*rho*exp(-h*.78)*smoothstep(0.,width*.51,h);
    // Fade the last few aperture widths before the measured endpoint.
    float tail=min(.42*extent[j].x,3.4*width);
    flux*=smoothstep(0.,tail,extent[j].x-h);
    spectrum+=tones[j]*flux*spread;
    fogSum+=skirt*flux;
 }
 // Preserve chroma where three wide spectral distributions overlap.
 float floorLight=min(spectrum.x,min(spectrum.y,spectrum.z));
 vec3 colour=max(vec3(0.),spectrum-.62*floorLight);
 float peak=max(colour.r,max(colour.g,colour.b));
 col*=1.-.67*(peak-colour)/(1.+peak);
 col+=colour*(1.-.43*min(vec3(1.),col))*1.26+vec3(.028,.032,.049)*fogSum;
 col=min(vec3(.82),col)+.18*(1.-exp(-max(col-.82,vec3(0.))/.18));
 frag=vec4(col,1.);
}
