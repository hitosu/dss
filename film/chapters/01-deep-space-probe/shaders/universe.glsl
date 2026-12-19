uniform sampler2D clouds,nebula,veil;
uniform vec4 notes;
uniform float openingPulse;
vec3 notesky(vec2 p){
 // Sparse stars on the celestial sphere, fixed positions and stable colours.
 vec2 grid=p*17.;
 vec2 cell=floor(grid);
 vec3 h=fract(vec3(cell.xyx)*vec3(.1031,.1030,.0973));
 h+=dot(h,h.yzx+33.33);
 vec3 pick=fract((h.xxy+h.yzz)*h.zyx);
 if(pick.x<.812)return vec3(0.);
 vec2 d=fract(grid)-.5+.54*(pick.yz-.5);
 float w=notes[min(3,int(fract(7.23*pick.y+3.61*pick.x)*4.))];
 float h2=length(d);
 float focus=.49+.50*pick.z;
 float glow=ga(h2*16.)*.28+ga(h2*7.)*.06;
 float crosslight=ga(d.x*155.)*ga(d.y*13.)+ga(d.y*165.)*ga(d.x*14.);
 float core=ga(h2/(.011+.014*w));
 vec3 tint=mix(vec3(.48,.83,1.),vec3(1.,.819,.54),pick.y);
 return tint*focus*((.46+1.26*w)*core+(.098+w)*glow+.81*w*w*crosslight);
}
vec3 stars(vec2 p){
 vec2 cell=floor(p*122.);
 vec2 st=fract(p*122.)-.5;
 vec3 a=fract(vec3(cell.xyx)*vec3(.11369,.13787,.11787));
 a+=dot(a,a.yzx+19.19);
 vec3 m=fract((a.xxy+a.yzz)*a.zyx);
 float h=length(st+.68*(m.yz-.5));
 return mix(vec3(.54,.85,1.),vec3(1.,.83,.57),m.z)*smoothstep(.974,1.,m.x)*(.67*ga(h*19.)+.2*ga(h*7.));
}
uniform mat3 skyMatrix;
uniform vec3 world;
uniform vec2 star;
uniform float tilt;
void main(){
 vec3 ray=normalize(F+((uv.x*2.-1.)*R+(uv.y*2.-1.)*.5625*U)/lens);
 vec3 view=skyMatrix*ray;
 vec2 coord=view.xy/max(.18,view.z);
 float az=atan(view.x,view.z);
 vec2 p=vec2(az,asin(view.y));
 vec2 st=vec2(.5+(az+.27*sin(scene*2.41))*.59,.5-(p.y+.154*cos(scene))*1.21);
 // Extend the angular background continuously through the pan.
 st.x=st.x>.91?1.-.09*exp((.91-st.x)*11.):st.x;
 st.x=st.x<.215?.215*exp((st.x-.215)*4.65):st.x;
 st.y=st.y<.087?.087*exp((st.y-.087)*11.49):st.y;
 st.y=st.y>.9?1.-.1*exp((.90-st.y)*10.):st.y;
 // Record shot spans -0.486..0.423 radians, including the needle move.
 if(mode==0)st.y=.53-.91*p.y;
 st=clamp(st,vec2(.003),vec2(.997));
 vec3 sky=texture(nebula,st).rgb;
 sky*=vec3(.81,.85,.94);
 if(mode==3||mode==4)sky=mix(sky,sky.brg*vec3(.96,.62,1.03),.52);
 if(mode==5||mode==7)sky=mix(sky,sky.gbr,.45);
 if(mode>=8){
   vec2 ve=st;
   if(mod(scene,3.)<1.)ve.x=1.-ve.x;
   sky=texture(veil,ve).rgb*(mode==9?.72:1.05);
   if(mode==10)sky=mix(sky,sky.rbg,.54);
 }
 if(mode>=11)sky=mix(sky,sky.grb,.36);
 sky+=.82*stars(p)+.43*stars(p*1.57)+notesky(p);
 vec2 ds=coord-star;
 float sd=length(ds);
 vec3 lightColor=mode>=11||mode==5?vec3(.36,.84,1.):vec3(1.,.66,.25);
 float energy=.48+.23*notes.x+.26*notes.z+1.42*beat+.34*attack;
 if(t<551./24.)energy=.46+1.78*openingPulse;
 sky+=lightColor*energy*(.24*ga(sd*8.)+.45*ga(sd*36.)+ga(sd*117.)+
 (.4+.37*notes.y)*(ga(ds.x*580.)*ga(ds.y*16.)+ga(ds.y*670.)*ga(ds.x*8.)));
 if(mode==0){
    sky+=vec3(1.,.67,.3)*(.82+.38*openingPulse)*(.63*ga(sd*6.)+ga(sd*23.)+ga(sd*42.)+.5*ga(ds.y*240.)*ga(ds.x*3.));
 }
 if(mode==5||mode>=11){
   sky+=lightColor*(.28+.75*beat)*(.26*ga(sd*12.)+.12*ga(sd*5.));
 }
 if(mode==13){
    float last=smoothstep(339.,344.8,t);

    sky+=vec3(.23,.77,1.)*last*(.52*ga(sd*9.)+.28*ga(sd*31.));
 }
 if(mode==0){frag=vec4(sky,0.);return;}
 /* float light=.74+.79*notes.y+.52*notes.w+.83*ga((t-13.13)*3.);
 sky+=vec3(1.,.785,.41)*light*(ga(length(ds)*27.)*.26+ga(length(ds)*260.)+ga(length(ds)*600.)+.84*ga(ds.x*1330.)*ga(ds.y*44.)+.74*ga(ds.y*1250.)*ga(ds.x*68.));
 // Ray/sphere intersection and an optically thin blue atmosphere.
 */
 vec3 cen=normalize(vec3(world.xy,1.));
 float radius=world.z;
 float c=dot(view,cen);
 float a=radius*radius-1.+c*c;
 float s=a/(2.*radius);
 vec3 rgb=sky;
 vec3 glow=vec3(.096,.79,.81);
 bool ring=mode==2||mode==3||mode==8||mode==9||mode==10;
 if(ring)glow=vec3(.95,.39,.15);
 if(mode>=8)glow=vec3(1.,.21,.18);
 float hit=10.;
 if(a>0.&&c>0.){
  hit=c-sqrt(a);
  vec3 n=normalize(hit*view-cen);
  vec3 ldir=normalize(vec3(star-world.xy,mode==9?1.75:.18));
  float l=dot(n,ldir);
  // R5.3. Equal-area spherical chart. The far pole is behind the limb for
  // the whole take. No repeat, mirrored tiles or time-dependent texture drift.
  vec3 east=normalize(cross(vec3(0.,1.,0.),cen));
  vec3 north=cross(cen,east);
  vec2 face=vec2(dot(n,east),dot(n,north));
  if(ring)face=mat2(cos(tilt),-sin(tilt),sin(tilt),cos(tilt))*face;
  vec3 p=vec3(face,-dot(n,cen));
  float epoch=mode==7?201.:mode>=11?316.:mode>=8?241.:mode>=4?136.:56.;
  float spin=(t-epoch)*(mode==7?.019:mode>=11?.012:mode>=8?.008:.006);
  p.xz=mat2(cos(spin),-sin(spin),sin(spin),cos(spin))*p.xz;
  // Equal-area radius sqrt(1-p.z) stays below 1.17 for all takes.
  vec2 st0=ring?vec2(.50):mode==7?vec2(.652,.5):mode>=11?vec2(.36,.50):vec2(.48,.50);
  vec2 map=st0+vec2(ring?.391:mode>=7?.286:.36,.407)*p.xy*inversesqrt(1.+p.z);
  vec3 w=textureGrad(clouds,map,dFdx(map),dFdy(map)).rgb;
  if(ring)map.y=.5+.45*face.y+.007*sin(8.*face.x+1.25);
  if(ring)w=vec3(.97,.58,.32)*(.53+.33*w.b+.26*w.r+.06*sin(164.*map.y+.12*w.b)+.06*sin(47.*map.y))+vec3(.11,.04,.0)*smoothstep(.45,.67,w.g);
  if(mode==4||mode>=11)w=w.brg*vec3(.84,.79,1.);
  float term=smoothstep(-.11,.32,l);
  vec3 day=w*(.79+.26*l);
  vec3 night=w*vec3(.11,.18,.29)+vec3(.013,.015,.049);
  if(mode==9)night=vec3(.043,.017,.079)+.038*w;
  rgb=mix(night,day,term)+vec3(.37,.14,.024)*ga((l-.14)*5.)*smoothstep(.4,.74,w.g);
  if(mode==7){
   float band=(n.y-.58+.16*sin(5.*n.x+.63*t)+.055*cos(n.x*20.+t*.32));
   rgb+=vec3(.02,1.,.58)*(.64+.35*cos(248.*n.x+7.*n.y+t*2.))*ga(band*11.)*(.39+.51*notes.y);
  }
  rgb=mix(rgb,glow*.68,.63*exp(-s*22.));
 }
 if(c>0.)rgb+=glow*(.8+.54*beat)*(.47*exp(-abs(s)*81.)+.41*exp(-abs(s)*369.)+.21*exp(-abs(s)*28.))+(glow+.26)*ga((s-.001)*689.);
 if(ring){
   vec3 axis=normalize(vec3(-sin(tilt),cos(tilt),.24-dot(world.xy,vec2(-sin(tilt),cos(tilt)))));
   float d=dot(axis,cen)/dot(axis,view);
   float rr=length(d*view-cen)/radius;
   if(d>0.&&d<hit&&rr>1.19&&rr<2.24){
     float density=.43+.16*sin(51.*rr)+.17*cos(18.*rr)+.06*cos(160.*rr);
     if(rr>1.72&&rr<1.84)density*=.08;
     if(rr>2.01)density*=.32;
     if(abs(rr-2.13)<.007||abs(rr-1.98)<.018)density=.93;
     rgb=mix(rgb,vec3(1.,.73,.43)*(.68+.25*sin(rr*8.)),density);
   }
 }
 if(mode==1||mode==2||mode==4||mode==8||mode==10){
   vec2 moon=vec2(star.x+(.5-phase)*.37,star.y+.08*sin(scene*4.));
   if(mode==2)moon.y=star.y;
   vec2 m=(coord-moon)/(.021+.041*(.5+.5*cos(scene)));
   if(length(m)<1.){
    vec3 normal=vec3(m,sqrt(max(0.,1.-dot(m,m))));
    rgb=vec3(.03,.026,.08)+vec3(.85,.55,.37)*smoothstep(.22,.32,dot(normal,normalize(vec3(star-moon,-.08))))*(.76+.24*cos(11.*m.y+2.*m.x));
    rgb+=vec3(1.,.55,.24)*ga((length(m)-1.)*30.);
   }
 }
 frag=vec4(rgb,0.);
}


