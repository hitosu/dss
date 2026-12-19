uniform sampler2D oceanLight;
vec3 micro(vec3 p,vec3 N,float lod){
 vec3 w=N*N;w=w*w;w/=max(.001,w.x+w.y+w.z);
 return textureLod(fiber,p.yz,lod).rgb*w.x+textureLod(fiber,p.zx,lod).rgb*w.y+textureLod(fiber,p.xy,lod).rgb*w.z;
}
// Ellipsoidal pigment sacs and nucleus submerged at different depths.
// All fields are sampled in the cell frame, so the view can orbit freely.
vec3 cytoplasm(vec3 P,vec3 V,vec3 N,vec3 tint,float pulse,float id,float lod){
 vec3 v=normalize(P);float face=sat(dot(V,N));
 vec3 ray=refract(-V,N,.889);
 float thickness=max(.001,-2.*dot(v,ray));
 vec3 core=vec3(.14*sin(id*3.+.41*t),.13*cos(id*5.+.67*t),.09);
 float turn=.127*t+id*3.94;
 mat2 R=mat2(cos(turn),sin(turn),-sin(turn),cos(turn));
 vec3 mixTint=mix(tint,vec3(1.,.24,.032),.26);
 vec3 skin=micro(.5+.38*v,v,lod);
 vec3 c=vec3(.005,.024,.039);
 for(int i=4;i>=0;i--){
  vec3 p=v+ray*thickness*(.115+.182*float(i));
  vec3 r=p;r.xy=R*p.xy;
  vec2 coord=vec2(.5)+r.xy*.34+r.z*vec2(.07,-.044)+.056*sin(r.yz*3.5+id+t*.31);
  vec3 fiber8=textureLod(fiber,coord,lod+.45*abs(float(i)-1.)).rgb;
  float density=.39+.43*fiber8.g;
  float heat=g(2.63*length(p-core));
  c+=fiber8*fiber8*(.23+.37*face)*(.46+.33*pulse);
  c+=mixTint*heat*(.05+.22*fiber8.g)*pulse;
  if(i==2){
   for(int k=0;k<4;k++){
    float angle=float(k)*2.09+.38*t+id;
    vec3 org=core;
    if(k>0)org+=vec3(.53*cos(angle),.49*sin(angle),.23*cos(3.*angle));
    vec3 delta=org-v;
    vec3 off=ray*dot(delta,ray)-delta;
    float radius=(k==0?.302:.138+.031*sin(id+angle));
    float d=length(off)/radius;
    vec3 normal=normalize(off/radius-ray*sqrt(max(.001,1.-d*d)));
    vec3 nu=micro(.5+.38*normal,normal,lod+.83);
    float fil=nu.g*.81+nu.r*.26;
    float light=.5+.5*dot(normal,normalize(vec3(-.54,.68,.51)));
    vec3 dye=k==0?mixTint:mix(vec3(.027,.78,.78),tint,.21);
    vec3 hot=dye*(.17+.63*light*light+.68*fil+.47*g((d-.9)*13.))+.48*nu*nu;
    hot+=vec3(1.,.89,.58)*pow(light,9.)*.57;
    c=mix(c,hot*(.66+.72*pulse),1.-smoothstep(.87,1.09,d));
    c+=dye*g(d*.78)*(.12+.27*pulse);
   }
  }
 }
 float rim=pow(1.-face,2.);
 float key=max(0.,dot(N,normalize(vec3(-.41,.91,.22))));
 vec3 edge=mix(vec3(.031,.58,.76),tint,.28);
 c+=skin*skin*(.21+.39*key)+edge*(.072+.7*rim+.21*g((face-.35)*14.))*(.38+skin.g)*(.6+pulse);
 c+=vec3(.36,.71,.84)*pow(max(0.,dot(N,normalize(V+vec3(-.46,.76,.34)))),48.)*.48;
 vec3 wr=reflect(-V,normalize(N+.12*(skin-.5)));
 vec3 env=textureLod(oceanLight,clamp(.5+.45*wr.xy,.01,.99),1.).rgb;
 float sheet=g((wr.y-.58+.22*wr.x+.09*wr.z)*15.)*g((wr.x+.31)*1.67);
 float caustic=g((wr.y+.58+.21*wr.x)*28.)*g((wr.x-.36)*2.35);
 return c*(.52+.39*key)+env*env*(.42+rim*2.1)+vec3(.65,.95,1.)*(sheet*1.72+caustic*.8+rim*rim*.75);
}
