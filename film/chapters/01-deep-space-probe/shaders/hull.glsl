in vec3 P,N;flat in int id;
uniform sampler2D grain,letters;
uniform sampler2DShadow shade;
float nib(float d,float w){
 float a=max(.0001,fwidth(d)*.64);return 1.-smoothstep(w,w+a,abs(d));
}
float bars(float q,float w){return nib(abs(fract(q+.5)-.5),w)*(1.-smoothstep(.19,.5,fwidth(q)));}
void main(){
 vec3 v=normalize(eye-Q*P),nn=normalize(Q*N);
 if(dot(nn,v)<0.)nn=-nn;
 float side=abs(P.x);
 float theta=atan(P.x,P.z);
 bool wing=id==1;
 bool fin=id==0&&abs(P.z)>1.09;
 float u=wing?side:fin?P.z:theta;
 float y=P.y;
 vec2 g=vec2(u,y);
 float cloud=texture(grain,g*.073).r-.5;
 float scuff=texture(grain,g*vec2(.81,.31)).r-.5;
 float wash=texture(grain,g*vec2(.17,.53)).r-.5;
 float grit=.7*cloud+.51*scuff+.45*wash;
 vec3 lookup=solar(Q*P+.008*nn+.013*sun)*.5+.5;
 float vis=texture(shade,lookup);
 float lit=dot(nn,sun)+.124*grit;
 vec3 ink=vec3(.063,.037,.063);
 float incidence=dot(v,nn);
 vec3 bone=vec3(1.,.837,.58);
 vec3 teal=vec3(.077,.538,.57);
 vec3 red=vec3(.84,.112,.025);
 vec3 base=bone;
 float seam=0.,chips=0.,rivet=0.;
 if(wing){
  float x=(side-.16)/6.2;
  float lead=3.75-5.51*pow(max(x,0.),.47)-.85*x;
  float tail=-3.37+.76*x+.4*sin(3.14159*x);
  float a=lead-y,b=y-tail;
  float band=min(a-.35+.16*x,b-.28);
  float w=band+.27*grit;
  base=mix(bone,teal,smoothstep(.01,.055,w)*smoothstep(.92,1.32,side));
  seam=max(nib(a-.188,.008),nib(b-.149,.009));
  seam=max(seam,.73*nib(a-.418,.005));
  seam=max(seam,bars(side*1.36,.007)*step(.14,band));
  seam=max(seam,.73*bars(y*1.72+.23*side,.008)*step(.1,band));
  rivet=bars(a*10.,.074)*nib(side-2.14,.012);
  chips=step(.0,band)*smoothstep(.13,.33,scuff+.56*cloud)*(.6+.4*step(.0,wash));
  base=mix(base,bone,chips);
  if(side>5.58&&side<5.7)base=red;
 }else if(id==0){
  if(!fin){
   base=mix(red,bone,smoothstep(.139,.153,abs(theta-.14)+.011*grit));
   seam=max(bars(5.*theta/3.141593,.009),.89*bars((y+.047)*1.21,.007));
   float rivetOffset=(P.x>0.&&theta>.5&&theta<.75)?-.066:.066;
   rivet=bars(y*7.,.102)*bars(5.*theta/3.141593+rivetOffset,.022);
   if(y>2.1&&y<3.2&&abs(theta-.93)<.14){
    base=vec3(.08,.16,.21);seam=bars(y*5.,.04);
    if(abs(theta-.93)<.025)base=vec3(.56,.86,.86);
   }
   if(abs(y+.4)<.22&&abs(theta-(P.x>0.?.91:.47))<.105)base=mix(ink,red,bars(y*18.,.28));
   if(abs(y+2.19)<.46&&abs(theta-1.18)<.13)base=mix(ink,bone,bars(y*12.,.16));
  }else{
   seam=max(.74*bars(P.z*1.6,.008),bars(y+.18*P.z,.009));
   rivet=bars(y*8.,.095)*bars(P.z*1.6+.046,.02);
   if(abs(P.z)>2.59&&abs(P.z)<2.73)base=red;
   if(abs(P.z)>2.78)base=vec3(.97,.61,.29);
  }
 }else if(id==2)base=vec3(.14,.109,.146);
 else if(id==3)base=vec3(.86,.498,.213);
 else if(id==7){base=vec3(.42,.35,.31);seam=bars(theta*16./3.141593,.042);}
 float light=.18+.26*smoothstep(-.23,-.16,lit)+.39*smoothstep(.14,.195,lit)+.23*smoothstep(.48,.55,lit);
 vec3 rgb=base*light+vec3(.037,.054,.107)*(1.-light);
 rgb+=vec3(.028,.226,.269)*max(0.,-nn.z)*(.48+.38*grit);
 rgb+=base*(.17*grit+.048*step(.08,grit)-.08*step(grit,-.16));
 float spec=dot(normalize(v+sun),nn);
 rgb+=vec3(.96,.69,.29)*(.18*smoothstep(.8,.84,spec)+.32*smoothstep(.94,.963,spec));
 rgb+=vec3(1.,.85,.43)*smoothstep(.07,.26,lit)*(1.-smoothstep(.024,.22,incidence));
 rgb=mix(rgb*vec3(.38,.49,.67)+vec3(.016,.029,.067),rgb,vis);
 float root=wing?1.-smoothstep(.85,1.65,side):.0;
 rgb*=1.-.38*root;
 float blast=exp(-max(0.,y+3.95)*1.84)*max(.0,-nn.y);
 rgb+=vec3(1.,.36,.033)*blast*(.17+.26*power+.35*sustain);
 // A travelling catchlight across the enamel during the bank.
 float catchlight=exp(-pow(abs((side-.47*y-(t-8.64)*3.27)*2.37),2.));
 if(wing)rgb+=vec3(.47,.34,.13)*catchlight*vis*smoothstep(.65,.76,spec);
 float line=max(.93*rivet,.83*seam);
 float scratches=smoothstep(.28,.42,scuff+.39*wash);
 rgb=mix(rgb,ink,.29*scratches+.71*line);
 // Sparse pencil strokes restricted to shadow shapes. Screen-space angle,
 // object-space anchoring, continuous at 24 fps.
 vec3 av=Q*vec3(0,-1.8,0)-eye;
 vec2 anchor=vec2(dot(av,R),dot(av,U))*lens/dot(av,F);
 vec2 paper=gl_FragCoord.xy-1920.*anchor;
 float key=t*11.7;
 float pencil=bars((paper.x+.85*paper.y)*.074+.083*sin(key*1.43)+grit*.72,.021);
 rgb=mix(rgb,ink,.30*pencil*(1.-smoothstep(.06,.2,lit*vis))*smoothstep(-.05,.079,grit)*smoothstep(.12,.3,incidence));
 if(id==4)rgb=vec3(1.,.47,.085)*(.41+power*.86+sustain);
 if(id==5)rgb=vec3(1.,.61,.126)*(.68+power*.76+sustain);
 if(id==0&&!fin&&P.x>0.){
   vec2 st=vec2((y+2.65)/4.61,(theta-.300)/.314);
   // The painted wordmark occupies y=273..435 in the original 2172x724 mask.
   vec2 inkUV=vec2((st.x-.5)*1.018+.5,(st.y-.5)*.279+.489);
   float m=textureGrad(letters,inkUV,dFdx(inkUV),dFdy(inkUV)).r;
   m=smoothstep(.065,.935,m);
   if(all(lessThan(abs(st-.5),vec2(.5)))){
      rgb=mix(rgb,vec3(.026,.06,.105),m);
   }
 }
 if(mode==2||mode==9)rgb=mix(rgb,rgb*vec3(.27,.42,.61)+vec3(.024,.013,.05),shadowing);
 if(mode>=5)rgb+=vec3(.01,.39,.53)*pow(1.-clamp(incidence,0.,1.),2.)*pulse;
 if(id==1||id==0){
   float rimLight=pow(1.-clamp(incidence,0.,1.),2.);
   rgb+=vec3(.21,.64,.85)*(.36*beat*rimLight+.26*attack*ga((P.y-2.6)*1.83)*max(nn.x,0.));
   if(wing)rgb+=vec3(1.,.38,.075)*sustain*.34*exp(-.8*abs(y+3.2))*max(0.,1.-side*.27);
 }
 frag=vec4(rgb,float(id+1)/10.);
}
