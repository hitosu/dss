// Directional radiance from the same sky, cloud track and ground as the shot.
// A roughness-dependent mip and horizon width stand in for a convolved probe.
vec3 habitat27(vec3 r, float rough){
 float blur=1.2+7.5*rough;
 if(shot==1){
   vec3 ocean=textureLod(oceanLight,.5+.48*r.xy,blur).rgb;
   return ocean*ocean*1.34+vec3(.012,.12,.18)*(.56+.48*r.y);
 }
 vec2 q=vec2(.5+.38*r.x+.12*sin(float(shot)*4.),.137+.93*max(.0,r.y));
 vec3 air=textureLod(sky,clamp(q,.001,.999),blur).rgb;
 air=air*air*mix(vec3(1.48,1.13,1.),vec3(.062,.077,.25),night);
 if(shot==11||shot==12){
   vec2 w=r.xz/(.24+max(0.,r.y));
   float cloud27=textureLod(cloud,tile(vec2(.5,.33)+w*vec2(.121,.17)-vec2(.229,.047)*(t-139.)),blur).r;
   air+=mix(vec3(.86,.65,.46),vec3(.098,.132,.24),night)*cloud27;
 }
 vec2 hit=P.xz+r.xz*max(.0,P.y)/max(.16,-r.y);
 vec3 soil=textureLod(salt,tile(.118*hit),blur+1.).rgb;
 vec3 ground=(.51+.62*soil)*mix(vec3(.39,.127,.059),vec3(.049,.035,.072),night);
 if(shot==2)ground=mix(ground,vec3(.041,.14,.19)+.25*air,1.-smoothstep(-.14,.12,beach25(hit)));
 float w=.036+.35*rough;
 vec3 env=mix(ground,air,smoothstep(-w,w,r.y));
 return env+mix(vec3(.34,.155,.086),vec3(.037,.051,.108),night)*g((r.y-.058)/w);
}
vec3 ggx27(vec3 N,vec3 V,vec3 K,vec3 f0,float rough){
 vec3 H=normalize(V+K);
 float nl=sat(dot(N,K)), nv=max(.035,dot(N,V)), nh=sat(dot(N,H));
 float a2=pow(rough,4.);
 float den=1.+nh*nh*(a2-1.);
 float D=a2/(pi*den*den);
 float vis=.5/max(.001,nl*sqrt(nv*nv*(1.-a2)+a2)+nv*sqrt(nl*nl*(1.-a2)+a2));
 vec3 f=f0+(1.-f0)*pow(1.-sat(dot(V,H)),5.);
 vec3 shine=f*D*vis*nl;
 return shine/(1.+.26*shine);
}
vec3 coating27(vec3 N,vec3 V,vec3 f0,float rough,vec3 key,float oc){
 float nv=sat(dot(N,V));
 vec3 f=f0+(max(vec3(1.-rough),f0)-f0)*pow(1.-nv,5.);
 vec3 env=habitat27(reflect(-V,N),rough);
 vec3 direct=ggx27(N,V,sun,f0,rough);
 if(lunar>0.)direct=mix(ggx27(N,V,dayStar,f0,rough),ggx27(N,V,normalize(mainMoon),f0,rough),lunar);
 float conductor=smoothstep(.12,.38,f0.g);
 float scale=mix(2.36,1.35,conductor);
 return env*f*(.72+.28*oc)*(1.-.48*rough)*scale+mix(2.14,1.06,conductor)*key*oc*direct;
}

// Each living underside contributes a broad source. The local emitter
// grid resolves the individual sacs while this term catches their image
// on the inside of a leg even when a closer joint fills the grid.
uniform vec4 organs27[8];
vec3 undercoat27(vec3 N,vec3 V,float rough,float metal){
 vec3 shine=vec3(0.);
 for(int i=0;i<8;i++){
  vec4 o=organs27[i];
  if(o.w<=0.)break;
  vec3 rel=(o.xyz-P)/o.w;
  if(rel.y<-.16||dot(rel,rel)>9.)continue;
  vec3 delta=rel-vec3(0.,.24,0.);
  float dist=length(delta);
  vec3 l=delta/max(.001,dist);
  float glint=pow(sat(dot(reflect(-V,N),l)),mix(23.,5.,rough));
  float gain=(1.-smoothstep(1.57,2.78,dist))*smoothstep(-.16,.32,rel.y);
  shine+=gain*vec3(.054,.47,.61)*(.11*sat(dot(l,N))+(1.+1.8*metal)*glint)/(1.+dist*dist);
 }
 return shine;
}
