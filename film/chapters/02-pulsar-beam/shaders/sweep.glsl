// Shadow of the first transparent interface. Opaque blockers are in sunMap.
uniform sampler2DShadow glassMap;
float filterIce(vec3 P){
 vec3 p=proj(P,true);
 if(max(abs(p.x-.5),abs(p.y-.5))>.496||p.z>1.||p.z<0.)return 1.;
 p.z-=.000093;
 return .49+.51*textureLod(glassMap,p,0.);
}
float litDust(vec3 Q){
 float e=pulse();
 if(e<.0001)return 0.;
 vec3 p=proj(Q,true);
 if(max(abs(p.x-.5),abs(p.y-.5))>.496||p.z>1.||p.z<0.)return e;
 return e*textureLod(sunMap,p,0.)*filterIce(Q);
}
vec3 flash(vec3 P, vec3 n,vec3 D,vec3 S,float direct,
           vec3 rock,float b,float g,float F,float seed,int type){
 if(pulse()<.00001)return vec3(0.);
 // Fixed angular samples in the illuminated medium. No moving footprint.
 vec3 delta=starDir*1.45;
 float f=dot(n,S);
 float lam=sat(f);
 float albedo=.21+1.26*b;
 float lambert=.69*sqrt(lam)+.31*smoothstep(.015,.19,f);
 float graze=smoothstep(-.17,.23,f)*F;
 float glint=pow(sat(dot(n,normalize(S+D))),16.)*smoothstep(-.045,.11,f);
 vec3 blue=vec3(.115,.58,1.23),aqua=vec3(.43,1.,1.15),white=vec3(.91,1.14,1.25);
 vec3 reflected=vec3(0.);
 // First scatter from illuminated dust in the receiver hemisphere.
 // Sample two distances, test source occlusion, and on relief also the return path.
 for(int k=0;k<2;k++){
   vec3 h=delta+(k==0?1.:-1.)*transpose(view)*vec3(2.4,3.6,-.67)+n*1.5;
   vec3 l=normalize(h);
   float cosine=sat(dot(l,n));
   if(cosine<=0.)continue;
   vec3 offset=l*(k==0?3.2:5.6);
   float power=litDust(P+offset);
   if(shot==13||shot==21)power*=rockShadow(P,offset);
   if(shot==14||shot==20||shot==34)power*=bedVisibility(P,offset);
   float sheen=pow(sat(dot(n,normalize(l+D))),21.);
   reflected+=power*cosine*(mix(blue,aqua,.28)*albedo*(.28+.43*cosine)+white*sheen*.66);
 }
 vec3 c=direct*((blue*.63+rock*ice)*lambert*(.65+albedo)+aqua*graze*1.51+white*glint*1.9);
 // The illuminated centre of the gap throws broad light back at the walls.
 if(shot==13||shot==21||shot==16||shot==14){
   vec3 emitter=vec3(0.,.39*P.y,P.z+2.8);
   if(shot==14)emitter.xy=vec2(.32*P.x,0.);
   vec3 d=emitter-P;
   float visible=shot==14?bedVisibility(P,d):shot==16?1.:rockShadow(P,d);
   float energy=litDust(emitter);
   if(shot==13||shot==21){
     // Finite patch of illuminated gas. Avoid a step at a point emitter's shadow edge.
     energy=0.;
     for(int k=-2;k<=2;k++){
        float r=float(k);
        energy+=litDust(emitter+vec3(.38*r,.41*r,.26*r))*(.26-.05*abs(r));
     }
   }
   float glow=visible*energy*39./(19.+dot(d,d));
   vec3 l=normalize(d);
   float i=sat(dot(n,l));
   float spec=pow(sat(dot(n,normalize(D+l))),10.);
   reflected+=glow*i*(blue*(.32+2.12*b)*(.26+1.84*i*i)+aqua*spec*1.4);
 }
 if(shot==13||shot==21) {
   reflected*=.22;
   c*=.68;
 }else if(shot==16)reflected*=.60;
 c+=reflected*1.43;
 if(type>=4){
   // Back-lit inclusions, filtered by facet orientation and mineral density.
   float facing=sat(-f);
   float v=dot(n,D);
   float fleck=smoothstep(.31,.68,g+.12*sin(seed+v*6.));
   float prism=pow(sat(dot(refract(-D,n,.745),S)),6.);
   vec3 split=.5+.5*cos(vec3(.28,2.43,4.31)+7.6*v+seed+4.*g);
   float caustic=ga((v-.26-.1*sin(seed+6.*g))*9.);
   vec3 transmit=mix(blue,split,.5)*(.24+fleck)*(.46+1.1*facing);
   transmit+=aqua*caustic*(.56+fleck)+white*prism*(.11+.55*fleck);
   if(type==4)transmit*=.59;
   // The far face of a translucent solid receives the beam. Inclusions light up
   // on thin edges even where the visible face is in the solid's own shadow.
   if(type==4 && (shot==3||shot==4||shot==8||shot==10)){
     vec3 hit=P+S*1.28;
     float pumped=litDust(hit);
     c+=pumped*(.18+fleck)*(.16+F+.62*caustic+.19*prism)*mix(aqua,split,.33);
   }
   if(type==8)transmit*=.53;
   c+=transmit*direct;
   c+=aqua*direct*F*.8;
 }
 return c;
}
