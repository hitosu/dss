uniform vec4 arcLight[5],sideLight[5];
uniform bool sideActive;
uniform bool beatArc;
in vec3 W,N,V;flat in vec3 anchor;
in vec4 tag;
out vec4 col;
float cover(vec3 P,vec3 n,bool isSun){
 vec3 p=proj(P+.018*n,isSun);
 if(max(abs(p.x-.5),abs(p.y-.5))>.498||p.z>1.||p.z<0.)return 1.;
 float s=0.;
 p.z-=isSun?.000055:.00037;
 for(int i=0;i<4;i++){
 vec3 q=p+vec3(i<2?-.00018:.00018,(i%2)==0?-.00018:.00018,0.);
 s+=isSun?texture(sunMap,q):texture(keyMap,q);}
 return .25*s;
}
vec3 texel(vec3 o,vec3 w,vec2 k){
 o=.25+.218*o;
 return texture(atlas,k+o.xy).rgb*w.z+texture(atlas,k+o.zy).rgb*w.x+texture(atlas,k+o.xz).rgb*w.y;
}
void main(){
 vec3 D=normalize(eye-W),n=normalize(N);
 if(dot(n,D)<0.)n=-n;
 vec3 L=transpose(keyF)[2],S=starDir;
 float key=cover(W,n,false),shadow=cover(W,n,true);
 float nd=dot(n,L),ns=max(0.,dot(n,S)),NV=sat(dot(D,n));
 float facing=.57*max(0.,nd)+.43*smoothstep(.14,.245,nd);
 float F=pow(1.-NV,2.4);
 float shine=pow(sat(dot(n,normalize(L+D))),27.)*key;
 float flare=pow(sat(dot(n,normalize(S+D))),17.)*shadow;
 float energy=pulse();
 float beam=energy*shadow*filterIce(W);
 int type=int(tag.x+.5);
 float seed=tag.y;
 if(shot==17 && type==7 && seed>89.){
    float h=tag.z;
    float lane=tag.w+.11*sin(10.*h+.8*seed+1.4*tag.w);
    float front=ga((h-.018)*9.);
    float train=smoothstep(-.09,.04,h)*ga(h*2.98);
    float fil=.49+.51*cos(31.*lane+4.*sin(h*6.+seed));
    vec3 veil=mix(vec3(.55,.08,1.),vec3(.04,1.,.79),smoothstep(-.58,.4,lane));
    vec3 light=veil*(front+.76*train)*(.48+.52*fil)*ga(1.6*lane);
    light+=vec3(.62,1.,.96)*(1.7*front+.47*train)*ga(6.*lane);
    light+=vec3(.68,.47,1.)*ga(14.*(lane+.46))*train;
    col=vec4(light*(1.-smoothstep(.78,1.,abs(tag.w))),0.);return;
 }
 vec3 q=V/tag.z;
 vec3 w=pow(abs(normalize(cross(dFdx(q),dFdy(q))))+.055,vec3(3));w/=dot(w,vec3(1));
 vec3 rock=texel(q,w,vec2(0));
 vec3 paint=texel(q,w,vec2(type>=5?.5:0.,type==2||type==6?.5:0.));
 float g=dot(paint,vec3(.28,.56,.16));
 float b=dot(rock,vec3(.27,.48,.25));
 if(tag.z>70.&&type!=7){
   vec2 st=(abs(n.x)>.84?q.zy:q.xz)*2.75;
   vec2 uv=.5+.43*sin(2.86*st+2.17);
   vec3 layers=texture(atlas,uv*.5+(type==5?vec2(.5,0.):vec2(0.))).rgb;
   rock=.5*rock+.43*layers+.18*texture(sea,uv).rgb;
   g=.21*g+.79*layers.g;b=dot(rock,vec3(.27,.48,.25));
   q*=3.14;
 }
 float line=sin(21.*q.y+7.*q.x+3.*sin(q.z*4.)+3.6*b+seed);
 float hatch=.16*ga(10.*line)+.12*ga(20.*sin(38.*q.x+12.*q.z+5.*b));
 float veins=smoothstep(.39,.75,g);
 float band=tag.w;
 float spark=pow(.5+.5*sin(seed*7.1+floor(t*2.8)*1.1),7.);
 float ping=spark*beat.z;
 float contact=(.38+.62*key)*(.57+.43*shadow);
 vec3 tint=mix(hot,cold,.5+.49*cos(seed*3.73));
 // Between sweeps the material reads as an occluding mass.
 float side=pow(sat(nd),1.35)*key;
 float cut=smoothstep(.09,.25,nd)*key;
 float caught=beam*(.06+.94*max(ns,F));
 float glint=pow(sat(1.-NV),3.)*shadow;
 vec3 rim=ice*shadow*((.20+.98*beam)*ns+(.32+beam)*glint);
 vec3 top=mix(cold,vec3(.94,.9,1.),.37)*(.51*side+.16*cut)*(.68+.39*beam);
 vec3 bounce=hue*.073*sat(-nd)*(.3+.65*b);
 vec3 light=vec3(.038,.030,.072)+bounce+top+rim;
 vec3 C=(rock+.029)*(1.25-hatch)*light+.084*top+.33*rim;
 C+=cold*(.13+.6*b)*shine+ice*flare*(.51+beam);
 C+=tint*(caught*1.32+ping*.38)*smoothstep(.38,.61,b)*(.31+F+.61*ns);
 C+=vec3(.011,.008,.022);
 float facet=.09+.49*side+.22*cut+.38*F+.57*caught+.64*ns*shadow;
 float drum=.43+1.1*beat.x+.2*beat.w;
 float metal=.55+.65*beat.y+.57*ping;
 if(type==1||type==2||type==3){
   float edge=smoothstep(.17,.64,band);
   float vent=pow(sat(band),3.);
   float fil=ga(line*3.2);
   C+=min(1.,facet+.16)*.64*hot*(edge*(.15+.68*g)+vent*(.38+veins+fil*.36))*drum;
   C+=.72*cold*vent*vent*metal*(.34+.56*facet)*(.22+.61*fil);
   C+=tint*(.33*ping+.26*beat.y)*F;
   if(type==2)C+=paint*light*.44;
   if(type==3)C+=hot*(.38+.7*beat.x)*ga((b-.41)*27.)*contact;
 }
 if(type==4){
   float al=.4+.65*b;
   C=light*(.17*al+.09)*tint+.58*rim+hot*drum*min(1.,facet+.08)*pow(sat(band),2.)*(.44+.56*b)+cold*(shine+.2*F)*metal;
   C+=cold*pow(sat(band),5.)*.37;
   C+=hot*(.04+.44*ping+.22*beat.x)*min(1.,facet)*(.24+1.2*b+.54*F);
   C+=rock*light*.64;
 }
 if(type>=5){
   vec2 st=gl_FragCoord.xy/res;
   vec3 normal=view*n;
   vec2 delta=normal.xy*min(.084,tag.z*.31/max(2.,(view*(W-eye)).z))/screen;
   vec2 tc=clamp(st+delta,.001,.999);
   float z=(view*(W-eye)).z;
   vec4 thru=texture(plate,tc);
   if(thru.a<z)thru=texture(plate,st);
   vec3 rainbow=.54+.46*cos(vec3(.1,2.2,4.4)+NV*8.+g*3.+seed);
   float xtal=pow(1.-NV,3.)+.065;
   vec3 glass=thru.rgb*(.52+.31*NV)*mix(vec3(1),tint,.23)+paint*(.18+.41*key*facing);
   glass+=tint*(.11+.18*metal)*(.61+.56*b)+rainbow*(xtal*.66+g*.4)*(.48+.8*beam);
   glass+=ice*beam*(.12+.53*ns+g*.54)+rainbow*(.52*beam+.11)*veins;
   glass+=vec3(.77,.96,1.)*(shine*.83+flare*1.13+xtal*.44)*(.7+.81*metal);
   glass+=hot*drum*pow(sat(band),3.)*(.44+veins*.55);
   float transmission=clamp(.11+.34*facet+.26*beam+.18*ns,.09,.95);
   C=glass*transmission+rim*.28+vec3(.016,.013,.036)+.24*shine*cold;
   C+=.24*tint*F*(.28+.72*cut);
   if(shot==32)C+=.105*glass;
   if(shot==33){
    vec3 prism=.5+.5*cos(vec3(0.,2.12,4.2)+NV*8.+seed+2.*g);
    C=C*.73+prism*(.054+.23*beam)*(.19+F+.48*veins);
    C+=nucleus(W,D,anchor,n,g,beam);
   }
   if(type==7){
    float v=V.z+.4*sin(seed+V.z)+.65*V.y;
    float w=band-.36-.045*sin(v*1.45+t*.76)-.063*sin(v*.3-.4*t);
    float field=ga(w*3.6)+.4*ga((w+.14)*16.);
    float stream=.56+.17*sin(v*9.+2.*t)+.22*sin(17.2*v+.5*sin(8.*v)+t)+.11*sin(34.*v);
    vec3 flame=mix(hot,cold,smoothstep(-.2,.18,w));
    float brightness=stream*(.24+beat.x*.53+beat.y*.23+beam*.45)+.23*beat.z*ga(sin(4.2*v)*2.);
    float fade=smoothstep(0.,.14,band)*smoothstep(0.,.18,1.-band)*smoothstep(0.,4.,98.-V.z);
    float span=(field*brightness+ga((w+.1)*29.)*.55)*fade;
    if(shot==20||shot==34){
        float bandY=(band-.363636)*10.;
        float strength=polarPhase(W.z,seed-1.);
        float filaments=.57+.19*sin(v*9.+1.7*t+1.7*sin(v*3.))+.17*cos(31.*v+sin(v*13.)-t);
        float above=W.y-soil(W.xz,0.);
        float falloff=smoothstep(.08,.85,above);
        if(shot==34)falloff*=smoothstep(.015,.32,NV);
        float core=ga(2.5*bandY);
        vec3 dye=polarColor(W.z,seed-1.);
        col=vec4((dye*(.34+.78*filaments)*ga(.48*bandY)+(.48*dye+.23)*core)*falloff*strength*fade*.39,0.);return;
    }
    if(shot==12||shot==17||shot==35){
        span*=.75*polarPhase(W.z,seed-1.);
        // Long sight lines cross several additive curtains. Account for their
        // finite scattering capacity when the star coincides with a drum hit.
        if(shot==17)span*=.52;
      if(shot==12||shot==17)span/=1.+energy*(.79+.86*beat.x+.52*beat.y);
        flame=mix(flame,polarColor(W.z,seed-1.),.6);
    }
    col=vec4(flame*span*(1.+1.13*energy*energy)*(shot==21?.21:.78),0.);return;
   }
   if(type==8){
    vec3 rr=view*reflect(-D,n);
    vec3 mirror=texture(clouds,.5+.41*rr.xy).rgb;
    float wave=ga((NV-.24)*16.);
    C=mix(thru.rgb,texture(plate,clamp(st-delta*2.2,.01,.99)).rgb,.69)*(.29+.32*sat(facet)-.17*F);
    C+=mirror*vec3(.71,.51,.72)+rainbow*(.08+.75*F+.22*wave);
    C+=hot*(.23*veins+.27*F)*drum+cold*(.54*flare+1.3*shine+.15*wave+.21*beam)*metal;
    C+=vec3(1.,.97,.91)*pow(sat(dot(n,normalize(S+D))),82.)*shadow*2.3;
   }
 }
 float Z=(view*(W-eye)).z;
 C+=ice*.008*smoothstep(2.,43.,Z);
 if(shot==33)C+=refractedLight(W,n,b,anchor);
 if(shot==12||shot==17||shot==35)C+=airLight(W,n,D,b);
 if(shot==36){
    // Sample the two arms and the lensed crest as separate back lights.
    // Leave the face in shadow and catch only facets looking into the disk.
    vec2 mid=holeCentre();
    mat2 tilt=turn(discAngle());
    vec3 Ncam=view*n;
    vec3 Pcam=view*(W-eye);
    vec2 offset=(1.47*Pcam.xy/max(.01,Z)-mid)/horizon();
    float warmth=0.;
    for(int k=0;k<3;k++){
       vec2 sector=k==0?vec2(-1.91,-.19):k==1?vec2(1.83,-.08):vec2(-.51,1.22);
       vec3 dir=normalize(vec3(mid+horizon()*(tilt*sector),1.47));
       float mu=dot(Ncam,dir);
       float bevel=smoothstep(-.31,.085,mu)*pow(1.-NV,2.25);
       float facet=pow(sat(mu),.8);
       warmth+=(k==0?.55:k==1?.19:.26)*(.97*facet+.82*bevel);
    }
    float distanceFade=1./(1.+.085*dot(offset,offset));
    float weight=(type==3?.20:1.)*(.44+.94*distanceFade);
    C*=vec3(.86,.70,.76);
    C+=vec3(1.72,.54,.143)*discPower()*weight*warmth*(.61+1.17*b);
 }
 if(tag.z>70. && (shot==11||shot==20||shot==34))C*=shot==20?.56:shot==34?.48:.71;
 if(shot==6||shot==8)C*=.87;
 if(shot==4||shot==10||shot==11||shot==14||shot==16||shot==31){
    float roll=sat(dot(n,normalize(-L+1.16*S)));
    float edge=pow(roll,3.)*(.25+.75*shadow);
    C+=mix(cold,ice,.39)*(.16+.25*b)*edge*(.56+.96*beam+.44*beat.y);
    if(shot==14||shot==16)C+=hot*pow(sat(band),2.)*(.05+.19*beat.x)*(.19+edge+.5*side);
    if(shot==4)C+=hot*(.43+.85*beat.z)*pow(sat(dot(n,normalize(D-L))),9.)*(.17+F);
 }
 if(shot==20||shot==34)C=polarRock(W,n,D,shadow,beam,b,band);
 if(shot==13||shot==21)C=faultLight(W,n,D,band,beam,shadow,b);
 if(shot==21)C=C*vec3(.71,.84,.94)+vec3(.055,.013,.05)*b;
 if((beatArc||shot==13||shot==14||shot==19||shot==21||shot==22||shot==32||shot==38)&&arcLight[0].w>0.){
    vec3 sparks=vec3(0.);
    for(int i=0;i<5;i++){
       vec3 d=arcLight[i].xyz-W;
       float r2=dot(d,d);
       vec3 ray=normalize(d);
       float lambert=sat(dot(n,ray));
       float spec=pow(sat(dot(n,normalize(D+ray))),14.);
       float occlusion=1.;
       if(shot==13||shot==21)occlusion=rockShadow(W,d);
       if(shot==14)occlusion=.045+.955*bedVisibility(W,d);
       float power=arcLight[i].w/(.38+r2)*exp(-.047*r2)*occlusion;
       if(shot==21){
           sparks+=power*(vec3(1.64,.43,.085)*(.19+.97*lambert)*(.31+.88*b)+vec3(1.4,.87,.25)*(spec+exp(-4.*r2)));
           continue;
       }
       if(shot==19||shot==22||shot==32||shot==38){
           vec3 dye=shot==22?vec3(1.,.38,1.52):vec3(.18,.98,1.41);
           sparks+=power*(dye*(.102+.48*lambert+.24*F)+vec3(.85,.94,1.24)*(spec+.64*exp(-5.*r2)));
           continue;
       }
       sparks+=power*((.24+.76*lambert)*(.56+.78*b)*vec3(.37,.64,1.46)
                 +vec3(.92,1.06,1.2)*(.84*spec+1.32*exp(-5.*r2)));
    }
    C+=1.47*sparks/(vec3(1.)+.47*sparks);
 }
 // Cool silhouette of the spiral. Preserve its full, stellar fluorescence.
 if(shot==8)C*=vec3(.59,.43,.55);
 vec3 relit=flash(W,n,D,S,beam,rock,b,g,F,seed,type);
 // Preserve the hue of hot emitters and the drawing inside the bright folds.
 if(shot==13||shot==21){
    float vein=smoothstep(.46,1.41,C.r);
    C+=relit*(1.-.69*vein)/(1.+.81*C+.94*relit);
 }else if(shot==16){
   C+=.66*relit/(1.+.9*C+.89*relit);
 }else C+=relit/(1.+.62*C+.27*relit);
 if(shot==7){
    if(type==6){
      vec2 shift=(view*n).xy*.048/screen;
      vec2 uv=gl_FragCoord.xy/res;
      vec4 behind=texture(plate,clamp(uv+shift,.001,.999));
      if(behind.a<Z)behind=texture(plate,uv);
      C=ruby(W,V,anchor,D,n,behind.rgb,g,F,beam)+C*.092;
    }else{
      C*=vec3(.54,.31,.53);
      C+=rubyBounce(W,n,D)*(.71+2.14*b);
    }
 }
 // Fluorescence at the pulse crest. The exposed side excites the mineral
 // interior, returning coloured light even on the face turned away from S.
 if(energy>.0001){
    float excite=energy*sqrt(energy);
    float crystal=type>=5?1.:0.;
    float density=smoothstep(.12,.67,.61*b+.39*g);
    float facetGlow=.34+.66*abs(dot(n,S));
    float fleck=ga((g+.045*line-.47)*13.);
    float vein=ga((b+.054*line-.37)*22.);
    float skin=(.20+.58*density+.21*fleck+.16*vein)*(.54+.66*facetGlow);
    float edge=1.25*F+.57*pow(sat(1.-NV),.76)+.74*ns;
    float pump=.62+.38*shadow;
    vec3 dye=mix(vec3(.15,.41,1.06),vec3(.21,.94,1.18),density);
    vec3 rimHue=vec3(.52,1.07,1.26);
    float crest=1.22-.29*crystal;
    if(shot==13||shot==21){
       float magma=smoothstep(.27,.87,C.r-C.b*.5);
       dye=mix(vec3(.26,.34,.98),vec3(1.28,.32,.054),magma);
       rimHue=mix(vec3(.58,.83,1.24),vec3(1.47,.65,.19),magma);
       crest=.94;
    }
    if(shot==7){
       vec3 rubyDye=type==6?inkLight(round((anchor.z-12.)/6.)):vec3(.32,.16,.94);
       dye=rubyDye;
       rimHue=.89*rubyDye+vec3(.28,.12,.32);
       crest=type==6?1.16:.85;
    }
    float brightest=max(C.r,max(C.g,C.b));
    vec3 lightOut=dye*skin+rimHue*edge*(.33+.65*density);
    // Saturation of pumped inclusions keeps the facets legible in white ice.
    float full=smoothstep(.35,1.45,brightest);
    float capacity=1.-full*(.74+.17*crystal);
    if(shot==7)capacity=.62+.38*capacity;
    if(shot==16||shot==33)capacity*=.71;
    C+=crest*excite*pump*capacity*(lightOut/(1.+.96*brightest)+.35*C);
 }
 if(shot==16&&type==8){
    C+=band*(vec3(.43,1.34,1.75)*(.18+.7*F)+vec3(.97,.91,.58)*ga((band-.86)*8.));
 }
 if((shot==16&&type!=8)||shot==17){
    vec3 spill=vec3(0.);
    for(int h=0;h<3;h++){
        vec3 d=arcLight[h].xyz-W;
        float r2=dot(d,d);
        vec3 axis=normalize(d);
        float lit=sat(dot(axis,n));
        vec3 light=shot==16?vec3(.16,.86,1.25):mix(vec3(.19,1.,.80),vec3(.62,.24,1.16),.5-.43*sin(W.z));
        float spec=pow(sat(dot(n,normalize(axis+D))),32.);
        float scatter=type>=5?.24+.36*F:.036;
        spill+=light*(scatter+.72*lit+.96*spec)*arcLight[h].w*exp(-r2*.18)/(.54+r2);
    }
    C+=spill/(1.+.69*C+.13*spill);
 }

 if((type==5||type==6)&&tag.z>.65 && (shot==1||shot==3||shot==5||shot==7||shot==17||shot==22||shot==33||shot==35))
    C=silver(C,W,n,D,g,shadow);
 if(shot==8){
    for(int h=0;h<5;h++){
       float power=arcLight[h].w;
       if(power<=0.)continue;
       vec3 delta=arcLight[h].xyz-W;
       float r2=dot(delta,delta);
       vec3 ice=vec3(.04,.8,1.48);
       if(tag.z>50.){
          // Transport the lamp azimuth down the helix. Only its own tube responds.
          float dz=W.z-arcLight[h].z;
          float a=-1.15*6.2831853*dz/107.;
          vec2 xy=arcLight[h].xy;
          vec2 axis=xy*cos(a)+vec2(-xy.y,xy.x)*sin(a);
          if(dot(normalize(axis),normalize(W.xy))<.76)continue;
          float section=ga(dz/(dz<0.?5.3:4.4));
          float shell=.44+.76*g+.23*F+.17*veins;
          C+=power*section*shell*(ice*1.39+vec3(.44,.39,.24)*section);
       }else{
          C+=ice*power*max(0.,dot(n,normalize(delta)))*12./(1.+r2);
       }
    }
 }
 if(sideActive){
    vec3 spill=vec3(0.);
    for(int i=0;i<5;i++){
       vec3 d=sideLight[i].xyz-W;
       float r2=dot(d,d);
       vec3 ray=normalize(d);
       float vis=shot==21?rockShadow(W,d):1.;
       float power=sideLight[i].w*vis*exp(-.09*r2)/(.38+r2);
       float lit=sat(dot(n,ray)),spec=pow(sat(dot(n,normalize(D+ray))),21.);
       spill+=power*(vec3(.21,.53,1.33)*(.058+lit*(.54+.68*b))+vec3(.56,.86,1.24)*(spec+.58*exp(-5.*r2)));
    }
    C+=spill/(1.+.21*C+.06*spill);
 }
 col=vec4(C,Z);
}

