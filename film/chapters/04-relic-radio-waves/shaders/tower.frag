in vec3 P,N,Q;
in float resting;in float D;in vec2 bladeUV;uniform sampler2D cherryLeaf;
flat in int M;flat in float G;
uniform bool mirror;
out vec4 frag;
void main(){
 if(P.y<0.)discard;
 vec3 e=normalize(vec3(eye.x,mirror?-eye.y:eye.y,eye.z)-P);
 vec3 n=dot(N,e)<0.?-N:N;
 vec3 t=abs(normalize(N));t*=t;t*=t;t/=max(dot(t,vec3(1.)),.001);
 vec3 p=Q*.32;
 vec3 paint=texture(alloy,p.yz).rgb*t.x+texture(alloy,p.xz).rgb*t.y+texture(alloy,p.xy).rgb*t.z;
 float R=length(Q.xz);
 if(M<=2||M==5||M==6||M==8||M==9){
  float sc=G>1.5?.67:G>.5?(M==6?4.1:1.27):R>12.?1.18:3.82;
  vec3 u=Q/sc+vec3(.41,.16,.13);
  float leg=floor(atan(Q.z,Q.x)*.95492966+.5);
  if(G<.5&&R<5.&&Q.y<2.75)u+=vec3(.19,.32,.43)*leg;
  vec3 enamel=texture(pylon,u.zy).rgb*t.x+texture(pylon,u.xz).rgb*t.y+texture(pylon,u.xy).rgb*t.z;
  enamel=clamp((enamel-.68)*1.34+.57,.045,1.06);
  float strength=M==6?.29:M==0?.87:.68;
  paint=mix(paint,enamel,strength);
  if(M==8||M==9||(G<.5&&Q.y<1.62)){
   vec3 crust=texture(saltMap,(Q.xz+Q.y*vec2(.66,-.88))*.19).rgb;
   paint=mix(paint,clamp((crust-.51)*1.35+.5,.05,1.),M>=8?1.:.83*(1.-smoothstep(.22,1.62+.36*sin(leg*2.2),Q.y+.31*crust.b)));
  }
 }
 float wear=paint.r*.55+paint.b*.45;
 vec3 color=paint*vec3(1.,.975,.96);
 if(M==1)color=paint*vec3(.75,.58,.42);
 if(M==2)color=paint*vec3(.26,.26,.33);
 if(M==5||M==7)color=vec3(.066,.14,.16)*wear;
 if(M==8)color=paint*vec3(1.1,1.,1.1);
 if(M==9)color=mix(vec3(.27,.14,.22),vec3(.77,.52,.45),noiseAt(Q.xz*2.))*wear;
 float power=0.;
 vec3 hue=honey;
 int idx=clamp(M-10,0,7);
 if(M==6){
  float r=length(Q.xz);
  float phi=atan(Q.z,Q.x)*10.185916;
  vec2 grid=vec2(phi*3.,r*4.);
  vec2 line=abs(fract(grid)-.5)/max(fwidth(grid),vec2(.01));
  float wire=g(min(line.x,line.y)*1.78);
  color=mix(vec3(.24,.22,.31),vec3(.81,.65,.47),.25+.45*wire+.2*hash(vec2(floor(phi),floor(r*1.1))))*wear;
  float h=(r-2.1)/1.015;
  float k=.32*keys(clamp(int(round(h)),0,7),mirror)+1.52*voice(phi/64.+.5);
  power=onAir*(.26+.75*mel.z)*k*g((h-round(h))*4.)*smoothstep(1.2,2.2,r);
  hue=mix(mint,honey,.5+.5*sin(phi*.098));
 }
 vec3 sh=.5+.5*castSun(P+n*.012);
 float lit=1.;
 if(max(abs(sh.x-.5),abs(sh.y-.5))<.497){
  sh.z-=.00044;
  lit=.25*(texture(shadow,sh+vec3(.00019,0,0))+texture(shadow,sh-vec3(.00019,0,0))+texture(shadow,sh+vec3(0,.00019,0))+texture(shadow,sh-vec3(0,.00019,0)));
 }
 float d=max(0.,dot(n,sun));
 float br=lit*(.88*d+.31*smoothstep(.06,.11,d)+.18*smoothstep(.64,.69,d));
 float strengthSun=mix(1.,smoothstep(.002,.19,abs(daylight.y+.06)),lapse);
 br*=strengthSun;
 float rim=pow(1.-max(0.,dot(n,e)),3.);
 float glint=strengthSun*wear*wear*pow(max(0.,dot(n,normalize(e+sun))),24.)*lit;
 vec3 c=color*(mix(vec3(.39,.37,.49),vec3(.095,.13,.26),night)*(.66+.34*n.y)+
    br*mix(vec3(1.02,.72,.46),vec3(.33,.46,.67),night));
 c+=vec3(1.,.69,.43)*glint*wear*.5+rim*vec3(.6,.68,.94)*(.08+.26*br);
 // Blue sky bounce, low rose rim, pool of light below the receiver
 float side=max(0.,dot(n,normalize(vec3(-.86,.39,.31))));
 vec3 skyLight=mix(vec3(.55,.41,.42),vec3(.13,.23,.38),night);
 c+=color*skyLight*side*(.63+.41*rim);
 c+=strengthSun*rim*rim*wear*mix(vec3(1.,.43,.16),vec3(.19,.49,.87),night)*(.08+.75*d)*lit;
 float angle=atan(Q.z,Q.x)/6.283185+.5;
 float sig=voice(angle)*(1.-.9*focusEcho());
 if(G<1.5){
   float bounced=g(P.y*.47)*(.14+.53*answer)*(.31+.66*max(-n.y,0.));
   c+=wear*mix(honey,mint,night)*bounced*(.53+.6*sig);
   if(G>.5){
    float receptor=length(Q-vec3(0,10.65,0));
    c+=wear*honey*onAir*(.12+.68*note.x)*g(receptor*.86);
    c+=wear*mint*sig*onAir*.55*g((R-6.)*.23);
   }else if(R<6.){
    float pool=g((P.y-5.98)*.88)+.56*g((P.y-3.2)*.93);
    c+=wear*onAir*(.19+.92*sig)*honey*pool;
   }
 }
 if(G<.5&&R<5.2&&P.y<3.7){
   float bounce=fronts(R)*exp(-1.02*P.y)*(.4+.6*max(-n.y,0.));
   c+=wear*mix(honey,mint,night)*bounce*(.49+.48*wear);
 }
 if((shot==9||shot==10)&&G<.5&&R<5.3&&M!=7){
   vec3 radial=normalize(vec3(P.x,0.,P.z)+vec3(.0001));
   float incoming=0.;
   for(int j=0;j<4;j++){
     float w=3.+10.6*waveAge[j];
     vec3 L=normalize(radial*(w-R)-vec3(0.,P.y+.08,0.));
     incoming+=g((w-R)/(1.12+.38*P.y))*(.58+.42*keys(j,true))*
       (.26+.74*max(0.,dot(L,n))+.68*pow(max(0.,dot(n,normalize(L+e))),15.));
   }
   vec3 tint=mix(honey,mint,night);
   float under=.14+.86*max(0.,-n.y);
   c+=tint*(.23+wear)*(.56*incoming+.19*under+.055)*exp(-.83*P.y);
   vec3 panel=vec3(clamp(P.x,-2.6,2.6),clamp(P.y,3.93,5.23),3.83)-P;
   c+=mint*(.14+.2*mel.y+.21*voice(.5+P.x*.19))*(.22+wear)*
      (.29+.71*max(0.,dot(n,normalize(panel))))/(1.+5.*dot(panel,panel));
   c+=honey*(.08+.16*wear)*g((P.y-3.23)*2.3)*smoothstep(3.4,4.4,R)*night;
 }
 if(G<.5&&R>12.&&M<3){
   for(int i=0;i<24;i++){
     float a=float(i)*2.39996;
     vec2 v=Q.xz-(16.+float(i)*2.35)*vec2(cos(a),sin(a));
     if(dot(v,v)>.91)continue;
     float h=2.01+mod(float(i),5.)*.18;
     float spill=g((Q.y-h)*2.55)*g(length(v)*1.95);
     c+=mix(mint,honey,float(i%8)/7.)*wear*(.11+.85*key(i%8)+.41*note.x)*spill;
     c+=rim*wear*vec3(.25,.48,.68)*.6;
   }
 }
 if(lapse>.0&&M!=18){
   c+=color*vec3(.16,.29,.39)*(.28+.72*max(0.,n.y))*(1.-night)*lapse;
   c+=fallTint*vec3(.31,.084,.01)*wear*(.16+br);
   float snow=smoothstep(.31,.78,n.y+.38*(wear-.54))*cold;
   if(M<=2||M==8||M==9||M==6)c=mix(c,vec3(.78,.92,1.)*(.57+.47*br-.43*night)*(.76+.33*wear),snow*.92);
 }
 if(G>.5&&G<1.5&&cold>.001&&R>8.6&&Q.y>3.4&&Q.y<4.93){
   float frostNoise=noiseAt(Q.xz*2.6)+.4*noiseAt(Q.xz*15.);
   float lip=smoothstep(9.5-.53*frostNoise,9.94-.26*frostNoise,R);
   float facing=.53+.47*clamp(dot(n,sun),0.,1.);
   vec3 frost=mix(vec3(.34,.6,.82),vec3(.96,.99,1.),.49*frostNoise+.23);
   c=mix(c,frost*(.64+.63*facing-.18*night),cold*lip*.98);
 }
 float hot=.12+.85*mel.y+.66*drums.y;
 c+=bulb*hot*wear*onAir*1.4/(1.+dot(P-source,P-source)*1.8);
 if(G<1.5&&M<7){
  vec3 localLight=G>.5?source-P:vec3(0.,4.63,0.)-P;
  float rr=length(localLight);
  float wrap=.16+.84*max(0.,dot(n,localLight/max(.001,rr)));
  if(G<.5&&rr<8.)c+=honey*wear*wrap*onAir*(.13+.3*mel.y+.21*drums.y)*g((rr-3.)*.54);
  if(G>.5&&M==6)c+=mint*wear*onAir*.19*mel.z;
  if(G<.5&&R<5.)c*=.68+.32*smoothstep(0.,.72,abs(P.y-3.34));
 }
 float ring=length(Q.xz);
 if(M==3)power=(.31+hot*.58+1.24*sig+.41*note.x)*onAir+.026;
 if(M==4){
  float fresnel=.73+.27*pow(max(.0,1.-abs(dot(n,e))),2.);
  float grooves=.85+.15*cos(Q.y*161.);
  power=fresnel*grooves*(1.14+hot*1.6+note.x*1.65)*smoothstep(2.2,3.05,T);hue=bulb;}
 if(M>=10&&M<20){
  float k=keys(idx,mirror);
  float v=idx<4?vox0[idx]:vox1[idx-4];
  hue=mix(mint,honey,float(idx)/7.);
  power=onAir*(.061+.13*mel.z+.46*k+.86*v+1.5*sig+key(idx));
  if(mirror)power+=answer*(.31+.89*k);
  if(length(P.xz)>14.)power+=.86*answer*(.29+drums.x+.31*sin(length(P.xz)*.25-T*2.));
 }
 if(M==7){
  vec2 uv=vec2(Q.x/5.21,(Q.y-4.58)/1.304)+.5;
  vec3 label=texture(signTex,uv).rgb;
  vec2 mark=vec2((uv.x-.5)*1.077+.5,(uv.y-.562)*.869+.516);

  float x=uv.x-.5;
  float y=uv.y-.5;
  c=vec3(.031,.072,.084)*(.66+.55*wear)+mint*.11*g(y*3.)*wear;
  if(T<20.)c+=pow(texture(logo,mark).rgb,vec3(1.85))*1.16*(.87+.13*wear);
  float bars=voice((x+.5)*1.25);
  float xx=abs(fract((x+.5)*15.)-.5);
  c+=mint*bars*g((y+.397)*47.)*(1.-smoothstep(.34,.43,xx));
  float idx=4.*phase;
    float bands[5]=float[5](23.,33.,41.,61.,94.);
    int band=min(3,int(idx));
    float needle=(114.+33.*(mix(bands[band],bands[band+1],smoothstep(.61,1.,fract(idx)))-20.))/3072.-.5;
  float sweep=g((x-needle)*130.)*smoothstep(.12,.21,-y)*(1.-smoothstep(.265,.32,-y));
  if(T>20.){
    int id=clamp(int((x+.46)*8.69),0,7);
    float a=id<4?vox0[id]:vox1[id-4];
    float freq=sin(x*55.+T*5.)+.38*sin(x*133.-T*11.)+.2*sin(216.*x+T);
    float wave=freq*(.022+.125*a+.082*voice(x+.5));
    float beam=y-.071-wave;
    float grid=g(sin(x*31.4)*17.)+g(sin(y*15.7)*13.);
    c+=onAir*(mint*(.075*grid+(.46+.61*mel.y)*(g(beam*105.)+.25*g(beam*29.)))*smoothstep(-.22,-.15,y));
    label*=1.-smoothstep(-.16,-.12,y);
  }
  c+=label*(y>-.12?mix(honey,vec3(.97,.97,.72),.6):mint)*(.8+.34*mel.y+.15*mel.z)*wear+bulb*sweep*1.8;
  c+=mint*.085*g((x-needle)*10.)*g((y+.28)*7.);
 }
 if(shot==13&&M>=10)power+=.38+.75*note.x;
 if(focusEcho()>.5){
   vec3 pattern=mirror?call:reply;
   float beat=max(pattern.x,max(pattern.y,pattern.z));
   if(M!=4)power*=.18;
   if(G>.5){
     c*=.58;
     float rr=length(Q.xz);
     vec3 flash=pattern*exp(-pow(abs(vec3(rr)-vec3(3.,5.8,8.6))*.88,vec3(2.)));
     vec3 tone=flash.x*mint+flash.y*vec3(.32,.5,1.)+flash.z*honey;
     if(M==6||M>=10)c+=tone*(1.88+.72*wear);
     if(M==4)power=1.15;
     if(M==3&&Q.y>9.)power+=beat*1.35;
   }
   if(M==3&&G<.5)power+=.19*beat;
 }
 if(shot==32&&G>.5&&T>=274.36){
   float handover=1.-smoothstep(277.4,279.8,T);
   float lobe=g((abs(Q.x)-5.)*.29)*g(Q.z*.15);
   float part=Q.x<0.?max(s0.x,max(s0.w,s1.w)):max(s2.y,max(s0.z,s1.z));
   c+=mix(honey,mint,step(0.,Q.x))*lobe*handover*(.09+1.13*part+.33*note.x);
 }
 if(shot==20&&T<169.125&&M==18&&length(Q.xz-vec2(16.,0.))<.5){
   float beat=max(call.x,max(call.y,call.z));
   hue=mix(mint,honey,call.x);
   power+=.24+2.5*beat+.5*note.x;
 }
 if(shot==32&&G>.5&&T>=274.36){
   for(int i=0;i<6;i++){
     float hit=strum(i);
     c+=mix(honey,mint,float(i)/5.)*hit*(1.37*g((R-2.1-float(i)*1.015)*4.)+.78*g((Q.y-10.58)*2.));
   }
 }
 if(shot==29&&G>.5)c+=mint*g((R-(T-252.)*11.)*1.5)*(1.65+note.x);
 if(M==18){
   // Fluted Fresnel glass, central discharge, dark gaskets and reflected sky
   int id=int(round((R-16.)/2.35));
   float a=float(id)*2.39996;
   vec2 centre=(16.+2.35*float(id))*vec2(cos(a),sin(a));
   vec2 rad=normalize(Q.xz-centre);
   float x=dot(rad,normalize(e.xz).yx*vec2(1.,-1.));
   float y=(Q.y-(2.01+.18*float(id%5)))/.30;
   float angleG=atan(rad.y,rad.x);
   float flute=cos(56.*angleG);
   float grooves=abs(fract((y+.5)*9.)-.5);
   float fres=.18+.82*pow(abs(x),3.);
   float glass=(.82+.18*flute)*(.76+.24*smoothstep(.01,.18,grooves));
   float load=.54+.42*keys(id%8,mirror)+.78*key(id%12)+.68*note.x+.22*drums.x;
   vec3 emission=mix(mint,honey,float(id%8)/7.);
   if(shot==20&&T<169.125&&id==0){
     load+=1.9*max(call.x,max(call.y,call.z));
     emission=mix(mint,honey,call.x);
   }
   float sourceX=x+.014*flute+.026*sin(y*56.);
   float core=g(sourceX*4.8)*g(2.8*y)+.36*g(2.2*x)*g(3.3*y);
   float band=.38*g((abs(y)-.34)*41.)+.22*g((abs(x)-.76)*18.);
   float edge=1.-smoothstep(.37,.50,abs(y));
   vec3 glassColor=vec3(.022,.075,.098)+emission*(.12+.33*glass)*(1.-.75*fres);
   c=glassColor+vec3(.47,.68,.89)*(.6*g((x+.51)*18.)+.35*g((x-.86)*32.))*(.5+.5*glass);
   c+=emission*(.28*glass+band+1.04*core)*load*edge;
   c+=vec3(1.,.91,.72)*core*load*.79;
   c*=.32+.68*edge;
   power=0.;
 }
 if(shot==20&&T<169.125&&M!=18){
   vec3 toLight=vec3(16.,2.01,0.)-Q;
   float pulse=max(call.x,max(call.y,call.z));
   c+=mix(mint,honey,call.x)*(.13+.76*pulse)*(.14+.86*max(0.,dot(n,normalize(toLight))))/(1.+15.*dot(toLight,toLight));
 }
 // Voice close-up: the beacon lens and annular diffuser illuminate their mounts.
 if(shot==2 && G>.5 && G<1.5 && Q.y>8.){
   vec3 axis=normalize(ant);
   vec3 radial=normalize(P-source-axis*dot(P-source,axis)+vec3(.00001));
   float mu=clamp(dot(normalize(n),e),0.,1.);
   float response=onAir*(.34+.58*hot+1.24*sig+.41*note.x);
   float beacon=1.14+hot*1.6+note.x*1.65;
   float h=Q.y-10.675;
   vec3 amber=vec3(1.,.405,.104);
   if(M==3){
     float v=h/.065;
     float flute=.5+.5*cos(6.283185*angle*84.);
     float edge=1.-smoothstep(.76,.99,abs(v));
     hue=mix(amber,vec3(1.,.82,.48),g(v*2.6));
     vec2 lensUV=vec2(.5+.44*cos(6.283185*angle*6.),.5+.41*clamp(v,-1.,1.));
     vec3 glass=texture(pylon,lensUV).rgb;
     float cut=1.-smoothstep(.02,.067,abs(fract(angle*24.+.5)-.5));
     float inner=.44+.44*glass.g+.23*flute;
     power=response*(.068+edge*(.39+1.83*g(v*2.52)+.19*flute+.39*mu))*inner*(1.-.69*cut);
     hue=mix(hue,vec3(1.,.43,.092),.52*(1.-mu)+.25*cut);
     c+=vec3(.83,.62,.32)*g((abs(v)-.82)*22.)*(.28+wear);
     c+=vec3(.79,.91,1.)*(.11+.76*glass.b)*g((v-.42+.24*mu)*14.);
     c*=.24;
   }else if(M==4){
     float z=(Q.y-12.315)/.125;
     float rib=.5+.5*cos(z*21.);
     float cap=1.-smoothstep(.76,.96,abs(z));
     float filament=g((1.-mu)*6.)*g(z*2.35);
     c*=.17;
     c+=vec3(.66,.86,1.)*(.55*g((mu-.43)*13.)+.36*g((abs(z)-.84)*34.))*(.3+.7*rib);
     hue=mix(vec3(1.,.078,.016),vec3(1.,.81,.39),filament);
     power=beacon*(.07+cap*(.14+.36*rib+1.72*filament+.28*mu));
   }else{
     vec3 dl=source-P;
     float r2=dot(dl,dl);
     float facing=max(dot(n,normalize(dl)),0.);
     float spec=pow(max(0.,dot(n,normalize(e+normalize(dl)))),24.);
     c+=vec3(1.,.13,.038)*beacon*(.16+.72*facing+spec)*(.24+wear)/(1.+r2*6.);
     float dist=length(vec2(h,R-.61));
     float shine=pow(max(0.,dot(reflect(-e,n),normalize(radial*.24-axis*h))),12.);
     c+=amber*response*(.12+.74*wear+shine)*(.28+.72*mu)/(1.+dist*dist*39.);
   }
 }
 c+=hue*power*(.64+.45*wear);
 if(M!=4&&M!=7&&M!=3&&M<10)c*=.97+.03*sin(Q.y*121.+Q.x*76.+Q.z*54.);
 if(M>=20){
  float bark=noiseAt(vec2(Q.x+Q.z,Q.y*4.)*12.);
  float lightSide=lit*strengthSun*max(dot(N,sun),0.);
  vec3 keyLight=mix(vec3(1.,.81,.64),vec3(.42,.56,.89),night);
  if(M==22){
   float light=max(dot(N,sun),0.)*strengthSun;
   float contour=smoothstep(.0,.18,G);
   c=mix(vec3(.33,.43,.61),vec3(.88,.94,1.),.23+.61*max(N.y,0.)+.12*contour)
      *(.64+.56*light-.39*night)*(.82+.18*contour)*mix(vec3(1.),vec3(.86,.96,1.23),night);
  }else if(M==20){
   c=mix(vec3(.055,.021,.046),vec3(.33,.144,.116),bark)*(.43+lightSide)*keyLight;
   c+=cold*smoothstep(.24,.68,N.y+.22*bark)*vec3(.78,.88,1.)*(.39+lightSide)*keyLight;
  }else{
   float seed=fract(G*257.);
   float autumn=smoothstep(51.9+G*1.55,54.2+G*1.55,T)*(1.-smoothstep(80.,91.,T));
   float spring=1.-smoothstep(43.+seed*3.,51.,T)+smoothstep(87.,94.,T)*(1.-smoothstep(139.+seed*4.,157.,T));
   spring+=smoothstep(229.,246.,T)*(1.-smoothstep(259.+G*4.,269.,T));
   autumn=mix(autumn,1.,resting);
   spring*=1.-resting;
   vec2 st=bladeUV;
   float r=length(st);
   float phi=atan(st.y,st.x)+G*6.283;
   float petals=cos(5.*phi);
   float edge=.51+.171*petals-.072*smoothstep(.82,1.,petals)+.011*sin(phi*23.);
   float row=step(.51,seed);
   vec2 texUV=vec2(.50+.5*st.x,.25*(row+.50-.49*st.y));
   float lod=clamp(log2(max(1.,length(fwidth(st))*370.)),0.,5.8);
   vec4 tile=mix(textureLod(cherryLeaf,texUV,lod),textureLod(cherryLeaf,texUV+vec2(0,.5),lod),autumn);
   if(mix(tile.a-.45,4.*(edge-r),spring)<0.)discard;
   vec3 leaf=pow(tile.rgb,vec3(1.35))*(.83+.44*seed);
   vec3 pink=mix(vec3(.74,.12,.26),vec3(1.24,.83,1.01),.35+.65*seed);
   pink*=.93+.07*cos(phi*15.)+.085*smoothstep(.26,.47,r);
   pink=mix(vec3(.57,.048,.14),pink,smoothstep(.04,.32,r));
   pink+=vec3(1.,.66,.18)*(.91*g(r*17.)+.62*g((r-.136)*47.)*g(sin(phi*8.)*2.));
   pink*=1.-.38*smoothstep(edge-.038,edge,r);
   leaf=mix(leaf,pink,spring);
   float scatter=.27+.39*max(0.,N.y)+.29*smoothstep(.01,.24,dot(N,sun));
   c=leaf*(keyLight*(scatter+.75*lightSide)+vec3(.12,.069,.095));
   c+=vec3(1.,.55,.42)*lit*strengthSun*.24*pow(max(0.,dot(-e,sun)),3.);
   float dust=resting*smoothstep(.1,.91,cold)*smoothstep(.36,.9,seed+.33*st.y);
   c=mix(c,vec3(.79,.87,1.)*(.56+.5*lightSide-.41*night),dust);
  }
 }
 float fog=1.-exp(-.0038*max(D-24.,0.));
 c=mix(c,mix(vec3(.72,.49,.5),vec3(.075,.118,.226),night),fog);
 frag=vec4(c,mirror?-D:D);
}

