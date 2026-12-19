uniform sampler2D groundMap,curtains;
float soil(vec2 xz,float layer){
 vec2 st=vec2((xz.y+15.)*499./139.,(xz.x+24.)*190./48.);
 return textureLod(groundMap,(st+vec2(.5,.5+191.*layer))/vec2(500.,382.),0.).r;
}
float bedVisibility(vec3 P,vec3 d){
 float v=1.;
 for(int i=1;i<8;i++){
   vec3 q=P+d*(float(i)*.125);
   float gap=q.y-soil(q.xz,0.);
   if(shot==14)gap=min(gap,soil(q.xz,1.)-q.y);
   v=min(v,smoothstep(-.043,.073,gap));
 }
 return v;
}
float polarPhase(float z,float k){
 float rip=.5+.5*cos(.87*z-3.2*t+k*2.+.94*sin(z*.29+t));
 return (.32+.79*rip)*(.65+.41*beat.y+.50*beat.x+.28*beat.z);
}
vec3 polarColor(float z,float k){
 if(shot==34)return mix(vec3(1.29,.12,.034),vec3(1.24,.71,.23),.5+.5*sin(z*.85-k*2.7-t));
 if(shot==12||shot==17||shot==35)return mix(hot,cold,.48+.41*sin(.6*z-t+k*1.35));
 return mix(vec3(.123,.685,1.16),vec3(.78,.31,1.08),.5+.5*sin(z*.63+k*2.4-t));
}
vec3 polarRock(vec3 P,vec3 n,vec3 D,float shadow,float beam,float b,float band){
 vec2 st=.25+.215*sin(P.xz*vec2(.66,.43)+.27*P.y);
 vec3 stone=texture(atlas,st).rgb;
 float ridges=texture(sea,P.xz*.14+.024*stone.g).b;
 float grain=.7*stone.g+.3*ridges;
 vec3 basalt=mix(vec3(.056,.034,.081),vec3(.39,.32,.43),smoothstep(.1,.71,grain));
 float lip=0.;
 for(int k=0;k<6;k++){
    float a=1.0472*float(k);
    lip+=sat(soil(P.xz+.55*vec2(cos(a),sin(a)),0.)-P.y);
 }
 float ao=max(.19,1.-lip*.38);
 vec3 L=normalize(vec3(.66,.33,.93));
 float face=sat(dot(n,L))*bedVisibility(P,L*4.);
 float rim=sat(dot(n,starDir))*shadow;
 vec3 C=basalt*(vec3(.16,.13,.28)*ao+vec3(.64,.78,1.11)*face);
 C+=ice*rim*(.24+.51*beam)*(.3+.79*b);
 if(shot==34)C=C*vec3(.84,.58,.58)+vec3(.65,.14,.026)*pow(sat(band),3.)*(.5+.53*beat.x)*(.14+.86*face);
 vec3 sum=vec3(0.);
 for(int k=0;k<(shot==34?4:3);k++){
    float a=.026*dt*(k==1?-1.:1.);
    for(int h=-4;h<=4;h++){
       float z=P.z+float(h)*.94;
       vec3 v=textureLod(curtains,vec2(((z+6.)*346./126.+.5)/347.,(float(k)+.5)/6.),0.).rgb;
       v.xy=turn(a)*v.xy;v.z+=22.;
       vec3 d=v-P;
       float r2=dot(d,d);
       if(r2>57.)continue;
       vec3 l=normalize(d);
       float lam=sat(dot(n,l));
       float spec=pow(sat(dot(n,normalize(l+D))),17.);
       float power=polarPhase(v.z,float(k))*bedVisibility(P,d)*ga(r2*.029)/(.74+r2);
       sum+=power*(polarColor(v.z,float(k))*(.08+.92*lam)*(.42+grain)+vec3(.53,.78,1.)*spec*.55);
    }
 }
 return C+sum*1.09/(1.+1.17*sum)+vec3(.029,.016,.06)*ao;
}

