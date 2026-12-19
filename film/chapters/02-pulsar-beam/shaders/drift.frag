uniform vec4 gateLight[5];
in vec3 P,N,v,sunPos,texP;
uniform sampler2D atlas;
uniform sampler2DShadow shades;
float visibility(float nd){
   vec2 uv=.5+sunPos.xy/136.;
   if(any(greaterThan(abs(uv-.5),vec2(.49))))return 1.;
   float bias=.017+.047*(1.-max(nd,0.));
   float test=.5+(sunPos.z-bias)/312.;
   float light=0.;
   for(int x=-1;x<=1;x++)for(int y=-1;y<=1;y++)
      light+=texture(shades,vec3(uv+vec2(x,y)*.00039,test));
   return light/9.;
}
vec3 plate(vec2 quadrant,vec2 st){
   return texture(atlas,quadrant+.024+.452*clamp(st,0.,1.)).rgb;
}
vec3 pigment(vec3 coord,float seed){
   vec3 q=coord-.5;
   vec3 w=pow(abs(q)+.15,vec3(3.));
   w/=max(.00001,dot(w,vec3(1.)));
   float offset=.084*sin(seed*17.);
   vec3 st=.5+.79*q+vec3(offset,.09*cos(seed),.03);
   return plate(vec2(0),st.xy)*w.z+plate(vec2(0),st.yz)*w.x+plate(vec2(0),st.xz)*w.y;
}
flat in float seed,kind;
out vec4 frag;
uniform sampler2D mineral,silk;
uniform vec3 star;
uniform float kick,ember;
uniform vec4 streak[6];
uniform vec3 tones[6],extent[6];
uniform float fanPower,fire,rad;
vec3 granite(vec3 q,vec3 n){
 vec3 w=pow(abs(n),vec3(3.));
 w/=max(.001,dot(w,vec3(1.)));
 return texture(mineral,.47+.31*sin(q.xy*1.8)).rgb*w.z
       +texture(mineral,.54+.33*sin(q.yz*1.68+1.25)).rgb*w.x
       +texture(mineral,.57+.32*sin(q.xz*1.96+.56)).rgb*w.y;
}
// CLEF
void main(){
 vec3 n=normalize(N);
 if(dot(n,P)>0.)n=-n;
 vec3 sun=normalize(star);
 float nd=dot(n,sun);
 vec3 hotCore=vec3(0.);
 float rim=1.-abs(dot(n,normalize(P)));
 float shade=visibility(nd);
 float sunlit=shade*smoothstep(-.13,.24,nd);
 float bounce=smoothstep(.25,.66,dot(n,normalize(vec3(-.78,.44,-.42))));
 float lit=beamPower*(.09+.91*shade);
 float gain=lit*(.69+.47*hit+.33*kick);
 float facetHit=pow(.5+.5*cos(7.*seed+floor(t*2.834)*1.3),5.);
 float mica=facetHit*snare;
 float glint=treble*pow(.5+.5*sin(81.*seed+floor(t*5.67)*2.),8.);

 vec3 tex=granite(v+.3*sin(seed),normalize(cross(dFdx(v),dFdy(v))));
 vec3 basalt=pigment(texP,seed);
 float pat=dot(.21*tex+.79*basalt,vec3(.42,.45,.13));
 float fissure=smoothstep(.04,.28,pat);
 float secondary=.12+.27*bounce+.15*max(0.,-n.y);

 float strata=dot(v,vec3(.82,2.13,.46))+.32*pat+.035*sin(v.x*8.);
 float ink=.36+.13*bounce+.22*shade+.53*sunlit;
 float line=ga(sin(strata*6.)*9.);
 float notch=smoothstep(.85,.97,sin(35.*strata+sin(v.x*10.)));
 vec3 cold=vec3(.28,.73,1.);
 vec3 edge=vec3(.77,.94,1.);
 vec3 fill=basalt*vec3(.68,.7,.79)+vec3(.006,.006,.019);
 vec3 col=fill*ink*(.68+.29*fissure-.13*line-.09*notch);
 col+=vec3(.23,.035,.047)*bounce*(.19+.92*pat);
 col+=cold*sunlit*(.08+.14*nd+.22*pat);
 col+=cold*gain*(.025+.82*max(0.,nd)+.44*pat)*(.54+.61*rim);
 col+=gain*edge*.56*pow(rim,2.2)*smoothstep(-.11,.25,nd);
 col+=edge*rim*rim*(.045+.42*sunlit+gain*.19);
 if (kind==1.||kind==4.){
   float crack=ga(sin(4.*strata+.51*sin(dot(v,vec3(7.,2.,10.))))*12.);
   col+=crack*vec3(.23,.28,.41)*(.23+gain*.54);
 }
 if(kind==2.){
    vec2 h=fract(vec2(v.x*6.53595+step(.5,fract(v.y/.266+.25))*.5,v.y/.133)+.5)-.5;
    float u=length(h);
    float arc=ga((u-.31)*26.);
    vec3 ice=mix(vec3(.038,.102,.219),vec3(.39,.93,.95),pat+.19*arc);
    col=ice*(.73+.28*nd+.27*rim+.13*sin(1.37*seed)+.48*gain);
    col+=cold*(.21+.79*gain)*(.18+arc*.34+pat*.28)*(.75+.25*cos(seed));
    col+=edge*ga((u-.12)*8.)*(.14+.46*treble*lit);
    vec3 pane=plate(vec2(.5,0.),.5+.37*(texP.xy-.5)+vec2(.222*sin(seed),.18*cos(seed)));
    col=mix(col,pane,.47)*(.46+.43*sunlit+.31*shade+.28*bounce+.22*gain);
    col+=edge*pow(rim,4.)*.34*shade;
    // Light wells in separate translucent basalt-ice columns. Narrow cores
    // scatter across the top faces, with a longer half-life than the glints.
    float bore=length((texP.xy-.5)*vec2(1.,1.12));
    float group=.5+.5*cos(3.7*seed);
    float stored=.33+.33*residue+.61*hit*group;
    float inner=ga(bore*5.1)*(.41+.59*(1.-texP.z));
    float fold=ga((bore-.32)*19.);
    col+=stored*(.45+.52*group)*(.52+.43*pane.b)*
        (vec3(.08,.71,1.)*(.23+.77*inner+.31*fold)+vec3(.61,1.,.95)*ga(bore*10.));

 }else if(kind==3.){
    vec3 vein=texture(silk,vec2(.5+.37*v.z,.52+.32*v.y+.08*sin(seed))).rgb;
    vec3 growth=plate(vec2(.5),vec2(.48+.15*sin(seed)+.49*(texP.x-.5),.06+.88*texP.y));
    float facet=.63+.37*sin(dot(n,vec3(5.,9.,7.))+seed);
    col=(vein*vec3(.48,.44,.91)+vec3(.07,.026,.12))*(.32+.61*facet+.29*gain);
    col+=mix(vec3(.9,.28,.19),vec3(.29,.87,1.),facet)*(gain+.3*rim)*(.32+.46*pat);
    col+=edge*pow(facet,9.)*(.16+.32*lit+.25*hit);
    col=mix(col,growth,.68)*(.25+.75*facet+.31*sunlit+.27*shade);
    col+=growth*pow(facet,7.)*.44*lit;
    // Diffuse transmission through the mineral roots. A broad backlight
    // picks up individual facets and the far rims, never a stripe on rock.
    float throughRock=beamPower*smoothstep(.1,.86,dot(normalize(P),sun));
    float root=ga((texP.y-.17)*2.2);
    float transmitted=throughRock*(.57+.31*hit+.16*treble)*(.49+.51*growth.b);
    col+=transmitted*(vec3(.33,.47,1.)*(.18+.73*root+.47*facet*facet)
          +vec3(.27,.85,1.)*(.9*rim*rim+.39*pow(facet,5.)+.21*pat));
    col+=pow(rim,3.)*vec3(.34,.68,.98)*(.16+.68*throughRock);
    col+=vec3(.37,.92,.92)*ga(sin(dot(v,vec3(16.,2.,9.))+pat*.53)*14.)*.21;
    col+=vec3(.06,.21,.25)*(.5+.5*cos(vec3(0.,1.94,4.21)+rim*11.+pat*7.));
    if(ember>0.){
        // Repeated reflections in successive mineral growth planes. Shift
        // with the refracted view vector, leaving each lamina in object space.
        vec3 view=refract(normalize(P),n,1./1.52);
        vec3 back=reflect(normalize(P),n);
        float tint=clamp(.5+.5*back.y,.0,1.);
        float plateGlow=0.;
        for(int k=0;k<4;k++){
            float layer=float(k)*.073;
            vec2 xy=texP.xz-.5+layer*view.xy;
            float band=texP.y+.43*abs(xy.x)+.35*abs(xy.y)-.8+layer;
            plateGlow+=ga(band*67.)*exp(-6.*layer);
        }
        float ridge=abs(v.y+.31*v.x+.085*sin(v.x*9.+v.z*4.));
        float flow=ga(ridge*4.7);
        float after=retained*1.92;
        float energy=.16+.13*residue+1.15*throughRock+.32*after;
        float heat=energy*(.13+.87*flow)*(.19+.72*facet+.55*root)*(.92-.36*smoothstep(.72,1.,texP.y));
        float stripe=ga((texP.y+.32*texP.x-.86)*13.);
        float facetShine=pow(max(.0,dot(back,normalize(vec3(-.68,.64,-.38)))),27.);
        vec3 hot=vec3(1.75,.058,.095)*heat+vec3(1.,.48,.095)*heat*heat*.54
               +vec3(1.,.45,.61)*(plateGlow+.57*stripe)*heat;
        vec3 glass=col*(.22+.42*facet)+(.32+.68*tint)*vec3(.032,.059,.13)
                  +(.32+.64*throughRock)*(edge*(.69*pow(rim,5.)+1.7*facetShine)
                  +vec3(.37,.54,.83)*plateGlow*.44);
        col=glass+hot;
    }
 }else if(kind==4.){
    float r=length(v.xy);
    col+=vec3(.27,.71,.98)*kick*ga((r-.515)*11.)*(.48+.57*pat)+edge*snare*ga((r-.59-.065*pat)*47.)*.61;
    float cut=ga((r+.044*pat-.53)*29.);
    col+=vec3(.19,.68,1.)*(cut+.58*line)*(.16+.53*gain);
    col+=vec3(.08,.17,.39)*ga((r-.46)*5.);
    col*=.53+.37*shade+.32*bounce+.35*fissure;
 }else if(kind==5.){
    float s=length(v.xz)+.047*pat+.032*sin(7.*v.x);
    float bevel=.55+.33*sin(s*55.)+.115*cos(s*147.);
    vec3 onyx=plate(vec2(.0,.5),vec2(texP.x,.061+.84*s));
    vec3 layers=mix(vec3(.123,.038,.131),vec3(.95,.36,.14),bevel);
    col=mix(layers,onyx,.79)*(.42+.38*shade+.47*sunlit+.41*gain+.23*bounce);
    col+=vec3(.072,.011,.032)*pat;
    col+=vec3(.69,.83,.97)*ga((s-.57)*32.)*(.54+.67*lit);
    col+=vec3(.09,.56,.79)*ga(s*4.);
    col+=kick*vec3(.76,.47,.22)*ga((s-.42-.044*pat)*22.);
    col+=snare*vec3(.49,.78,1.)*ga((s-.74+.04*pat)*31.);
    // Subsurface heat trapped between agate deposits. The visible seam
    // drives a broad halo on the neighbouring layers and a tighter hot core.
    float seam=s-.595+.045*(onyx.r-onyx.g)+.019*sin(v.z*15.);
    float charge=(.66+.36*residue+.56*kick)*(.44+.32*pat+.15*sin(16.*v.z+4.*pat));
    float spark=ga(seam*57.);
    float inner=ga((s-.045)*6.6);
    float wall=ga(seam*12.);
    col*=.68+.21*pat;
    col*=1.-.36*ga(s*5.);
    hotCore+=charge*(vec3(1.07,.22,.028)*wall*(.45+.49*pat)
                  +vec3(1.66,.74,.18)*ga(seam*35.)
                  +vec3(2.04,1.39,.55)*spark*(.62+.41*pat));
    float rings=.5+.5*cos(97.*s+6.4*onyx.b+1.43*sin(29.*v.x));
    float pool=(.75+.33*snare+.18*residue)*inner*(.16+.45*pat+.29*rings);
    hotCore+=vec3(.026,.21,.34)*ga((s-.14-.03*pat)*88.);
    hotCore+=pool*(vec3(.04,.66,1.42)+vec3(.36,.95,1.27)*ga(s*15.))*(.7+.57*pat);
    hotCore+=vec3(.01,.26,.66)*ga(s*4.7)*(.43+.27*snare);
 }else if(kind==6.){
    col+=cold*(.32+.63*gain)*(.39+.72*pat+.51*rim);
    col*=.52;
 }
 if(ember>0.&&kind==1.){
    float edgeDist=length(v.xy*vec2(1.,1.31));
    col+=vec3(.65,.051,.086)*ga(edgeDist*1.82)*(.19+beamPower)*(.31+.69*pat);
 }
 if(kind==0.||kind==2.||kind==3.||kind==6.){
    col+=vec3(.45,.83,1.)*(mica*(.27+.58*pat)+.37*glint)*(.39+.66*rim+.24*lit);
 }
 // Secondary light from mineral inclusions. Surface roughness,
 // thickness and previous illumination determine the local decay.
 float storedLight=retained;
 float edgeHeat=.14+.41*pat+.35*pow(rim,2.)+.18*line;
 vec3 emission=mix(vec3(.23,.37,.86),vec3(.27,.88,.98),clamp(.24+.75*pat,0.,1.));
 if(kind==5.||kind==6.)emission=vec3(1.,.35,.086);
 if(ember>0.)emission=vec3(.94,.105,.24);
 col+=emission*storedLight*edgeHeat*(.23+.77*shade)*(.33+.44*sunlit+.26*fissure);
 if(kind==0.||kind==1.||kind==6.){
    float gemLike=smoothstep(.22,.84,sin(seed*1.87));
    float vein=sin(strata*2.1+.33*fissure);
    float thermal=(.49+.51*shade)*(.93*beamPower+.83*storedLight);
    vec3 pigment=mix(vec3(.06,.85,1.),vec3(1.,.32,.09),gemLike);
    col+=pigment*thermal*(ga(vein*6.)+.28*ga(vein*2.))*(.74+.61*gemLike);
    float split=vein+.26*dot(refract(normalize(P),n,.76),vec3(.12,.54,.35));
    col+=vec3(ga((split-.1)*12.),ga(split*12.),ga((split+.1)*12.))*thermal*gemLike*(.44+.48*rim);
    col+=vec3(.51,.83,1.)*pow(rim,4.)*lit*(.41+.43*treble);
 }
 col*=.71+.29*shade;
 col+=basalt*secondary*.12;
 if(shot==4 && kind!=0.){
    vec3 incident=ventLight(n,pat);
    float radius=length(v.xz);
    if(kind==6.){
       col+=1.65*incident;
       col+=pow(rim,3.)*(.21+1.2*incident)*vec3(.51,.72,1.);
    }else if(kind==5.){
       col+=incident*.73;
    }else{
       col=shellShade(col,n,sun,shade,pat,rim,gain,incident);
    }
 }
 vec2 uv=sheet();
 for(int j=0;j<6;j++){
    if(extent[j].x<=0.)continue;
    vec2 off=uv-streak[j].xy;
    vec2 dir=streak[j].zw;
    float h=dot(off,dir);
    if(h<0.||h>extent[j].x+.04)continue;
    float invZ=mix(extent[j].y,extent[j].z,min(1.,h/extent[j].x));
    float width=1.55*rad*.265*extent[j].y+.105*h;
    float footprint=ga((P.z-1./invZ)/(.24+width*P.z));
    float dist=dot(off,vec2(-dir.y,dir.x));
    float bend=.038*sin(h*8.+.78*pat+2.4*n.x);
    float caustic=.43*ga(dist/(width*1.57))+.74*ga((dist-bend)/width)+.37*ga((dist+.02-bend)/(.57*width));
    col+=tones[j]*fanPower*smoothstep(0.,.078,extent[j].x+.04-h)*footprint*caustic*smoothstep(.01,.12,h)*exp(-1.05*max(0.,h));
 }
 col=mix(col,vec3(.039,.074,.15),.54*smoothstep(27.,128.,P.z));
 col=min(vec3(.70),col)+.285*(1.-exp(-max(vec3(0.),col-.70)/.285));
 // Keep HDR radiance in the half-float buffer for the mineral glow pass.
 col+=hotCore;
 float density=smoothstep(.07,.56,pat);
 float skin=.19+.6*density+.16*line+.38*rim+.71*rim*rim+.22*abs(nd);
 float crest=beamPower*sqrt(beamPower)*(.63+.37*shade);
 vec3 dye=mix(vec3(.15,.38,1.04),vec3(.25,.96,1.19),density);
 dye=mix(dye,vec3(1.33,.46,.095),smoothstep(.11,.67,col.r-col.b));
 float capacity=1./(1.+1.25*max(col.r,max(col.g,col.b)));
 col+=crest*capacity*(dye*skin+.31*col);

 if(gateLight[0].w>0.)for(int i=0;i<5;i++){
    vec3 d=gateLight[i].xyz-P;
    float r=dot(d,d);
    col+=vec3(.26,.57,1.41)*gateLight[i].w*(.14+.69*abs(dot(n,normalize(d)))+exp(-4.*r))*exp(-.24*r)/(.45+r);
 }
 // Mark the geode separately, retaining depth for outlines.
 frag=vec4(col,(kind==1.||kind==3.)?-.15/P.z:.15/P.z);
}
