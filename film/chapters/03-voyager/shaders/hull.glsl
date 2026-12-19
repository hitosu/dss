in vec2 surfaceUV;uniform sampler2D tiles,receiver;
in vec3 n,P;flat in int id;out vec4 frag;
uniform sampler2D emblem,label,weather;
uniform sampler2DShadow shadow;
uniform mat3 sunview;
uniform vec3 L,E,bounce,lightTint,vent;
uniform bool testGlass;uniform float beacon;uniform float t,beat;uniform vec4 signal,lead;
void main(){
 vec3 N=normalize(n),V=normalize(E-P);if(dot(N,V)<0.)N=-N;
 vec2 st=P.xy+.37*P.z;
 vec3 w=texture(weather,.27*st).rgb;
 float patina=dot(w,vec3(.27,.42,.31));
 vec3 paint=texture(tiles,surfaceUV).rgb;
 if(id==7)paint=texture(receiver,surfaceUV).rgb;
 vec3 col=paint;
 if(id==0)col*=vec3(.79,.79,.71);
 if(id==1)col*=vec3(.31,.35,.43);
 if(id==2)col*=vec3(.85,.86,.94);
 if(id==3)col*=vec3(1.,.96,.74);
 if(id==4)col*=vec3(.97,.97,.99);
 if(id==5)col*=vec3(.35,.86,.98);
 if(id==6)col*=vec3(.24,.61,.74);
 float relief=dot(paint,vec3(.25,.63,.12));
 vec2 grad=vec2(dFdx(relief),dFdy(relief));
 vec3 tx=dFdx(P),ty=dFdy(P);
 vec3 perturb=tx*grad.x/max(.000001,length(tx))+ty*grad.y/max(.000001,length(ty));
 N=normalize(N-perturb*(id==3?.87:.29));
 float ink=0.;
 if(id==0&&N.z>.9){
   vec2 a=(P.xy-vec2(-.865,0.))/vec2(.946,.532125)+.5;
   if(all(lessThan(abs(a-.5),vec2(.5)))){
     vec3 mark=texture(emblem,a).rgb;
     ink=smoothstep(.18,.36,max(mark.b,mark.r));
     col=mix(col,mark*(.85+.62*relief),ink);
   }
   vec2 b=(P.xy-vec2(.43,0.))/vec2(1.58,.321)+.5;
   if(all(lessThan(abs(b-.5),vec2(.5)))){
      float mask=texture(label,b).r;
      col=mix(col,vec3(1.,.899,.67)*(.86+.55*relief),mask);
      ink=max(ink,mask);
   }
   if(abs(P.y)>.31)col*=.45;
   if(abs(abs(P.y)-.29)<.005)col=vec3(.64,.412,.169);
 }
 vec3 H=normalize(L+V);
 float rim=pow(1.-max(.0,dot(V,N)),3.);
 float s=dot(N,L);
 vec3 coord=sunview*(P+.009*N);
 float shade=texture(shadow,vec3(.5+coord.xy/15.,.5-coord.z/18.-.0003));
 float key=shade*(.53*smoothstep(-.02,.068,s)+.35*max(0.,s)+.18*smoothstep(.56,.62,s));
 vec3 lit=col*(vec3(.105,.128,.215)+vec3(1.,.92,.78)*key);
 lit*=.86+.31*patina;
 lit+=vec3(.17,.43,.76)*(.14+.33*rim)*max(0.,dot(N,normalize(vec3(-L.x,-.12,.41))));
 lit+=vec3(1.,.81,.48)*pow(max(.0,dot(N,H)),id==6?72.:29.)*shade*(id==0?.12:id==3?.31+.75*relief:.16+.41*relief);
 if(id==7){
   float y=(P.y-3.09)/.085;
   float cyl=step(.51,surfaceUV.y);
   float cyan=clamp((paint.g-paint.r)*2.,0.,1.);
   float lamp=cyl*step(3.,y)*step(y,4.)*cyan;
   float detail=clamp((paint.g-.14)*1.16,0.,1.);
   float az=atan(P.z,P.x)*1.909859+6.;
   float pick=pow(.5+.5*cos((az-signal.z)*.523599),18.);
   float drive=.42+.29*beat+1.14*signal.y*pick;
   lit*=.79+.19*smoothstep(.02,.13,abs(fract(y)-.5))+.12*relief;
   lit+=vec3(.05,.74,1.)*lamp*(.23+.89*detail)*drive;
   lit+=vec3(.05,.52,.93)*drive*exp(-abs(y-3.5)*2.7)*(.3+.7*rim);
   lit+=vec3(.58,.77,1.)*shade*pow(max(0.,dot(N,H)),64.)*(.11+.41*lamp);
 }
 if(id==5){
   float a=atan(P.z,P.x)*1.909859+6.;
   float hit=pow(.5+.5*cos((a-signal.z)*.523599),18.);
   float cell=.5+.5*cos(6.283185*a*7.);
   float chip=smoothstep(.17,.69,relief+.12*w.r);
   lit+=vec3(.12,.71,1.)*(.32+.31*beat+1.6*signal.y*hit)*(.34+.33*cell+.56*chip);
   lit+=vec3(.19,.37,.5)*rim*chip;
 }
 float wrap=max(0.,dot(N,bounce)*.83+.17);
 lit+=lightTint*wrap*(.19+.84*col+.32*rim)*(1.-.51*key)*smoothstep(6.,13.,t);
 lit+=vec3(1.,.41,.085)*max(0.,dot(N,vent))*(.36+.75*col+1.5*rim)*(.70+1.05*signal.x);
 float dawn=smoothstep(152.04,152.2,t)*(1.-smoothstep(162.,177.,t));
 lit*=1.-.76*smoothstep(142.,145.,t)*(1.-smoothstep(152.04,152.4,t));
 lit+=vec3(1.,.46,.17)*rim*dawn*(.31+lead.x*.23+lead.y*.18);
 if(!testGlass&&id==6)lit+=vec3(.018,.29,.51)*(.42+.5*beat+signal.y);
 if(testGlass){
   vec3 d=P-vec3(P.x>0.?5.83:-3.68,-.26,.67);
   vec3 blue=vec3(.045,.59,1.);
   float b=beacon;
   if(id==6 && d.z>-.001){
      vec2 q=d.xy/.19;
      float r=length(q);
      vec3 glass=normalize(vec3(q*.88,sqrt(max(.02,1.-.77*r*r))));
      vec2 inner=q-.23*V.xy;
      float depth=length(inner);
      float edge=pow(1.-clamp(dot(glass,V),0.,1.),3.);
      float glint=pow(max(dot(glass,H),0.),98.)*shade;
      float arc=exp(-pow(abs(r-.82)*24.,2.))*smoothstep(.18,.75,q.y-.52*q.x);
      float ring=exp(-pow(abs(depth-.58)*31.,2.));
      float core=exp(-depth*depth*6.);
      lit=vec3(.006,.021,.063)+blue*(.15*edge+.16*core+.08*ring+.22*arc);
      lit+=vec3(.73,.93,1.)*(glint*1.22+.76*arc);
      lit+=blue*b*(.41+ring*1.19+core*3.6)+vec3(.81,.97,1.)*core*b*b*3.4;
      vec3 ray=reflect(-V,glass);
      vec3 inside=texture(receiver,vec2(.51,.74)+inner*vec2(.35,.20)).rgb;
      vec3 housing=texture(tiles,vec2(.52,.48)+q*.23).rgb;
      float fres=pow(1.-clamp(dot(glass,V),0.,1.),3.);
      float ridge=exp(-abs(r-.87)*74.);
      float cut=.5+.5*cos(54.*atan(q.y,q.x)+.7);
      vec3 reflectance=texture(weather,.5+.45*ray.xy).rgb;
      float returnLight=pow(max(0.,dot(ray,bounce)),4.);
      lit*=.45+.45*inside.g+.22*housing.b;
      lit+=vec3(.024,.17,.24)*(.24+inside.g)*(.25+core)+reflectance*(.06+.29*fres);
      lit+=lightTint*returnLight*(.32+.4*fres);
      lit+=vec3(.73,.84,.88)*ridge*(.18+.66*cut)*(.19+.42*key+.51*b);
      lit+=blue*ring*(.1+.62*b)*inside.g;
      lit*=1.-.76*smoothstep(.92,.99,r);
   }else if(id==6){
      lit=vec3(.014,.034,.079)+blue*(.16+b*1.26)*(.43+.54*rim)*(.37+.61*relief+.22*patina)+.09*paint*key;
   }else if(length(d)<.48){
      lit+=blue*b*(.14+.86*max(dot(N,normalize(-d)),0.))*exp(-max(length(d)-.19,0.)*14.);
   }
 }
 if(id==0)lit+=ink*.21*col;
 frag=vec4(lit,1.+.02*float(id));
}