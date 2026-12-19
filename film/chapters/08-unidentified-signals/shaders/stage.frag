uniform sampler2D fin17;in vec3 smoothN;uniform sampler2D council,silicon,carapace,scree,backdrop8;uniform vec4 lights8[4];
flat in vec3 dimensions27;
in vec3 P,L;flat in int shape8;
in vec2 st;
flat in vec4 mat;
out vec4 pix;
// HIDE27
void main(){
 if(shot==2&&eye.y<0.&&P.y<swell25(P.xz))discard;
 int m=int(mat.x);
 vec3 V=eye-P;
 float z=length(V);V/=z;
 vec3 n=normalize(smoothN);
 
 if(shape8==6&&shot==0){
 vec3 d=normalize(L);
 float h=5.*d.x+t+mat.w,w=7.*d.z-2.*d.y+t*.84;
 vec3 grad=.07*vec3(5.*cos(h)*cos(w),2.*sin(h)*sin(w),-7.*sin(h)*sin(w));
 n=normalize(d-grad+dot(grad,d)*d);
 }
 if(dot(n,V)<0.)n=-n;
 float rim=sat(1.-abs(dot(n,V)));
 float seed=mat.w;
 vec2 uv=tile(st*vec2(3.,1.6)+seed*.41);
 vec3 vor=texture(shell,uv).rgb;
 vec3 a=texture(fiber,tile(L.xy*.31+.46+seed+.12*L.z)).rgb;
 float lod=clamp(log2(389.*max(length(dFdx(L)),length(dFdy(L)))),.15,6.65);
 if(shape8==3){
 vec3 w=pow(abs(n),vec3(4.));w/=max(.001,w.x+w.y+w.z);
 vec3 l=.47+.453*L;
 vor=texture(shell,l.yz).rgb*w.x+texture(shell,l.xz).rgb*w.y+texture(shell,l.xy).rgb*w.z;
 }
 if(shape8==0)a=micro(.5+.36*L,normalize(L),lod);
 vec2 detailUV=tile(vec2(st.x*4.,st.y*1.82)+mat.w*.237);
 vec3 tissue=texture(council,vec2(detailUV.x,.525+.45*detailUV.y)).rgb;
 vec3 trace=texture(council,vec2(detailUV.x,.025+.45*detailUV.y)).rgb;
 if(m==2)vor=mix(vor,trace,.68);
 if(m==1)vor=mix(vor,tissue,.51);
 if(m==0||m==1){
 vec3 w=pow(abs(normalize(L)),vec3(4.));w/=max(.001,w.x+w.y+w.z);
 vec3 q=.5+.423*L;
 vec3 opal=texture(nacre,vec2(q.y,.02+.46*q.z)).rgb*w.x+texture(nacre,vec2(q.x,.02+.46*q.z)).rgb*w.y+texture(nacre,vec2(q.x,.02+.46*q.y)).rgb*w.z;
 if(shape8==1)opal=texture(nacre,vec2(detailUV.x,.022+.45*detailUV.y)).rgb;
 if(m==0)vor=mix(vor,opal,.76);
 else tissue=mix(tissue,opal,.47);
 
 }
 bool adult8=shot==8||(shot>=11&&shot<=14);
 bool giant27=(shot>=1&&shot<=4)||(shot>=8&&shot<=14);
 // Sample in undeformed local length units. A turn around the main
 // ring is about 27 times longer than a turn around its tube.
 bool edge27=giant27&&(shape8==2||(shape8==0&&m==1&&dimensions27.x>2.8*dimensions27.y));
 vec3 edgeMap27=vec3(0.);
 if(edge27){
   vec3 local=L*dimensions27;
   vec3 dir=normalize(L/dimensions27);
   if(shape8==2){
    vec2 angle=2.*pi*st;
    dir=normalize(vec3(cos(angle.x)*cos(angle.y),sin(angle.y),sin(angle.x)*cos(angle.y)/.88));
   }
   vec3 weights=pow(abs(dir),vec3(4.));weights/=dot(weights,vec3(1.));
   vec3 tc=local*1.84+vec3(.36,.57,.81)+seed*.29;
   edgeMap27=weights.x*texture(carapace,tile(tc.yz)).rgb+weights.y*texture(carapace,tile(tc.zx)).rgb+weights.z*texture(carapace,tile(tc.xy)).rgb;
   vec3 grainTC=tc*2.32+.267;
   vec3 fine=weights.x*texture(carapace,tile(grainTC.yz)).rgb+weights.y*texture(carapace,tile(grainTC.zx)).rgb+weights.z*texture(carapace,tile(grainTC.xy)).rgb;
   edgeMap27=.74*edgeMap27+.26*fine;
   tissue=edgeMap27*vec3(1.17,1.14,1.08);
   vor=tissue;
   trace=fine.bgr;
   a=vec3(.2)+.58*fine;
 }
 bool shell27=shape8==3&&m==0;
 bool belly27=giant27&&m==6&&shape8==6;
 bool skin27=giant27&&m<3;
 float alloy27=(m==11||m==12)?1.:0.;
 if(giant27&&m==2)alloy27=smoothstep(111.1,112.38,t);
 float wet27=shot==1?1.:1.-smoothstep(42.,52.,t);
 float rough27=.52;
 float pore=0.;
 if(skin27||belly27||(adult8&&m==7)){
   vec2 skinUV=shape8==3?vec2(st.x*4.+.08*sin(st.y*15.),st.y*2.1):st*vec2(2.,1.36)+.73*seed;
   // Texture follows the articulated limb. Keep both sides of the
   // circumferential seam in the same phase under specular lighting.
   if(shape8==1)skinUV=vec2(st.x*2.,.68*L.y)+seed*.317;
   if(shape8==2)skinUV=vec2(12.,2.)*st+seed*.41;
   vec3 epidermis=texture(carapace,tile(skinUV)).rgb;
   if(belly27||shape8==0){
    vec3 w=pow(abs(normalize(L)),vec3(4.));w/=max(.001,w.x+w.y+w.z);
    vec3 p=.51+L*(belly27?1.59:.78)+.42*seed;
    epidermis=w.x*texture(carapace,tile(p.yz)).rgb+w.y*texture(carapace,tile(p.zx)).rgb+w.z*texture(carapace,tile(p.xy)).rgb;
   }
   if(edge27)epidermis=edgeMap27;
   pore=epidermis.g;
   float grain=smoothstep(.09,.6,pore);
   rough27=mix(shell27?.406:belly27?.42:.546,shell27?.295:belly27?.34:.393,grain);
   if(belly27)n=normalize(n/vec3(1.30,.49,1.15));
   rough27=mix(rough27,max(.255,rough27-.123),wet27);
   rough27=mix(rough27,.275+.077*grain,alloy27);
   vec3 dx=dFdx(P),dy=dFdy(P),a1=cross(dy,n),a2=cross(n,dx);
   float det=dot(dx,a1);
   vec3 grad=(a1*dFdx(pore)+a2*dFdy(pore))*sign(det)/max(1e-8,abs(det));
   float depth27=shell27?.0085:belly27?.005:shape8==1?.0036:.0045;
   if(edge27)depth27=.0032;
   n=normalize(n-mix(depth27,.0009,alloy27)*grad/(1.+.013*length(grad)));
   vor=mix(vor,epidermis*vec3(1.24,1.37,1.49),m==0?.56:.31);
   tissue=mix(tissue,epidermis,.36);
   rim=sat(1.-abs(dot(n,V)));
 }
 float pat=vor.g;
 float tone=mat.y, power=mat.z;
 vec3 color=hue(tone);
 if(tone>1.)color=vec3(.81,.103,.25);
 float light=max(0.,dot(n,sun)),oc=shade8(P+n*.018);
 if(lunar>0.)light=mix(max(0.,dot(n,dayStar)),max(0.,dot(n,normalize(mainMoon))),lunar);
 float spec=pow(max(0.,dot(n,normalize(sun+V))),34.)*oc;
 if(m==0||m==1)spec*=.58+pat*2.8;
 if(skin27)spec=0.;
 vec3 key=mix(vec3(1.44,.98,.64),vec3(.41,.54,1.),night);
 vec3 skyLight=mix(vec3(.32,.25,.29),vec3(.132,.135,.25),night)*(.59+.41*n.y);
 vec3 base=vor*vor;
 vec3 emit=vec3(0.);
 if(m==0){
 base*=.94+.06*cos(st.y*86.+.66*sin(12.*st.x));
 base*=mix(vec3(1.),vec3(.22,.51,.63),tone*.6);
 float flutes=pow(.5+.5*cos(75.398*st.x+.33*sin(13.*st.y)),27.);
 base*=1.-.48*flutes;
 emit=color*(flutes*.16+.07)*power*(.6+a.g);
 }
 if(m==1){base=mix(vec3(.026,.02,.045),vec3(.16,.089,.074),pat*pat);base+=.072*a+.37*tissue*tissue;emit=color*power*(.062+.12*a.g);}
 if(m==2){base=.69*trace*trace+.31*vec3(.6,.27,.073)*pat;spec*=1.83;emit=color*power*.19;}
 if(m==3){
 base=.12*vor;
 float h=.42+.37*pat+.48*a.g;
 emit=color*(power*(h*.72+.71*(1.-rim))+.12*rim)+vec3(.41,.35,.25)*power*power*.095;
 if(shape8==0){
 float density=.28+.49*a.g+.31*light+.36*pow(rim,.81);
 emit=color*power*density+power*.58*a*a+.3*color*power*pow(max(0.,dot(n,V)),6.);
 spec*=.38;
 }
 }
 if(m==4){
 vec3 k=texture(wall,tile(L.xy*vec2(.5,1.5)+.28*L.z+seed)).rgb;
 base=mix(vec3(.13,.042,.044),vec3(.85,.51,.26),sat(k.r*.72+.087*cos(51.*L.y+7.*k.r+L.z*4.)+.23));
 base*=.54+.65*pat;spec*=.09;
 }
 if(m==5||m==6){
 base=a*.49+.022;
 emit=(a*a*1.34+color*(.15+pow(rim,2.)*.88+a.g*.24))*power;
 emit+=color*power*g(length(L.xy-vec2(.13,.05)) *3.2);
 if(m==6)emit*=.38+.48*pow(rim,1.4)+.37*pat;
 }
 if(m==7){
 float ribs=pow(.5+.5*cos(38.*L.x+1.4*sin(9.*L.y)),10.);
 base*=.46;emit=color*power*(.27+1.1*ribs+.77*rim+.56*a.g)*(.25+.87*L.y);
 }
 vec3 c=base*(skyLight+key*oc*light)+emit+spec*key*(.12+.36*pat)+key*pow(rim,3.)*(.06+.43*light)*oc;
 if(skin27){
   // Keratin shields reflect through a clear coat. The folds of the
   // softer skin scatter more light, particularly along the underside.
   vec3 f0=mix(vec3(shell27?.052:.038),vec3(.68,.405,.205),alloy27);
   vec3 bounce=mix(vec3(.42,.185,.083),vec3(.043,.067,.116),night);
   if(shot<=2)bounce=vec3(.063,.26,.29);
   float wrap=sat((dot(n,sun)+.45)/1.45);
   vec3 dermis=base*(skyLight+key*oc*(.71*light+.36*wrap)+bounce*(.34-.32*n.y));
   if(!shell27)dermis+=vec3(.058,.026,.015)*(.31+1.9*pore)*(.32+.68*wrap)*(.87-.42*n.y);
   c=dermis*(1.-.88*alloy27)+emit*(1.-.69*alloy27);
   c+=coating27(n,V,f0,rough27,key,oc)+undercoat27(n,V,rough27,alloy27);
   float sheen=pow(rim,2.9)*(.26+1.43*pore);
   c+=sheen*mix(vec3(.28,.185,.16),vec3(.093,.124,.21),night)*(.48+.52*oc);
 }
 if(m==9){
 vec3 iris=texture(irisMap,vec2(.25,.5)+L.xy*vec2(.227,.454)).rgb;
 c=(.21*iris*iris+color*(.09+.91*iris.g)*power*1.58)*(.39+.61*max(0.,L.z))+.78*spec*key+.24*color*rim*rim;
 }
 if((m==7||m==8)&&shot>=5&&shot<=7){
 vec3 d=normalize(L);
 vec3 w=pow(abs(d),vec3(4.));w/=max(.0001,w.x+w.y+w.z);
 vec3 q=.5+.438*d;
 float y0=m==7?.52:.02;
 vec3 skin=w.x*texture(council,vec2(q.y,y0+.46*q.z)).rgb+w.y*texture(council,vec2(q.x,y0+.46*q.z)).rgb+w.z*texture(council,vec2(q.x,y0+.46*q.y)).rgb;
 float vein=pow(skin.g,1.5);
 c=skin*skin*(.46+1.65*light*oc)+color*(power*(.071+vein*2.74)+pow(rim,2.6)*.49)+spec*key*.42;
 }
 if(shot>=5&&shot<=7){
 vec3 R=reflect(-V,n);
 vec3 env=textureLod(irisMap,vec2(.75,.5)+R.xy*vec2(.234,.46),m==8?1.:4.).rgb;
 vec3 bounce=vec3(0.),highlight=vec3(0.);
 for(int i=0;i<4;i++){
  vec3 l=lights8[i].xyz-P;
  float dd=dot(l,l);
  if(dd<.32||lights8[i].w<.01)continue;
  vec3 e=(i==0?flame:i==1?vec3(1.,.043,.14):i==2?ice:vec3(.53,.84,1.))*lights8[i].w/(.55+dd);
  bounce+=e*max(dot(n,normalize(l)),0.);
  highlight+=e*pow(max(dot(R,normalize(l)),0.),m==8?64.:9.);
 }
 if(m==7)c=c*(.62+.36*light)+env*env*(.06+.36*rim)+bounce*.19+.56*highlight;
 if(m==1||m==2)c+=.19*bounce+.25*highlight+.13*env*rim;
 if(m==7){
   float sub=pow(max(0.,dot(-n,sun)),1.4);
   c+=color*(.055+.52*power)*sub*(.16+2.1*tissue.g*tissue.g);
   c+=env*pow(rim,2.)*.24;
 }
 if(m==8||m==10)c+=vec3(.25,.71,1.)*max(0.,power-.9)*(.075+.15*rim);
 if(m==8){
 vec3 w=pow(abs(L),vec3(12.));w/=max(.00001,w.x+w.y+w.z);
 vec3 q=.5+.475*L;
 vec3 chip=w.x*texture(silicon,q.yz).rgb+w.y*texture(silicon,q.xz).rgb+w.z*texture(silicon,q.xy).rgb;
 float strip=g((R.x+.21*R.y+.28)*19.)+g((R.y-.47)*36.);
 c=chip*chip*(.78+light+power*.24)+env*env*(.51+1.28*rim)+vec3(.44,.79,1.)*strip*.94+highlight*3.6+.12*bounce;
 }
 if(m==10){
 float r=length(L.xy);float ang=atan(L.y,L.x);
 float iris=r*cos(mod(ang,pi/4.)-pi/8.);
 c=env*env*.52+vec3(.24,.78,1.)*(g((iris-.52)*33.)+.55*g((r-.91)*28.)+g(r*4.)*power*2.)+highlight;
 }
 }
 if(m==6&&shape8==6)c=cytoplasm(L,V,n,color,power,seed,lod);
 if(m==1||m==2||m==0)c+=color*power*(.08+.22*pat)*(.35+.65*rim)*(1.-.88*alloy27);
 if(shot<5||(shot>=8&&shot<=14)){
  vec3 spill=skin27?local27(P,n,V,.053,rough27,alloy27):direct8(P,n,V,m==6?.84:.053);
  if(m==6){
   c*=.69;
   c+=spill*(.51+.56*a.g);
   if(belly27){
    // Leave the cyan organ visible below a thin, pebbled skin.
    vec3 film=coating27(n,V,vec3(.049),rough27,key,oc);
    float plates=smoothstep(.07,.56,pore);
    c=c*(.41+.72*plates)+film+vec3(.19,.145,.074)*(.24+plates)*sat(-n.y);
   }
   if(shot>0)c+=vec3(.026,.36,.54)*(.52+1.2*a.g)*(.22+.78*g((L.y+.83)*3.))*(.78+.28*power);
  }else if(m==3&&shape8==0)c+=color*(.68+1.4*power)*(.36+.79*a.g);
  else c+=spill*(.85+base+.49*pat)*(adult8?1.43:1.);
 }
 if(adult8){
  if(m<3||m==7){
   vec3 bounce=vec3(.006,.235,.34)*(1.-smoothstep(.72,2.2,P.y))*(.22+.78*max(0.,n.y));
   float back=pow(max(0.,dot(n,normalize(vec3(.58,.57,-.8)))),3.);
   c+=.35*base*bounce+vec3(.41,.51,.92)*back*(.19+night*.38)*(.26+pore);
   c+=vec3(1.,.52,.21)*pore*pore*power*.49;
  }
  if(m==3&&shape8==0)c+=color*(1.32*power+.4)*g(length(L.xy)*1.65);
 }
 if(m==3&&shape8==0&&(shot<=4||(shot>=8&&shot<=14))){
   vec3 refl=reflect(-V,n),into=refract(-V,n,.685);
   float F=.043+.957*pow(rim,5.);
   vec3 vault=textureLod(sky,clamp(.5+refl.xy*.49,.01,.99),1.).rgb*mix(vec3(1.2),vec3(.21,.32,.61),night);
   if(shot<=1)vault=textureLod(oceanLight,.5+refl.xy*.49,1.).rgb;
   vec3 inner=textureLod(fiber,tile(.5+.35*(L.xy+.72*into.xy)+seed*.39),1.).rgb;
   float core=smoothstep(.42,.94,1.-rim);
   float gleam=g((refl.y-.48+.17*refl.x)*13.)*g((refl.x+.37)*1.92);
   float spark=pow(max(dot(refl,sun),0.),124.)*oc;
   vec3 bulb=c*(.13+.41*core)+color*(.16+.87*power)*(.16+core)*(.49+inner.g);
   c=mix(bulb,vault,F)+.24*vault+vec3(.75,.9,1.)*(1.75*gleam+.54*g((refl.y+.63)*33.)+.31*g((rim-.69)*25.))+3.8*key*spark;
 }
 if(shot==8&&m==3&&abs(seed-3.)<.01&&abs(P.x)<.073&&P.z>1.77&&t<109.25){
   vec2 pos=gl_FragCoord.xy/vec2(textureSize(backdrop8,0));
   float r=length(L.xy);
   float glide=smoothstep(107.68,108.98,t);
   float zoom=1.+glide*(.57+.78*r*r);
   vec2 q=(pos-.5)*zoom;
   vec3 net=textureLod(backdrop8,.5+q,log2(zoom)).rgb;
   float mask=1.-smoothstep(.33,.498,length(q*vec2(1.778,1.)));
   float aperture=1.-smoothstep(.52,.82,r);
   float gate=smoothstep(107.68,107.98,t);
   vec3 glass=vec3(.07,.73,1.)*(.35+.18*pat)*g((r-.49)*17.)*gate;
   float w=mix(1.,mask*aperture,gate)*(1.-smoothstep(108.32,109.24,t));
   float streak=textureLod(fiber,tile(L.xy*.95+.17),1.4).r;
   c*=mix(1.,.36+.45*streak,gate*(1.-smoothstep(108.56,109.22,t)));
   c=mix(c,net,w)+glass+vec3(.16,.76,1.)*g((t-108.76)*5.)*(.45+pat);
 }
 if(m==13){
   // Let the crown peter out on the sloping beach instead of cutting
  // every splash on the old, straight shoreline.
  float freeboard=P.y-swell25(P.xz);
  if(P.y<beach25(P.xz)||freeboard<-.008)discard;
   vec2 screen=gl_FragCoord.xy/vec2(textureSize(backdrop8,0));
   vec4 bg=textureLod(backdrop8,screen,0.);
   vec2 v=P.xz+vec2(.63,-.27)*P.y;
   vec3 bubbles=textureLod(fiber,tile(v*2.1+vec2(P.y*2.6,power*.53)),.8).rgb;
   vec3 noise8=textureLod(wall,tile(3.6*v+P.y*1.7-power*.69),1.).rgb;
   float lace=clamp(1.25*bubbles.g+.91*noise8.r,.0,1.);
   bool crown=shape8==9;
   vec3 N=normalize(n+vec3(bubbles.r-.34,noise8.g-.44,bubbles.b-.36)*.84);
   float face=abs(dot(N,V));
   vec3 R=reflect(-V,N);
   vec3 T=refract(-V,N,.751);
   vec2 delta=(view*(T+V)).xy*vec2(.5625,1.)*(crown?.022:.002);
   vec4 under=textureLod(backdrop8,screen+delta,0.);
   if(under.a<z-.01)under=bg;
   vec3 overhead=textureLod(sky,clamp(.5+.47*R.xy,.01,.99),1.6).rgb;
   float fres=.021+.78*pow(1.-face,4.);
   vec3 wet=mix(under.rgb*vec3(.87,.98,1.),overhead,fres);
   float foam=crown?smoothstep(.62,1.,lace)*smoothstep(.012,.14,freeboard):.38;
   if(crown&&P.y>.04&&noise8.r+.45*bubbles.b<.29+P.y*.77)discard;
   float glint=pow(max(dot(R,sun),0.),85.)+g((R.y-.53)*15.)*.43;
   wet=mix(wet,vec3(.66,.86,.93)*(.62+.57*noise8.g),foam*.71);
   wet+=vec3(.84,.97,1.)*(glint*.62+.21*pow(1.-face,3.));
   float coverage=crown?smoothstep(-.002,.034,freeboard)*smoothstep(.24,.69,lace+.25-.93*P.y):.79;
   pix=vec4(mix(bg.rgb,wet,coverage),mix(bg.a,z,coverage));
   return;
 }
 if(m==16){
   vec3 grain=texture(scree,tile(P.xz*.184)).rgb;
   float wash=sin(19.*P.z+sin(4.*P.x)+2.*grain.r);
   c=vec3(.78,.292,.165)*(.42+.72*grain.r+.097*wash)*(.37+1.13*light*oc);
   c*=mix(vec3(1.),vec3(.16,.24,.61),night);
 }
 if(m==14){
   if(P.x<.01)discard;
   vec3 sand=texture(scree,tile(P.xz*.31)).rgb;
   c=vec3(.68,.28,.14)*(.35+1.2*sand.r)*(.32+light*oc);
 }
 if(giant27&&(m==11||m==12)){
   vec2 chipUV=tile((m==11?st:normalize(L).xy*.45+.5)+seed*.173);
   vec3 chip=texture(silicon,chipUV).rgb;

   float edge=m==11?min(.5-abs(st.x-.5),.5-abs(st.y-.5)):1.-rim;
   float weld=g((edge-.032)*87.);
   float trace8=g((st.x-.5)*68.)+.32*g((st.x-.36)*110.)+.32*g((st.x-.64)*110.);

   vec3 ice8=vec3(.40,.74,1.);
   // Brushed inlays have a conductor response. The edge is more
   // polished than the recessed etched circuitry.
   float polish=smoothstep(.13,.69,chip.g+.12*weld);
   rough27=.335-.108*polish+.025*cos(14.*seed);
   vec3 f0=mix(vec3(.42,.50,.575),vec3(.78,.815,.86),polish);
   f0*=mix(vec3(.82,.92,1.),vec3(1.,.92,.76),.5+.5*cos(seed*16.));
   c=coating27(n,V,f0,rough27,key,oc);
   c+=f0*(.073+.14*polish)*mix(vec3(.86,.91,1.),vec3(.32,.43,.64),night);
   c+=.46*local27(P,n,V,.018,rough27,1.)*f0;
   c+=.098*chip*chip*(.38+light*oc);
   if(m==11)c*=.28+.72*smoothstep(.0,.051,edge);
   c+=mix(ice8,color,.38)*(.21+power)*(.22*weld+.46*trace8+chip.b*chip.b*.19)+weld*key*.097;
 }
 // Paired tendon sheaths. Negative seeds are whole turns, so the
 // new material stays registered to the original cable profile.
 if(giant27&&shape8==1&&seed< -6.&&(m==2||m==3)){
   vec2 tubeUV=vec2(2.*st.x,.67*L.y+seed*.31);
   vec3 strand=texture(fiber,tile(tubeUV)).rgb;
   vec3 cuticle=texture(carapace,tile(tubeUV*vec2(1.,.43))).rgb;
   float thread=.5+.5*cos(37.699*st.x+1.53*L.y+.85*strand.g);
   float channels=.18+.82*smoothstep(.13,.69,strand.g+.14*thread);
   float ties=g(sin(8.3*L.y+.24*cuticle.r)*5.);
   float ends=smoothstep(.0,.54,min(L.y,6.-L.y));
   vec3 sheath=(.045+.45*cuticle*cuticle)*vec3(.58,.36,.31);
   vec3 R=reflect(-V,n);
   vec3 env=textureLod(sky,clamp(.5+.48*R.xy,.01,.99),1.5).rgb;
   vec3 pigment=m==3?color:vec3(.85,.49,.21);
   vec3 under=pigment*(.16+.85*power)*channels*(.18+.72*thread)*(.44+.56*ends);
   c=.24*c+sheath*(.26+light*oc)*key+under*(m==3?.87:.19);
   c*=1.-.43*ties;
   c+=coating27(n,V,vec3(.055)+.082*cuticle,.27+.16*ties,key,oc)+env*(.04+.19*rim*rim);
   c+=.52*direct8(P,n,V,.07);
 }
 if(shape8==1&&m==3&&seed>=200.){
   vec3 stria=textureLod(carapace,tile(vec2(st.x*1.9,L.y*.42)+seed*.19),.6).rgb;
   float band=.5+.5*sin(16.*L.y+seed+6.*stria.g);
   c=mix(c*.24,color*(.06+.65*power),.22+.51*band)*(.32+2.2*stria.g)+stria*.35;
   c+=vec3(.53,.85,1.)*(pow(rim,4.)*.45+pow(max(dot(n,normalize(V+vec3(.25,.6,.45))),0.),22.)*.78);
 }
 if(m==15){
  vec2 tc=vec2(.5+.44*L.x+.032*sin(4.*L.y+seed),.028+.944*L.y);
  vec3 film=texture(fin17,tc).rgb;
  vec3 ref=reflect(-V,n);
  vec3 water=textureLod(oceanLight,.5+.48*ref.xy,1.8).rgb;
  float thin=smoothstep(.14,.91,L.y);
  float veins=film.r*film.r;
  float fres=.047+.8*pow(rim,3.);
  float sunray=pow(max(dot(ref,sun),0.),79.);
  c=film*film*(.34+light*oc*1.41+thin*.5)+water*(fres+.22*thin)+ice*(.14*thin+.3*rim*rim);
  c+=vec3(1.,.68,.23)*veins*(.37+.36*power+.63*thin)+sunray*vec3(1.,1.6,2.)*oc;
  c+=.66*direct8(P,n,V,.08);
 }
 if(belly27){
   float angle=6.2831853*st.x;
   float gap=(1.214+.012*cos(12.*angle)+.006*sin(6.*angle+.7))*(2.*st.y-1.)*(.22+.78*(2.*st.y-1.));
   float blend=smoothstep(.0,.135,gap);
   vec3 mantle=texture(carapace,tile(.74*L.xz+.36)).rgb;
   c=mix(vec3(.036,.011,.009)+.15*mantle*mantle+.05*c,c,blend);
 }
 if(shot==0&&m==6){
  float glint=g((rim-.61)*8.);
  c+=.74*hit19*(vec3(.32,.84,1.)*(.13+.73*glint)+color*(.32*rim+.16*pat));
 }
 if(shot==1){
  float pool=.5+.25*sin(6.*P.x+P.z+1.04*t)+.25*sin(P.x*2.-P.z*4.2-t*.62);
  float glint=pow(pool,5.)*max(n.y,0.);
  c+=ice*(.16*light+.32*pow(rim,3.)+.57*glint)*(.38+pat);
  c*=vec3(.69,.91,1.);
 }
 if(shot==0||shot==1||shot==5||shot==6||shot==7){
 vec3 mist=shot<2?vec3(.009,.145,.177):vec3(.045,.009,.055);
 c=mix(c,mist,1.-exp(-.058*max(0.,z-3.)));
 }else c=foggy(c,z);
 if(shot==12||shot==13||shot==14){
 // In the ensemble the shell already gets its own part from life8.
 float energy=(shot==14||(shot==13&&distance(P.xz,vec2(-4.,1.))>2.9))?0.:notes[int(mod(floor(st.x*12.),12.))];
 float emission=energy*(.54+.87*pat)*smoothstep(1.35,4.8,P.y);
 if(m!=4)c+=color*emission*(.56+.59*rim);
 if(m==0||m==1){
 float wave=.46+.42*sin(6.283*st.x+seed);
 c+=color*(.12+.35*energy)*g((L.y-wave)*9.)*(.18+.81*pat);
 }
 }
 if(active17!=0){
  vec3 spill=light17(P,n,V,m==4||m==16?.12:alloy27>.5?1.18:skin27||belly27?.84-.71*rough27:.51);
  vec3 albedo=m==4||m==16?(.31+base*2.6)*(.49+pat):(.36+.72*vor+.72*base);
  if(alloy27>.5)albedo=vec3(.77,.84,.92)*(.68+.45*pat);
  if(m==16)albedo=vec3(.61,.47,.38)*(.65+.56*pat);
  if(m==4){
    float stone=dot(albedo,vec3(.35,.51,.14));
    albedo=mix(vec3(stone),albedo,.09);
    // Roll off specular peaks together, so the reflected hue survives tonemapping.
    vec3 energy=albedo*spill;
    spill/=1.+.19*max(energy.x,max(energy.y,energy.z));
   }
  c+=spill*albedo*exp(-(m==4?.012:.026)*max(z-8.,0.));
 }
 c=wind18(c,-V,z);
 if(any(isnan(c))||any(isinf(c)))c=vec3(.08,.038,.023);pix=vec4(c,z);
}
