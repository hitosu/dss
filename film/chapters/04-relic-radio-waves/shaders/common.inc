uniform float T,F,night,onAir,answer,el;
uniform int shot;
uniform vec3 eye,source,sun,ant;
uniform mat3 view,solar;
uniform vec2 shift;
uniform vec4 drums,mel,low,high,vox0,vox1,echo0,echo1;
uniform sampler2D logo,sky,alloy,signTex,cmb,old,noiseMap,moon,pylon,saltMap;
uniform vec4 waveAge,s0,s1,s2;
uniform vec2 note;
uniform float phase;
uniform vec4 riff;
uniform vec2 riffTail;
float strum(int i){return i<4?riff[i]:riffTail[i-4];}
uniform vec3 call,reply;
uniform vec4 year;
uniform vec3 daylight;
#define lapse year.x
#define cold year.y
#define fallTint year.z
#define windTime year.w

float focusEcho(){return (shot==18||shot==20)?1.:0.;}
float g(float x);
float fronts(float r){
 float k=0.;
 for(int i=0;i<4;i++){
  float w=3.+10.6*waveAge[i];
  k+=(g((r-w)*1.4)+.25*g((r-w)*.53))*(1.-smoothstep(8.,24.,w));
 }
 return k;
}
uniform sampler2D gas,basin;
float key(int i){i=(i+12)%12;return i<4?s0[i]:i<8?s1[i-4]:s2[i-8];}
float voice(float q){
 float a=fract(q)*12.;
 int i=int(floor(a));
 return mix(key(i),key(i+1),smoothstep(.15,.85,fract(a)));
}
uniform sampler2DShadow shadow;
float g(float x){return exp(-x*x);}
vec3 relicResponse(float f,vec2 mp){
 float lane=fract(.31+mp.x*4.3+mp.y*2.4);
 float x=12.*lane;
 int k=int(x);
 float a=mix(key(k),key(k+1),smoothstep(.09,.91,fract(x)));
 return mix(vec3(.17,.79,1.),vec3(1.,.63,.28),smoothstep(-.31,.25,f))*a*(.13+.57*g((abs(f)-.53)*6.));
}
float sat(float a){return clamp(a,0.,1.);}
float hash(vec2 p){vec3 q=fract(p.xyx*vec3(.1031,.103,.0973));q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noiseAt(vec2 p){return textureLod(noiseMap,p/512.,0.).r;}
mat2 turn(float t){return mat2(cos(t),sin(t),-sin(t),cos(t));}
float keys(int i,bool early){return early?(i<4?echo0[i]:echo1[i-4]):(i<4?low[i]:high[i-4]);}
vec3 bulb=vec3(1.,.22,.049);
vec3 mint=vec3(.16,.92,1.);
vec3 honey=vec3(1.,.63,.205);
uniform sampler2D allSky;
// SUBSTRATE
vec3 bottom(vec3 origin,vec3 ray,float waves,float lod){
 vec2 surface=origin.xz+ray.xz*(origin.y/max(.01,-ray.y));
 vec3 refr=refract(ray,normalize(vec3(.014*waves,1.,.019*waves)),.751);
 vec2 b=surface+refr.xz*2.8/max(.2,-refr.y);
 // One world-space equatorial belt, matching the 96% x 46% uncropped
 // longitude-latitude atlas window. Keep equal map scale on both axes.
 vec2 belt=.5+(b-vec2(-4.,21.))*vec2(1./460.,-1./110.21);
 vec2 mp=belt;
 float shore=1.-smoothstep(.405,.499,abs(mp.y-.5));
 vec2 chart=clamp(mp,.0001,.9999);
 vec2 pos=.5+(chart-.5)*vec2(.96,.46);
 vec3 details=textureLod(allSky,chart,2.85+lod).rgb;
 float f=details.r-details.b;
 vec3 rock=paintedBed(b,pos,lod,f);
 float height=dot(rock,vec3(.63,.34,.03));
 float fine=textureLod(saltMap,.23*b,lod+.4).r;
 float caustic=g(5.*sin(b.x*2.6+.9*sin(b.y*3.7+.73*T)+T*.83)+2.*sin(b.y*4.-T*.34));
 float grain=.73+.18*fine+.19*f;
 vec3 sunken=rock*vec3(.71,.82,.91)*grain*(.7+.31*height+.14*caustic+.12*mel.x)+vec3(.005,.022,.044);
 sunken=mix(vec3(.015,.067,.13)+fine*.027,sunken,shore);
 float show=smoothstep(174.06,174.94,T)*(1.-smoothstep(175.39,176.21,T));
 // Reveal the equatorial band as a second, fine-scale registration in the water.
 vec2 inlay=.5+(b-vec2(-4.,44.))*vec2(1./78.,-1./18.69);
 vec3 chartColor=textureLod(allSky,clamp(inlay,.001,.999),.05).rgb;
 show*=1.-smoothstep(.4,.49,abs(inlay.y-.5));
 if(shot==20){
   vec2 shoal=(b-vec2(-8.2,45.1))*vec2(.31,.44);
   float glow=g(length(shoal))*smoothstep(.14,.50,height);
   sunken+=vec3(.42,.9,1.)*glow*key(6)*1.24;
 }
 float signal=voice(.47+1.8*(pos.x-.5)+.87*(pos.y-.5));
 return mix(sunken,chartColor,.225*show)+relicResponse(f,vec2(.523,.753)+(pos-.5)*vec2(.26,.37))*(.34+.6*height)+mint*.18*signal*g((f+.17)*6.);
}
vec2 deflect(vec2 p,float radius){
 float z=dot(p,p)/(radius*radius);
 return p*3.18/max(z,.89)*(1.-smoothstep(26.,70.,z));
}
vec3 castSun(vec3 p){return (solar*(p-vec3(0,10,0)))/vec3(24.,24.,-55.);}
vec2 pixel(vec3 p){vec3 q=view*(p-eye);return F*q.xy/max(.01,q.z)+shift;}

