// Continuous value noise in body coordinates, including the polar regions.
float value(vec3 p){
 vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
 vec2 k=i.xy+i.z*vec2(53,127);
 vec2 s=vec2(53,127);
 return mix(mix(mix(hash(k),hash(k+vec2(1,0)),f.x),mix(hash(k+vec2(0,1)),hash(k+1.),f.x),f.y),
 mix(mix(hash(k+s),hash(k+s+vec2(1,0)),f.x),mix(hash(k+s+vec2(0,1)),hash(k+s+1.),f.x),f.y),f.z);
}
float grains(vec3 p){
 return .48*value(p)+.27*value(p.yzx*2.11+17.)+.16*value(p.zxy*4.27)+.09*value(p*8.61);
}
float fault(vec3 s,float phase,float width){
 float d=abs(sin(phase+2.7*grains(s*19.)+.32*value(s*155.)));
 float aa=max(width,fwidth(d)*.71);
 return g(d/aa)*width/aa;
}
vec4 geology(vec3 s,int m,vec3 c){
 vec3 p=s*vec3(1.2,.92,1.03)+float(m);
 float sediment=grains(p*31.);
 float frost=grains(p*183.);
 float chips=value(p*710.);
 float fi=fault(s,12.*s.x+8.*s.y+5.*s.z,.071);
 float cracks=fault(s,24.*s.z-19.*s.x+14.*s.y,.037);
 float strata=fault(s,48.*s.y+28.*s.x-21.*s.z,.063);
 vec3 w=pow(abs(s),vec3(5.));w/=dot(w,vec3(1.));
 float lod=clamp(log2(max(.001,length(fwidth(s))*1750.)),0.,4.);
 vec3 bowls=textureLod(rock,.5+s.xy*1.27,lod).rgb*w.z+textureLod(rock,.5+s.yz*1.27,lod).rgb*w.x+textureLod(rock,.5+s.zx*1.27,lod).rgb*w.y;
 float relief=(sediment-.5)*.62+(frost-.5)*.46+.105*(chips-.5);
 float impact=dot(bowls-.5,vec3(.47,.48,.05));
 float trench=fi+.67*cracks+.21*strata;
 if(m==3){
   c=mix(c,vec3(.25,.129,.14),clamp(trench*.64,0.,.86));
   c+=vec3(.68,.82,1.)*(.09*strata+.07*smoothstep(.54,.7,frost));
   relief+=impact*.14-.21*trench;
 }else if(m==14){
   relief+=impact*1.21-.31*fi-.12*cracks;
   c*=1.+impact-.42*fi-.19*cracks;
 }else{
   float basins=smoothstep(.48,.64,grains(s*8.+16.));
   c=mix(c,c*vec3(1.3,.87,.82),basins*.7);
   c*=1.+.7*impact-.17*trench;
   relief+=impact*.62-.16*trench-.19*basins;
 }
 return vec4(c*(1.+relief*.7),relief);
}
uniform vec4 lanes;
vec3 deepSky(vec2 p,float strength){
 vec2 v=rot(-.29)*(p-vec2(.115,.12));v.y*=2.74;
 if(shot==29){
   v=rot(.693)*(p-vec2(-.351,.315));
   v.y*=4.06;
 }
 float r=length(v);
 if(r>1.84)return vec3(0);
 vec2 twist=rot(-2.51*log(.034+r))*v;
 float clouds=grains(vec3(twist*6.1,7.));
 float fine=grains(vec3(twist*37.,14.));
 float flecks=value(vec3(twist*174.,24.));
 float a=atan(twist.y,twist.x+1.e-8)+.82*clouds+.28*fine;
 float arm=pow(.5+.5*cos(2.*a),4.);
 float lane=pow(.5+.5*cos(2.*a-.78),15.);
 float dust=clamp(1.08-lane*(.67+.53*clouds),.12,1.);
 float core=g(r*7.3);
 float starsInArm=pow(smoothstep(.68,.96,flecks),3.)*(.19+fine);
 float side=smoothstep(-.24,.24,cos(a));
 float band=mix(lanes.z*g((r-lanes.w)*6.4),lanes.x*g((r-lanes.y)*6.4),side);
 float accent=shot==19?band*smoothstep(.18,.34,r):0.;
 float power=shot==19?.55:.81;
 vec3 tones=mix(vec3(1.42,.58,.22),vec3(.17,.39,1.),smoothstep(.15,.67,r));
 float baseGain=shot==19?(.56-.12*core):1.;
 vec3 field=baseGain*tones*(.084+.99*arm+.86*core)*dust*(.24+clouds+.56*fine);
 field+=vec3(.89,.83,1.)*(starsInArm+.12*pow(fine,3.))*arm*(.52*baseGain+accent);
 field+=vec3(1.,.76,.38)*core*(.23*baseGain);
 // A thicker stellar bulge hides the inner dust lanes. Sample in unwarped
 // coordinates so that no azimuth-dependent term survives on the axis.
 if(r<.28){
   vec2 coreUV=v*vec2(1.,shot==29?.47:.61);
   float rho=length(coreUV);
   float haze=grains(vec3(coreUV*23.,7.45));
   float seeds=value(vec3(coreUV*331.,11.));
   vec3 bulge=vec3(1.19,.49,.216)*(.96*g(7.7*rho)+.42*g(15.*rho));
   bulge+=vec3(1.,.78,.49)*(.78*g(30.*rho)+.47*g(74.*rho));
   bulge*=.83+.31*haze+.084*(seeds-.5);
   float reveal=smoothstep(.025,.255,r);
   field=mix(baseGain*bulge,field,reveal);
   field+=baseGain*vec3(.35,.184,.098)*g(rho*9.)*smoothstep(.04,.13,r)*(1.-smoothstep(.17,.28,r));
 }
 if(shot==19){
   vec3 hue=mix(vec3(.36,.65,1.),vec3(1.,.55,.24),side);
   field+=hue*accent*(.19+1.48*arm)*(.58+clouds)*dust*(.76+1.64*r*r);
 }
 if(shot==29){
   float resolve=smoothstep(238.8,243.,T);
   float ring=g((r-.441)*46.)+.42*g((r-.441)*13.);
   field=mix(field,field*vec3(.68,.92,.99),resolve);
   field+=vec3(1.,.59,.33)*resolve*ring*(.29+.88*smoothstep(-.08,.18,-v.y))*(.54+clouds);
 }
 return strength*power*g(r*1.25)*(1.-smoothstep(1.38,1.83,r))*field;
}
