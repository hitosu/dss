uniform sampler2D fiber;
in vec2 q;
flat in vec4 sph;
flat in vec2 key;
// CROSSING
void main(){
 vec3 pos=sph.xyz;
 vec3 a=pos-eye;
 vec2 uv=gl_FragCoord.xy/res;
 vec4 B=textureLod(world,uv,0.);
 if(key.x==0.){envelope(uv,a,B);return;}
 float z=length(a);
 float i=key.x;
 float r=length(q);
 if(i< -1.5){
  if(B.a<z||r>1.)discard;
  float coc=abs(z-length(eye));
  float alpha=(.17+.52*key.y)*ga(r*(2.45-.88*smoothstep(.0,3.,coc)));
  alpha*=smoothstep(.18,1.68,z)*exp(-.075*z)/(1.+.22*coc);
  frag=vec4(vec3(.83,.98,1.)*(1.+.42*drum),alpha*smoothstep(.68,2.7,t));return;
 }
 if(i<0.){
 if(B.a<z||r>1.)discard;
 frag=vec4(mix(vec3(.16,.71,.74),vec3(1.,.55,.22),key.y)*(.6+2.45*drum),ga(r*(2.-.57*drum))*sat(1.-z*.04)*smoothstep(.15,2.,z));return;
 }
 float tm=t*.42+i;
 vec2 p=q*vec2(1.+.068*sin(tm),.96-.055*sin(tm));
 float th=atan(p.y,p.x);
 float m=length(p)+.026*sin(4.*th+tm)+.012*cos(7.*th-tm);
 float focus=.016+.11*smoothstep(2.,9.,abs(z-length(eye)))*smoothstep(.1,1.,i);
 if(m>1.22||z-sph.w*sqrt(sat(1.-m*m))>B.a)discard;
 vec3 n=normalize(vec3(p,sqrt(sat(1.-m*m))));
 vec3 L=vec3(clamp(pos.x,-2.6,2.6),0,0)-pos;
 float rose=max(0.,dot(n,normalize(L)))*5.6/(.4+dot(L,L));
 float lit=max(0.,dot(n,sun));
 vec3 stain=tex(p*.31+tm*.017+.09*n.z);
 vec3 grain=tex(p*.85+stain.xy*.18-i);
 float edge=ga((m-.94)/(.036+focus))+.38*ga((m-.834)/(.024+focus));
 float membrane=.12+.55*pow(1.-n.z,1.5)+edge*.42;
 vec3 hue=mix(vec3(.025,.58,.56),vec3(.36,.86,.91),key.y);
 vec3 c=hue*(.09+.81*lit)*membrane*(.35+stain.x)+vec3(1.,.036,.12)*rose*(.24+membrane)*grain.y;
 c+=vec3(.48,.93,1.)*pow(max(0.,dot(n,normalize(sun+vec3(0,0,1)))),32.)*stain.y;
 c+=vec3(.23,.68,.63)*pow(grain.z,6.)*.56;
 float angle=.12*t+3.9*i;
 vec2 xy=mat2(cos(angle),sin(angle),-sin(angle),cos(angle))*p;
 vec2 center=.5+.17*sin(vec2(9.12,4.25)*i);
 vec3 fil=textureLod(fiber,center+xy*(.283-.047*n.z)+.014*stain.xy,clamp(log2(305.*(-a.z)/(res.y*sph.w)),0.,5.)).rgb;
 c+=fil*fil*(.44+.41*lit+.38*rose)*(.35+.65*n.z);
 c+=vec3(1.,.025,.12)*rose*fil.g*.61;
 float phase=ga((mod(hit-i*3.3+10.,20.)-10.)*.4)*ping;
 for(int j=0;j<3+int(key.y*3.);j++){
 float k=float(j),b=tm*.38+k*(2.4+.61*sin(i*6.6));
 vec2 v=p-(.16+.105*k+.06*sin(i*42.+k))*vec2(cos(b),sin(b));
 float d=length(v)/(.25-.037*k+.035*sin(i*72.+k))+.12*(grain.y-.5);
 c+=mix(vec3(1.,.23,.041),hue,step(.5,k))*(.32+grain.x)*(.38+phase+beat*.18)*(ga(d*.92)+ga((d-.94)/(.13+focus*3.))+.8*ga(d*3.));
 }
 float alpha=(1.-smoothstep(.976-focus,1.+focus,m))*.95;
 vec2 refr=uv+p*n.z*vec2(.21,.36)*sph.w/max(.2,-a.z);
 vec3 body=textureLod(world,clamp(refr,.001,.999),0.).rgb;
 vec3 wn=normalize(n+.096*(grain-.5)+.054*(stain-.5));
 vec3 rr=reflect(normalize(a),wn);
 float grazing=pow(1.-sat(dot(wn,-normalize(a))),3.);
 vec3 reflection=textureLod(world,clamp(uv+.27*rr.xy,.01,.99),0.).rgb;
 float line=ga((rr.y-.67+.14*rr.x)*23.)*ga((rr.x+.38)*1.96);
 float spot=pow(sat(dot(rr,sun)),93.);
 c+=body*(.65-.33*grazing)+reflection*(.12+grazing*.72);
 c+=vec3(.62,.96,1.)*(.93*line+1.91*spot+.19*grazing)*(.81+.92*drum);
 c+=vec3(1.,.056,.13)*pow(sat(dot(rr,normalize(L))),36.)*(.44+.87*drum);
 c+=hue*drum*(.17*membrane+.47*edge);
 
 frag=vec4(mix(B.rgb,c,distFog(z)),alpha*smoothstep(.08,.46,-a.z));
}
