uniform sampler2D letters;
uniform vec3 hit;
uniform vec2 surgeScale;
vec2 travel(vec2 q){
 float t=T-323.;
 float zoom=1.815714+.17*smoothstep(0.,10.,t)+.59*smoothstep(16.,24.,t);
 float r=length(q);
 float w=exp(-pow(abs((t-11.04)*2.2+r-0.62)*2.2,2.));
 q+=q*vec2(.115,-.13)*w;
 return q/zoom;
}
vec3 arcs(vec2 p,vec2 a,vec2 b,vec2 bend,float ra,float rb){
 float t=T-323.;
 float lock=smoothstep(9.74,11.04,t)*(1.-smoothstep(16.,20.7,t));
 float appear=smoothstep(3.1,8.,t)*(1.-smoothstep(19.,21.8,t));
 vec2 q=p-bend;
 float split=tanh(q.x*9.);
 float drain=smoothstep(16.2,21.2,t);
 float warp=(1.-lock);
 vec2 target=mix(a,b,.5+.46*split);
 vec2 z=mix(p,q,warp*.88);
 z.y-=(.029-.009*tanh(p.x*14.))*lock;
 z.y-=warp*(target.y*.52+sin(10.*z.x+t*.83)*.048);
 z.x+=warp*(.037*sin(20.*z.y+t)+.095*split);
 float wing=tanh(p.x*42.);
 vec2 sink=mix(a,b,.5-.5*wing);
 vec2 drawn=p-sink*drain;
 drawn.x+=.16*wing*drain;
 drawn.y+=.013*drain*sin(drawn.x*44.+t*4.);
 z=mix(z,drawn*vec2(1.,1.+drain),smoothstep(.0,.6,drain));
 float width=.416-.017*smoothstep(11.,16.,t);
 vec2 st=.5+z/vec2(width*2.,width*.52);
 float grain=textureLod(gas,vec2(st.x*2.-t*.13,st.y*.48+.14*sin(st.x*41.-t*3.)),1.).r;
 vec3 ink=texture(letters,st).rgb;
 vec3 glow=textureLod(letters,st,5.).rgb;
 vec3 color=(ink*(.94+.34*grain+.31*hit.y+.15*hit.z)+.32*glow)*(1.-smoothstep(.477,.5,abs(st.x-.5)));
 vec2 echo=.5+q/vec2(width*2.,width*.52);
 float nearDisk=min(length(p-a)/ra,length(p-b)/rb);
 color+=texture(letters,echo).rgb*.62*(1.-smoothstep(.47,.5,abs(echo.x-.5)))*(1.-smoothstep(1.35,1.95,nearDisk))*lock;
 color*=.16+.84*smoothstep(7.6,10.9,t);
 color*=1.-.88*drain;
 float ribbon=0.;
 for(int i=0;i<7;i++){
   float f=float(i)-3.;
   float v=z.y-.005*f-.012*sin(z.x*12.+f*.6+t*1.73)-.004*sin(31.*z.x-t*2.+f);
   float fleck=exchangeWisp(vec2(z.x*1.9+.12*t*cos(f*3.),v*17.+.35*f),.82);
   float depth=.5+.5*cos(z.x*12.+f*.6+t*1.73);
   ribbon+=(g(v*1180.)+.18*g(v*207.))*(.44+.56*depth)*(.31+1.41*fleck)*(.63+.36*sin(f+z.x*23.-t*2.));
 }
 color+=mix(fire,ice,.5+.5*split)*ribbon*warp*(.34+hit.x)*(1.-smoothstep(.16,.48,abs(z.x)));
 float wave=(length(p)-.63*(11.55-t));
 float crest=(.085*g(wave*19.)+.15*g(wave*117.)+.044*g((wave-.026)*168.))*smoothstep(10.4,10.97,t)*(1.-smoothstep(11.13,11.55,t));
 return color*appear+crest*mix(ice,fire,.5-.5*split);
}
