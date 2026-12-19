uniform int act;uniform float zoom5;uniform vec2 pan5;
uniform vec4 music7,impact[10];
uniform float power7[10];
void main(){
 t=clock;u=1.;id=18.;
 vec2 q=(uv-.5)*vec2(2.,1.125);
 float track=music7.w;
 float slow=.12*t+.31*track;
 float hot=1.-smoothstep(56.,64.,t);
 vec3 gas7=vec3(0.);
 vec2 uv7=q;
 vec3 kick=vec3(0.);
 for(int i=0;i<10;i++){
  if(power7[i]<=0.)break;
  vec2 d=q-impact[i].xy;
  float r=length(d);
  float dt=impact[i].w;
  float radius=.026+dt*.61;
  float spread=g((r-radius)/(.014+.055*dt));
  float life=power7[i]*exp(-4.8*dt);
  uv7+=life*d/max(.01,r)*spread*.032;
  float arc=wisps(.46+d*1.52+.015*t,1.);
  kick+=mix(vec3(1.,.36,.078),vec3(1.,.82,.44),arc)*life*(.97*spread*arc+1.46*g(r*8.)+.46*g(r*4.));
 }
 vec2 p=uv7;
 float radius=length(p);
 vec2 tunnel=turn(.2*slow+.82*radius)*p;
 float wind=act==1?.21:act==2?1.:act==3?.72:.4;
 float wave=.095*sin(4.*p.x+.87*slow);
 for(int j=0;j<7;j++){
  float k=float(j);
  float depth=fract(k*.143-.063*slow);
  float fog=smoothstep(.00,.18,depth)*(1.-smoothstep(.78,1.,depth));
  vec2 w=turn(2.4*k+.077*slow)*p*(.15+.66*depth);
  w+=vec2(.035*slow,.17*k);
  float grain=plasma(w+.22*k);
  float m=wisps(w+.31*k+.12*grain,1.3);
  vec3 dye=mix(vec3(.62,.028,.021),vec3(1.,.44,.09),grain);
  dye=mix(mix(vec3(.22,.038,.11),vec3(.97,.32,.14),grain),dye,hot);
  gas7+=dye*fog*(.10+.13*grain)*sq(.09+m);
  vec2 x=w*13.+vec2(k,.14*slow);
  float seed=hash(floor(x)+k);
  float dist=length(fract(x)-.5-.24*vec2(cos(seed*7.+slow),sin(seed*5.+slow)));
  float size=.024+.08*abs(depth-.38);
  gas7+=peach*fog*step(.75,seed)*(.03+.32*music7.z)*g(dist/size)*(.22+.78*seed);
 }
 // Luminous fluid lanes track the same step phase as the capture stations.
 for(int j=0;j<3;j++){
  float k=float(j);
  vec2 a=turn(.16*sin(.39*slow)+.05*k)*uv7;
  if(act==2||act==6)a=turn(2.094*k+.55*track+.14*t)*tunnel;
  if(act==3)a=turn(.38*k+.19*slow)*tunnel;
  if(act==5)a=turn(.31)*uv7;
  if(act>=7)a=turn(.13*slow+k*1.21)*tunnel;
  float h=a.y-(k-1.)*.38-wave;
  if(act==2||act==3||act>=6)h=a.y-.18*sin(a.x*3.+k+slow*.43);
  vec2 sheet=vec2(a.x-.28*track-.04*t,h*2.7);
  float f=plasma(sheet*.57+.32*k);
  float m=wisps(sheet*.72+.123*f+.22*k,1.);
  float v=h+.103*(f-.34)+.054*(m-.52);
  float flow=(.13*g(v*6.)+.38*g(v*24.)+.21*g(v*68.))*m*m;
  if(act==2||act>=6)flow*=smoothstep(-.24,.3,a.x);
  vec3 tint=mix(vec3(.9,.17,.042),vec3(1.,.64,.19),m);
  if(act>=4&&j==1)tint=vec3(.51,.21,.63);
  gas7+=tint*flow*(1.32+.34*music7.x+.44*music7.y)*(.14+.86*smoothstep(.17,.8,radius));
 }
 if(act>=4){
  vec2 w=turn(.12*slow)*uv7;
  float wis=wisps(w*.65+vec2(.05*t,.27)+.14*plasma(.65*w+.07*slow),1.25);
  gas7+=vec3(.23,.065,.14)*wis*wis*(.64+.57*music7.y);
 }
 gas7+=vec3(.023,.005,.009);
 gas7*=1.-.37*smoothstep(.6,1.3,radius);

// A curved stream of cooling gas. The azimuth, parallax and phase follow the score.
 float age=t-92.5;
 float cool=smoothstep(95.,136.,t);
 vec3 violet=vec3(.29,.063,.41), copper=vec3(1.,.24,.054);
 vec3 ice=vec3(.08,.53,.85);
 float turn7=slow*.36+.22*sin(age*.27);
 vec2 axis=turn(turn7)*p;
 vec3 dust=vec3(0.);
 for(int i=0;i<4;i++){
  float k=float(i);
  vec2 pos=turn(1.570796*k)*axis;
  float arc=.23*sin(2.*pos.x+slow*.27);
  vec2 lane=vec2(pos.x,pos.y-.43+arc);
  if(act==9||act==13)lane=turn(.24)*p+vec2(0.,.34*(k-1.5));
  if(act>=11&&act!=13){
   vec2 bend=turn(1.24*radius+1.57*k)*axis;
   lane=vec2(bend.x,bend.y-.19-.19*radius);
  }
  float depth=.45+.16*k;
  vec2 loc=vec2(.77*lane.x-.31*slow,.32*k+lane.y*1.65)*depth;
  float flow=plasma(loc+.32*k);
  float fog=wisps(loc+.085*flow+.17*depth,.8);
  float edge=lane.y+.19*(flow-.38)+.088*(fog-.4);
  float density=(.64*g(edge*9.)+.41*g(edge*22.)+.23*g(edge*4.))*fog*(.14+flow);
  vec3 hue=mix(copper,mix(violet,ice,step(1.5,k)),cool*.79);
  if(act>=14)hue=mix(hue,vec3(.97,.18,.084),.41+.39*sin(.09*age+k));
  float far=smoothstep(.07,.69,radius);
  dust+=hue*density*(.4+far)*(.42+.41*music7.y+.12*music7.x);
  vec2 grid=vec2(loc.x*45.,loc.y*19.);
  float seed=hash(floor(grid)+k);
  float motes=g(length(fract(grid)-.5)*17.)*step(.74,seed);
  dust+=motes*hue*g(edge*4.)*(.37+music7.z)*far;
 }
 gas7=mix(gas7,gas7.bgr*vec3(.48,.87,.64),cool*.61);
 gas7+=dust;

 float water=smoothstep(127.56,139.35,t);
 vec2 d=uv7;
 float clock7=t*.35;
 float top=clamp(.51+d.y*.79,0.,1.);
 vec3 sea=mix(vec3(.001,.006,.016),vec3(.015,.137,.186),top*top);
 vec2 drift=vec2(.007*t,-.015*t);
 float fog7=wisps(.32+.67*d+drift*.32+.09*plasma(.43*d+drift),1.8);
 float shelf=d.x/(1.5-d.y)+.19*sin(.074*t);
 float beams=0.;
 for(int k=0;k<3;k++){
  float j=float(k);
  vec2 sample7=vec2(shelf*(1.22+j*.37)+.015*t+.33*j,.17+.041*d.y+.016*sin(clock7+j));
  float shaft=wisps(sample7,2.7);
  beams+=shaft*shaft;
 }
 sea+=vec3(.029,.27,.34)*beams*(.08+top*top)*(.43+.53*fog7);
 // Broad refracted surface patterns recede with the overhead light.
 vec2 caustic=vec2(d.x,.34)/(1.18-d.y)+drift*.68;
 float w1=plasma(caustic*.57+.16*plasma(caustic+.026*t));
 float w2=plasma(caustic*.92-.018*t+.16*w1);
 sea+=vec3(.085,.37,.43)*(w1*w2)*pow(top,4.);
 sea+=vec3(.043,.089,.156)*fog7*fog7;
 for(int j=0;j<3;j++){
  float l=float(j);
  vec2 b=turn(.07*l)*d*(5.+4.*l)+vec2(.057*t+.24*l,-.12*t-.02*l*t);
  float rand=hash(floor(b)+l);
  vec2 center7=fract(b)-.5+.22*vec2(cos(rand*17.+clock7),sin(rand*35.+clock7));
  float dist=length(center7);
  float rad=.007+.012*rand+.021*abs(l-1.);
  sea+=vec3(.24,.75,.85)*step(.67,rand)*(.11+.12*music7.z)*g(dist/rad)*(.36+top);
 }
 sea*=.84+.12*music7.x;

 float open5=smoothstep(245.,262.,clock);
 vec3 rd=normalize(vec3(q*.42,-1.));
 vec3 ro=vec3(-pan5,2.381/zoom5)/17500.;
 float h=dot(ro,rd);
 float far5=-h+sqrt(max(0.,h*h+1.-dot(ro,ro)));
 vec3 shell=normalize(ro+far5*rd);
 vec2 dome=shell.xy;
 // Glassy lamina and irregular distant pores, anchored to the inside face.
 vec2 tile=dome*vec2(17.,19.);
 vec2 I=floor(tile);
 float nearest=4.;
 for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){
  vec2 k=I+vec2(i,j);
  vec2 p=k+.16+.68*vec2(hash(k),hash(k+27.3));
  nearest=min(nearest,length(tile-p));
 }
 float field=wisps(dome*1.9+.09*plasma(dome*3.1),1.1);
 float marble=plasma(dome*3.2+.14*field);
 float port=g(nearest*11.)+.28*g((nearest-.12)*35.);
 vec3 hall=mix(vec3(.001,.006,.021),vec3(.009,.102,.128),top);
 hall+=vec3(.032,.21,.31)*(.18+field)*(marble+.12)*(.18+top*top);
 hall+=vec3(.09,.52,.63)*(.18+top*top)*(.41*port+.053*g(nearest*3.));
 vec2 lamp=vec2(.22,.59)-q;
 float shaft5=lamp.x/(lamp.y+.44);
 float haze=plasma(vec2(shaft5*2.+.005*t,.14))+.38*plasma(vec2(shaft5*4.,.64));
 hall+=vec3(.14,.9,1.1)*(.24+1.54*haze)*g(shaft5*1.5)*pow(top,2.8);
 hall+=vec3(.081,.33,.40)*g(length(q-vec2(.15,.15))*2.);
 frag=vec4(mix(mix(gas7,sea,water),hall,open5)+kick*(1.-.7*open5),1.);
}
