// The broad reflection from the nearby belt grazes the relief.
// Its direction stays in world space while the two halves turn.
uniform sampler2DShadow rimDepth;
uniform mat3 rimFrame;
float ridgeShadow(vec3 point,float slope){
 vec3 q=rimFrame*(rotation*point);
 vec2 xy=.5+q.xy*.43;
 float ref=.5-.43*q.z-(.00145+.0042*(1.-slope));
 float total=0.;
 for(int j=-1;j<=1;j++) for(int k=-1;k<=1;k++)
   total+=texture(rimDepth,vec3(xy+vec2(j,k)*.00086,ref));
 return total/9.;
}
vec3 shellShade(vec3 old,vec3 n,vec3 Nsun,float shadow,float pat,float rim,float pulse,vec3 incident){
 vec3 local=n*rotation;
 float height=max(.0,abs(v.y)-.205);
 float r=length(v.xz);
 // Use a fine stone plate in each principal plane, with local triplanar
 // blending and a few drawn seams following the strata.
 vec3 w=pow(abs(local)+.001,vec3(4.));w/=dot(w,vec3(1.));
 vec3 q=.5+.43*v;
 vec3 rock=plate(vec2(0),q.zy)*w.x+plate(vec2(0),q.xz)*w.y+plate(vec2(0),q.xy)*w.z;
 float grain=dot(rock,vec3(.23,.56,.21));
 float fault=abs(sin(13.*v.y+3.6*v.z+2.5*grain+sin(14.*v.x)));
 float albedo=.51+.71*grain+.28*pat-.19*ga(fault*12.);
 float fracture=abs(sin(18.*v.x+7.6*v.z+4.*v.y+4.7*grain));
 albedo*=.95-.13*ga(fracture*23.)+.12*smoothstep(.4,.79,grain);
 vec3 side=transpose(rimFrame)[2];
 float cosL=max(0.,dot(n,side));
 float facing=mix(cosL,smoothstep(.21,.32,cosL),.33);
 float vis=ridgeShadow(v,cosL);
 float day=max(0.,dot(n,Nsun));
 vec3 sky=vec3(.14,.32,.57)*(.28+.72*albedo);
 vec3 light=vec3(.016,.016,.042)+rock*vec3(.105,.104,.164);
 light+=sky*(.11+.82*facing)*vis*(.71+.21*pulse);
 light+=vec3(.36,.73,1.)*shadow*(day*.63+pow(rim,3.)*(.39+.34*pulse));
 vec3 halfRay=normalize(side-normalize(P));
 float silver=pow(max(0.,dot(n,halfRay)),16.)*vis;
 light+=vec3(.4,.68,.88)*silver*(.24+.33*grain);
 // Soft magenta reflected sky in the dark side of the shell.
 light+=vec3(.29,.038,.062)*pow(max(0.,dot(n,normalize(vec3(-1.,.13,-.22)))),1.8)*(.51+.58*grain);
 float through=ga(height*12.)*smoothstep(.60,.93,r);
 float exposed=smoothstep(-.52,.48,-local.y*sign(v.y));
 vec3 lip=vec3(1.,.307,.086)*through*(.13+.55*exposed)*(.61+.44*kick+.25*residue);
 vec3 response=light*albedo+lip+incident*1.17;
 vec3 colour=response+.18*old;
 return min(colour,.45)+.33*(1.-exp(-max(vec3(0.),colour-.45)/.33));
}
