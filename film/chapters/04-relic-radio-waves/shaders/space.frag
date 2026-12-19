in vec2 uv;
uniform vec4 mag0,mag1,mag2;
out vec4 frag;
float stars(vec2 p,float density){
 vec2 cell=floor(p);float s=hash(cell);if(s<density)return 0.;
 vec2 q=fract(p)-.18-.64*vec2(hash(cell+1.),hash(cell+2.));
 return g(length(q)*13.)*(.27+.89*hash(cell+3.));
}
vec3 shine(vec2 p,vec3 hue,float k){
 float d=length(p);
 return hue*k*(.21*g(d*5.)+.55*g(d*18.)+1.13*g(d*58.)+
 .44*g(p.y*710.)*g(p.x*6.)+.3*g(p.x*630.)*g(p.y*19.))+vec3(1.,.92,.78)*g(d*118.)*k*2.;
}
vec3 skyField(vec2 p,float id){
 vec2 x=turn(.37*id)*p;
 vec3 dust=fogAt(.5+.29*x+.022*sin(id*7.));
 vec3 c=vec3(.009,.014,.045)+dust*dust*vec3(.65,.49,.78)*(.28+.76*g(x.y*1.55));
 c+=vec3(.68,.83,1.)*(.54*stars(p*92.,.83)+.77*stars(p*37.,.94));
 return c;
}
// Intersect a tilted rotating disk with the camera ray. The angle and lens stay perspective-correct at the edges.
vec3 galaxy(vec2 p,float tilt,float roll,float radius,vec3 col,float sense){
 // The core's optical halo extends past the projected disc, even at grazing angles.
 vec3 halo=shine(p,vec3(1.,.72,.45),.62+.34*note.x);
 vec3 ray=vec3(turn(roll)*p,1.65);
 float ct=cos(tilt),st=sin(tilt);
 float den=ray.z*ct+ray.y*st;
 if(den<.028)return halo;
 vec2 v=vec2(ray.x*ct,ray.y)/den/radius*1.65;
 float r=length(v);
 if(r>1.85)return halo;
 float angle=atan(v.y,v.x);
 vec2 xy=turn(sense*(2.82*log(.24+r)+.017*T))*v;
 float a=atan(xy.y,xy.x);
 vec3 gas1=fogAt(.5+xy*.36);
 float f=dot(gas1,vec3(.31,.49,.2));
 float arms=.5+.5*sin(3.*a+3.*f+.34*sin(7.*angle+4.*r));
 float hot=voice(a/TAU+.5);
 float wake=g((r-.17-.064*sin(.6*T))*5.);
 float body=pow(arms,2.4)*(.6+.4*f)+.28;
 vec3 c=mix(fire,col,smoothstep(.04,.41,r))*(.14+2.8*f*f)*body;
 c+=gas1*gas1*body*.62+hot*col*body*(.71+f)+col*stars(v*93.,.64)*body;
 c*=1.-smoothstep(.29,1.35,r);
 c+=vec3(1.,.69,.38)*(.56*g(5.*r)+1.4*g(r*14.)+.21*wake*drums.x);
 return c+halo;
}
vec3 shell(vec2 p,vec3 hue,float u){
 float r=length(p);float a=atan(p.y,p.x);
 vec3 c=vec3(0.);
 for(int i=0;i<5;i++){
  float j=float(i);
  float R=.36+.076*j+.053*u;
  float z=sqrt(max(.0,R*R-r*r));
  vec3 gas1=fogAt(.5+p*(1.-j*.09)+vec2(.14*z,.04*j));
  float f=gas1.r+.64*gas1.b;
  float dist=r-R*(.8+.15*f+.067*sin(5.*a+.5*j)+.029*cos(11.*a));
  float line=g(dist*66.)+.35*g(dist*19.);
  c+=mix(hue,gas1.bgr,.37)*line*(.18+.83*voice(a/TAU+.5)+.51*f*f)*(.82+.13*sin(a*4.+j));
 }
 return c+shine(p,ice,.98+.4*note.x);
}
vec3 nursery(vec2 p,float u,float seed,vec3 hue){
 // Dust slabs at independent depths with a shared optical axis
 vec3 c=vec3(0.);
 for(int k=5;k>=0;k--){
  float j=float(k);
  float z=.42+.49*j-.28*u;
  vec2 q=p*z*.44+vec2(.08*u+.17*j+seed,.04*j+.36);
  vec3 a=fogAt(q);
  float value=dot(a,vec3(.57,.2,.23));
  float edge=value-.34+.12*sin(5.*p.y+2.*j+seed);
  float opacity=smoothstep(-.14,.05,edge)*(.27+.11*j);
  c=mix(c,a*a*(.26+.13*j)+hue*g(edge*23.)*(.17+.6*voice(.47+.43*p.x)),opacity);
 }
 return c;
}
vec3 jet(vec2 q,vec3 hue,float u){
 float y=abs(q.y);
 float f=cloud(vec2(.47+q.x*2.,.5+q.y*.56-.08*u));
 float w=.011+.082*y;
 float d=q.x+.04*q.y*sin(11.*y-1.5*T);
 float nodes=.38+.52*g(sin(17.*y-2.7*T)*3.)+.77*voice(y*.8);
 return hue*(.35+f)*nodes*(g(d/w)+.21*g(d/(4.*w)))+hue*f*g((y-.51)*11.)*g(d*6.);
}
// Disc overlap is used for scattered light only, never to dissolve either surface.
float visible6(float d,float r,float s){
 if(d>=r+s)return 1.;
 if(d<=r-s)return 0.;
 float x=(d*d+r*r-s*s)/(2.*d);
 float y=sqrt(max(0.,r*r-x*x));
 float area=r*r*acos(clamp(x/r,-1.,1.))+s*s*acos(clamp((d-x)/s,-1.,1.))-d*y;
 return clamp(1.-area/(3.14159265*s*s),0.,1.);
}

// Dark Matter contact geometry with a non-emissive foreground body.
vec3 solarTransit(vec3 bg,vec2 p,vec2 a,float r,vec2 bend){
 vec2 b=vec2(-.27,.12),delta=b-a;
 float s=.212,d=length(delta),visible=visible6(d,r,s);
 vec2 stellar=p-bend-b;
 vec2 v=stellar/s,m=p-a,dir=delta/d;
 float h=length(v)-1.,outside=length(m)-r;
 vec2 ray=v/max(length(v),.0001);
 float psi=atan(ray.y,ray.x);
 float w=cloud(.5+turn(T*.018)*ray*(.39+.04*sin(5.*psi))+.027*v);
 float stream=.32+.38*pow(abs(sin(11.*psi+sin(3.*psi+T*.1))),2.)+.9*w;
 float veil=g(max(0.,h)/(.29+.87*w))*(.13+.45*stream*stream)+.51*g(max(0.,h)*.94)*w*w;
 float gap=length(b+ray*s-a)-r;
 float open=smoothstep(-.01,.016,gap);
 vec3 gold=mix(fire,vec3(1.,.34,.23),float(shot==19)*.54);
 vec3 surface=body(bg,stellar,s,vec3(-1,1,1),gold,true);
 vec3 c=mix(surface,bg,smoothstep(-.004,.003,h));
 vec3 haze=mix(gold,vec3(1.,.92,.79),.32+.43*w);
 c+=haze*veil*(.32+1.24*(1.-visible))*(.88+.24*drums.w)*smoothstep(-.01,.014,h);
 c+=gold*open*(.68*g(h*24.)+1.38*g(h*92.)+.23*g(h*4.));
 if(outside<.002){
   float z=sqrt(max(0.,1.-dot(m,m)/(r*r)));
   vec2 st=vec2(.5+atan(m.x,r*z)/TAU,.5+asin(clamp(m.y/r,-1.,1.))/3.14159);
   vec3 rock=vec3(.007,.008,.022)+textureLod(moon,st,.6).r*vec3(.027,.03,.064)*(.46+.54*z);
   c=mix(rock,c,smoothstep(-.00065,.00065,outside));
 }
 // Sample illumination at the nearest limb point, even inside the silhouette.
 vec2 limbDir=m/max(length(m),.00001);
 float clearance=length(r*limbDir-delta)-s;
 float totality=smoothstep(0.,shot==3?.010:.013,r-s-d);
 float arc=1.23*totality*g(max(0.,clearance)/.16);
 float side=pow(max(0.,dot(dir,m/r)),6.);
 c+=gold*side*g(outside*360.)*.46*g(h*2.1);
 float inner=max(0.,-outside),outer=max(0.,outside);
 float width=.034+.023*(1.-visible);
 vec3 rim=mix(gold,vec3(1.,.88,.63),.58);
 c+=arc*(rim*1.17*g(outside/.0021)
       +gold*.61*g(inner/.009+outer/.014)
       +gold*.235*g(inner/width+outer/.054));
 float contact=d+s-r;
 float flash=g((contact-.005)*92.)*smoothstep(-.004,.004,contact);
 vec2 x=p-a-dir*r;
 float spike=1.8*g(length(x)*45.)+.63*g(length(x)*11.)+.26*g(length(x)*4.);
 spike+=.77*g(x.y*495.)*g(x.x*4.)+.32*g(x.x*460.)*g(x.y*9.);
 spike+=.33*g((turn(.78)*x).x*330.)*g((turn(.78)*x).y*13.);
 return c+vec3(1.,.86,.68)*flash*spike;
}

// DAWN
void main(){
 float u=shot==26?clamp((T-222.65)/13.35,0.,1.):phase;float j=shot==26?22.:float(shot);
 vec2 screen=(uv-.5)*vec2(2.,1.125);
 vec2 ax=vec2(.21*sin(j*5.1),.067*cos(j));
 vec2 p=turn(.085*(u-.5))*(screen-ax)+vec2(.15*(u-.5),0.);
 vec2 skyRay=turn(.085*(u-.5))*screen+vec2(.15*(u-.5),0.);
 // Thin refracting atmosphere. Only the background ray bends, never the occulting body.
 vec2 occ=vec2(.38-.78*u,shot==19?-.176:-.062);
 float R=shot==19?.59:.31+.12*u;
 vec2 bend=vec2(0.);
 if(shot==3||shot==19){
   vec2 m=p-occ;
   float altitude=max(0.,length(m)-R);
   float contact=length(occ-vec2(-.27,.12))+.212-R;
   // Preserve the last point of direct sunlight and the onset of totality.
   float strength=.0085*smoothstep(0.,.022,contact)+.006*smoothstep(.008,.028,-contact);
   bend=m/max(.0001,length(m))*strength*exp(-altitude/.009);
 }
 vec3 c=skyField(skyRay-bend,j);
 c*=mix(vec3(.68,.95,1.12),vec3(1.11,.74,.67),.5+.5*cos(j));
 vec3 hue=mix(ice,rose,.5+.5*cos(j*2.));
 if(shot==3||shot==19||shot==31){
   bool late=shot==31;
   vec2 sunP=p+vec2(.27,-.12);
   // A deeper transit lengthens totality without lighting the disc before contact.
   if(!late)c=solarTransit(c,p,occ,R,bend);
   else{
     c+=shine(sunP,ice,2.);
     c=body(c,sunP,.38,vec3(-1,1,1),ice,true);
     c=body(c,p-vec2(.76-.29*u,-.51),.4,vec3(-1.,.65,.48),ice,false);
   }
 }else if(shot==5||(shot==26&&T>=222.65)){
   p=turn(shot==5?.41:-.62)*p;
   c+=nursery(p,u,j,shot==5?fire:lime);
   for(int i=0;i<12;i++){
    float k=float(i);
    float depth=.6+1.45*hash(vec2(k,j));
    vec2 pos=shot==5?vec2((k-5.5)*.126,.18*sin(.64*k)+.091*cos(k*5.)):vec2(.6*sin(2.4*k),.31*cos(3.76*k));
    vec2 o=(pos*depth+vec2((u-.5)*.19,.04*sin(2.*k)))/(depth+.16-.32*u);
    float dust=cloud(.53+o*.39+vec2(.1*u,j*.06));
    float visible=.09+.91*smoothstep(.13,.44,dust);
    c+=shine((p-o)*(.65+.46*depth),mix(honey,ice,k/11.),visible*(.26+1.67*key(i)));
   }
   if(shot==26){
     if(T<228.7)c=mix(dawn(screen),c,smoothstep(222.65,228.7,T));
     // First visible limb at the change of phrase, then continue the flyby.
     float slide=T-229.916667;
     float x=1.59-.076*slide-.22*smoothstep(0.,1.95,slide);
     c=body(c,screen+vec2(x,.32),.59,vec3(1,.28,1.),lime,false);
   }
 }else if(shot==8||shot==12||shot==34){
   if(shot==8)c+=galaxy(p,.98-.49*u,-.47,.68+.31*u,ice,1.);
   if(shot==12)c+=galaxy(p,1.38-.16*u,.37,.95+.19*u,rose,-1.);
   if(shot==25){
    c+=galaxy(p+vec2(.4,-.17),.66,.27,.52+.17*u,rose,-1.);
    c+=galaxy(p-vec2(.39,-.16),1.13,.64,.44+.23*u,ice,1.);
   }
   if(shot==34){
    c=systemView(screen/(.89+.17*u));
   }
 }else if(shot==11||shot==28){
   vec2 q=turn(shot==11?.56:-.87)*p/(.77+.48*u);
   c+=jet(q,shot==11?ice:rose,u);
   if(shot==28){
    // A compressed jet breaks through the outer shock on the last run of notes.
    float rise=smoothstep(248.55,251.36,T);
    float burst=exp(-abs(T-251.36)*(T<251.36?48.:3.1));
    vec2 a=vec2(q.x*1.23,q.y);
    float angle=atan(a.y,a.x);
    float radius=length(a);
    float gasEdge=cloud(.5+a*.59);
    for(int k=0;k<4;k++){
      float age=T-251.36-float(k)*.174;
      float r=radius-.061-.82*age-.038*gasEdge;
      float wall=g(56.*r)+.26*g(12.*r);
      c+=mix(ice,honey,float(k)/3.)*(.37+gasEdge+voice(angle/TAU+.5))*wall*smoothstep(-.035,.052,age);
    }
    c+=shine(q*.53,vec3(.91,.85,1.),rise*.31+burst*1.92);
    c+=ice*rise*(.27+.58*voice(.5+q.y))*(.29+gasEdge)*g((q.x+.04*q.y*sin(11.*abs(q.y)-1.5*T))*15.)*(.52+burst);
   }
   c+=galaxy(q,1.36,0.,shot==11?.36:.79,shot==11?lime:fire,-1.);
   if(shot==11)for(int i=0;i<12;i++){
    float R=.085+.031*float(i);
    float d=length(vec2(abs(q.x)-R,q.y*.72))-R;
    float level=i<4?mag0[i]:i<8?mag1[i-4]:mag2[i-8];
    vec3 band=mix(vec3(.08,.94,1.),vec3(1.,.39,.095),smoothstep(3.,10.,float(i)));
    float arc=atan(q.y*.72,abs(q.x)-R);
    float edge=smoothstep(.026,.105,length(q));
    c+=ice*(.14*smoothstep(90.20,90.25,T)+.065*level)*g(d*330.)*g(length(q)*1.71);
    c+=edge*level*((band+vec3(.19))*g(d*236.)*.78+band*(.19*g(d*62.)+.038*g(d*26.)))*(1.+.30*g(sin(arc-6.*T)*4.));
   }
 }else if(shot==14||shot==27){
   vec2 q=turn(-.59)*p/(.67+.44*u);
   if(shot==14)q.y*=1.28;
   c+=shell(q,shot==14?lime:rose,u);
   if(shot==27)c+=nursery(p,u,3.,rose)*.65;
 }else if(shot==17){
   float r=length(p);float e=.36+.08*u;
   vec2 lensed=p-p*e*e/max(.019,r*r)+vec2(.26-.51*u,.038);
   c=skyField(lensed,j)+galaxy(lensed,.68,.72,.25,ice,-1.)*.79;
   c=body(c,p,.19,vec3(-.83,.42,1.),honey,false);
 }else if(shot>=21&&T<222.65){
   if(T<179.58){
   vec2 q=screen/(1.+u*1.42);
   vec3 v=normalize(vec3(q.x,-1.26,-q.y));
   vec3 light=bottom(vec3(-4.,16.,44.),v,0.,0.);
   // A second image of the D channel on the submerged central shelf.
   float shelf=g(length((q-vec2(.14,.045))*vec2(4.,8.)));
   light+=vec3(.26,.78,1.)*key(2)*shelf*(.35+1.3*light.g);
   // The central shoal remains inside the top-down crop throughout the G5 figure.
   float island=length((q-vec2(.10,.046))*vec2(3.9,8.1));
   light+=vec3(.76,.66,.34)*key(7)*(.72*g((island-.78)*4.)+.44*g(island))*(.48+.68*light.g);
   c=mix(light,dawn(screen),smoothstep(177.38,179.37,T));
   }else c=dawn(screen);
 }
 // Flecks of reflected light travel along a fixed twelve-point constellation
 if(shot==27||shot==28||shot==31){
   // Expanding radio fronts echo the rings on the lake
   for(int k=0;k<4;k++){
    float radius=.08+.42*waveAge[k];
    float r=length(p+(shot==31?vec2(.27,-.12):vec2(0)));
    float envelope=(shot==21?smoothstep(.16,.4,u):1.)*(1.-smoothstep(.24,.88,radius))*(.22+.62*voice(atan(p.y,p.x)/TAU+.5));
    c+=mix(ice,honey,note.y)*envelope*(g((r-radius)*375.)+.18*g((r-radius)*55.))*smoothstep(.3,.46,r);
   }
 }
 for(int k=0;k<12;k++){
  float a=float(k)*2.39996+j;
  vec2 pt=vec2(.54+.29*cos(1.6*a),.39+.045*sin(a*5.))*vec2(cos(a),sin(a));
  vec2 q=skyRay-pt;
  if(max(abs(q.x),abs(q.y))<.19&&!(shot>=21&&T<222.65)&&shot!=19&&shot!=3&&shot!=17&&shot!=31&&shot!=34&&shot!=33)
    c+=(shot==26?smoothstep(222.65,228.7,T):1.)*shine(q,mix(ice,honey,hash(pt)),.085+.88*key(k))*(1.-smoothstep(.09,.19,length(q)));
 }
 frag=vec4(c,1.);
}
