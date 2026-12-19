#version 430
uniform mat3 view,solar;
uniform vec3 eye,anchor;
uniform float lens,t,shadowSpan;
uniform bool shadowPass;
in vec2 q;
in vec4 A,B,C,E;
out vec3 P,L; flat out int shape8;
out vec2 st;
flat out vec4 mat;
out vec3 smoothN;
flat out vec3 dimensions27;
// SURF25
vec3 surface(vec2 coord){
 vec2 q=coord;vec3 P;
 int k=int(A.w);shape8=k;
 float u=q.x*6.2831853,v=q.y,h=cos(v*3.141593),r=sin(v*3.141593);
 vec3 dir=vec3(cos(u),0,sin(u)),p=dir*r+vec3(0,h,0);
 st=q;mat=C;mat.w=E.w;
 if(k==1){
 float s=.5-.5*h;
 vec3 axis=normalize(B.xyz-A.xyz);
 vec3 X=normalize(cross(axis,abs(axis.z)>.975?vec3(1,0,0):vec3(0,0,1)));
 vec3 Y=cross(X,axis);
 float f=mix(B.w,C.w,s)*pow(max(r,0.),.23)*(1.+.072*sin(31.*s+E.w));
 P=mix(A.xyz,B.xyz,s)+r*r*E.xyz+f*(X*cos(u)+Y*sin(u));
 L=vec3(dir.x,s*6.,dir.z);
 }else{
 if(k==2){
 p=dir*(1.+B.w*cos(v*6.283185))+vec3(0.,sin(v*6.283185),0.);
 }
 if(k==3){
 float w=.5+.5*h;
 p=dir*pow(max(0.,1.-w*w),.58)*(1.+.028*cos(u*12.)*r)+vec3(0,w,0);
 p.y+=.013*sin(12.*u)*r+.008*r*sin(37.*u+7.*w);
 }
 if(k==4){
 float d=.89+.083*cos(u*5.+E.w)*sin(v*19.)+.085*cos(3.*u+v*13.)+.063*sin(57.*v+sin(5.*u));
 p=dir*pow(r+.0001,.34)*d*max(.28,1.-h*(.44+.32*sin(E.w)))+vec3(.36*h*sin(E.w),h,.14*h);
 }
 if(k==5){
 float a=(.5+.5*h);
 p=(dir*vec3(.85,.0,.21))*r*(.71+.36*a)+vec3(0,a,0);
 p.z+=a*a*B.w;
 }
 if(k==11){
   float height=v*v*(3.-2.*v);
   float arc=(1.-v)*(1.+.1*sin(5.*u+E.w)+.06*cos(8.*u-E.w));
   p=vec3(arc*cos(u),height*(1.+.1*sin(6.*arc*cos(u)+E.w)),arc*sin(u)+v*.61+.21*arc*cos(3.*arc*cos(u)+E.w));
 }
 if(k==10){
   float a=E.y;
   vec3 radial=vec3(cos(a),0.,sin(a)),side=vec3(-sin(a),0.,cos(a));
   float w=cos(u)*smoothstep(0.,.09,1.-v),wave=E.x-2.48*v+.31*w;
   float width=.135*(1.-v)+.692*pow(max(r,0.),.59)*(.52+.87*v);
   float x=w*width+.24*v*v+.13*sin(wave)*v;
   float scallop=.033*cos(w*19.2+v)*v*v;
   float reach=1.915*v+.08*sin(2.*wave)*v+scallop;
   // Confine the whole stroke including both edges to its sector.
   float limit=(1.15+reach)*.427;
   float offset=-.14*cos(a)*sin(a);
   float side17=(x+offset)/limit;
   x=limit*side17/pow(1.+pow(abs(side17),6.),1./6.)-offset;
   float y=-.83*v+.57*v*sin(wave)+.21*w*width*sin(wave-.7)-.16*w*w*r;
   y+=sin(u)*(.105-.084*v)*smoothstep(0.,.08,1.-v)+.026*v*cos(19.2*w+v);
   L=vec3(w,v,sin(u));
   return A.xyz+B.x*(radial*reach+side*x+vec3(0.,y,0.));
 }
 if(k==9){
  float z=2.*v-1.;
  float teeth=.5+.26*cos(u*11.+E.w)+.13*cos(21.*u)+.11*cos(u*7.-E.w);
  float f=B.x+B.w*z+.057*cos(5.*u+E.w)+.023*cos(13.*u);
  float y=B.y*pow(max(0.,1.-z*z),2.)*(.28+1.21*teeth+.21*sin(33.*u+5.*z))-.012;
  if(C.x==13.){
   float tooth=sin(17.*u+E.w)*sin(9.*u+1.6);
   y*=.39+.13*tooth+.13*sin(43.*u+2.*C.z);
   y+=.14*B.y*sin(8.*u+11.*C.z)*cos(5.*z+3.*u);
   f+=.39*y+.05*tooth;
  }
  if(C.x==14.){
   float lobe=.42+.33*cos(3.*u+E.w)+.2*cos(7.*u-E.w);
   y=B.y*smoothstep(.02,.68,lobe)*pow(1.-z*z,2.)*(.9+.24*sin(17.*u))-.009;
   f*=.88+.13*cos(u+E.w)+.07*sin(4.*u);
   y+=beach25(A.xz+f*vec2(cos(u),sin(u)))-A.y;
  }
  if(C.x==13.){
    f+=.34*y;
    y+=swell25(A.xz+f*vec2(cos(u),sin(u)));
  }
  L=vec3(z,teeth,y);
  return A.xyz+vec3(f*cos(u),y,f*sin(u));
 }
 if(k==8){
   // Hinged scales follow the same fluted meridian as the living mantle.
   float x=q.x*2.-1.;
   float y=mix(E.y,B.w,q.y);
   float a=E.x+x*C.w*(.96-.13*pow(abs(q.y*2.-1.),6.));
   float rib=sin(acos(clamp(2.*y-1.,-1.,1.)));
   float edge=pow(abs(x),8.)+pow(abs(q.y*2.-1.),8.);
   float lip=smoothstep(.0,.095,min(1.-abs(x),1.-abs(q.y*2.-1.)));
   float lift=mix(-.014,E.z*(.018+.056*q.y*q.y+.021*(1.-x*x)-.009*edge),lip);
   float radius=pow(max(.0,1.-y*y),.58)*(1.+.028*cos(a*12.)*rib)+lift;
   L=vec3(x,q.y,lift);
   return A.xyz+B.xyz*vec3(radius*cos(a),y+lift*.31+.013*sin(12.*a)*rib+.008*rib*sin(37.*a+7.*y),radius*sin(a));
 }
 if(k==7)p/=pow(dot(pow(abs(p),vec3(5.)),vec3(1.)),.2);
 if(k==6)p*=1.+.07*sin(5.*p.x+t+E.w)*cos(7.*p.z-2.*p.y+t*.84);
 // Joined mantle. Shared elliptical seam, matching radial tangent at both ends.
 if(B.w==-36.){
   float scallop=.012*cos(12.*u)+.006*sin(6.*u+.7);
   float seam=1.214+scallop;
   if(k==0){
     float phi=mix(-.24,acos(seam/1.96),v*(1.45-.45*v));
     float radius=1.96*cos(phi);
     float d=radius-seam;
     float fold=.039*exp(-pow(abs(d-.061)*16.,2.))+.009*exp(-pow(abs(d-.156)*32.,2.));
     p=dir*cos(phi)-vec3(0,sin(phi)+fold/.56,0);
   }else{
     float radius=seam*(1.-v*(.22+.78*v));
     float d=seam-radius;
     float zScale=1.73/1.96;
     vec3 uvw=vec3(dir.x*radius/1.3,0.,dir.z*radius*zScale/1.15);
     float depth=sqrt(max(.0,1.-dot(uvw,uvw)));
     float ripple=.07*sin(5.*uvw.x+t+E.w)*cos(7.*uvw.z+2.*depth+t*.84);
     float edge=.282-.56*sqrt(1.-pow(radius/1.96,2.))-.039*exp(-pow((d+.061)*16.,2.));
     uvw.y=mix(edge,-.49*depth*(1.+ripple),smoothstep(.0,.245,d))/.49;
     p=uvw;
     st.y=.5+.5*v;
   }
 }
 L=p;
 p*=B.xyz;
 p.yz=mat2(cos(E.x),sin(E.x),-sin(E.x),cos(E.x))*p.yz;
 p.xz=mat2(cos(E.y),sin(E.y),-sin(E.y),cos(E.y))*p.xz;
 P=A.xyz+p;
 }
 return P;
}
void main(){
 vec2 a=vec2(q.x,clamp(q.y,.0008,.9992));
 vec2 du=vec2(.0005,0.);
 vec3 x=surface(a+du)-surface(a-du);
 vec3 y=surface(a+du.yx)-surface(a-du.yx);
 smoothN=normalize(cross(x,y)+vec3(1.e-18));
 P=surface(q);
 dimensions27=B.xyz;
 if(shadowPass){vec3 s=solar*(P-anchor);gl_Position=vec4(s.xy/shadowSpan,-s.z*.021,1.);}
 else{vec3 s=view*(P-eye);gl_Position=vec4(s.xy*vec2(1.125,2.)*lens,s.z*1.0001-.042,s.z);}
}
