uniform sampler2D mothSilk,atlas,grain,hide,enamelCloud,quartz,petals,nacre,whaleFin;
uniform mat3 turn;
vec3 skin(vec2 region,vec2 st){return texture(hide,region+.021+.458*clamp(st,0.,1.)).rgb;}
uniform float bearing;
uniform vec2 starPos,flowerPos;
// Ellipsoidal proxies follow both whorls. Test a ray in the local frame of each petal.
float eclipse(vec3 p, vec3 d, vec3 radii){
   vec3 a=p/radii,b=d/radii;
   float along=-dot(a,b)/dot(b,b);
   float pen=.07+.13*max(0.,along);
   return (1.-smoothstep(.87-pen,1.+pen,length(a+b*max(0.,along))))*smoothstep(.002,.08,along);
}
float shelter(vec3 p,vec3 d,float me){
   float shade=me<0.?0.:eclipse(p,d,vec3(.156));
   for(int k=0;k<12;k++){
      float n=float(k);
      if(n==me)continue;
      vec4 v=hingeAt(n,.51);
      vec3 axis=vec3(cos(v.x),sin(v.x),0.),crossAxis=vec3(-axis.y,axis.x,0.);
      vec3 along=axis*cos(v.y)+vec3(0.,0.,sin(v.y));
      mat3 inv=transpose(mat3(along,crossAxis,cross(along,crossAxis)));
      vec3 root=.104*axis+vec3(0.,0.,.023*mod(n,2.));
      vec3 a=inv*(p-root)-vec3(.423*v.w,0.,.033);
      shade=max(shade,eclipse(a,inv*d,vec3(.41*v.w,.133*(1.-.4*v.z),.054)));
   }
   return shade;
}
vec3 flowerKey(){ return normalize(vec3(starPos-flowerPos,.178)); }

uniform int species;
uniform vec3 keyDir;
uniform vec4 bellWorld;
uniform float radius;
uniform vec2 tune;
uniform float keyGlow;
in vec3 V,local,rest;
in vec3 folds;
in vec3 hideNormal;
in vec2 coordV;
flat in int tag;
out vec4 frag;
void main(){
 vec3 normal=normalize(cross(dFdx(V),dFdy(V)));
 vec3 key=normalize(keyDir);
 float l=dot(normal,key);
 float rim=pow(1.-abs(dot(normal,normalize(-V))),2.);
 vec2 uv=coordV;
 float f=texture(grain,uv*1.8).r;
 vec3 gold=vec3(1.,.664,.21);
 vec3 ice=vec3(.31,.876,1.);
 float level=.57+.15*smoothstep(-.37,-.2,l)+.20*smoothstep(.09,.24,l)+.11*smoothstep(.68,.82,l);
 vec3 col=gold*level;
 if(tag==0){
   vec3 pigment=texture(atlas,vec2(uv.x,.013+uv.y*.469)).rgb;
   col=pigment*(.52+.48*level)+vec3(.02,.07,.12);
   float veins=ga((uv.x-.5-.43*cos(localTime)) *14.);
   col+=vec3(.42,.9,1.)*(.103*veins+.14*rim);
   if(uv.y<.05||uv.y>.957||uv.x>.97)col=gold*(.86+.24*l);
 }else if(tag==1){
   col=mix(vec3(.033,.14,.25),vec3(.19,.81,.74),.31+.21*cos(46.*local.x)+.14*f)*level;
   if(abs(local.z)<.03)col=gold;
 }else if(tag==2)col=gold;
 else if(tag==3)col=vec3(.012,.016,.06);
 else if(tag==4)col=gold*(.93+.36*sin(uv.x*8.-localTime));
 else if(tag==5){
   vec2 a=uv;
   if(length(local.xy)>.78)a=vec2(fract(uv.x*6.),uv.y);
   col=texture(atlas,vec2(.015+.97*a.x,.52+.455*a.y)).rgb*level;
   if(mod(uv.x*48.,1.)<.043)col*=.34;
 }else if(tag==6)col=mix(vec3(.23,.054,.1),gold,level*.88);
 else if(tag==7){
  col=ice*(.44+.73*pulse+rim*.34)+.22*gold;
  if(species==10)col=mix(vec3(.15,.26,.35),vec3(1.,.84,.51),smoothstep(-.8,.8,sin(localTime))*(.51+.49*beat))+ice*beat*.41;
 }
 else if(tag==8){
   col=mix(vec3(.093,.058,.132),vec3(.89,.57,.39),smoothstep(.47,1.07,level)*(.43+.47*f));
   col+=vec3(.33,.61,.95)*(.34*pulse+.17*sustain)*max(0.,normal.x)+vec3(.16,.12,.17)*rim;
 }else if(tag==9){
   float slot=floor(uv.x*.5);
   float a=uv.x-slot*2.;
   float side=sin(6.283185*a);
   float s=uv.y;
   vec2 grainUV=vec2(.045+.91*s,.51+.334*side+.11*sin(2.4*slot));
   vec3 glaze=texture(petals,grainUV).rgb;
   float facing=abs(dot(normal,normalize(-V)));
   vec3 lamp=flowerKey();
   float shadow=shelter(local,transpose(turn)*lamp,slot);
   float nd=dot(normal,lamp);
   vec3 axis=turn*normalize(local);
   float exposed=.5+.5*dot(lamp,axis);
   float day=(.56*smoothstep(-.14,.28,nd)+.44*max(nd,0.))*(1.-.86*shadow);
   float value=(.352+.62*day)*(.69+.49*exposed)*(.82+.18*s);
   vec3 ink=vec3(.014,.028,.093);
   col=ink+glaze*vec3(.92,.97,.89)*value;
   col+=vec3(.032,.101,.101)*day;
   col+=vec3(.134,.045,.078)*max(0.,dot(normal,normalize(vec3(-.69,-.71,.32))))*(1.-day);
   col*=.62+.38*smoothstep(.02,.25,s);
   float seam=ga(side*22.);
   float threads=ga(sin(10.3*side+.88*s)*8.);
   col+=vec3(.42,.75,.79)*(.29*seam+.082*threads+.14*(1.-facing))*(.25+.84*day);
   col+=ice*(.044+.058*pulse+.036*beat)*ga((s-.13)*6.);
   col+=vec3(.32,.85,1.)*.25*smoothstep(.62,.89,nd)*smoothstep(.53,.88,abs(side))*(1.-shadow);
   col=mix(col,ink,.52*smoothstep(.91,1.,abs(side)));
   float v=s-.933+.045*abs(side)+.017*cos(6.*side);
   col*=1.-.66*ga(v*144.);
   if(v>.003)col=mix(vec3(.847,.381,.105),vec3(1.,.895,.44),.73*day+.13*f)*(.48+.28*exposed+.26*day);
 }
  if(tag==10){
   float ribs=cos(142.*uv.x+sin(12.*uv.y));
   col=mix(vec3(.067,.145,.29),vec3(.15,.43,.53),f)*level;
   if(local.y<-.09+.045*sin(5.*local.x))col=mix(vec3(.47,.27,.24),vec3(1.,.84,.54),.43+.55*smoothstep(-1.,-.47,ribs))*level;
   if(abs(local.y-.116-.047*sin(local.x*6.))<.012)col=gold;
   col+=ice*(.17*rim+.14*beat*ga((local.y-.12)*8.));
 }else if(tag==11)col=texture(atlas,uv*vec2(.96,.44)+.02).rgb*vec3(.38,.76,.96)*level+gold*.85*step(.927,uv.x);
 else if(tag==12)col=gold*(.92+.48*beat);
 else if(tag==13)col=vec3(.031,.011,.04);
 else if(tag==14){
   // Six lobes bearing paired branching gastric canals and luminous pearl organs.
   float a=uv.x*37.699112, v=uv.y;
   float depth=smoothstep(.02,.44,v);
   float ink=texture(grain,rest.xz*.68+.5+rest.y*.31).r;
   float theta=a+.19*sin(12.*v+sin(a))+.08*(ink-.5);
   float flute=.5+.5*cos(theta);
   float edge=v+.039*cos(theta*2.)+.012*sin(5.*theta);
   float vein=abs(sin(theta*.5));
   float fork=abs(vein-.62*smoothstep(.24,.84,v));
   float bands=ga((edge-.887)*41.)+.56*ga((edge-.948)*78.);
   float field=smoothstep(-.54,.53,l+.22*cos(theta)-.14);
   vec3 carmine=mix(vec3(.19,.025,.20),vec3(.98,.29,.14),.15+.53*field+.28*ink);
   col=mix(carmine,vec3(.105,.028,.22),depth*(.42*flute+.46*smoothstep(.62,.99,v)));
   col+=vec3(.31,.14,.05)*ga((edge-.53)*6.)*(1.-flute);
   col+=vec3(1.34,.72,.32)*depth*(.29*ga(vein*7.)+.51*ga(vein*30.)+.57*ga(fork*36.)*smoothstep(.3,.59,v)+.44*bands);
   float spot=length(vec2(vein-.82,(v-.76)*3.7));
   col=mix(col,vec3(.16,.021,.18),depth*.44*ga(spot*6.));
   col+=vec3(1.,.81,.39)*(ga(spot*10.)+.68*ga(spot*21.)+.19*ga((spot-.138)*60.))*(.77+.45*beat);
   col+=vec3(1.,.51,.29)*(.37*rim+.13*beat+.25*ga((edge-.77)*15.)*attack);
   if(v>.968)col+=vec3(.69,.33,.08)*(.73+.22*beat);
 }else if(tag==15){
   float arc=sin(6.*atan(rest.z,rest.x)+rest.y*4.);
   col=mix(vec3(.68,.063,.24),vec3(1.,.79,.31),.36+.46*level-.45*rim);
   col+=vec3(1.,.63,.25)*(.29*ga(arc*5.)+.45*attack+.19*f);
 }else if(tag==16){
   float u=uv.x;
   float stripe=.5+.5*cos(6.283185*uv.y*2.+1.3*sin(7.*u));
   float node=ga(sin(22.*u+3.*rest.z)*6.);
   float pulseLine=ga(sin(5.*u-localTime*1.65+rest.z*2.)*2.7);
   col=mix(vec3(.27,.027,.21),vec3(1.,.29,.17),(.27+.58*stripe+.14*f)*level);
   col+=vec3(.96,.69,.31)*(.23*rim+.57*node+.36*stripe*stripe+.76*pulseLine*(.69+.4*attack));
 }
 else if(tag==17){
   col=texture(atlas,vec2(uv.x,.51+.47*uv.y)).rgb*level;
   // Glazed cloisonne set in the chart, with an inset under the brass lip.
   float outer=min(uv.x,1.-uv.x);
   float edge=min(outer/.089,uv.y/.068);
   float w=clamp(fwidth(edge),.01,.65);
   float inlay=1.-smoothstep(.95-w,1.+w,edge);
   float convex=sin(3.14159*clamp(edge,0.,1.));
   vec3 mineral=texture(nacre,.07+.82*uv).rgb;
   vec3 enamel=texture(quartz,.09+.8*uv+.031*mineral.xy).rgb;
   float veins=dot(enamel,vec3(.37,.48,.15));
   float angle=dot(normal,normalize(-V));
   float sparkle=ga((edge-.27-.13*angle)*11.);
   float travel=.5+.5*cos(23.*uv.y-localTime);
   vec3 glaze=mix(vec3(.017,.084,.105),vec3(.061,.55,.53),.24+.53*veins+.21*travel);
   glaze*= (.37+.86*convex)*(.43+.47*level)*(.58+.49*mineral.g+.30*f);
   glaze+=vec3(.43,.84,.76)*sparkle*(.13+.48*max(0.,l)+.16*rim);
   glaze+=vec3(.14,.63,.66)*convex*(.11+.45*pulse)*(.42+.58*veins);
   float trim=1.-smoothstep(.051,.079+w,abs(edge-.88));
   vec3 lip=mix(vec3(.29,.128,.04),gold,.2+.53*level+.14*mineral.r);
   col=mix(col,glaze,inlay);
   col*=1.-.61*ga((edge-1.025)*13.)-.35*ga(edge*11.);
   col=mix(col,lip,trim);
   col+=vec3(.055,.26,.25)*ga((edge-1.13)*2.7)*(.36+pulse);

 }else if(tag==18){
   col=texture(atlas,vec2(uv.x,.52+.455*uv.y)).rgb*level*vec3(.89,.86,.92);
   float line=abs(fract(uv.x*8.)-.5);
   if(line<.083)col=mix(vec3(.037,.075,.14),ice,smoothstep(.36,.57,.42+.28*sin(localTime)-uv.y*.32+beat*.39));
 }else if(tag==19||tag==20){
   col=mix(vec3(.025,.26,.32),vec3(.37,1.,.52),.44+.36*normal.y)*level;
   if(tag==20)col=texture(atlas,uv*vec2(.97,.46)+.018).rgb*vec3(.94,1.,.54)*level;
   col+=gold*(.09+.14*beat)*ga(sin(15.*local.x-localTime*3.)*3.);
   col+=ice*rim*.125;
  }else if(tag==21){
   // Follow elliptical latitude, folding the map at the sides underneath the wings.
   vec3 axes=vec3(.126,.47,.099);
   vec3 shell=normalize(rest/axes);
   float a=atan(shell.x,max(abs(shell.z),.0001));
   float h=asin(clamp(shell.y,-1.,1.))/3.141593;
   vec2 st=vec2(.5+.311*a,.5-h);
   vec3 dye=texture(mothSilk,st).rgb;
   normal=normalize(turn*(shell/axes));
   l=dot(normal,key);
   rim=pow(1.-abs(dot(normal,normalize(-V))),2.);
   float facing=abs(dot(normal,normalize(-V)));
   float arch=abs(shell.z);
   float ribs=.5+.5*cos(39.*h+2.3*(1.-arch));
   float occlusion=smoothstep(.05,.69,arch);
   float sheen=pow(max(0.,dot(normal,normalize(key+normalize(-V)))),12.);
   float jewel=smoothstep(-.02,.16,dye.g-dye.r);
   dye=mix(dye,vec3(.88,.43,.105)*(.35+.72*dye.g+.13*cos(a*12.)),jewel);
   col=dye*vec3(1.04,.98,1.09)*(.33+.79*occlusion)*(.62+.51*facing);
   col*=.87+.13*ribs;
   col+=vec3(.99,.72,.32)*(.37*sheen+.126*ga(a*19.)*occlusion);
 }
 else if(tag==22||tag==23){
   float d=length((uv-vec2(.49,.66))*vec2(1.41,1.));
   col=mix(vec3(.97,.31,.058),vec3(.41,.06,.255),uv.y)*(.74+.31*f);
   col+=.18*texture(atlas,vec2(uv.x,.49-.47*uv.y)).grb;
   col*=1.-.53*ga(sin(uv.x*37.699)*9.);
   col+=gold*.33*abs(sin(47.*uv.x+uv.y*3.));
   if(uv.y>.82)col=vec3(.11,.033,.085)+.12*gold*step(.62,cos(48.*uv.x));
   float arc=d+.013*sin(uv.x*38.+uv.y*4.);
   if(arc<.169)col=gold*(.64+.32*f);
   if(arc<.14)col=mix(vec3(.028,.047,.12),ice,.16+.14*cos(84.*arc+uv.y*7.)+.16*beat);
   col+=gold*.61*ga((arc-.103)*182.)*smoothstep(.46,.66,uv.y);
   if(uv.y>.969)col=gold;
   col*=.63+.37*level;
 }else if(tag==24){
   // The UV follows each cut from girdle to point. Protect far facets against shimmer.
   float part=floor(uv.x*6.);
   float across=fract(uv.x*6.);
   float h=abs(rest.y)/.85;
   float width=min(across,1.-across);
   float small=smoothstep(.07,.39,fwidth(uv.x)*6.);
   float orientation=sign(rest.y);
   float stripe=fract(.389*part+.37*orientation);
   vec2 stone=vec2(.048+.896*h,.06+.37*stripe+.43*across+.096*h);
   vec3 wash=textureGrad(quartz,stone,dFdx(vec2(h,uv.x))*vec2(.896,2.58),dFdy(vec2(h,uv.x))*vec2(.896,2.58)).rgb;
   float vein=dot(wash,vec3(.18,.63,.19));
   vec3 base=mix(vec3(.184,.075,.283),vec3(.933,.267,.562),smoothstep(.19,.52,vein));
   base=mix(base,vec3(1.,.801,.768),smoothstep(.45,.8,vein));
   float sh=.47+.19*smoothstep(-.56,-.32,l)+.27*smoothstep(.01,.12,l)+.12*smoothstep(.5,.77,l);
   float facing=abs(dot(normal,normalize(-V)));
   col=base*sh+vec3(.036,.041,.122)+vec3(.13,.026,.085)*stripe;
   col+=vec3(.28,.135,.195)*ga((h-.63)*3.1)*(.3+.7*facing);
   float d=width-.014;
   vec3 gild=vec3(1.,.79,.68);
   float facetLight=ga((l-.38)*5.);
   col+=gild*facetLight*.19;
   col+=vec3(.82,.628,.76)*ga((d-.05)*25.)*(.17+.51*facetLight)*(1.-small);
   col*=1.-.61*ga(d*40.)*(1.-small);
   col+=vec3(.52,.804,.94)*(.38*pow(1.-facing,3.)+.82*keyGlow)*(.34+.8*vein);
   col+=vec3(.168,.101,.2)*h*h;
   col=mix(col,vec3(.948,.611,.746)*(.66+.26*sh),.28*small);
   if(h>.963)col=mix(col,gild,.55);
   vec3 cap=max(col-.78,vec3(0.));
   col=min(col,vec3(.78))+.22*(1.-exp(-cap/.22));
 }else if(tag==32){
   float face=fract(uv.x*6.);
   float w=abs(rest.y);
   float fine=1.-smoothstep(.10,.44,fwidth(uv.x)*6.);
   vec3 shadowGold=vec3(.29,.121,.116);
   vec3 brass=mix(shadowGold,vec3(.99,.668,.207),.39+.56*smoothstep(-.42,.63,l));
   float noise=texture(grain,vec2(uv.x*6.,rest.y*3.)).r;
   col=brass*(.84+.23*noise);
   col+=vec3(.47,.367,.20)*smoothstep(.052,.059,w);
   col*=1.-.83*smoothstep(.069,.078,w);
   float lozenge=abs(face-.5)*1.5+abs(rest.y)*9.;
   col*=1.-fine*(.76*ga((w-.048)*293.)+.66*ga((lozenge-.415)*23.));
   if(lozenge<.295)col=mix(col,vec3(.048,.158,.216)+vec3(.12,.67,.71)*ga(lozenge*6.),fine);
   col+=vec3(.49,.76,.904)*keyGlow*(.18+.8*ga(lozenge*5.));
 }else if(tag==31){
   // Rotating vitreous enamel. A continuous local surface field avoids an atlas seam.
   vec3 p=normalize(rest);
   vec3 n=normalize(turn*p);
   vec3 view=normalize(-V);
   float facing=clamp(dot(n,view),0.,1.);
   vec3 w=pow(abs(p),vec3(5.));
   w/=dot(w,vec3(1.));
   vec3 g=texture(enamelCloud,vec2(.259,.461)+p.xy*vec2(.225,.394)).rgb*w.z
         +texture(enamelCloud,vec2(.672,.553)+p.zy*vec2(.221,.403)).rgb*w.x
         +texture(enamelCloud,vec2(.556,.513)+p.xz*vec2(.205,.361)).rgb*w.y;
   float paint=dot(g,vec3(.25,.58,.17));
   float foam=smoothstep(.44,.74,paint);
   float keyLight=dot(n,key)+.12*(paint-.39);
   float day=smoothstep(-.22,.33,keyLight);
   float mid=smoothstep(-.06,.025,keyLight);
   vec3 cobalt=vec3(.034,.105,.272);
   vec3 lagoon=vec3(.038,.56,.692);
   vec3 china=vec3(.66,.981,.90);
   vec3 body=mix(cobalt,lagoon,smoothstep(.09,.54,paint));
   body=mix(body,china,.87*foam);
   body+=vec3(.025,.16,.19)*smoothstep(.15,.46,paint);
   col=body*(.55+.26*day+.11*mid)*(.66+.34*smoothstep(.02,.90,facing))+vec3(.014,.077,.126);
   col+=vec3(.032,.173,.179)*max(0.,keyLight)*(.83+.13*beat);
   col+=vec3(.021,.11,.122)*(.3+foam)*(.22+.78*pulse);
   vec3 excess=max(vec3(0.),col-.72);
   col=min(col,vec3(.72))+.225*(1.-exp(-excess/.225));
   // Cyan shell, a warm crescent reflected from the brass cradle, and a broken swatch of light.
   float rimLight=pow(1.-facing,2.35);
   col+=vec3(.16,.70,.81)*rimLight*(.76+.24*day);
   col+=vec3(.81,.51,.19)*ga((facing-.31)*11.)*max(0.,-n.y-.14)*.74;
   vec3 halfDir=normalize(key+view);
   vec3 delta=n-halfDir;
   float chip=length(delta*vec3(.76,1.39,1.))+.038*(.44-paint);
   col+=vec3(.81,.96,.94)*(.81*(1.-smoothstep(.053,.088,chip))+.18*ga(chip*4.9));
   col+=vec3(.78,1.,.95)*.70*ga(length(delta+vec3(.164,.039,.072))*24.);
 }else if(tag==33){
   vec3 p=normalize(rest),n=turn*p;
   float front=clamp(dot(n,normalize(-V)),0.,1.);
   vec3 vein=texture(petals,.5+.41*p.xy).rgb;
   vec3 lamp=flowerKey();
   float lumen=smoothstep(-.34,.68,dot(n,lamp))*(1.-.86*shelter(local,transpose(turn)*lamp,-1.));
   col=mix(vec3(.014,.082,.167),vec3(.06,.391,.458),.18+.78*lumen);
   col+=vein*(.113+.234*lumen)+vec3(.147,.16,.125)*front*front*(.64+.66*beat);
   col*=.79+.16*sin(8.*p.x+4.*p.y)+.22*front;
   float ribs=abs(sin(9.*atan(p.y,p.x)));
   float r=length(p.xy);
   col+=gold*(.73*ga((r-.81)*44.)+.48*ga((r-.68)*16.)*ga(ribs*4.));
   col*=.73+.32*lumen;
   col+=vec3(.63,.95,1.)*(.46+.31*beat)*ga((r-.81)*52.);
   col+=ice*.47*ga(length(n-normalize(lamp+normalize(-V)))*6.);
 }else if(tag>=25){
   col=mix(vec3(.64,.35,.65),vec3(1.,.98,.77),level*.83+.29*rim);
   if(uv.y>.75&&tag==26)col=mix(vec3(.75,.23,.22),gold,beat);
 }

 // Brass gimbals and mineral lenses. Reflections move in view space,
 // mineral inclusions and the patina remain attached to the metal.
 if((species==1||species==2||species==9)&&tag>=5&&tag<=7){
   vec3 eyeDir=normalize(-V);
   vec3 pat=texture(nacre,.5+.41*rest.xy).rgb;
   float patina=dot(pat,vec3(.24,.62,.14));
   vec3 env=texture(enamelCloud,.5+.42*reflect(-eyeDir,normal).xy).rgb;
   if(tag==6){
     float shine=pow(max(0.,dot(normal,normalize(eyeDir+key))),22.);
     float brushed=texture(atlas,vec2(.013+.974*uv.x,.542+.394*uv.y)).r;
     col*=.29+.28*f+.31*patina+.62*brushed;
     col*=.94+.06*cos(uv.x*100.53);
     if(length(rest.xy)>.28&&length(rest.xy)<.36)col+=ice*.19*rim;
     col+=env*(.09+.23*rim)+gold*.54*shine;
   }
   if(species==2&&tag==7){
     float fillet=.5+.5*cos(uv.y*6.28318);
     col=mix(vec3(.018,.13,.16),ice,.16+.47*fillet)*(.38+.73*patina+.35*f+.39*pulse);
     col+=.34*env*rim;
   }
   if(species==1&&tag==5){
     float ang=atan(rest.y,rest.x);
     float idx=floor(ang*3.8197186+.5)*.26179939;
     float d=length(rest.xy-.88*vec2(cos(idx),sin(idx)));
     float top=smoothstep(.001,.02,rest.z);
     col*=1.-top*(.45*ga((d-.032)*336.)+.39*ga(d*35.));
     col+=top*(gold*.42*ga((d-.029)*540.)+vec3(.11,.83,.83)*(.15+.52*pulse)*ga(d*21.));
   }
   if((species==1||species==9)&&tag==7){
     float phi=6.2831853*uv.x,lat=3.14159265*uv.y;
     vec3 q=vec3(cos(phi)*sin(lat),sin(phi)*sin(lat),cos(lat));
     vec3 N=normalize(turn*(q*vec3(1.,1.,1.0833)));
     float face=clamp(dot(N,eyeDir),0.,1.);
     vec3 ray=reflect(-eyeDir,N);
     vec3 cloud=texture(quartz,.5+.29*q.xy+.09*q.z+.052*(transpose(turn)*eyeDir).xy).rgb;
     float stone=dot(cloud,vec3(.3,.5,.2));
     float inner=ga((length(q.xy)-.69)*14.);
     float fleck=ga((stone-.47)*13.);
     float sheen=pow(max(dot(ray,key),0.),16.);
     float window=ga((ray.y-.36+.28*ray.x)*6.)*smoothstep(-.8,.45,ray.z);
     vec3 jewel=mix(vec3(.016,.089,.13),vec3(.09,.84,.79),clamp(.22+.52*stone+.29*dot(N,key),0.,1.));
     col=jewel*(.46+.52*face+.37*fleck)+vec3(.44,1.,.92)*(.23*inner+.32*pow(face,6.)+.21*window);
     col+=texture(enamelCloud,.5+.43*ray.xy).rgb*(.11+.62*pow(1.-face,3.));
     col+=vec3(1.,.96,.79)*(.97*sheen+.16*ga((face-.31)*12.));
     float depth=dot(texture(nacre,.5+.38*q.xy+.048*q.z).rgb,vec3(.29,.61,.1));
     float bead=ga((length(q.xy)-.76)*12.);
     col*=.34+.29*depth+.17*fleck;
     col*=1.-.54*bead;
     col+=vec3(.11,.63,.73)*(.13+.56*pulse)*(.19+.55*face+.32*stone);
     col+=vec3(.53,.90,.87)*(.46*pow(face,11.)+.26*inner);
     col+=vec3(.93,1.,.91)*(.81*sheen+.79*ga(length(ray.xy-vec2(-.45,.41))*3.7)*smoothstep(.05,.61,ray.z));
   }
 }
 bool animal=species==0||species==7||species==8||species==11||species==12||species==14;
 if(animal){
   vec2 blue=vec2(0.),scale=vec2(.5,0.),coral=vec2(0.,.5);
   if(tag==10){
     // Circumferential UVs run from dorsal seam to keel, mirrored on both flanks.
     float s=uv.x;
     float flank=1.-abs(2.*uv.y-1.);
     float head=smoothstep(.78,1.,s);
     float y=flank+.072*sin(5.*s)-.08*head;
     vec2 grainUV=vec2(.075+.86*s,.14+.59*y+.18*s);
     vec3 hideBlue=skin(blue,grainUV);
     vec3 iceblue=mix(vec3(.038,.115,.216),vec3(.14,.52,.62),flank);
     vec3 back=mix(iceblue,hideBlue*vec3(.94,1.20,1.16),.65-.40*head);
     float cheek=ga((flank-.437)*9.)*smoothstep(.749,.843,s);
     back=mix(back,vec3(.065,.151,.238),.65*cheek);
     float lip=.785-.278*head-.059*sin(s*4.);
     float groove=flank-lip;
     float ventral=clamp(groove/max(.07,1.-lip),0.,1.);
     float flutes=ventral*7.+.44*sin(s*6.)+.4*head;
     vec3 pearl=mix(vec3(.26,.43,.51),vec3(.93,.788,.514),.18+.62*s);
     pearl*=.88+.09*cos(6.283*flutes)-.32*ga(sin(3.14159*flutes)*5.);
     col=mix(back,pearl,smoothstep(-.006,.012,groove)*smoothstep(.26,.55,s));
     col*=1.-.81*ga(groove*115.)*smoothstep(.71,.88,s);
     col+=gold*.54*ga((groove-.015)*157.)*smoothstep(.75,.88,s);
     float seam=flank-.30-.031*sin(s*9.);
     col+=gold*.58*ga(seam*168.)*smoothstep(.11,.34,s)*(1.-smoothstep(.68,.85,s));

     col*=.81+.29*level;
   }
   if(tag==11){
     // Fixed distances on the undeformed foil keep flecks round at the taper.
     vec2 d=vec2(rest.x-.413,abs(rest.z)-.26);
     vec2 paint=vec2(.15+.87*dot(d,vec2(-.687,.727)),
                     .46-1.86*dot(d,vec2(.727,.687))+.27*rest.y);
     if(rest.x<-.7)paint=vec2(.12+.95*abs(rest.z),.11+1.12*(-rest.x-.91));
     if(rest.z<0.)paint.y=.91-.81*paint.y;
     vec3 ink=texture(whaleFin,paint).rgb;
     col=ink*vec3(.84,1.23,1.04)*(.86+.22*level);
     float flecks=smoothstep(.10,.23,ink.g-ink.r);
     float margin=rest.x<-.7?uv.y:.5+.5*cos(6.283185*uv.y);
     float pearl=smoothstep(.83,1.,margin)*smoothstep(.06,.42,uv.x);
     col+=vec3(.15,.23,.18)*(.61*flecks+pearl*(.45+ink.g));
     col+=vec3(.08,.18,.16)*smoothstep(.64,.98,uv.x);
     // Spanwise folds. Filter both the ridge and its painted recess at distance.
     float span=uv.x;
     float px=max(fwidth(margin),.0001);
     vec3 across=dFdx(margin)*cross(dFdy(V),normal)+dFdy(margin)*cross(normal,dFdx(V));
     across/=max(length(across),1.e-10);
     float slope=0., line=0., recess=0.;
     for(int j=0;j<5;j++){
        bool border=j==0||j==4;
        float center=float[5](.033,.225,.47,.725,.958)[j];
        float arc=sin(3.14159*span);
        if(!border)center+=arc*(.076-.038*float(j))+.052*sin(4.3*span);
        float d0=(margin-center)*(j==4?-1.:1.);
        float width=border?.014:.009;
        float w=sqrt(width*width+.36*px*px);
        float fade=smoothstep(.04,border?.19:.27,span)*(1.-smoothstep(border?.91:.73,.99,span));
        float weight=fade*width/w*(border?1.:j==2?.84:.61);
        line+=weight*ga(d0/w);
        recess+=weight*ga((d0-.026)/(1.55*w));
        float s=d0/(w*2.8);
        slope+=weight*s*ga(s)*(j==4?-1.:1.);
     }
     normal=normalize(normal+across*slope*1.24);
     l=dot(normal,key);
     col*=1.-.65*recess;
     col+=vec3(.32,.59,.52)*line*(.54+.34*ink.g+.28*max(l,0.));
   }
   if(tag==28){
     float vein=uv.y+.077*sin(uv.x*3.4);
     col=skin(blue,vec2(.12+.74*uv.x,.16+.52*vein+.23*uv.x))*vec3(.96,1.36,1.24);
     col*=.86+.22*level;
     col+=gold*.48*smoothstep(.948,.99,uv.y);
   }
   if(tag==0||tag==1)col=mix(col,skin(blue,uv)*vec3(.85,1.46,1.42),tag==1?.69:.37);
   if(tag==0){
      float z=abs(rest.z);
      float shoulder=z+.04*rest.x*rest.x;
      vec3 back=skin(blue,vec2(.55-.79*rest.x,.16+2.8*z))*vec3(.84,1.46,1.48);
      back+=vec3(.05,.13,.13)*ga((shoulder-.112)*41.);
      back+=gold*.56*ga(z*52.);
      col=mix(back,col,smoothstep(.09,.27,shoulder));
      col*=1.-.33*ga((shoulder-.156)*43.);
      col+=vec3(.20,.44,.38)*ga((shoulder-.185)*68.);
   }
   if(tag==14)col=mix(col,skin(coral,vec2(.5+rest.x*.85,uv.y))*1.14,.21);
   if(tag==35){
      float fold=sin(uv.x*50.26548);
      float socket=ga(fold*1.83)*ga((uv.y-.41)*6.);
      col=mix(vec3(.32,.035,.17),vec3(.98,.34,.18),uv.y);
      col+=vec3(.62,.21,.07)*ga(fold*4.)*(.53+.29*beat);
      col*=1.-.62*socket;
      col+=vec3(.57,.25,.08)*ga(uv.y*24.);
   }
   if(tag==16){
      col=mix(vec3(.41,.045,.107),col,smoothstep(.02,.135,uv.x));
      col+=vec3(.45,.18,.055)*ga((uv.x-.085)*33.)*(.65+.35*beat);
   }
   float plateGloss=0.,plateHeight=0.,ventralMask=0.;
   if(tag==19||tag==20){
     float head=smoothstep(.71,1.13,rest.x);
     float v=1.-abs(2.*uv.y-1.);
     float s=(.972-rest.x)/2.45;
     if(tag==20)v=atan(abs(rest.z),rest.y)/3.141593;
     // Crossfade overlapping samples of the same painted scale rows, always
     // running towards the tail. Explicit gradients keep mip levels continuous.
     vec2 st=vec2(.48+2.86*s+1.28*s*s+.026*sin(v*9.)+.016*sin(s*31.),.11+.76*v);
     vec2 dx=.458*dFdx(st),dy=.458*dFdy(st);
     vec3 a=textureGrad(hide,scale+.021+.458*vec2(fract(st.x),st.y),dx,dy).rgb;
     vec3 b=textureGrad(hide,scale+.021+.458*vec2(fract(st.x+.5),st.y),dx,dy).rgb;
     vec3 scales=mix(b,a,smoothstep(.06,.38,abs(fract(st.x+.5)-.5)));
     float throat=smoothstep(.635,.653,v-.044*cos(s*9.));
     float belly=ga(sin((s+.034*cos(v*3.14))*75.)*5.);
     ventralMask=tag==19?throat:0.;
     float enamel=smoothstep(.045,.39,dot(scales,vec3(.28,.61,.11)));
     plateHeight=mix(enamel,-.46*belly,ventralMask);
     plateGloss=mix(.38+.62*enamel,.085,ventralMask);
     vec3 lacquer=mix(vec3(.042,.145,.193),vec3(.083,.474,.336),smoothstep(.04,.53,v));
     col=mix(lacquer,scales*vec3(1.46,1.65,1.81),.86-.52*head);
     col=mix(col,mix(vec3(.16,.407,.38),vec3(.84,.751,.423),.39+.33*v)*(1.-.42*belly),throat*.88);
     col+=gold*.65*ga((v-.61-.044*cos(s*9.))*117.);
     col+=ice*.32*ga((v-.297-.036*sin(s*39.))*102.)*smoothstep(.06,.15,s);
     col*=.81+.28*level;
     col=mix(col,lacquer,smoothstep(1.15,1.196,rest.x));
   }
   if(species==11 && tag==12){
      float band=.5+.5*cos(uv.y*6.283185);
      col=mix(vec3(.24,.112,.048),gold,.23+.56*level+.21*band);
      col+=vec3(.41,.34,.19)*ga((band-.72)*6.)*level;
   }
   if(tag==20||tag==29){
     vec3 flankColor=col;
     vec3 mem=skin(scale,vec2(uv.x,.2+.66*uv.y));
     col=mix(mem*vec3(1.3,1.61,1.73),gold,smoothstep(.46,.99,uv.y)*(tag==29?.93:.43));
     col+=gold*.36*ga((uv.y-.92)*48.);
     if(tag==20){
        float flute=uv.y+.054*sin(4.*uv.x);
        float cuff=uv.x-.19+.13*pow(abs(2.*uv.y-1.),2.);
        col=mix(vec3(.046,.25,.24),col,smoothstep(-.04,.19,cuff));
        col+=vec3(.16,.33,.28)*ga((cuff-.06)*26.);
        col*=.74+.26*smoothstep(.15,.29,uv.x);
        col*=1.-.44*ga((flute-.47)*21.);
        col+=vec3(.20,.44,.38)*ga((flute-.54)*33.);
        col=mix(flankColor,col,smoothstep(.16,.40,uv.x));
     }
   }
   if(tag==22||tag==23){
     float d=length((uv-vec2(.49,.66))*vec2(1.41,1.));
     vec3 wing=skin(coral,vec2(uv.x,1.-uv.y));
     col=mix(col,wing*(.86+.16*level),.71*(1.-smoothstep(.75,.86,uv.y))*smoothstep(.17,.20,d));
     col*=.51+.49*smoothstep(.015,.16,uv.y);
   }
   if(tag==36){
      vec2 silk=vec2(.5+sign(rest.x)*(.165+.11*cos(6.283185*uv.x)),.5-rest.y*.84);
      col=texture(mothSilk,silk).rgb*(.62+.4*level);
      col+=gold*(.19*ga((uv.y-.37)*22.)+.22*rim);
   }
   if(species==12 && tag==12){
      col=gold*(.41+.48*level+.19*cos(6.283185*uv.y));
   }
   if(tag==25){
      float s=.5-.5*rest.x/.44;
      float h=rest.y/.09;
      float sweep=h-.16*cos(4.7*s)+.10;
      vec3 shell=texture(nacre,vec2(.95-.83*s,.5-.397*sweep)).rgb;
      float belly=1.-smoothstep(-.49,-.42,sweep);
      col=shell*vec3(.94,.92,1.04)+vec3(.067,.048,.12);
      col=mix(col,col.brg*vec3(.57,.44,.76)+vec3(.52,.44,.51),.81*belly);
      col*=1.-.52*ga((sweep+.39)*29.);
      col+=vec3(.84,.55,.32)*.73*ga((sweep+.46)*35.);
   }else if(tag==26||tag==34){
      bool tail=tag==34;
      float s=uv.x,w=uv.y;
      float q=w+.084*sin(3.14159*s)*(1.-w);
      vec2 st=tail?vec2(.12+.83*s,.33+.185*q):vec2(.033+.93*s,.043+.917*q);
      vec3 quill=texture(nacre,st).rgb;
      col=quill*vec3(1.02,.95,1.06)+vec3(.078,.062,.129);
      col*=.78+.19*s+.15*cos(q*3.1416);
      float shaft=q-.135-.032*sin(6.28*s);
      col*=1.-.54*ga((shaft-.021)*86.);
      col+=vec3(.9,.55,.29)*ga(shaft*83.)*.92;
      col=mix(col,vec3(.132,.043,.202),smoothstep(.937,.998,w)*.69);
      if(tail)col+=vec3(.72,.88,.97)*.69*ga((w-.84)*12.);
      else{
         float cell=q*5.+.165*sin(5.*s);
         float dash=ga((fract(cell)-.5)*9.)*ga((s-.73+.045*floor(cell))*61.);
         col+=vec3(.46,.95,.94)*dash*(.59+.23*beat);
      }
   }
   // Rest-space pools of pigment: these stay on the skin when wings fold.
   vec2 q=vec2(rest.x+.36*rest.z,rest.y-.77*rest.z);
   float tide=texture(grain,q*vec2(.63,1.1)+.34).r-.5;
   float brush=texture(grain,q*vec2(1.65,5.3)+.57).r-.5;
   float fleck=texture(grain,q*vec2(4.1,12.4)).r-.5;
   float mottling=.35*tide+.18*brush+.086*fleck;
   float day=smoothstep(-.13,.11,l+mottling*.46);
   float high=smoothstep(.54,.78,l+.35*mottling);
   vec3 wash=vec3(.49,.54,.69)+day*vec3(.31,.22,.077)+high*vec3(.16,.124,.081);
   vec3 shade=mix(vec3(.025,.023,.075),vec3(.052,.089,.115),.5+.5*normal.y);
   float edge=rim*smoothstep(-.24,.56,l+.32)*(.65+.35*high);
   float glint=ga((l-.72+.2*tide)*10.)*smoothstep(.25,.93,rim);
   vec3 surface=col*(1.+mottling)*wash+shade*(.49-.35*day);
   if(tag==19||tag==20){
      // The pigment pools in the grooves. Limit the slope on distant animals
      // so subpixel scale edges cannot sparkle as the spine bends.
      vec3 N=tag==19?normalize(mix(hideNormal,normal,.15)):normal;
      vec3 eyeDir=normalize(-V);
      vec3 dx=dFdx(V),dy=dFdy(V);
      vec3 grad=cross(dy,N)*dFdx(plateHeight)+cross(N,dx)*dFdy(plateHeight);
      grad*=.00145*radius/max(1.e-9,abs(dot(dx,cross(dy,N))));
      N=normalize(N-grad/(1.+10.*length(grad)));
      vec3 ray=reflect(-eyeDir,N);
      float fres=pow(1.-clamp(dot(N,eyeDir),0.,1.),2.4);
      float gloss=plateGloss*(tag==20?.68:1.);
      float rough=mix(.44,.215,gloss);
      vec3 planetDir=normalize(bellWorld.xyz);
      float horizon=length(cross(ray,planetDir))-bellWorld.w;
      float reflected=smoothstep(.08,.42,dot(ray,planetDir))*ga(horizon/rough);
      float sunDist=length(ray-normalize(vec3(starPos/lens,-1.)));
      float keyDist=length(ray-key);
      vec3 sheen=mix(vec3(.32,.85,.68),vec3(.33,.60,1.),smoothstep(.14,.83,fres+.22*tide));
      vec3 spec=sheen*(.53*reflected+.19*ga(keyDist/.55));
      spec+=vec3(1.,.79,.44)*(.76*ga(sunDist/rough)+.29*ga(keyDist/rough));
      surface*=mix(.91,1.08,smoothstep(-.38,.7,dot(N,key)));
      float skyBand=ga((ray.y-.34-.19*ray.x)/.31)*smoothstep(-.55,.65,ray.z);
      surface+=sheen*skyBand*gloss*(.13+.08*plateHeight);
      surface+=gloss*((.53+.81*fres)*spec+sheen*(.16*fres+.052*max(N.y,0.)));
      surface+=vec3(.12,.21,.26)*max(dot(N,planetDir),0.)*(.32+.68*ventralMask);
   }
   if(species==8){
      float spill=ga(length(rest-vec3(0.,.11,0.))*2.72);
      surface+=vec3(1.,.39,.105)*spill*(.51+.27*beat+.17*attack);
      if(tag==14||tag==16){
         vec3 eyeDir=normalize(-V);
         vec3 N=normal;
         if(tag==14){
            float a=uv.x*6.283185;
            float r=.925+.116*cos(localTime)+.045*sin(localTime*2.);
            float v=uv.y*1.8;
            vec3 radial=vec3(cos(a),0.,sin(a));
            vec3 tangent=vec3(-sin(a),0.,cos(a));
            vec3 dome=radial*sin(v)*(.49*(1.+.16*sin(localTime)));
            dome.y=.54*r*cos(v);
            dome+=tangent*.076*sin(6.*a)*uv.y*uv.y;
            N=normalize(turn*dome);
         }
         vec3 reflected=reflect(-eyeDir,N);
         float grazing=pow(1.-clamp(abs(dot(N,eyeDir)),0.,1.),3.);
         float sunArc=length(reflected-normalize(vec3(starPos/lens,-1.)));
         float planetArc=length(cross(reflected,normalize(bellWorld.xyz)))-bellWorld.w;
         float facing=smoothstep(0.,.3,dot(reflected,bellWorld.xyz));
         float blur=tag==14?.054:.19;
         float aa=min(.32,fwidth(planetArc));
         vec3 blue=vec3(.43,.91,1.)*facing*(.77*ga(planetArc/(blur+aa))+.26*ga(planetArc/.19));
         vec3 amber=vec3(1.,.83,.51)*(1.28*ga(sunArc/(blur*1.7))+.52*ga(sunArc/.29));
         float sheen=length(reflected-key);
         vec3 soft=vec3(1.,.76,.63)*(.25*ga(sheen/.20)+.098*ga(sheen/.52));
         surface+=((blue+amber)*(.22+.52*grazing)+soft)*(tag==14?1.:.52);
         surface+=vec3(.15,.11,.14)*grazing;
      }
   }
   surface+=vec3(.98,.67,.37)*(.25*edge+.08*glint);
   if(tag==3||tag==13)surface=col;
   if(species==12){
      if(tag==21){
         vec2 root=vec2(abs(rest.x)-.111,abs(rest.y-.022)-.058);
         float under=ga(length(root/vec2(.039,.071)));
         surface*=1.-.53*under;
      }
      if(tag==36){
         vec3 shield=normalize(turn*normalize(vec3((rest.x-sign(rest.x)*.111)/.032,
                           (rest.y-.022-sign(rest.y-.022)*.058)/.055,(rest.z-.022)/.041)));
         float reflectance=max(0.,dot(shield,normalize(key-normalize(V))));
         surface+=gold*.32*pow(reflectance,12.);
      }
      if(tag==22||tag==23){
         float span=uv.y;
         float fold=.79*sin(localTime-.24*float(tag-22))+.39;
         surface*=1.-(.24+.13*sin(fold))*ga(span*7.5);
         // Fan of tiny overlapping scales. Filter the short fibres in material
         // space, so the distant brood retains a soft sheen without glitter.
         vec3 view=normalize(-V);
         vec3 nap=dFdy(V)*dFdx(uv.x)-dFdx(V)*dFdy(uv.x);
         nap*=sign(dFdx(uv.x)*dFdy(span)-dFdy(uv.x)*dFdx(span));
         nap/=max(length(nap),1.e-10);
         float face=clamp(abs(dot(view,normal)),0.,1.);
         float along=dot(view,nap);
         vec2 fan=vec2(uv.x+.013*sin(span*7.+uv.x*8.),span+.026*sin(uv.x*19.));
         vec2 strand=fan*vec2(400.,109.);
         float resolved=1.-smoothstep(.56,1.65,length(fwidth(strand)));
         vec2 cell=floor(strand);
         vec3 h=fract(cell.xyx*vec3(.1031,.1030,.0973));
         h+=dot(h,h.yzx+33.33);
         float fibre=(fract((h.x+h.y)*h.z)-.5)*resolved;
         float down=texture(grain,fan*vec2(2.64,.64)+.37).r-.5;
         float dust=texture(grain,fan*vec2(6.13,5.37)+.15).r-.5;
         float pile=.43*fibre+.12*down+.10*dust;
         float graze=pow(max(0.,1.-face*face),1.7);
         float sweep=ga((along-.41+.29*cos(uv.x*4.9)+.16*down)/.44);
         float scatter=(.07+.40*sweep+.39*graze)*(.74+.26*abs(dot(key,nap)));
         float eyePatch=length((uv-vec2(.49,.66))*vec2(1.41,1.));
         float mask=smoothstep(.169,.199,eyePatch)*(1.-smoothstep(.945,.97,span));
         vec3 tint=mix(vec3(.91,.42,.34),vec3(.53,.28,.62),smoothstep(.24,.9,span));
         vec3 velvet=surface*vec3(1.12,.78,.90)*(.85+.64*pile);
         velvet+=tint*scatter*(.43+.49*pile)*smoothstep(.01,.31,span);
         velvet+=vec3(.24,.14,.18)*graze*(.41+pile);
         surface=mix(surface,velvet,mask);
      }
   }
   if(tag==12||tag==2||tag==16)surface+=col*.11;
   if(tag==26||tag==34){
      // Directional nacre on the vanes, with ink seams below each overlapping barb.
      float u=uv.x,v=uv.y;
      float vane=9.*v+1.35*u+.36*sin(3.14159*u);
      float detail=1.-smoothstep(.17,.52,fwidth(vane));
      float tip=smoothstep(.13,.45,u)*smoothstep(.15,.32,v);
      float line=fract(vane)-.5;
      surface*=1.-.32*tip*detail*ga(line*8.);
      vec3 refl=reflect(normalize(V),normal);
      float shine=ga((refl.y+.38*refl.x-.17)*2.4);
      vec3 silk=mix(vec3(.33,.71,.93),vec3(1.,.43,.49),smoothstep(-.54,.54,refl.x));
      surface+=silk*(.055+.22*shine+.13*rim)*(.52+.48*day);
      surface+=vec3(.38,.79,.95)*tip*detail*ga((line-.16)*9.)*(.11+.16*shine);
      // Fixed overlapping coverts shade the base of the flight feathers.
      float cuff=u-.012*cos(18.85*v);
      surface*=.69+.31*smoothstep(.09,.19,cuff);
      surface+=vec3(.38,.29,.47)*ga((cuff-.099)*105.)*(.31+.32*day);
      surface*=1.-.24*ga((cuff-.114)*77.);
   }
   if(tag==25){
      float s=.5-.5*rest.x/.44,h=rest.y/.09-.16*cos(4.7*s)+.1;
      float line=h+.183-.08*sin(9.*s);
      float ramp=smoothstep(.027,.073,s)*(1.-smoothstep(.27,.43,s));
      float pick=s*18.+.19;
      float pin=ga((fract(pick)-.5)*4.4);
      float glow=ga((floor(pick)-3.1-bearing*1.42)*.86);
      surface=mix(surface,vec3(.028,.013,.075),ga(line*8.)*ramp);
      surface+=vec3(.38,.94,1.)*ga(line*21.)*ramp*(.31+pin*(.35+.71*glow));
   }
   if(tag==10){
      surface+=mix(vec3(.21,.38,.43),gold,.42)*folds.z*(.42+.37*max(l,0.));
      surface=mix(surface,vec3(.007,.019,.045),smoothstep(.015,.88,folds.y)*.94);
      vec2 joint=rest.xy-vec2(.413,-.114);
      float socket=length(vec2(joint.x/.209,(joint.y-.17*joint.x)/.063));
      surface*=1.-.37*ga((socket-.99)*3.7);
   }
   if(tag==11 && rest.x>-.7)surface*=.61+.39*smoothstep(.025,.17,uv.x);
   if(tag==21||(tag==0 && rest.y>0. && abs(rest.z)<.247)||tag==10||(tag==19 && rest.x>.89)){
      // A recessed field of photoreceptors lies in the hide along the skull.
      // Separate adaption and scanning time per animal, no human sclera or pupil.
      bool whale=tag==10, ray=tag==0;
      float s=whale?(rest.x-.64)/.42:ray?(rest.x-.16)/.293:(rest.x-.894)/.284;
      float y=whale?(rest.y-.020)/.079:ray?(.144-abs(rest.z))/.063:(rest.y-.052)/.061;
      if(tag==21){
         s=(abs(atan(rest.x/.126,max(abs(rest.z/.099),.0001)))-.105)/1.26;
         y=(rest.y-.362)/.048;
      }
      float arch=sin(3.141593*clamp(s,0.,1.));
      float curve=whale?.285*arch-.14*s:ray?.42*arch-.13: .42*arch-.27*s;
      if(tag==21)curve=.42*arch+.46*s;
      float d=y-curve;
      float ramp=smoothstep(0.,.14,s)*(1.-smoothstep(.77,1.,s));
      float cells=whale?7.:ray?4.:5.;
      float pick=s*cells-.03;
      float reach=.41+.32*bearing+.096*sin(.78*t+.26*localTime+1.24*float(species));
      float focus=ga((floor(pick)/cells-reach)*5.4);
      float pane=fract(pick)-.5;
      float line=abs(d)*1.06;
      float mask=1.-smoothstep(.08,.18,line-.11*ramp);
      float seam=ga((d-.236*ramp)*16.);
      float sliver=ga((d+.211*ramp)*16.);
      float cut=smoothstep(.25,.42,abs(pane+.11*d));
      vec3 spectral=mix(vec3(.14,.40,.52),vec3(.40,.97,.96),.24+.76*focus);
      if(tag==21){
         spectral=mix(vec3(.28,.88,.89),vec3(.76,1.,.95),focus)*1.15;
         focus=.48+.52*focus;
      }else if(!whale&&!ray)spectral=mix(vec3(.69,.36,.13),vec3(1.,.87,.46),focus);
      vec3 under=vec3(.014,.034,.084)+.045*vec3(.15,.66,.8)*day;
      float facet=ga((d+.042+.18*pane)*7.)*(1.-cut);
      vec3 optic=under+spectral*facet*(.42+.67*focus);
      optic+=vec3(.8,.97,1.)*ga((d-.022)*18.)*ga(pane*9.)*focus;
      surface=mix(surface,optic,ramp*mask);
      surface+=ramp*sliver*vec3(.238,.227,.154);
      surface*=1.-.57*ramp*seam;
      if(ray)surface+=ga((d+.56-.25*s)*13.)*ramp*spectral*.61;
   }
   // A shoulder before display white keeps warm ridges coloured.
   vec3 knee=max(surface-.69,vec3(0.));
   col=min(surface,vec3(.69))+.28*(1.-exp(-knee/.28));
 }

 if(species==10){
  vec3 p=local;
  float face=abs(dot(normal,normalize(-V)));
  vec3 u=transpose(turn)*normalize(V);
  float cloud=texture(quartz,vec2(p.x*1.34+.5,p.y*.34+.5)+.055*u.xy).g;
  float y=p.y;
  float flake=.5+.5*sin(27.*y+cloud*7.+2.*sin(p.x*14.));
  float vein=ga((p.x+.046*sin(4.*y+localTime*.32))*19.);
  float origin=ga((y-.55*sin(localTime*.31))*3.);
  vec3 scarlet=vec3(.96,.023,.184);
  vec3 ink=mix(vec3(.083,.017,.087),scarlet,.24+.38*cloud);
  col=ink*(.24+.59*abs(l)+.28*flake)+vec3(.14,.036,.135)*rim;
  col+=vec3(1.,.17,.34)*(.16*vein+.21*origin+.31*pow(1.-face,2.));
  col+=vec3(.64,.42,.59)*pow(max(0.,dot(reflect(normalize(V),normal),key)),12.);
  float cell=floor(y*5.+.5);
  vec2 q=vec2(p.x*5.3,fract(y*5.+.5)-.5);
  float rune=ancient(q,cell*5.+2.,clamp(log2(195.*fwidth(y)*5.),0.,3.));
  col+=vec3(1.,.32,.48)*rune*(1.-smoothstep(.50,.65,abs(y)))*(.78+1.25*keyGlow);
  col+=vec3(1.68,.54,.46)*keyGlow*(.61+.6*vein+.29*flake+.39*cloud);
 }
 if(species==13&&keyGlow>0.)col+=vec3(.16,.36,.38)*keyGlow*ga(local.y*2.8);
 if(tune.y>0.){
    vec3 c=mix(vec3(.16,.97,1.),vec3(1.,.756,.18),smoothstep(.32,.75,tune.x));
    if(species==11){
       float k=ga((rest.x+1.08-1.75*tune.x)*5.8);
       col+=k*c*tune.y*(tag==29?1.24:.69);
    }
    if(tag==22||tag==23){
       float side=step(.50,tune.x)*2.-1.;
       float chosen=side*rest.x>0.?1.:.25;
       float d=length((uv-vec2(.49,.66))*vec2(1.41,1.));
       float ribs=ga(sin(37.699*uv.x)*4.);
       col+=c*tune.y*chosen*(.16+.85*ga(d*6.)+.57*ga((d-.166)*73.)+.50*ribs);
    }
 }
 frag=vec4(col,.94);
}


