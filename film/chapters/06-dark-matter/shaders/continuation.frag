vec3 star6(vec2 d,vec3 hue,float sz,float pulse){
 float f=gate(0.,12.);
 float rad=sz*(1.+f*(.52+.35*pulse));
 vec2 v=d/rad;
 float r=length(v);
 vec3 glow=glint(d,hue,rad)*(1.+.54*f*pulse);
 vec3 plasma=flowAt(.39+.44*v+vec2(.011*clock,.0),1.);
 float rim=.29+.033*plasma.r;
 vec3 core=mix(hue,vec3(1.,.96,.87),.32+.5*plasma.g+.14*g(r*5.));
 glow*=1.-.84*gate(12.,15.6)*(1.-gate(22.,25.))*smoothstep(.08,.26,length(d));
 return mix(glow,core,f*(1.-smoothstep(rim-.023,rim,r)))+f*hue*(.49*g((r-rim)*34.)+.039*g(r*.17));
}
void main(){
 t=286.+clock;
 vec2 screen=(uv-.5)*vec2(2.,1.125);
 vec2 q=rot6(bearing())*screen/scaleCam();
 vec2 a=axis6();
 vec2 p=rot6(-atan(a.y,a.x))*q;
 float x=p.x/length(a),h=clock;
 vec2 bg=rot6(bearing())*screen/(.83+.36*sin(3.45)-.06*h*exp(-.65*h)+.27*gate(1.,27.));
 bg-=bg*.29*gate(3.,14.)*g(length(bg)*1.95);
 vec3 c=heavens(bg*.46,.35*gate(0.,15.))*.32;
 vec3 mist=textureLod(gas,.5+.34*rot6(.93)*bg,1.8).rgb;
 c+=mist*mist*vec3(.25,.27,.41)*gate(1.,14.);
 vec3 gold=vec3(1.,.54,.19),ice=vec3(.22,.67,1.);
 vec3 both=vec3(0.);
 for(int j=0;j<9;j++){
  float k=float(j);
  float d=p.y-ribbon(x,k,h);
  vec3 pigment=flowAt(vec2(x*.91+.18*k-.013*h,d*3.3+.25*k),1.);
  d+=.027*(pigment.r-.48);
  float line=g(d*136.)*.09+g(d*34.)*.059+g(d*12.)*.032;
  vec3 tint=mix(ice,gold,.5+.5*sin(3.5*x+.67*k-.245*h));
  both+=tint*line*(.15+pigment.g*1.7)*(.59+.67*drums.z+.6*g((abs(x)-.55+.1*mod(h,5.))*9.)*sin(3.14159*mod(h,5.)*.2));
 }
 both*=g(x*1.67)*(1.-.56*gate(10.2,15.6)*(1.-gate(22.,25.)));
 for(int j=0;j<2;j++){
  float side=j==0?1.:-1.;
  float path=(.58-side*x)/1.12;
  float sweep=(h-(j==0?2.8:7.08))/4.32;
  float bell=g((path-sweep)*6.)*gate(2.7,4.)*(1.-gate(11.,12.4));
  float echo=g((path-(h-13.1)*.2)*7.)*(1.-gate(15.6,16.6));
  float delta=p.y-side*.118*sin(3.14159*path);
  float fil=g(delta*17.)*.22+g(delta*89.)*.45+g(delta*230.)*.7;
  both+=mix(ice,gold,float(1-j))*fil*(bell+.8*echo)*smoothstep(-.03,.17,path)*(1.-smoothstep(.86,1.04,path));
 }
 both+=star6(q+.54*a,blue,.06,drums.y)*1.11+star6(q-.58*a,amber,.04,drums.x)*1.15;
 c+=mix(two(q),both,gate(0.,4.));

 vec2 v=(screen-horizon6())/1.1;
 float r=length(v);
 vec3 n=vec3(v,sqrt(max(0.,1.-r*r)));
 vec2 st=vec2(.47+atan(n.x,n.z)/6.283+.002*h,.5-asin(clamp(n.y*.86-.44*n.z,-1.,1.))/3.14159);
 float l=textureLod(moon,st,1.).r;
 float relief=textureLod(moon,st,4.).r;
 vec3 side=normalize(vec3(rot6(-bearing())*a*scaleCam()*.58-horizon6(),-1.7));
 vec3 other=normalize(vec3(-rot6(-bearing())*a*scaleCam()*.54-horizon6(),-1.58));
 vec3 lighting=gold*max(dot(n,side),0.)*(.78+.43*drums.x)+ice*max(dot(n,other),0.)*(.92+.34*drums.y);
 vec3 stone6=(.045+lighting)*(l+.27*(l-relief))+.009;
 float limb=.47+.35*sin(6.*v.x+h*.17);
 c=mix(c,stone6,1.-smoothstep(.9994,1.,r));
 c+=mix(ice,gold,limb)*(.65*g((r-1.)*770.)+.21*g((r-1.)*98.)+.047*g((r-1.)*22.));
 frag=vec4(c,1.);
}
