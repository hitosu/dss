uniform bool showProbe;
uniform vec4 pathEnds;
uniform int lights;
uniform vec4 lantern[5];
uniform vec3 emitter,target;uniform float scan,reply;
uniform sampler2D plate,drawing,depth,cover;uniform vec3 cd,A,B;
float z(vec2 p){return .1/max(.0001,1.-texture(depth,p).r);}
void main(){
 vec4 mark=texture(drawing,uv);
 vec4 obj=texture(plate,uv);
 vec3 rgb=mix(obj.rgb,mark.rgb,obj.a>.01?.92:.33);
 vec2 px=1./vec2(textureSize(plate,0));
 float dist=z(uv);
 float edge=0.;
 if(obj.a>.0){
  float scale=clamp(13./dist,.63,1.);
  for(int j=0;j<8;j++){
   float a=.785398*float(j);
   vec2 off=px*vec2(cos(a),sin(a))*scale;
   vec2 st=uv+off*2.78;
   float dz=z(st)-dist;
   float other=textureLod(plate,uv+off*1.33,0.).a;
   edge=max(edge,max(smoothstep(.017,.057,dz/dist),.79*smoothstep(.06,.09,abs(other-obj.a))*step(other,obj.a)));
  }
  rgb=mix(rgb,vec3(.046,.032,.06),max(edge,mark.a*.58));
 }
 // Analytical light from a tapering plasma stream, occluded by the airframe.
 vec3 ray=transpose(Q)*(F+((uv.x*2.-1.)*R+(uv.y*2.-1.)*.5625*U)/lens);
 if(showProbe){
 vec3 origin=transpose(Q)*eye-vec3(0,-3.85,0);
 float proj=-dot(ray.xz,origin.xz)/max(.0001,dot(ray.xz,ray.xz));
 float limit=min(dist,proj);
 vec3 hit=origin+ray*limit;
 float y=-hit.y;
 float r=length(hit.xz);
 float offset=length(origin+ray*clamp(-dot(ray,origin)/dot(ray,ray),0.,dist));
 float alpha=power+.72*sustain;
 float glow=ga(offset*.76)*.51+ga(offset*2.2)*.57+.18*ga(offset*.33);
 if(t<343.916667)rgb+=vec3(1.,.422,.086)*glow*(.064+.74*alpha);
 // Near the nozzle axis the closest-point approximation breaks down.
 // Integrate successive cross sections back from the physical lip at Y=-3.96.
 if(scene>=39. && ray.y>.54 && t<343.58333){
    float exitDepth=(-.11-origin.y)/ray.y;
    vec2 throat=origin.xz+ray.xz*exitDepth;
    float align=length(ray.xz)/ray.y;
    if(exitDepth>0. && length(throat)<3.8+align*42.){
       float total=0.,hot=0.;
       for(int n=0;n<32;n++){
          float h=.11+.037*float(n*n);
          float depth=exitDepth-(h-.11)/ray.y;
          if(depth<=0.)break;
          if(depth>dist+.002)continue;
          float tau=h*24./56.;
          int k=int(tau);
          vec4 parcel=mix(trail[k],trail[k+1],fract(tau));
          vec2 delta=origin.xz+ray.xz*depth-parcel.xy;
          float width=(.345+.030*h)*(.88+.71*parcel.w);
          float radial=length(delta)/width;
          float mass=(.15+1.12*parcel.w)*exp(-h/(1.45+7.25*parcel.w));
          float streak=.80+.20*sin(11.*atan(delta.y,delta.x)+h*.71-t*3.);
          float density=mass*(.05+.074*float(n))*(.059+.40*align);
          total+=density*(ga(radial)*streak+.108*ga(.56*radial));
          hot+=density*ga(1.66*radial);
       }
       float source=ga(length(throat)/.382)*(.37+.53*sustain)*step(exitDepth,dist+.002);
       rgb+=vec3(1.,.33,.035)*(total+source)+vec3(1.,.81,.41)*(hot+.68*source);
    }
 }else if(y>0.&&limit>.1&&t<343.58333){
  float delay=clamp(y*24./56.,0.,23.999);
  int j=int(delay);
  float f=clamp((y-trail[j].z)/max(.01,trail[j+1].z-trail[j].z),0.,1.);
  vec4 parcel=mix(trail[j],trail[j+1],f);
  hit.xz-=parcel.xy;
  r=length(hit.xz);
  float push=parcel.w;
  float powerAtRelease=.09+.54*push;
  alpha=powerAtRelease+.78*push;
  float wave=y*3.2-15.*t;
  float w=(.365+.047*sin(wave)*smoothstep(.0,1.3,y)+.032*y)*(.89+.23*powerAtRelease+.672*push);
  float theta=atan(hit.z,hit.x);
  float strand=.66+.16*sin(14.*theta+y*.51-t*3.)+.16*sin(23.*theta-y*.84+t*5.);
  float fade=exp(-y/(.6+powerAtRelease*4.65+push*5.05));
  vec3 gold=vec3(1.,.334,.038);
  float core=ga(r*1.65/w);
  float skin=ga(r/w)*strand;
  float outer=ga(r/(w*2.1));
  vec3 flame=(gold*(skin*1.25+.28*outer)+vec3(1.,.78,.38)*core)*fade*alpha;
  float ribs=pow(max(0.,sin((r/w)*15.+sin(y*1.63-t*3.)*.38-.42*y)),5.);
  float pulse=ga((r-w*.78)*12.)*smoothstep(.4,.99,sin(wave));
  flame+=vec3(1.,.48,.04)*(.26+.35*push)*pulse*alpha*fade;
  flame*=.73+.37*strand+.45*ribs;
  flame*=smoothstep(.0,.36,y);
  rgb=mix(rgb,rgb*vec3(.8,.41,.22),min(1.,outer*fade*alpha)*smoothstep(.0,.36,y));
  rgb+=flame;
 }
 }
 if(mode==13&&t>341.){
   // An expanding, tilted bow wave left at the departure point. The leading
   // glint uses the same changing perspective as the accelerating 3D probe.
   vec2 point=(uv*2.-1.)*vec2(1.,.5625);
   float age=t-343.5416667;
   vec2 start=pathEnds.xy,tip=pathEnds.zw;
   vec2 dir=tip-start;
   float len=length(dir);
   vec2 axis=len>.0001?dir/len:normalize(vec2(.47,.09));
   vec2 perp=vec2(-axis.y,axis.x);
   vec2 offset=point-start;
   vec2 p=vec2(dot(axis,offset),dot(perp,offset));
   float charge=smoothstep(-1.65,.0,age)*(1.-smoothstep(.0,.27,age));
   float burst=ga((age-.1667)*8.);
   float shoot=smoothstep(.0,.165,age)*(1.-smoothstep(.61,.88,age));
   float exitLight=ga((age-.84)*8.);
   vec3 quartz=vec3(.37,.86,1.),bone=vec3(1.,.73,.32);
   float r=length(offset);
   float radius=.181-.15*charge;
   float pinch=ga((r-radius)*350.)+.24*ga((r-radius)*76.);
   rgb+=quartz*charge*(.21*ga(r*11.)+.49*pinch+.24*ga(p.y*277.)*ga(p.x*4.));
   rgb+=burst*(bone+quartz)*(.31*ga(r*5.)+.97*ga(r*17.)+.77*ga(p.y*374.)*ga(p.x*2.8));
   if(age>0.){
      float lane=clamp(p.x/max(.001,len),0.,1.);
      vec2 nearTrail=p-vec2(lane*len,0.);
      float stream=length(nearTrail);
      float fade=smoothstep(-.12,.1,p.x)*(1.-smoothstep(.25,.79,age-.44*lane));
      float width=.003+(.014+.005*cos(107.*p.x-18.*age))*(1.-lane);
      float tails=ga(stream/width)+.26*ga(stream/(width*3.8));
      float threads=ga((stream-.016*sin(lane*3.14))*392.);
      rgb+=quartz*(tails+.43*threads)*fade*shoot;
      rgb+=vec3(1.,.93,.74)*ga(stream*612.)*shoot*(.36+.7*lane);
      float angle=atan(p.y,p.x*1.68);
      float shock=length(vec2(p.x*1.68,p.y))-.65*pow(age,.76);
      float envelope=(1.-smoothstep(.08,.86,age))*(.58+.32*cos(5.*angle+.76)+.1*sin(19.*angle));
      rgb+=quartz*envelope*(ga(shock*372.)+.35*ga(shock*66.)+.28*ga((shock+.019)*491.));
      float seed=fract(sin(floor(angle*26.2)*39.41)*772.9);
      float beam=ga((fract(angle*26.2)-.5)*19.)*ga((shock+.089*seed)*17.);
      rgb+=quartz*beam*envelope*step(.39,seed);
   }
   vec2 head=point-tip;
   float blue=shoot+.7*burst+1.2*exitLight;
   rgb+=blue*(quartz*(.37*ga(length(head)*12.)+.85*ga(length(head)*45.))+
        vec3(1.,.93,.82)*(ga(length(head)*108.)+.75*ga(head.y*428.)*ga(head.x*10.)+.64*ga(head.x*648.)*ga(head.y*19.)));
 }
 if(scan+reply>.0){
   vec2 screen=(uv*2.-1.)*vec2(1.,.5625);
   vec2 vec=target.xy-emitter.xy;
   float k=clamp(dot(screen-emitter.xy,vec)/max(dot(vec,vec),.00001),0.,1.);
   float dep=1./mix(1./emitter.z,1./target.z,k);
   float r=length(screen-emitter.xy-k*vec);
   float endD=length(screen-target.xy);
   float startD=length(screen-emitter.xy);
   vec3 cyan=vec3(.16,.8,1.);
   vec3 amber=vec3(1.,.51,.16);
   float travel=ga((k-travelTime)*8.);
   if(dist+.06>dep)rgb+=cyan*scan*((.72+1.15*travel)*ga(r*743.)+.25*ga(r*149.)+.078*ga(r*63.))*(.64+.36*pulse);
   if(dist+.5>emitter.z)rgb+=cyan*scan*(.96*ga(startD*91.)+.32*ga(startD*25.));
   if(dist>target.z*.55){
      rgb+=(scene>=9.&&scene<=11.?.33:1.)*(cyan*scan+amber*reply*beat)*(.64*ga(endD*56.)+.31*ga(endD*19.)+.66*ga(endD*160.));

   }
 }
 // The crest and stellar fronts refract the completed plate in wave.glsl.
 for(int k=0;k<lights;k++){
    vec4 lamp=lantern[k];
    if(dist<lamp.z*.77)continue;
    vec2 v=(uv*2.-1.)*vec2(1.,.5625)-lamp.xy;
    float d=length(v);
    vec3 c=lamp.w>0.?vec3(1.,.68,.21):vec3(.16,.86,1.);
    float a=abs(lamp.w);
    float speck=ga(v.y*397.)*ga(v.x*15.)+.67*ga(v.x*461.)*ga(v.y*27.);
    rgb+=a*c*(.16*ga(d*9.)+.52*ga(d*23.)+.93*ga(d*76.)+.69*speck*a);
    rgb+=a*vec3(.94,1.,1.)*ga(d*129.);
 }
 if(mode==0){
   vec3 D=Q*ray;
   mat3 local=transpose(mat3(A,B,cross(A,B)));
   vec3 ro=local*(eye-cd)/.09,rd=local*D/.09;
   vec3 box=vec3(1.067,1.,.077);
   vec3 d1=(-box-ro)/rd,d2=(box-ro)/rd;
   vec3 nearP=min(d1,d2),farP=max(d1,d2);
   float front=max(nearP.z,max(nearP.x,nearP.y));
   float back=min(farP.z,min(farP.x,farP.y));
   vec3 h=ro+rd*front;
   vec2 st=vec2(h.x-.071,h.y);
   vec2 label=.5+vec2(.516,-.516)*st;
   vec3 art=textureGrad(cover,clamp(label,.001,.999),dFdx(label),dFdy(label)).rgb;
   if(front>0.&&front<min(back,dist)){
     vec3 reflection=reflect(normalize(D),cross(A,B));
     float band=h.x-.44*h.y+reflection.z*4.-reflection.y*2.;
     vec3 glass=vec3(.42,.64,.86);
     vec3 ink=vec3(.012,.014,.029);
     float edge=max(abs(h.x)/box.x,abs(h.y));
     bool face=front==nearP.z;
     if(face){
       rgb=art*.99;
       if(h.z<0.)rgb=mix(ink,glass,.16+.18*ga((length(st)-.83)*31.));
       if(h.x<-.912){
        rgb=vec3(.043,.056,.09)+vec3(.074,.095,.11)*smoothstep(.35,.43,fract(h.x*108.));
        if(abs(h.y)>.917)rgb=glass*(.32+.4*ga((abs(h.y)-.94)*160.));
       }
       if(edge>.971||abs(h.x+.91)<.012){
        rgb=mix(rgb,glass,.42)+vec3(.45)*ga((edge-.987)*210.);
        if(edge>.996||abs(edge-.974)<.0025||abs(h.x+.914)<.003)rgb=ink;
       }
       if(abs(abs(h.y)-.944)<.023&&abs(abs(st.x)-.55)<.084)rgb=mix(rgb,glass,.38)+.31*ga((abs(h.y)-.959)*470.);
       rgb+=vec3(.42,.69,.85)*(.034+.14*ga(band*2.)+.12*ga((band-.64)*25.));
       rgb+=vec3(1.,.78,.39)*ga((band-.25)*26.)*(.13+.49*step(.964,edge));
     }else{
       rgb=ink+.47*glass*(.57+.22*cos(h.z*188.));
       if(abs(h.z)>.069||abs(h.z-.017)<.004)rgb=glass;
       if(abs(h.z-.032)<.006)rgb=ink;
     }
     rgb+=vec3(1.,.82,.47)*ga((h.x+1.04)*42.)*ga((h.y-.64+.19*(t-4.))*2.4);
   }
   vec2 glint=(uv-vec2(.298,.612))*vec2(1.,.5625);
   rgb+=vec3(1.,.71,.32)*beat*(.28*ga(length(glint)*8.)+.32*ga(glint.y*271.)*ga(glint.x*4.));
   rgb+=vec3(1.,.59,.22)*ga((t-4.875)*22.)*.82*ga(length(uv-vec2(.33,.43))*7.);

 }
 frag=vec4(rgb,1.);
}

