uniform float skyRoll,jetAngle;
in vec2 uv;out vec4 col;
vec3 heavens(vec2 p){
 vec2 st=turn(-skyRoll)*p;
 st=turn(.68*sin(float(shot)*2.31))*st;
 vec2 q=.5+st*vec2(.33,.37);
 vec3 a=texture(veil,q).rgb,b=texture(clouds,.5+turn(float(shot))*(st*.335)).rgb;
 float l=dot(a,vec3(.86,.43,.84)),m=dot(b,vec3(.48,.62,.25));
 vec3 bg=vec3(.011,.013,.049)+hue*(.064+1.13*l)+a.bgr*.21+cold*(.045+.46*m)*smoothstep(-.8,.92,st.x+.57*st.y);
 for(int i=0;i<3;i++){
   vec2 g=st*(i==0?44.:i==1?14.:6.);
   vec2 cell=floor(g),d=fract(g)-.5+.67*(vec2(h(cell),h(cell+35.))-.5);
   float rnd=h(cell+92.),r=length(d);
   float br=ga(r*(i==0?27.:i==1?54.:87.))+.136*ga(r*(i==0?14.:18.));
   if(i==2)br+=.46*(ga(d.x*270.)*ga(d.y*17.)+ga(d.x*12.)*ga(d.y*305.));
   bg+=mix(vec3(1.,.64,.37),vec3(.6,.8,1.),h(cell+8.))*br*smoothstep(.87,.995,rnd)*(.63+.58*beat.z);
 }
 return bg;
}
void main(){
 vec2 p=(uv-.5)*screen;
 vec2 lens=p;
 if(shot==36){
    vec2 q=p-holeCentre();
    float r=max(length(q),.001);
    float scale=horizon()/max(r,horizon());
    lens=holeCentre()+turn(.09*scale*scale)*q*(1.-1.48*scale*scale);
 }
 if(shot==24){
    float r=length(p);
    float w=ga(r*3.45)*(.58+.28*u+.17*beat.x);
    lens=turn(w*(shot==24?1.1:-1.55))*p*(1.+1.66*w);
 }
 vec3 bg=heavens(lens);
 vec2 d=p-source;
 float r=length(d);
 float E=pulse();
 float strength=.61+.36*beat.y+.15*beat.w;
 float glow=ga(r*4.)+.55*ga(r*12.)+.14*ga((r-.109)*51.);
 vec3 sun=ice*glow*strength+vec3(.8,.92,1.)*(2.1*ga(130.*r)+.95*ga(d.x*411.)*ga(d.y*9.)+.86*ga(d.y*454.)*ga(d.x*3.));
 // Scattered starlight only in the nebula. No additive term in the final pass.
 vec2 skyPos=turn(-skyRoll)*lens;
 float dust=.52*texture(veil,.5+skyPos*.37).b+.48*texture(clouds,.5+.32*skyPos).r;
 bg+=sun*(.22+.78*transit)+E*(ice*(.18*ga(r*3.)+.52*dust)+bg*.24);
 vec3 night=bg-sun*(.22+.78*transit);
 // Distinct cuts. Hold each sky grade throughout the take.
 if(shot==7){
    float outflow=smoothstep(.69,.95,u);
    bg=night*mix(vec3(.80,.54,.71),vec3(.165,.092,.192),outflow)+sun*mix(1.21,.62,outflow);
 }
 if(shot==6||shot==8)bg=night*(shot==6?vec3(.24,.15,.25):vec3(.165,.095,.205))+sun;
 bg+=jets(skyPos,turn(-skyRoll)*source,1.47,jetAngle,E,.84+.18*beat.y+.12*beat.z,t);
 float jump=smoothstep(288.48,289.22,t);
 vec2 focus=mix(moon.xy,vec2(-.19,.015),jump);
 vec2 ray=p-focus;
 vec2 ground=focus+ray*(1.-.995*jump);
 bg=satellite(ground,bg)+spray(ground);
 if(shot==36)bg=lensDisc(bg,p);
 if(shot==24){
    float k=length(p);
    bg+=mix(hot,cold,.5+.5*cos(3.*atan(p.y,p.x)+2.*t))*ga((k-.16)*83.)*(.54+.62*beat.x);
    bg*=smoothstep(.075,.14,k);
 }
 if(shot==43 && t>288.48){
    float len=max(.0001,length(ray));
    vec2 dir=ray/len;
    float age=t-289.19;
    float outer=smoothstep(-.25,.14,age);
    float leave=smoothstep(.04,.82,age);
    float rad=.002+2.55*pow(outer,3.);
    float rings=1./(.055+len);
    float angle=atan(dir.y,dir.x);
    float field=textureLod(clouds,vec2(.5+.32*dir.x,.5+.32*dir.y)+vec2(.021*rings-age*.53),1.).r;
    float cut=rad-len*(1.+.08*field);
    float channel=smoothstep(-.018,.018,cut);
    vec3 exitSky=galaxy(focus+ray*(1.+.46*(1.-leave)),night);
    vec3 tunnel=mix(vec3(.046,.015,.13),vec3(.97,.38,.105),field)*(.36+field*2.);
    tunnel+=vec3(.1,.56,1.)*pow(.5+.5*sin(7.*rings-age*35.+field*6.),5.)*1.2;
    float hole=smoothstep(-.03,.03,.016+2.1*smoothstep(.025,.57,age)-len);
    bg=mix(bg,mix(tunnel,exitSky,hole),channel);
    float energy=smoothstep(-.61,-.075,age)*(1.-leave);
    float lines=pow(.5+.5*sin(191.*angle+8.*sin(34.*angle)),12.)*ga(len-.7)*.34;
    bg+=energy*(vec3(.33,.73,1.)*(lines+.72*ga(4.*len)+2.*ga(cut*12.))+vec3(1.,.6,.27)*ga((age+.02)*9.)*.45);
 }

 col=vec4(bg,110.);
}
