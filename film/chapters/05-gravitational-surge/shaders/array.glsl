uniform sampler2D blanket,optics,valley,rangeMap;
vec3 panel(vec2 st){
 return textureLod(rangeMap,vec2(.51,.01)+vec2(.48,.98)*clamp(st,0.,1.),.36).rgb;
}
float planeWave(vec2 q,float speed,float age){
 float a=dot(q,vec2(.87,.493))+speed*age;
 float w=speed*.143;
 return g(a/w)+.42*g((a-speed*.26)/(.53*w))+.22*g((a-speed*.44)/(.77*w));
}

float u,t;
vec3 R=vec3(1.,.25,.063),B=vec3(.14,.77,1.);
vec3 skyLight=vec3(-.82,.52,.23);
vec3 flash(vec2 p,vec3 h,float radius){
 vec2 q=p/radius;
 return h*(1.6*g(length(q)*3.)+.56*g(length(q))+.17*g(length(q)*.42)+.42*g(q.y*22.)*g(q.x*.23));
}
float wire(vec2 p,vec2 a,vec2 b,float speed,float strain){
 vec2 d=b-a;
 float x=clamp(dot(p-a,d)/dot(d,d),0.,1.);
 float r=length(p-a-x*d);
 float packet=g((fract(x-speed*t)-.5)*9.);
 float m=mode==0?2.82:1.;
 return (g(r*670.*m)+.22*g(r*126.*m))*(.43+.66*packet+.31*cos(64.*x-t*12.+strain*4.));
}
vec3 rockColor(vec2 x){
 return textureLod(stone,x,1.).rgb;
}
float depth;
vec3 c;
vec3 ro,rd;
bool shadowPass=false;
void block(vec3 pos,vec3 halfSize,vec3 color,float style){
 vec3 q=ro-pos;
 vec3 a=(-halfSize-q)/rd,b=(halfSize-q)/rd;
 vec3 nearD=min(a,b),farD=max(a,b);
 float d=max(max(nearD.x,nearD.y),nearD.z);
 if(d>min(min(farD.x,farD.y),farD.z)||d>depth)return;
 if(shadowPass){if(d>.000001)depth=d;return;}
 depth=d;
 vec3 n=-sign(rd)*step(vec3(d-.0000003),nearD);
 vec3 x=q+d*rd;
 vec3 cell=fract((x+pos)*58.);
 vec3 albedo=rockColor(vec2(x.x+.43*x.z,x.y+.64*x.z)*4.);
 float intensity=.17+.85*max(0.,dot(n,skyLight))+.26*max(0.,n.z);
 c=color*(.55+.59*albedo.r)*intensity;
 if(style==1.||style==3.){
   vec3 local=x/halfSize;
   bool roof=n.z>.5;
   vec2 st=roof?local.xy:vec2(abs(n.x)>.5?local.y:local.x,local.z);
   vec2 meters=vec2(abs(n.x)>.5?x.y:x.x,x.z);
   vec3 paint=panel(.5+.495*st.yx);
   float sun=max(0.,dot(n,normalize(skyLight)));
   vec3 light=vec3(.15,.20,.29)+vec3(1.12,.83,.54)*sun+.19*max(n.z,0.);
   if(roof){
     float rib=fract((x.x+pos.x)*700.);
     float seam=smoothstep(.88,.98,rib)-.54*(1.-smoothstep(.0,.17,rib));
     c=color*light*(.52+.63*paint.r+.28*seam);
     c*=.7+.3*smoothstep(.0,.13,1.-max(abs(st.x),abs(st.y)));
   }else{
     float bay=fract(meters.x*318.+.5);
     float post=smoothstep(.41,.46,abs(bay-.5));
     c=light*color*(.39+.56*paint.r+.22*post+.06*cos(meters.x*13400.));
     c*=.55+.45*smoothstep(.0,.34,1.-abs(st.y));
     if(style==1.&&halfSize.z>.003){
       float window=(1.-smoothstep(.17,.21,abs(st.y-.29)))*(1.-post);
       float lit=hash(vec2(floor(meters.x*318.+.5),pos.z*840.));
       vec3 glass=vec3(.046,.085,.138)+vec3(1.,.57,.19)*smoothstep(.41,.77,lit)*(.65+.19*paint.r);
       c=mix(c,glass,window);
     }
   }
   if(style==3.)c*=.66+.53*paint.r;
 }
 if(style==2.){
  c*=.82+.18*cos(460.*(x.x+x.y));
 }
 vec3 edge=abs(x)/halfSize;
 float outline=min(min(max(edge.x,edge.y),max(edge.y,edge.z)),max(edge.x,edge.z));
 c*=1.-.52*smoothstep(.908,.999,outline);
}
// Distances in units of one interferometer arm. Keep two graded rights of way.
float access(vec2 q){
 return min(max(abs(q.x),abs(q.y-.5)-.5),max(abs(q.y),abs(q.x-.5)-.5));
}
float landHeight(vec2 q){
 // Rounded grading around finite arms, including their common vertex.
 vec2 tail=q-clamp(q,0.,1.);
 float da=length(vec2(q.x,tail.y)),db=length(vec2(tail.x,q.y));
 float width=.026+.165*smoothstep(.04,.42,(da+db)*.5);
 float join=max(0.,1.-abs(da-db)/width);
 float grade=min(da,db)-.25*width*join*join;
 float outcrop=smoothstep(.08,.56,grade);
 vec2 h=turn(.32)*q;
 float macro=textureLod(valley,.5+.292*(q-.28),3.).r;
 float crag=textureLod(stone,.081*h+vec2(.24,.76),3.55).r;
 float spine=length(vec2(.07,sin(11.*h.x+3.*sin(3.1*h.y)+1.5*crag)));
 float ridges=.22+.32*spine+.57*crag+.27*(1.-macro);
 float yard=length(max(abs(q-vec2(-.046,.044))-vec2(.073,.062),vec2(0.)));
 return (.012+.17*outcrop)*ridges*smoothstep(.022,.18,grade)*smoothstep(.0,.054,yard);
}
float detailSand(vec2 q){
  vec2 v=abs(fract(q*.5)*2.-1.);
  return textureLod(rangeMap,vec2(.01,.01)+vec2(.48,.98)*v,1.4).r;
}
vec3 land(vec2 q){
 vec2 st=.5+(q-.28)*.292;
 float h=landHeight(q);
 float dx=landHeight(q+vec2(.002,0))-h;
 float dy=landHeight(q+vec2(0,.002))-h;
 vec3 n=normalize(vec3(-dx,-dy,.002));
 vec3 sun=normalize(vec3(-.88,.34,.31));
 float light=max(0.,dot(n,sun));
 float vis=1.;
 for(int j=1;j<=12;j++){
  float d=.0024*float(j*j);
  vis=min(vis,smoothstep(-.012-.06*d,.006+.04*d,h+sun.z*d-landHeight(q+sun.xy*d)));
 }
 vec3 albedo=textureLod(valley,st,.15).rgb;
 vec2 foot=turn(-.39)*q;
 vec3 sand=textureLod(rangeMap,.012+vec2(.475,.974)*clamp(.5+foot*vec2(2.6,1.3),0.,1.),.3).rgb;
 vec2 fine=.5+turn(.26)*q*vec2(5.8,2.9);
 vec3 silt=textureLod(rangeMap,.012+vec2(.475,.974)*clamp(fine,0.,1.),.18).rgb;
 sand=mix(sand,silt,1.-smoothstep(.27,.48,max(abs(fine.x-.5),abs(fine.y-.5))));
 vec2 region=foot*vec2(2.6,1.3);
 float nearby=(1.-smoothstep(.16,.49,length(region)))*smoothstep(.004,.022,access(q));
 albedo=mix(albedo,sand*vec3(.84,.69,.68),.9*nearby);
 float grit=detailSand(turn(-.66)*q*.88+.5);
 float gravel=textureLod(moon,.14*q+.42,1.1).r;
 float slope=1.-n.z;
 vec3 soil=mix(albedo,vec3(.38,.25,.18)*gravel,smoothstep(.13,.83,slope)*.67);
 vec3 shade=vec3(.055,.075,.156)*(.66+soil.r*.78);
 vec3 sunlit=soil*vec3(1.06,.88,.73)*(.74+.31*grit+.25*gravel);
 vec3 ground=shade+sunlit*vis*(.55*light+.47*smoothstep(.08,.29,light))+.115*nearby*(sand-vec3(.44,.32,.24));
 float path=abs(q.y+.115+.086*sin(4.*q.x)+.033*sin(8.*q.x));
 ground=mix(ground,vec3(.087,.082,.103),1.-smoothstep(.0015,.0028,path));
 float margin=min(abs(q.y+.009),abs(q.x+.009));
 float track=1.-smoothstep(.0014,.0024,margin);
 ground=mix(ground,vec3(.13,.118,.14),track*(1.-smoothstep(.009,.015,access(q))));
 float grove=detailSand(q*2.33+.41);
 vec2 cell=q*438.;
 vec2 local=fract(cell)-.21-.58*vec2(hash(floor(cell)+17.),hash(floor(cell)+21.));
 float seed=hash(floor(cell));
 float shrubs=step(.68,seed)*smoothstep(.017,.04,access(q))*smoothstep(.36,.68,grove);
 ground*=1.-.39*shrubs*g(length(local)*4.8);
 ground*=.78+.22*textureLod(moon,.04+.92*abs(fract(1.2*q+.25)*2.-1.),1.).r+.16*detailSand(q*1.7+.52);
 ground+=vec3(.22,.18,.14)*shrubs*g(length(local-.103)*8.);
 
 ground+=vec3(.68,.69,.82)*.1*(1.-smoothstep(.33,1.,distance(q,vec2(.14,.22))));
 return ground;
}

void station(vec2 base,float f){
  block(vec3(base,.024*f),vec3(.087,.053,.024)*f,vec3(.89,.83,.68),1.);
  block(vec3(base,.05*f),vec3(.042,.045,.012)*f,vec3(.56,.68,.79),1.);
  for(int k=0;k<4;k++){
   vec2 off=vec2(-.064+.04*float(k),-.068)*f;
   block(vec3(base+off,.009*f),vec3(.016,.012,.009)*f,vec3(.42,.58,.71),1.);
  }
  vec3 trim=vec3(.43,.52,.61);
  for(int j=0;j<2;j++){
    float z=j==0?.048:.062;
    vec2 size=j==0?vec2(.088,.054):vec2(.043,.046);
    block(vec3(base,z*f),vec3(size,.0013)*f,trim,3.);
    for(int k=-1;k<=1;k+=2){
      vec2 edge=size*float(k);
      block(vec3(base+vec2(edge.x,0)*f,(z+.002)*f),vec3(.0012,size.y,.0019)*f,trim,3.);
      block(vec3(base+vec2(0,edge.y)*f,(z+.002)*f),vec3(size.x,.0012,.0019)*f,trim,3.);
    }
  }
  for(int k=-1;k<=1;k+=2){
    float side=float(k);
    block(vec3(base+vec2(.054*side,0)*f,.052*f),vec3(.003,.044,.003)*f,vec3(.67,.69,.71),3.);
    for(int j=0;j<4;j++){
      float y=-.034+.022*float(j);
      block(vec3(base+vec2(.069*side,y)*f,.054*f),vec3(.012,.008,.006)*f,vec3(.52,.6,.66),3.);
      block(vec3(base+vec2(.069*side,y)*f,.0605*f),vec3(.009,.006,.0007)*f,vec3(.18,.24,.29),3.);
    }
    block(vec3(base+vec2(.029*side,0)*f,.065*f),vec3(.003,.038,.002)*f,vec3(.76,.82,.88),3.);
  }
  for(int j=0;j<9;j++){
    float x=-.084+.021*float(j);
    block(vec3(base+vec2(x,-.054)*f,.023*f),vec3(.0015,.002,.023)*f,trim,3.);
  }
}
vec3 desert(vec2 screen){
 float angle=-.69-.23*u;
 float height=1.99*exp(-2.63*u);
 vec2 p=turn(angle)*screen;
 ro=vec3(vec2(.255*pow(1.-u,2.65))+turn(angle)*vec2(0,-height*.62),height);
 rd=vec3(p+turn(angle)*vec2(0,1.215),-1.96);
 vec2 q=ro.xy-rd.xy*ro.z/rd.z;
 vec2 flatPoint=q;
 float z=0.;
 if(access(flatPoint)>.022){
  float upper=.30;
  float lower=0.;
  for(int j=1;j<=30;j++){
   float h=.3-.01*float(j);
   if(h<=landHeight(flatPoint+rd.xy/rd.z*h)){lower=h;upper=h+.01;break;}
  }
  for(int j=0;j<7;j++){
   float h=.5*(lower+upper);
   if(h<landHeight(flatPoint+rd.xy/rd.z*h))lower=h;
   else upper=h;
  }
  z=lower;
 }
 q=flatPoint+rd.xy/rd.z*z;
 c=land(q);
 float strip=access(q);
 for(int j=0;j<3;j++){
  vec2 plot=q-vec2(-.061,.051+.022*float(j));
  
  if(abs(plot.x)<.046&&abs(plot.y)<.002)c=mix(c,vec3(.14,.135,.159),.58);
  if(j<2){
    vec2 shadeQ=q-vec2(-.091,.059+.025*float(j));
    float shadowD=max(abs(shadeQ.x-.017*clamp(round(shadeQ.x/.017),0.,4.))-.007,abs(shadeQ.y)-.004);
    c*=.51+.49*smoothstep(-.001,.0007,shadowD);
  }
 }
 c=mix(c,vec3(.126,.108,.11)+.052*rockColor(q*3.).r,1.-smoothstep(.004,.008,strip));
 float shadow=min(length((q-vec2(.013,-.009))*vec2(.91,1.32)),min(length(q-vec2(1.006,-.006)),length(q-vec2(.006,.994)))*2.);
 c*=.77+.23*smoothstep(.031,.044,shadow);
 // Low sun across the raised enclosures.
 vec2 shadowPoint=q-vec2(.004,-.0016);
 float edge=access(shadowPoint);
 c*=1.-.44*(1.-smoothstep(.002,.006,edge));
 float roadY=q.y+.009;
 for(int k=0;k<3;k++){
  float x=.042+.08*float(k)+.017*u;
  vec2 car=vec2(q.x-x,roadY);
  c+=flash(car,vec3(.98,.71,.31),.00136);
  c+=vec3(.59,.31,.096)*g((car.x-.002)*380.)*g(car.y*1190.);
 }
 depth=ro.z/-rd.z;
 block(vec3(.5,0,.00135),vec3(.5,.00135,.00135),vec3(.84,.79,.69),2.);
 block(vec3(0,.5,.00135),vec3(.00135,.5,.00135),vec3(.84,.79,.69),2.);
 for(int i=0;i<3;i++){
  vec2 base=i==0?vec2(0):i==1?vec2(1,0):vec2(0,1);
  float f=i==0?.32:.173;
  if(length(flatPoint-base)>.35*f)continue;
  station(base,f);
  vec3 viewOrigin=ro,viewDir=rd;
  float viewDepth=depth;
  ro=ro+rd*depth+skyLight*.000006;
  rd=skyLight;
  shadowPass=true;
  depth=1.;
  station(base,f);
  if(depth<1.)c*=vec3(.48,.56,.71);
  shadowPass=false;
  depth=viewDepth;rd=viewDir;ro=viewOrigin;
 }
 for(int j=0;j<5;j++){
  float x=-.096+.017*float(j);
  block(vec3(x,.062,.0026),vec3(.0065,.0035,.0026),vec3(.62,.66,.7),1.);
  block(vec3(x,.087,.0019),vec3(.0065,.0035,.0019),vec3(.7,.59,.44),1.);
 }
 float age=t-208.99;
 float speed=.89*height;
 float front=0.,response=0.;
 for(int j=0;j<6;j++){
  float at=age-1.333*float(j);
  float s=1.-.067*float(j);
  front+=planeWave(flatPoint,speed,at)*s;
  response+=planeWave(vec2(0.),1.,at)*s;
 }
 vec2 cp=ro.xy+rd.xy*(ro.z-.020)/-rd.z;
 vec2 a=vec2(1,0)+rd.xy/rd.z*.0095,b=vec2(0,1)+rd.xy/rd.z*.0095;
 float overlay=smoothstep(.015,.23,u);
 float power=.15+.52*response;
 vec2 signalPos=ro.xy+rd.xy*(ro.z-.0029)/-rd.z;
 float exterior=smoothstep(.025,.034,length(signalPos));
 vec2 distArm=abs(signalPos);
 vec2 gate=smoothstep(vec2(.025),vec2(.044),signalPos)*(1.-smoothstep(vec2(.99),vec2(1.),signalPos));
 c+=overlay*(.045+.14*response)*(R*gate.x*g(distArm.y/.008)+B*gate.y*g(distArm.x/.008));
 c+=overlay*exterior*(R*wire(signalPos,vec2(1.,0.),vec2(0),.72,response)+B*wire(signalPos,vec2(0.,1.),vec2(0),.72,-response))*.82;
 c+=overlay*(flash(cp-a,R,.004)+flash(cp-b,B,.004))*.68;
 c+=flash(cp,mix(B,R,.43),.004)*power;
 vec2 port=vec2(-.011,0.);
 c+=vec3(.46,1.,.65)*wire(cp,vec2(0),port,.45,response)*overlay*response;
 c+=flash(cp-port,vec3(.42,1.,.61),.0034)*overlay*(.22+response);
 c+=vec3(.17,.39,.59)*front*(.27+.59*c.r);
 return c;
}
// Local frame of each platform: X toward the barycentre, Z along array normal.
vec3 lightDir,eyeRay,startRay;
float closest;
vec3 result;
float pulse;
vec3 finishMetal(vec3 n,vec3 base,float spec){
 vec3 h=normalize(lightDir-eyeRay);
 float diffuse=max(0.,dot(n,lightDir));
 float gloss=pow(max(0.,dot(n,h)),115.);
 float fill=max(0.,dot(n,normalize(vec3(.3,.88,.16))));
 float rim=pow(max(0.,1.+dot(n,eyeRay)),3.);
 vec3 surface=startRay+closest*eyeRay;
 vec3 bounce=vec3(0.);
 for(int side=-1;side<=1;side+=2){
   vec3 axis=vec3(.8660254,.5*float(side),0.);
   vec3 delta=axis*1.715-vec3(0.,0.,.018)-surface;
   float d2=dot(delta,delta);
   vec3 l=delta*inversesqrt(max(.00001,d2));
   float facing=max(0.,dot(n,l));
   float glint=pow(max(0.,dot(reflect(eyeRay,n),l)),14.);
   bounce+=vec3(1.,.137,.038)*(.33+pulse)*(.062/(.052+d2))*
          (facing*(.34+base)+spec*glint+.31*exp(-6.*d2));
 }
 return bounce+base*(vec3(.16,.19,.27)+vec3(.52,.47,.44)*fill+vec3(1.09,.92,.75)*diffuse)+vec3(.19,.36,.6)*rim+spec*gloss*vec3(1.,.88,.7);
}
void hull(float z,float rad,float h,int mat){
 vec3 pos=startRay-vec3(0,0,z);
 float near=-100.,far=100.;
 vec3 n=vec3(0.);
 for(int j=0;j<8;j++){
  float a=float(j)*1.04719755;
  vec3 axis=j<6?vec3(cos(a),sin(a),0.):vec3(0.,0.,j==6?1.:-1.);
  float dv=dot(eyeRay,axis);
  float t0=((j<6?rad:h)-dot(pos,axis))/(abs(dv)<.00001?.00001:dv);
  if(dv<0.){if(t0>near){near=t0;n=axis;}}
  else far=min(far,t0);
 }
 if(near>far||near>closest)return;
 closest=near;
 vec3 hit=pos+near*eyeRay;
 vec2 face=vec2(dot(hit.xy,vec2(-n.y,n.x))/(rad*1.16),hit.z/(2.*h))+.5;
 vec2 st=n.z>.5?.5+.42*hit.xy/rad:face;
 vec3 plate=panel(st);
 vec2 patchUV=vec2(.51,.01)+.48*clamp(face,0.,1.);
 vec3 foil=textureLod(blanket,patchUV,1.).rgb;
 vec3 chassis=textureLod(blanket,patchUV+vec2(0,.5),.85).rgb;
 vec3 sideAxis=vec3(-n.y,n.x,0);
 if(n.z==0.){
   float lip=sign(hit.z)*smoothstep(h-.012,h,abs(hit.z));
   n=normalize(n+vec3(0.,0.,.68*lip));
   if(mat==1){
     float dx=textureLod(blanket,patchUV+vec2(.002,0),1.).g-foil.g;
     float dz=textureLod(blanket,patchUV+vec2(0,.003),1.).g-foil.g;
     n=normalize(n+2.3*dx*sideAxis+vec3(0.,0.,1.8*dz));
   }
 }
 vec3 metal=vec3(.52,.59,.78)*chassis;
 if(mat==1)metal=foil*vec3(1.1,.85,.61)*(.36+.9*foil.g);
 if(mat==2)metal=vec3(.72,.77,.86)*plate;
 if(mat==3)metal=vec3(.36,.425,.51)*(.48+.7*chassis.b);
 result=finishMetal(n,metal,n.z>.9?.09:.56);
 if(mat==3&&abs(n.z)<.8){
   float z=hit.z/h;
   float groove=abs(fract(face.x*5.)-.5);
   float rail=smoothstep(.46,.62,abs(z));
   result*=.48+.68*rail;
   result+=vec3(.47,.52,.59)*g((z-.79)*10.)*(.2+max(0.,dot(n,lightDir)));
   result*=.45+.55*smoothstep(.012,.033,groove);
   result+=vec3(.4,.44,.48)*g(length(vec2((groove-.083)*65.,z*4.)));
 }else if(abs(n.z)<.8){
   float groove=abs(fract(face.x*7.)-.5);
   result*=.46+.54*smoothstep(.01,.085,groove);
   result+=B*.12*g((face.y-.47)*40.)*step(.27,fract(face.x*6.));
 }
 if(mat==4&&n.z>.5){
   vec2 tiles=hit.xy*vec2(9.,15.);
   vec2 seam=abs(fract(tiles)-.5);
   float cell=hash(floor(tiles));
   vec3 glass=textureLod(blanket,.01+.48*st,.85).rgb;
   // Perspective reflection about the centre of the glass in the telephoto shot.
   vec3 incident=normalize(eyeRay*9.5+vec3(hit.xy,0.));
   vec3 normalGlass=normalize(n+vec3(cell-.5,hash(floor(tiles)+8.)-.5,0.)*.00115);
   vec3 v=reflect(incident,normalGlass);
   vec3 blue=glass*vec3(.53,.71,.8)*(.48+.63*cell);
   result=finishMetal(n,blue,0.);
   // Finite field of view for the reflected sky, with slight facet tilt.
   vec2 skyUV=.39*hit.xy+vec2(v.x,v.z)*1.83+.003*(cell-.5);
   vec3 reflected=heavens(skyUV,1.2);
   float fresnel=.32+.59*pow(1.-v.z,2.);
   float pane=1.-.95*smoothstep(.419,.482,max(seam.x,seam.y));
   // Same direction as the key light and the hub shadow. Finite solar
   // disc with limb darkening and a softer forward scattering lobe.
   float r=length(v-lightDir)/.0045;
   float mu=sqrt(max(0.,1.-r*r));
   float disc=1.-smoothstep(.93,1.07,r);
   vec3 sunlight=vec3(1.,.76,.43)*disc*(2.6+5.4*mu);
   sunlight+=vec3(1.,.74,.45)*(1.23*g(.73*r)+.34*g(.33*r)+.078*g(.15*r));
   reflected+=sunlight;
   // Intersect the reflected sight line with the four coaxial hub steps.
   vec2 toward=-normalize(v.xy);
   float forward=dot(-hit.xy,toward);
   float lateral=dot(hit.xy,vec2(-toward.y,toward.x));
   for(int m=3;m>=0;m--){
     float radius=vec4(.238,.216,.176,.123)[m];
     float bottom=vec4(.0,.063,.09,.122)[m];
     float top=vec4(.065,.091,.124,.151)[m];
     float chord=sqrt(max(0.,radius*radius-lateral*lateral));
     float zNear=(forward-chord)*v.z/length(v.xy);
     float zFar=(forward+chord)*v.z/length(v.xy);
     float cover=smoothstep(-.004,.004,min(radius-abs(lateral),min(top-zNear,zFar-bottom)));
     float height=clamp((zNear-bottom)/(top-bottom),0.,1.);
     vec3 metal=textureLod(optics,vec2(.5+.15*lateral/radius,(m==1?.68:.55)+.048*(height-.5)),1.).rgb;
     reflected=mix(reflected,metal*(.43+.53*chord/radius)+vec3(.48,.58,.71)*g((height-.92)*17.),cover);
   }
   result=result*(1.-.54*fresnel)+reflected*vec3(.83,.93,1.)*fresnel*pane;
   result+=vec3(.15,.24,.39)*smoothstep(.45,.495,max(seam.x,seam.y));
   result+=vec3(.64,.46,.22)*max(g(105.*hit.x),g(105.*hit.y));
   vec2 sunward=normalize(lightDir.xy);
   result*=.25+.75*smoothstep(.213,.258,length(hit.xy+sunward*clamp(-dot(hit.xy,sunward),0.,.198)));
   result*=.48+.52*smoothstep(.223,.30,length(hit.xy));
 }
}
// Ray vs the finite cylindrical barrel, including caps and flanges.
void tube(vec3 root,vec3 axis,float len,float rad,int mat){
 vec3 ray=startRay-root;
 float b=dot(axis,eyeRay),a=dot(axis,ray);
 vec3 o=ray-axis*a,d=eyeRay-axis*b;
 float dd=max(.000001,dot(d,d)),od=dot(o,d);
 float disc=od*od-dd*(dot(o,o)-rad*rad);
 if(disc<=0.)return;
 float front=(-od-sqrt(disc))/dd,back=(-od+sqrt(disc))/dd;
 float t0=-a/b,t1=(len-a)/b;
 float dist=max(front,min(t0,t1));
 if(dist>=closest||dist>min(back,max(t0,t1)))return;
 closest=dist;
 vec3 hit=ray+dist*eyeRay;
 float along=dot(hit,axis);
 vec3 radial=hit-axis*along;
 bool cap=dist>front;
 vec3 n=cap?-sign(b)*axis:normalize(radial);
 float v=along/len;
 vec3 tangent=axis.z>.5?vec3(1,0,0):vec3(-axis.y,axis.x,0.);
 vec2 discUV=vec2(dot(radial,tangent),dot(radial,cross(axis,tangent)))/rad;
 float azimuth=atan(discUV.y,discUV.x+.000001)/6.2831853+.5;
 float row=mat==1?.68:mat==0?.55:.61;
 vec3 tex=textureLod(optics,vec2(azimuth,row+.049*(v-.5)),.8).rgb;
 if(!cap)n=normalize(n+axis*.63*sign(v-.5)*smoothstep(.42,.5,abs(v-.5)));
 vec3 paint=mat==0?vec3(.13,.16,.23):mat==1?vec3(.98,.61,.19):vec3(.78,.82,.89);
 result=finishMetal(n,paint*(.24+1.08*tex),.81);
 if(!cap){
  result+=paint*.37*g((dot(n,lightDir)-.7)*10.);
  result*=.62+.38*smoothstep(.0,.05,abs(fract(v*4.)-.5));
  if(mat==3)result+=R*.26*g((v-.81)*9.);
 }
 if(cap){
   vec3 lens=textureLod(optics,vec2(.75,.25)+discUV*.243,.55).rgb;
   result=mix(result,lens*(.35+max(0.,dot(n,lightDir))),.78);
 }
 if(cap&&mat==3&&b<0.){
  float r=length(radial)/rad;
  result=result*.46+vec3(.018,.031,.061)+B*(.38*g((r-.72)*38.)+.22*g((r-.43)*25.));
  result+=R*(.42+.68*pulse)*g(r*2.7)+vec3(1.,.86,.63)*g(r*8.);
  result+=vec3(.98,.63,.24)*g((r-.947)*32.);
 }
}
void probe(vec3 orig,vec3 ray,vec3 center,float scale,vec2 x){
 mat3 basis=mat3(vec3(x,0),vec3(-x.y,x.x,0),vec3(0,0,1));
 startRay=transpose(basis)*(orig-center)/scale;
 eyeRay=transpose(basis)*ray;
 lightDir=transpose(basis)*normalize(vec3(.049,sin(1.014),cos(1.014)));
 closest=1000.;
 hull(-.42,.81,.054,3);
 hull(-.28,.74,.11,0);
 hull(-.063,.82,.172,1);
 hull(.124,.86,.039,2);
 hull(.24,.79,.11,0);
 hull(.39,.97,.045,3);
 hull(.437,.928,.012,4);
 vec3 top=vec3(0,0,1);
 tube(.445*top,top,.069,.238,0);
 tube(.512*top,top,.028,.216,1);
 tube(.539*top,top,.034,.176,2);
 tube(.571*top,top,.029,.123,0);
 for(int k=0;k<6;k++){
   float phi=1.04719755*float(k)+.52359878;
   vec3 mount=vec3(.904*cos(phi),.904*sin(phi),.0);
   tube(mount-.395*top,top,.838,.046,2);
   tube(mount+.434*top,top,.023,.05,1);
 }
 for(int j=-1;j<=1;j+=2){
  vec3 axis=vec3(.8660254,.5*float(j),0.);
  vec3 h=vec3(0.,0.,-.018);
  tube(h+axis*.65,axis,.48,.255,0);
  tube(h+axis*.9,axis,.18,.269,1);
  tube(h+axis*1.07,axis,.59,.183,2);
  tube(h+axis*1.22,axis,.21,.198,1);
  tube(h+axis*1.47,axis,.19,.203,0);
  tube(h+axis*1.57,axis,.109,.222,1);
  tube(h+axis*1.678,axis,.021,.189,3);
 }
}
vec3 orbitArray(vec2 screen){

 float angle=.06+.56*u;
 float pitch=.82+.26*u;
 vec3 up=vec3(0.,cos(pitch),sin(pitch));
 vec3 ray=vec3(0.,sin(pitch),-cos(pitch));
 vec3 center[3];
 for(int i=0;i<3;i++){
   float a=angle+2.094395*float(i);
   center[i]=vec3(cos(a),sin(a),0.)*.684;
 }
 // Logarithmic change of scale. Keep the near vertex at the local origin
 // so its optics retain precision at interplanetary baselines.
 float travel=smoothstep(.105,.50,u);
 float zoomIn=(.87+.56*u)*exp(2.1*smoothstep(.11,.41,u)+17.2*travel);
 float scale=1.08e-9*zoomIn;
 vec3 target=vec3(0.);
 vec2 facing[3];
 vec3 anchor=center[0];
 vec3 lock=anchor*mix(.87+.54*u,.22,smoothstep(.11,.46,u));
 for(int j=0;j<3;j++){
   facing[j]=normalize(-center[j].xy);
   center[j]=(center[j]-anchor)*zoomIn+lock;
 }
 vec3 orig=vec3(screen.x,0.,0.)+up*screen.y-ray*3.;
 vec3 bg=heavens(screen*.53+vec2(.099*u,.11),.55);
 float wave=0.,crest=0.;
 float closeView=smoothstep(.04,.21,scale);
 for(int i=0;i<6;i++){
   float age=t-218.31-1.333*float(i);
   wave+=planeWave(screen,1.64,age);
   float d=dot(screen,vec2(.87,.493))+1.64*age;
   crest+=g(d*24.)+.38*g((d-.095)*38.);
 }
 float bias=.23+.32*drums.y+.16*drums.x;
 float pickup[3];
 for(int j=0;j<3;j++){
   vec3 rel=center[j]-target;
   vec2 projected=vec2(rel.x,dot(rel,up));
   pickup[j]=bias;
   for(int i=0;i<6;i++)pickup[j]+=.65*planeWave(projected,1.64,t-218.31-1.333*float(i));
 }
 float sceneZ=100.;
 for(int j=0;j<3;j++){
  float unresolved=1.-smoothstep(.006,.046,scale);
  vec2 mark=vec2(center[j].x,dot(center[j],up));
  bg+=flash(screen-mark,vec3(1.,.43,.21),.022+.011*pickup[j])*unresolved*(.77+pickup[j]);
  if(scale<.002||length(cross(orig-center[j],ray))>1.78*scale)continue;
  pulse=pickup[j]+closeView*(.74*wave+.37*crest);
  probe(orig,ray,center[j],scale,facing[j]);
  if(closest<999.&&closest*scale<sceneZ){bg=result;sceneZ=closest*scale;}
 }
 for(int j=0;j<3;j++){
  // Always parameterize the visible length from the nearer endpoint.
  int first=j==2?0:j;
  int i=j==2?2:j+1;
  vec3 axis=normalize(center[i]-center[first]);
  vec3 a=center[first]+scale*(axis*1.699-vec3(0,0,.018));
  vec3 b=center[i]+scale*(-axis*1.699-vec3(0,0,.018));
  vec2 A=vec2(a.x,dot(a,up));
  vec2 C=vec2(b.x,dot(b,up));
  if(j==1&&zoomIn>6.)continue;
  float span=length(C-A);
  float visible=min(span,2.6);
  vec2 dir=(C-A)/span;
  float along=clamp(dot(screen-A,dir),0.,visible);
  if(dot(a-orig,ray)+dot(axis,ray)*along*length(b-a)/span<sceneZ+.001){
    float shift=sin(t*5.+float(j)*2.094)*wave;
    float pass=closeView*(wave+.65*crest);
    bg+=mix(R,vec3(1.,.52,.25),min(1.,pass))*wire(screen,A,A+dir*visible,.78,shift)*(.85+.61*key(j)+3.6*pass);
    bg+=R*pass*.51*g(length(screen-A-dir*along)*77.);
    bg+=flash(screen-(A+dir*(visible*fract(.78*t))),R,.012)*.49;
  }
  float radius=.094*scale;
  if(scale>.002){
   if(dot(axis,ray)<0.&&dot(a-orig,ray)<sceneZ+.28*scale)bg+=flash(screen-A,R,radius)*(pickup[first]+2.*wave*closeView);
   if(dot(axis,ray)>0.&&dot(b-orig,ray)<sceneZ+.28*scale)bg+=flash(screen-C,R,radius)*pickup[i];
  }
 }
 // Lens response at the projected specular point, fading as the
 // reflected disc crosses the hexagonal edge or the central fixture.
 if(closeView>0.){
   vec2 ex=facing[0],ey=vec2(-ex.y,ex.x);
   vec3 sun=normalize(vec3(.049,sin(1.014),cos(1.014)));
   vec2 shift=9.5*(sun.xy*(-ray.z/sun.z)-ray.xy);
   vec2 localSun=vec2(dot(shift,ex),dot(shift,ey));
   float bound=max(abs(localSun.x),dot(abs(localSun),vec2(.5,.8660254)));
   float visible=(1.-smoothstep(.837,1.016,bound))*smoothstep(.22,.345,length(shift));
   vec3 glintPoint=center[0]+scale*vec3(shift,.449);
   vec2 p=(screen-vec2(glintPoint.x,dot(glintPoint,up)))/scale;
   float dist=length(p);
   float glare=.84*g(dist*9.)+.29*g(dist*4.6)+.11*g(dist*2.);
   float spikes=0.;
   for(int k=0;k<3;k++){
     vec2 q=turn(.14+1.04719755*float(k))*p;
     spikes+=g(q.y/(.009+.024*abs(q.x)))*g(q.x*(k==0?1.76:2.86));
   }
   bg+=closeView*visible*(vec3(1.,.81,.52)*glare+vec3(1.,.93,.75)*.62*spikes);
 }
 return bg+vec3(.054,.094,.18)*wave+closeView*(vec3(.075,.18,.26)*crest+bg*vec3(.1,.36,.62)*wave);
}

void main(){
 u=phase;t=clock;
 vec2 screen=(uv-.5)*vec2(2.,1.125);
 vec3 frame;
 if(mode==0)frame=desert(screen);
 else frame=orbitArray(screen);
 frag=vec4(frame,1.);
}
