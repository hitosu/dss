uniform vec4 stormLow,stormHigh;
// Thin spherical dust strata, evaluated in a drifting planet-local chart.
float stormAxis(float k){
 return (shot==5?.726:.911)-.032*sin(k*14.)-.31*k*k+.012*sin(33.*k+1.2);
}
float dustFold(vec2 p){
 return grains(vec3(p*vec2(12.,29.),7.3))-.5;
}
float bank(vec2 q){
 float d=q.y-stormAxis(q.x);
 float f=dustFold(q);
 vec2 p=vec2(q.x+.03*f,d+.105*f);
 float broad=grains(vec3(p*vec2(8.,18.),21.));
 float wave=grains(vec3(p*vec2(23.,36.),3.1));
 float curl=grains(vec3(p*vec2(59.,86.)+wave*1.34,9.6));
 float thick=.026+.106*broad+.044*(wave-.5);
 float ridge=abs(p.y-.015*sin(22.*q.x)+.011*(curl-.5))/thick;
 return smoothstep(.12,.84,.32*broad+.40*wave+.28*curl+.12-.33*ridge*ridge);
}
vec3 sandstorm(vec3 col,vec3 n,vec3 sunDir){
 if(n.y<(shot==5?.39:.65))return col;
 float t=T-(shot==5?53.:60.);
 vec2 xy=n.xy/1.004;

 vec2 q=xy;
 q.x-=t*(.0018+.0013*(xy.y-.75));
 float k=q.x;
 float axis=stormAxis(k);
 float d=q.y-axis;
 if(abs(d)>.17)return col;
 float fold=dustFold(q);
 vec2 p=vec2(k+fold*.026,d+fold*.078);
 float billow=grains(vec3(p*vec2(21.,53.),3.1));
 float eddy=grains(vec3(p*vec2(56.,142.)+billow*1.9,9.6));
 float lace=grains(vec3(p*vec2(160.,385.)+eddy*1.3,12.));
 float shape=.55*billow+.29*eddy+.16*lace;
 float r=abs(p.y)/(.054+.041*billow);
 float cloudMass=bank(q);
 float upper=bank(q+vec2(.004,.008));
 float lower=bank(q-vec2(.004,.008));
 float shade=clamp(.50+.76*(lower-upper)+.23*(lace-.5)+.27*(eddy-.5),0.,1.);
 float mist=.27*g(r*.78)*smoothstep(.2,.67,eddy);
 float thick=clamp(.77*cloudMass+mist,0.,.86);
 float edge=smoothstep(.038,.20,n.z)*(1.-smoothstep(.58,.82,abs(k)));
 float lightness=.78+.22*max(dot(sunDir,n),0.);
 vec3 ochre=mix(vec3(.33,.125,.080),vec3(1.05,.56,.22),smoothstep(.06,.67,shade));
 ochre=mix(ochre,vec3(1.39,1.03,.61),smoothstep(.64,1.,shade))*lightness;
 float shadow=bank(q+vec2(.013,.024));
 vec3 base=mix(col*(1.-.35*shadow),ochre,thick);
 float inner=0.,heat=0.;
 for(int j=0;j<8;j++){
   float power=j<4?marsLow[j]:marsHigh[j-4];
   if(power<.008)continue;
   float center=shot==5?float[8](-.406,-.305,-.207,-.086,.017,.135,.24,.356)[j]:
                    float[8](-.23,-.145,-.06,.034,.139,.244,.339,.405)[j];
   float x=k-center;
   if(abs(x)>.155)continue;
   float id=j<4?stormLow[j]:stormHigh[j-4];
   // Hidden discharge. Light scatters through a dense patch and its outer veil.
   float dist=p.y-.006*sin(32.*k+float(j));
   float dx=x+.009*sin(id*.37)+.009*(billow-.5);
   float dy=dist+.007*cos(id*.51)+.014*(eddy-.5);
   heat+=power*g(dx/.079)*g(dy/.056);
   inner+=power*g(dx/.044)*g(dy/.033);
 }
 float mask=smoothstep(.055,.48,cloudMass);
 vec3 flash=vec3(1.,.53,.18)*heat*(.22+1.54*shape)*mask;
 flash+=vec3(1.,.76,.41)*inner*mask*(.47+.46*billow)*(.97-.29*thick);
 return mix(col,base+flash,edge);
}
