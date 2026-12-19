// Ray interval in a slowly tumbling quartz prism. Eye at z = 0.
uniform sampler2D inclusions;
uniform int cutStyle;
float runeBand(vec2 p){
 vec2 g=vec2(p.x*30.,(p.y-.012)*41.);
 return ancient(vec2(fract(g.x)-.5,g.y),5.*floor(g.x)+3.,clamp(log2(180.*fwidth(g.x)),0.,3.));
}
mat2 axle(float a){return mat2(cos(a),sin(a),-sin(a),cos(a));}
vec3 localQ(vec3 q){
 q.xy=axle(.026-.004*t)*q.xy;
 q.xz=axle(.068*sin(.24*t-.64))*q.xz;
 q.yz=axle(.14*cos(.31*t))*q.yz;
 return q;
}
void planeQ(vec3 n,float r,vec3 o,vec3 d,inout vec2 span,inout vec3 face,inout vec3 back,inout vec2 gaps){
 float den=dot(n,d);
 float a=(r-dot(n,o))/(abs(den)<.000001?.000001:den);
 if(den<0.){
   if(a>span.x){gaps.x=span.x;span.x=a;face=n;}
   else gaps.x=max(gaps.x,a);
 }else{
   if(a<span.y){gaps.y=span.y;span.y=a;back=n;}
   else gaps.y=min(gaps.y,a);
 }
}
vec3 quartz(vec3 col,vec2 p){
 if(cutStyle<3&&abs(p.y)>.47)return col;
 vec3 o=localQ(vec3(cutStyle==0?.075:0.,.034,-1.71+.006*t));
 vec3 d=localQ(vec3(p,1.46));
 vec2 span=vec2(0.,10.),gaps=span;
 vec3 n=vec3(0.),b=n;
 if(cutStyle>=3){
    const vec2 cuts[24]=vec2[](
      vec2(-.99,-.20),vec2(-.61,-.36),vec2(.30,-.22),vec2(.68,-.10),
      vec2(1.02,.28),vec2(.23,.32),vec2(-.42,.195),vec2(-.82,.10),
      vec2(-.91,-.41),vec2(.43,-.21),vec2(.71,-.11),vec2(.94,.11),
      vec2(.63,.48),vec2(-.19,.32),vec2(-.67,.14),vec2(-.81,-.06),
      vec2(-.85,.11),vec2(-.61,-.28),vec2(-.11,-.46),vec2(.52,-.36),
      vec2(.82,-.16),vec2(.74,.23),vec2(.23,.49),vec2(-.52,.36));
    int base=(cutStyle-3)*8;
    planeQ(vec3(.02,.04,-1.),.19,o,d,span,n,b,gaps);
    planeQ(vec3(-.065,.17,1.),.24,o,d,span,n,b,gaps);
    for(int k=0;k<8;k++){
       vec2 v=cuts[base+k],w=cuts[base+(k+1)%8];
       vec2 dir=normalize(vec2(w.y-v.y,v.x-w.x));
       float r=dot(v,dir);
       float a=float(k)*4.63;
       planeQ(vec3(dir,.09*sin(a)),r,o,d,span,n,b,gaps);
       planeQ(vec3(dir,-.73+.25*cos(a)),r+.018+.045*sin(a+.1),o,d,span,n,b,gaps);
       planeQ(vec3(dir,.68+.29*sin(a)),r+.012+.055*cos(a),o,d,span,n,b,gaps);
    }
 }else for(int k=0;k<8;k++){
    float a=float(k)*.785398;
    vec3 h=vec3(0.,sin(a),cos(a));
    h.x=(cutStyle==0?.091:.018)*sin(4.2*float(k));
    if(k==4)h.x=.004;
    float r=.152+.017*h.y*h.y+.007*sin(2.3*float(k));
    if(cutStyle==0)r+=.048*abs(h.y)+.013*cos(5.*a);
    if(cutStyle==1)r+=.042;
    planeQ(h,r,o,d,span,n,b,gaps);
    float signX=k<4?-1.:1.;
    float c=1.570796*float(k)+.31;
    if(cutStyle==0){
       float end=signX<0.?.88:1.045;
       planeQ(vec3(signX,(signX<0.?.63:1.55)*cos(c+.61),.77*sin(c)),end+.071*sin(12.7*c),o,d,span,n,b,gaps);
    }else planeQ(vec3(signX,1.04*cos(c),1.31*sin(c)),1.045+.044*sin(7.*c),o,d,span,n,b,gaps);
 }
 if(span.y<=span.x)return col;
 vec3 front=o+span.x*d,farQ=o+span.y*d;
 n=normalize(n);b=normalize(b);
 float thick=length(farQ-front);
 float edge=ga(thick*99.);
 float ridge=ga((span.x-gaps.x)*280.)+.57*ga((gaps.y-span.y)*284.);
 float power=beamPower+.29*retained+.22*titleCharge;
 float angle=1.-abs(dot(n,normalize(d)));
 float fres=angle*angle;
 vec3 normalRay=refract(normalize(d),n,.785);
 vec3 q=front+normalRay*(.036/max(.31,abs(normalRay.z)));
 float scale=cutStyle>=3?(cutStyle==3?1.14:1.23):(cutStyle==0?1.32:1.45);
 if(cutStyle==0)q.x-=.069;
 vec2 coord=vec2(.5+q.x/scale,.5-q.y*8./scale);
 vec3 letter=texture(letters,clamp(coord,.001,.999)).rgb;
 vec2 slide=(n.xy*.056+b.xy*.025+normalRay.xy*.025)*thick*2.8;
 vec2 rayUV=clamp(uv+slide,.001,.999);
 vec3 sky=texture(film,rayUV).rgb;
 sky.r=texture(film,clamp(rayUV+.042*slide,.001,.999)).r;
 sky.b=texture(film,clamp(rayUV-.042*slide,.001,.999)).b;
 vec3 mineral=texture(inclusions,front.xy*vec2(.54,1.77)+front.z*.39+.5).rgb;
 float vein=smoothstep(.48,.83,mineral.r);
 vec3 tint=mix(vec3(.14,.81,1.3),vec3(1.34,.054,.56),smoothstep(-.18,.17,front.y+.16*front.x));
 if(cutStyle==0||cutStyle>=3)tint=mix(vec3(.11,.53,1.19),vec3(.87,.37,1.14),smoothstep(-.25,.18,front.y-.2*front.x));
 if(cutStyle==1)tint=mix(vec3(.76,.006,.18),vec3(1.36,.025,.49),smoothstep(-.15,.14,front.y+.17*front.x));
 if(cutStyle==2)tint=vec3(.24,.86,1.33);
 float facet=abs(n.y)+.79*abs(n.x);
 float sheen=ga((front.x+.81*front.y-.72*sin(.39*t))*9.);
 float glint=.32+sheen+vein*.52;
 vec3 body=mix(col,sky,.34)*mix(vec3(.98),vec3(.32,.56,.78),.49*facet+.12*thick+.23*power);
 body+=tint*((.022+.10*power)*(.2+vein)+(.07+.48*power)*glint*facet+.18*fres);
 body+=mix(tint,vec3(.85,1.,1.),.4)*(.24+1.05*power)*(.41+glint)*(edge+.58*ridge);
 if(cutStyle>=3){
    body=mix(col,body,.69);
    body+=tint*power*(.08+.21*facet)*vein;
 }
 float charge=titleCharge;
 float fracture=ga((mineral.g-.42)*43.)*smoothstep(.24,.69,mineral.r);
 if(cutStyle==0||cutStyle>=3){
    float bands=runeBand(vec2(q.x,abs(q.y)-.089))*(1.-smoothstep(.011,.013,abs(abs(q.y)-.101)))*(1.-smoothstep(.51,.63,abs(q.x)));
    body+=tint*(.07+.35*power)*fracture+bands*vec3(.36,.81,1.)*(.12+charge*.73);
    body+=vec3(.49,.62,1.)*ga((abs(q.y)-.079)*700.)*smoothstep(.34,.57,abs(q.x))*charge;
 }
 if(cutStyle==1){
    body=body*vec3(.92,.22,.47)+tint*(.06+power*.32)*(.37+vein+fracture+.67*sheen);
    for(int k=1;k<=7;k++){
        vec2 trail=coord+float(k)*vec2(.0014,-.012);
        body+=charge*vec3(.19,.005,.045)*texture(letters,clamp(trail,.001,.999)).r;
    }
 }
 if(cutStyle==2){
    body=mix(col,body,.18)+tint*(.02+.36*power)*(fracture*.26+ridge*sheen+edge);
 }
 vec3 ink=mix(vec3(.28,.94,1.36),vec3(.98,1.12,1.24),smoothstep(.38,.98,charge));
 body=mix(body,body*vec3(.11,.16,.28),min(1.,charge*2.8)*(.09+.89*letter.b));
 vec2 echo=vec2(.5+(farQ.x-(cutStyle==0?.069:0.))/scale,.5-farQ.y*8./scale);
 if(cutStyle==1)ink=vec3(1.7,.86,.97);
 if(cutStyle==2)body*=1.-charge*letter.b*.63;
 body+=charge*tint*texture(letters,clamp(echo,.001,.999)).g*.21;
 body+=charge*ink*(1.5*letter.r+.53*letter.g)+charge*tint*(.79*letter.b+.08*vein);
 return mix(col,body,smoothstep(0.,.004,thick));
}