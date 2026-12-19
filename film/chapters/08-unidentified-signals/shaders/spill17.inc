
uniform sampler3D energy17,dirs17;
uniform int active17;
vec3 light17(vec3 pt,vec3 N,vec3 V,float gloss){
 if(active17==0)return vec3(0.);
 vec2 xz=pt.xz+vec2(0.,5.);
 vec2 s=clamp(xz/vec2(40.,39.),-1.,1.);
 for(int i=0;i<3;i++){
  vec2 k=s*s*vec2(42.,53.);
  s-=(s*(vec2(24.,22.)+k)-xz)/(vec2(24.,22.)+3.*k);
 }
 vec3 uvw=vec3(.5+.5*s.x,(pt.y+1.)/12.,.5+.5*s.y);
 vec3 shift=abs(uvw-.5);
 float cut=1.-smoothstep(.45,.5,max(max(shift.x,shift.z),max(0.,uvw.y-.5)));
 if(cut<=0.)return vec3(0.);
 vec3 v=textureLod(energy17,uvw,0.).rgb;
 vec3 L=normalize(textureLod(dirs17,uvw,0.).rgb+vec3(0.,.0001,0.));
 float diffuse=max(dot(L,N),0.);
 float spec=pow(max(0.,dot(reflect(-L,N),V)),12.+gloss*29.);
 return v*cut*(.053+diffuse*.82+gloss*spec*1.84);
}
