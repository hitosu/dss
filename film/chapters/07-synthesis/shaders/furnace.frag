uniform int act;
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
 frag=vec4(gas7+kick,1.);
}
